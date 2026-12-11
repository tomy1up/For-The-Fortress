extends SceneTree
## Quatre maquettes de Codex acceptées pour le prototype par le porteur le 10 décembre 2026, branchées en v0.322 :
## - Horaires par entrée (f58451d1) : au survol d'une puce (sa ligne) ou d'un cartouche d'entrée du plateau (toutes les lignes), trait assombri de 70 % vers
##   le fond de piste et un repère de 3 × 4 px à la couleur de l'entrée par apparition de cette entrée ; le survol simple d'une ligne ne change rien.
## - Noms des défenseurs (1671ac6e) : nom sur 194 px dans le détail des offres, valeurs à partir de x = 258 au pas de 144 px.
## - Sceau près du panneau du boss (5516b622) : un rappel scellé trop long perd « Rappel · » et garde le sceau et « Scellé ».
## - Sceau des anciens dans la fiche H-04 (450658d4) : rappels annulés ou affaiblis, gain des défenseurs, affixe du biome, puis les lignes des défenseurs.
## Valeurs écrites telles quelles d'après les ateliers de Codex. Les horaires sont recalculés ici depuis la planification et l'affectation des trajets du modèle,
## les PV et le gain sont comparés à ce que le combat applique (`_heroic_spawn`, `get_stats`), avec les règles actuelles et celles d'avant la v0.261.
## Rendu seulement : la partie ne change pas.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const View = preload("res://scripts/valley_view.gd")
const Marks = preload("res://scripts/forecast_marks.gd")
const Sheet = preload("res://scripts/offer_sheet.gd")
const Seal = preload("res://scripts/offer_seal.gd")
const Cartouches = preload("res://scripts/offer_cartouches.gd")
const MissionMarks = preload("res://scripts/mission_marks.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Report = preload("res://scripts/run_report.gd")
const Specials = preload("res://scripts/shop_catalogue.gd")
## Noms qui passaient sur deux lignes dans 149 px avant la v0.322 (atelier de Codex).
const FORMER_LONG_NAMES: Array[String] = ["Pyromancien humain","Lanceur de javeline troll","Mage de la foudre humain","Lanceur de masse orc","Éclaireur-observateur","Marchand mercenaire","Chef de guerre vétéran"]
## Missions héroïques dont le rappel scellé perd « Rappel · » à côté du panneau du boss (atelier de Codex, les deux factions).
const COMPACT_MISSIONS: Array[int] = [142,145,148,149,152,155,156,158]
const SEAL_TITLE := "Effets du Sceau sur la mission"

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
	verify_entry_times()
	for side in range(2):
		await verify_forecast_hover(side,197,7,1)
		await verify_forecast_hover(side,131,3,0)
		verify_single_entry(side)
	for type in range(Model.ROSTER.size()):
		var extras: Dictionary = Specials.for_type(type)
		if type >= 6 and (extras.is_empty() or type in [46,47]): continue
		verify_names(int(extras.get("faction",int(type >= 3))),type)
	check(tally.get("former_long_name",0) >= FORMER_LONG_NAMES.size(),"Les sept noms longs d'avant la v0.322 sont rencontrés")
	await verify_seal_audit()
	for side in range(2):
		await verify_seal_header(side,COMPACT_MISSIONS[0])
		await verify_seal_header(side,COMPACT_MISSIONS[-1])
	verify_seal_facts()
	for side in range(2):
		for number in [31,32,113]:
			for legacy in [false,true]:
				await verify_seal_sheet(side,number,legacy,true,0)
		await verify_seal_sheet(side,113,false,false,0)
		await verify_seal_sheet(side,32,false,true,1)
		await verify_seal_sheet(side,113,false,true,0,false)
	verify_other_offers()
	for key in ["entry_wave","entry_split","entry_single","chip_focus","map_focus","map_unused_row","row_rest","pool_reused","speed_two","single_entry","name_row","name_metric",
			"former_long_name","compact","kept_prefix","header_compact","facts_attacker","facts_affix","facts_both","facts_legacy","engine_hp","engine_damage",
			"sheet_both","sheet_attacker","sheet_affix","sheet_legacy","sheet_empty","sheet_second","sheet_rows","sheet_no_biome","chosen","other_offer"]:
		check(tally.get(key,0) > 0,"Cas rencontré : "+key)
	print("Cas rencontrés : ",tally)
	print("MOCK_UPS_V322_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
func mission_model(number: int, difficulty: int, side: int) -> RefCounted:
	var runtime: Dictionary = Catalogue.runtime(Catalogue.id_for(number,difficulty))
	var m := Model.new(true,Model.Maps.for_id(runtime.map_id))
	var ok: bool = m.configure_wave_set(runtime.get("wave_set_id","ford")) and m.configure_enemy_hp(Catalogue.faction_hp_percent(number,side,difficulty)) and m.configure_difficulty(difficulty)
	ok = ok and m.configure_combat_affix(runtime.get("combat_affix",{})) and m.configure_recalled_affix(Catalogue.recalled_affix(number,difficulty))
	ok = ok and m.configure_recalled_attackers(Catalogue.recalled_attackers(number,difficulty)) and m.configure_wave_reinforcements(Catalogue.wave_reinforcements(number,side))
	if difficulty > 0: ok = ok and m.configure_heroic_bonuses((number-1)/10+1)
	check(ok,"Mission %d (%d) configurée" % [number,difficulty])
	return m

func scene(side: int, m: RefCounted) -> Node:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	s._choose_faction(side,m)
	check(s.model == m,"La scène garde le modèle donné")
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	return s

func report(m: RefCounted) -> String:
	return JSON.stringify(Report.build(m))

func state_of(m) -> String:
	return JSON.stringify([m.gold,m.fortress_hp,m.max_hp,m.bonuses,m.defenders,m.bonus_offer,m.wave,m.phase,m.heroic_choice,m.enemies,m.faction,m.rules_v261,str(m.rng.state)])

func width(item: Control, text: String, size: int) -> float:
	return item.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

func label_at(item: Node, text: String, point: Vector2, size: int, ink: Color) -> bool:
	return item is Label and item.text == text and item.position == point and item.get_theme_font_size("font_size") == size and item.get_theme_color("font_color") == ink \
		and item.mouse_filter == Control.MOUSE_FILTER_IGNORE and item.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT and item.vertical_alignment == VERTICAL_ALIGNMENT_TOP

func panel_ok(item: Node, area: Rect2, fill: String, edge: String) -> bool:
	if not item is Panel or item.position != area.position or item.size != area.size: return false
	var skin = item.get_theme_stylebox("panel")
	return skin is StyleBoxFlat and skin.bg_color == Color(fill) and skin.border_color == Color(edge) and skin.border_width_left == 1 and skin.border_width_top == 1 \
		and skin.border_width_right == 1 and skin.border_width_bottom == 1 and skin.corner_radius_top_left == 4 and skin.corner_radius_bottom_right == 4

# ---------------------------------------------------------------- constantes
func verify_constants() -> void:
	check(Marks.ENTRY_DIM == 0.70 and Marks.ENTRY_MARK == Vector2(3,4) and Marks.TRACK == Rect2(51,0,229,4) and Marks.MARK == 4.0 and Marks.TRACK_BED == Color("2d4740"),"Horaires : trait à 70 % vers le fond de piste, repères de 3 × 4 px sur la piste de 229 px")
	check(Sheet.ROW_NAME == Rect2(56,8,194,42) and Sheet.METRIC_X == 258.0 and Sheet.METRIC_STEP == 144.0 and Sheet.METRIC_WIDTH == 140.0 and Sheet.METRIC_VALUE_WIDTH == 140.0 and Sheet.METRIC_COLUMNS == 5,"Noms : 194 px à x = 56, valeurs à x = 258 au pas de 144 px, 140 px par colonne")
	check(Sheet.ROW_NAME.end.x <= Sheet.METRIC_X-8.0 and Sheet.METRIC_X+Sheet.METRIC_STEP*(Sheet.METRIC_COLUMNS-1)+Sheet.METRIC_WIDTH <= Sheet.ROW_WIDTH-8.0,"Noms : 8 px avant les valeurs, cinquième colonne 8 px avant le bord de la ligne")
	check(MissionMarks.RECALL_PREFIX == "Rappel · " and MissionMarks.SEAL_TEXT == "Scellé" and MissionMarks.AFFIX_CLEARANCE == 8.0,"Sceau près du boss : préfixe, état et marge inchangés")
	check(Seal.SEAL == "sceau" and Seal.CODES == [Model.H_SEAL] and Model.H_SEAL == 63 and Seal.TITLE == SEAL_TITLE,"Fiche H-04 : genre, offre et titre « %s »" % SEAL_TITLE)
	check(Seal.TILE == Vector2(307,115) and Seal.TILE_STEP == 326.0 and Seal.TILE_FILL == "1d3028" and Seal.TILE_EDGE == "60765b","Fiche H-04 : cadres de 307 × 115 px au pas de 326 px, fond 1d3028, bord 60765b")
	check(Seal.TILE_ICON == Rect2(11,10,32,32) and Seal.TILE_TITLE == Rect2(53,13,242,25) and Seal.TILE_TITLE_FONT == 16 and Seal.TILE_RESULT == Rect2(12,54,285,27) and Seal.TILE_RESULT_FONT == 18 \
		and Seal.TILE_DETAIL == Rect2(12,83,285,23) and Seal.TILE_DETAIL_FONT == 14,"Fiche H-04 : pictogramme de 32 px, titre en 16 px, résultat en 18 px, précision en 14 px")
	check(Seal.TITLE_INK == Color("d4c195") and Seal.RESULT_INK == Color("d8e8cc") and Seal.DETAIL_INK == Color("b1c5b9"),"Fiche H-04 : encres de l'atelier")
	check(Seal.AFFIX_RESULT == "Affixe rappelé annulé" and Seal.ATTACKER_RESULT == "%d → %d PV" and Seal.ATTACKER_DETAIL == "Attaquant rappelé · PV avant mutation" and Seal.DEFENDERS_TITLE == "Vos défenseurs" \
		and Seal.DEFENDERS_ICON == "degats_24" and Seal.DEFENDERS_RESULT == "+%d %% aux dégâts" and Seal.DEFENDERS_DETAIL == "Dès le choix","Fiche H-04 : textes de l'atelier")
	check(Seal.NATIVE_ICON == Rect2(0,131,24,24) and Seal.NATIVE_TEXT == Rect2(35,132,940,23) and Seal.NATIVE_FONT == 15 and Seal.NATIVE_CAPTION == "%s · Affixe du biome toujours actif","Fiche H-04 : affixe du biome sous les cadres")
	check(Seal.ROWS_TOP == 169.0 and Seal.ROWS_TOP_WITHOUT_NATIVE == 130.0 and Seal.HEIGHT == 196.0,"Fiche H-04 : lignes à 169 px (130 sans affixe du biome), 196 px au moins")
	check(Portraits.icon(Seal.DEFENDERS_ICON) != null and Portraits.icon("sceau_24") != null,"Pictogrammes des dégâts et du sceau présents")

# ---------------------------------------------------------------- horaires par entrée
## Horaires de `ForecastMarks.entry_times`, comparés aux entrées de la prévision : même nombre, même première et dernière apparition, ordre croissant.
func verify_entry_times() -> void:
	for number in range(1,201):
		for difficulty in [0,1]:
			var side: int = (number+difficulty)%2
			var m = mission_model(number,difficulty,side)
			check(m.select_faction(side),"Mission %d : faction choisie" % number)
			for wave in range(1,Model.Campaign.WAVES.size()+1):
				var data: Dictionary = m.forecast_for_routes(wave)
				if data.is_empty(): continue
				var times: Array = Marks.entry_times(m,wave,data.groups)
				var tag: String = "Mission %d (%d), vague %d" % [number,difficulty,wave]
				if m.routes.size() < 2:
					check(times.is_empty(),tag+" : aucun horaire avec une seule entrée");note("entry_single")
					continue
				check(times.size() == data.groups.size(),tag+" : un relevé par groupe")
				if times.size() != data.groups.size(): continue
				note("entry_wave")
				for index in range(data.groups.size()):
					var group: Dictionary = data.groups[index]
					var counted: int = 0
					var numbers: Array = []
					for entry in group.entries:
						var listed: Array = times[index].get(int(entry.number),[])
						numbers.append(int(entry.number))
						counted += listed.size()
						var ordered: bool = true
						for rank in range(1,listed.size()): ordered = ordered and float(listed[rank]) >= float(listed[rank-1])
						check(listed.size() == int(entry.count) and not listed.is_empty() and is_equal_approx(float(listed[0]),float(entry.first_at)) and is_equal_approx(float(listed[-1]),float(entry.last_at)) and ordered,
							tag+", groupe %d, entrée %d : %d apparitions de %s à %s s" % [index,int(entry.number),int(entry.count),str(entry.first_at),str(entry.last_at)])
					var keys: Array = times[index].keys()
					keys.sort();numbers.sort()
					check(counted == int(group.count) and keys == numbers,tag+", groupe %d : toutes les apparitions, entrées de la prévision seulement" % index)
					if numbers.size() > 1: note("entry_split")

## Horaires attendus d'une entrée pour chaque groupe, recalculés depuis la planification et l'affectation des trajets.
func expected_times(s: Node, route: int) -> Array:
	var result: Array = []
	var schedule: Array[Dictionary] = Model.Campaign.schedule(s.forecast_wave,s.model.wave_set_id,s.model.extra_groups())
	var route_id: String = s.model.routes[route].id
	var offset: int = 0
	for group in s.forecast_data.groups:
		var times: Array = []
		for index in range(offset,offset+int(group.count)):
			if s.model.spawn_route_id(index,schedule[index],s.forecast_wave) == route_id: times.append(float(schedule[index].time))
		result.append(times)
		offset += int(group.count)
	return result

func rest_ok(track, group: Dictionary) -> bool:
	var color: Color = Marks.track_color(int(group.type))
	return track.visible and track.marks.all(func(mark: ColorRect) -> bool: return mark.color == color) and track.spawns.all(func(dot: ColorRect) -> bool: return not dot.visible)

func focus_ok(track, group: Dictionary, times: Array, end: float, route: int) -> bool:
	var dim: Color = Marks.track_color(int(group.type)).lerp(Marks.TRACK_BED,0.70)
	if not track.visible or not track.marks.all(func(mark: ColorRect) -> bool: return mark.color == dim) or track.bed.color != Marks.TRACK_BED: return false
	var shown: Array = track.spawns.filter(func(dot: ColorRect) -> bool: return dot.visible)
	if shown.size() != times.size(): return false
	for rank in range(times.size()):
		var dot: ColorRect = shown[rank]
		if dot.position != Vector2(roundf(float(times[rank])/end*(Marks.TRACK.size.x-Marks.MARK)),0) or dot.size != Vector2(3,4) or dot.color != View.entry_color(route): return false
		if dot.mouse_filter != Control.MOUSE_FILTER_IGNORE or dot.get_rect().end.x > Marks.TRACK.size.x or dot.get_index() < track.marks[0].get_index(): return false
	return true

func verify_forecast_hover(side: int, number: int, wave: int, difficulty: int) -> void:
	var m = mission_model(number,difficulty,side)
	var s = scene(side,m)
	m.wave = wave
	s._update_interface()
	var tag: String = "Faction %d, mission %d (%d), vague %d" % [side,number,difficulty,wave]
	check(s.forecast_panel.visible and m.routes.size() >= 2 and s.forecast_data.groups.size() >= 2 and s.forecast_times.size() == s.forecast_data.groups.size(),tag+" : prévision à plusieurs entrées et plusieurs groupes")
	if s.forecast_data.groups.size() < 2 or m.routes.size() < 2:
		s.free()
		return
	var before: String = report(m)
	for speed in [1.0,2.0]:
		s.speed = speed
		s._update_wave_forecast(Vector2.ZERO)
		var groups: Array = s.forecast_data.groups
		var end: float = Marks.scale_end(groups)
		check(s.map_view.highlighted_entries.is_empty() and range(groups.size()).all(func(index: int) -> bool: return rest_ok(s.forecast_tracks[index],groups[index])),tag+" : pistes de repos sans survol")
		if speed == 2.0: note("speed_two")
		# Survol simple d'une ligne (coin du portrait) : entrées de la ligne ciblées, pistes de repos.
		for index in range(groups.size()):
			var at: Vector2 = s.forecast_rows[index].get_global_rect().position+Vector2(4,4)
			var on_chip: bool = s.forecast_chips[index].any(func(chip: Dictionary) -> bool: return chip.panel.visible and chip.panel.get_global_rect().has_point(at))
			s._update_wave_forecast(at)
			check(not on_chip and not s.map_view.highlighted_entries.is_empty() and range(groups.size()).all(func(row: int) -> bool: return rest_ok(s.forecast_tracks[row],groups[row])),tag+", ligne %d : survol simple sans horaires" % index)
			note("row_rest")
		# Puce survolée : horaires de son entrée sur la piste de sa seule ligne.
		for index in range(groups.size()):
			var entries: Array = groups[index].entries
			for rank in range(mini(entries.size(),Main.FORECAST_CHIPS)):
				var chip: Dictionary = s.forecast_chips[index][rank]
				if not chip.panel.visible: continue
				var route: int = int(entries[rank].number)-1
				s._update_wave_forecast(chip.panel.get_global_rect().get_center())
				var expected: Array = expected_times(s,route)
				check(s.map_view.highlighted_entries == [route],tag+", ligne %d, puce %d : entrée ciblée" % [index,route+1])
				for row in range(groups.size()):
					if row == index: check(focus_ok(s.forecast_tracks[row],groups[row],expected[row],end,route) and not expected[row].is_empty(),tag+", ligne %d, puce %d : trait assombri et %d repères" % [index,route+1,expected[row].size()])
					else: check(rest_ok(s.forecast_tracks[row],groups[row]),tag+", ligne %d, puce %d : ligne %d au repos" % [index,route+1,row])
				note("chip_focus")
				if s.forecast_tracks[index].spawns.size() > expected[index].size(): note("pool_reused")
		# Cartouche d'entrée du plateau : horaires de l'entrée sur toutes les pistes ; les groupes qui ne l'empruntent pas gardent le trait assombri seul.
		var labels: Array[Dictionary] = s.map_view.entry_label_layouts()
		for route in range(labels.size()):
			var at: Vector2 = s.map_view.to_global(labels[route].area.get_center())
			if range(groups.size()).any(func(row: int) -> bool: return s.forecast_rows[row].get_global_rect().has_point(at)): continue
			s._update_wave_forecast(at)
			var expected: Array = expected_times(s,route)
			check(s.map_view.highlighted_entries == [route],tag+", cartouche %d : entrée ciblée" % (route+1))
			for row in range(groups.size()):
				check(focus_ok(s.forecast_tracks[row],groups[row],expected[row],end,route),tag+", cartouche %d : ligne %d assombrie, %d repères" % [route+1,row,expected[row].size()])
				if expected[row].is_empty(): note("map_unused_row")
			note("map_focus")
		# Deux survols sans mise à jour entre eux : la piste ne garde que les repères du dernier.
		var track = s.forecast_tracks[0]
		track.focus([0.0,end*0.5,end],end,0)
		track.focus([end*0.5],end,1)
		check(track.spawns.filter(func(dot: ColorRect) -> bool: return dot.visible).size() == 1,tag+" : repères du survol précédent cachés")
		s._update_wave_forecast(Vector2.ZERO)
		check(s.map_view.highlighted_entries.is_empty() and range(groups.size()).all(func(index: int) -> bool: return rest_ok(s.forecast_tracks[index],groups[index])),tag+" : repos revenu à la mise à jour suivante")
	await process_frame
	check(report(m) == before,tag+" : partie inchangée par le survol")
	s.free()

## Une seule entrée (mission 124 en Normal, vague 1) ou un seul groupe : aucun horaire, même en forçant un cartouche.
func verify_single_entry(side: int) -> void:
	var m = mission_model(124,0,side)
	var s = scene(side,m)
	m.wave = 1
	s._update_interface()
	check(s.forecast_panel.visible and s.forecast_data.groups.size() == 1 and not s.forecast_scale.visible,"Faction %d, mission 124 : un seul groupe, sans piste" % side)
	s._focus_forecast_chips(Vector2.ZERO,0)
	check(s.forecast_tracks.all(func(track) -> bool: return track.spawns.all(func(dot: ColorRect) -> bool: return not dot.visible)),"Faction %d, mission 124 : aucun repère" % side)
	s.free()
	for number in range(1,201):
		var single = mission_model(number,0,side)
		if single.routes.size() >= 2: continue
		var found: int = -1
		for wave in range(1,Model.Campaign.WAVES.size()+1):
			if single.forecast_for_routes(wave).get("groups",[]).size() > 1:
				found = wave
				break
		if found < 0: continue
		var t = scene(side,single)
		single.wave = found
		t._update_interface()
		check(t.forecast_scale.visible and t.forecast_times.is_empty(),"Faction %d, mission %d, vague %d : pistes sans horaires par entrée" % [side,number,found])
		t._focus_forecast_chips(Vector2.ZERO,0)
		var groups: Array = t.forecast_data.groups
		check(range(groups.size()).all(func(index: int) -> bool: return rest_ok(t.forecast_tracks[index],groups[index])),"Faction %d, mission %d : une seule entrée, pistes de repos même avec un cartouche forcé" % [side,number])
		note("single_entry")
		t.free()
		return

# ---------------------------------------------------------------- noms des défenseurs
## Comme l'atelier de Codex : chaque défenseur, aux niveaux 1 et 4, dans la ligne de chaque offre qui le concerne.
func verify_names(side: int, type: int) -> void:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	var m := Model.new()
	check(m.configure_difficulty(1),"Héroïque")
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	m.gold = 3000
	m.heroic_unit_enabled = true
	for slot in range(1,4): check(m.buy(slot,(0 if side == 0 else 3)+slot-1),"Défenseurs de la faction %d" % side)
	m.phase = "preparation";m.wave = 1
	if not Specials.for_type(type).is_empty(): m.auxiliary_type = type
	check(m.buy(0,type),"Défenseur %d acheté" % type)
	m.wave = 4;m.phase = "bonus"
	for level in [1,4]:
		m.defenders[0].level = level
		m.defenders[0].branch = 0 if level == 4 else -1
		for code in range(Model.Campaign.BONUSES.size()):
			s._bonus_impact_text(code)
			var rows: Array = s.impact_units.filter(func(unit: Dictionary) -> bool: return unit.slot == 0)
			if rows.is_empty(): continue
			var host := Control.new()
			root.add_child(host)
			Sheet.unit_rows(host,[],rows,0)
			expect_name_row(host.get_child(0),"Défenseur %d, niveau %d, offre %s" % [type,level,Model.Campaign.BONUSES[code].code])
			host.free()
	s.free()

func expect_name_row(row: Panel, tag: String) -> void:
	var title: Label = row.get_child(1)
	var measured: float = width(title,title.text,15)
	check(title.position == Vector2(56,8) and title.size.x == 194.0 and title.get_line_count() == 1 and measured <= 194.0,tag+" : « %s » sur une ligne de 194 px (%d px)" % [title.text,int(measured)])
	note("name_row")
	if title.text in FORMER_LONG_NAMES and measured > 149.0: note("former_long_name")
	for index in range(2,row.get_child_count(),3):
		var head: Label = row.get_child(index)
		var before: Label = row.get_child(index+1)
		var after: Label = row.get_child(index+2)
		var column: int = (index-2)/3
		var x: float = 258.0+144.0*(column%5)
		var used: float = maxf(width(head,head.text,13),after.position.x-before.position.x+width(after,after.text,16))
		check(head.position == Vector2(x,8.0+48.0*floorf(column/5.0)) and before.position.x == x and after.position.x > x and used <= 136.0,tag+" : %s à x = %d, %d px utilisés" % [head.text,int(x),int(used)])
		check(after.position.x+width(after,after.text,16) <= row.size.x-8.0 and title.position.x+194.0 <= x-8.0,tag+" : %s dans la ligne, après le nom" % head.text)
		note("name_metric")

# ---------------------------------------------------------------- sceau près du panneau du boss
## Rappel scellé de toutes les missions héroïques, dans les deux factions : « Rappel · » retiré seulement s'il ne tient pas, sceau et « Scellé » toujours là.
func verify_seal_audit() -> void:
	var probe = scene(0,Model.new())
	var limit: float = probe.boss_panel.position.x-MissionMarks.AFFIX_CLEARANCE
	check(limit == 452.0,"Limite des cadres : 8 px avant le panneau du boss, x = 452 (%d)" % int(limit))
	probe.free()
	var host := Control.new()
	root.add_child(host)
	var compact: Array[int] = []
	var scenes: int = 0
	for number in range(1,201):
		for side in range(2):
			var runtime: Dictionary = Catalogue.runtime(Catalogue.id_for(number,1))
			var m := Model.new(true,Model.Maps.for_id(runtime.map_id))
			check(m.configure_wave_set(runtime.get("wave_set_id","ford")) and m.configure_difficulty(1) and m.configure_combat_affix(runtime.get("combat_affix",{})) and m.configure_recalled_affix(Catalogue.recalled_affix(number,1)) and m.select_faction(side),"Mission %d héroïque" % number)
			m.bonuses.append(Model.H_SEAL)
			if m.recalled_affix.is_empty(): continue
			var before: String = report(m)
			var cards: Control = MissionMarks.affix_cards(host,m,limit)
			var tag: String = "Mission %d, faction %d" % [number,side]
			var card: Panel = cards.get_child(-1)
			var title: Label = card.get_child(1)
			var name: String = str(Catalogue.AFFIX_NAMES[str(m.recalled_affix.id)])
			var x: float = card.position.x
			var full: float = x+27.0+ceilf(width(title,"Rappel · "+name,13))+25.0+ceilf(width(title,"Scellé",12))+8.0
			var shortened: bool = full > limit
			check(card.get_meta("recall") and card.get_child_count() == 4 and card.get_child(3).text == "Scellé" and card.get_child(2).texture == Portraits.icon("sceau_24"),tag+" : sceau et « Scellé » gardés")
			check(title.text == (name if shortened else "Rappel · "+name) and card.get_rect().end.x <= limit,tag+" : « %s » avant le panneau du boss" % title.text)
			var end: float = 27.0+ceilf(width(title,title.text,13))
			check(card.get_child(2).position.x == end+5.0 and card.get_child(3).position.x == end+25.0 and card.size.x == end+25.0+ceilf(width(title,"Scellé",12))+8.0,tag+" : sceau à 5 px du nom, « Scellé » à 25 px, 8 px après")
			check(report(m) == before,tag+" : partie inchangée")
			if shortened:
				note("compact")
				if number not in compact: compact.append(number)
			else: note("kept_prefix")
			cards.free()
			scenes += 1
		if number%25 == 0: await process_frame
	host.free()
	check(compact == COMPACT_MISSIONS and tally.get("compact",0) == 2*COMPACT_MISSIONS.size(),"Rappel sans « Rappel · » en missions %s (%s)" % [str(COMPACT_MISSIONS),str(compact)])
	check(scenes == 280,"280 rappels d'affixe en Héroïque, deux factions (%d)" % scenes)

## Dans la scène de la mission, au combat du boss : même cadre, infobulle de l'annulation.
func verify_seal_header(side: int, number: int) -> void:
	var m = mission_model(number,1,side)
	var s = scene(side,m)
	m.bonuses.append(Model.H_SEAL)
	m.wave = 9;m.phase = "finished"
	check(m.prepare_next_wave() and m.start(),"Mission %d : dernière vague lancée" % number)
	for tick in range(90):
		m.advance(0.5)
		if m.enemies.any(func(enemy: Dictionary) -> bool: return enemy.type == 7 and enemy.hp > 0): break
	s._update_interface()
	var tag: String = "Faction %d, mission %d" % [side,number]
	check(s.boss_panel.visible and s.affix_cards != null and m.active_recalled_affix().is_empty() and not m.combat_affix.is_empty(),tag+" : boss en jeu, rappel scellé, affixe du biome actif")
	if s.affix_cards == null:
		s.free()
		return
	var card: Panel = s.affix_cards.get_child(-1)
	var name: String = str(Catalogue.AFFIX_NAMES[str(m.recalled_affix.id)])
	check(card.get_child(1).text == name and card.get_child_count() == 4 and card.get_child(3).text == "Scellé" and card.get_global_rect().end.x <= s.boss_panel.position.x-8.0,tag+" : « %s », sceau et « Scellé » avant le panneau du boss" % name)
	check(card.tooltip_text.contains("Sceau des anciens : cet affixe rappelé n'a plus d'effet."),tag+" : infobulle de l'annulation gardée")
	note("header_compact")
	await process_frame
	s.free()

# ---------------------------------------------------------------- Sceau des anciens dans la fiche H-04
## Valeurs de la fiche pour toutes les missions héroïques à rappel, comparées au combat : PV à l'apparition (`_heroic_spawn`) et gain de dégâts (`get_stats`).
func verify_seal_facts() -> void:
	for number in range(21,201):
		for legacy in [false,true]:
			var side: int = number%2
			var m = mission_model(number,1,side)
			check(m.select_faction(side),"Mission %d : faction" % number)
			m.rules_v261 = not legacy
			if m.recalled_affix.is_empty() and m.recalled_attackers.is_empty(): continue
			var tag: String = "Mission %d, faction %d, %s" % [number,side,"règles d'avant la v0.261" if legacy else "règles actuelles"]
			var values: Dictionary = Cartouches.facts(Model.H_SEAL,m)
			var type: int = -1 if m.recalled_attackers.is_empty() else int(m.recalled_attackers[0][1])
			check(m.recalled_attackers.all(func(group: Array) -> bool: return int(group[1]) == type),tag+" : un seul type d'attaquant rappelé")
			check(values.kind == Seal.SEAL and values.code == Model.H_SEAL and values.faction == side and values.affix == str(m.recalled_affix.get("id","")) and values.native == str(m.combat_affix.get("id","")) and values.attacker == type,tag+" : rappels et affixe du biome lus sur la mission")
			check(values.gain == (0 if legacy else 15),tag+" : gain de %d %%" % values.gain)
			if legacy: note("facts_legacy")
			note("facts_both" if type >= 0 and not values.affix.is_empty() else "facts_attacker" if type >= 0 else "facts_affix")
			var kept: Array = m.bonuses.duplicate()
			if type >= 0:
				var plain: Dictionary = Model.make_enemy(95,type,0.0,side,m.enemy_hp_percent)
				check(is_equal_approx(float(values.hp_before),float(plain.max_hp)),tag+" : PV avant le Sceau, ceux de l'apparition (%s)" % str(values.hp_before))
				m.bonuses.append(Model.H_SEAL)
				var sealed: Dictionary = Model.make_enemy(95,type,0.0,side,m.enemy_hp_percent)
				m._heroic_spawn(sealed,true)
				var other: Dictionary = Model.make_enemy(96,1,0.0,side,m.enemy_hp_percent)
				var other_hp: float = float(other.max_hp)
				m._heroic_spawn(other,true)
				m.bonuses.assign(kept)
				check(is_equal_approx(float(values.hp_after),float(sealed.max_hp)) and is_equal_approx(float(values.hp_after),float(values.hp_before)*(0.6 if legacy else 0.4)) and other.max_hp == other_hp,tag+" : PV après le Sceau, ceux que le combat donne (%s)" % str(values.hp_after))
				note("engine_hp")
			else: check(values.hp_before == 0.0 and values.hp_after == 0.0,tag+" : sans attaquant rappelé, pas de PV")
			if number%20 == 1:
				check(m.buy(0,0 if side == 0 else 3),tag+" : défenseur acheté")
				var base: float = float(m.get_stats(0).direct_bonus)
				m.bonuses.append(Model.H_SEAL)
				var boosted: float = float(m.get_stats(0).direct_bonus)
				m.bonuses.assign(kept)
				check(is_equal_approx(boosted-base,values.gain*0.01),tag+" : dégâts des défenseurs +%d %% au combat" % values.gain)
				note("engine_damage")

func expect_tile(tile: Node, x: float, title: String, icon: Texture2D, result: String, detail: String, tag: String) -> void:
	check(panel_ok(tile,Rect2(x,0,307,115),"1d3028","60765b") and tile.mouse_filter == Control.MOUSE_FILTER_IGNORE,tag+" : cadre de 307 × 115 px à x = %d" % int(x))
	if not tile is Panel: return
	var parts: Array = tile.get_children()
	check(parts.size() == (3 if detail.is_empty() else 4),tag+" : %d éléments" % parts.size())
	if parts.size() < 3: return
	check(parts[0] is TextureRect and parts[0].position == Vector2(11,10) and parts[0].size == Vector2(32,32) and parts[0].texture == icon and icon != null and parts[0].stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED,tag+" : pictogramme de 32 px en (11, 10)")
	check(label_at(parts[1],title,Vector2(53,13),16,Color("d4c195")) and width(parts[1],title,16) < 242.0,tag+" : titre « %s » en 16 px" % title)
	check(label_at(parts[2],result,Vector2(12,54),18,Color("d8e8cc")),tag+" : « %s » en 18 px" % result)
	if parts.size() == 4: check(label_at(parts[3],detail,Vector2(12,83),14,Color("b1c5b9")),tag+" : « %s » en 14 px" % detail)

## Fiche ouverte : cadres, affixe du biome et lignes des défenseurs, avec ou sans défenseur, dans la première ou la deuxième case.
func verify_seal_sheet(side: int, number: int, legacy: bool, defended: bool, cell: int, biome: bool = true) -> void:
	var m = mission_model(number,1,side)
	if not biome: check(m.configure_combat_affix({}),"Mission %d : affixe du biome retiré pour l'essai" % number)
	var s = scene(side,m)
	m.rules_v261 = not legacy
	if defended: check(m.buy(0,0 if side == 0 else 3),"Défenseur acheté")
	m.wave = 4;m.phase = "bonus";m.heroic_choice = true
	m.bonus_offer.assign([Model.H_SEAL,Model.H_FORGE] if cell == 0 else [Model.H_FORGE,Model.H_SEAL])
	var tag: String = "Faction %d, mission %d, %s, %s, case %d%s" % [side,number,"règles d'avant la v0.261" if legacy else "règles actuelles","un défenseur" if defended else "sans défenseur",cell,"" if biome else ", sans affixe du biome"]
	var before: String = state_of(m)
	s._update_bonus_panel()
	s._open_bonus_details(cell)
	check(s.bonus_detail_index == cell,tag+" : détail ouvert")
	var sheet: Control = s.bonus_sheets[cell]
	var values: Dictionary = Seal.facts(Model.H_SEAL,m)
	check(sheet != null and sheet.get_parent() == s.bonus_impact_scrollers[cell] and not s.bonus_impacts[cell].visible and sheet.mouse_filter == Control.MOUSE_FILTER_IGNORE,tag+" : fiche à la place du texte")
	check(s.bonus_impact_titles[cell].text == SEAL_TITLE and not s.bonus_paid_note.visible,tag+" : titre « %s »" % SEAL_TITLE)
	if sheet == null:
		s.free()
		return
	var children: Array = sheet.get_children()
	var tiles: Array = children.filter(func(child: Node) -> bool: return child is Panel and not child.has_meta("slot"))
	var rows: Array = children.filter(func(child: Node) -> bool: return child is Panel and child.has_meta("slot"))
	var affix: String = str(m.recalled_affix.get("id",""))
	var type: int = -1 if m.recalled_attackers.is_empty() else int(m.recalled_attackers[0][1])
	var native: String = str(m.combat_affix.get("id",""))
	var gain: int = 0 if legacy else 15
	check(tiles.size() == int(not affix.is_empty())+int(type >= 0)+int(gain > 0),tag+" : %d cadres" % tiles.size())
	var x: float = 0.0
	var rank: int = 0
	if not affix.is_empty() and rank < tiles.size():
		expect_tile(tiles[rank],x,str(Catalogue.AFFIX_NAMES[affix]),Portraits.affix(affix),"Affixe rappelé annulé","",tag+", affixe rappelé")
		rank += 1;x += 326.0
	if type >= 0 and rank < tiles.size():
		var hp: Array[int] = [maxi(1,roundi(float(values.hp_before))),maxi(1,roundi(float(values.hp_after)))]
		check(hp[1] == maxi(1,roundi(Model.scaled_enemy_hp(type,m.enemy_hp_percent)*(0.6 if legacy else 0.4))),tag+" : PV arrondis à l'affichage seulement")
		expect_tile(tiles[rank],x,str(Model.Enemies.for_profile(type,side).name),Portraits.enemy(type,side),"%d → %d PV" % hp,"Attaquant rappelé · PV avant mutation",tag+", attaquant rappelé")
		rank += 1;x += 326.0
	if gain > 0 and rank < tiles.size(): expect_tile(tiles[rank],x,"Vos défenseurs",Portraits.icon("degats_24"),"+15 % aux dégâts","Dès le choix",tag+", défenseurs")
	var pictures: Array = children.filter(func(child: Node) -> bool: return child is TextureRect)
	var captions: Array = children.filter(func(child: Node) -> bool: return child is Label)
	if native.is_empty(): check(pictures.is_empty() and captions.is_empty(),tag+" : sans affixe du biome, aucune ligne sous les cadres")
	else:
		check(pictures.size() == 1 and pictures[0].position == Vector2(0,131) and pictures[0].size == Vector2(24,24) and pictures[0].texture == Portraits.affix(native) and pictures[0].texture != null,tag+" : pictogramme de l'affixe du biome")
		check(captions.size() == 1 and label_at(captions[0],"%s · Affixe du biome toujours actif" % Catalogue.AFFIX_NAMES[native],Vector2(35,132),15,Color("b1c5b9")),tag+" : « %s · Affixe du biome toujours actif »" % Catalogue.AFFIX_NAMES[native])
	var top: float = 169.0 if not native.is_empty() else 130.0
	# Une ligne pour le défenseur acheté quand le Sceau change ses dégâts ; aucune sans défenseur ou sans gain (règles d'avant la v0.261).
	check(rows.size() == (1 if defended and gain > 0 else 0),tag+" : %d ligne(s) de défenseur" % rows.size())
	for index in range(rows.size()):
		check(rows[index].position == Vector2(0,top+64.0*index) and rows[index].size == Vector2(988,58),tag+" : ligne %d à %d px" % [index,int(top+64.0*index)])
		var damage: Label = rows[index].get_child(2)
		check(damage.text == "Dégâts directs" and damage.position == Vector2(258,8),tag+" : dégâts directs dans la première colonne")
	check(sheet.custom_minimum_size == Vector2(994,maxf(196.0,top+64.0*rows.size())),tag+" : hauteur de %d px" % int(sheet.custom_minimum_size.y))
	note("sheet_legacy" if legacy else "sheet_both" if type >= 0 and not affix.is_empty() else "sheet_attacker" if type >= 0 else "sheet_affix")
	if not defended: note("sheet_empty")
	if cell == 1: note("sheet_second")
	if not rows.is_empty(): note("sheet_rows")
	if native.is_empty() and not rows.is_empty(): note("sheet_no_biome")
	await process_frame
	await process_frame
	check(not s.bonus_impact_scrollers[cell].get_v_scroll_bar().visible,tag+" : fiche entière sans défilement")
	check(state_of(m) == before,tag+" : partie inchangée par l'aperçu")
	s._close_bonus_details()
	m.phase = "bonus"
	check(m.choose_bonus(Model.H_SEAL) and Model.H_SEAL in m.bonuses and m.active_recalled_affix().is_empty(),tag+" : Sceau choisi comme avant, rappel annulé")
	note("chosen")
	s.free()

## Les autres offres ne changent pas de genre ; le Sceau n'a pas d'aperçu hors de sa fiche.
func verify_other_offers() -> void:
	var m = mission_model(113,1,0)
	check(m.select_faction(0),"Faction")
	for code in range(Model.Campaign.BONUSES.size()):
		var values: Dictionary = Seal.facts(code,m)
		if code == Model.H_SEAL: check(values.kind == Seal.SEAL,"H-04 : aperçu du Sceau")
		else:
			check(values.is_empty() and str(Cartouches.facts(code,m).get("kind","")) != Seal.SEAL,"%s : sans aperçu du Sceau" % Model.Campaign.BONUSES[code].code)
			note("other_offer")
	check(Cartouches.facts(Model.H_WINTER,m).kind == "hiver","Hiver éternel garde son aperçu")
