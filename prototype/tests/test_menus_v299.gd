extends SceneTree
## Menus de campagne, partie mission et Héroïque (v0.299, lot 4 de la revue de lisibilité, branchement demandé par le porteur : « Oui, lot 4 »).
## Maquettes de Codex acceptées pour le prototype par le porteur : cartes des rencontres (6e517f3b), rappels héroïques illustrés (836e4f72),
## pictogrammes de la fiche héroïque (d2fee275), nouveautés et récompense de l'encart héroïque (1e83bd84).
## Deux erreurs corrigées : l'écran des rencontres cachait le 10e type d'ennemi (neuf fiches seulement), et les Vents contraires rappelés
## étaient annoncés « décalés de 6 s » alors qu'ils s'appliquent dès la préparation. Rendu seulement : aucune règle ni valeur de jeu ne change.
const Scout = preload("res://scripts/mission_scout.gd")
const Screen = preload("res://scripts/campaign_screen.gd")
const Overview = preload("res://scripts/heroic_overview.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Campaign = preload("res://scripts/campaign_data.gd")
const Champions = preload("res://scripts/champions.gd")
const Recalls = preload("res://scripts/heroic_recalls.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
const Portraits = preload("res://scripts/portraits.gd")
const BonusIcons = preload("res://scripts/bonus_icons.gd")
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const Report = preload("res://scripts/run_report.gd")

## Réglages écrits dans les maquettes de Codex (et non relus dans le jeu, pour qu'une constante modifiée par erreur soit vue).
const CARD := Vector2(356,140)
const CARD_STEP := Vector2(384,152)
const LIST := Rect2(24,106,1140,450)
const LIST_WIDTH := 1124.0
const STATS := Rect2(110,55,242,71)
const STAT_ICONS: Array = [["HealthIcon","pv_16",Vector2(0,5)],["FortressIcon","forteresse_16",Vector2(118,5)]]
const STAT_LABELS: Array = [["Health",Rect2(21,0,95,26),15,"e9dec5"],["Threat",Rect2(139,0,103,26),15,"e9dec5"],["Waves",Rect2(76,42,166,23),13,"b6c8bc"],["Quantity/Amount",Rect2(0,0,66,23),14,"ead29b"]]
const QUANTITY := Rect2(0,42,66,23)
const RULE := Rect2(0,33,242,1)
const RULE_COLOR := Color("41604b")
const RECALL_AREA := Rect2(870,632,358,50)
const RECALL_ROW := Vector2(358,24)
const RECALL_STEP := 26.0
const RECALL_FILLS: Array[Color] = [Color("152f2c"),Color("252c22")]
const RECALL_EDGES: Array[Color] = [Color("35554c"),Color("615039")]
const RECALL_TIMINGS: Array[Color] = [Color("b4d2cb"),Color("eacb8a")]
const RECALL_PICTURE := Rect2(5,1,24,22)
const RECALL_TITLE := Rect2(37,0,180,24)
const RECALL_TIMING := Rect2(221,0,129,24)
const RECALL_TITLE_COLOR := Color("e4dbc2")
const RECALL_FONT := 13
const SHEET_ICONS_X := 586.0
const SHEET_STEP := 30.0
const SHEET_BADGE := Vector2(12,11)
const SHEET_TEXT_X := 657.0
const SHEET_WIDTH := 499.0
const SHEET_FRESH_WIDTH := 412.0
const SHEET_NEW := Rect2(1072,1,84,17)
const SHEET_NEW_COLOR := Color("f4d293")
const NEWS_X := 628.0
const NEWS_WIDTH := 176.0
const NEWS_FILL := Color("242c22")
const NEWS_HEADING := Rect2(8,4,162,20)
const NEWS_HEADING_COLOR := Color("fad28f")
const NEWS_ROW := Rect2(5,28,166,25)
const NEWS_GAP := 3.0
const NEWS_ROW_FILL := Color("1d3127")
const NEWS_PICTURE := Rect2(4,3,19,19)
const NEWS_TEXT_COLOR := Color("e5dec7")
const REWARD := Vector2(176,69)
const REWARD_FILL := Color("202f26")
const REWARD_EDGES: Array[Color] = [Color("485340"),Color("74613d")] # en cours, débloquée
const REWARD_PORTRAIT := Rect2(5,7,42,55)
const REWARD_LABELS: Array = [["Caption",Rect2(51,5,120,18),12,"c5d0bd"],["Name",Rect2(51,24,120,20),12,"f4dbab"],["Progress",Rect2(51,44,120,16),11,""]]
const REWARD_PROGRESS: Array[Color] = [Color("c3cdbf"),Color("d1e4b7")]
const REWARD_TRACK := Rect2(51,61,115,3)
const REWARD_TRACK_COLOR := Color("101c16")
const REWARD_FILL_COLOR := Color("d4b775")
const BUTTON_GAP := 8.0
const BOX_FOOT := 12.0
const BOX_LIMIT := 680.0
## Vues de plus de neuf types relevées par Codex sur les 8 800 vues (`dist/rencontres-v0294/mesures.json`, copie de travail de Codex) :
## toutes en Héroïque, sur « Toute la mission », avec dix types. Missions par faction.
## Horde 136 ajoutée le 27 décembre 2026 : ses renforts en sangliers portent la mission à dix types (`design/Missions_faciles_Horde.md`), écran regardé.
## Horde 134 ajoutée le 28 décembre 2026, pour la même raison (`design/Arbres_Horde_fin_campagne_v0347.md`), écran regardé.
const CODEX_VIEWS := 8800
const CODEX_DENSE: Dictionary = {
	0:[33,39,71,73,75,77,79,111,112,113,114,115,116,117,118,119,120,132,151,152,153,154,155,156,157,158,159,160,171,172,173,174,175,176,177,178,179,180,191,192,193,194,195,196,197,198,199,200],
	1:[71,73,75,77,79,111,112,113,114,115,116,117,118,119,120,131,134,136,151,152,153,154,155,156,157,158,159,160,171,172,173,174,175,176,177,178,179,180,191,192,193,194,195,196,197,198,199,200]}
const CODEX_MAX_TYPES := 10
## Rappels attendus sur les 400 missions héroïques (deux factions) : chapitres 3 à 10, un rappel ; 11 à 20, deux.
const RECALL_ROWS_TOTAL := 560
## Repères « Nouveau » sur les 40 fiches de chapitre (deux factions) : un par bonus débloqué dans son chapitre.
const FRESH_TOTAL := 30
var checks: int = 0
var failures: int = 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func _initialize() -> void: call_deferred("run")

func run() -> void:
	await verify_encounters()
	await verify_scrolling()
	await verify_recalls()
	verify_headwinds()
	verify_sheet()
	verify_box()
	verify_export_lists()
	print("MENUS_V299_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func style(control: Control) -> StyleBoxFlat:
	return control.get_theme_stylebox("panel") as StyleBoxFlat

func fits(label: Label) -> bool:
	return label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x <= label.size.x+0.1

func wins(profile: RefCounted, faction: int, difficulty: int, count: int) -> void:
	for number in range(1,count+1):
		var id: int = profile.begin_mission(faction,Catalogue.id_for(number,difficulty),Catalogue.reward_po_for(number,difficulty),10,Catalogue.reward_xp_for(number,difficulty))
		profile.credit_mission(id,faction,10,true)

# ---------------------------------------------------------------- rencontres (6e517f3b)
## Toutes les fiches de toutes les vues : 200 missions, deux factions, Normal et Héroïque, chaque filtre de vague.
func verify_encounters() -> void:
	var scout = Scout.new();root.add_child(scout)
	check(scout.scroll.get_rect() == LIST and scout.scroll.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED and scout.grid.mouse_filter == Control.MOUSE_FILTER_IGNORE,"Rencontres : liste défilante à sa place, sans défilement horizontal")
	var views: int = 0
	var most: int = 0
	var dense: Dictionary = {0:[],1:[]}
	var hidden_types: int = 0
	for number in range(1,201):
		if number%15 == 0: await process_frame
		for faction in range(2):
			for difficulty in [Catalogue.NORMAL,Catalogue.HEROIC]:
				var tag: String = "Mission %d, faction %d, difficulté %d" % [number,faction,difficulty]
				check(scout.open(number,faction,difficulty),tag+" : écran ouvert")
				var original: String = JSON.stringify(scout.entries)
				for wave in range(scout.wave_filter.item_count):
					scout._show_wave(wave)
					views += 1
					var shown: Array = scout.entries.filter(func(entry): return wave == 0 or entry.wave_counts.has(wave))
					most = maxi(most,shown.size())
					if shown.size() > 9:
						check(wave == 0 and difficulty == Catalogue.HEROIC,tag+" : plus de neuf types seulement sur toute la mission héroïque")
						dense[faction].append(number)
					var cards: Array = scout.cards.filter(func(card): return card.visible)
					if cards.size() != shown.size(): hidden_types += 1
					check(cards.size() == shown.size(),"%s, filtre %d : une fiche par type (%d sur %d)" % [tag,wave,cards.size(),shown.size()])
					check(scout.grid.custom_minimum_size == Vector2(LIST_WIDTH,maxf(LIST.size.y,ceilf(shown.size()/3.0)*CARD_STEP.y-(CARD_STEP.y-CARD.y))) and scout.scroll.scroll_vertical == 0,"%s, filtre %d : hauteur de la liste, retour en haut" % [tag,wave])
					for index in range(mini(cards.size(),shown.size())):
						verify_card(scout.cards[index],shown[index],index,wave,"%s, filtre %d, fiche %d" % [tag,wave,index])
				check(JSON.stringify(scout.entries) == original,tag+" : les filtres ne changent pas les rencontres")
	check(views == CODEX_VIEWS and most == CODEX_MAX_TYPES and hidden_types == 0,"Rencontres : %d vues, au plus %d types, aucun type caché" % [views,most])
	for faction in range(2): check(dense[faction] == CODEX_DENSE[faction],"Rencontres, faction %d : vues de plus de neuf types identiques au relevé de Codex (%s)" % [faction,str(dense[faction])])
	scout.free()

func verify_card(card: Panel, entry: Dictionary, index: int, wave: int, tag: String) -> void:
	var amount: int = int(entry.total if wave == 0 else entry.wave_counts[wave])
	var health: String = str(maxi(1,roundi(entry.max_hp)))+" PV" # PV entiers, au moins 1 (décision du porteur du 5 décembre 2026)
	check(card.get_rect() == Rect2(Vector2((index%3)*CARD_STEP.x,(index/3)*CARD_STEP.y),CARD) and card.mouse_filter == Control.MOUSE_FILTER_PASS,tag+" : place, taille, molette transmise à la liste")
	var stats: Control = card.get_node("Stats")
	check(stats.get_rect() == STATS and stats.mouse_filter == Control.MOUSE_FILTER_IGNORE,tag+" : bloc des chiffres")
	for item in STAT_ICONS:
		var icon: TextureRect = stats.get_node(item[0])
		check(icon.texture == Portraits.icon(item[1]) and icon.get_rect() == Rect2(item[2],Vector2(16,16)),"%s : pictogramme %s" % [tag,item[1]])
	for item in STAT_LABELS:
		var label: Label = stats.get_node(item[0])
		check(label.size == item[1].size and label.position == item[1].position and label.get_theme_font_size("font_size") == item[2] and label.get_theme_color("font_color") == Color(item[3]) and fits(label),"%s : %s à sa place, dans sa largeur (%s)" % [tag,item[0],label.text])
	check(stats.get_node("Quantity").get_rect() == QUANTITY and stats.get_node("Rule").get_rect() == RULE and stats.get_node("Rule").color == RULE_COLOR,tag+" : effectif et filet")
	var waves: String = ""
	if wave == 0: waves = ("Vague %d" % entry.first_wave) if entry.first_wave == entry.last_wave else ("Vagues %d à %d" % [entry.first_wave,entry.last_wave]) if entry.wave_counts.size() == entry.last_wave-entry.first_wave+1 else ("Entre les vagues %d et %d" % [entry.first_wave,entry.last_wave])
	check(stats.get_node("Health").text == health and stats.get_node("Threat").text == "−%d PV" % entry.fortress_damage and stats.get_node("Quantity/Amount").text == "×%d" % amount and stats.get_node("Waves").text == waves,"%s : chiffres (%s, %s, ×%d, « %s »)" % [tag,health,stats.get_node("Threat").text,amount,stats.get_node("Waves").text])
	var details: Label = card.get_node("Details")
	check(not details.visible and details.text.begins_with(str(amount)+" ") and details.text.contains(health+" chacun") and details.text.contains("−%d PV par passage" % entry.fortress_damage),tag+" : phrase complète gardée, cachée")
	check(card.get_node("Name").text == entry.name and not card.tooltip_text.is_empty(),tag+" : nom et vagues au survol")

## Dix types (mission 197, Horde, Héroïque) : la dernière fiche s'atteint à la molette ; un filtre ramène en haut sans perdre le focus.
func verify_scrolling() -> void:
	var scout = Scout.new();root.add_child(scout)
	check(scout.open(197,1,Catalogue.HEROIC),"Défilement : mission 197 ouverte")
	await process_frame;await process_frame
	var last: Panel = scout.cards.filter(func(card): return card.visible).back()
	check(scout.cards.filter(func(card): return card.visible).size() == 10 and not scout.scroll.get_global_rect().encloses(last.get_global_rect()),"Défilement : dix fiches, la dernière sous le bord")
	# Sans fenêtre, la molette n'atteint pas l'interface : la liste est descendue au plus bas par le code. La molette elle-même est essayée
	# sur les écrans de contrôle rendus (fiches transparentes à la molette, vérifié plus haut sur chaque fiche).
	scout.scroll.scroll_vertical = 10000
	await process_frame
	var bottom: float = ceilf(10/3.0)*CARD_STEP.y-(CARD_STEP.y-CARD.y)-LIST.size.y
	check(is_equal_approx(scout.scroll.scroll_vertical,bottom) and scout.scroll.get_global_rect().encloses(last.get_global_rect()),"Défilement : la liste descend jusqu'à la dernière fiche (%d sur %d px)" % [scout.scroll.scroll_vertical,int(bottom)])
	# Seule « Toute la mission » garde une liste qui défile (plus de neuf types) : la choisir à nouveau doit ramener en haut,
	# sans attendre que la liste raccourcisse d'elle-même.
	scout.wave_filter.grab_focus();scout.wave_filter.select(0);scout.wave_filter.item_selected.emit(0)
	check(scout.scroll.scroll_vertical == 0 and scout.wave_filter.has_focus(),"Défilement : un filtre ramène en haut, le focus reste sur le filtre")
	scout.scroll.scroll_vertical = 10000
	await process_frame
	scout.wave_filter.select(10);scout.wave_filter.item_selected.emit(10)
	await process_frame
	check(scout.scroll.scroll_vertical == 0 and scout.wave_filter.has_focus(),"Défilement : filtre de la vague 10, en haut, focus gardé")
	scout.free()

# ---------------------------------------------------------------- rappels héroïques (836e4f72)
func expected_recalls(number: int, faction: int) -> Array[Dictionary]:
	var recall: Dictionary = Recalls.plan(number)
	var lines: Array[Dictionary] = []
	if int(recall.attacker) > 0:
		var spec: Dictionary = Recalls.ATTACKERS[int(recall.attacker)]
		var waves: String = ", ".join(spec.waves.map(func(wave): return str(wave)))
		lines.append({"picture":Portraits.enemy(int(spec.type),faction),"title":spec.name,"timing":"Vagues "+waves,"kind":0,"hint":"%s · %s\n%d par vague · Vagues %s" % [spec.name,Recalls.BIOME_NAMES[int(recall.attacker)],spec.count,waves]})
	if int(recall.affix) > 0:
		var info: Dictionary = Catalogue.recalled_affix(number,Catalogue.HEROIC)
		var title: String = Catalogue.AFFIX_NAMES[info.id]
		var permanent: bool = info.id == "headwinds"
		var rule: String = "−%d %% de cadence dès la préparation." % (100-int(info.cadence_percent)) if permanent else "Affixe rappelé, décalé de 6 s par rapport au rythme du biome."
		lines.append({"picture":Portraits.affix(info.id),"title":title,"timing":"Permanent" if permanent else "Décalé de 6 s","kind":1,"hint":"%s · %s\n%s" % [title,Recalls.BIOME_NAMES[int(recall.affix)],rule]})
	return lines

func verify_recalls() -> void:
	var profile := Profile.new("")
	for faction in range(2): wins(profile,faction,Catalogue.NORMAL,100)
	var before: String = JSON.stringify(profile.data)
	var menu = Screen.new();root.add_child(menu)
	var drawn: int = 0
	for faction in range(2):
		menu.open(profile,faction,1);menu._difficulty(Catalogue.HEROIC)
		for number in range(1,201):
			menu._chapter((number-1)/10+1);menu._select((number-1)%10)
			var tag: String = "Rappels, faction %d, mission %d" % [faction,number]
			var lines: Array[Dictionary] = expected_recalls(number,faction)
			var rows: Array = menu.recall_rows.filter(func(row): return row.visible)
			check(rows.size() == lines.size() and menu.infinite_title.visible and menu.infinite_label.visible == lines.is_empty(),"%s : %d ligne(s), le texte seulement sans rappel" % [tag,lines.size()])
			check(not lines.is_empty() or menu.infinite_label.text == "Aucun rappel avant le chapitre 3.",tag+" : aucun rappel avant le chapitre 3")
			for index in range(mini(rows.size(),lines.size())):
				var row: Panel = rows[index]
				var line: Dictionary = lines[index]
				var kind: int = int(line.kind)
				drawn += 1
				var title: Label = row.get_node("Title")
				var timing: Label = row.get_node("Timing")
				check(row.get_rect() == Rect2(RECALL_AREA.position+Vector2(0,RECALL_STEP*index),RECALL_ROW) and RECALL_AREA.encloses(row.get_rect()),"%s, ligne %d : place et taille" % [tag,index])
				check(style(row).bg_color == RECALL_FILLS[kind] and style(row).border_color == RECALL_EDGES[kind] and style(row).border_width_left == 1 and style(row).corner_radius_top_left == 4,"%s, ligne %d : teintes" % [tag,index])
				check(row.get_node("Picture").texture == line.picture and line.picture != null and row.get_node("Picture").get_rect() == RECALL_PICTURE,"%s, ligne %d : image" % [tag,index])
				check(title.text == line.title and title.get_rect() == RECALL_TITLE and title.get_theme_color("font_color") == RECALL_TITLE_COLOR and title.get_theme_font_size("font_size") == RECALL_FONT and fits(title),"%s, ligne %d : nom (%s)" % [tag,index,title.text])
				check(timing.text == line.timing and timing.get_rect() == RECALL_TIMING and timing.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT and timing.get_theme_color("font_color") == RECALL_TIMINGS[kind] and timing.get_theme_font_size("font_size") == RECALL_FONT and fits(timing),"%s, ligne %d : moment (%s)" % [tag,index,timing.text])
				check(row.tooltip_text == line.hint and row.mouse_filter == Control.MOUSE_FILTER_STOP,"%s, ligne %d : règle au survol" % [tag,index])
				check(not row.get_global_rect().intersects(menu.talents_button.get_global_rect()),"%s, ligne %d : sous le bouton des talents" % [tag,index])
			if number%40 == 0: await process_frame
	check(drawn == RECALL_ROWS_TOTAL,"Rappels : %d lignes sur les 400 missions héroïques" % drawn)
	check(menu.infinite_title.tooltip_text.ends_with("décalé de 6 s, sauf les Vents contraires, permanents."),"Rappels : règle générale au survol du titre")
	menu._difficulty(Catalogue.NORMAL)
	check(menu.recall_rows.all(func(row): return not row.visible),"Normal : aucune ligne de rappel")
	check(JSON.stringify(profile.data) == before,"Rappels : le profil ne change pas")
	menu.free()

## Vents contraires rappelés (erreur relevée par Codex) : « permanent » sur la fiche, au survol de l'affixe en combat et dans le rapport.
func verify_headwinds() -> void:
	var found: Array[int] = []
	for number in range(1,201):
		if str(Catalogue.recalled_affix(number,Catalogue.HEROIC).get("id","")) == "headwinds": found.append(number)
	check(not found.is_empty(),"Vents contraires : au moins une mission héroïque les rappelle (%s)" % str(found))
	check(Recalls.affix_timing("headwinds") == "Permanent" and Recalls.affix_timing("eruptions") == "Décalé de 6 s","Vents contraires : moment des affixes rappelés")
	for number in found.slice(0,4)+[found.back()]:
		var faction: int = number%2
		check(Screen.recall_lines(number).contains("\nVents contraires (" if int(Recalls.plan(number).attacker) > 0 else "Vents contraires (") and Screen.recall_lines(number).ends_with(") · permanent"),"Mission %d : texte des rappels « permanent » (%s)" % [number,Screen.recall_lines(number)])
		var model := Model.new(true,Model.Maps.for_id(str(Catalogue.definition(number).map_id)))
		model.configure_difficulty(Catalogue.HEROIC)
		check(model.configure_recalled_affix(Catalogue.recalled_affix(number,Catalogue.HEROIC)),"Mission %d : affixe rappelé configuré" % number)
		var scene = Main.new();scene.model = model;scene.mission_definition = {}
		root.add_child(scene);scene.set_process(false);scene._choose_faction(faction)
		scene._update_interface()
		check(scene.affix_label.tooltip_text.contains("Rappel d'un biome déjà traversé, permanent : ") and not scene.affix_label.tooltip_text.contains("décalé"),"Mission %d : infobulle de combat « permanent »" % number)
		check(Report.markdown(Report.build(scene.model)).contains("Rappel de l'Héroïque · Vents contraires, permanent."),"Mission %d : rapport « permanent »" % number)
		scene.free()
	var other: int = -1
	for number in range(1,201):
		var id: String = str(Catalogue.recalled_affix(number,Catalogue.HEROIC).get("id",""))
		if not id.is_empty() and id != "headwinds": other = number;break
	var model := Model.new(true,Model.Maps.for_id(str(Catalogue.definition(other).map_id)))
	model.configure_difficulty(Catalogue.HEROIC);model.configure_recalled_affix(Catalogue.recalled_affix(other,Catalogue.HEROIC))
	var scene = Main.new();scene.model = model;scene.mission_definition = {}
	root.add_child(scene);scene.set_process(false);scene._choose_faction(other%2);scene._update_interface()
	check(scene.affix_label.tooltip_text.contains("Rappel d'un biome déjà traversé, décalé de 6 s : ") and Report.markdown(Report.build(scene.model)).contains(", décalé de 6 s."),"Mission %d : les autres affixes rappelés restent décalés de 6 s" % other)
	scene.free()

# ---------------------------------------------------------------- fiche héroïque (d2fee275)
## Pictogrammes attendus, d'après la maquette : effets puis contreparties au pas de 30 px ; la condition sur le premier effet (le second pour
## Perce-armures, H-10) et seulement sans contrepartie ; la flèche sur chaque contrepartie.
func expected_icons(code: String, faction: int) -> Array:
	var data: Array = BonusIcons.entry(code,faction)
	var result: Array = []
	var target: int = 1 if code == "H-10" else 0
	for j in range(data[0].size()):
		var at := Vector2(SHEET_STEP*j,0)
		result.append([data[0][j]+"_24",Rect2(at,Vector2(24,24))])
		if j == target and not str(data[2]).is_empty() and data[1].is_empty(): result.append(["si_"+data[2]+"_16",Rect2(at+SHEET_BADGE,Vector2(16,16))])
	for j in range(data[1].size()):
		var at := Vector2(SHEET_STEP*(data[0].size()+j),0)
		result.append([data[1][j]+"_24",Rect2(at,Vector2(24,24))])
		result.append(["si_malus_16",Rect2(at+SHEET_BADGE,Vector2(16,16))])
	return result

func verify_sheet() -> void:
	var menu = Overview.new();root.add_child(menu)
	var fresh_total: int = 0
	for faction in range(2):
		for chapter in range(1,21):
			check(menu.open(chapter,faction),"Fiche %d.%d ouverte" % [faction,chapter])
			var codes: Array = Campaign.heroic_bonuses_for(chapter)
			var newest: Array = Overview.new_bonuses(chapter)
			var step: float = minf(42.0,502.0/maxf(1.0,float(codes.size())))
			for i in range(codes.size()):
				var code: int = codes[i]
				var bonus: Dictionary = Campaign.BONUSES[code]
				var tag: String = "Fiche %d.%d, %s" % [faction,chapter,bonus.code]
				var y: float = 150.0+step*i
				var title: Label = menu.rows.get_node("Bonus_%d" % code)
				var effect: Label = menu.rows.get_child(title.get_index()+1)
				var fresh: bool = code in newest
				var icons: Array = menu.rows.get_children().filter(func(node): return node.name.begins_with("Icon_%d_" % code))
				var wanted: Array = expected_icons(str(bonus.code),faction)
				check(icons.size() == wanted.size(),"%s : %d pictogrammes (%d attendus)" % [tag,icons.size(),wanted.size()])
				for k in range(mini(icons.size(),wanted.size())):
					var icon: TextureRect = icons[k]
					check(icon.texture == Portraits.icon(wanted[k][0]) and icon.texture != null and icon.position.is_equal_approx(Vector2(SHEET_ICONS_X,y+3)+wanted[k][1].position) and icon.size.is_equal_approx(wanted[k][1].size) and icon.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : %s à sa place" % [tag,wanted[k][0]])
				check(absf(title.position.y-y-1.0) < 0.01 and absf(effect.position.y-y-16.0) < 0.01,tag+" : lignes de la fiche inchangées")
				check(title.text == bonus.name and title.position.x == SHEET_TEXT_X and title.size.x == (SHEET_FRESH_WIDTH if fresh else SHEET_WIDTH) and fits(title),"%s : nom sans « NOUVEAU », dans sa largeur" % tag)
				check(effect.position.x == SHEET_TEXT_X and effect.get_rect().end.x == SHEET_TEXT_X+SHEET_WIDTH and effect.get_rect().end.y < 654.0,tag+" : effet aligné sur le nom, dans le panneau")
				check(title.tooltip_text == Campaign.bonus_description(code,faction) and effect.tooltip_text == title.tooltip_text and title.mouse_filter == Control.MOUSE_FILTER_PASS,tag+" : description au survol du nom et de l'effet")
				var badge: Label = menu.rows.get_node_or_null("New_%d" % code)
				check((badge != null) == fresh,"%s : repère « Nouveau » seulement dans le chapitre du bonus" % tag)
				if badge != null:
					fresh_total += 1
					check(badge.text == "Nouveau" and badge.position.is_equal_approx(SHEET_NEW.position+Vector2(0,y)) and badge.size.is_equal_approx(SHEET_NEW.size) and badge.get_theme_color("font_color") == SHEET_NEW_COLOR and badge.get_theme_font_size("font_size") == 12 and badge.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT and fits(badge),tag+" : repère « Nouveau »")
					check(not badge.get_rect().intersects(title.get_rect()),tag+" : le repère ne recouvre pas le nom")
			menu.close()
	check(fresh_total == FRESH_TOTAL,"Fiche : %d repères « Nouveau » sur les 40 fiches" % fresh_total)
	menu.free()

# ---------------------------------------------------------------- encart héroïque (1e83bd84)
## Les images de traits sont recréées à chaque appel (case d'une planche) : même planche et même case.
func same_picture(shown: Texture2D, wanted: Texture2D) -> bool:
	if shown is AtlasTexture and wanted is AtlasTexture: return shown.atlas == wanted.atlas and shown.region == wanted.region
	return shown == wanted and shown != null

func expected_news(chapter: int, faction: int) -> Array:
	var rows: Array = []
	for id in Overview.new_traits(chapter): rows.append([Champions.NAMES[id],"Nouveau trait · %s\n%s" % [Champions.NAMES[id],Champions.RULES[id]],Overview.trait_icon(id),true])
	for code in Overview.new_bonuses(chapter):
		var bonus: Dictionary = Campaign.BONUSES[code]
		rows.append([bonus.name,"Nouveau bonus · %s\n%s" % [bonus.name,Campaign.bonus_description(code,faction)],Portraits.icon(BonusIcons.entry(str(bonus.code),faction)[0][0]+"_24"),false])
	var short: Array[String] = []
	if chapter == Recalls.FIRST_CHAPTER: short.append("Un rappel par mission")
	if chapter == Recalls.DOUBLE_FROM_CHAPTER: short.append("Deux rappels par mission")
	if chapter == Campaign.HEROIC_LATE_CHAPTER: short.append("Choix en plus après la vague 2")
	if chapter == Champions.DOUBLE_FROM_CHAPTER: short.append("Deux traits · Vagues %d à 10" % Champions.DOUBLE_FROM_WAVE)
	var rules: Array[String] = Overview.chapter_news(chapter)
	check(rules.size() == short.size(),"Chapitre %d : un libellé court par règle" % chapter)
	for index in range(mini(rules.size(),short.size())): rows.append([short[index],rules[index],null,false])
	return rows

func verify_box() -> void:
	var profile := Profile.new("")
	for faction in range(2): wins(profile,faction,Catalogue.NORMAL,100)
	var progressed := Profile.new("")
	for faction in range(2): wins(progressed,faction,Catalogue.NORMAL,100)
	wins(progressed,0,Catalogue.HEROIC,130);wins(progressed,1,Catalogue.HEROIC,200)
	for item in [[profile,0,0],[profile,1,0],[progressed,0,13],[progressed,1,20]]:
		var before: String = JSON.stringify(item[0].data)
		var menu = Screen.new();root.add_child(menu)
		var faction: int = item[1]
		menu.open(item[0],faction,1);menu._difficulty(Catalogue.HEROIC)
		check(menu.heroic_news_back.get_index() < menu.scout.get_index() and menu.heroic_reward.get_index() < menu.scout.get_index() and menu.heroic_reward.get_index() < menu.overview.get_index(),"Encart : sous l'écran des rencontres et la fiche")
		for chapter in range(1,21):
			menu._chapter(chapter)
			var tag: String = "Encart, faction %d, %d chapitres, chapitre %d" % [faction,item[2],chapter]
			var news: Array = expected_news(chapter,faction)
			var box: Panel = menu.heroic_news_back
			var top: float = menu.heroic_separator.position.y+36.0
			check(box.visible == not news.is_empty() and menu.heroic_news_rows.size() == news.size(),"%s : %d nouveauté(s)" % [tag,news.size()])
			check(box.position == Vector2(NEWS_X,top) and box.size.x == NEWS_WIDTH and style(box).bg_color == NEWS_FILL,tag+" : bloc des nouveautés")
			check(menu.heroic_news_heading.get_rect() == NEWS_HEADING and menu.heroic_news_heading.text == "Nouveautés du chapitre" and menu.heroic_news_heading.get_theme_color("font_color") == NEWS_HEADING_COLOR and menu.heroic_news_heading.get_theme_font_size("font_size") == 13,tag+" : titre du bloc")
			var y: float = NEWS_ROW.position.y
			for index in range(mini(news.size(),menu.heroic_news_rows.size())):
				var row: Panel = menu.heroic_news_rows[index]
				var line: Array = news[index]
				var text: Label = row.get_node("Text")
				var left: float = 29.0 if line[2] != null else 8.0
				check(text.text == line[0] and row.tooltip_text == line[1] and row.mouse_filter == Control.MOUSE_FILTER_STOP,"%s, ligne %d : %s, règle au survol" % [tag,index,line[0]])
				check(row.position == Vector2(NEWS_ROW.position.x,y) and row.size.x == NEWS_ROW.size.x and row.size.y == maxf(NEWS_ROW.size.y,text.get_minimum_size().y+4.0) and style(row).bg_color == NEWS_ROW_FILL,"%s, ligne %d : place et hauteur" % [tag,index])
				check(text.position == Vector2(left,1) and text.size == Vector2(162.0-left,row.size.y-2.0) and text.get_minimum_size().y <= text.size.y and text.get_rect().end.x <= row.size.x and text.get_theme_color("font_color") == NEWS_TEXT_COLOR and text.get_theme_font_size("font_size") == 12,"%s, ligne %d : texte dans sa ligne" % [tag,index])
				var picture: TextureRect = row.get_node_or_null("Picture")
				check((picture == null) == (line[2] == null),"%s, ligne %d : image seulement pour un trait ou un bonus" % [tag,index])
				if picture != null: check(same_picture(picture.texture,line[2]) and picture.get_rect() == NEWS_PICTURE and picture.texture_filter == (CanvasItem.TEXTURE_FILTER_NEAREST if line[3] else CanvasItem.TEXTURE_FILTER_LINEAR),"%s, ligne %d : image" % [tag,index])
				y += row.size.y+NEWS_GAP
			if not news.is_empty(): check(is_equal_approx(box.size.y,y+NEWS_GAP),tag+" : bloc ajusté à ses lignes")
			check(not news.any(func(line): return str(line[0]).contains("laurier")),tag+" : le laurier ne se répète pas en texte")
			var reward: Panel = menu.heroic_reward
			var above: float = top+(box.size.y if box.visible else 0.0)
			check(reward.visible == (chapter == 20),tag+" : carte de l'unité héroïque au chapitre 20 seulement")
			if chapter == 20: verify_reward(menu,reward,above,faction,item[2],tag)
			if reward.visible: above += REWARD.y
			check(is_equal_approx(menu.heroic_button.position.y,above+BUTTON_GAP) and is_equal_approx(menu.heroic_box.get_rect().end.y,menu.heroic_button.get_rect().end.y+BOX_FOOT) and menu.heroic_box.get_rect().end.y < BOX_LIMIT,"%s : bouton 8 px dessous, pied à 12 px (fin à %.0f)" % [tag,menu.heroic_box.get_rect().end.y])
		check(JSON.stringify(item[0].data) == before,"Encart : le profil ne change pas")
		menu.free()

func verify_reward(menu: Control, reward: Panel, top: float, faction: int, complete: int, tag: String) -> void:
	var hero: Dictionary = Shop.heroic_unit_for(faction)
	var unlocked: bool = complete == 20
	check(menu.heroic_chapters_done() == complete and menu.profile.heroic_unit_unlocked(faction) == unlocked,tag+" : chapitres réussis")
	check(reward.position == Vector2(NEWS_X,top) and reward.size == REWARD and style(reward).bg_color == REWARD_FILL and style(reward).border_color == REWARD_EDGES[int(unlocked)] and reward.mouse_filter == Control.MOUSE_FILTER_STOP,tag+" : carte")
	check(reward.get_node("Portrait").texture == Portraits.unit(int(hero.type)) and reward.get_node("Portrait").get_rect() == REWARD_PORTRAIT,tag+" : portrait de l'unité héroïque")
	var texts: Array[String] = ["Unité héroïque",str(hero.name),"Débloquée" if unlocked else "%d / 20 chapitres" % complete]
	for index in range(REWARD_LABELS.size()):
		var spec: Array = REWARD_LABELS[index]
		var label: Label = reward.get_node(spec[0])
		var color: Color = REWARD_PROGRESS[int(unlocked)] if spec[3].is_empty() else Color(spec[3])
		check(label.text == texts[index] and label.get_rect() == spec[1] and label.get_theme_font_size("font_size") == spec[2] and label.get_theme_color("font_color") == color and fits(label) and label.get_minimum_size().y <= label.size.y,"%s : %s (%s)" % [tag,spec[0],label.text])
	var track: ColorRect = reward.get_node("Track")
	var fill: ColorRect = reward.get_node("Fill")
	check(track.visible == not unlocked and track.get_rect() == REWARD_TRACK and track.color == REWARD_TRACK_COLOR,tag+" : rail de progression")
	check(fill.visible == (not unlocked and complete > 0) and fill.position == REWARD_TRACK.position and is_equal_approx(fill.size.x,REWARD_TRACK.size.x*complete/20.0) and fill.size.y == REWARD_TRACK.size.y and fill.color == REWARD_FILL_COLOR,tag+" : remplissage %d/20" % complete)
	check(reward.tooltip_text == "%s\n%s\n%s" % [hero.name,"Unité héroïque débloquée." if unlocked else "Réussissez les 20 chapitres en Héroïque avec cette faction.",hero.tradeoff],tag+" : condition au survol")

# ---------------------------------------------------------------- export
## Les deux pictogrammes des fiches de rencontre (lot 5C, déjà livrés) figurent dans les trois listes d'export.
func verify_export_lists() -> void:
	var root_path: String = ProjectSettings.globalize_path("res://")
	var presets: String = FileAccess.get_file_as_string(root_path.path_join("export_presets.cfg"))
	var script: String = FileAccess.get_file_as_string(root_path.path_join("Exporter_Windows.ps1"))
	var sources: String = FileAccess.get_file_as_string(root_path.path_join("tests/export_sources.py"))
	for item in ["assets/ui/icons/pv_16.png","assets/ui/icons/forteresse_16.png"]:
		check(presets.contains("\"res://"+item+"\""),"export_presets.cfg déclare "+item)
		for path in [item,item+".import"]:
			check(script.contains(path.replace("/","\\")),"Exporter_Windows.ps1 déclare "+path)
			check(sources.contains("'"+path+"'"),"export_sources.py déclare "+path)
