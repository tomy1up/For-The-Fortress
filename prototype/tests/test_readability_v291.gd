extends SceneTree
## Lots 1 à 3 de la revue de lisibilité (v0.291, « Lots 1, 2 et 3 » du porteur) : pertes exactes au bilan, textes qui ne se touchent plus, textes de développement et doublons retirés,
## numéros d'emplacement montrés seulement après une touche 1 à 6. Le combat n'est pas modifié.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const Report = preload("res://scripts/run_report.gd")
const Replay = preload("res://tests/report_replay.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const FORBIDDEN: Array[String] = ["essai","prototype","échantillon","provisoire","simulé","roguelite","lecture sans pause","à venir","à confirmer","nom de travail","visuels temporaires","pointillés"]
var checks: int = 0
var failures: int = 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func _initialize() -> void: call_deferred("run")

func run() -> void:
	verify_losses()
	for faction in range(2): verify_summary(faction)
	for faction in range(2): verify_bonus_texts(faction)
	for c in [[1,0,-1,false],[28,1,-1,false],[134,0,-1,false],[78,1,-1,false],[173,1,20,false],[1,0,22,false],[101,0,22,true],[101,1,20,true]]: verify_mission(c[0],c[1],c[2],c[3])
	await verify_notices()
	for faction in range(2): verify_menus(faction)
	for faction in range(2): verify_slot_numbers(faction)
	verify_rules()
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- lecture de l'écran
func gather(node: Node, shown: Array, hidden: bool = false) -> void:
	if node is Control and not node.visible and not hidden: return
	if node is Label or node is BaseButton: shown.append(node)
	for child in node.get_children(): gather(child,shown,hidden)

func texts(node: Node) -> Array[String]:
	var nodes: Array = [];gather(node,nodes)
	var result: Array[String] = []
	for item in nodes: if not str(item.get("text")).strip_edges().is_empty(): result.append(str(item.text))
	return result

func tips(node: Node, result: Array[String]) -> void:
	if node is Control and not str(node.tooltip_text).is_empty(): result.append(str(node.tooltip_text))
	for child in node.get_children(): tips(child,result)

func words(list: Array[String]) -> int:
	var count: int = 0
	for text in list: count += text.replace("\n"," ").split(" ",false).size()
	return count

func area(label: Label) -> Rect2:
	var rect: Rect2 = label.get_global_rect()
	var font: Font = label.get_theme_font("font");var size: int = label.get_theme_font_size("font_size")
	var width: float = 0.0
	for line in label.text.split("\n"): width = maxf(width,font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)
	if label.autowrap_mode != TextServer.AUTOWRAP_OFF: width = minf(width,rect.size.x)
	var lines: int = label.get_line_count()
	var extent := Vector2(width,lines*label.get_line_height()+(lines-1)*label.get_theme_constant("line_spacing"))
	# Texte aligné à droite ou centré (valeurs des compteurs depuis la v0.295) : sa place réelle dans la zone du libellé.
	var shift := Vector2((rect.size.x-extent.x)*(1.0 if label.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT else 0.5 if label.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER else 0.0),
		(rect.size.y-extent.y)*(1.0 if label.vertical_alignment == VERTICAL_ALIGNMENT_BOTTOM else 0.5 if label.vertical_alignment == VERTICAL_ALIGNMENT_CENTER else 0.0))
	return Rect2(rect.position+shift,extent)

## Aucun texte ne passe sous un bouton ni sur un autre texte du même panneau.
func verify_layout(scene: Node, where: String) -> void:
	var nodes: Array = [];gather(scene,nodes)
	for item in nodes:
		if not item is Label or item.text.strip_edges().is_empty(): continue
		var rect: Rect2 = area(item)
		for other in nodes:
			if other == item or other.get_parent() != item.get_parent(): continue
			if other is Label and (other.text.strip_edges().is_empty() or other.get_instance_id() < item.get_instance_id()): continue
			# Échelle de la chronologie (v0.311, maquette fa26ce63) : sa ligne entre dans la zone des jambages du titre de la prévision ; les lettres
			# ne se touchent pas (échelle sous la ligne de base, aucun jambage du titre au-dessus d'elle), contrôlé dans test_forecast_marks_v311.gd.
			if scene.get("forecast_scale") != null and [item,other].has(scene.forecast_title) and [item,other].has(scene.forecast_scale): continue
			var shared: Rect2 = rect.grow(-1.0).intersection(area(other).grow(-1.0)) if other is Label else rect.intersection(other.get_global_rect())
			check(shared.size.x <= 2.0 or shared.size.y <= (2.0 if other is Label else 0.5),"%s : « %s » touche « %s » (%s)" % [where,item.text.replace("\n"," / ").left(40),str(other.text).replace("\n"," / ").left(40),shared.size])

func verify_words(scene: Node, where: String) -> void:
	var all: Array[String] = texts(scene);tips(scene,all)
	var number := RegEx.create_from_string("\\bE[1-6]\\b")
	for text in all:
		var lower: String = text.to_lower()
		for word in FORBIDDEN: check(not lower.contains(word),"%s : texte de développement « %s » dans « %s »" % [where,word,text.replace("\n"," / ").left(120)])
		check(number.search(text) == null,"%s : numéro d'emplacement dans « %s »" % [where,text.replace("\n"," / ").left(120)])

# ---------------------------------------------------------------- lot 1 : pertes exactes
func verify_losses() -> void:
	for faction in range(2):
		for codes in [[],[Model.B_REPAIRS],[Model.B_REPAIRS,Model.B_LASTSTAND],[Model.H_PACT]]:
			var m := Model.new();m.select_faction(faction);m.max_hp = 60;m.fortress_hp = 60;m.rng.seed = 291+faction
			m.bonuses.assign(codes)
			m.gold = 400;m.buy(0,faction*3);m.buy(1,faction*3+1)
			for wave in range(1,11):
				var before: int = m.fortress_hp;var log_size: int = m.event_log.size();var used: bool = m.last_stand_used
				check(m.start(),"Vague %d lancée" % wave)
				m.advance(10000.0)
				var arrived: int = 0
				for event in m.event_log.slice(log_size):
					var parts: PackedStringArray = event.split(" ")
					if parts.size() >= 3 and parts[1] == "arrivee": arrived += int(Model.ENEMY_TYPES[int(m.spawn_schedule[int(parts[2])].type)].fortress_damage)
				var record: Dictionary = m.wave_history[-1]
				var revived: bool = m.last_stand_used and not used # Dernier souffle : la forteresse tombe à 0, se soigne, puis peut perdre encore des PV
				check((Report.wave_losses(record) >= before and Report.wave_losses(record) <= arrived) if revived else Report.wave_losses(record) == mini(before,arrived),"Faction %d, bonus %s, vague %d : PV perdus %d, attendus %d" % [faction,codes,wave,Report.wave_losses(record),mini(before,arrived)])
				check(record.hp_lost == before-m.fortress_hp and record.hp_after == m.fortress_hp,"L'écart de PV de la vague reste relevé tel quel")
				if m.phase == "bonus": m.choose_bonus(_offered(m))
				if m.phase != "finished" or not m.prepare_next_wave(): break
	check(Report.wave_losses({"hp_lost":7}) == 7 and Report.wave_losses({"hp_lost":-1,"damage_taken":1}) == 1 and Report.wave_losses({}) == 0,"Anciens relevés : écart de PV conservé")
	# Plus de PV perdus que la forteresse n'en avait : la perte est ce qu'elle avait.
	var lost := Model.new();lost.select_faction(0);lost.fortress_hp = 3;lost.start();lost.advance(10000.0)
	check(lost.phase == "defeat" and Report.wave_losses(lost.wave_history[0]) == 3,"Défaite : pas plus de PV perdus que la forteresse n'en avait")
	# Rapports : le champ se rejoue, et un rapport d'avant la v0.291 aussi.
	var m := Model.new();m.select_faction(0);m.rng.seed = 291;m.buy(0,0);m.buy(1,1);m.start();m.advance(10000.0);m.prepare_next_wave();m.start();m.advance(10000.0)
	while m.phase in ["finished","bonus"]:
		if m.phase == "bonus": m.choose_bonus(_offered(m))
		m.prepare_next_wave();m.start();m.advance(10000.0)
	var report: Dictionary = JSON.parse_string(JSON.stringify(Report.build(m)))
	var replay: Dictionary = Replay.verify(report)
	check(replay.ok and report.waves[0].has("damage_taken"),"Rapport rejouable avec les PV perdus : %s" % str(replay.get("error","")))
	for wave in report.waves: wave.erase("damage_taken")
	report.game_version = "0.290";replay = Replay.verify(report)
	check(replay.ok,"Rapport v0.290 toujours rejouable : %s" % str(replay.get("error","")))

func _offered(m: RefCounted) -> int:
	for code in m.bonus_offer: if int(code) not in [8,Model.B_FORTRESS,Model.B_GAMBLE,Model.B_BASTION,Model.B_GATE,Model.B_LASTSTAND,Model.B_REPAIRS,Model.H_WALL,Model.H_PACT]: return int(code)
	return int(m.bonus_offer[0])

## Bilan d'une partie soignée : aucune perte négative, total juste, PV rendus en infobulle, rapport écrit.
func verify_summary(faction: int) -> void:
	var scene = Main.new();root.add_child(scene);scene.set_process(false);scene._choose_faction(faction)
	var m = scene.model
	m.bonuses.assign([Model.B_REPAIRS]);m.gold = 2000;m.rng.seed = 291+faction
	for slot in range(4): m.buy(slot,faction*3+slot%3)
	m.fortress_hp = 18
	for wave in range(1,11):
		m.start();m.advance(10000.0)
		if m.phase == "bonus": m.choose_bonus(_offered(m))
		if not m.prepare_next_wave(): break
	var healed: bool = m.wave_history.any(func(record: Dictionary) -> bool: return int(record.hp_lost) < 0)
	check(healed,"Faction %d : au moins une vague finit avec plus de PV qu'au départ" % faction)
	scene._update_interface();scene._show_run_summary();scene._set_summary_tab(0)
	var total: int = 0
	for record in m.wave_history:
		total += Report.wave_losses(record)
		var cell: String = scene.summary_cells[record.wave-1][3].text
		check(cell == str(Report.wave_losses(record)) and not cell.begins_with("-"),"Faction %d, vague %d : PV perdus affichés (%s)" % [faction,record.wave,cell])
		var back: int = int(record.hp_after)-int(record.hp_before)+Report.wave_losses(record)
		check(scene.summary_rows[record.wave-1].tooltip_text.contains("PV rendus à la forteresse : +%d" % back) == (back > 0),"Faction %d, vague %d : PV rendus en infobulle" % [faction,record.wave])
	check(scene.summary_totals.text.contains("%d PV perdus au combat" % total),"Faction %d : total des PV perdus (%s)" % [faction,scene.summary_totals.text])
	check(scene.summary_loss_note.text.contains("%d PV perdus" % total) if total > 0 else scene.summary_loss_note.text.contains("Aucun PV perdu"),"Faction %d : bilan essentiel (%s)" % [faction,scene.summary_loss_note.text])
	var markdown: String = Report.markdown(Report.build(m))
	for record in m.wave_history: check(markdown.contains("| %d | %d | %d | %d | %d |" % [record.wave,record.killed,record.escaped,Report.wave_losses(record),record.income]),"Faction %d : PV perdus du rapport, vague %d" % [faction,record.wave])
	scene.free()

# ---------------------------------------------------------------- lot 1 : bonus
func verify_bonus_texts(faction: int) -> void:
	var scene = Main.new();root.add_child(scene);scene.set_process(false);scene._choose_faction(faction)
	scene.model.gold = 5000
	for slot in range(3): scene.model.buy(slot,faction*3+slot)
	scene.model.wave = 4;scene.model.phase = "bonus"
	var codes: Array = range(Model.Campaign.BONUSES.size())
	for start in range(0,codes.size(),3):
		scene.model.bonus_offer.assign(codes.slice(start,start+3))
		scene.bonus_impact_keys.fill("");scene._update_interface()
		for index in range(scene.model.bonus_offer.size()):
			var code: int = scene.model.bonus_offer[index]
			for label in [scene.bonus_effects[index],scene.bonus_scopes[index],scene.bonus_notes[index],scene.bonus_descriptions[index],scene.bonus_impacts[index]]:
				check(not label.text.contains(" %"),"Bonus %d : espace insécable avant « %% » (%s)" % [code,label.text.left(60)])
			check(scene.bonus_effects[index].get_line_count()*scene.bonus_effects[index].get_line_height() <= 78,"Bonus %d : l'effet tient dans sa zone" % code)
			scene._open_bonus_details(index)
			check(scene.bonus_subtitle.text.is_empty(),"Bonus %d : pas de sous-titre dans le détail" % code)
			var description: Label = scene.bonus_descriptions[index]
			check(description.position.y >= scene.bonus_title.position.y+40.0 and description.position.y+description.get_line_count()*description.get_line_height() <= scene.bonus_impact_titles[index].position.y,"Bonus %d : la description ne touche ni le titre ni l'aperçu" % code)
			var number := RegEx.create_from_string("\\bE[1-6]\\b")
			check(number.search(scene.bonus_impacts[index].text) == null,"Bonus %d : aperçu sans numéro d'emplacement" % code)
			scene._close_bonus_details()
	check(scene.bonus_subtitle.text.begins_with("Vague 4 terminée"),"Le choix garde son sous-titre")
	scene.free()

# ---------------------------------------------------------------- lots 1, 2 et 3 : écran de mission
func game(number: int, faction: int, aux: int, heroic: bool) -> Node:
	var d: Dictionary = Catalogue.definition(number);var s = Main.new()
	s.model = Model.new(true,Model.Maps.for_id(str(d.map_id)));s.mission_definition = {}
	s.model.configure_wave_set(d.get("wave_set_id",""));s.model.configure_combat_affix(d.get("combat_affix",{}))
	if heroic:
		s.model.configure_difficulty(1);s.model.configure_heroic_unit(true)
		s.model.configure_recalled_affix(Catalogue.recalled_affix(number,1));s.model.configure_recalled_attackers(Catalogue.recalled_attackers(number,1))
	root.add_child(s);s.set_process(false);s._choose_faction(faction)
	if aux >= 0: s.model.change_auxiliary(aux)
	s.model.gold = 5000;s.model.max_hp = 90;s.model.fortress_hp = 90;s.model.rng.seed = number*2+faction
	return s

func mentions(scene: Node, pattern: String) -> Array[String]:
	var regex := RegEx.create_from_string(pattern)
	return texts(scene).filter(func(text: String) -> bool: return regex.search(text) != null)

func verify_mission(number: int, faction: int, aux: int, heroic: bool) -> void:
	var s = game(number,faction,aux,heroic)
	var tag: String = "Mission %d, faction %d%s" % [number,faction,", Héroïque" if heroic else ""]
	s._update_interface()
	var wave := "(?i)\\bvagues? \\d"
	# Préparation de la première vague.
	check(mentions(s,wave).size() == 2,"%s, préparation : la vague dans l'en-tête et sur le bouton (%s)" % [tag,mentions(s,wave)])
	check(mentions(s,"\\d+ ennemis").size() == 1 and s.forecast_title.text.contains("ennemis"),"%s, préparation : l'effectif dans la prévision seulement (%s)" % [tag,mentions(s,"\\d+ ennemis")])
	check(s.guidance_label.text.begins_with("Installez votre défense") and s.forecast_note.visible,"%s : consigne et aide de la première vague" % tag)
	check(s.tally_label.text.is_empty() and s.tally_label.tooltip_text.is_empty() and s.status_label.text.is_empty() and not s.loadout_label.visible,"%s : rien à compter, rien à dire sans talent" % tag)
	check(s.hint_label.text.is_empty() and s.details_label.text.contains("touches 1 à 6"),"%s : une seule aide de sélection" % tag)
	check(s.version_label.text == "v"+str(ProjectSettings.get_setting("application/config/version")),"%s : version seule" % tag)
	verify_layout(s,tag+", départ")
	for slot in range(6):
		s._select_slot(slot)
		check(s.title_label.text == "EMPLACEMENT LIBRE",tag+" : emplacement libre sans numéro")
		for offer in range(s.model.available_types().size()):
			s.hovered_purchase = offer;s._update_interface()
			check(s.title_label.text.begins_with("APERÇU AVANT ACHAT · ") and not s.hint_label.text.contains("Aperçu") and not s.hint_label.text.contains("Route bleue"),"%s : aperçu d'achat sans légende (%s)" % [tag,s.hint_label.text])
			if slot == 0: verify_layout(s,tag+", aperçu")
		s.hovered_purchase = -1;s._update_interface()
		if slot == 0: verify_layout(s,tag+", emplacement libre");verify_words(s,tag+", emplacement libre")
		s.model.buy(slot,s.model.available_types()[slot%s.model.available_types().size()]);s._update_interface()
		check(s.title_label.text == "%s · NIVEAU 1" % str(Model.ROSTER[s.model.defenders[slot].type].name).to_upper(),"%s : fiche sans numéro (%s)" % [tag,s.title_label.text])
		s.hovered_upgrade = true;s._update_interface()
		check(s.title_label.text.begins_with("APERÇU NIVEAU 2 · ") and s.hint_label.text.is_empty(),"%s : aperçu d'amélioration sans doublon (%s)" % [tag,s.hint_label.text])
		s.hovered_upgrade = false;s._update_interface()
		if slot == 0: verify_layout(s,tag+", défenseur");s._toggle_inspection_numbers();verify_layout(s,tag+", chiffres du défenseur");s._toggle_inspection_numbers()
		if slot == 2: check(not s.hint_label.text.contains("reliés") and not s.hint_label.text.contains("carte"),"%s : synergies sans légende (%s)" % [tag,s.hint_label.text])
	# Combat de la première vague.
	s._start()
	check(s.wave_notice_title.text == "VAGUE 1 / 10" and s.wave_notice_detail.text.is_empty() and s.wave_notice.size.y == 42.0 and s.wave_notice_frame.get_rect().end.y <= 42.0,"%s : annonce au titre seul, bandeau bas" % tag)
	s.wave_notice_remaining = 0.0;s.model.advance(6.0);s._update_interface()
	check(mentions(s,wave).size() == 1 and s.start_button.text == "Combat en cours","%s, combat : la vague dans l'en-tête seulement (%s)" % [tag,mentions(s,wave)])
	check(s._combat_tally_text().begins_with("Ennemis restants : ") and s.counter_captions[2].text == "Ennemis restants" and s.tally_label.text.is_valid_int(),"%s, combat : une seule ligne (%s)" % [tag,s.tally_label.text])
	check(s.guidance_label.text.begins_with("Vos unités attaquent seules") and s.enemy_prompt.visible,"%s : aides du premier combat" % tag)
	verify_layout(s,tag+", combat");verify_words(s,tag+", combat")
	s._toggle_combat_numbers()
	check(s._combat_tally_text().begins_with("Ennemis restants : ") and s.numbers_label.text.begins_with("Apparus : ") and s.numbers_label.text.contains("Passés par entrée : ") == (s.model.routes.size() >= 2),"%s : chiffres détaillés (%s)" % [tag,s.numbers_label.text])
	check(s.numbers_label.get_line_count()*s.numbers_label.get_line_height() <= s.numbers_label.size.y and s.combat_numbers_button.position.y+s.combat_numbers_button.size.y <= s.numbers_label.position.y and s.numbers_label.position.y+s.numbers_label.size.y <= s.time_label.position.y,"%s : chiffres sous leur bouton" % tag)
	verify_layout(s,tag+", chiffres du combat")
	s._toggle_combat_numbers()
	check(s.numbers_label.text.is_empty(),"%s : chiffres refermés" % tag)
	# Entre deux vagues.
	s.model.advance(10000.0);s._process(1.0)
	check(s.model.phase == "finished" and s.countdown_remaining > 5.0,tag+" : entre deux vagues")
	var seconds: String = "\\b%d ?s\\b" % ceili(s.countdown_remaining)
	check(mentions(s,wave).size() == 2 and mentions(s,seconds) == [s.start_button.text],"%s, entre deux vagues : vague et temps à leur seule place (%s, %s)" % [tag,mentions(s,wave),mentions(s,seconds)])
	check(s.guidance_label.text.is_empty() and s.status_label.text.is_empty() and s.hint_label.text != "Achats, améliorations et ventes autorisés avant la vague suivante.","%s : plus de consigne" % tag)
	check(s._combat_tally_text().begins_with("Éliminés : ") and s.tally_label.text.contains(" / ") and not s.forecast_note.visible,"%s : résultat de la vague, plus d'aide" % tag)
	verify_layout(s,tag+", entre deux vagues");verify_words(s,tag+", entre deux vagues")
	print("MOTS %s : %d" % [tag,words(texts(s))])
	s.countdown_remaining = 4.0;s._update_interface()
	check(s.wave_notice.visible and s.wave_notice_title.text == "VAGUE 2 / 10" and s.countdown_badge.get_child(0).text == "4 s" and s.wave_notice_detail.text.is_empty(),"%s : avertissement au titre seul" % tag)
	for label in s.map_view.entry_label_layouts(): check(not s.wave_notice.get_global_rect().intersects(label.area),"%s : l'avertissement ne recouvre pas %s" % [tag,str(label.number)])
	s._start();s.wave_notice_remaining = 0.0;s.model.advance(6.0);s._update_interface()
	check(s.model.wave == 2 and s.guidance_label.text.is_empty() and not s.enemy_prompt.visible and s.hint_label.text != "Les tirs sont automatiques. Vous pouvez inspecter les unités et changer la vitesse.","%s : aucune consigne à la deuxième vague" % tag)
	s._select_slot(-1) # sans effet
	# Fin de partie : résultat, bilan, aucun numéro.
	for step in range(12):
		s.model.advance(10000.0)
		if s.model.phase == "bonus":
			s._update_interface()
			if step < 4: verify_words(s,tag+", bonus")
			s.model.choose_bonus(s.model.bonus_offer[0])
		if not s.model.prepare_next_wave(): break
		s.model.start()
	s._update_interface()
	check(s.model.phase in ["victory","defeat"] and not s.status_label.text.is_empty() and s.guidance_label.text.is_empty() and s.reset_button.text == "Rejouer","%s : résultat affiché (%s)" % [tag,s.status_label.text])
	verify_layout(s,tag+", fin");verify_words(s,tag+", fin")
	s._show_run_summary()
	for tab in range(3):
		s._set_summary_tab(tab)
		verify_layout(s,"%s, bilan %d" % [tag,tab]);verify_words(s,"%s, bilan %d" % [tag,tab])
	s.free()

## Annonces sur une seule ligne, au-dessus des étiquettes d'entrée des 200 cartes.
func verify_notices() -> void:
	for number in range(1,201):
		# Une image toutes les 20 scènes : sans elle, les appels différés des 200 scènes libérées remplissent la file de messages de Godot (32 Mo),
		# qui déborde depuis que l'écran des rencontres et l'encart héroïque ont plus de contrôles (v0.299). En jeu, les images passent.
		if number%20 == 0: await process_frame
		var faction: int = number%2
		var s = Main.new();s.model = Model.new(true,Model.Maps.for_id(str(Catalogue.definition(number).map_id)));s.mission_definition = {}
		root.add_child(s);s.set_process(false);s._choose_faction(faction)
		var boss: String = "Boss : "+str(Model.Enemies.for_profile(7,faction).name)
		for finale in [false,true]:
			s._set_notice_text("VAGUE FINALE" if finale else "VAGUE 2 DANS 5 S",finale)
			check(s.wave_notice_detail.text == (boss if finale else ""),"Mission %d : le boss n'est nommé qu'à la dernière vague" % number)
			check(not finale or s.wave_notice_detail.get_theme_font("font").get_string_size(boss,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x <= s.wave_notice_detail.size.x,"Mission %d : le nom du boss tient" % number)
		for label in s.map_view.entry_label_layouts(): check(not s.wave_notice.get_global_rect().intersects(label.area),"Mission %d : l'annonce ne recouvre pas %s" % [number,str(label.number)])
		s.free()

# ---------------------------------------------------------------- lot 2 : menus
func verify_menus(faction: int) -> void:
	var scene = Main.new();root.add_child(scene);scene.set_process(false);scene.meta_profile = Profile.new("")
	verify_words(scene,"Accueil")
	for done in [0,120]:
		for number in range(1,done+1):
			var id: int = scene.meta_profile.begin_mission(faction,Catalogue.id_for(number),Catalogue.reward_po_for(number,0),10,0)
			scene.meta_profile.credit_mission(id,faction,10,true)
		scene._open_campaign(faction,1)
		var menu = scene.campaign_menu
		for difficulty in range(2):
			menu._difficulty(difficulty)
			for chapter in range(1,Catalogue.CHAPTER_COUNT+1):
				menu._chapter(chapter)
				for index in range(10):
					menu._select(index)
					var all: Array[String] = [menu.mission_detail.text,menu.mission_detail.tooltip_text,menu.rewards.text,menu.infinite_label.text,menu.infinite_label.tooltip_text,menu.nodes[index].tooltip_text]
					for text in all:
						var lower: String = text.to_lower()
						for word in FORBIDDEN: check(not lower.contains(word),"Campagne %d.%d.%d : « %s » dans « %s »" % [difficulty,chapter,index,word,text.left(100)])
					var recall_shown: bool = menu.infinite_label.visible or menu.recall_rows.any(func(row): return row.visible) # lignes illustrées depuis v0.299
					check(recall_shown == (difficulty == 1) and menu.infinite_title.visible == (difficulty == 1),"Campagne %d : le bloc ne paraît que pour les rappels de l'Héroïque" % difficulty)
			verify_words(menu,"Campagne, difficulté %d" % difficulty)
		check(menu.footer.text.is_empty() and not menu.progress_label.text.contains("échantillon"),"Campagne : pied de page vide, progression seule (%s)" % menu.progress_label.text)
		menu._difficulty(1)
		if not menu.heroic_button.disabled: menu._heroic_detail();verify_words(menu.overview,"Détail héroïque");menu.overview.close()
		menu._difficulty(0)
		for chapter in [2,4,6,10,20]:
			menu._chapter(chapter);menu._select(0);menu._scout();verify_words(menu.scout,"Ennemis du chapitre %d" % chapter);menu.scout.close()
		scene._open_shop(faction)
		var shop = scene.shop_menu
		for page in range(ceili(Shop.for_faction(faction).size()/2.0)):
			verify_words(shop,"Boutique, page %d" % page)
			for index in range(shop.cards.size()):
				# v0.302 : « PO insuffisantes » peut s'afficher (maquette de Codex d44c12ec), le prix reste sur le bouton.
				check(not shop.status_labels[index].text.contains("%d PO" % shop.cards[index].po) and not shop.status_labels[index].text.contains("Choisie"),"Boutique : prix et choix sur les boutons seulement (%s)" % shop.status_labels[index].text)
			shop._turn_page(1)
		scene.meta_profile.data.banks[faction].resource = 90000
		var card: Dictionary = Shop.for_faction(faction)[0]
		scene.meta_profile.buy_shop_unit(faction,card.id);scene.meta_profile.select_shop_unit(faction,card.id)
		shop.page = 0;shop.refresh()
		if scene.meta_profile.data.banks[faction].shop_owned.has(card.id): check(shop.status_labels[0].text.begins_with("Débloquée définitivement") and shop.select_buttons[0].text == "Option choisie","Boutique : possession sur la carte, choix sur le bouton")
		shop.close();menu.close()
	scene._open_meta(faction);verify_words(scene.meta_menu,"Talents");scene.meta_menu.close()
	scene.free()

# ---------------------------------------------------------------- lot 3 : numéros des emplacements
func key(scene: Node, code: int) -> void:
	var event := InputEventKey.new();event.keycode = code;event.physical_keycode = code;event.pressed = true
	scene._unhandled_key_input(event)

func verify_slot_numbers(faction: int) -> void:
	var scene = Main.new();root.add_child(scene);scene.set_process(false)
	key(scene,KEY_1);check(scene.map_view.slot_numbers_remaining == 0.0,"Aucun numéro derrière le choix de faction")
	scene._choose_faction(faction)
	check(scene.map_view.slot_numbers_remaining == 0.0,"Aucun numéro au départ")
	scene._select_slot(3);check(scene.map_view.slot_numbers_remaining == 0.0,"Aucun numéro pour qui joue à la souris")
	for slot in range(6):
		for code in [KEY_1+slot,KEY_KP_1+slot]:
			scene.map_view.slot_numbers_remaining = 0.0
			key(scene,code)
			check(scene.selected == slot and scene.map_view.slot_numbers_remaining == scene.map_view.SLOT_NUMBER_SECONDS,"Touche %d : les numéros paraissent" % (slot+1))
	scene.map_view._process(1.0);check(is_equal_approx(scene.map_view.slot_numbers_remaining,scene.map_view.SLOT_NUMBER_SECONDS-1.0),"Les numéros s'effacent avec le temps")
	scene.map_view._process(60.0);check(scene.map_view.slot_numbers_remaining == 0.0,"Les numéros disparaissent")
	scene._show_bonuses();key(scene,KEY_2);check(scene.map_view.slot_numbers_remaining == 0.0,"Aucun numéro derrière le récapitulatif");scene._close_bonuses()
	key(scene,KEY_7);check(scene.map_view.slot_numbers_remaining == 0.0,"Une autre touche n'affiche rien")
	key(scene,KEY_2);scene.model.phase = "defeat";scene._update_interface();scene._reset()
	check(scene.map_view.slot_numbers_remaining == 0.0,"Nouvelle partie sans numéro")
	scene.free()
	var source: String = FileAccess.get_file_as_string("res://scripts/valley_view.gd")
	var start: int = source.find("func _draw() -> void:")
	var body: String = source.substr(start,source.find("\nfunc ",start+10)-start)
	check(body.find("_draw_slot_numbers()") > body.find("for item in _stage: item.draw.call()"),"Numéros dessinés au-dessus des unités")

# ---------------------------------------------------------------- règles et catalogues
func verify_rules() -> void:
	var sources: Array[String] = []
	for set_id in Model.Attackers.RULES: sources.append(str(Model.Attackers.RULES[set_id]))
	for number in range(1,201):
		var definition: Dictionary = Catalogue.definition(number)
		if not definition.has("combat_affix"): continue
		var m := Model.new(true,Model.Maps.for_id(str(definition.map_id)));m.configure_combat_affix(definition.combat_affix)
		sources.append(m.affix_tooltip());sources.append(m.affix_description())
		check(not m.affix_tooltip().is_empty(),"Mission %d : règle de l'affixe conservée" % number)
	for faction in range(2):
		for card in Shop.for_faction(faction)+Shop.RETIRED+Shop.HEROIC_UNITS: sources.append("%s %s %s" % [card.name,card.role,card.tradeoff])
	for text in sources:
		for word in FORBIDDEN: check(not text.to_lower().contains(word),"Règle : « %s » dans « %s »" % [word,text.left(100)])
		check(not text.ends_with(" ") and not text.contains("  "),"Règle sans espace en trop : « %s »" % text.right(40))
	check(not FileAccess.get_file_as_string("res://scripts/meta_talents_expanded.gd").contains("Plafond provisoire"),"Talents : plafond annoncé sans mention de développement")
