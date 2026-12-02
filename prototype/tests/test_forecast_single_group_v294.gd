extends SceneTree
## Prévision allégée (v0.294, décision du porteur du 2 décembre 2026 : « Oui, allège-la ») : quand la vague n'a qu'un groupe, la répartition par entrée n'est plus répétée dans le panneau.
## Les cartouches de la carte donnent alors exactement les mêmes effectifs ; l'infobulle garde les horaires. Affichage seulement.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Report = preload("res://scripts/run_report.gd")
var checks: int = 0
var failures: int = 0
var breaths: int = 0
var tally: Dictionary = {"alone":0,"several":0,"single_route":0}

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func _initialize() -> void: call_deferred("run")

## Une image de temps en temps : le lanceur n'en accorde que 120 à une suite.
func breathe() -> void:
	breaths += 1
	if breaths%10 == 0: await process_frame

func run() -> void:
	root.size = Vector2i(1280,800)
	for number in range(1,201):
		for faction in range(2):
			for heroic in [false,true]:
				await breathe()
				verify_mission(number,faction,heroic)
	check(tally.alone > 200 and tally.several > 2000 and tally.single_route > 2000,"Les trois cas sont rencontrés : %s" % [tally])
	print("Vagues annoncées : ",tally)
	await verify_hover()
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

## Mission telle que la campagne la lance : renforts, affixe et attaquants rappelés compris.
func game(number: int, faction: int, heroic: bool) -> Node:
	var d: Dictionary = Catalogue.definition(number);var s = Main.new()
	s.model = Model.new(true,Model.Maps.for_id(str(d.map_id)));s.mission_definition = {}
	s.model.configure_wave_set(d.get("wave_set_id",""));s.model.configure_combat_affix(d.get("combat_affix",{}))
	s.model.configure_wave_reinforcements(Catalogue.wave_reinforcements(number,faction))
	if heroic:
		s.model.configure_difficulty(1)
		s.model.configure_recalled_affix(Catalogue.recalled_affix(number,1));s.model.configure_recalled_attackers(Catalogue.recalled_attackers(number,1))
	root.add_child(s);s.set_process(false);s._choose_faction(faction,s.model);return s

func verify_mission(number: int, faction: int, heroic: bool) -> void:
	var s = game(number,faction,heroic)
	var m = s.model
	for wave in range(1,11):
		var tag: String = "Mission %d, faction %d, %s, vague %d" % [number,faction,"Héroïque" if heroic else "Normal",wave]
		m.wave = wave;m.phase = "preparation";m.spawn_schedule = Model.Campaign.schedule(wave,m.wave_set_id,m.extra_groups())
		s._update_wave_forecast(Vector2.ZERO)
		var groups: Array = s.forecast_data.groups
		var several_routes: bool = m.routes.size() >= 2
		var shown: bool = several_routes and groups.size() > 1
		tally["single_route" if not several_routes else "several" if shown else "alone"] += 1
		var step: int = 60 if shown else 44
		check(s.forecast_panel.visible and s.forecast_panel.size.y == Main.FORECAST_TOP+4+groups.size()*step+(50 if wave == 1 else 30),tag+" : hauteur du panneau")
		for index in range(groups.size()):
			var row: Control = s.forecast_rows[index]
			var chips: Array = s.forecast_chips[index].filter(func(chip: Dictionary) -> bool: return chip.panel.visible)
			var entries: Array = groups[index].get("entries",[])
			check(row.visible and row.position.y == Main.FORECAST_TOP+step*index and row.size.y == step-4,tag+" : ligne %d en place" % (index+1))
			check(s.forecast_routes[index].visible == shown and chips.size() == (entries.size() if shown else 0),tag+" : étiquettes d'entrée seulement s'il y a plusieurs groupes")
			check(s.forecast_names[index].text.begins_with("%d × " % groups[index].count) and s.forecast_portraits[index].texture != null,tag+" : effectif et portrait du groupe")
			check(row.position.y+row.size.y <= s.forecast_reward.position.y,tag+" : rien ne recouvre le gain")
			for entry in entries: check(row.tooltip_text.contains("Entrée %d : %d ennemi" % [entry.number,entry.count]),tag+" : l'infobulle garde la répartition et les horaires")
		check(s.forecast_reward.position.y == Main.FORECAST_TOP+4+groups.size()*step and s.forecast_reward.position.y+s.forecast_reward.size.y <= s.forecast_panel.size.y,tag+" : gain dans le panneau")
		if not several_routes: continue
		# Ce que le panneau ne répète plus se lit sur la carte, au nombre près.
		var labels: Array[Dictionary] = s.map_view.entry_label_layouts()
		check(labels.size() == m.routes.size(),tag+" : un cartouche par entrée")
		var total: int = 0
		for label in labels: total += maxi(int(label.count),0)
		check(total == int(s.forecast_data.total),tag+" : les cartouches annoncent tous les ennemis")
		if groups.size() != 1: continue
		var announced: Array = groups[0].entries.map(func(entry: Dictionary) -> Array: return [int(entry.number),int(entry.count)])
		var mapped: Array = labels.filter(func(label: Dictionary) -> bool: return int(label.count) > 0).map(func(label: Dictionary) -> Array: return [int(label.number),int(label.count)])
		check(announced == mapped,tag+" : un groupe, mêmes effectifs sur la carte (%s, %s)" % [announced,mapped])
	s.free()

