extends SceneTree
## Statuts en cadres de la fiche d'inspection (v0.309) : maquettes de Codex acceptées pour le prototype par le porteur le 4 décembre 2026, branchées ensemble.
## - Traits des champions (b3ad0fbd) : un cadre par trait avec son pictogramme du plateau, puis « Maudit ».
## - Protection de la Gardienne (b5f5a18b) : part absorbée et voisins protégés, ou part redirigée sur la fiche du voisin.
## - Régénération de Gueule-de-Vase (7055ce9e) : au sec, régénère dans l'eau, ou dans l'eau à pleine vie.
## - Relève (3a40a7e1) : PV retrouvés à la relève, puis « Relève utilisée ».
## - Bouclier restant (d100ac1f) : réserve et jauge du bouclier du champion ou du Cor d'alarme, « Bouclier brisé » pour le champion.
## - Effets temporaires (7ae98509) : ralentissement, marque, pillage et volatilité avec les secondes restantes.
## Priorité quand plusieurs maquettes s'appliquent : bouclier, relève, traits, Gardienne, Gueule-de-Vase. Rendu seulement : la fiche lit l'ennemi sans le modifier.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Marks = preload("res://scripts/inspection_marks.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
var checks: int = 0
var failures: int = 0
var seen: Dictionary = {}

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func note(key: String) -> void:
	seen[key] = seen.get(key,0)+1

func _initialize() -> void: call_deferred("run")

