extends SceneTree
## Bilan de partie (v0.304), demande du porteur « go, on enchaîne avec la suite » du 6 décembre 2026 : deux maquettes de Codex
## acceptées pour le prototype par le porteur le 5 décembre 2026.
## - Résultat de chaque vague (286261e8, fiche `Visuels_Resultats_Vagues_Bilan.md`) : coche, croix, tiret ou point d'interrogation
##   dans une réserve de 18 × 18 px au début de la cellule ; libellé au survol et dans le nom accessible ; ligne toujours cliquable.
## - Message d'export du rapport (5352226a, fiche `Visuels_Etat_Export_Rapport.md`) : panneau agrandi de 26 px, message court
##   6 px sous le bouton d'export, vert si le rapport est enregistré, corail sinon ; chemin ou détail de l'erreur au survol.
## Rendu seulement : aucune règle ni valeur ne change. Rejoue les scénarios des ateliers de Codex (victoire, défaite à la
## deuxième vague, relevé incomplet ; état initial, export refusé, export réussi) dans les deux factions.
const Main = preload("res://scripts/main.gd")
const Sample = preload("res://tests/test_campaign_sample.gd")
const Report = preload("res://scripts/run_report.gd")
const Marks = preload("res://scripts/summary_marks.gd")
## Valeurs écrites dans les maquettes de Codex (et non relues dans le jeu, pour qu'une constante modifiée par erreur soit vue).
const RESULT_TINTS: Dictionary = {"Terminée":"bddea6","Défaite":"f6ad99","Non relevée":"e2be86","Non jouée":"899f94"}
const RESULT_SIZE := Vector2(18,18)
const RESULT_CELL := Vector2(724,3) # début de la cellule « Résultat » dans la ligne
const PANEL := Rect2(154,70,972,686) # 660 + 26 px
const BUTTONS: Array[Rect2] = [Rect2(24,622,240,31),Rect2(284,622,240,31),Rect2(548,622,212,31),Rect2(784,622,164,31)] # 30 px demandés, 31 px de hauteur minimale de la police
const NOTE_AT := Vector2(24,659) # 6 px sous le bas du bouton d'export, comme dans l'atelier de Codex
const SAVED := "Rapport enregistré"
const FAILED := "Export impossible"
const OPEN_FAILED := "Ouverture impossible"
const SAVED_TINT := Color("bde1a4")
const FAILED_TINT := Color("f1ac99")
# Dossiers d'essai propres au processus : plusieurs copies du test peuvent tourner en même temps.
var TEST_BASE: String = "user://test_reports_v304_%d" % OS.get_process_id()
var BLOCKER: String = "user://test_reports_v304_%d_blocker.txt" % OS.get_process_id()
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
	verify_mark()
	verify_old_texts()
	for side in range(2):
		for mode in ["victory","defeat","missing"]: await verify_results(side,mode)
		await verify_refresh(side)
		await verify_footer(side)
		await verify_defeat_footer(side)
	print("Cas rencontrés : ",seen)
	print("SUMMARY_V304_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
func scene(side: int) -> Node:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	s._choose_faction(side)
	s.map_view.frozen_ambient = true;s.map_view.set_process(false)
	s.report_base = TEST_BASE
	s.report_opener = func(_path: String) -> int: return OK # aucun dossier ne s'ouvre pendant les tests
	return s

func snapshot(s: Node) -> String:
	return JSON.stringify([Report.build(s.model),s.model.wave_history,str(s.model.rng.state)])

## Partie jouée comme dans l'atelier de Codex : victoire de l'échantillon, ou défaite à la deuxième vague.
func play(model: RefCounted, mode: String) -> void:
	if mode == "victory":
		Sample.play(model,Sample.POSITIONS[0])
		check(model.phase == "victory" and model.wave_history.size() == 10,"Échantillon remporté en dix vagues")
		return
	for index in range(2):
		model.start();model.advance(1000)
		if index == 0: model.prepare_next_wave()
	check(model.phase == "defeat" and model.wave_history.size() == 2,"Défaite à la deuxième vague")

func expected_results(mode: String) -> Array[String]:
	var labels: Array[String] = []
	for index in range(10):
		if mode == "victory": labels.append("Terminée")
		elif index == 0: labels.append("Non relevée" if mode == "missing" else "Terminée")
		elif index == 1: labels.append("Défaite")
		else: labels.append("Non jouée")
	return labels

## Clic gauche réel au centre d'un contrôle (appui puis relâchement).
func click(target: Control) -> void:
	var at: Vector2 = target.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new();motion.position = at;motion.global_position = at
	root.push_input(motion)
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT;event.pressed = pressed;event.position = at;event.global_position = at
		root.push_input(event)
	await process_frame

func remove_tree(path: String) -> void:
	var dir := DirAccess.open(path)
	if dir == null: return
	for name in dir.get_files(): DirAccess.remove_absolute(path.path_join(name))
	for name in dir.get_directories(): remove_tree(path.path_join(name))
	DirAccess.remove_absolute(path)

# ---------------------------------------------------------------- repère seul
func verify_mark() -> void:
	check(Marks.RESULT_STATES == ["Terminée","Défaite","Non relevée","Non jouée"],"Quatre états de résultat, ceux du tableau existant")
	check(Marks.RESULT_SIZE == RESULT_SIZE,"Réserve de 18 × 18 px")
	check(Marks.FOOTER_EXTRA == 26.0 and Marks.REPORT_NOTE_GAP == 6.0,"Panneau agrandi de 26 px, message 6 px sous le bouton")
	check(Marks.REPORT_SAVED == SAVED and Marks.REPORT_FAILED == FAILED and Marks.REPORT_OPEN_FAILED == OPEN_FAILED,"Messages courts de la maquette")
	check(Marks.REPORT_SAVED_TINT == SAVED_TINT and Marks.REPORT_FAILED_TINT == FAILED_TINT,"Vert bde1a4 pour l'enregistrement, corail f1ac99 pour l'échec")
	var mark = Marks.WaveResult.new()
	check(mark.size == RESULT_SIZE and mark.mouse_filter == Control.MOUSE_FILTER_PASS and mark.focus_mode == Control.FOCUS_NONE,"Repère de 18 px qui laisse passer le clic vers la ligne, sans prise de focus")
	for label in RESULT_TINTS:
		mark.show_result(label)
		check(mark.status == label and mark.tint() == Color(RESULT_TINTS[label]),"%s : teinte %s (obtenu %s)" % [label,RESULT_TINTS[label],mark.tint().to_html(false)])
		check(mark.tooltip_text == label and mark.get_tooltip(Vector2(9,9)) == label and mark.accessibility_name == label,"%s : libellé complet au survol et dans le nom accessible" % label)
	mark.free()

## Les longs messages de la v0.298 ont disparu du jeu.
func verify_old_texts() -> void:
	var source: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	for old in ["Rapport enregistré sur ce PC","Survolez ce message pour lire le détail","Survolez ce message pour lire le chemin du dossier"]:
		check(not source.contains(old),"Ancien message retiré : « %s »" % old)

# ---------------------------------------------------------------- résultat de chaque vague (maquette 286261e8)
func verify_results(side: int, mode: String) -> void:
	var s = scene(side);play(s.model,"victory" if mode == "victory" else "defeat")
	if mode == "missing": s.model.wave_history.remove_at(0)
	var before: String = snapshot(s)
	s._show_run_summary();s._set_summary_tab(0)
	await process_frame
	var key: String = "%d_%s" % [side,mode]
	var labels: Array[String] = expected_results(mode)
	check(s.summary_open and s.summary_wave_content.visible and s.summary_results.size() == 10,"%s : dix repères dans l'onglet Vagues" % key)
	for index in range(10):
		var wave: int = index+1
		var row: Button = s.summary_rows[index]
		var cell: Label = s.summary_cells[index][6]
		var mark = s.summary_results[index]
		note(labels[index])
		check(mark is Marks.WaveResult and mark.get_parent() == row and mark.position == RESULT_CELL and cell.position == RESULT_CELL and mark.size == RESULT_SIZE,"%s, vague %d : repère de 18 px au début de la cellule « Résultat »" % [key,wave])
		check(cell.get_rect().encloses(mark.get_rect()),"%s, vague %d : repère dans la cellule" % [key,wave])
		check(mark.status == labels[index],"%s, vague %d : %s (obtenu %s)" % [key,wave,labels[index],mark.status])
		check(cell.text == labels[index] and cell.visible and cell.modulate.a == 0.0,"%s, vague %d : libellé gardé, transparent, pour le rapport et les tests" % [key,wave])
		check(mark.tooltip_text == labels[index] and mark.accessibility_name == labels[index] and mark.mouse_filter == Control.MOUSE_FILTER_PASS,"%s, vague %d : « %s » au survol et dans le nom accessible" % [key,wave,labels[index]])
		check(mark.visible and mark.is_visible_in_tree(),"%s, vague %d : repère visible, ligne grisée comprise" % [key,wave])
		check(row.disabled == (labels[index] in ["Non relevée","Non jouée"]),"%s, vague %d : ligne grisée seulement sans relevé" % [key,wave])
		check(mark.get_global_rect().size == RESULT_SIZE and Rect2(Vector2.ZERO,Vector2(1280,800)).encloses(mark.get_global_rect()),"%s, vague %d : repère à l'écran" % [key,wave])
	# Le repère du boss reste dans la première colonne, indépendant du résultat.
	check(s.summary_boss_mark.get_parent() == s.summary_rows[9] and not s.summary_boss_mark.get_global_rect().intersects(s.summary_results[9].get_global_rect()),"%s : repère du boss indépendant, dans la première colonne" % key)
	# Clic réel sur le repère : la ligne se sélectionne comme avant ; rien ne se passe sur une ligne grisée.
	var last: int = 10 if mode == "victory" else 2
	s._select_summary_wave(0)
	await click(s.summary_results[last-1])
	check(s.summary_selected_wave == last and s.summary_rows[last-1].button_pressed,"%s : un clic sur le repère de la vague %d la sélectionne" % [key,last])
	if mode != "victory":
		await click(s.summary_results[4])
		check(s.summary_selected_wave == last,"%s : un clic sur une vague non jouée ne change pas la sélection" % key)
		check(s.summary_results[4].get_tooltip(Vector2(9,9)) == "Non jouée","%s : libellé lisible au survol d'une ligne grisée" % key)
	if mode == "missing":
		await click(s.summary_results[0])
		check(s.summary_selected_wave == last and s.summary_results[0].get_tooltip(Vector2(9,9)) == "Non relevée","%s : vague sans relevé non sélectionnable, libellé au survol" % key)
	# Retour depuis la défense finale : les repères ne bougent pas.
	await click(s.summary_final_button)
	check(s.summary_selected_wave == 0 and s.summary_final_button.disabled,"%s : défense finale affichée" % key)
	var after: Array[String] = []
	for mark in s.summary_results: after.append(mark.status)
	check(after == labels,"%s : repères inchangés au retour de la défense finale" % key)
	root.gui_release_focus()
	s.summary_rows[last-1].grab_focus()
	check(s.summary_selected_wave == last,"%s : sélection au clavier toujours possible" % key)
	check(snapshot(s) == before,"%s : partie et rapport inchangés" % key)
	s.queue_free();await process_frame

## Un bilan rouvert suit le relevé : la première vague perd son relevé et devient « Non relevée ».
func verify_refresh(side: int) -> void:
	var s = scene(side);play(s.model,"defeat")
	s._show_run_summary();s._set_summary_tab(0)
	await process_frame
	check(s.summary_results[0].status == "Terminée","Faction %d : vague 1 terminée avant le retrait de son relevé" % side)
	s._close_run_summary()
	s.model.wave_history.remove_at(0)
	s._show_run_summary();s._set_summary_tab(0)
	await process_frame
	check(s.summary_results[0].status == "Non relevée" and s.summary_results[0].tooltip_text == "Non relevée" and s.summary_cells[0][6].text == "Non relevée","Faction %d : repère mis à jour à la réouverture du bilan" % side)
	check(s.summary_results.size() == 10,"Faction %d : pas de repère en double à la réouverture" % side)
	s.queue_free();await process_frame

# ---------------------------------------------------------------- message d'export (maquette 5352226a)
func verify_geometry(s: Node, key: String) -> void:
	var note_label: Label = s.report_status
	var panel: Control = note_label.get_parent()
	check(panel.position == PANEL.position and panel.size == PANEL.size,"%s : panneau du bilan agrandi de 26 px (%s)" % [key,panel.get_rect()])
	check(Rect2(Vector2.ZERO,Vector2(1280,800)).encloses(panel.get_global_rect()),"%s : panneau entier à l'écran" % key)
	var buttons: Array = [s.report_button,s.summary_talents_button,s.summary_campaign_button,s.summary_close]
	for index in range(4):
		check(buttons[index].get_parent() == panel and buttons[index].get_rect() == BUTTONS[index],"%s : bouton %d à sa place (%s)" % [key,index+1,buttons[index].get_rect()])
	check(note_label.position == NOTE_AT and note_label.position.y-s.report_button.get_rect().end.y == 6.0 and note_label.position.x == s.report_button.position.x,"%s : message à gauche, 6 px sous le bouton d'export" % key)
	check(panel.get_global_rect().encloses(note_label.get_global_rect()),"%s : message dans le panneau" % key)
	check(note_label.size == Vector2(240,18) and note_label.mouse_filter == Control.MOUSE_FILTER_STOP,"%s : zone de survol sous le bouton d'export" % key)
	for button in buttons:
		check(not note_label.get_global_rect().intersects(button.get_global_rect()),"%s : message hors des boutons" % key)

## Aucun contenu d'onglet visible ne touche le message.
func verify_tab_clear(s: Node, key: String) -> void:
	var zone: Rect2 = s.report_status.get_global_rect()
	var content: Control = [s.summary_wave_content,s.summary_performance_content,s.summary_essential_content,s.summary_loadout_content][s.summary_tab]
	check(content.is_visible_in_tree(),"%s : onglet affiché" % key)
	var stack: Array[Node] = [content];var touched: Array[String] = []
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for child in node.get_children(): stack.append(child)
		if node is Control and node != content and node.is_visible_in_tree() and (node is Label or node is BaseButton or node is TextureRect or node.get_script() != null):
			if node is Label and node.text.is_empty(): continue
			var rect: Rect2 = node.get_global_rect()
			if rect.has_area() and rect.intersects(zone): touched.append("%s %s" % [node.get_class(),rect])
	check(touched.is_empty(),"%s : rien de l'onglet sous le message %s" % [key,touched])
	if s.summary_tab == 1 and not s.performance_legend.is_empty():
		var gap: float = zone.position.y-s.performance_legend[-1].get_global_rect().end.y
		check(gap >= 50.0,"%s : légende des dégâts à sa place, à %s px du message" % [key,gap])

func verify_footer(side: int) -> void:
	var s = scene(side)
	s._prepare_campaign_capture("summary")
	check(s.model.phase == "victory","Faction %d : partie de contrôle remportée" % side)
	if not s.summary_open: s._show_run_summary()
	await process_frame
	var stamp: String = snapshot(s)
	var key: String = "%d_" % side
	remove_tree(TEST_BASE);DirAccess.remove_absolute(BLOCKER)
	# État initial : aucun message.
	for tab in [0,1,2,3]:
		s._set_summary_tab(tab)
		if s.summary_tab != tab: note("onglet %d indisponible" % tab);continue
		await process_frame
		verify_geometry(s,key+"initial_%d" % tab)
		check(s.report_status.text.is_empty() and s.report_status.tooltip_text.is_empty() and s.report_button.text == "Exporter le rapport","%sinitial_%d : aucun message avant l'export" % [key,tab])
	# Export refusé : le dossier des rapports est occupé par un fichier.
	var file := FileAccess.open(BLOCKER,FileAccess.WRITE);file.store_string("Témoin");file.close()
	s.report_base = BLOCKER
	s._export_run_report()
	check(s.report_status.text == FAILED and s.report_status.get_theme_color("font_color") == FAILED_TINT,"%s : « Export impossible » en corail" % key)
	check(s.report_status.tooltip_text.contains("occupé par un fichier"),"%s : détail de l'erreur au survol (%s)" % [key,s.report_status.tooltip_text])
	check(s.report_folder.is_empty() and s.report_button.text == "Exporter le rapport","%s : pas de faux succès, bouton d'export conservé" % key)
	for tab in [0,1,2,3]:
		s._set_summary_tab(tab)
		if s.summary_tab != tab: continue
		await process_frame
		verify_geometry(s,key+"refus_%d" % tab);verify_tab_clear(s,key+"refus_%d" % tab)
		check(s.report_status.is_visible_in_tree() and s.report_status.text == FAILED,"%srefus_%d : message dans le pied commun aux quatre onglets" % [key,tab])
	DirAccess.remove_absolute(BLOCKER)
	# Export réussi : « Rapport enregistré » en vert, chemin au survol, bouton d'ouverture du dossier.
	s.report_base = TEST_BASE
	s._export_run_report()
	check(s.report_status.text == SAVED and s.report_status.get_theme_color("font_color") == SAVED_TINT,"%s : « Rapport enregistré » en vert" % key)
	check(not s.report_folder.is_empty() and s.report_status.tooltip_text == s.report_folder and s.report_folder.begins_with(ProjectSettings.globalize_path(TEST_BASE)),"%s : chemin du dossier au survol" % key)
	check(s.report_button.text == "Ouvrir le dossier du rapport" and s.report_button.tooltip_text.contains("rapport.md et rapport.json"),"%s : bouton « Ouvrir le dossier du rapport » conservé" % key)
	for name in ["rapport.md","rapport.json"]: check(FileAccess.file_exists(s.report_folder.path_join(name)),"%s : %s écrit" % [key,name])
	var saved = JSON.parse_string(FileAccess.get_file_as_string(s.report_folder.path_join("rapport.json")))
	check(JSON.stringify(saved) == JSON.stringify(JSON.parse_string(JSON.stringify(Report.build(s.model)))),"%s : rapport enregistré identique au rapport en mémoire" % key)
	for tab in [0,1,2,3]:
		s._set_summary_tab(tab)
		if s.summary_tab != tab: continue
		await process_frame
		verify_geometry(s,key+"succes_%d" % tab);verify_tab_clear(s,key+"succes_%d" % tab)
	# Ouverture du dossier : rien ne change si elle réussit ; « Ouverture impossible » en corail, chemin au survol, sinon.
	var opened: Array[String] = []
	s.report_opener = func(path: String) -> int: opened.append(path);return OK
	s._export_run_report()
	check(opened == [s.report_folder] and s.report_status.text == SAVED and s.report_status.get_theme_color("font_color") == SAVED_TINT,"%s : ouverture réussie, message inchangé" % key)
	s.report_opener = func(path: String) -> int: opened.append(path);return ERR_CANT_OPEN
	s._export_run_report()
	check(opened.size() == 2 and s.report_status.text == OPEN_FAILED and s.report_status.get_theme_color("font_color") == FAILED_TINT,"%s : « Ouverture impossible » en corail" % key)
	check(s.report_status.tooltip_text == s.report_folder and s.report_button.text == "Ouvrir le dossier du rapport","%s : chemin du dossier au survol, bouton conservé" % key)
	verify_geometry(s,key+"ouverture")
	check(snapshot(s) == stamp,"%s : partie et rapport inchangés par l'export" % key)
	# Nouvel essai : le message disparaît.
	s._close_run_summary();s._reset()
	check(s.report_status.text.is_empty() and s.report_status.tooltip_text.is_empty() and s.report_folder.is_empty() and s.report_button.text == "Exporter le rapport","%s : nouvel essai sans message" % key)
	remove_tree(TEST_BASE)
	s.queue_free();await process_frame

## Bilan de défaite : même pied, même message.
func verify_defeat_footer(side: int) -> void:
	var s = scene(side);play(s.model,"defeat")
	s._show_run_summary();s._set_summary_tab(0)
	await process_frame
	verify_geometry(s,"%d_défaite" % side)
	var before: String = snapshot(s)
	remove_tree(TEST_BASE)
	await click(s.report_button)
	check(s.report_status.text == SAVED and s.report_status.get_theme_color("font_color") == SAVED_TINT and not s.report_folder.is_empty(),"Faction %d : export par un clic depuis le bilan de défaite" % side)
	verify_tab_clear(s,"%d_défaite" % side)
	check(snapshot(s) == before,"Faction %d : défaite inchangée par l'export" % side)
	remove_tree(TEST_BASE)
	s.queue_free();await process_frame
