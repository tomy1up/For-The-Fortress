extends SceneTree
## Hiver éternel (H-05) dans le détail des offres (v0.320) : maquette 16f48775 de Codex, acceptée pour le prototype par le porteur le 9 décembre 2026.
## Trois bandes, pour le même ennemi pendant 5 s : vitesse de base, Hiver éternel dès l'entrée, Hiver éternel et ralentissement ; puis la note sur les
## champions Insensibles. Valeurs écrites telles quelles d'après l'atelier de Codex. Chaque rapport de vitesse affiché est comparé à la distance que le
## combat fait parcourir (`distance_at`) à chaque type d'ennemi, au boss et à un champion Insensible, avec les règles actuelles et celles d'avant la v0.261.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const OfferEnemies = preload("res://scripts/offer_enemies.gd")
const Portraits = preload("res://scripts/portraits.gd")
const TITLE := "Distance parcourue en 5 s · Même ennemi"
const CAPTIONS := ["Vitesse de base","Hiver éternel dès l’entrée","Hiver éternel + ralentissement"]
const INKS := ["b1c5b9","a7e4f0","94b6e2"]
const NOTE := "Hiver éternel s’applique aussi aux champions Insensibles."
## Rapports attendus : règles actuelles (×0,7), puis règles d'avant la v0.261 (×0,8), et le texte de chaque bande.
const RATES := {false:[1.0,0.7,0.42],true:[1.0,0.8,0.48]}
const VALUES := {false:["Vitesse ×1","Vitesse ×0,7","Vitesse ×0,42"],true:["Vitesse ×1","Vitesse ×0,8","Vitesse ×0,48"]}
const FILLS := {false:[492.0,344.0,207.0],true:[492.0,394.0,236.0]}

var checks: int = 0
var failures: int = 0
var tally: Dictionary = {}

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func note(key: String) -> void:
	tally[key] = tally.get(key,0)+1

func _initialize() -> void: call_deferred("run")

