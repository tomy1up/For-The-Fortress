extends SceneTree
## Repères et panneaux de combat (v0.280, dessins de Codex validés le 30 novembre 2026) : affichage seulement, avec les valeurs du modèle.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
var checks: int = 0
var failures: int = 0
var mission: int = 1

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

## Une étape par image : les suites sont arrêtées après 120 images.
func _process(_delta: float) -> bool:
	if mission <= 200:
		for number in range(mission,mini(mission+5,201)): verify_road_bands(number)
		mission += 5
		return false
	for faction in range(2): verify_panels(faction)
	verify_icons()
	for faction in range(2): verify_veterans(faction)
	verify_forecast()
	verify_summary()
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)
	return true

func scene_for(faction: int, number: int = 0) -> Node:
	var scene = Main.new()
	if number > 0:
		var definition: Dictionary = Catalogue.definition(number)
		scene.model = Model.new(true,Model.Maps.for_id(str(definition.map_id)))
		scene.model.configure_wave_set(definition.get("wave_set_id",""))
		scene.mission_definition = {}
	root.add_child(scene);scene.set_process(false);scene._choose_faction(faction)
	return scene

## Portée sur la route : sur toutes les cartes et tous les emplacements, chaque route couverte se dessine, en polygones fermés que le moteur sait remplir, dans l'anneau.
func verify_road_bands(number: int) -> void:
	var m := Model.new(true,Model.Maps.for_id(str(Catalogue.definition(number).map_id)))
	var view := View.new();view.model = m
	for slot in range(m.slots.size()):
		for radius in [2.2,2.625,3.5,4.0,5.0,7.0]:
			var center: Vector2 = m.slots[slot]
			var sections: Array[PackedVector2Array] = view.map_covered_routes(center,radius)
			var bands: Dictionary = View.covered_route_bands(sections,center,radius)
			var drawn: bool = sections.any(func(section): return section.size() >= 2 and not (section.size() == 2 and section[0].distance_to(section[1]) < 4.0))
			if drawn: check(not bands.ink.is_empty() and not bands.accent.is_empty(),"Mission %d, E%d, portée %s : la route couverte se dessine" % [number,slot+1,radius])
			if sections.is_empty(): check(bands.ink.is_empty() and bands.accent.is_empty(),"Mission %d, E%d, portée %s : rien hors de portée" % [number,slot+1,radius])
			var closed: bool = true;var inside: bool = true
			var limit: PackedVector2Array = View.range_outline(center,radius+0.05)
			for patch in bands.ink+bands.accent:
				var open: PackedVector2Array = patch.slice(0,patch.size()-1)
				closed = closed and patch[0] == patch[-1] and not Geometry2D.triangulate_polygon(open).is_empty()
				for point in open: inside = inside and Geometry2D.is_point_in_polygon(point,limit)
			check(closed,"Mission %d, E%d, portée %s : bandes fermées et remplissables" % [number,slot+1,radius])
			check(inside,"Mission %d, E%d, portée %s : bandes arrêtées par l'anneau" % [number,slot+1,radius])
	view.free()

func verify_panels(faction: int) -> void:
	var scene = scene_for(faction)
	var m = scene.model
	# Bouton de vitesse
	for speed in Main.COMBAT_SPEEDS:
		scene.speed = speed;scene._update_interface()
		check(scene.speed_icon.texture == Main.SPEED_ICONS[speed] and scene.speed_icon.modulate.a == 1.0,"Vitesse ×%s : son pictogramme" % speed)
	check(scene.speed_icon.mouse_filter == Control.MOUSE_FILTER_IGNORE and Rect2(Vector2.ZERO,scene.speed_button.size).encloses(scene.speed_icon.get_rect()),"Le pictogramme de vitesse ne capte pas la souris et tient dans le bouton")
	scene._show_bonuses()
	check(scene.speed_button.disabled and is_equal_approx(scene.speed_icon.modulate.a,0.42),"Bouton désactivé : pictogramme atténué")
	scene._close_bonuses();scene.speed = Main.COMBAT_SPEEDS[0]
	# Annonces de vague
	scene._start()
	check(scene.wave_notice_icon.texture == Main.WAVE_ICONS.start and scene.wave_notice_frame.get_theme_stylebox("panel") == scene.wave_notice_styles[0],"Départ ordinaire : chevrons")
	for wave in [4,9]:
		m.wave = wave;m.phase = "finished";m.active = false;scene.autoplay_started = true;scene.countdown_remaining = 3.0
		scene._update_wave_notice()
		check(scene.wave_notice.visible and scene.wave_notice_icon.texture == Main.WAVE_ICONS["finale" if wave == 9 else "countdown"] and scene.wave_notice_frame.get_theme_stylebox("panel") == scene.wave_notice_styles[int(wave == 9)],"Compte à rebours après la vague %d : %s" % [wave,"crâne" if wave == 9 else "sablier"])
	check(Rect2(Vector2.ZERO,scene.wave_notice.size).encloses(scene.wave_notice_frame.get_rect()) and scene.wave_notice_frame.get_rect().end.x <= scene.wave_notice_title.position.x and scene.wave_notice_frame.mouse_filter == Control.MOUSE_FILTER_IGNORE,"Cadre de l'annonce à gauche du texte, sans capter la souris")
	scene.free()
	scene = scene_for(faction);m = scene.model
	m.wave = 10;m.spawn_schedule = Model.Campaign.schedule(10);scene._start()
	check(scene.wave_notice_icon.texture == Main.WAVE_ICONS.finale,"Départ de la finale : crâne")
	# Panneau du boss
	var boss: Dictionary = Model.make_enemy(17,7,0);boss.distance = 12
	m.phase = "combat";m.enemies.assign([boss])
	for hp in [20,24]:
		m.fortress_hp = hp;scene._update_interface()
		check(scene.boss_panel.visible and scene.boss_panel.get_theme_stylebox("panel") == scene.boss_styles[int(hp == 20)],"Boss contre %d PV : fond %s" % [hp,"rouge sombre" if hp == 20 else "ordinaire"])
	check(scene.boss_portrait.texture == scene._forecast_portrait(7) and scene.boss_portrait.mouse_filter == Control.MOUSE_FILTER_IGNORE,"Portrait du boss adverse")
	check(scene.boss_portrait.get_global_rect().end.x <= scene.boss_name.get_global_rect().position.x and scene.boss_panel.get_global_rect().encloses(scene.boss_portrait.get_global_rect()),"Portrait dans le panneau, à gauche du nom")
	# Ennemi inspecté : la vue ne dessine un repère que pour lui
	check(scene.map_view.inspected_protection_links().is_empty() or scene.map_view.inspected_enemy_id >= 0,"Aucun lien sans ennemi inspecté")
	scene.free()

