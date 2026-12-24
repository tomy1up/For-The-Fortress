extends SceneTree
## Prévision de vague (v0.311) : maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026.
## - Capacités des attaquants des biomes (28e99ec5) : « Charge », « 2 Braises », « Vitesse ×2 » (seulement avec la Tempête de sable),
##   « Sous terre », « Vole 20 or », au bord droit de la ligne, après la menace ; pictogramme seul si la place manque.
## - Chronologie des groupes (fa26ce63) : dès deux groupes, une piste d'apparition par ligne sur une échelle commune libellée à la vitesse choisie.
## - Survol croisé (6c76c7ec) : une puce cible son trajet ; un groupe ou un cartouche du plateau remplit les puces de ses entrées.
## Valeurs écrites telles quelles d'après les maquettes ; prévisions réelles des 200 missions. Rendu seulement : la partie ne change pas.
## v0.320 (maquette 89d760cc, acceptée le 9 décembre 2026) : même cadre pour la Gardienne (« Protège », bouclier dessiné), Gueule-de-Vase
## (« Soin · eau ») et le Revenant (« Relève », pictogramme du trait) ; détails du bouclier dans test_marks_v320.gd.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Marks = preload("res://scripts/forecast_marks.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const A = Model.Attackers
const ROW_WIDTH := 282.0
## Repère attendu par profil : texte, pictogramme et teinte de la maquette 28e99ec5.
const EXPECTED := {
	13:["Charge","si_rapides_16","edd8a8"],
	14:["2 Braises","explosion_mort_24","edb38d"],
	16:["Vitesse ×2","sandstorm","eccf9a"],
	17:["Sous terre","biome_mines_24","c6bdf0"],
	18:["Vole 20 or","or_16","edcf88"],
	8:["Protège","","bde4e9"],
	9:["Soin · eau","soin_24","c4e6ad"],
	12:["Relève","revenant","d3afe4"],
}
## Règle de la ligne au survol, pour les profils qui ne sont pas des attaquants des biomes.
const RULE_TEXT := {8:"Gardienne : encaisse 25 %",9:"Gueule-de-Vase : régénère",12:"Revenant : attaquant neutre qui se relève"}
const FILLED_INK := Color("10271f")
var checks: int = 0
var failures: int = 0
var breaths: int = 0
var tally: Dictionary = {}

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func note(key: String) -> void:
	tally[key] = tally.get(key,0)+1

func _initialize() -> void: call_deferred("run")

## Une image de temps en temps : le lanceur n'en accorde que 120 à une suite.
func breathe() -> void:
	breaths += 1
	if breaths%10 == 0: await process_frame