func run() -> void:
	root.size = Vector2i(1280,800)
	verify_constants()
	for side in range(2):
		for legacy in [false,true]:
			verify_engine(side,legacy)
			await verify_drawing(side,legacy)
	await verify_second_cell()
	verify_other_offers()
	for key in ["engine_type","engine_boss","engine_immune","engine_slow","draw_current","draw_legacy","draw_second","closed","chosen","other_offer"]:
		check(tally.get(key,0) > 0,"Cas rencontré : "+key)
	print("Cas rencontrés : ",tally)
	print("OFFER_SHEET_V320_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
func heroic_model() -> RefCounted:
	var m := Model.new()
	check(m.configure_difficulty(1) and m.configure_heroic_bonuses(4) and m.configure_champions(4),"Héroïque, bonus héroïques et champions")
	return m

func scene(side: int, m: RefCounted) -> Node:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	s._choose_faction(side,m)
	check(s.model == m,"La scène garde le modèle donné")
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	return s

## Distance parcourue en 5 s par un ennemi qui entre, avec ou sans Hiver éternel et ralentissement, comme dans l'atelier de Codex.
func sample(m: RefCounted, type: int, winter: bool, slowed: bool, immune: bool = false) -> float:
	var enemy: Dictionary = Model.make_enemy(95,type,0.0,m.faction)
	if immune: m._make_champion(enemy,["immune"])
	var kept: Array = m.bonuses.duplicate()
	m.bonuses.clear()
	if winter: m.bonuses.append(Model.H_WINTER)
	m._heroic_spawn(enemy,true)
	if slowed: m._slow_enemy(enemy,Model.STASIS_HIT_SECONDS)
	var distance: float = m.distance_at(enemy,float(OfferEnemies.WINTER_SECONDS))
	m.bonuses.assign(kept)
	return distance

func state_of(m) -> String:
	return JSON.stringify([m.gold,m.fortress_hp,m.max_hp,m.bonuses,m.defenders,m.bonus_offer,m.wave,m.phase,m.heroic_choice,m.enemies,m.faction,m.rules_v261,str(m.rng.state)])

func width(item: Label, text: String, size: int) -> float:
	return item.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

## Libellé construit comme `_label` : la taille, posée avant la police, peut être portée à celle du texte en police par défaut (16 px).
func label_ok(item: Node, text: String, area: Rect2, font: int, ink: Color, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> bool:
	if not item is Label: return false
	var face: Font = item.get_theme_font("font")
	var natural := Vector2(maxf(width(item,text,16),width(item,text,font))+1.0,maxf(face.get_height(16),face.get_height(font))+2.0)
	var sized: bool = item.size.x >= area.size.x-0.01 and item.size.y >= area.size.y-0.01 and item.size.x <= maxf(area.size.x,natural.x)+0.01 and item.size.y <= maxf(area.size.y,natural.y)
	return item.text == text and item.position.is_equal_approx(area.position) and sized and item.get_theme_font_size("font_size") == font and item.get_theme_color("font_color") == ink \
		and item.mouse_filter == Control.MOUSE_FILTER_IGNORE and item.horizontal_alignment == align and width(item,text,font) <= area.size.x

func panel_ok(item: Node, area: Rect2, fill: String, border: String) -> bool:
	if not item is Panel: return false
	var style: StyleBoxFlat = item.get_theme_stylebox("panel") as StyleBoxFlat
	return style != null and style.bg_color == Color(fill) and style.border_color == Color(border) and style.border_width_left == 1 and style.border_width_top == 1 \
		and style.border_width_right == 1 and style.border_width_bottom == 1 and style.corner_radius_top_left == 4 and style.corner_radius_bottom_right == 4 \
		and item.position == area.position and item.size == area.size and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func strip_ok(item: Node, area: Rect2, ink: Color) -> bool:
	return item is ColorRect and item.position == area.position and item.size == area.size and item.color == ink and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func picture_ok(item: Node, area: Rect2, texture: Texture2D) -> bool:
	return item is TextureRect and item.position == area.position and item.size == area.size and texture != null and item.texture == texture and item.mouse_filter == Control.MOUSE_FILTER_IGNORE \
		and item.expand_mode == TextureRect.EXPAND_IGNORE_SIZE and item.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED

# ---------------------------------------------------------------- constantes
func verify_constants() -> void:
	check(OfferEnemies.WINTER == "hiver" and OfferEnemies.CODES.back() == Model.H_WINTER and Model.H_WINTER == 64 and OfferEnemies.WINTER in OfferEnemies.ALONE,"Hiver éternel : aperçu seul, à la place du texte")
	check(OfferEnemies.TITLES[OfferEnemies.WINTER] == TITLE,"Titre « %s »" % TITLE)
	check(OfferEnemies.WINTER_SECONDS == 5 and OfferEnemies.WINTER_ROW == Vector2(929,49) and OfferEnemies.WINTER_STEP == 59.0 and OfferEnemies.WINTER_HEIGHT == 223.0,"Bandes de 929 × 49 tous les 59 px, fiche de 223 px")
	check(OfferEnemies.WINTER_FILL == "1d3028" and OfferEnemies.WINTER_EDGE == "4b6154" and Array(OfferEnemies.WINTER_INKS) == INKS.map(func(ink: String) -> Color: return Color(ink)),"Fond, bord et couleurs des trois bandes")
	check(OfferEnemies.WINTER_CAPTIONS == CAPTIONS and OfferEnemies.WINTER_NOTE_TEXT == NOTE and OfferEnemies.WINTER_VALUE_TEXT == "Vitesse ×%s","Textes des bandes et de la note")
	check(OfferEnemies.WINTER_CAPTION == Rect2(12,13,285,24) and OfferEnemies.WINTER_TRAIL == Rect2(283,23,492,7) and OfferEnemies.WINTER_VALUE == Rect2(791,13,124,23),"Places du libellé, de la piste et de la vitesse")
	check(OfferEnemies.WINTER_PORTRAIT == Rect2(-14,-12,26,29) and OfferEnemies.WINTER_PORTRAIT_TYPE == 0 and OfferEnemies.WINTER_NOTE == Rect2(0,186,910,25),"Portrait au bout de la piste, note sous les bandes")
	# Règles du combat (inchangées en v0.320) : celles que la fiche lit.
	check(Model.HEROIC_VALUES.winter == 0.70 and Model.HEROIC_VALUES_V260.winter == 0.80 and Model.SLOW_FACTOR == 0.6,"Vitesse ×0,7 (×0,8 avant la v0.261), ralentissement ×0,6")
	var bonus: Dictionary = Model.Campaign.BONUSES[Model.H_WINTER]
	check(bonus.code == "H-05" and bonus.name == "Hiver éternel" and bonus.description == "Tous les ennemis avancent 30 % moins vite." and bonus.note == "Cumulable avec les ralentissements.","Description du bonus : 30 %, cumulable avec les ralentissements")

# ---------------------------------------------------------------- règle du combat
func verify_engine(side: int, legacy: bool) -> void:
	var m := heroic_model()
	m.select_faction(side)
	m.rules_v261 = not legacy
	var tag := "Camp %d, %s" % [side,"règles d'avant la v0.261" if legacy else "règles actuelles"]
	var facts: Dictionary = OfferEnemies.facts(Model.H_WINTER,m)
	check(facts.kind == OfferEnemies.WINTER and facts.code == Model.H_WINTER and facts.faction == side and facts.seconds == 5,tag+" : aperçu d'Hiver éternel")
	check(facts.rates.size() == 3 and range(3).all(func(rank: int) -> bool: return is_equal_approx(float(facts.rates[rank]),RATES[legacy][rank])),tag+" : vitesses %s" % str(RATES[legacy]))
	# Les huit ennemis de base, les attaquants des berges, du marais, des cimes et de la citadelle, le Revenant et les attaquants des biomes.
	for type in range(19):
		if Model.make_enemy(95,type,0.0,side).is_empty(): continue
		var base: float = sample(m,type,false,false)
		var winter: float = sample(m,type,true,false)
		var slowed: float = sample(m,type,true,true)
		check(base > 0.0 and is_equal_approx(winter/base,float(facts.rates[1])) and is_equal_approx(slowed/base,float(facts.rates[2])),tag+", ennemi %d : distances en 5 s dans les rapports affichés" % type)
		check(is_equal_approx(sample(m,type,false,true)/base,Model.SLOW_FACTOR),tag+", ennemi %d : ralentissement seul ×0,6" % type)
		note("engine_type")
		if type == 7: note("engine_boss")
	note("engine_slow")
	# Champion Insensible : Hiver éternel s'applique, le ralentissement non (note de la fiche).
	var immune_base: float = sample(m,1,false,false,true)
	check(is_equal_approx(sample(m,1,true,false,true)/immune_base,float(facts.rates[1])) and is_equal_approx(sample(m,1,true,true,true)/immune_base,float(facts.rates[1])),tag+" : champion Insensible ralenti par l'hiver seul")
	note("engine_immune")

# ---------------------------------------------------------------- dessin
## Fiche d'Hiver éternel dans la case `cell` : trois bandes et la note, rien d'autre.
func check_sheet(s: Node, cell: int, side: int, legacy: bool, tag: String) -> void:
	var sheet: Control = s.bonus_sheets[cell]
	check(sheet != null and sheet.get_parent() == s.bonus_impact_scrollers[cell] and not s.bonus_impacts[cell].visible and sheet.get_child_count() == 4,tag+" : aperçu seul à la place du texte")
	check(s.bonus_impact_titles[cell].text == TITLE and not s.bonus_paid_note.visible,tag+" : titre de l'aperçu")
	if sheet == null or sheet.get_child_count() != 4: return
	check(sheet.custom_minimum_size.y == OfferEnemies.WINTER_HEIGHT,tag+" : fiche de 223 px")
	for rank in range(3):
		var box: Node = sheet.get_child(rank)
		var ink := Color(INKS[rank])
		var fill: float = FILLS[legacy][rank]
		check(panel_ok(box,Rect2(Vector2(0,59*rank),Vector2(929,49)),"1d3028","4b6154") and box.get_child_count() == 5,tag+", bande %d : cadre" % (rank+1))
		if box.get_child_count() != 5: continue
		check(label_ok(box.get_child(0),CAPTIONS[rank],Rect2(12,13,285,24),17,OfferEnemies.LABEL_INK),tag+", bande %d : « %s »" % [rank+1,CAPTIONS[rank]])
		check(strip_ok(box.get_child(1),Rect2(283,23,492,7),OfferEnemies.TRACK_INK),tag+", bande %d : piste de 492 px" % (rank+1))
		check(strip_ok(box.get_child(2),Rect2(283,23,fill,7),ink),tag+", bande %d : %d px parcourus" % [rank+1,fill])
		check(picture_ok(box.get_child(3),Rect2(283+fill-14,11,26,29),Portraits.enemy(0,side)),tag+", bande %d : même ennemi au bout de la distance" % (rank+1))
		check(label_ok(box.get_child(4),VALUES[legacy][rank],Rect2(791,13,124,23),16,ink,HORIZONTAL_ALIGNMENT_RIGHT),tag+", bande %d : « %s »" % [rank+1,VALUES[legacy][rank]])
	check(label_ok(sheet.get_child(3),NOTE,Rect2(0,186,910,25),15,OfferEnemies.SAME_INK),tag+" : note sur les champions Insensibles")

func verify_drawing(side: int, legacy: bool) -> void:
	var m := heroic_model()
	var s := scene(side,m)
	m.rules_v261 = not legacy
	var tag := "Camp %d, %s" % [side,"règles d'avant la v0.261" if legacy else "règles actuelles"]
	m.wave = 4
	m.phase = "bonus"
	m.bonus_offer.assign([Model.H_WINTER,Model.H_FORGE])
	m.heroic_choice = true
	var before := state_of(m)
	s._update_bonus_panel()
	s._open_bonus_details(0)
	check(s.bonus_detail_index == 0,tag+" : détail ouvert")
	check_sheet(s,0,side,legacy,tag)
	note("draw_legacy" if legacy else "draw_current")
	await process_frame
	await process_frame
	check(not s.bonus_impact_scrollers[0].get_v_scroll_bar().visible,tag+" : fiche entière sans défilement")
	check(state_of(m) == before,tag+" : partie inchangée par l'aperçu")
	s._close_bonus_details()
	check(s.bonus_detail_index == -1,tag+" : détail refermé")
	note("closed")
	m.phase = "bonus"
	check(m.choose_bonus(Model.H_WINTER) and Model.H_WINTER in m.bonuses,tag+" : Hiver éternel choisi comme avant")
	note("chosen")
	s.free()

## Offre en deuxième case : même fiche.
func verify_second_cell() -> void:
	var m := heroic_model()
	var s := scene(1,m)
	m.wave = 6
	m.phase = "bonus"
	m.bonus_offer.assign([Model.H_FORGE,Model.H_WINTER])
	m.heroic_choice = true
	s._update_bonus_panel()
	s._open_bonus_details(1)
	check(s.bonus_detail_index == 1,"Deuxième case : détail ouvert")
	check_sheet(s,1,1,false,"Deuxième case")
	note("draw_second")
	await process_frame
	s.free()

## Les autres offres du même aperçu ne changent pas de genre.
func verify_other_offers() -> void:
	var m := heroic_model()
	m.select_faction(0)
	for code in OfferEnemies.CODES:
		if code == Model.H_WINTER: continue
		check(str(OfferEnemies.facts(code,m).get("kind","")) != OfferEnemies.WINTER,"Bonus %d : pas d'aperçu d'Hiver éternel" % code)
		note("other_offer")
