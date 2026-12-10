extends SceneTree
## Ennemis visés et ralentis, dans le détail des offres (v0.319) : deux maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026.
## - Chasse aux colosses (R-12), Chasseurs de rapides (R-34), Briseurs de hordes (R-35) et Tueur de géants (R-46), maquette 479d1833 : ennemis prévus dans les vagues restantes.
## - Chausse-trappes (R-40) et Temps suspendu (R-60), maquette 993e260c : durée du ralentissement au premier tir direct et allongement des ralentissements des défenseurs.
## Valeurs écrites telles quelles d'après les ateliers de Codex. Chaque aperçu est comparé à la partie jouée : ennemis que le jeu fait entrer dans les vagues restantes
## des 200 missions, dégâts du combat contre chaque type d'ennemi, durée du ralentissement au premier tir et ralentissements des défenseurs après le choix.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const Maps = preload("res://scripts/map_definition.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const OfferEnemies = preload("res://scripts/offer_enemies.gd")
const Portraits = preload("res://scripts/portraits.gd")
const TARGET_CODES := [11,33,34,45]
const SLOW_CODES := [39,59]
const OFFER_WAVES := [2,4,6,8]
const TITLE_TARGETS := "Ennemis concernés dans les vagues restantes"
const TITLE_SLOWS := "Premier tir direct reçu · Une fois par ennemi"