func run() -> void:
	root.size = Vector2i(1280,800)
	verify_constants()
	for side in range(2):
		verify_status_data(side)
		verify_traits(side)
		verify_guardian(side)
		verify_drowned(side)
		verify_revival(side)
		verify_shield(side)
		verify_effects(side)
		verify_combined(side)
		verify_entry(side)
		verify_refresh(side)
	print("Cas rencontrés : ",seen)
	print("INSPECTION_MARKS_V309_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
func make_scene(side: int, m = null) -> Node:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	if m == null: s._choose_faction(side)
	else: s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	s.model.phase = "combat"
	return s

func map_model(number: int) -> Model:
	var runtime: Dictionary = Catalogue.runtime(Catalogue.id_for(number,0))
	var m := Model.new(true,Model.Maps.for_id(runtime.map_id))
	if not str(runtime.get("wave_set_id","")).is_empty(): check(m.configure_wave_set(runtime.wave_set_id),"Vagues de la mission %d" % number)
	if runtime.get("combat_affix") != null: check(m.configure_combat_affix(runtime.combat_affix),"Affixe de la mission %d" % number)
	return m

func foe(s: Node, id: int, type: int, distance: float, traits: Array = []) -> Dictionary:
	var enemy: Dictionary = Model.make_enemy(id,type,0.0,s.model.faction)
	enemy.distance = distance
	if not s.model.routes.is_empty(): enemy.route_id = s.model.routes[0].id
	if not traits.is_empty(): s.model._make_champion(enemy,traits)
	return enemy

func hover(s: Node, enemy: Dictionary) -> bool:
	var m = s.model
	var area: Rect2 = View.enemy_bounds(enemy,m.faction,m.enemy_route_points(enemy),m.enemy_route_length(enemy))
	s.inspection_pointer = area.get_center()
	if s.map_view.enemy_at(s.inspection_pointer) != enemy.id:
		for y in range(int(area.position.y),int(area.end.y)):
			for x in range(int(area.position.x),int(area.end.x)):
				if s.map_view.enemy_at(Vector2(x,y)) == enemy.id: s.inspection_pointer = Vector2(x,y)
	s._update_interface()
	return s.enemy_inspector.visible and s.map_view.inspected_enemy_id == enemy.id

func curse(s: Node, enemy: Dictionary) -> void:
	s.model.curses.assign([{"enemy_id":enemy.id,"source_id":0,"damage":4.8}])

## Libellés des cadres de statut (un seul libellé ; les effets en ont deux : nom et secondes).
func texts(s: Node) -> Array:
	return s.inspection_sheet.cards.filter(func(card: Panel) -> bool: return card.get_children().filter(func(item: Node) -> bool: return item is Label).size() == 1).map(func(card: Panel) -> String: return card.get_children().filter(func(item: Node) -> bool: return item is Label)[0].text)

func width_of(text: String, card: Panel) -> int:
	var label: Label = card.get_children().filter(func(item: Node) -> bool: return item is Label)[0]
	return ceili(label.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x)

func snapshot(s: Node) -> String:
	var m = s.model
	return var_to_str([m.enemies,m.curses,m.elapsed,m.fortress_hp,m.gold,m.total_killed,m.total_income,m.shots])

## Fiche du jeu sur l'ennemi survolé : ligne écrite masquée, cadres de la famille attendue, chacun conforme à sa maquette, rangées repliées à 10 px du bord.
func check_sheet(s: Node, family: String, expected: Array, key: String) -> void:
	var sheet = s.inspection_sheet
	var inspected: Array = s.model.enemies.filter(func(enemy: Dictionary) -> bool: return enemy.id == s.map_view.inspected_enemy_id)
	check(inspected.size() == 1,"%s : ennemi survolé (%d)" % [key,s.map_view.inspected_enemy_id])
	if inspected.is_empty(): return
	var state: Dictionary = Marks.status(s.model,inspected[0],s.map_view.inspected_protection_links(),s.map_view._shield_ratio(inspected[0]))
	check(state.family == family,"%s : famille %s (%s)" % [key,family,state.family])
	check(texts(s) == expected,"%s : cadres %s (%s)" % [key,expected,texts(s)])
	check(not s.enemy_status.visible and s.enemy_status.text == " · ".join(expected),"%s : ligne écrite masquée, résumé %s" % [key,s.enemy_status.text])
	check(sheet.visible and sheet.get_parent() == s.enemy_inspector and sheet.position == s.enemy_status.position,"%s : cadres sur la ligne de statut" % key)
	check(sheet.get_index() > s.enemy_entry.get_index(),"%s : cadres au-dessus des lignes de la fiche" % key)
	var spec: Dictionary = Marks.FAMILIES[family]
	var cursor := Vector2.ZERO
	var limit: float = s.enemy_inspector.size.x-sheet.position.x-10.0
	for index in range(mini(state.cards.size(),sheet.cards.size())):
		var card: Panel = sheet.cards[index]
		if cursor.x > 0.0 and cursor.x+card.size.x > limit: cursor = Vector2(0,cursor.y+spec.pitch)
		check(card.position == cursor,"%s, cadre %d : en %s (%s)" % [key,index,cursor,card.position])
		check(card.position.x+card.size.x <= limit,"%s, cadre %d : à 10 px au moins du bord droit" % [key,index])
		check_card(card,family,state.cards[index],"%s, cadre %d" % [key,index])
		cursor.x += card.size.x+spec.gap
	check(sheet.cards.size() > state.cards.size() or s.enemy_inspector.size.y == (212.0 if s.enemy_entry.visible else 190.0)+cursor.y,"%s : fiche agrandie de %d px (%s)" % [key,cursor.y,s.enemy_inspector.size.y])

func glyph_ok(texture: Texture2D, id_trait: String) -> bool:
	return texture is AtlasTexture and texture.atlas == View.CHAMPION_TRAITS_TEXTURE and texture.region == Rect2(Model.Champions.TRAITS.find(id_trait)*12,0,11,11) and texture.filter_clip

func check_card(card: Panel, family: String, entry: Dictionary, key: String) -> void:
	var style: StyleBoxFlat = card.get_theme_stylebox("panel")
	var tint: Color = entry.tint
	var spent: bool = entry.spent
	var icon: String = entry.icon
	check(style.border_width_left == 1 and style.border_width_top == 1 and style.border_width_right == 1 and style.border_width_bottom == 1,key+" : bord de 1 px")
	check(style.corner_radius_top_left == 4 and style.corner_radius_top_right == 4 and style.corner_radius_bottom_left == 4 and style.corner_radius_bottom_right == 4,key+" : coins de 4 px")
	check(card.tooltip_text == entry.tip and card.mouse_filter == (Control.MOUSE_FILTER_IGNORE if str(entry.tip).is_empty() else Control.MOUSE_FILTER_STOP),key+" : infobulle « %s »" % card.tooltip_text)
	var pictures: Array = card.get_children().filter(func(item: Node) -> bool: return item is TextureRect)
	var labels: Array = card.get_children().filter(func(item: Node) -> bool: return item is Label)
	var label: Label = labels[0]
	var w: int = width_of(entry.text,card)
	check(label.text == entry.text and label.get_theme_font_size("font_size") == 12 and label.vertical_alignment == VERTICAL_ALIGNMENT_CENTER and label.mouse_filter == Control.MOUSE_FILTER_IGNORE,key+" : libellé en 12 px, centré")
	for picture in pictures:
		check(picture.expand_mode == TextureRect.EXPAND_IGNORE_SIZE and picture.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED and picture.mouse_filter == Control.MOUSE_FILTER_IGNORE and picture.focus_mode == Control.FOCUS_NONE,key+" : pictogramme ajusté")
	var trait_id: String = icon.trim_prefix("trait:")
	match family:
		"traits":
			check(style.bg_color == Color("1b3028") and style.border_color == Color("4c6455").lerp(tint,0.28),key+" : teintes des traits")
			check(pictures.size() == 1 and pictures[0].texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST and pictures[0].modulate.a == 1.0,key+" : pictogramme au pixel le plus proche")
			if icon == "curse": check(pictures[0].texture == Portraits.icon("malediction_16") and Rect2(pictures[0].position,pictures[0].size) == Rect2(6,4,16,16),key+" : malédiction en 16 px")
			else: check(glyph_ok(pictures[0].texture,trait_id) and Rect2(pictures[0].position,pictures[0].size) == Rect2(1,1,22,22),key+" : cellule du trait affichée à 22 px")
			check(label.position == Vector2(25,0) and label.get_theme_color("font_color") == Color("dce5d8") and card.size == Vector2(25+w+4,24),key+" : 24 px de haut, nom à x = 25 et 4 px après")
		"guard":
			var cursed: bool = icon == "curse"
			check(style.bg_color == (Color("28273a") if cursed else Color("182e2d")) and style.border_color == (Color("646280") if cursed else Color("38574d") if icon == "guard_idle" else Color("50716e")),key+" : teintes de la Gardienne")
			if icon in ["guard","guard_idle"]:
				var polygons: Array = card.get_children().filter(func(item: Node) -> bool: return item is Polygon2D)
				var lines: Array = card.get_children().filter(func(item: Node) -> bool: return item is Line2D)
				var shape := PackedVector2Array([Vector2(7,7),Vector2(12,5),Vector2(17,7),Vector2(16,12),Vector2(12,16),Vector2(8,12),Vector2(7,7)])
				check(pictures.is_empty() and polygons.size() == 1 and polygons[0].polygon == shape and polygons[0].color == (Color("7c9c9b") if icon == "guard_idle" else Color("bde4e9")),key+" : bouclier du plateau, atténué sans voisin")
				check(lines.size() == 2 and lines[0].points == shape and lines[0].width == 1.5 and lines[0].default_color == Color("172b33") and lines[0].antialiased,key+" : contour du bouclier")
				check(lines[1].points == PackedVector2Array([Vector2(12,8),Vector2(12,13)]) and lines[1].width == 1.0 and lines[1].default_color == Color("467482") and not lines[1].antialiased,key+" : trait central du bouclier")
			else:
				check(pictures.size() == 1 and pictures[0].texture == Portraits.icon("malediction_16" if cursed else "ennemis_16") and Rect2(pictures[0].position,pictures[0].size) == Rect2(5,3,16,16) and pictures[0].texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR,key+" : pictogramme en (5, 3)")
			check(label.position == Vector2(23,0) and label.get_theme_color("font_color") == (Color("d3afe4") if cursed else Color("d4e5e0")) and card.size == Vector2(29+w,22),key+" : 22 px de haut, texte à x = 23")
		"drowned":
			var tone: Array = Marks.DROWNED_TONES[entry.tone]
			check(style.bg_color == Color(tone[0]) and style.border_color == Color(tone[1]) and label.get_theme_color("font_color") == Color(tone[2]),key+" : teintes de l'état %s" % entry.tone)
			var texture: Texture2D = Portraits.icon({"dry":"biome_marais_24","heal":"soin_24","water":"biome_marais_24","curse":"malediction_16"}[entry.tone])
			check(pictures.size() == 1 and pictures[0].texture == texture and texture != null and Rect2(pictures[0].position,pictures[0].size) == Rect2(5,3,16,16) and pictures[0].texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR,key+" : pictogramme en (5, 3)")
			check(is_equal_approx(pictures[0].modulate.a,0.62 if entry.tone == "dry" else 1.0),key+" : marais atténué au sec seulement")
			check(label.position == Vector2(25,0) and card.size == Vector2(32+w,22),key+" : 22 px de haut, texte à x = 25")
		"revival":
			check(style.bg_color == (Color("27302c") if spent else Color("222637")) and style.border_color == (Color("46584d") if spent else Color("4c6455").lerp(tint,0.42)),key+" : teintes de la relève")
			check(pictures.size() == 1 and pictures[0].texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST and is_equal_approx(pictures[0].modulate.a,0.53 if spent else 1.0),key+" : pictogramme atténué une fois la relève utilisée")
			if icon == "curse": check(pictures[0].texture == Portraits.icon("malediction_16") and Rect2(pictures[0].position,pictures[0].size) == Rect2(4,3,16,16),key+" : malédiction en (4, 3)")
			else: check(glyph_ok(pictures[0].texture,trait_id) and Rect2(pictures[0].position,pictures[0].size) == Rect2(1,0,22,22),key+" : cellule du trait en (1, 0)")
			check(label.position == Vector2(25,0) and label.get_theme_color("font_color") == (Color("d4ded2") if spent else Color("ece4ef")) and card.size == Vector2(29+w,22),key+" : 22 px de haut, texte à x = 25")
		"shield":
			check(style.bg_color == (Color("27302c") if spent else Color("192e32")) and style.border_color == (Color("46584d") if spent else Color("49665d").lerp(tint,0.42)),key+" : teintes du bouclier")
			var left: int = 7 if icon.is_empty() else 25
			if icon.is_empty(): check(pictures.is_empty(),key+" : texte seul")
			else:
				check(pictures.size() == 1 and pictures[0].texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST and is_equal_approx(pictures[0].modulate.a,0.53 if spent else 1.0),key+" : pictogramme du bouclier")
				if icon == "curse": check(pictures[0].texture == Portraits.icon("malediction_16") and Rect2(pictures[0].position,pictures[0].size) == Rect2(4,4,16,16),key+" : malédiction en (4, 4)")
				else: check(glyph_ok(pictures[0].texture,trait_id) and Rect2(pictures[0].position,pictures[0].size) == Rect2(1,1,22,22),key+" : cellule du trait en (1, 1)")
			var end: int = left+w+7
			var bars: Array = card.get_children().filter(func(item: Node) -> bool: return item is ColorRect)
			var fill: float = entry.fill
			if fill >= 0.0:
				check(bars.size() == (2 if fill > 0.0 else 1) and bars[0].color == Color("32413c") and Rect2(bars[0].position,bars[0].size) == Rect2(end,9,38,6),key+" : jauge de 38 × 6 après le texte")
				if fill > 0.0: check(bars[1].color == Color("edc871") and Rect2(bars[1].position,bars[1].size) == Rect2(end,9,maxf(1,roundf(38*fill)),6),key+" : réserve dorée à %d %%" % roundi(fill*100))
				end += 45
			else: check(bars.is_empty(),key+" : sans jauge")
			check(label.position == Vector2(left,0) and label.get_theme_color("font_color") == (Color("d4ded2") if spent else Color("ece4ef")) and card.size == Vector2(end,24),key+" : 24 px de haut")

func check_effects(s: Node, expected: Array, key: String) -> void:
	var sheet = s.inspection_sheet
	var cards: Array = sheet.cards.filter(func(card: Panel) -> bool: return card.get_children().filter(func(item: Node) -> bool: return item is Label).size() == 2)
	check(cards.size() == expected.size(),"%s : %d effets (%d)" % [key,expected.size(),cards.size()])
	var state: Dictionary = Marks.status(s.model,s.model.enemies[0],s.map_view.inspected_protection_links(),s.map_view._shield_ratio(s.model.enemies[0]))
	var start: float = 20.0
	if not state.family.is_empty():
		var last: float = sheet.cards[state.cards.size()-1].position.y
		start = last+Marks.FAMILIES[state.family].pitch
	var cursor := Vector2(0,start)
	var limit: float = s.enemy_inspector.size.x-sheet.position.x-10.0
	var textures: Dictionary = {"slow":Portraits.icon("ralentissement_24"),"mark":View.FX_MARK,"loot":View.FX_LOOT,"volatile":View.FX_VOLATILE}
	for index in range(mini(cards.size(),expected.size())):
		var card: Panel = cards[index]
		var effect: String = expected[index][0]
		var tint: Color = View.FX_BADGE_COLORS.get(effect,Color("9ee3ed"))
		var label: String = "%s, effet %s" % [key,effect]
		if cursor.x > 0.0 and cursor.x+card.size.x > limit: cursor = Vector2(0,cursor.y+26)
		check(card.position == cursor,"%s : en %s (%s)" % [label,cursor,card.position])
		var style: StyleBoxFlat = card.get_theme_stylebox("panel")
		check(style.bg_color == Color("172b27").lerp(tint,0.07) and style.border_color == Color("4a655a").lerp(tint,0.4) and style.border_width_top == 1 and style.corner_radius_top_left == 4,label+" : teintes de l'effet")
		var picture: TextureRect = card.get_children().filter(func(item: Node) -> bool: return item is TextureRect)[0]
		check(picture.texture == textures[effect] and picture.texture != null and Rect2(picture.position,picture.size) == Rect2(4,3,16,16) and picture.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR,label+" : pictogramme du plateau en (4, 3)")
		var labels: Array = card.get_children().filter(func(item: Node) -> bool: return item is Label)
		var name: Label = labels[0]
		var clock: Label = labels[1]
		var end: int = 27+width_of(name.text,card)
		check(name.text == Marks.EFFECT_WORDS[effect] and name.position == Vector2(23,0) and name.get_theme_color("font_color") == Color("e1e9e2") and name.get_theme_font_size("font_size") == 12,label+" : nom en 12 px")
		check(clock.text == "%d s" % expected[index][1] and clock.position == Vector2(end,0) and clock.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT and clock.get_theme_color("font_color") == tint.lightened(0.28),label+" : %s, aligné à droite (%s)" % [clock.text,expected[index][1]])
		check(card.size == Vector2(end+5+maxi(23,ceili(clock.get_theme_font("font").get_string_size(clock.text,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x)),22) and card.tooltip_text.is_empty() and card.mouse_filter == Control.MOUSE_FILTER_IGNORE,label+" : 22 px de haut")
		cursor.x += card.size.x+5.0
	var base: float = (212.0 if s.enemy_entry.visible else 190.0)+(0.0 if state.family.is_empty() else sheet.cards[maxi(0,state.cards.size()-1)].position.y)
	check(expected.is_empty() or s.enemy_inspector.size.y == maxf(base,sheet.position.y+cursor.y+29.0),"%s : bas de la fiche à 7 px sous les effets (%s)" % [key,s.enemy_inspector.size.y])

# ---------------------------------------------------------------- valeurs des maquettes
func verify_constants() -> void:
	check(Marks.RIGHT_MARGIN == 10.0 and Marks.TEXT_LINE == 20.0 and Marks.BOTTOM == 29.0,"Marge droite de 10 px, effets 20 px sous la ligne écrite, bas à 29 px")
	check(Marks.FAMILIES == {"traits":{"height":24.0,"gap":4.0,"pitch":28.0},"guard":{"height":22.0,"gap":5.0,"pitch":26.0},"drowned":{"height":22.0,"gap":5.0,"pitch":26.0},"revival":{"height":22.0,"gap":4.0,"pitch":26.0},"shield":{"height":24.0,"gap":5.0,"pitch":28.0},"effects":{"height":22.0,"gap":5.0,"pitch":26.0},"attacker":{"height":22.0,"gap":5.0,"pitch":26.0}},"Hauteur, écart et pas de repli de chaque maquette (attaquants des biomes : v0.310)")
	check(Marks.DROWNED_TONES == {"dry":["1b2926","406255","c4d2c8"],"heal":["18362a","507b56","d4edba"],"water":["192f34","4b6873","c3e2e4"],"curse":["28273a","646280","d3afe4"]},"Teintes de Gueule-de-Vase")
	check(Marks.EFFECT_WORDS == {"slow":"Ralenti","mark":"Marqué","loot":"Pillage","volatile":"Volatile"} and Marks.EFFECT_CLOCKS == {"slow":"slow_until","mark":"marked_until","loot":"loot_until","volatile":"volatile_until"},"Noms et échéances des effets")
	check(Marks.CURSE_TINT == Color("d3afe4") and Marks.ORIGIN_TINT == Color("8da799") and Marks.SLOW_TINT == Color("9ee3ed"),"Teintes de la malédiction, de l'origine et du ralentissement")
	check(Marks.number(4.0) == "4" and Marks.number(6.3) == "6,3" and Marks.number(47.16) == "47,16" and Marks.number(0.005) == "0,01","Format des nombres de l'inspecteur")
	var s = make_scene(0)
	check(Marks.number(6.333) == s._number(6.333) and Marks.number(12.5) == s._number(12.5),"Même format que la fiche")
	check(s.inspection_sheet.get_parent() == s.enemy_inspector and not s.inspection_sheet.visible and s.inspection_sheet.mouse_filter == Control.MOUSE_FILTER_IGNORE,"Cadres dans la fiche, cachés au départ")
	s.free()

# ---------------------------------------------------------------- familles et priorités (données)
func verify_status_data(side: int) -> void:
	var s = make_scene(side)
	var m = s.model
	var ordinary := foe(s,1,1,6.0)
	check(Marks.status(m,ordinary,[],0.0) == {"family":"","cards":[]},"%d : ennemi ordinaire, ligne écrite" % side)
	curse(s,ordinary)
	check(Marks.status(m,ordinary,[],0.0) == {"family":"","cards":[]},"%d : malédiction seule, ligne écrite sans cadre" % side)
	m.curses.clear()
	var champion := foe(s,2,1,6.0,["regen","galvanizing"])
	var state: Dictionary = Marks.status(m,champion,[],0.0)
	check(state.family == "traits" and state.cards == [Marks.card("Régénération","trait:regen",Model.Champions.COLORS.regen,Model.Champions.describe(["regen"])),Marks.card("Galvanisant","trait:galvanizing",Model.Champions.COLORS.galvanizing,Model.Champions.describe(["galvanizing"]))],"%d : traits dans l'ordre du modèle, règle au survol" % side)
	curse(s,champion)
	check(Marks.status(m,champion,[],0.0).cards[-1] == Marks.card("Maudit","curse",Color("d3afe4"),"Malédiction active.",false,-1.0,"curse"),"%d : « Maudit » à la suite des traits" % side)
	m.curses.clear()
	var guard := foe(s,3,Model.Banks.GUARD_TYPE,6.0,["haste"])
	check(Marks.status(m,guard,[{}],0.0).family == "traits","%d : une Gardienne championne garde la fiche des traits" % side)
	var armored := foe(s,4,1,6.0,["shield"])
	state = Marks.status(m,armored,[],0.4)
	check(state.family == "shield" and state.cards == [Marks.card("Bouclier · %s" % Marks.number(armored.shield),"trait:shield",Model.Champions.COLORS.shield,Model.Champions.describe(["shield"]),false,0.4)],"%d : champion au bouclier : réserve et jauge" % side)
	armored.shield = 0.004
	check(Marks.status(m,armored,[],0.01).cards[0].text == "Bouclier · < 0,01","%d : réserve sous 0,01" % side)
	armored.erase("shield")
	check(Marks.status(m,armored,[],0.0).cards[0] == Marks.card("Bouclier brisé","trait:shield",Model.Champions.COLORS.shield,Model.Champions.describe(["shield"]),true,-1.0),"%d : bouclier brisé, sans jauge" % side)
	var both := foe(s,5,1,6.0,["shield","revenant"])
	state = Marks.status(m,both,[],1.0)
	check(state.family == "shield" and state.cards.size() == 2 and state.cards[1] == Marks.card("Relève · 40 % PV","trait:revenant",Model.Champions.COLORS.revenant,Model.Champions.describe(["revenant"])),"%d : bouclier avant la relève" % side)
	both.risen = true
	check(Marks.status(m,both,[],1.0).cards[1] == Marks.card("Relève utilisée","trait:revenant",Model.Champions.COLORS.revenant,Model.Champions.describe(["revenant"]),true),"%d : relève utilisée" % side)
	var riser := foe(s,6,1,6.0,["regen","revenant"])
	check(Marks.status(m,riser,[],0.0).family == "revival" and Marks.status(m,riser,[],0.0).cards.map(func(entry: Dictionary) -> String: return entry.text) == ["Régénération","Relève · 40 % PV"],"%d : relève avant les traits" % side)
	var native := foe(s,7,Model.Revenant.TYPE,6.0)
	check(Marks.status(m,native,[],0.0) == {"family":"revival","cards":[Marks.card("Relève · 50 % PV","trait:revenant",Model.Champions.COLORS.revenant)]},"%d : Revenant de la Nécropole, 50 %% des PV" % side)
	var native_champion := foe(s,8,Model.Revenant.TYPE,6.0,["haste"])
	check(Marks.status(m,native_champion,[],0.0).cards.map(func(entry: Dictionary) -> String: return entry.text) == ["Relève · 50 % PV","Hâte"],"%d : Revenant champion, relève puis traits" % side)
	var lone := foe(s,9,Model.Banks.GUARD_TYPE,6.0)
	check(Marks.status(m,lone,[],0.0) == {"family":"guard","cards":[Marks.card("Aucun voisin protégé","guard_idle",Color("8da799"),"Aucun voisin à portée ne bénéficie de cette protection.")]},"%d : Gardienne seule" % side)
	state = Marks.status(m,lone,[{},{}],0.0)
	check(state.cards == [Marks.card("25 % absorbés","guard",Color("8da799"),"Part des dégâts des voisins que la Gardienne peut absorber."),Marks.card("2 protégés","allies",Color("8da799"),"Nombre d’attaquants protégés.")],"%d : part absorbée et voisins protégés" % side)
	check(Marks.status(m,lone,[{}],0.0).cards[1].text == "1 protégé","%d : un voisin, au singulier" % side)
	curse(s,lone)
	check(Marks.status(m,lone,[],0.0).cards[-1].text == "Maudite","%d : Gardienne maudite" % side)
	m.curses.clear()
	check(Marks.status(m,ordinary,[{}],0.0) == {"family":"guard","cards":[Marks.card("25 % des dégâts redirigés","guard",Color("8da799"),"Part des dégâts transférée à la Gardienne tant qu’elle tient.")]},"%d : voisin protégé" % side)
	ordinary.shield = 4.0
	state = Marks.status(m,ordinary,[],0.4)
	check(state.family == "shield" and state.cards == [Marks.card("Bouclier · 4","trait:shield",Model.Champions.COLORS.shield,"",false,0.4),Marks.card(Marks.origin(m,ordinary),"",Color("8da799"))],"%d : bouclier du Cor, puis l'origine" % side)
	check(Marks.status(m,ordinary,[{}],0.4).cards[1] == Marks.card("25 % des dégâts redirigés","guard",Color("8da799"),"Part des dégâts transférée à la Gardienne tant qu’elle tient."),"%d : bouclier du Cor sur un voisin protégé : la protection, dans son cadre (v0.329)" % side)
	lone.shield = 4.0
	check(Marks.status(m,lone,[],0.4).cards.map(func(entry: Dictionary) -> String: return entry.text) == ["Bouclier · 4","Aucun voisin protégé"],"%d : bouclier du Cor sur la Gardienne" % side)
	native.shield = 4.0
	check(Marks.status(m,native,[],0.4).cards.map(func(entry: Dictionary) -> String: return entry.text) == ["Bouclier · 4","Relève · 50 % PV"],"%d : bouclier du Cor sur le Revenant, sans origine" % side)
	ordinary.erase("shield")
	check(Marks.status(m,ordinary,[],0.0).family.is_empty(),"%d : bouclier du Cor épuisé : plus de cadre" % side)
	check(Marks.summary({"cards":[{"text":"A"},{"text":"B"}]}) == "A · B" and Marks.summary({"cards":[]}) == "","Résumé des cadres")
	note("données")
	s.free()

# ---------------------------------------------------------------- traits (b3ad0fbd)
func verify_traits(side: int) -> void:
	var s = make_scene(side)
	s.model.wave = 8
	for case in [[["shield"],false],[["regen","galvanizing"],true],[["colossus","armored"],false],[["haste"],true],[["plunderer","avenger"],true]]:
		var enemy := foe(s,10,1,6.0,case[0])
		enemy.hp *= 0.68
		s.model.enemies.assign([enemy])
		s.model.curses.clear()
		if case[1]: curse(s,enemy)
		check(hover(s,enemy),"%d : champion %s survolé" % [side,case[0]])
		if "shield" in case[0]: continue # bouclier : maquette d100ac1f, vue plus loin
		var expected: Array = case[0].map(func(id_trait: String) -> String: return Model.Champions.NAMES[id_trait])+(["Maudit"] if case[1] else [])
		check_sheet(s,"traits",expected,"%d : champion %s" % [side,case[0]])
	note("traits")
	# Toutes les paires de traits sans bouclier ni relève, maudites : une rangée qui tient dans la fiche.
	var rows: int = 0
	for a in range(Model.Champions.TRAITS.size()):
		for b in range(a+1,Model.Champions.TRAITS.size()):
			var pair: Array = [Model.Champions.TRAITS[a],Model.Champions.TRAITS[b]]
			if "shield" in pair or "revenant" in pair: continue
			var enemy := foe(s,11,1,6.0,pair)
			s.model.enemies.assign([enemy])
			curse(s,enemy)
			hover(s,enemy)
			rows += int(s.inspection_sheet.cards.all(func(card: Panel) -> bool: return card.position.y == 0.0))
	check(rows == 45,"%d : 45 paires de traits maudites sur une rangée (%d)" % [side,rows])
	s.free()

# ---------------------------------------------------------------- Gardienne (b5f5a18b)
func verify_guardian(side: int) -> void:
	var s = make_scene(side)
	s.model.wave = 4
	var guard := foe(s,34,8,8.0)
	var target := foe(s,35,1,9.65)
	var neighbor := foe(s,36,2,6.45)
	s.model.enemies.assign([guard,target,neighbor])
	check(hover(s,guard),"%d : Gardienne survolée" % side)
	check_sheet(s,"guard",["25 % absorbés","2 protégés"],"%d : Gardienne et deux voisins" % side)
	curse(s,guard)
	hover(s,guard)
	check_sheet(s,"guard",["25 % absorbés","2 protégés","Maudite"],"%d : Gardienne maudite" % side)
	curse(s,target)
	check(hover(s,target),"%d : voisin survolé" % side)
	check_sheet(s,"guard",["25 % des dégâts redirigés","Maudit"],"%d : voisin protégé et maudit" % side)
	s.model.curses.clear()
	guard.hp = 0.0
	hover(s,target)
	check(s.enemy_status.visible and not s.inspection_sheet.visible and s.enemy_status.text == Marks.origin(s.model,target),"%d : lien rompu, retour à la ligne écrite" % side)
	guard.hp = guard.max_hp
	s.model.enemies.assign([guard])
	hover(s,guard)
	check_sheet(s,"guard",["Aucun voisin protégé"],"%d : Gardienne seule" % side)
	note("Gardienne")
	s.free()

# ---------------------------------------------------------------- Gueule-de-Vase (7055ce9e)
func verify_drowned(side: int) -> void:
	var m := Model.new(true,Model.Maps.for_id("marsh_stagnant"))
	check(m.configure_wave_set("marsh_drowned") and m.configure_enemy_hp(150),"Eaux Mortes")
	var s = make_scene(side,m)
	m.wave = 2
	var enemy: Dictionary = Model.make_enemy(40,Model.Drowned.TYPE,0.0,side,150)
	enemy.hp = 75.0
	m.enemies.assign([enemy])
	var patch: Dictionary = m.map_definition.flooded[0]
	m.elapsed = (float(patch.from)-0.25)/enemy.speed
	m._update_positions()
	check(hover(s,enemy) and not m.enemy_in_water(enemy),"%d : Gueule-de-Vase au sec" % side)
	check_sheet(s,"drowned",["Au sec · Soin inactif"],"%d : au sec" % side)
	m.elapsed = (float(patch.from)+1.5)/enemy.speed
	m._update_positions()
	curse(s,enemy)
	check(hover(s,enemy),"%d : Gueule-de-Vase survolée dans l'eau" % side)
	check(m.enemy_in_water(enemy) and enemy.hp < enemy.max_hp,"%d : dans l'eau, blessée" % side)
	check_sheet(s,"drowned",["Régénère · 5 % des PV max./s","Maudit"],"%d : régénère, maudite" % side)
	m.curses.clear()
	enemy.hp = enemy.max_hp-0.1
	m.elapsed += 0.4
	m._update_positions()
	hover(s,enemy)
	check(enemy.hp == enemy.max_hp,"%d : PV au maximum" % side)
	check_sheet(s,"drowned",["Dans l’eau · PV au max."],"%d : dans l'eau, pleine vie" % side)
	m.elapsed = (float(patch.to)+0.35)/enemy.speed
	m._update_positions()
	hover(s,enemy)
	check_sheet(s,"drowned",["Au sec · Soin inactif"],"%d : sortie de l'eau" % side)
	var wolf: Dictionary = Model.make_enemy(41,0,0.0,side,150)
	wolf.distance = float(patch.from)+1.5
	m.enemies.assign([wolf])
	hover(s,wolf)
	check(s.enemy_status.visible and not s.inspection_sheet.visible,"%d : un loup dans l'eau garde sa ligne écrite" % side)
	note("Gueule-de-Vase")
	s.free()

# ---------------------------------------------------------------- relève (3a40a7e1)
func kill(m, enemy: Dictionary) -> void:
	var survivors: Array[Dictionary] = []
	var blasts: Array[Dictionary] = []
	enemy.hp = 0.0
	m._settle_enemy(enemy,survivors,blasts)
	m.enemies.assign(survivors)

func verify_revival(side: int) -> void:
	var m := map_model(191)
	var s = make_scene(side,m)
	m.wave = 4
	var enemy := foe(s,40,Model.Revenant.TYPE,6.5)
	m.enemies.assign([enemy])
	check(hover(s,enemy),"%d : Revenant survolé" % side)
	check_sheet(s,"revival",["Relève · 50 % PV"],"%d : Revenant prêt à se relever" % side)
	var before: String = snapshot(s)
	s._update_interface()
	check(snapshot(s) == before,"%d : la fiche ne change pas la partie" % side)
	kill(m,enemy)
	m.elapsed += 0.25
	check(enemy.risen and hover(s,enemy),"%d : Revenant relevé" % side)
	check_sheet(s,"revival",["Relève utilisée"],"%d : relève utilisée" % side)
	kill(m,enemy)
	s._update_interface()
	check(not s.enemy_inspector.visible,"%d : fiche fermée à la seconde chute" % side)
	m.wave = 8
	enemy = foe(s,43,1,6.5,["regen","revenant"])
	m.enemies.assign([enemy])
	curse(s,enemy)
	hover(s,enemy)
	check_sheet(s,"revival",["Régénération","Relève · 40 % PV","Maudit"],"%d : champion qui se relève, replié" % side)
	check(s.inspection_sheet.cards[2].position == Vector2(0,26),"%d : « Maudit » sur la rangée suivante, 26 px plus bas" % side)
	check(s.enemy_inspector.size.y == 216.0,"%d : fiche agrandie de 26 px" % side)
	for trait_id in Model.Champions.TRAITS:
		if trait_id in ["revenant","shield"]: continue
		for spent in [false,true]:
			enemy = foe(s,44,1,6.5,[trait_id,"revenant"])
			enemy.risen = spent
			m.enemies.assign([enemy])
			curse(s,enemy)
			hover(s,enemy)
			check_sheet(s,"revival",[Model.Champions.NAMES[trait_id],"Relève utilisée" if spent else "Relève · 40 % PV","Maudit"],"%d : %s et relève %s" % [side,trait_id,"utilisée" if spent else "prête"])
	note("relève")
	s.free()

# ---------------------------------------------------------------- bouclier (d100ac1f)
func verify_shield(side: int) -> void:
	var m := map_model(91)
	var s = make_scene(side,m)
	m.wave = 8
	var enemy := foe(s,40,1,6.5)
	m.enemies.assign([enemy])
	check(hover(s,enemy) and s.enemy_status.visible and not s.inspection_sheet.visible,"%d : sans bouclier, ligne écrite" % side)
	m.elapsed = float(m.combat_affix.interval)
	m._biome_affix_pulses()
	check(is_equal_approx(enemy.shield,enemy.max_hp*0.1),"%d : impulsion du Cor d'alarme" % side)
	hover(s,enemy)
	check_sheet(s,"shield",["Bouclier · %s" % Marks.number(enemy.shield),Marks.origin(m,enemy)],"%d : bouclier du Cor" % side)
	check(s.inspection_sheet.cards[0].get_children().filter(func(item: Node) -> bool: return item is ColorRect).size() == 2,"%d : jauge pleine" % side)
	var hp: float = enemy.hp
	m._apply_damage({enemy.id:enemy.shield+1.0})
	check(not enemy.has("shield") and enemy.hp == hp-1.0,"%d : bouclier du Cor rompu" % side)
	hover(s,enemy)
	check(s.enemy_status.visible and not s.inspection_sheet.visible,"%d : bouclier du Cor épuisé, plus de cadre" % side)
	m._make_champion(enemy,["shield","revenant"])
	curse(s,enemy)
	hover(s,enemy)
	check_sheet(s,"shield",["Bouclier · %s" % Marks.number(enemy.shield),"Relève · 40 % PV","Maudit"],"%d : champion, bouclier plein" % side)
	hp = enemy.hp
	m._apply_damage({enemy.id:enemy.shield*0.65})
	check(enemy.hp == hp and is_equal_approx(enemy.shield,hp*0.3*0.35),"%d : bouclier entamé avant les PV" % side)
	hover(s,enemy)
	check_sheet(s,"shield",["Bouclier · %s" % Marks.number(enemy.shield),"Relève · 40 % PV","Maudit"],"%d : bouclier entamé" % side)
	var gold: Array = s.inspection_sheet.cards[0].get_children().filter(func(item: Node) -> bool: return item is ColorRect)
	check(gold.size() == 2 and gold[1].size.x == roundf(38*0.35),"%d : jauge à 35 %%" % side)
	m._apply_damage({enemy.id:enemy.shield+1.0})
	hover(s,enemy)
	check_sheet(s,"shield",["Bouclier brisé","Relève · 40 % PV","Maudit"],"%d : bouclier brisé" % side)
	enemy.shield = 1234.56 # réserve longue : la relève passe à la rangée suivante
	hover(s,enemy)
	check_sheet(s,"shield",["Bouclier · 1234,56","Relève · 40 % PV","Maudit"],"%d : réserve longue" % side)
	check(s.inspection_sheet.cards[1].position == Vector2(0,28) and s.enemy_inspector.size.y == 218.0,"%d : rangée suivante 28 px plus bas, fiche agrandie d'autant" % side)
	note("bouclier")
	s.free()

# ---------------------------------------------------------------- effets temporaires (7ae98509)
func effect_shot(type: int, id: int, effect: String = "") -> Dictionary:
	var result := {"time":5.0,"slot":2,"type":type,"target_id":id,"from":Vector2(3,2),"to":Vector2(6,3),"secondary":[],"radius":0.0}
	if not effect.is_empty(): result[effect] = "new"
	return result

func verify_effects(side: int) -> void:
	var s = make_scene(side)
	var m = s.model
	m.wave = 4
	var enemy: Dictionary = Model.make_enemy(40,1,0.0,side,100)
	enemy.distance = 6.5
	m.enemies.assign([enemy])
	m.elapsed = 5.0
	m._slow_enemy(enemy,2.4)
	enemy.marked_until = 8.0
	enemy.loot_until = 9.0
	enemy.volatile_until = 10.0
	m.shots.assign([effect_shot(View.FROST_TYPE,enemy.id),effect_shot(31,enemy.id,"mark"),effect_shot(View.PILLAGER_TYPE,enemy.id,"loot"),effect_shot(View.VIAL_TYPE,enemy.id,"volatile")])
	for case in [[5.1,[]],[5.35,[["mark",3]]],[5.7,[["slow",2],["mark",3],["loot",4],["volatile",5]]],[8.25,[["loot",1],["volatile",2]]],[10.1,[]]]:
		m.elapsed = case[0]
		if case[0] == 8.25: m._end_slows()
		var key: String = "%d : effets à %.2f s" % [side,case[0]]
		check(hover(s,enemy),key+" : survolé")
		check(Marks.effects(m,s.map_view,enemy) == case[1].map(func(entry: Array) -> Dictionary: return {"key":entry[0],"seconds":entry[1]}),key+" : effets lus (%s)" % [Marks.effects(m,s.map_view,enemy)])
		check(s.enemy_status.visible and s.enemy_status.text == Marks.origin(m,enemy),key+" : ligne écrite gardée")
		check(s.inspection_sheet.visible == not case[1].is_empty(),key+" : cadres seulement avec un effet")
		check_effects(s,case[1],key)
		if case[1].size() == 4: check(s.inspection_sheet.cards[2].position == Vector2(0,46) and s.enemy_inspector.size.y == 235.0,key+" : deux effets par rangée, fiche de 235 px")
		if case[1].is_empty(): check(s.enemy_inspector.size.y == 190.0,key+" : fiche à sa taille")
	note("effets")
	s.free()

# ---------------------------------------------------------------- statuts et effets ensemble
func verify_combined(side: int) -> void:
	var s = make_scene(side)
	var m = s.model
	m.wave = 8
	var enemy := foe(s,50,1,6.5,["regen","galvanizing"])
	m.enemies.assign([enemy])
	curse(s,enemy)
	m.elapsed = 5.0
	enemy.marked_until = 9.0
	enemy.volatile_until = 9.5
	hover(s,enemy)
	check_sheet(s,"traits",["Régénération","Galvanisant","Maudit"],"%d : traits et effets" % side)
	check_effects(s,[["mark",4],["volatile",5]],"%d : effets sous les traits" % side)
	check(s.inspection_sheet.cards[3].position == Vector2(0,28),"%d : effets une rangée de traits plus bas" % side)
	m._slow_enemy(enemy,3.0)
	enemy.loot_until = 8.0
	hover(s,enemy)
	check_effects(s,[["slow",3],["mark",4],["loot",3],["volatile",5]],"%d : quatre effets sous les traits" % side)
	var lone := foe(s,51,Model.Banks.GUARD_TYPE,6.5)
	lone.marked_until = 9.0
	m.enemies.assign([lone])
	m.curses.clear()
	hover(s,lone)
	check_sheet(s,"guard",["Aucun voisin protégé"],"%d : Gardienne marquée" % side)
	check_effects(s,[["mark",4]],"%d : marque sous la Gardienne" % side)
	check(s.inspection_sheet.cards[1].position == Vector2(0,26) and s.enemy_inspector.size.y == 160.0+26.0+29.0,"%d : effets 26 px sous la rangée de la Gardienne" % side)
	note("ensemble")
	s.free()

# ---------------------------------------------------------------- carte à plusieurs entrées
func verify_entry(side: int) -> void:
	var number: int = 0
	for candidate in range(1,201):
		var definition = Catalogue.definition(candidate)
		if not Model.new(true,Model.Maps.for_id(str(definition.map_id))).routes.is_empty():
			number = candidate
			break
	check(number > 0,"Une mission à plusieurs entrées")
	var s = make_scene(side,map_model(number))
	var m = s.model
	m.wave = 8
	var enemy := foe(s,60,1,4.0,["shield","revenant"])
	m.enemies.assign([enemy])
	curse(s,enemy)
	check(hover(s,enemy) and s.enemy_entry.visible,"%d : mission %d, entrée affichée" % [side,number])
	check(s.inspection_sheet.position == Vector2(14,182) and s.enemy_status.position == Vector2(14,182),"%d : cadres sous la ligne de l'entrée" % side)
	check_sheet(s,"shield",["Bouclier · %s" % Marks.number(enemy.shield),"Relève · 40 % PV","Maudit"],"%d : bouclier avec l'entrée" % side)
	check(s.enemy_entry.visible and s.enemy_entry.position.y == 160.0,"%d : ligne de l'entrée gardée" % side)
	note("entrée")
	s.free()

# ---------------------------------------------------------------- reconstruction et fiches successives
func verify_refresh(side: int) -> void:
	var s = make_scene(side)
	var m = s.model
	m.wave = 8
	var champion := foe(s,70,1,6.0,["regen","galvanizing"])
	var plain := foe(s,71,2,9.0)
	m.enemies.assign([champion,plain])
	hover(s,champion)
	var first: Panel = s.inspection_sheet.cards[0]
	s._update_interface()
	check(is_instance_valid(first) and s.inspection_sheet.cards[0] == first,"%d : cadres gardés tant que rien ne change" % side)
	curse(s,champion)
	s._update_interface()
	check(not is_instance_valid(first) and texts(s) == ["Régénération","Galvanisant","Maudit"],"%d : cadres refaits quand le statut change" % side)
	hover(s,plain)
	check(s.enemy_status.visible and not s.inspection_sheet.visible and s.inspection_sheet.cards.is_empty() and s.enemy_inspector.size.y == 190.0,"%d : ennemi ordinaire ensuite, ligne écrite et fiche à sa taille" % side)
	hover(s,champion)
	check(s.inspection_sheet.visible and texts(s).size() == 3,"%d : retour au champion" % side)
	s.inspection_pointer = Vector2(30,60)
	s._update_interface()
	check(not s.enemy_inspector.visible and s.map_view.inspected_enemy_id == -1,"%d : hors des ennemis, fiche fermée" % side)
	note("reconstruction")
	s.free()
