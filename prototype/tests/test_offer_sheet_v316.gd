extends SceneTree
## Exemples calculés par le jeu dans le détail des offres (v0.316) : quatre maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026.
## - Seuils de PV (b381e1a6) : Premier sang (R-31) et Coup de grâce (R-32).
## - Perce-armures (53a1c48c, H-10).
## - Champions et boss (be94bd1c) : Chasseur de champions (H-01) et Prime des champions (H-02).
## - Exécution (a365a5fd, R-45).
## Valeurs écrites telles quelles d'après les ateliers de Codex. Chaque exemple est comparé à la partie jouée : dégâts, butin et exécution du moteur.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const OfferExamples = preload("res://scripts/offer_examples.gd")
const Portraits = preload("res://scripts/portraits.gd")
const CODES := [30,31,69,60,61,44]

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
		for recent in [true,false]:
			verify_thresholds_rule(side,recent)
			verify_pierce_rule(side,recent)
			verify_champions_rule(side,recent)
		verify_execute_rule(side)
	for side in range(2):
		await verify_drawing(side)
		verify_refresh(side)
	for key in ["rule_first","rule_finish","rule_sweep","rule_pierce","rule_pierce_old","rule_hunter","rule_bounty","rule_champions_old","rule_execute","rule_execute_edges",
			"draw_first","draw_finish","draw_pierce","draw_hunter","draw_bounty","draw_execute","kept"]:
		check(tally.get(key,0) > 0,"Cas rencontré : "+key)
	print("Cas rencontrés : ",tally)
	print("OFFER_SHEET_V316_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
## Partie de campagne en Héroïque (bonus héroïques et champions du chapitre `chapter`), un défenseur posé.
func campaign(side: int, chapter: int = 9) -> RefCounted:
	var m := Model.new()
	check(m.configure_difficulty(1) and m.configure_heroic_bonuses(chapter) and m.configure_champions(chapter),"Héroïque, chapitre %d" % chapter)
	m.faction = side
	check(m.buy(0,0 if side == 0 else 3),"Achat")
	return m

func scene(side: int) -> Node:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	var m := Model.new()
	check(m.configure_difficulty(1) and m.configure_heroic_bonuses(14) and m.configure_champions(14),"Héroïque, chapitre 14")
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	check(m.buy(0,0 if side == 0 else 3),"Achat")
	return s

func offer(s: Node, code: int) -> void:
	var m = s.model
	m.wave = 4
	m.phase = "bonus"
	m.heroic_choice = code >= 60
	m.bonus_offer.assign([code,Model.H_ARSENAL] if code >= 60 else [code,0,1])
	s._update_bonus_panel()
	s._open_bonus_details(0)

func state_of(m) -> String:
	return JSON.stringify([m.gold,m.fortress_hp,m.max_hp,m.bonuses,m.defenders,m.bonus_offer,m.wave,m.phase,m.total_income,m.enemies,m.event_log.size(),m.killed,m.total_killed,m.faction,m.rules_v261,m.rules_v271,str(m.rng.state)])

## Tir direct de 20 dégâts de base par le défenseur posé, comme l'atelier de Codex.
func codex_shot(m, kind: int, protection: String, owned: Array) -> int:
	m.bonuses.assign(owned)
	var enemy: Dictionary = Model.make_enemy(95,kind,0.0,m.faction)
	if not protection.is_empty(): m._make_champion(enemy,[protection])
	if protection == "shield": enemy.shield = 20.0
	var hp: float = enemy.hp
	var stats: Dictionary = m.get_stats(0)
	stats.reference_damage = 20.0
	stats.direct_bonus = 0.0
	var shot: float = m.damage_for(stats,"direct",enemy)
	m.enemies.assign([enemy])
	m._apply_damage({95:shot})
	m.enemies.clear()
	m.bonuses.clear()
	return roundi(hp-enemy.hp)

func codex_kill(m, kind: int, champion: bool, owned: Array) -> Dictionary:
	m.bonuses.assign(owned)
	var target: Dictionary = Model.make_enemy(95,kind,0.0,m.faction)
	if champion: m._make_champion(target,["haste"])
	var stats: Dictionary = m.get_stats(0)
	stats.reference_damage = 20.0
	stats.direct_bonus = 0.0
	var damage := roundi(m.damage_for(stats,"direct",target))
	var gold: int = m.gold
	m.enemies.assign([target])
	m._apply_damage({95:target.hp+1.0})
	m.enemies.clear()
	m.bonuses.clear()
	return {"damage":damage,"reward":m.gold-gold}

func codex_hit(m, kind: int, hp: float, damage: float, shield: float = 0.0, risen: bool = false) -> Dictionary:
	var enemy: Dictionary = Model.make_enemy(95,kind,0.0,m.faction)
	enemy.hp = hp
	enemy.max_hp = 100.0
	enemy.risen = risen
	if shield > 0.0: enemy.shield = shield
	m.enemies.assign([enemy])
	m.event_log.clear()
	m._apply_damage({95:damage})
	return {"hp":maxf(0.0,float(enemy.hp)),"executed":m.event_log.any(func(line): return " exécution " in str(line)),"risen":bool(enemy.risen)}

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

func frame_ok(item: Node, area: Rect2, border: String) -> bool:
	if not item is Panel: return false
	var style: StyleBoxFlat = item.get_theme_stylebox("panel") as StyleBoxFlat
	return style != null and style.bg_color == Color("1d3028") and style.border_color == Color(border) and style.border_width_left == 1 and style.border_width_top == 1 \
		and style.border_width_right == 1 and style.border_width_bottom == 1 and style.corner_radius_top_left == 4 and style.corner_radius_bottom_right == 4 \
		and item.position == area.position and item.size == area.size and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func picture_ok(item: Node, area: Rect2, texture: Texture2D) -> bool:
	return item is TextureRect and item.position == area.position and item.size == area.size and texture != null and item.texture == texture and item.mouse_filter == Control.MOUSE_FILTER_IGNORE \
		and item.expand_mode == TextureRect.EXPAND_IGNORE_SIZE and item.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED

func bar_ok(item: Node, area: Rect2, color: String) -> bool:
	return item is ColorRect and item.position == area.position and item.size == area.size and item.color == Color(color) and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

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
	check(OfferExamples.CODES == [Model.B_FIRST,Model.B_FINISH,Model.H_PIERCE,Model.H_HUNTER,Model.H_CHAMPION_GOLD,Model.B_EXECUTE] and OfferExamples.CODES == CODES,"Six offres concernées")
	check(OfferExamples.ALONE == ["thresholds","pierce","hunter","bounty","execute"],"Exemples seuls")
	check(OfferExamples.TITLES == {"thresholds":"Exemples pour un ennemi à 100 PV maximum","pierce":"Exemples pour un tir direct de 20 dégâts de base","hunter":"Exemples pour un tir de 20 dégâts de base",
		"bounty":"Exemples de butin à l’élimination","execute":"Exemples pour un coup de 1 PV sur des cibles à 100 PV maximum"},"Titres de Codex")
	check(OfferExamples.THRESHOLD_HEIGHT == 142.0 and OfferExamples.PIERCE_HEIGHT == 182.0 and OfferExamples.CHAMPION_HEIGHT == 124.0 and OfferExamples.EXECUTE_HEIGHT == 196.0,"Hauteurs des fiches")
	check(OfferExamples.SHOT == 20.0 and OfferExamples.SHIELD == 20.0 and OfferExamples.HIT == 1.0 and OfferExamples.EXAMPLE_MAX == 100.0,"Valeurs des exemples")
	for code in [0,Model.B_REPAIRS,Model.B_LAST,Model.H_FORGE,Model.B_GIANTS]:
		check(OfferExamples.facts(code,Model.new()).is_empty(),"Offre %d : aucun exemple" % code)

# ---------------------------------------------------------------- règles partagées
## Seuils : gain et composantes de l'exemple égaux aux dégâts du moteur avec et sans le bonus ; condition vérifiée de part et d'autre des seuils.
func verify_thresholds_rule(side: int, recent: bool) -> void:
	var m = campaign(side)
	m.rules_v271 = recent
	var horde: bool = side == 1 and recent
	var stats: Dictionary = {"reference_damage":20.0,"reference_secondary":20.0,"reference_curse":20.0,"direct_bonus":0.0,"secondary_bonus":0.0,"curse_bonus":0.0}
	for code in [Model.B_FIRST,Model.B_FINISH]:
		var first: bool = code == Model.B_FIRST
		var before: String = state_of(m)
		var values: Dictionary = OfferExamples.facts(code,m)
		check(state_of(m) == before,"Seuils, faction %d : lecture seule" % side)
		var want: Array = [[100,"PV au maximum",(40 if horde else 25),horde],[99,"PV entamés",0,false]] if first else [[50,"À la moitié des PV",0,false],[49,"Sous la moitié des PV",30,true]]
		check(values.kind == "thresholds" and values.samples.size() == 2,"Seuils %d : deux exemples" % code)
		for index in range(mini(2,values.samples.size())):
			var sample: Dictionary = values.samples[index]
			var w: Array = want[index]
			check(sample.hp == w[0] and sample.label == w[1] and sample.gain == w[2] and (sample.gain == 0 or sample.all_damage == w[3]),"Seuils %d, faction %d, %s : exemple %d (%s)" % [code,side,"actuelles" if recent else "anciennes",index,sample])
			var victim: Dictionary = {"type":1,"hp":float(sample.hp),"max_hp":100.0}
			for part in ["direct","secondary","curse"]:
				m.bonuses.clear()
				var plain: float = m.damage_for(stats,part,victim)
				m.bonuses.append(code)
				var boosted: float = m.damage_for(stats,part,victim)
				m.bonuses.clear()
				var applies: bool = sample.gain > 0 and (part == "direct" or sample.all_damage)
				check(is_equal_approx(boosted,plain*(1.0+(float(sample.gain)/100.0 if applies else 0.0))),"Seuils %d, faction %d : dégâts %s joués à %d PV" % [code,side,part,sample.hp])
		note("rule_first" if first else "rule_finish")
		# Condition du moteur autour des seuils, avec des PV maximum entiers ou fractionnaires (atelier de Codex).
		for cap in [13.68,100.0,225.0]:
			for part in ["direct","secondary","curse"]:
				for ratio in [1.0,0.999,0.5,0.499,0.49]:
					var enemy: Dictionary = {"type":1,"hp":cap*ratio,"max_hp":cap}
					var eligible: bool = (ratio == 1.0 and (part == "direct" or horde)) if first else ratio < 0.5
					var gain: float = (0.40 if horde else 0.25) if first else 0.30
					check(is_equal_approx(m._victim_bonus(part,enemy,[code]),gain if eligible else 0.0),"Seuils %d : %s à %.3f de %.2f PV" % [code,part,ratio,cap])
					note("rule_sweep")

## Perce-armures : tirs de l'exemple égaux à ceux d'une partie de campagne (atelier de Codex), avec et sans le bonus.
func verify_pierce_rule(side: int, recent: bool) -> void:
	var m = campaign(side)
	m.rules_v261 = recent
	var before: String = state_of(m)
	var values: Dictionary = OfferExamples.facts(Model.H_PIERCE,m)
	check(state_of(m) == before,"Perce-armures, faction %d : lecture seule" % side)
	var heavy: int = 30 if recent else 25
	check(values.kind == "pierce" and values.shots.shield == [0,20] and values.shots.armored == [14,20] and values.shots.heavy == [20,heavy] and values.shots.kept and values.gain == (50 if recent else 25),
		"Perce-armures, faction %d, %s : %s" % [side,"actuelles" if recent else "anciennes",values])
	var played: Array = []
	for key in ["shield","armored","heavy"]:
		var pair: Array = []
		for owned in [[],[Model.H_PIERCE]]: pair.append(codex_shot(m,3 if key == "heavy" else 1,"" if key == "heavy" else key,owned))
		played.append(pair)
	check(played == [values.shots.shield,values.shots.armored,values.shots.heavy],"Perce-armures, faction %d : tirs joués %s" % [side,played])
	note("rule_pierce" if recent else "rule_pierce_old")

## Champions et boss : dégâts et butin de l'exemple égaux à ceux d'une partie de campagne (atelier de Codex).
func verify_champions_rule(side: int, recent: bool) -> void:
	for code in [Model.H_HUNTER,Model.H_CHAMPION_GOLD]:
		var m = campaign(side,1)
		m.rules_v261 = recent
		var before: String = state_of(m)
		var values: Dictionary = OfferExamples.facts(code,m)
		check(state_of(m) == before,"Champions, faction %d : lecture seule" % side)
		var boss: String = str(Model.Enemies.for_profile(7,side).name)
		check(values.kind == ("hunter" if code == Model.H_HUNTER else "bounty") and values.faction == side and values.boss_name == boss and boss == ("Chef de guerre orc" if side == 0 else "Maréchal de l’Alliance"),"Champions %d, faction %d : boss %s" % [code,side,boss])
		var ordinary: Dictionary = codex_kill(m,1,false,[])
		for key in ["champion","boss"]:
			var played: Array = []
			for owned in [[],[code]]: played.append(codex_kill(m,7 if key == "boss" else 1,key == "champion",owned))
			check(values[key] == played,"Champions %d, faction %d, %s : %s joué %s" % [code,side,key,values[key],played])
		if code == Model.H_HUNTER:
			var boosted: int = 40 if recent else 32
			check(values.gain == (100 if recent else 60) and values.champion[0].damage == 20 and values.champion[1].damage == boosted and values.boss[0].damage == 20 and values.boss[1].damage == boosted \
				and values.champion[0].reward == values.champion[1].reward and values.boss[0].reward == values.boss[1].reward,"Chasseur de champions, faction %d : %s" % [side,values])
			note("rule_hunter")
		else:
			check(values.champion[0].reward == 2*ordinary.reward and values.champion[1].reward-values.champion[0].reward == (50 if recent else 30) and values.boss[0] == values.boss[1] \
				and values.champion[0].damage == values.champion[1].damage,"Prime des champions, faction %d : %s" % [side,values])
			note("rule_bounty")
		if not recent: note("rule_champions_old")

## Exécution : les quatre coups de l'exemple joués dans une partie qui a choisi le bonus ; cas limites du moteur (atelier de Codex).
func verify_execute_rule(side: int) -> void:
	var m = campaign(side,1)
	var before: String = state_of(m)
	var values: Dictionary = OfferExamples.facts(Model.B_EXECUTE,m)
	check(state_of(m) == before,"Exécution, faction %d : lecture seule" % side)
	var boss: String = str(Model.Enemies.for_profile(7,side).name)
	var want: Array = [[1,"Seuil exact",11,10,false,false,10],[1,"Sous le seuil",10,9,true,false,0],[7,boss,10,9,false,false,9],[Model.Revenant.TYPE,"Revenant",10,9,true,true,50]]
	check(values.kind == "execute" and values.faction == side and values.cases.size() == 4,"Exécution, faction %d : quatre cas" % side)
	for index in range(mini(4,values.cases.size())):
		var case: Dictionary = values.cases[index]
		var w: Array = want[index]
		check([case.type,case.name,case.before,case.after,case.executed,case.risen,case.hp] == w,"Exécution, faction %d : cas %d %s" % [side,index,case])
	# Sans le bonus, rien n'est achevé ; avec le bonus choisi, les coups joués donnent les cas montrés.
	check(codex_hit(m,1,10,1) == {"hp":9.0,"executed":false,"risen":false},"Exécution, faction %d : sans le bonus" % side)
	m.wave = 4;m.phase = "bonus";m.bonus_offer.assign([Model.B_EXECUTE,0,1])
	check(m.choose_bonus(Model.B_EXECUTE),"Exécution choisie")
	for index in range(mini(4,values.cases.size())):
		var case: Dictionary = values.cases[index]
		var played: Dictionary = codex_hit(m,int(case.type),float(case.before),1.0)
		check(roundi(played.hp) == case.hp and played.executed == case.executed and played.risen == case.risen,"Exécution, faction %d : cas %d joué %s" % [side,index,played])
	note("rule_execute")
	check(codex_hit(m,Model.Revenant.TYPE,10,1,0,true) == {"hp":0.0,"executed":true,"risen":true},"Revenant déjà relevé")
	check(codex_hit(m,1,9,1,4) == {"hp":9.0,"executed":false,"risen":false},"Coup absorbé")
	check(codex_hit(m,1,9,0) == {"hp":9.0,"executed":false,"risen":false},"Coup sans dégâts")
	check(codex_hit(m,1,9,9) == {"hp":0.0,"executed":false,"risen":false},"Coup fatal")
	check(codex_hit(m,1,11,1.01).executed,"Juste sous le seuil")
	note("rule_execute_edges")

# ---------------------------------------------------------------- dessin
func verify_drawing(side: int) -> void:
	for code in CODES:
		var s = scene(side)
		var m = s.model
		var tag: String = "Faction %d, %s" % [side,Model.Campaign.BONUSES[code].name]
		var values: Dictionary = OfferExamples.facts(code,m)
		offer(s,code)
		var before: String = state_of(m)
		s._update_interface()
		check(state_of(m) == before,"%s : lecture seule" % tag)
		var sheet: Control = s.bonus_sheets[0]
		check(sheet != null and sheet.get_parent() == s.bonus_impact_scrollers[0] and not s.bonus_impacts[0].visible and all_ignore(sheet) and sheet.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : exemples à la place du texte" % tag)
		check(s.bonus_impact_titles[0].text == OfferExamples.TITLES[values.kind] and s.bonus_impact_titles[0].visible and not s.bonus_paid_note.visible,"%s : titre « %s »" % [tag,OfferExamples.TITLES[values.kind]])
		check(s.bonus_impacts[0].text == Main._tie_percent(s._bonus_impact_text(code)),"%s : texte de l'aperçu gardé" % tag)
		if sheet == null:
			s.free()
			continue
		check(not await scrollbar(s),"%s : sans barre de défilement" % tag)
		match str(values.kind):
			"thresholds": draw_thresholds(sheet,values,tag)
			"pierce": draw_pierce(sheet,values,tag)
			"hunter","bounty": draw_champions(sheet,values,side,tag)
			"execute": draw_execute(sheet,values,side,tag)
		note({30:"draw_first",31:"draw_finish",69:"draw_pierce",60:"draw_hunter",61:"draw_bounty",44:"draw_execute"}[code])
		s.free()

func draw_thresholds(sheet: Control, values: Dictionary, tag: String) -> void:
	check(sheet.custom_minimum_size == Vector2(994,142) and sheet.get_child_count() == 2,"%s : fiche de 994 × 142 px, deux cadres" % tag)
	for index in range(mini(2,sheet.get_child_count())):
		var sample: Dictionary = values.samples[index]
		var box = sheet.get_child(index)
		var gain: int = sample.gain
		check(frame_ok(box,Rect2(434*index,0,414,125),"809770" if gain > 0 else "4b6154") and box.get_child_count() == 7,"%s : cadre %d" % [tag,index])
		if box.get_child_count() != 7: continue
		check(picture_ok(box.get_child(0),Rect2(13,10,24,24),Portraits.icon("pv_24")),"%s : cœur %d" % [tag,index])
		check(label_ok(box.get_child(1),sample.label,Rect2(45,11,252,22),17,"e0dbbf"),"%s : condition %d" % [tag,index])
		check(label_ok(box.get_child(2),"%d / 100 PV" % sample.hp,Rect2(296,11,103,22),17,"e0dbbf",HORIZONTAL_ALIGNMENT_RIGHT),"%s : PV %d" % [tag,index])
		check(bar_ok(box.get_child(3),Rect2(15,49,384,9),"43524a") and bar_ok(box.get_child(4),Rect2(15,49,roundf(384.0*sample.hp/100.0),9),"a4bf81"),"%s : jauge %d" % [tag,index])
		check(picture_ok(box.get_child(5),Rect2(13,77,24,24),Portraits.icon("degats_24")) and is_equal_approx(box.get_child(5).modulate.a,1.0 if gain > 0 else 0.63),"%s : dégâts %d" % [tag,index])
		var readout: String = ("+%d %% · %s" % [gain,"Tous les dégâts" if sample.all_damage else "Dégâts directs"]) if gain > 0 else "Bonus inactif"
		check(label_ok(box.get_child(6),readout,Rect2(45,80,352,24),17,"d8e8cc" if gain > 0 else "b1c5b9"),"%s : « %s »" % [tag,readout])
	check(values.samples.filter(func(v): return v.gain > 0).size() == 1,"%s : un seul état donne le bonus" % tag)

func draw_pierce(sheet: Control, values: Dictionary, tag: String) -> void:
	check(sheet.custom_minimum_size == Vector2(994,182) and sheet.get_child_count() == 2,"%s : fiche de 994 × 182 px, deux cadres" % tag)
	if sheet.get_child_count() != 2: return
	var left = sheet.get_child(0)
	var right = sheet.get_child(1)
	check(frame_ok(left,Rect2(0,0,482,170),"4b6154") and left.get_child_count() == 7,"%s : cadre des protections" % tag)
	check(frame_ok(right,Rect2(500,0,482,170),"4b6154") and right.get_child_count() == 6,"%s : cadre des lourds" % tag)
	if left.get_child_count() != 7 or right.get_child_count() != 6: return
	var shots: Dictionary = values.shots
	check(picture_ok(left.get_child(0),Rect2(13,11,24,24),Portraits.icon("perce_armure_24")) and label_ok(left.get_child(1),"Protections ignorées",Rect2(51,11,390,24),17,"e0dbbf"),"%s : en-tête des protections" % tag)
	check(label_ok(left.get_child(2),"Bouclier de 20 points",Rect2(16,57,260,24),16,"e0dbbf") and label_ok(left.get_child(3),"%d  →  %d PV retirés" % shots.shield,Rect2(277,57,185,24),16,"d8e8cc"),"%s : bouclier" % tag)
	check(label_ok(left.get_child(4),"Ennemi Blindé",Rect2(16,97,260,24),16,"e0dbbf") and label_ok(left.get_child(5),"%d  →  %d PV retirés" % shots.armored,Rect2(277,97,185,24),16,"d8e8cc"),"%s : Blindé" % tag)
	check(label_ok(left.get_child(6),"Le bouclier reste en place.",Rect2(16,138,440,23),14,"afc2b9"),"%s : bouclier gardé" % tag)
	check(picture_ok(right.get_child(0),Rect2(13,11,24,24),Portraits.icon("degats_24")) and picture_ok(right.get_child(1),Rect2(27,24,16,16),Portraits.icon("si_lourds_16")) \
		and label_ok(right.get_child(2),"Dégâts contre les lourds",Rect2(51,11,390,24),17,"e0dbbf"),"%s : en-tête des lourds" % tag)
	check(label_ok(right.get_child(3),"+%d %% de dégâts" % values.gain,Rect2(16,57,430,30),22,"d8e8cc"),"%s : gain contre les lourds" % tag)
	check(label_ok(right.get_child(4),"Ennemi lourd sans protection",Rect2(16,106,260,24),16,"e0dbbf") and label_ok(right.get_child(5),"%d  →  %d PV retirés" % shots.heavy,Rect2(277,106,185,24),16,"d8e8cc"),"%s : lourd" % tag)

func draw_champions(sheet: Control, values: Dictionary, side: int, tag: String) -> void:
	var hunter: bool = values.kind == "hunter"
	check(sheet.custom_minimum_size == Vector2(994,124) and sheet.get_child_count() == 2,"%s : fiche de 994 × 124 px, deux cadres" % tag)
	if sheet.get_child_count() != 2: return
	var c: Array = values.champion
	var b: Array = values.boss
	var cards: Array = [
		[1,Portraits.icon("si_champions_16"),"Champion mutant","+%d %% de dégâts" % values.gain if hunter else "+%d or par champion" % (c[1].reward-c[0].reward),
			"%d → %d dégâts" % [c[0].damage,c[1].damage] if hunter else "%d → %d or · butin doublé inclus" % [c[0].reward,c[1].reward],true],
		[7,load("res://assets/ui/combat/waves/vague_finale_24.png"),values.boss_name,"+%d %% de dégâts" % values.gain if hunter else "Butin inchangé",
			"%d → %d dégâts" % [b[0].damage,b[1].damage] if hunter else "%d or dans cet exemple" % b[0].reward,hunter]]
	for index in range(2):
		var box = sheet.get_child(index)
		var w: Array = cards[index]
		var active: bool = w[5]
		check(frame_ok(box,Rect2(480*index,0,460,112),"738e68" if active else "4b6154") and box.get_child_count() == 5,"%s : cadre %d" % [tag,index])
		if box.get_child_count() != 5: continue
		check(picture_ok(box.get_child(0),Rect2(13,15,62,70),Portraits.enemy(w[0],side)) and picture_ok(box.get_child(1),Rect2(57,68,16,16),w[1]),"%s : portrait et repère %d" % [tag,index])
		check(label_ok(box.get_child(2),w[2],Rect2(90,14,350,27),18,"e0dbbf"),"%s : nom %d" % [tag,index])
		check(label_ok(box.get_child(3),w[3],Rect2(90,47,350,28),19,"d8e8cc" if active else "b1c5b9"),"%s : « %s »" % [tag,w[3]])
		check(label_ok(box.get_child(4),w[4],Rect2(90,79,350,21),14,"b1c5b9"),"%s : « %s »" % [tag,w[4]])

func draw_execute(sheet: Control, values: Dictionary, side: int, tag: String) -> void:
	check(sheet.custom_minimum_size == Vector2(994,196) and sheet.get_child_count() == 4,"%s : fiche de 994 × 196 px, quatre cadres" % tag)
	var places: Array = [Vector2(0,0),Vector2(492,0),Vector2(0,101),Vector2(492,101)]
	var results: Array = ["Survit à 10 % de ses PV","Exécuté","Le boss est immunisé à l’exécution","Exécuté, puis se relève à 50 PV"]
	for index in range(mini(4,sheet.get_child_count())):
		var case: Dictionary = values.cases[index]
		var box = sheet.get_child(index)
		var executed: bool = case.executed
		check(frame_ok(box,Rect2(places[index],Vector2(473,86)),"738e68" if executed else "4b6154") and box.get_child_count() == 5,"%s : cadre %d" % [tag,index])
		if box.get_child_count() != 5: continue
		check(picture_ok(box.get_child(0),Rect2(10,11,47,63),Portraits.enemy(case.type,side)),"%s : portrait %d" % [tag,index])
		check(label_ok(box.get_child(1),case.name,Rect2(70,12,255,24),17,"e0dbbf") and label_ok(box.get_child(2),"%d → %d PV" % [case.before,case.after],Rect2(339,12,125,24),17,"e0dbbf"),"%s : nom et PV %d" % [tag,index])
		check(picture_ok(box.get_child(3),Rect2(70,47,24,24),Portraits.icon("execution_24" if executed else "pv_24")),"%s : pictogramme %d" % [tag,index])
		check(label_ok(box.get_child(4),results[index],Rect2(104,48,344,24),16,"d8e8cc" if executed else "b1c5b9"),"%s : « %s »" % [tag,results[index]])

## Fiche gardée tant que rien ne change.
func verify_refresh(side: int) -> void:
	var s = scene(side)
	offer(s,Model.H_PIERCE)
	var first: Control = s.bonus_sheets[0]
	s._update_interface()
	check(first != null and s.bonus_sheets[0] == first,"Faction %d : exemples gardés" % side)
	note("kept")
	s.free()