func run() -> void:
	root.size = Vector2i(1280,800)
	verify_constants()
	verify_helpers()
	verify_place()
	for side in range(2):
		verify_abilities(side)
		verify_timeline(side)
		verify_focus(side)
		verify_combined(side)
	await verify_sweep()
	for key in ["ability_13","ability_14","ability_16","ability_17","ability_18","ability_8","ability_9","ability_12","scorpion_calm","timeline","single","icon_only","filled_chip","filled_group","filled_map","split_track","title_over_scale"]:
		check(tally.get(key,0) > 0,"Cas rencontré : "+key)
	print("Cas rencontrés : ",tally)
	print("FORECAST_MARKS_V311_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
## Mission telle que la campagne la lance (renforts, affixe, attaquants rappelés), vague en préparation.
func scene(side: int, number: int, wave: int, difficulty: int = 0, affix: bool = true) -> Node:
	var runtime: Dictionary = Catalogue.runtime(Catalogue.id_for(number,difficulty))
	var m := Model.new(true,Model.Maps.for_id(runtime.map_id))
	check(m.configure_wave_set(runtime.get("wave_set_id","ford")),"Vagues de la mission %d" % number)
	if affix: check(m.configure_combat_affix(runtime.get("combat_affix",{})),"Affixe de la mission %d" % number)
	check(m.configure_enemy_hp(Catalogue.faction_hp_percent(number,side,difficulty)) and m.configure_difficulty(difficulty),"PV et difficulté de la mission %d" % number)
	check(m.configure_wave_reinforcements(Catalogue.wave_reinforcements(number,side)) and m.configure_recalled_affix(Catalogue.recalled_affix(number,difficulty)) and m.configure_recalled_attackers(Catalogue.recalled_attackers(number,difficulty)),"Renforts de la mission %d" % number)
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	m.wave = wave
	s._update_wave_forecast(Vector2.ZERO)
	check(s.forecast_panel.visible,"Mission %d, vague %d : prévision affichée" % [number,wave])
	return s

func snapshot(s: Node) -> String:
	var m = s.model
	return var_to_str([s.forecast_data,m.phase,m.gold,m.fortress_hp,m.enemies,m.defenders,m.rng.state,m.spawn_schedule,m.wave,m.elapsed])

func row_of(s: Node, type: int) -> int:
	for index in range(s.forecast_data.groups.size()):
		if int(s.forecast_data.groups[index].type) == type: return index
	return -1

func text_width(label: Label, text: String, size: int) -> float:
	return label.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

func expected_icon(type: int) -> Texture2D:
	return Portraits.affix("sandstorm") if type == A.SCORPION else Portraits.icon(EXPECTED[type][1])

## Pictogramme attendu : aucun pour la Gardienne (bouclier dessiné), découpe de la planche des traits pour le Revenant.
func same_icon(texture: Texture2D, type: int) -> bool:
	if type == Model.Banks.GUARD_TYPE: return texture == null
	if type == Model.Revenant.TYPE:
		return texture is AtlasTexture and texture.atlas == View.CHAMPION_TRAITS_TEXTURE and texture.region == Rect2(Model.Champions.TRAITS.find("revenant")*View.CHAMPION_ICON_STEP,0,View.CHAMPION_ICON_SIZE,View.CHAMPION_ICON_SIZE)
	return texture == expected_icon(type) and texture != null

# ---------------------------------------------------------------- constantes et outils de forecast_marks
func verify_constants() -> void:
	check(Marks.ABILITY_TOP == 20.0 and Marks.ABILITY_HEIGHT == 18.0 and Marks.ABILITY_TEXT_X == 20.0 and Marks.ABILITY_PADDING == 26.0,"Capacités : cadre de 18 px à y = 20, texte à x = 20, 26 px autour du texte")
	check(Marks.ABILITY_ICON_ONLY == 20.0 and Marks.ABILITY_CLEARANCE == 6.0 and Marks.ABILITY_FONT == 10 and Marks.THREAT_FONT == 12,"Capacités : pictogramme seul en 20 px, 6 px après la menace, texte en 10 px")
	check(Marks.ABILITY_ICON == Rect2(3,2,14,14),"Capacités : pictogramme 14 × 14 en (3, 2)")
	check(Marks.ABILITY_BASE == ["172b26","3d594f"] and Marks.ABILITY_MIX == [0.10,0.35],"Capacités : fond et bord de base, 10 % et 35 % de la teinte")
	for type in EXPECTED: check(Color(str(Marks.ABILITY_TINTS[type])) == Color(EXPECTED[type][2]),"Teinte du profil %d" % type)
	check(Marks.ABILITY_TINTS.size() == 8,"Huit teintes de capacité : cinq attaquants des biomes, trois de la v0.320")
	check(Marks.SCALE_STEP == 5.0 and Marks.SCALE_LABEL == Rect2(64,28,227,13) and Marks.SCALE_FONT == 10 and Marks.SCALE_INK == Color("a8c0b5"),"Échelle : pas de 5 s, libellé 10 px en (64, 28), 227 × 13")
	check(Marks.TRACK == Rect2(51,0,229,4) and Marks.TRACK_BED == Color("2d4740") and Marks.TRACK_LIGHT == Color("f0deaa") and Marks.TRACK_LIGHTEN == 0.38 and Marks.MARK == 4.0,"Pistes : 229 × 4 à x = 51, fond 2d4740, couleur éclaircie de 38 % vers f0deaa")
	check(Marks.CHIP_LIGHTEN == 0.20 and Marks.CHIP_INK == FILLED_INK,"Survol : filet éclairci de 20 %, texte 10271f")
	check(A.EMBERS == 2 and A.STORM_RATE == 1.0 and A.CRAB_THEFT == 20,"Montants des repères lus dans le modèle : 2 Braises, vitesse ×2, 20 or")

func verify_helpers() -> void:
	var m := Model.new(true,Model.Maps.for_id(Catalogue.runtime(Catalogue.id_for(111,0)).map_id))
	check(m.configure_combat_affix(Catalogue.runtime(Catalogue.id_for(111,0)).get("combat_affix",{})) and m.storm_enabled(),"Mission 111 : Tempête de sable")
	for type in range(19):
		var entry: Dictionary = Marks.ability(m,type)
		if not EXPECTED.has(type):
			check(entry.is_empty(),"Profil %d : aucun repère" % type)
			continue
		check(entry.text == EXPECTED[type][0] and same_icon(entry.icon,type) and entry.tint == Color(EXPECTED[type][2]) and entry.shield == (type == Model.Banks.GUARD_TYPE),"Profil %d : %s" % [type,EXPECTED[type][0]])
	var calm := Model.new(true,Model.Maps.for_id(Catalogue.runtime(Catalogue.id_for(111,0)).map_id))
	check(not calm.storm_enabled() and Marks.ability(calm,A.SCORPION).is_empty() and Marks.ability(calm,A.CRAB).text == "Vole 20 or","Sans Tempête de sable : pas de repère du Scorpion, les autres restent")
	for pair in [[[],5.0],[[0.0],5.0],[[4.9],5.0],[[5.0],5.0],[[5.01],10.0],[[17.5,3.0],20.0],[[0.0,39.2],40.0]]:
		var groups: Array = pair[0].map(func(last: float) -> Dictionary: return {"first_at":0.0,"last_at":last})
		check(Marks.scale_end(groups) == pair[1],"Échelle de %s : %s s" % [pair[0],pair[1]])
	var two: Array = [{"first_at":0.0,"last_at":17.5},{"first_at":2.0,"last_at":2.0}]
	check(Marks.scale_text(two,1.0) == "Apparitions · 0–20 s" and Marks.scale_text(two,2.0) == "Apparitions · 0–10 s" and Marks.scale_text(two,10.0) == "Apparitions · 0–2 s","Libellé de l'échelle aux trois vitesses")
	check(Marks.scale_text([{"first_at":0.0,"last_at":7.0}],2.0) == "Apparitions · 0–5 s" and Marks.scale_text([{"first_at":0.0,"last_at":17.0}],2.0) == "Apparitions · 0–10 s" and Marks.scale_text([{"first_at":0.0,"last_at":22.0}],2.0) == "Apparitions · 0–12,5 s","Demi-secondes au format de la prévision")
	check([5.0,10.0,15.0,20.0,25.0,35.0].map(func(last: float) -> String: return Marks.scale_text([{"first_at":0.0,"last_at":last}],1.5)) == ["3,5","6,5","10","13,5","16,5","23,5"].map(func(text: String) -> String: return "Apparitions · 0–%s s" % text),"À la vitesse minimale ×1,5 : demi-seconde la plus proche, jamais de centièmes")
	check(Marks.span({"first_at":0.0,"last_at":20.0},20.0) == Vector2(0,225) and Marks.span({"first_at":2.0,"last_at":2.0},20.0) == Vector2(23,23) and Marks.span({"first_at":5.0,"last_at":17.5},20.0) == Vector2(56,197),"Positions sur la piste : 0 à 225 px")
	check(Marks.track_color(3) == View.enemy_color(3).lerp(Color("f0deaa"),0.38),"Couleur d'une piste")

## Place du repère dans une ligne, indépendamment de la partie : cadre entier, pictogramme seul, rien.
func verify_place() -> void:
	var row := Control.new()
	row.size = Vector2(ROW_WIDTH,40)
	root.add_child(row)
	var threat := Label.new()
	threat.add_theme_font_size_override("font_size",12)
	threat.position = Vector2(162,22)
	row.add_child(threat)
	var card := Marks.Ability.new()
	row.add_child(card)
	check(not card.visible and card.mouse_filter == Control.MOUSE_FILTER_IGNORE,"Repère caché à la création, transparent à la souris")
	var entry: Dictionary = {"text":"Vole 20 or","icon":Portraits.icon("or_16"),"tint":Color("edcf88")}
	var full: float = 26.0+ceilf(text_width(card.text,"Vole 20 or",10))
	for case in [["−1 PV","full"],["−1 PV · Défaite","icon"],["−10 PV · Défaite","?"],["−10 PV · Défaite · Défaite","none"]]:
		threat.text = case[0]
		var end: float = 162.0+text_width(threat,case[0],12)
		var room: float = ROW_WIDTH-end-6.0
		card.place(entry,A.CRAB,ROW_WIDTH,threat)
		var kind: String = "full" if full <= room else "icon" if 20.0 <= room else "none"
		if case[1] != "?": check(kind == case[1],"Menace « %s » : cas %s" % [case[0],case[1]])
		note("place_"+kind)
		check(card.visible == (kind != "none"),"Menace « %s » : repère %s" % [case[0],"affiché" if kind != "none" else "retiré"])
		if kind == "none": continue
		var width: float = full if kind == "full" else 20.0
		check(card.size == Vector2(width,18) and card.position == Vector2(ROW_WIDTH-width,20) and card.text.visible == (kind == "full"),"Menace « %s » : cadre de %d px" % [case[0],width])
		check(card.position.x >= end+6.0,"Menace « %s » : 6 px au moins après la menace" % case[0])
	check(tally.get("place_icon",0) > 0,"Un cas de pictogramme seul")
	card.place({},A.CRAB,ROW_WIDTH,threat)
	check(not card.visible,"Sans capacité : repère retiré")
	row.free()

# ---------------------------------------------------------------- capacités dans la prévision réelle
func check_card(s: Node, index: int, tag: String) -> void:
	var group: Dictionary = s.forecast_data.groups[index]
	var type: int = int(group.type)
	var card = s.forecast_abilities[index]
	var row: Control = s.forecast_rows[index]
	var threat: Label = s.forecast_threats[index]
	check(card.get_parent() == row and row.size.x == ROW_WIDTH,tag+" : repère dans sa ligne de 282 px")
	var expected: Array = EXPECTED.get(type,[])
	if type == A.SCORPION and not s.model.storm_enabled():
		expected = []
		note("scorpion_calm")
	if expected.is_empty():
		check(not card.visible,tag+" : aucun repère pour le profil %d" % type)
		return
	var full: float = 26.0+ceilf(text_width(card.text,expected[0],10))
	var end: float = threat.position.x+text_width(threat,threat.text,12)
	var room: float = ROW_WIDTH-end-6.0
	var width: float = full if full <= room else 20.0
	check(card.visible == (width <= room),tag+" : repère %s" % ("affiché" if width <= room else "retiré faute de place"))
	if not card.visible: return
	note("ability_%d" % type)
	if width < full: note("icon_only")
	var tint := Color(expected[2])
	check(card.position == Vector2(ROW_WIDTH-width,20) and card.size == Vector2(width,18),tag+" : cadre de %d × 18 au bord droit, y = 20" % width)
	check(card.position.x >= end+6.0,tag+" : 6 px au moins après la menace « %s »" % threat.text)
	check(card.position.y+card.size.y < 39.0,tag+" : au-dessus des puces d'entrée")
	check(card.text.visible == (width == full) and card.text.text == expected[0],tag+" : « %s »%s" % [expected[0],"" if width == full else " (pictogramme seul)"])
	check(card.text.get_theme_color("font_color") == tint and card.text.get_theme_font_size("font_size") == 10 and card.text.position == Vector2(20,0) and card.text.vertical_alignment == VERTICAL_ALIGNMENT_CENTER,tag+" : texte 10 px à x = 20, teinte %s" % expected[2])
	check(same_icon(card.icon.texture,type) and card.icon.position == Vector2(3,2) and card.icon.size == Vector2(14,14),tag+" : pictogramme %s en 14 × 14" % expected[1])
	check(card.shield.size() == 3 and card.shield.all(func(part: Node2D) -> bool: return part.visible == (type == Model.Banks.GUARD_TYPE)),tag+" : bouclier %s" % ("dessiné" if type == Model.Banks.GUARD_TYPE else "masqué"))
	check(card.icon.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR and card.icon.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED and card.icon.expand_mode == TextureRect.EXPAND_IGNORE_SIZE,tag+" : pictogramme lissé et centré")
	var style: StyleBoxFlat = card.get_theme_stylebox("panel")
	check(style.bg_color == Color("172b26").lerp(tint,0.10) and style.border_color == Color("3d594f").lerp(tint,0.35),tag+" : fond et bord teintés")
	check(style.border_width_left == 1 and style.border_width_top == 1 and style.border_width_right == 1 and style.border_width_bottom == 1 and style.corner_radius_top_left == 4 and style.corner_radius_bottom_right == 4,tag+" : bord de 1 px, coins de 4 px")
	check(card.mouse_filter == Control.MOUSE_FILTER_IGNORE and card.text.mouse_filter == Control.MOUSE_FILTER_IGNORE and card.icon.mouse_filter == Control.MOUSE_FILTER_IGNORE,tag+" : le survol reste à la ligne")
	check(row.tooltip_text.contains(A.RULES[type] if A.RULES.has(type) else RULE_TEXT[type]),tag+" : règle complète au survol")

func check_rows(s: Node, tag: String) -> void:
	for index in range(s.forecast_rows.size()):
		if index < s.forecast_data.groups.size(): check_card(s,index,tag+", ligne %d" % (index+1))
		else: check(not s.forecast_abilities[index].visible and not s.forecast_tracks[index].visible,tag+", ligne %d cachée : rien" % (index+1))

func verify_abilities(side: int) -> void:
	for info in [[1,1,0],[31,3,A.IBEX],[71,4,A.GOLEM],[111,4,A.SCORPION],[131,4,A.MOLE],[171,4,A.CRAB]]:
		var s = scene(side,info[0],info[1])
		var tag := "Camp %d, mission %d, vague %d" % [side,info[0],info[1]]
		var before := snapshot(s)
		check_rows(s,tag)
		var visible: Array = s.forecast_abilities.filter(func(card) -> bool: return card.visible)
		if info[2] == 0: check(visible.is_empty(),tag+" : témoin sans repère")
		else:
			var index: int = row_of(s,info[2])
			check(index >= 0 and visible.size() == 1 and visible[0] == s.forecast_abilities[index] and s.forecast_abilities[index].text.visible,tag+" : un repère entier, sur la ligne du profil %d" % info[2])
		if info[2] == A.CRAB:
			var hp: int = s.model.fortress_hp
			s.model.fortress_hp = 1
			s._update_wave_forecast(Vector2.ZERO)
			var index: int = row_of(s,A.CRAB)
			check(s.forecast_threats[index].text.ends_with("· Défaite"),tag+", 1 PV : menace fatale écrite en entier")
			check(s.forecast_abilities[index].visible and not s.forecast_abilities[index].text.visible and s.forecast_abilities[index].size.x == 20.0,tag+", 1 PV : pictogramme seul du Crabe")
			check_rows(s,tag+", 1 PV")
			s.model.fortress_hp = hp
			s._update_wave_forecast(Vector2.ZERO)
			check(s.forecast_abilities[index].text.visible and s.forecast_abilities[index].size.x > 20.0,tag+" : cadre entier revenu avec la forteresse")
		check(snapshot(s) == before,tag+" : partie inchangée")
		s.free()
	var calm = scene(side,111,4,0,false)
	check(not calm.model.storm_enabled() and row_of(calm,A.SCORPION) >= 0 and not calm.forecast_abilities[row_of(calm,A.SCORPION)].visible,"Camp %d, mission 111 sans Tempête de sable : pas de repère du Scorpion" % side)
	check_rows(calm,"Camp %d, mission 111 sans tempête" % side)
	calm.free()

# ---------------------------------------------------------------- chronologie
func check_tracks(s: Node, tag: String) -> void:
	var groups: Array = s.forecast_data.groups
	var several: bool = groups.size() > 1
	check(s.forecast_scale.visible == several,tag+" : échelle %s" % ("affichée" if several else "absente avec un seul groupe"))
	for index in range(s.forecast_rows.size()):
		if index >= groups.size() or not several: check(not s.forecast_tracks[index].visible,tag+", ligne %d : pas de piste" % (index+1))
	if not several:
		note("single")
		return
	note("timeline")
	var latest := 0.0
	for group in groups: latest = maxf(latest,float(group.last_at))
	var end: float = maxf(5.0,ceilf(latest/5.0)*5.0)
	var label: Label = s.forecast_scale
	check(label.text == "Apparitions · 0–%s s" % s._number(roundf(end/s.speed*2.0)/2.0),tag+" : échelle de %s s à ×%s" % [end,s.speed])
	check(label.position == Vector2(64,28) and label.size == Vector2(227,maxf(13.0,label.get_combined_minimum_size().y)) and label.size.y < 16.0 and label.get_theme_font_size("font_size") == 10 and label.get_theme_color("font_color") == Color("a8c0b5"),tag+" : libellé 10 px en (64, 28), 227 × 13 (hauteur de sa police si plus grande)")
	check(label.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT and label.vertical_alignment == VERTICAL_ALIGNMENT_CENTER and label.mouse_filter == Control.MOUSE_FILTER_IGNORE and label.get_parent() == s.forecast_panel,tag+" : libellé aligné à droite, transparent à la souris")
	check(label.get_rect().end.y <= 44.0 and label.get_rect().end.x <= s.forecast_panel.size.x,tag+" : libellé sous le titre, dans le panneau")
	# Lisibilité : la ligne de l'échelle entre dans la zone des jambages du titre, mais les lettres ne se touchent pas.
	var title: Label = s.forecast_title
	var big: Font = title.get_theme_font("font")
	var left: float = label.position.x+label.size.x-text_width(label,label.text,10)
	var x: float = title.position.x
	var above := ""
	for letter in title.text:
		var advance: float = big.get_string_size(letter,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x
		if x+advance > left: above += letter
		x += advance
	check(label.position.y+(label.size.y-label.get_line_height())*0.5 >= title.position.y+big.get_ascent(16),tag+" : échelle sous la ligne de base du titre")
	check(not descends(above),tag+" : aucun jambage du titre au-dessus de l'échelle (« %s »)" % above)
	if not above.is_empty(): note("title_over_scale")
	for index in range(groups.size()):
		var row: Control = s.forecast_rows[index]
		var track = s.forecast_tracks[index]
		var where := tag+", ligne %d" % (index+1)
		if row.size.y > 50.0: note("split_track")
		check(track.visible and track.get_parent() == row and track.position == Vector2(51,row.size.y-1.0) and track.size == Vector2(229,4),where+" : piste de 229 × 4 à x = 51, au bas de la ligne")
		check(track.position.x+track.size.x <= row.size.x and track.position.y+track.size.y <= row.size.y+3.0,where+" : piste dans la ligne")
		check(track.bed.visible and track.bed.position == Vector2(0,1) and track.bed.size == Vector2(229,2) and track.bed.color == Color("2d4740"),where+" : fond de 2 px")
		var first: float = roundf(float(groups[index].first_at)/end*225.0)
		var last: float = roundf(float(groups[index].last_at)/end*225.0)
		var color: Color = View.enemy_color(int(groups[index].type)).lerp(Color("f0deaa"),0.38)
		check(first >= 0.0 and first <= last and last <= 225.0,where+" : horaires dans l'échelle")
		check(track.marks[2].visible and track.marks[2].position == Vector2(first,0) and track.marks[2].size == Vector2(4,4) and track.marks[2].color == color,where+" : première apparition en %d" % first)
		if last > first:
			check(track.marks[0].visible and track.marks[0].position == Vector2(first+2.0,0) and track.marks[0].size == Vector2(last-first,4) and track.marks[0].color == color,where+" : intervalle de %d à %d" % [first,last])
			check(track.marks[1].visible and track.marks[1].position == Vector2(last,0) and track.marks[1].size == Vector2(4,4) and track.marks[1].color == color,where+" : dernière apparition en %d" % last)
		else:
			check(not track.marks[0].visible and not track.marks[1].visible,where+" : un point pour une apparition unique")
		check(track.mouse_filter == Control.MOUSE_FILTER_IGNORE and track.bed.mouse_filter == Control.MOUSE_FILTER_IGNORE and track.marks.all(func(mark: ColorRect) -> bool: return mark.mouse_filter == Control.MOUSE_FILTER_IGNORE),where+" : piste transparente à la souris")
		var card = s.forecast_abilities[index]
		if card.visible: check(card.position.y+card.size.y <= track.position.y,where+" : repère de capacité au-dessus de la piste")
		var chips: Array = s.forecast_chips[index].filter(func(chip: Dictionary) -> bool: return chip.panel.visible)
		for chip in chips: check(chip.panel.position.y+chip.panel.size.y <= track.position.y,where+" : puces au-dessus de la piste")

## Lettres qui descendent sous la ligne de base.
func descends(text: String) -> bool:
	for letter in "gjpqyQ,;()[]{}|/@_":
		if text.contains(letter): return true
	return false

func panel_height(s: Node) -> float:
	var step: int = 60 if s.forecast_data.groups.size() > 1 and not s.map_view.entry_forecast.is_empty() else 44
	return 42.0+4.0+s.forecast_data.groups.size()*step+(50.0 if s.forecast_note.visible else 30.0)

func verify_timeline(side: int) -> void:
	var s = scene(side,1,1)
	check_tracks(s,"Camp %d, mission 1, vague 1" % side)
	check(s.forecast_data.groups.size() == 1,"Mission 1, vague 1 : un seul groupe")
	s.model.wave = 9
	s._update_wave_forecast(Vector2.ZERO)
	check(s.forecast_data.groups.size() == 4,"Mission 1, vague 9 : quatre groupes")
	check_tracks(s,"Camp %d, mission 1, vague 9" % side)
	var height: float = s.forecast_panel.size.y
	check(height == panel_height(s),"Mission 1, vague 9 : hauteur du panneau inchangée")
	var places: Array = s.forecast_tracks.map(func(track) -> Array: return [track.visible,track.position,track.marks.map(func(mark: ColorRect) -> Array: return [mark.visible,mark.position,mark.size])])
	var label: String = s.forecast_scale.text
	for speed in [2.0,10.0]:
		s.speed = speed
		s._update_wave_forecast(Vector2.ZERO)
		check_tracks(s,"Camp %d, mission 1, vague 9 à ×%d" % [side,speed])
		check(s.forecast_scale.text != label,"×%d : libellé mis à jour" % speed)
		check(s.forecast_tracks.map(func(track) -> Array: return [track.visible,track.position,track.marks.map(func(mark: ColorRect) -> Array: return [mark.visible,mark.position,mark.size])]) == places,"×%d : groupes à la même place" % speed)
		check(s.forecast_panel.size.y == height,"×%d : hauteur du panneau inchangée" % speed)
	s.speed = Main.COMBAT_SPEEDS[0]
	s._update_wave_forecast(Vector2.ZERO)
	check(s.forecast_scale.text == label,"Retour à la vitesse minimale : libellé d'origine")
	s.free()
	s = scene(side,124,3)
	check(s.model.routes.size() == 3 and s.forecast_data.groups.size() == 2,"Mission 124, vague 3 : trois entrées, deux groupes")
	check_tracks(s,"Camp %d, mission 124, vague 3" % side)
	check(s.forecast_panel.size.y == panel_height(s),"Mission 124 : hauteur du panneau inchangée")
	s.free()
	s = scene(side,197,7,1)
	check(s.forecast_data.groups.size() >= 4,"Mission 197 Héroïque, vague 7 : quatre groupes au moins")
	check_tracks(s,"Camp %d, mission 197 Héroïque, vague 7" % side)
	check_rows(s,"Camp %d, mission 197 Héroïque, vague 7" % side)
	s.free()

# ---------------------------------------------------------------- survol croisé
## Puces remplies attendues : paires [groupe, rang] ; toutes les autres puces visibles gardent le style de repos.
func check_chips(s: Node, filled: Array, tag: String) -> void:
	for index in range(s.forecast_data.groups.size()):
		var entries: Array = s.forecast_data.groups[index].get("entries",[])
		for rank in range(mini(entries.size(),3)):
			var chip: Dictionary = s.forecast_chips[index][rank]
			if not chip.panel.visible: continue
			var route: int = int(entries[rank].number)-1
			var accent: Color = View.entry_color(route)
			var on: bool = [index,rank] in filled
			var where := tag+", groupe %d, entrée %d" % [index+1,route+1]
			if on: check(chip.style.bg_color == accent and chip.style.border_color == accent.lightened(0.20) and chip.text.get_theme_color("font_color") == FILLED_INK,where+" : puce remplie")
			else: check(chip.style.bg_color == Color("13241f").lerp(accent,0.10) and chip.style.border_color == Color("13241f").lerp(accent,0.62) and chip.text.get_theme_color("font_color") == accent.lerp(Color.WHITE,0.26),where+" : puce au repos")
	for pair in filled: check(s.forecast_chips[pair[0]][pair[1]].panel.visible,tag+" : puce %s visible" % [pair])

func chips_of(s: Node, routes: Array, only: int = -1) -> Array:
	var result: Array = []
	for index in range(s.forecast_data.groups.size()):
		if only >= 0 and index != only: continue
		var entries: Array = s.forecast_data.groups[index].get("entries",[])
		for rank in range(mini(entries.size(),3)):
			if s.forecast_chips[index][rank].panel.visible and int(entries[rank].number)-1 in routes: result.append([index,rank])
	return result

func from_map(s: Node, route: int) -> Vector2:
	return s.map_view.to_global(s.map_view.entry_label_layouts()[route].area.get_center())

func hover(s: Node, pointer: Vector2, highlighted: Array, filled: Array, tag: String) -> void:
	var before := snapshot(s)
	s._update_wave_forecast(pointer)
	check(Array(s.map_view.highlighted_entries) == highlighted,tag+" : trajets ciblés %s (obtenu %s)" % [highlighted,s.map_view.highlighted_entries])
	check_chips(s,filled,tag)
	check(snapshot(s) == before,tag+" : partie inchangée")

func verify_focus(side: int) -> void:
	var s = scene(side,124,3)
	var groups: Array = s.forecast_data.groups
	var entries: Array = groups[0].entries
	check(entries.size() == 3 and groups.size() == 2,"Camp %d, mission 124, vague 3 : premier groupe sur trois entrées" % side)
	var tag := "Camp %d, mission 124" % side
	hover(s,Vector2.ZERO,[],[],tag+", hors du panneau")
	var chip_route: int = int(entries[1].number)-1
	hover(s,s.forecast_chips[0][1].panel.get_global_rect().get_center(),[chip_route],[[0,1]],tag+", puce de l'entrée %d" % (chip_route+1))
	note("filled_chip")
	var all_routes: Array = entries.map(func(entry: Dictionary) -> int: return int(entry.number)-1)
	hover(s,s.forecast_rows[0].get_global_rect().position+Vector2(70,13),all_routes,chips_of(s,all_routes,0),tag+", nom du premier groupe")
	note("filled_group")
	check(chips_of(s,all_routes).size() > chips_of(s,all_routes,0).size(),tag+" : l'autre groupe partage des entrées, ses puces restent au repos")
	var second: Array = groups[1].entries
	var second_route: int = int(second[0].number)-1
	hover(s,s.forecast_chips[1][0].panel.get_global_rect().get_center(),[second_route],[[1,0]],tag+", puce du second groupe")
	for route in range(3):
		var filled: Array = chips_of(s,[route])
		hover(s,from_map(s,route),[route],filled,tag+", cartouche de l'entrée %d" % (route+1))
		var users := 0
		for group in groups:
			for entry in group.entries: if int(entry.number) == route+1: users += 1
		check(filled.size() == users,tag+", cartouche %d : %d puces remplies" % [route+1,users])
		if filled.size() > 1: note("filled_map")
	hover(s,Vector2.ZERO,[],[],tag+", pointeur sorti")
	s.free()
	s = scene(side,123,3)
	check(s.model.routes.size() == 2 and s.forecast_data.groups.size() > 1 and s.forecast_data.groups[0].entries.size() == 2,"Camp %d, mission 123, vague 3 : deux entrées" % side)
	var first_route: int = int(s.forecast_data.groups[0].entries[0].number)-1
	hover(s,s.forecast_chips[0][0].panel.get_global_rect().get_center(),[first_route],[[0,0]],"Camp %d, mission 123, puce" % side)
	hover(s,from_map(s,1),[1],chips_of(s,[1]),"Camp %d, mission 123, cartouche 2" % side)
	s.free()
	s = scene(side,124,1)
	check(s.forecast_data.groups.size() == 1,"Camp %d, mission 124, vague 1 : un seul groupe" % side)
	hover(s,from_map(s,0),[0],[],"Camp %d, mission 124, un seul groupe" % side)
	check(not s.forecast_chips[0].any(func(chip: Dictionary) -> bool: return chip.panel.visible),"Un seul groupe : pas de puce")
	s.free()
	s = scene(side,1,3)
	check(s.model.routes.is_empty(),"Mission 1 : une seule route")
	hover(s,s.forecast_rows[0].get_global_rect().get_center(),[],[],"Camp %d, mission 1, groupe survolé" % side)
	s.free()

# ---------------------------------------------------------------- ensemble
func verify_combined(side: int) -> void:
	var s = scene(side,31,3)
	var index: int = row_of(s,A.IBEX)
	check(index >= 0 and s.forecast_data.groups.size() > 1 and s.forecast_abilities[index].visible and s.forecast_tracks[index].visible,"Camp %d, mission 31, vague 3 : repère et piste sur la ligne du Bouquetin" % side)
	check_rows(s,"Camp %d, mission 31, vague 3" % side)
	check_tracks(s,"Camp %d, mission 31, vague 3" % side)
	check(s.forecast_panel.size.y == panel_height(s),"Mission 31 : hauteur du panneau inchangée")
	s.model.phase = "wave"
	s._update_wave_forecast(Vector2.ZERO)
	check(not s.forecast_panel.visible,"Combat lancé : prévision masquée")
	s.free()

# ---------------------------------------------------------------- toutes les prévisions de la campagne
func verify_sweep() -> void:
	var counted := 0
	for number in range(1,201):
		for side in range(2):
			for difficulty in range(2):
				await breathe()
				var d: Dictionary = Catalogue.definition(number)
				var s = Main.new()
				s.model = Model.new(true,Model.Maps.for_id(str(d.map_id)));s.mission_definition = {}
				s.model.configure_wave_set(d.get("wave_set_id",""));s.model.configure_combat_affix(d.get("combat_affix",{}))
				s.model.configure_wave_reinforcements(Catalogue.wave_reinforcements(number,side))
				if difficulty == 1:
					s.model.configure_difficulty(1)
					s.model.configure_recalled_affix(Catalogue.recalled_affix(number,1));s.model.configure_recalled_attackers(Catalogue.recalled_attackers(number,1))
				root.add_child(s);s.set_process(false);s._choose_faction(side,s.model)
				var m = s.model
				for wave in range(1,11):
					m.wave = wave;m.phase = "preparation";m.spawn_schedule = Model.Campaign.schedule(wave,m.wave_set_id,m.extra_groups())
					s._update_wave_forecast(Vector2.ZERO)
					if not s.forecast_panel.visible: continue
					var tag := "Mission %d, camp %d, %s, vague %d" % [number,side,"Héroïque" if difficulty == 1 else "Normal",wave]
					counted += 1
					check_rows(s,tag)
					check_tracks(s,tag)
					check(s.forecast_panel.size.y == panel_height(s),tag+" : hauteur du panneau inchangée")
					check(Array(s.map_view.highlighted_entries).is_empty() and s.forecast_chips.all(func(chips: Array) -> bool: return chips.all(func(chip: Dictionary) -> bool: return not chip.panel.visible or chip.text.get_theme_color("font_color") != FILLED_INK)),tag+" : aucune puce remplie sans survol")
				s.free()
	check(counted >= 7900,"Prévisions contrôlées : %d" % counted)
	print("Prévisions contrôlées : ",counted)