var checks: int = 0
var failures: int = 0
var tally: Dictionary = {}
var empty_mission: Dictionary = {} # code -> [mission, vague] sans ennemi prévu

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
	var types: Array[int] = verify_target_rules()
	verify_damage(types)
	verify_names(types)
	for side in range(2): verify_slow_rules(side)
	for side in range(2):
		await verify_target_drawing(side)
		await verify_slow_drawing(side)
		verify_history(side)
		verify_refresh(side)
	for key in ["rule_targets","rule_targets_none","rule_colossus","rule_slows","rule_stretch","rule_stretch_none","rule_owned","rule_immune","rule_history",
			"draw_targets","draw_targets_none","draw_colossus_rows","draw_colossus_text","draw_caltrops","draw_short","draw_specialized","draw_stretch","draw_stretch_rows","draw_stretch_alone","draw_owned",
			"history_text","history_rows","kept","rebuilt_wave","rebuilt_defender"]:
		check(tally.get(key,0) > 0,"Cas rencontré : "+key)
	print("Cas rencontrés : ",tally)
	print("OFFER_SHEET_V319_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
## Mission de campagne : carte, jeu de rencontres et affixe du catalogue.
func campaign_model(number: int, side: int, chosen: bool = true) -> RefCounted:
	var definition: Dictionary = Catalogue.definition(number)
	var m := Model.new(true,Maps.for_id(str(definition.map_id)))
	if definition.has("wave_set_id"): check(m.configure_wave_set(definition.wave_set_id),"Mission %d : rencontres" % number)
	if definition.has("combat_affix"): check(m.configure_combat_affix(definition.combat_affix),"Mission %d : affixe" % number)
	check(int(definition.waves) == Model.Campaign.WAVES.size(),"Mission %d : dix vagues" % number)
	if chosen: m.select_faction(side) # la scène choisit elle-même la faction (`_choose_faction`)
	return m

## Partie en Héroïque avec champions et unité héroïque, unité de boutique qui ralentit (Mage de givre, Chaman des marais).
func slow_model(side: int) -> RefCounted:
	var m := Model.new()
	check(m.configure_champions(2) and m.configure_difficulty(1) and m.configure_heroic_unit(true),"Champions, Héroïque et unité héroïque")
	m.faction = side
	m.auxiliary_type = 30 if side == 0 else 33
	m.gold = 5000
	return m

func scene(side: int, model: RefCounted) -> Node:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	# La scène règle l'unité de boutique au choix de la faction (or de départ exigé) : unité et or du modèle rétablis ensuite.
	var kept: Array = [model.auxiliary_type,model.gold]
	model.gold = Model.INITIAL_GOLD
	s._choose_faction(side,model)
	model.auxiliary_type = kept[0]
	model.gold = kept[1]
	check(s.model == model,"La scène garde le modèle donné")
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	return s

## Offre ouverte comme en jeu, à la fin de la vague `wave`.
func offer(s: Node, code: int, wave: int = 4) -> void:
	var m = s.model
	m.wave = wave
	m.phase = "bonus"
	m.bonus_offer.assign([code,0,1])
	s._update_bonus_panel()
	s._open_bonus_details(0)

## Choix du bonus `code`, comme en jeu.
func choose(m, code: int) -> void:
	m.phase = "bonus"
	m.bonus_offer.assign([code,0,1])
	check(m.choose_bonus(code),"Bonus %d choisi" % code)
	m.bonus_offer.clear()
	m.phase = "finished"

func state_of(m) -> String:
	return JSON.stringify([m.gold,m.fortress_hp,m.max_hp,m.bonuses,m.defenders,m.bonus_offer,m.wave,m.phase,m.heroic_choice,m.total_income,m.enemies,m.event_log.size(),m.total_killed,m.faction,m.rules_v254,m.spawn_schedule,str(m.rng.state)])

func width(item: Label, text: String, size: int) -> float:
	return item.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

## Libellé construit comme `_label` : la taille, posée avant la police, peut être portée à celle du texte en police par défaut (16 px).
func label_ok(item: Node, text: String, area: Rect2, font: int, ink: String, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> bool:
	if not item is Label: return false
	var face: Font = item.get_theme_font("font")
	var natural := Vector2(maxf(width(item,text,16),width(item,text,font))+1.0,maxf(face.get_height(16),face.get_height(font))+2.0)
	var sized: bool = item.size.x >= area.size.x-0.01 and item.size.y >= area.size.y-0.01 and item.size.x <= maxf(area.size.x,natural.x)+0.01 and item.size.y <= maxf(area.size.y,natural.y)
	return item.text == text and item.position.is_equal_approx(area.position) and sized and item.get_theme_font_size("font_size") == font and item.get_theme_color("font_color") == Color(ink) \
		and item.mouse_filter == Control.MOUSE_FILTER_IGNORE and item.horizontal_alignment == align and width(item,text,font) <= area.size.x

func panel_ok(item: Node, area: Rect2, fill: String, border: String) -> bool:
	if not item is Panel: return false
	var style: StyleBoxFlat = item.get_theme_stylebox("panel") as StyleBoxFlat
	var edge: int = 0 if border.is_empty() else 1
	return style != null and style.bg_color == Color(fill) and (border.is_empty() or style.border_color == Color(border)) and style.border_width_left == edge and style.border_width_top == edge \
		and style.border_width_right == edge and style.border_width_bottom == edge and style.corner_radius_top_left == 4 and style.corner_radius_bottom_right == 4 \
		and item.position == area.position and item.size == area.size and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func picture_ok(item: Node, area: Rect2, texture: Texture2D) -> bool:
	return item is TextureRect and item.position == area.position and item.size == area.size and texture != null and item.texture == texture and item.mouse_filter == Control.MOUSE_FILTER_IGNORE \
		and item.expand_mode == TextureRect.EXPAND_IGNORE_SIZE and item.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED

func strip_ok(item: Node, area: Rect2, ink: String) -> bool:
	return item is ColorRect and item.position == area.position and item.size == area.size and item.color == Color(ink) and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func all_ignore(node: Node) -> bool:
	for child in node.get_children():
		if child is Control and child.mouse_filter != Control.MOUSE_FILTER_IGNORE: return false
		if not all_ignore(child): return false
	return true

func scrollbar(s: Node) -> bool:
	await process_frame
	await process_frame
	return s.bonus_impact_scrollers[0].get_v_scroll_bar().visible

# ---------------------------------------------------------------- constantes
func verify_constants() -> void:
	# v0.320 : Hiver éternel (H-05) s'ajoute à la fin, vérifié par test_offer_sheet_v320.gd.
	check(OfferEnemies.CODES == [11,33,34,45,39,59,Model.H_WINTER] and OfferEnemies.TARGET_CODES == TARGET_CODES and OfferEnemies.SLOW_CODES == SLOW_CODES,"Six offres concernées, puis Hiver éternel")
	check(Model.B_COLOSSUS == 11 and Model.B_FASTHUNT == 33 and Model.B_SMALLHUNT == 34 and Model.B_GIANTS == 45 and Model.B_CALTROPS == 39 and Model.B_STASIS == 59,"Codes des bonus")
	check(OfferEnemies.ALONE == ["cibles","ralentissements","hiver"] and OfferEnemies.TITLES.size() == 4 and OfferEnemies.TITLES.cibles == TITLE_TARGETS and OfferEnemies.TITLES.cibles_et_degats == TITLE_TARGETS and OfferEnemies.TITLES.ralentissements == TITLE_SLOWS,"Places et titres des aperçus")
	# Règles du combat (inchangées en v0.319) : valeurs nommées, égales aux descriptions des bonus.
	check(Model.COLOSSUS_TYPES == [3,5,6,7] and Model.HEAVY_ENEMY_TYPES == [3,5,6,7,10,14] and Model.SMALL_ENEMY_TYPES == [0,1,2,4,11,15,17] and Model.FAST_ENEMY_TYPES == [0,2,4,11,15],"Ennemis visés")
	check(Model.COLOSSUS_BONUS == 0.20 and Model.FASTHUNT_BONUS == 0.30 and Model.SMALLHUNT_BONUS == 0.25 and Model.GIANTS_BONUS == 0.40,"Gains des bonus de cibles")
	check(Model.CALTROPS_HIT_SECONDS == 3.0 and Model.STASIS_HIT_SECONDS == 8.0 and Model.SLOW_FACTOR == 0.6 and Model.STASIS_SLOW == 1.5,"Ralentissements")
	var texts: Dictionary = {}
	for code in [11,33,34,45,39,59]: texts[code] = Model.Campaign.BONUSES[code].description
	check(texts[11].contains("+20 %") and texts[33].contains("+30 %") and texts[34].contains("+25 %") and texts[45].contains("+40 %"),"Descriptions des gains")
	check(texts[39].contains("3 s") and texts[39].contains("×0,6") and texts[59].contains("8 s") and texts[59].contains("50 %"),"Descriptions des ralentissements")
	check(OfferEnemies.number(3.0) == "3" and OfferEnemies.number(4.5) == "4,5" and OfferEnemies.number(0.6) == "0,6" and OfferEnemies.number(2.25) == "2,25","Nombres écrits à la française")
	for code in [0,Model.B_REPAIRS,Model.B_MORALE,Model.H_PACT,Model.B_TIGHT,Model.H_PIERCE,Model.H_HUNTER,Model.B_PROMOTION]:
		check(OfferEnemies.facts(code,Model.new()).is_empty(),"Offre %d : aucun aperçu des ennemis" % code)

# ---------------------------------------------------------------- règles partagées
## Ennemis visés : pour les 200 missions, à chaque vague d'offre, les types que le jeu fait vraiment entrer dans les vagues restantes (programme préparé
## au début de chaque vague, `Campaign.schedule`), filtrés par la règle du combat, avec la première vague restante où chacun revient. Rend les types rencontrés.
func verify_target_rules() -> Array[int]:
	var seen: Array[int] = []
	var longest: int = 0
	for number in range(1,201):
		var side: int = number%2
		var m = campaign_model(number,side)
		for wave in OFFER_WAVES:
			m.wave = wave
			m.phase = "bonus"
			var first: Dictionary = {}
			for later in range(wave+1,Model.Campaign.WAVES.size()+1):
				for entry in Model.Campaign.schedule(later,m.wave_set_id,m.extra_groups()):
					var type: int = int(entry.type)
					if type not in seen: seen.append(type)
					if not first.has(type): first[type] = later
			for code in TARGET_CODES:
				var tag: String = "Mission %d, vague %d, %s" % [number,wave,Model.Campaign.BONUSES[code].name]
				var before: String = state_of(m)
				var values: Dictionary = OfferEnemies.facts(code,m)
				check(state_of(m) == before,"%s : lecture seule" % tag)
				var category: Array = Model.COLOSSUS_TYPES if code == 11 else Model.FAST_ENEMY_TYPES if code == 33 else Model.SMALL_ENEMY_TYPES if code == 34 else Model.HEAVY_ENEMY_TYPES
				var expected: Dictionary = {}
				for type in first:
					if type in category: expected[type] = first[type]
				var shown: Dictionary = {}
				var ordered: bool = true
				var previous: int = 0
				for enemy in values.enemies:
					check(not shown.has(enemy.type),"%s : %d une seule fois" % [tag,enemy.type])
					shown[enemy.type] = enemy.wave
					ordered = ordered and int(enemy.wave) >= previous
					previous = int(enemy.wave)
					check(enemy.name == Model.Enemies.for_profile(enemy.type,side).name,"%s : nom de %d pour la faction" % [tag,enemy.type])
				check(shown == expected and ordered,"%s : ennemis %s, attendus %s" % [tag,shown,expected])
				check(values.kind == ("cibles_et_degats" if code == 11 else "cibles") and values.code == code and values.faction == side and values.gain == [20,30,25,40][TARGET_CODES.find(code)],"%s : gain et faction" % tag)
				longest = maxi(longest,values.enemies.size())
				if values.enemies.is_empty():
					note("rule_targets_none")
					if not empty_mission.has(code): empty_mission[code] = [number,wave]
				else: note("rule_colossus" if code == 11 else "rule_targets")
	check(longest <= 6,"Deux rangées de cartes au plus (%d ennemis)" % longest)
	return seen

## Gain annoncé égal aux dégâts du combat : chaque type d'ennemi rencontré et ceux du catalogue, coups directs, explosions ou rebonds et malédictions (atelier de Codex),
## puis les dégâts directs d'un défenseur après le choix, comme en jeu.
func verify_damage(types: Array[int]) -> void:
	var kinds: Array[int] = types.duplicate()
	for type in range(19):
		if type not in kinds: kinds.append(type)
	for side in range(2):
		for code in TARGET_CODES:
			var m := Model.new()
			m.faction = side
			check(m.buy(0,0 if side == 0 else 3),"Achat")
			var values: Dictionary = OfferEnemies.facts(code,m)
			var category: Array = Model.COLOSSUS_TYPES if code == 11 else Model.FAST_ENEMY_TYPES if code == 33 else Model.SMALL_ENEMY_TYPES if code == 34 else Model.HEAVY_ENEMY_TYPES
			var stats: Dictionary = m.get_stats(0)
			stats.reference_secondary = 17.0
			stats.reference_curse = 13.0
			for kind in kinds:
				for component in ["direct","secondary","curse"]:
					var base: float = m._damage_with_bonuses(stats,component,{"type":kind},[])
					var boosted: float = m._damage_with_bonuses(stats,component,{"type":kind},[code])
					var reference: float = float(stats[{"direct":"reference_damage","secondary":"reference_secondary","curse":"reference_curse"}[component]])
					check(is_equal_approx(boosted-base,float(values.gain)*0.01*reference if kind in category else 0.0),"Faction %d, %s, ennemi %d, %s" % [side,Model.Campaign.BONUSES[code].name,kind,component])
			var before: Array = kinds.map(func(kind: int) -> float: return m.damage_for(m.get_stats(0),"direct",{"type":kind}))
			m.wave = 4
			choose(m,code)
			for index in range(kinds.size()):
				var after: float = m.damage_for(m.get_stats(0),"direct",{"type":kinds[index]})
				check(is_equal_approx(after,float(before[index])*(1.0+float(values.gain)*0.01) if kinds[index] in category else float(before[index])),"Faction %d, %s choisi, ennemi %d" % [side,Model.Campaign.BONUSES[code].name,kinds[index]])

## Les noms de tous les ennemis rencontrés tiennent dans leur carte (248 px en 16 px), dans les deux factions.
func verify_names(types: Array[int]) -> void:
	var probe := Label.new()
	root.add_child(probe)
	for type in types:
		for side in range(2):
			var name: String = Model.Enemies.for_profile(type,side).name
			check(not name.is_empty() and width(probe,name,16) <= 248.0,"Ennemi %d, faction %d : « %s » tient dans sa carte" % [type,side,name])
	probe.free()

## Ralentissements : durée au premier tir après le choix, défenseurs dont le ralentissement s'allonge, comparés au combat ; un second tir ne renouvelle pas l'effet,
## un champion Insensible y résiste ; règles d'avant la v0.254 (ralenti à l'apparition) : pas d'aperçu.
func verify_slow_rules(side: int) -> void:
	var base: int = 0 if side == 0 else 3
	var aux: int = 30 if side == 0 else 33
	var deployments: Array = [[],[aux],[aux,aux],[base,aux],[base]]
	if side == 0: deployments.append([aux,48]) # Paladin du Rempart : ralentit 1,5 s
	for units in deployments:
		for code in SLOW_CODES:
			for owned in [[],[Model.B_STASIS if code == Model.B_CALTROPS else Model.B_CALTROPS]]:
				var m = slow_model(side)
				for slot in range(units.size()): check(m.buy(slot,units[slot]),"Achat de %d" % units[slot])
				if units.size() > 1: check(m.upgrade(0) and m.upgrade(0),"Niveau 3")
				m.bonuses.assign(owned)
				m.wave = 4
				var tag: String = "Faction %d, %s, %s, acquis %s" % [side,Model.Campaign.BONUSES[code].name,units,owned]
				var before: String = state_of(m)
				var values: Dictionary = OfferEnemies.facts(code,m)
				check(state_of(m) == before,"%s : lecture seule" % tag)
				var stasis: bool = code == Model.B_STASIS
				var seconds: float = 8.0 if stasis or Model.B_STASIS in owned else 3.0
				check(values.kind == "ralentissements" and values.code == code and values.seconds == seconds and values.scale == 8.0 and values.factor == 0.6 and values.stretch == (50 if stasis else 0),"%s : durée et échelle" % tag)
				var stats: Array = []
				for slot in range(units.size()): stats.append(m.get_stats(slot))
				choose(m,code)
				var expected: Array = []
				for slot in range(units.size()):
					var old: float = float(stats[slot].get("slow_seconds",0.0))
					var now: float = float(m.get_stats(slot).get("slow_seconds",0.0))
					check(is_equal_approx(now,old*(1.5 if stasis and Model.B_STASIS not in owned else 1.0)),"%s : ralentissement de %d" % [tag,slot])
					if not is_equal_approx(old,now):
						var defender: Dictionary = m.defenders[slot]
						expected.append({"slot":slot,"type":int(defender.type),"level":int(defender.level),"branch":int(defender.get("branch",-1)),"name":str(Model.ROSTER[defender.type].get("short_name",Model.ROSTER[defender.type].name)),"before":old,"after":now})
				check(values.units == expected,"%s : défenseurs %s, attendus %s" % [tag,values.units,expected])
				if stasis: note("rule_stretch" if not expected.is_empty() else "rule_stretch_none")
				if not owned.is_empty(): note("rule_owned")
				# Premier tir direct après le choix : ralenti `seconds`, sans renouvellement ; fin de l'effet ; champion Insensible.
				var enemy: Dictionary = Model.make_enemy(95,1,0.0,m.faction)
				m.elapsed = 1.0
				m._trap_on_first_hit(enemy)
				check(Model.enemy_is_slowed(enemy) and is_equal_approx(float(enemy.slow_until)-m.elapsed,values.seconds),"%s : ralenti %s s au premier tir" % [tag,values.seconds])
				m.elapsed += 0.5
				m._trap_on_first_hit(enemy)
				check(is_equal_approx(float(enemy.slow_until)-m.elapsed,float(values.seconds)-0.5),"%s : pas renouvelé au second tir" % tag)
				m.enemies.assign([enemy])
				m.elapsed = float(enemy.slow_until)
				m._end_slows()
				check(not Model.enemy_is_slowed(enemy),"%s : fin de l'effet" % tag)
				var immune: Dictionary = Model.make_enemy(96,1,0.0,m.faction)
				m._make_champion(immune,["immune"])
				m._trap_on_first_hit(immune)
				check(not Model.enemy_is_slowed(immune),"%s : champion Insensible" % tag)
				note("rule_immune")
				note("rule_slows")
	var legacy = slow_model(side)
	legacy.rules_v254 = false
	check(legacy.buy(0,aux),"Achat")
	for code in SLOW_CODES: check(OfferEnemies.facts(code,legacy).is_empty(),"Faction %d, règles d'avant la v0.254 : pas d'aperçu" % side)
	note("rule_history")

# ---------------------------------------------------------------- dessin
## Ennemis visés : Cratère Fumant après la vague 4 et Gué après la vague 8 (ateliers de Codex), mission sans ennemi prévu, Chasse aux colosses sans défenseur.
func verify_target_drawing(side: int) -> void:
	var cases: Array = []
	for code in TARGET_CODES:
		cases.append([code,"ash_crater","ash_golems",4,true])
		cases.append([code,"valley_ford","ford",8,true])
	for code in empty_mission: cases.append([code,-1,"",0,true])
	cases.append([11,"ash_crater","ash_golems",6,false])
	for case in cases:
		var code: int = case[0]
		var m: RefCounted
		var wave: int = case[3]
		if case[1] is int:
			var mission: Array = empty_mission[code]
			m = campaign_model(mission[0],side,false)
			wave = mission[1]
		else:
			m = Model.new(true,Maps.for_id(case[1]))
			check(m.configure_wave_set(case[2]),"Rencontres %s" % case[2])
		var s = scene(side,m)
		if case[4]: check(m.buy(0,0 if side == 0 else 3) and m.buy(1,1 if side == 0 else 4),"Achats")
		offer(s,code,wave)
		var values: Dictionary = OfferEnemies.facts(code,m)
		var tag: String = "Faction %d, %s, %s, vague %d" % [side,Model.Campaign.BONUSES[code].name,m.map_definition.get("id",""),wave]
		var before: String = state_of(m)
		s._update_interface()
		check(state_of(m) == before,"%s : lecture seule" % tag)
		var sheet: Control = s.bonus_sheets[0]
		check(sheet != null and sheet.get_parent() == s.bonus_impact_scrollers[0] and not s.bonus_impacts[0].visible and all_ignore(sheet) and sheet.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : fiche à la place du texte" % tag)
		check(s.bonus_impact_titles[0].text == TITLE_TARGETS and s.bonus_impact_titles[0].visible and not s.bonus_paid_note.visible,"%s : titre de la zone" % tag)
		check(s.bonus_impacts[0].text == Main._tie_percent(s._bonus_impact_text(code)),"%s : texte de l'aperçu gardé" % tag)
		if sheet != null: draw_targets(s,sheet,values,tag)
		s.free()

func draw_targets(s: Node, sheet: Control, values: Dictionary, tag: String) -> void:
	var enemies: Array = values.enemies
	check(label_ok(sheet.get_child(0),"Dégâts +%d %%" % values.gain,Rect2(0,0,150,29),20,"d8e8cc"),"%s : gain" % tag)
	check(picture_ok(sheet.get_child(1),Rect2(154,0,24,24),Portraits.icon("degats_24")),"%s : pictogramme des dégâts" % tag)
	var height: float = 88.0
	if enemies.is_empty():
		check(label_ok(sheet.get_child(2),"Aucun ennemi prévu ne correspond à ce bonus.",Rect2(0,50,960,24),16,"b1c5b9"),"%s : aucun ennemi prévu" % tag)
		note("draw_targets_none")
	else:
		for rank in range(enemies.size()):
			var enemy: Dictionary = enemies[rank]
			var card = sheet.get_child(2+rank) if 2+rank < sheet.get_child_count() else null
			check(panel_ok(card,Rect2(331*(rank%3),39+61*(rank/3),315,55),"1d3028","") and card.get_child_count() == 3,"%s : carte %d" % [tag,rank])
			if card == null or card.get_child_count() < 3: continue
			check(picture_ok(card.get_child(0),Rect2(9,8,42,39),Portraits.enemy(enemy.type,values.faction)),"%s : portrait de %s" % [tag,enemy.name])
			check(label_ok(card.get_child(1),enemy.name,Rect2(61,5,248,24),16,"e0dbbf"),"%s : nom de %s" % [tag,enemy.name])
			check(label_ok(card.get_child(2),"Dès la vague %d" % enemy.wave,Rect2(61,29,240,22),13,"b1c5b9"),"%s : vague de %s" % [tag,enemy.name])
		height = 39.0+61.0*ceilf(enemies.size()/3.0)
		note("draw_targets")
	var after: int = 2+maxi(1,enemies.size())
	if int(values.code) != 11:
		check(sheet.get_child_count() == after and sheet.custom_minimum_size == Vector2(994,height),"%s : liste seule, %d px" % [tag,int(height)])
		return
	check(label_ok(sheet.get_child(after),"Dégâts par défenseur",Rect2(0,height+8,990,24),14,"d4c195"),"%s : légende des dégâts" % tag)
	check(sheet.get_child_count() > after+1 and sheet.get_child(after+1).position.y == height+40.0,"%s : lignes ou texte 40 px sous la liste" % tag)
	if s.impact_units.is_empty():
		check(sheet.get_child_count() == after+2 and sheet.get_child(after+1) is Label and sheet.custom_minimum_size.y == height+40.0+sheet.get_child(after+1).size.y,"%s : reste du texte" % tag)
		note("draw_colossus_text")
	else:
		var rows: Array = sheet.get_children().filter(func(child: Node) -> bool: return child is Panel and child.has_meta("slot"))
		check(rows.size() == s.impact_units.size() and rows.all(func(row: Panel) -> bool: return row.position.y > height+40.0),"%s : une ligne par défenseur" % tag)
		note("draw_colossus_rows")

## Ralentissements : Chausse-trappes, Temps suspendu avec un, deux ou aucun défenseur qui ralentit, Chausse-trappes avec Temps suspendu déjà acquis.
func verify_slow_drawing(side: int) -> void:
	var base: int = 0 if side == 0 else 3
	var aux: int = 30 if side == 0 else 33
	for case in [[39,[aux],[]],[59,[aux],[]],[59,[aux,aux],[]],[59,[base],[]],[59,[],[]],[39,[aux],[59]]]:
		var code: int = case[0]
		var m = slow_model(side)
		var s = scene(side,m)
		for slot in range(case[1].size()): check(m.buy(slot,case[1][slot]),"Achat")
		if case[1].size() > 1:
			check(m.upgrade(1) and m.upgrade(1) and m.upgrade(1,0),"Niveau 4, première spécialisation") # insigne « 4A » sur le portrait (« 4B » sans spécialisation lue)
			note("draw_specialized")
		m.bonuses.assign(case[2])
		offer(s,code)
		var values: Dictionary = OfferEnemies.facts(code,m)
		var tag: String = "Faction %d, %s, %s, acquis %s" % [side,Model.Campaign.BONUSES[code].name,case[1],case[2]]
		var before: String = state_of(m)
		s._update_interface()
		check(state_of(m) == before,"%s : lecture seule" % tag)
		var sheet: Control = s.bonus_sheets[0]
		check(sheet != null and sheet.get_parent() == s.bonus_impact_scrollers[0] and not s.bonus_impacts[0].visible and all_ignore(sheet) and sheet.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : fiche à la place du texte" % tag)
		check(s.bonus_impact_titles[0].text == TITLE_SLOWS and s.bonus_impact_titles[0].visible,"%s : titre de la zone" % tag)
		if sheet == null:
			s.free()
			continue
		var height: float = draw_slows(sheet,values,tag)
		check(sheet.custom_minimum_size == Vector2(994,height),"%s : hauteur de %d px" % [tag,int(height)])
		if code == 59 and values.units.size() == 1: check(not await scrollbar(s),"%s : sans défilement" % tag)
		if not case[2].is_empty(): note("draw_owned")
		s.free()
	# Durées courtes, qu'aucune offre ne donne avec les règles actuelles : « Fin de cet effet » reste à x = 115 au moins, à droite d'« Impact » (maquette 993e260c).
	for seconds in [0.5,1.0,2.0,2.5,3.0]:
		var short := Control.new()
		root.add_child(short)
		var values := {"kind":"ralentissements","code":Model.B_CALTROPS,"seconds":seconds,"scale":8.0,"factor":0.6,"stretch":0,"units":[]}
		check(OfferEnemies.draw(short,values) == 116.0,"Faction %d, durée de %s s : hauteur" % [side,seconds])
		draw_slows(short,values,"Faction %d, durée de %s s" % [side,seconds])
		check(short.get_child(0).get_child(8).position.x == (115.0 if seconds <= 2.5 else 153.0),"Faction %d, durée de %s s : fin de l'effet" % [side,seconds])
		note("draw_short")
		short.free()

func draw_slows(sheet: Control, values: Dictionary, tag: String) -> float:
	var box = sheet.get_child(0)
	check(panel_ok(box,Rect2(0,0,652,116),"1d3028","506e68") and box.get_child_count() == 9,"%s : cadre de 652 × 116 px" % tag)
	if box.get_child_count() < 9: return 0.0
	var filled: float = roundf(605.0*float(values.seconds)/8.0)
	check(picture_ok(box.get_child(0),Rect2(14,12,24,24),Portraits.icon("ralentissement_24")) and picture_ok(box.get_child(1),Rect2(28,26,16,16),Portraits.icon("si_premier_tir_16")),"%s : pictogrammes" % tag)
	check(label_ok(box.get_child(2),"Vitesse de l’ennemi ×0,6",Rect2(53,12,320,25),18,"d8e8cc"),"%s : vitesse" % tag)
	check(label_ok(box.get_child(3),"%s s de ralentissement" % OfferEnemies.number(values.seconds),Rect2(396,12,240,25),18,"a7e4f0",HORIZONTAL_ALIGNMENT_RIGHT),"%s : durée" % tag)
	check(strip_ok(box.get_child(4),Rect2(16,54,605,9),"42564d") and strip_ok(box.get_child(5),Rect2(16,54,filled,9),"95d4e4") and strip_ok(box.get_child(6),Rect2(14+filled,50,3,17),"c9f3f8"),"%s : ligne de temps sur 8 s" % tag)
	check(label_ok(box.get_child(7),"Impact",Rect2(16,78,120,23),14,"b1c5b9") and label_ok(box.get_child(8),"Fin de cet effet",Rect2(maxf(115.0,16.0+filled-90.0),78,125,23),14,"b1c5b9"),"%s : début et fin de l'effet" % tag)
	if int(values.code) != 59:
		check(sheet.get_child_count() == 1,"%s : frise seule" % tag)
		note("draw_caltrops")
		return 116.0
	note("draw_stretch")
	var units: Array = values.units
	if units.is_empty():
		check(sheet.get_child_count() == 2 and label_ok(sheet.get_child(1),"+50 % à la durée des ralentissements de vos défenseurs",Rect2(0,133,590,23),14,"b1c5b9"),"%s : allongement seul" % tag)
		note("draw_stretch_alone")
		return 156.0
	check(sheet.get_child_count() == 2+2*units.size(),"%s : une ligne par défenseur qui ralentit" % tag)
	for rank in range(units.size()):
		var unit: Dictionary = units[rank]
		var portrait = sheet.get_child(1+2*rank)
		check(portrait is Portraits.Portrait and portrait.position == Vector2(4,133+50*rank) and portrait.size == Vector2(40,44) and portrait.texture == Portraits.unit(unit.type) and portrait.badge == Portraits.badge_for(unit.level,unit.branch),"%s : portrait %d" % [tag,rank])
		check(label_ok(sheet.get_child(2+2*rank),"%s · %s → %s s" % [unit.name,OfferEnemies.number(unit.before),OfferEnemies.number(unit.after)],Rect2(57,134+50*rank,480,25),17,"e0dbbf"),"%s : durées de %s" % [tag,unit.name])
	var last: float = 50.0*(units.size()-1)
	check(label_ok(sheet.get_child(sheet.get_child_count()-1),"+50 % à la durée des ralentissements de vos défenseurs",Rect2(57,163+last,590,23),14,"b1c5b9"),"%s : allongement" % tag)
	if units.size() > 1: note("draw_stretch_rows")
	return 186.0+last

## Rapports d'avant la v0.254 (ralentis à l'apparition) : le détail garde sa présentation précédente.
func verify_history(side: int) -> void:
	for code in SLOW_CODES:
		var m = slow_model(side)
		m.rules_v254 = false
		var s = scene(side,m)
		check(m.buy(0,30 if side == 0 else 33),"Achat")
		offer(s,code)
		var sheet: Control = s.bonus_sheets[0]
		if code == Model.B_CALTROPS:
			check(sheet == null and s.bonus_impacts[0].visible and s.bonus_impact_titles[0].text == "Avec votre défense actuelle","Faction %d, Chausse-trappes, anciennes règles : texte" % side)
			note("history_text")
		else:
			check(sheet != null and sheet.get_child(0) is Panel and sheet.get_child(0).has_meta("slot") and s.bonus_impact_titles[0].text == "Avec votre défense actuelle","Faction %d, Temps suspendu, anciennes règles : lignes des défenseurs" % side)
			note("history_rows")
		s.free()

## Fiche gardée tant que rien ne change ; refaite à une autre vague (ennemis restants) et après un achat (défenseurs qui ralentissent).
func verify_refresh(side: int) -> void:
	var m := Model.new(true,Maps.for_id("ash_crater"))
	check(m.configure_wave_set("ash_golems"),"Rencontres")
	var s = scene(side,m)
	offer(s,Model.B_GIANTS,2)
	var first: Control = s.bonus_sheets[0]
	s._update_interface()
	check(first != null and s.bonus_sheets[0] == first,"Faction %d : aperçu gardé" % side)
	note("kept")
	offer(s,Model.B_GIANTS,6)
	var later: Control = s.bonus_sheets[0]
	var values: Dictionary = OfferEnemies.facts(Model.B_GIANTS,m)
	check(later != null and later != first and later.get_child_count() == 2+maxi(1,values.enemies.size()) and values.enemies.all(func(enemy: Dictionary) -> bool: return int(enemy.wave) >= 7),"Faction %d : aperçu refait à la vague 6" % side)
	note("rebuilt_wave")
	s.free()
	var slow = slow_model(side)
	var t = scene(side,slow)
	check(slow.buy(0,30 if side == 0 else 33),"Achat")
	offer(t,Model.B_STASIS)
	var one: Control = t.bonus_sheets[0]
	check(one != null and one.get_child_count() == 4,"Faction %d : un défenseur qui ralentit" % side)
	slow.phase = "preparation"
	check(slow.buy(1,30 if side == 0 else 33),"Second achat")
	offer(t,Model.B_STASIS)
	check(t.bonus_sheets[0] != one and t.bonus_sheets[0].get_child_count() == 6,"Faction %d : aperçu refait après un achat" % side)
	note("rebuilt_defender")
	t.free()