func verify_icons() -> void:
	# Depuis la v0.323, le Cor d'alarme a aussi ses deux pictogrammes dans le bandeau (maquette de Codex 7098806a).
	var expected: Dictionary = {"flood":2,"headwinds":1,"miasma":2,"eruptions":2,"sandstorm":2,"rockfall":2,"updraft":2,"seamist":2,"souldrain":2,"alarm":2}
	check(View.AFFIX_ICONS.size() == expected.size(),"Dix affixes à pictogramme fixe, Cor d'alarme compris")
	for id in expected:
		check(View.AFFIX_ICONS[id].size() == expected[id],"%s : %d image(s)" % [id,expected[id]])
		var warning: Texture2D = View.affix_icon({"id":id,"state":"permanent" if expected[id] == 1 else "warning"})
		var active: Texture2D = View.affix_icon({"id":id,"state":"permanent" if expected[id] == 1 else "active"})
		check(warning != null and active != null and (warning == active) == (expected[id] == 1) and warning.get_size() == Vector2(24,24),"%s : annonce et activité distinctes, 24 px" % id)
	check(View.affix_icon({}) == null and View.affix_icon({"id":"inconnu","state":"warning"}) == null,"Bandeau inconnu : pas de pictogramme fixe")
	# Chaque affixe de la campagne donne un bandeau identifié ; annonce courte des Courants ascendants rappelés.
	for number in range(1,201):
		var definition: Dictionary = Catalogue.definition(number)
		if definition.get("combat_affix",{}).is_empty(): continue
		var m := Model.new(true,Model.Maps.for_id(str(definition.map_id)))
		m.configure_wave_set(definition.get("wave_set_id",""));m.configure_combat_affix(definition.combat_affix);m.select_faction(0)
		var id: String = str(definition.combat_affix.id)
		check(View.AFFIX_ICONS.has(id),"Mission %d : %s a son pictogramme" % [number,id])
		m.start()
		var banner: Dictionary = {}
		for step in range(60):
			banner = View.affix_banner_for(m,m.combat_affix)
			if not banner.is_empty(): break
			m.advance(0.5)
		if banner.is_empty(): continue
		check(str(banner.get("id","")) == id,"Mission %d : le bandeau porte l'identifiant de son affixe" % number)
		if id == "updraft" and banner.state == "warning":
			var recalled: Dictionary = View.affix_banner_for(m,m.combat_affix,true)
			check(recalled.text.ends_with("bond 1 case" if int(m.combat_affix.tiles) == 1 else "bond %d cases" % int(m.combat_affix.tiles)) and banner.text.contains("bond d"),"Mission %d : annonce du rappel raccourcie, annonce du biome inchangée" % number)

