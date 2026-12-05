extends SceneTree
## Lots Codex validés et branchés en v0.274 : frappe et cri du Seigneur de guerre, aura du Paladin, Braises au virage, vol d'or du Crabe, laurier, onglets, encart et fiche
## Héroïque, cadre des cartes de bonus. Rendu et interface seulement : le combat ne change pas.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Library = preload("res://scripts/animation_library.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Campaign = preload("res://scripts/campaign_data.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Screen = preload("res://scripts/campaign_screen.gd")
const Overview = preload("res://scripts/heroic_overview.gd")
var checks: int = 0
var failures: int = 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void: call_deferred("run_checks")

func run_checks() -> void:
	verify_sheets()
	verify_strike()
	verify_landing()
	verify_walk_to_fall()
	verify_cry()
	verify_guard()
	verify_paladin()
	verify_embers()
	verify_thefts()
	verify_bonus_cards()
	verify_bonus_texts()
	verify_tabs()
	verify_box_and_sheet()
	await verify_drawing()
	print("VISUALS_V274_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func hero_model(faction: int) -> Model:
	var definition: Dictionary = Catalogue.definition(171)
	var m := Model.new(true,Model.Maps.for_id(str(definition.map_id)))
	m.configure_wave_set(definition.wave_set_id);m.configure_combat_affix(definition.combat_affix)
	m.configure_difficulty(1);m.configure_heroic_unit(true);m.select_faction(faction)
	m.gold = 50000;m.fortress_hp = 100000;m.max_hp = 100000
	return m

func verify_sheets() -> void:
	var spec: Dictionary = Library.spec_for("defender.horde.warlord")
	check(not spec.is_empty(),"Planches du Seigneur chargées")
	for item in [["attack",1.32],["cry",1.2]]:
		var anim: Dictionary = spec.animations.get(item[0],{})
		check(not anim.is_empty() and int(anim.frames) == 120 and int(anim.columns) == 12 and anim.mode == "event" and is_equal_approx(float(anim.duration),item[1]),"Planche %s : grille de 120 images" % item[0])
		check(Library.texture_for("defender.horde.warlord",anim) != null and Library.sheet_size("defender.horde.warlord",anim) == Vector2i(2688,2300),"Planche %s : 2 688 × 2 300" % item[0])
	check(is_equal_approx(View.WARLORD_STRIKE,float(spec.animations.attack.duration)) and is_equal_approx(View.WARLORD_CRY,float(spec.animations.cry.duration)),"Durées du code égales à celles des planches")
	# Raccords : première et dernière images de chaque geste identiques à la garde.
	var guard: Image = Library.texture_for("defender.horde.warlord",spec.animations.idle).get_image().get_region(Rect2i(0,0,224,230))
	for name in ["attack","cry"]:
		var sheet: Image = Library.texture_for("defender.horde.warlord",spec.animations[name]).get_image()
		for cell in [0,119]:
			var region: Rect2 = Library.frame_region(spec.animations[name],cell)
			check(sheet.get_region(Rect2i(region)).get_data() == guard.get_data(),"%s, image %d : la garde, au pixel près" % [name,cell])
	var bad: Dictionary = spec.duplicate(true);bad.animations.cry.mode = "time";bad.animations.cry.erase("duration");bad.animations.cry.fps = 30
	check(Library.validation_error(bad,"defender.horde.warlord") != "","Le cri est un événement")
	bad = spec.duplicate(true);bad.animations.cry.duration = 3.5
	check(Library.validation_error(bad,"defender.horde.warlord") != "","Le cri dure 3 s au plus")
	check(Library.has_animation("effect.crab_elimination","death") and Library.has_animation("effect.updraft","warning"),"Élimination du Crabe et Courants ascendants intégrés en v0.282")

func verify_strike() -> void:
	check(is_equal_approx(View.launch_delay({"type":49}),0.808) and View.projectile_flight(49) == 0.20 and View.projectile_flight(48) == 0.17 and View.projectile_flight(45) == View.PROJECTILE_FLIGHT,"Étincelle : départ à 0,808 s, vol de 0,20 s ; autres vols inchangés")
	for side in [1.0,-1.0]:
		var shot := {"type":49,"from":Vector2(6,6),"to":Vector2(6+side*2,6-side*2),"slot":0,"time":0.0,"target_id":-1}
		check(View.shot_facing(shot) == side and View.shot_origin(shot).is_equal_approx(View.project(shot.from)+Vector2(23.7285*side,0)),"Départ au point de contact de la lame, côté %d" % int(side))
		check(View.flight_time(shot) == 0.20,"Cible loin devant : l'étincelle vole")
	var close := {"type":49,"from":Vector2(6,6),"to":Vector2(6.1,6),"slot":0,"time":0.0,"target_id":-1}
	check(View.flight_time(close) == 0.0,"Cible à 4 px ou moins devant le point de contact : impact au départ")

func verify_landing() -> void:
	check(is_equal_approx(View.damage_landing_delay({"source_type":49,"component":"direct"}),1.008) and View.damage_landing_delay({"source_type":49,"component":"direct"}) <= View.LONGEST_LANDING,"Dégâts affichés à 1,008 s")
	for type in range(Model.ROSTER.size()): check(View.damage_landing_delay({"source_type":type,"component":"direct"}) <= View.LONGEST_LANDING,"Type %d : délai couvert par les fenêtres d'affichage" % type)
	var m := hero_model(1);m.start();m.advance(6.0)
	var view := View.new();view.model = m
	var enemy: Dictionary = m.enemies[0];var id: int = enemy.id;var hp: float = enemy.hp
	m.shots.append({"time":m.elapsed,"slot":2,"type":49,"target_id":id,"from":m.slots[2],"to":m.enemy_position(enemy),"secondary":[],"radius":0.0})
	m._apply_damage({id:1.0},[]);m.damage_events[-1].source_type = 49;m.damage_events[-1].component = "direct"
	var gap: float = float(m.damage_events[-1].hp_before)-float(m.damage_events[-1].hp_after)
	check(gap > 0.0 and is_equal_approx(view.visual_hp(enemy),hp),"Les PV affichés ne baissent pas avant l'arrivée")
	var delay: float = view.landing_delay(m.damage_events[-1])
	m.elapsed += delay-0.004
	check(is_equal_approx(view.visual_hp(enemy),hp),"Pas de baisse prématurée, même après une seconde")
	m.elapsed += 0.008
	check(is_equal_approx(view.visual_hp(enemy),hp-gap),"PV retirés à l'arrivée de l'étincelle")
	# Élimination : visible jusqu'à la fin de son effet, pour toutes les fenêtres utilisées.
	m._apply_damage({id:999999.0},[]);m.elimination_events[-1].source_type = 49;m.elimination_events[-1].component = "direct"
	var event: Dictionary = m.elimination_events[-1];var start: float = m.elapsed
	m.shots.append({"time":m.elapsed,"slot":2,"type":49,"target_id":id,"from":m.slots[2],"to":event.point,"secondary":[],"radius":0.0})
	delay = view.landing_delay(event)
	for window in [0.15,0.42,0.45]:
		for step in [0.0,0.5,0.95,1.0]:
			m.elapsed = start+delay*step
			check(view.recent_eliminations(window).any(func(item): return item.event.enemy_id == id and item.age <= 0.0001),"Ennemi encore affiché à %.0f %% de l'attente (fenêtre %.2f)" % [step*100.0,window])
		m.elapsed = start+delay+window*0.9
		check(view.recent_eliminations(window).any(func(item): return item.event.enemy_id == id),"Effet d'élimination joué jusqu'au bout (fenêtre %.2f)" % window)
		m.elapsed = start+delay+window+0.02
		check(not view.recent_eliminations(window).any(func(item): return item.event.enemy_id == id),"Puis effacé (fenêtre %.2f)" % window)
	view.free()

## Un ennemi tué par le Seigneur marche jusqu'à l'arrivée de l'étincelle ; les autres éliminations et le Golem restent à leur point de chute.
func verify_walk_to_fall() -> void:
	for case in [[49,1,true],[45,1,false],[49,14,false]]:
		var m := Model.new(true,Model.Maps.for_id("valley_ford"));m.configure_wave_set("ash_golems");m.select_faction(1)
		m.spawn_schedule = [{"type":case[1],"time":0.0}] as Array[Dictionary]
		m.start();m.advance(4.0)
		var view := View.new();view.model = m
		var enemy: Dictionary = m.enemies[0];var fall: float = enemy.distance;var place: Vector2 = m.enemy_position(enemy)
		m.defenders[0] = {"instance_id":900,"type":case[0],"level":1,"branch":-1,"paid":0,"ready_at":999.0,"windows":[]}
		m._apply_damage({enemy.id:99999.0},[{"source_id":900,"enemy_id":enemy.id,"component":"direct","amount":99999.0}])
		check(m.elimination_events.size() == 1 and int(m.elimination_events[-1].source_type) == case[0] and m.elimination_events[-1].has("walk") == (case[0] == 49),"La marche n'est gardée que pour le Seigneur (type %d)" % case[0])
		var event: Dictionary = m.elimination_events[-1]
		m.shots.append({"time":m.elapsed,"slot":0,"type":case[0],"target_id":enemy.id,"from":place+Vector2(-3,3),"to":place,"secondary":[],"radius":0.0})
		var delay: float = view.landing_delay(event)
		check(view.displayed_fall(event,0.0).point.is_equal_approx(place),"À l'instant du tir, l'ennemi est à sa place (type %d, profil %d)" % [case[0],case[1]])
		var expected: float = fall+(0.5*float(enemy.speed) if case[2] else 0.0)
		check(absf(float(view.displayed_fall(event,0.5).distance)-expected) < 0.001,"Une demi-seconde plus tard (type %d, profil %d)" % [case[0],case[1]])
		var last: Dictionary = view.displayed_fall(event,delay)
		check(view.displayed_fall(event,delay+5.0).point == last.point and float(last.distance) <= m.enemy_route_length(enemy)+0.001,"L'ennemi ne marche plus après l'impact (type %d, profil %d)" % [case[0],case[1]])
		check(event.point.is_equal_approx(place) and absf(float(event.distance)-fall) < 0.001,"L'événement du modèle est inchangé")
		check(view.arrival_point(m.shots[-1]).is_equal_approx(View.project(view.displayed_fall(event,View.launch_delay(m.shots[-1])+View.flight_time(m.shots[-1])).point)),"L'étincelle arrive sur l'ennemi affiché")
		view.free()

func verify_cry() -> void:
	var m := hero_model(1);var view := View.new();view.model = m
	check(m.buy(2,49) and m.buy(4,3) and m.buy(5,4),"Seigneur en E3, troll en E5, gobelin en E6")
	check(view.warlord_cry_age(2) < 0.0,"Pas de cri pendant la préparation")
	m.start()
	m.elapsed = 0.1
	check(view.warlord_cry_age(2) < 0.0 and not view.defender_pose(2).has("cry_age"),"Le cri attend 0,20 s")
	m.elapsed = 0.5
	var spec: Dictionary = Library.spec_for("defender.horde.warlord")
	var pose: Dictionary = view.defender_pose(2)
	check(is_equal_approx(view.warlord_cry_age(2),0.3) and Library.defender_state(spec,pose) == "cry","Le cri se joue à la première vague")
	check(view.warlord_cry_age(4) < 0.0 and view.warlord_cry_age(9) < 0.0,"Les autres unités ne crient pas")
	check(Library.defender_state(spec,{"cry_age":0.3,"disabled":true}) != "cry" and Library.defender_state(spec,{"cry_age":0.3,"attack_age":0.2}) == "attack","Priorité à la désactivation et à la frappe")
	check(Library.defender_state(spec,{"cry_age":1.2}) == "idle" and Library.defender_state(spec,{"cry_age":-0.1}) == "idle","La garde reprend après le cri")
	# Seuls les alliés que le modèle renforce reçoivent le signal, à l'arrivée de la première onde.
	for slot in range(m.defenders.size()):
		var reached: bool = not m.defenders[slot].is_empty() and slot != 2 and m.guardian_rate(slot) > 0.0
		m.elapsed = 0.2+0.36+0.44+0.2
		check((view.warlord_rally(2,slot) >= 0.0) == reached,"Emplacement %d : signal si et seulement si l'aura du modèle l'atteint" % slot)
	check(m.guardian_rate(4) > 0.0 and m.guardian_rate(5) == 0.0,"E5 à 2 cases est renforcé, E6 à 4,47 cases ne l'est pas")
	var arrival: float = 0.36+0.44*m.slots[2].distance_to(m.slots[4])/4.2
	m.elapsed = 0.2+arrival-0.01;check(view.warlord_rally(2,4) < 0.0,"Rien avant l'arrivée de l'onde")
	m.elapsed = 0.2+arrival+0.225;check(absf(view.warlord_rally(2,4)-0.5) < 0.01,"Chevrons à mi-course 0,225 s après l'onde")
	m.elapsed = 0.2+arrival+0.46;check(view.warlord_rally(2,4) > 1.0,"Puis fini")
	# Vague suivante : plus de cri ; un Seigneur acheté plus tard crie à sa première vague.
	m.elapsed = 0.0;m.advance(10000.0)
	if m.phase == "bonus": m.choose_bonus(m.bonus_offer[0])
	check(m.phase == "finished" and m.prepare_next_wave() and m.wave == 2,"Vague 2")
	check(m.buy(0,49) or m.defenders[0].is_empty(),"Second Seigneur si l'effectif le permet")
	m.start();m.elapsed = 0.6
	check(view.warlord_cry_age(2) < 0.0,"Aucun cri à la vague suivante")
	if not m.defenders[0].is_empty(): check(view.warlord_cry_age(0) > 0.0,"Le Seigneur placé avant la vague 2 crie à la vague 2")
	view.free()
	var bare := View.new();check(bare.warlord_cry_age(0) < 0.0,"Sans partie, aucun cri");bare.free()

func verify_guard() -> void:
	var m := hero_model(1);var view := View.new();view.model = m
	m.buy(2,49);m.start();m.elapsed = 0.2+1.2+0.4
	check(is_equal_approx(float(view.defender_pose(2).guard_age),0.4),"Après le cri, la garde repart de son image zéro")
	m.shots.append({"time":m.elapsed,"slot":2,"type":49,"target_id":-1,"from":m.slots[2],"to":m.slots[2]+Vector2(2,-1),"secondary":[],"radius":0.0})
	m.elapsed += 0.7
	check(Library.defender_state(Library.spec_for("defender.horde.warlord"),view.defender_pose(2)) == "attack","Frappe en cours")
	m.elapsed += 0.82
	check(absf(float(view.defender_pose(2).guard_age)-0.2) < 0.0001 and Library.defender_state(Library.spec_for("defender.horde.warlord"),view.defender_pose(2)) == "idle","Après la frappe, la garde repart de son image zéro")
	view.free()
	var other := hero_model(0);var calm := View.new();calm.model = other
	other.buy(2,48);other.start();other.advance(4.0)
	check(not calm.defender_pose(2).has("guard_age") and not calm.defender_pose(2).has("cry_age"),"Les autres unités gardent leur horloge de repos")
	calm.free()

func verify_paladin() -> void:
	check(View.PALADIN_AURA_SOURCE.get_size() == Vector2(42,24) and View.PALADIN_AURA_ALLY.get_size() == Vector2(32,18),"Repères à leur taille native")
	check(View.PALADIN_AURA_SOURCE_AT == Vector2(-21,-10) and View.PALADIN_AURA_ALLY_AT == Vector2(-16,-8),"Décalages de la fiche")
	var m := hero_model(0);var view := View.new();view.model = m
	m.buy(2,48);m.buy(4,0);m.buy(5,1)
	for slot in range(m.defenders.size()):
		if m.defenders[slot].is_empty(): continue
		check(view.paladin_reaches(slot) == (m.guardian_aura(slot) > 0.0),"Emplacement %d : repère bleu si et seulement si le Paladin le renforce" % slot)
	check(view.paladin_reaches(4) and not view.paladin_reaches(5) and not view.paladin_reaches(2),"E5 renforcé ; ni E6, hors de portée, ni le Paladin lui-même")
	m.defenders[4].type = 32
	check(not view.paladin_reaches(2) and m.guardian_aura(2) > 0.0,"Un Prêtre guerrier garde le repère commun")
	view.free()

func verify_embers() -> void:
	check(is_equal_approx(View.ember_spread(0.0).x,11.0) and is_equal_approx(View.ember_spread(0.12).x,14.0) and is_equal_approx(View.ember_spread(0.24).x,14.0) and View.ember_spread(0.379).x < 0.05 and View.ember_spread(0.38) == Vector2.ZERO,"Écart de 11 à 14 px, plateau jusqu'à 0,24 s, retour à 0,38 s")
	# Sur chaque route des missions 71 à 80, à chaque distance : les deux Braises partent de part et d'autre.
	var opposed: int = 0;var tested: int = 0
	for number in range(71,81):
		var definition: Dictionary = Catalogue.definition(number)
		for faction in [0,1]:
			var m := Model.new(true,Model.Maps.for_id(str(definition.map_id)));m.configure_wave_set(definition.wave_set_id);m.select_faction(faction)
			m.spawn_schedule = [{"type":14,"time":0.0}] as Array[Dictionary]
			if not m.routes.is_empty(): m.spawn_schedule[0].route_id = m.routes[0].id
			m.start();m.advance(0.1)
			var length: float = m.enemy_route_length(m.enemies[0])
			var view := View.new();view.model = m
			for step in range(1,40):
				var at: float = length*step/40.0
				var pair: Array[Vector2] = []
				for index in [0,1]:
					var birth := {"age":0.06,"delay":0.0,"index":index,"distance":at+(-0.2 if index == 0 else 0.2),"fall":at}
					pair.append(view.ember_offset(m.enemies[0],birth))
				tested += 1
				if pair[0].x*pair[1].x < 0.0 and absf(pair[0].x+pair[1].x) < 0.001: opposed += 1
			view.free()
	check(tested == 780 and opposed == tested,"Écarts opposés partout, virages compris (%d sur %d)" % [opposed,tested])

func verify_thefts() -> void:
	var at := Vector2(10,10)
	var events: Array[Dictionary] = [{"kind":"burst","time":1.0,"at":at,"amount":9},{"kind":"theft","time":1.0,"at":at,"amount":20},{"kind":"theft","time":1.1,"at":at,"amount":20}]
	var groups: Array[Dictionary] = View.theft_groups(events,1.15)
	check(groups.size() == 1 and int(groups[0].amount) == 40 and float(groups[0].latest) == 1.1,"Deux vols rapprochés : une pastille de 40 or, datée du dernier")
	check(View.theft_groups(events,2.25).size() == 1 and View.theft_groups(events,2.31).is_empty(),"Pastille affichée 1,20 s")
	events.append({"kind":"theft","time":1.5,"at":at,"amount":7})
	groups = View.theft_groups(events,1.6)
	check(groups.size() == 2 and int(groups[1].amount) == 7,"Un vol plus tardif a sa pastille, au montant réellement retiré")
	check(View.theft_groups([{"kind":"theft","time":1.0,"at":at,"amount":20},{"kind":"theft","time":1.05,"at":at+Vector2(6,0),"amount":20}],1.1).size() == 2,"Deux routes éloignées : deux pastilles")
	check(View.theft_groups([{"kind":"theft","time":1.0,"at":at,"amount":0}],1.1).is_empty() and View.theft_groups([],1.0).is_empty() and View.theft_groups(events,0.5).is_empty(),"Rien sans vol effectif")
	check(View.THEFT_COIN.get_size() == Vector2(192,16),"Pièce de 12 images de 16 px")
	var sides: Dictionary = {}
	for number in range(171,181):
		var m := Model.new(true,Model.Maps.for_id(str(Catalogue.definition(number).map_id)))
		var end: Vector2 = m.path_points[-1]
		for row in range(2):
			var area: Rect2 = View.theft_area(end,90.0,row)
			var bounds: Rect2 = View.fortress_bounds(View.project(end))
			check(area.end.x <= View.THEFT_RIGHT_EDGE and area.position.x >= 0.0 and not area.intersects(bounds),"Mission %d : pastille à côté de la forteresse, dans l'écran" % number)
			sides[area.position.x > bounds.position.x] = true
	check(View.theft_area(Vector2.ZERO,90.0,1).position.y == View.theft_area(Vector2.ZERO,90.0,0).position.y-28.0,"Pastilles empilées tous les 28 px")
	# Vol réel, trésor insuffisant et Herse.
	for case in [[100,false,20],[7,false,7],[100,true,0]]:
		var m := Model.new(true,Model.Maps.for_id("valley_ford"));m.configure_wave_set("coast_crabs");m.select_faction(0)
		m.spawn_schedule = [{"type":18,"time":0.0}] as Array[Dictionary]
		m.start();m.gold = case[0]
		if case[1]: m.bonuses.append(Model.B_GATE)
		m.advance(0.01);m.advance(m.time_at_distance(m.enemies[0],m.enemy_route_length(m.enemies[0]))-m.elapsed+0.001)
		var total: int = 0
		for group in View.theft_groups(m.affix_events,m.elapsed): total += int(group.amount)
		check(total == case[2],"Trésor de %d or%s : pastille de %d or" % [case[0],", Herse" if case[1] else "",case[2]])

func verify_bonus_cards() -> void:
	for faction in [0,1]:
		var game := Main.new();root.add_child(game);game.set_process(false)
		game._choose_faction(faction)
		var m = game.model
		var heroic: int = -1
		for code in range(Campaign.BONUSES.size()):
			if Campaign.bonus_rarity(code) == "heroic": heroic = code;break
		check(heroic >= 0 and game.heroic_card_style.texture.get_size() == Vector2(96,96) and game.heroic_card_style.get_texture_margin(SIDE_LEFT) == 24.0 and game.heroic_card_style.get_texture_margin(SIDE_BOTTOM) == 24.0,"Cadre de 96 px, marges de 24 px")
		m.phase = "bonus";m.bonus_offer.assign([0,heroic,6])
		game._update_bonus_panel()
		check(game.bonus_cards[0].get_theme_stylebox("panel") == game.bonus_card_style and game.bonus_cards[1].get_theme_stylebox("panel") == game.heroic_card_style and game.bonus_cards[2].get_theme_stylebox("panel") == game.bonus_card_style,"Faction %d : cadre ambre sur la seule carte héroïque" % faction)
		m.bonus_offer.assign([heroic,6,0]);game._update_bonus_panel()
		check(game.bonus_cards[0].get_theme_stylebox("panel") == game.heroic_card_style and game.bonus_cards[1].get_theme_stylebox("panel") == game.bonus_card_style,"Emplacement réutilisé : le fond ordinaire revient")
		m.bonus_offer.assign([0,6,1]);game._update_bonus_panel()
		check(range(8).all(func(index): return game.bonus_cards[index].get_theme_stylebox("panel") == game.bonus_card_style),"Aucun cadre ambre sans carte héroïque")
		game.free()

## Aucun effet ne recouvre les bénéficiaires, pour chaque bonus, au choix comme dans la liste des bonus acquis (trois, quatre, six ou huit cartes).
func verify_bonus_texts() -> void:
	for faction in [0,1]:
		var game := Main.new();root.add_child(game);game.set_process(false);game._choose_faction(faction)
		for code in range(Campaign.BONUSES.size()):
			game.model.phase = "bonus";game.model.bonus_offer.assign([code]);game._update_bonus_panel()
			var effect: Label = game.bonus_effects[0]
			check(effect.position.y+effect.get_line_count()*effect.get_line_height() <= game.bonus_scopes[0].position.y,"Faction %d, bonus %d : effet au-dessus des bénéficiaires (choix)" % [faction,code])
			check(effect.get_theme_font_size("font_size") >= 18,"Faction %d, bonus %d : effet lisible (choix, %d px)" % [faction,code,effect.get_theme_font_size("font_size")])
			game.model.phase = "preparation"
			for count in [3,4,6,8]:
				game.model.bonuses.assign(range(count).map(func(index): return code if index == 0 else (code+index)%Campaign.BONUSES.size()))
				game.overview_open = true;game._update_bonus_panel()
				effect = game.bonus_effects[0]
				check(effect.position.y+effect.get_line_count()*effect.get_line_height() <= game.bonus_scopes[0].position.y,"Faction %d, bonus %d : effet au-dessus des bénéficiaires (%d acquis)" % [faction,code,count])
			game.model.bonuses.clear();game.overview_open = false
		game.free()

func opened_profile(normal: int, heroic: int, faction: int) -> Profile:
	var profile := Profile.new("")
	for item in [[0,normal],[1,heroic]]:
		for number in range(1,int(item[1])+1):
			var id: int = profile.begin_mission(faction,Catalogue.id_for(number,int(item[0])),1,10,0)
			profile.credit_mission(id,faction,10,true)
	return profile

func verify_tabs() -> void:
	for faction in [0,1]:
		# [missions Normal, missions Héroïque, états attendus : 0 jouable, 1 cadenas, 2 sablier]
		for case in [[0,0,[0,1,1]],[100,0,[0,0,1]],[100,100,[0,0,2]]]:
			var menu = Screen.new();root.add_child(menu)
			menu.open(opened_profile(case[0],case[1],faction),faction)
			for shown in range(3):
				menu._difficulty(shown)
				for index in range(3):
					var tab: Button = menu.difficulty_buttons[index]
					var state: int = case[2][index]
					check(tab.position == Vector2(454+123*index,24) and tab.size == Vector2(116,34) and not tab.disabled,"Onglet %d consultable, à sa place" % index)
					check(menu.difficulty_marks[index].visible == (index == shown),"Trait sous le seul onglet affiché")
					check(menu.difficulty_states[index].visible == (state > 0),"Onglet %d : icône d'état si la difficulté n'est pas jouable" % index)
					if state > 0: check(menu.difficulty_states[index].texture == (Screen.LOCK_ICON if state == 1 else Screen.HOURGLASS_ICON),"Onglet %d : cadenas ou sablier" % index)
					check(tab.tooltip_text == ["Ouvert","Réussir les 100 premières missions en %s" % Catalogue.DIFFICULTY_NAMES[index-1],"En préparation"][state],"Onglet %d : infobulle" % index)
					check(tab.get_theme_color("font_color") == (Color("ede7d3") if state == 0 or index == shown else Color("a8b4a8")),"Onglet %d : couleur du texte" % index)
				for child in menu.difficulty_buttons[shown].get_children(): check(child.mouse_filter == Control.MOUSE_FILTER_IGNORE,"Les icônes laissent passer la souris")
			var font: Font = menu.difficulty_buttons[0].get_theme_font("font")
			for index in range(3): check(font.get_string_size(Catalogue.DIFFICULTY_NAMES[index],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x/2.0 <= 58.0-26.0+1.0,"Libellé %s entre l'emblème et l'état (marge transparente de l'emblème comprise)" % Catalogue.DIFFICULTY_NAMES[index])
			menu.free()
	var layered = Screen.new();root.add_child(layered)
	check(layered.scout.get_index() > layered.heroic_button.get_index() and layered.scout.get_index() > layered.heroic_laurel.get_index() and layered.overview.get_index() > layered.heroic_button.get_index(),"La liste des ennemis et la fiche passent au-dessus de l'encart Héroïque")
	layered.free()
	var empty = Screen.new();root.add_child(empty);empty.open(null,0)
	check(range(3).all(func(index): return not empty.difficulty_states[index].visible and empty.difficulty_buttons[index].tooltip_text == "Progression indisponible"),"Sans progression : ni cadenas ni prérequis trompeur")
	empty.free()
	var blocked = Screen.new();root.add_child(blocked)
	var unreadable := Profile.new("");unreadable.blocked = true
	blocked.open(unreadable,0)
	check(blocked.progress_label.text == "Progression à vérifier" and range(3).all(func(index): return not blocked.difficulty_states[index].visible and blocked.difficulty_buttons[index].tooltip_text == "Progression indisponible"),"Progression illisible : ni cadenas ni prérequis trompeur")
	blocked.free()

func verify_box_and_sheet() -> void:
	check(Screen.LAUREL_16.get_size() == Vector2(16,16) and Screen.LAUREL_20.get_size() == Vector2(20,20),"Lauriers à leur taille native")
	for faction in [0,1]:
		for done in [false,true]:
			var menu = Screen.new();root.add_child(menu)
			menu.open(opened_profile(100,200 if done else 0,faction),faction)
			menu._difficulty(1)
			for chapter in range(1,21):
				menu._chapter(chapter)
				check(menu.heroic_box.position == Vector2(616,204) and menu.heroic_box.size.x == 200.0 and menu.heroic_box.get_rect().end.y <= 672.0,"Encart du chapitre %d dans sa zone (pied à %.0f)" % [chapter,menu.heroic_box.get_rect().end.y])
				# v0.299 (maquette 1e83bd84) : nouveautés en lignes, carte de l'unité héroïque au chapitre 20, bouton 8 px sous le dernier bloc.
				var above: float = menu.heroic_separator.position.y+36.0
				if menu.heroic_news_back.visible: above = menu.heroic_news_back.get_rect().end.y
				if menu.heroic_reward.visible: above = menu.heroic_reward.get_rect().end.y
				check(is_equal_approx(menu.heroic_box.get_rect().end.y-menu.heroic_button.get_rect().end.y,12.0) and is_equal_approx(menu.heroic_button.position.y-above,8.0),"8 px entre les nouveautés et le bouton, 12 px jusqu'au pied")
				check(menu.heroic_news_rows.all(func(row): return Rect2(Vector2.ZERO,menu.heroic_news_back.size).encloses(row.get_rect()) and row.position.y >= menu.heroic_news_heading.get_rect().end.y),"Nouveautés dans leur bloc")
				var icons_end: float = 0.0
				for icon in menu.heroic_icons:
					if icon.visible: icons_end = maxf(icons_end,icon.get_rect().end.y)
				check(icons_end <= menu.heroic_separator.position.y and menu.heroic_bonus_label.position.y > menu.heroic_separator.position.y and menu.heroic_bonus_label.position.y+16.0 <= menu.heroic_news_back.position.y,"Traits, compteur et nouveautés sans chevauchement")
				check(menu.heroic_bonus_label.text == "%d/%d bonus héroïques" % [Campaign.heroic_bonuses_for(chapter).size(),Campaign.HEROIC_COUNT],"Compteur du chapitre %d" % chapter)
				check(menu.heroic_laurel.visible == done and menu.chapter_laurels[chapter-1].visible == done,"Laurier du chapitre %d : seulement s'il est terminé" % chapter)
				var overview = menu.overview
				check(overview.open(chapter,faction),"Fiche du chapitre %d" % chapter)
				for label in overview.rows.get_children():
					if label is Label: check(label.position.y+label.get_minimum_size().y <= 658.0 and label.position.x+label.size.x <= 1164.0,"Fiche du chapitre %d : texte dans le panneau" % chapter)
				check(overview.heading.text == "Héroïque · chapitre %d" % chapter and overview.bonuses_heading.text.contains("%d/%d débloqué" % [Campaign.heroic_bonuses_for(chapter).size(),Campaign.HEROIC_COUNT]),"Titres de la fiche")
				overview.close()
			menu._difficulty(0)
			check([menu.heroic_box,menu.heroic_title,menu.heroic_laurel,menu.heroic_separator,menu.heroic_news_back,menu.heroic_news_heading,menu.heroic_reward,menu.heroic_button,menu.heroic_bonus_label].all(func(item): return not item.is_visible_in_tree()) and menu.chapter_laurels.all(func(item): return not item.visible),"Rien de l'encart hors Héroïque")
			menu.free()

func verify_drawing() -> void:
	for faction in [0,1]:
		var m := hero_model(faction);var view := View.new();view.model = m;root.add_child(view)
		m.buy(1,48+faction);m.buy(0,faction*3);m.buy(2,faction*3+1);view.selected = 1 # E2, au début de la route
		view.queue_redraw();await process_frame
		m.start()
		var strikes: int = 0
		for step in range(40): # run_regression.py arrête le jeu après 120 images
			m.advance(0.47)
			if m.active: strikes += m.shots.filter(func(shot): return int(shot.type) == 48+faction).size()
			view.queue_redraw();await process_frame
		check(strikes > 0,"Combat dessiné avec l'unité héroïque, faction %d" % faction)
		view.free()