## Le survol d'un groupe seul désigne toujours ses routes, le survol d'un cartouche la sienne ; la consultation ne change pas la partie.
func verify_hover() -> void:
	for faction in range(2):
		for number in [26,124]:
			var s = game(number,faction,false)
			s.model.wave = 1;s.model.spawn_schedule = Model.Campaign.schedule(1,s.model.wave_set_id,s.model.extra_groups())
			var before: String = JSON.stringify([Report.build(s.model),str(s.model.rng.state)])
			s._update_interface();await process_frame
			s._update_wave_forecast(s.forecast_rows[0].get_global_rect().get_center())
			var expected: Array = s.forecast_data.groups[0].entries.map(func(entry: Dictionary) -> int: return int(entry.number)-1)
			check(s.forecast_data.groups.size() == 1 and s.map_view.highlighted_entries == expected and expected.size() == s.model.routes.size(),"Mission %d : le survol du groupe désigne ses %d routes" % [number,expected.size()])
			s._update_wave_forecast(s.forecast_rows[0].get_global_rect().end+Vector2(-4,12))
			check(s.map_view.highlighted_entries.is_empty(),"Mission %d : sous la ligne, plus de survol" % number)
			for label in s.map_view.entry_label_layouts():
				s._update_wave_forecast(s.map_view.to_global(label.area.get_center()))
				check(s.map_view.highlighted_entries == [int(label.number)-1],"Mission %d : le cartouche désigne sa route" % number)
			s.map_view.queue_redraw();await process_frame
			check(before == JSON.stringify([Report.build(s.model),str(s.model.rng.state)]),"Mission %d : consulter la prévision ne change rien" % number)
			# Vague 2 : plusieurs groupes, les étiquettes reviennent ; puis retour à un groupe.
			s.model.wave = 2;s.model.spawn_schedule = Model.Campaign.schedule(2,s.model.wave_set_id,s.model.extra_groups());s._update_interface()
			check(s.forecast_data.groups.size() > 1 and s.forecast_chips[0][0].panel.visible and s.forecast_routes[0].visible,"Mission %d : plusieurs groupes, étiquettes affichées" % number)
			s.model.wave = 1;s.model.spawn_schedule = Model.Campaign.schedule(1,s.model.wave_set_id,s.model.extra_groups());s._update_interface()
			check(not s.forecast_chips[0].any(func(chip: Dictionary) -> bool: return chip.panel.visible) and not s.forecast_routes[0].visible,"Mission %d : un seul groupe, étiquettes retirées" % number)
			s.free()