func verify_veterans(faction: int) -> void:
	var type: int = Main.VETERAN_TYPES[faction]
	var scene = Main.new();root.add_child(scene);scene.set_process(false)
	scene._choose_faction(faction)
	var m = scene.model
	check(m.change_auxiliary(type),"Unité de boutique ouverte pour la mission")
	m.gold = 5000
	scene.selected = 3;scene._update_interface()
	check(not scene.veteran_panel.visible,"Emplacement vide : pas d'encart")
	check(m.buy(3,type) and m.buy(4,faction*3),"Vétéran et défenseur ordinaire achetés")
	for wave in range(1,11):
		m.wave = wave;scene.selected = 3;scene._update_interface()
		var gain: float = m.pivot_bonus(m.defenders[3])
		var filled: int = 6 if wave >= 7 else wave-1
		check(scene.veteran_panel.visible and scene.veteran_value.text == "+%d %% de dégâts" % [0,16,32,48,64,80,90,90,90,90][wave-1] and roundi(gain*100) == [0,16,32,48,64,80,90,90,90,90][wave-1],"Vague %d : %s" % [wave,scene.veteran_value.text])
		check(scene.veteran_ticks.filter(func(tick): return tick.color != Color("45584e")).size() == filled,"Vague %d : %d traits pleins" % [wave,filled])
	scene.selected = 4;scene._update_interface()
	check(not scene.veteran_panel.visible,"Autre unité : pas d'encart")
	m.wave = 4;m.phase = "preparation";check(m.sell(3) and m.buy(3,type),"Revente et rachat")
	scene.selected = 3;scene._update_interface()
	check(scene.veteran_value.text == "+0 % de dégâts","Rachat : le bonus repart de zéro")
	check(scene.veteran_panel.mouse_filter == Control.MOUSE_FILTER_IGNORE and not scene.veteran_panel.get_global_rect().intersects(scene.sell_button.get_global_rect()) and not scene.veteran_panel.get_global_rect().intersects(scene.upgrade_button.get_global_rect()) and not scene.veteran_panel.get_global_rect().intersects(scene.details_label.get_global_rect()),"L'encart ne recouvre ni les actions ni le texte")
	scene.free()

func verify_forecast() -> void:
	# Le cinquième groupe (mission 11 de la Horde, vague 9) et les repères d'entrée, aux couleurs de la carte.
	for number in [11,120,134,1]:
		for faction in range(2):
			var scene = scene_for(faction,number)
			var m = scene.model
			var split: bool = not m.routes.is_empty()
			for wave in range(1,11):
				m.wave = wave;m.phase = "preparation";m.spawn_schedule = Model.Campaign.schedule(wave,m.wave_set_id,m.extra_groups());scene._update_interface()
				var groups: Array = scene.forecast_data.groups
				check(groups.size() <= Main.FORECAST_GROUPS and scene.forecast_rows.filter(func(row): return row.visible).size() == groups.size(),"Mission %d, vague %d : %d groupes, tous affichés" % [number,wave,groups.size()])
				for index in range(groups.size()):
					var entries: Array = groups[index].get("entries",[])
					var chips: Array = scene.forecast_chips[index].filter(func(chip): return chip.panel.visible)
					check(chips.size() == (entries.size() if split and groups.size() > 1 else 0),"Mission %d, vague %d, groupe %d : un repère par entrée" % [number,wave,index+1])
					for rank in range(chips.size()):
						var chip: Dictionary = chips[rank]
						check(chip.text.text == "Entrée %d · %d" % [entries[rank].number,entries[rank].count] and chip.panel.mouse_filter == Control.MOUSE_FILTER_IGNORE,"Repère %s" % chip.text.text)
						check(chip.text.get_theme_font("font").get_string_size(chip.text.text,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x <= chip.text.size.x and chip.panel.position.x+chip.panel.size.x <= scene.forecast_rows[index].size.x,"%s tient dans sa ligne" % chip.text.text)
						check(chip.style.border_color.is_equal_approx(Color("13241f").lerp(View.entry_color(int(entries[rank].number)-1),0.62)),"Repère à la couleur de son entrée")
				check(scene.forecast_rows[groups.size()-1].get_global_rect().end.y <= scene.forecast_reward.get_global_rect().position.y+4 and scene.forecast_panel.get_global_rect().end.y <= 596,"Mission %d, vague %d : le panneau contient ses lignes" % [number,wave])
			scene.free()

func verify_summary() -> void:
	for faction in range(2):
		for case in ["victory","defeat"]:
			var scene = scene_for(faction)
			scene.model.buy(0,faction*3);scene._start();scene.model.advance(10000.0)
			scene.model.phase = case;scene._update_interface();scene._show_run_summary()
			check(scene.summary_open,"Bilan ouvert (%s)" % case)
			var kind: String = "defeat" if case == "defeat" else "victory" if scene._run_finished() else "continue"
			check(scene.summary_icon.texture == Main.SUMMARY_ICONS[kind] and scene.summary_icon.mouse_filter == Control.MOUSE_FILTER_IGNORE,"Emblème du bilan : %s" % kind)
			check(scene.summary_icon.get_rect().end.x <= scene.summary_title.position.x and scene.summary_title.get_theme_font("font").get_string_size(scene.summary_title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x <= scene.summary_title.size.x,"Emblème à gauche du titre, titre entier : %s" % scene.summary_title.text)
			scene.free()
