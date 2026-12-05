extends SceneTree
## Menus de campagne, seconde moitié du lot 4 (v0.300, branchement demandé par le porteur : « Oui, v0.300 »). Maquettes de Codex acceptées pour
## le prototype : choix de faction (56d60989), progression (5f668ea7), récompenses (76eca11d), chapitres et biomes (ddeaebbc), option de boutique
## (4d993c42) ; icônes du lot 5B (027a146d). Pastille « Lourds » de Perce-armures alignée sur les dégâts (demande de Codex du 5 décembre 2026,
## vérifiée par test_bonus_icons_v297.gd). Rendu seulement : aucune règle ni valeur de jeu ne change, le profil n'est jamais modifié par l'affichage.
const Main = preload("res://scripts/main.gd")
const Screen = preload("res://scripts/campaign_screen.gd")
const Marks = preload("res://scripts/menu_marks.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Experience = preload("res://scripts/talent_experience.gd")
const Model = preload("res://scripts/valley_model.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
const Recalls = preload("res://scripts/heroic_recalls.gd")

## Réglages écrits dans les maquettes de Codex (et non relus dans le jeu, pour qu'une constante modifiée par erreur soit vue).
const FACTION_BUTTONS: Array[Rect2] = [Rect2(30,138,350,52),Rect2(420,138,350,52)]
const FACTION_TINTS: Array = [
	["142c34","355564","20445b","2a536d","18374a","6087a0","a5d9fa","e4f3fc"],
	["302722","65483a","4b3027","5f3b2b","3b271f","93674e","ffcfa2","fff0df"]]
const CARD_SHIFT := Vector2(-10,-9)
const CARD := Vector2(370,359)
const EMBLEMS: Array[String] = ["res://assets/ui/icons/alliance_48.png","res://assets/ui/icons/horde_48.png"]
const PROGRESS_AT: Array[Vector2] = [Vector2(30,298),Vector2(420,298)]
const PROGRESS := Vector2(350,131)
## Lignes : nom, rectangle, image, couleur du libellé (vide : selon la faction).
const ROWS: Array = [["Po",Rect2(0,0,172,24),"res://assets/ui/icons/po_24.png","e9ce91"],["Hp",Rect2(180,0,170,24),"res://assets/ui/icons/forteresse_24.png","dde3ce"],
	["Talents",Rect2(0,36,350,24),"res://assets/ui/icons/talent_24.png","dde3ce"],["Xp",Rect2(0,76,190,24),"res://assets/ui/icons/xp_24.png",""]]
const ROW_TEXT := 31.0
const ROW_FONT := 15
const XP_INKS: Array[String] = ["9ad4f5","edac83"]
const NEXT := Rect2(198,76,152,24)
const NEXT_FONT := 14
const NEXT_INK := "c0cabd"
const BAR := Rect2(0,106,350,6)
const BAR_BACK := "0d1d1e"
const BALANCE_AT := Vector2(900,28)
const BALANCE: Array = [[Vector2(0,0),166.0,"res://assets/ui/icons/po_24.png","e8ce93"],[Vector2(174,0),174.0,"res://assets/ui/icons/xp_24.png","a5d4eb"]]
const REWARDS := Rect2(870,436,358,50)
const REWARD_CAPTION := Rect2(0,-2,358,20)
const REWARD_CAPTION_INKS: Array[String] = ["d7d0ac","abb9ad"]
const REWARD_TAGS: Array = [[Vector2(0,21),"res://assets/ui/icons/po_24.png","PO"],[Vector2(184,21),"res://assets/ui/icons/xp_24.png","XP"]]
const REWARD_TAG := Vector2(174,28)
const REWARD_INKS: Array = [["efcf8b","a4d6ef"],["c8c0a3","afbec3"]]
const PLATE_FILLS: Array[String] = ["20372b","172b23"]
const PLATE_EDGES: Array[String] = ["4d6650","415044"]
const REWARD_DONE := Rect2(0,8,358,28)
const REWARD_DONE_INK := "b8d5b5"
const TAG_ICON := Rect2(6,2,24,24)
const TAG_TEXT_X := 36.0
const TAG_TEXT_TRIM := 39.0
const TAG_FONT := 16
const START := Rect2(870,500,358,44)
const BIOMES: Array[String] = ["gue","ardoises","marais","volcan","citadelle","desert","mines","iles","cotes","necropole"]
const BIOME_NAMES: Array[String] = ["Gué","Ardoises","Marais","Terres volcaniques","Citadelle","Désert","Mines","Îles flottantes","Côtes","Nécropole"]
const CHAPTER_BUTTON := Vector2(172,34)
const SHOP_TILE := Rect2(170,694,42,44)
var checks: int = 0
var failures: int = 0
var requests: Array[int] = []
var reached: Array[String] = [] # parties menées à leur terme (une erreur d'exécution arrête une fonction sans compter d'échec)

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func _initialize() -> void: call_deferred("run")

func run() -> void:
	verify_settings()
	await verify_faction()
	await verify_progression()
	await verify_campaign()
	await verify_option()
	await verify_redraw()
	verify_export_lists()
	check(reached == ["faction","progression","campagne","option","redessin","export"],"Toutes les parties vont à leur terme : %s" % str(reached))
	print("MENUS_V300_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func box(style: StyleBox) -> StyleBoxFlat:
	return style as StyleBoxFlat

func flat_is(style: StyleBox, fill: String, edge: String, radius: int, width: int = 1) -> bool:
	var look: StyleBoxFlat = box(style)
	return look != null and look.bg_color == Color(fill) and look.border_color == Color(edge) and look.corner_radius_top_left == radius and look.corner_radius_bottom_right == radius and look.border_width_left == width and look.border_width_bottom == width

func fits(label: Label) -> bool:
	return label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x <= label.size.x+0.1 and label.get_minimum_size().y <= label.size.y+0.1

func same_picture(shown: Texture2D, path: String) -> bool:
	return shown != null and shown.resource_path == path

func receipts(profile: RefCounted, faction: int, tier: int, count: int) -> void:
	for number in range(1,count+1): profile.data.banks[faction].mission_rewards[Catalogue.id_for(number,tier)] = {"reward":0,"run_id":number}

# ---------------------------------------------------------------- réglages des repères dessinés
## Les repères dessinés (biome, cases des missions, +, coche, médaille, cadenas) décrivent leur dessin en liste (`plan`), comparée plus bas aux
## valeurs des scripts de maquette ; le rendu de cette liste est comparé aux captures de Codex sur les écrans de contrôle.
func verify_settings() -> void:
	check(Marks.CHAPTER_BIOME == Vector2(10,5) and Marks.CHAPTER_TITLE == Vector2(42,16) and Marks.CHAPTER_FONT == 13 and Marks.CHAPTER_INK == Color("e1e6d5"),"Chapitres : biome, titre et encre de la maquette")
	check(is_equal_approx(Marks.CHAPTER_FADED,0.62) and Marks.CELLS == Vector2(43,23) and Marks.CELL == Vector2(7,5) and Marks.CELL_STEP == 9.0,"Chapitres : dix cases de 7 × 5 px à partir de (43, 23), 2 px d'écart")
	check(Marks.CELL_WON == Color("90ba9d") and Marks.CELL_OPEN == Color("668575") and Marks.CHAPTER_STATE_ICON == Vector2(42,19),"Chapitres : cases pleines et creuses, cadenas ou sablier en (42, 19)")
	check(Marks.UNKNOWN_DASH == [Vector2(43,25),Vector2(54,25)] and Marks.UNKNOWN_INK == Color("c2b18c"),"Chapitres : tiret de la progression indisponible")
	check(Marks.CHOICE_RADIUS == 5 and Marks.CHOICE_FILLS == {"empty":Color("152f26"),"blocked":Color("161e1a")},"Option : fonds des cases + et cadenas")
	check(Marks.CHOICE_EDGES == {"empty":Color("87b4a1"),"blocked":Color("46554b"),"hero":Color("cda76b"),"chosen":Color("7fb7a0"),"boosted":Color("7fb7a0")},"Option : cadres vert, atténué, doré et accentué")
	check(Marks.PLUS_INK == Color("c4e0c3") and Marks.PLUS_LINES == [[Vector2(15,22),Vector2(27,22)],[Vector2(21,16),Vector2(21,28)]] and is_equal_approx(Marks.PLUS_WIDTH,2.4),"Option : + de 12 px au centre")
	check(Marks.CHOICE_LOCK == Vector2(15,16) and Marks.CHOICE_LOCK_TINT == Color("a7b3a5") and Marks.BADGE_CENTER == Vector2(34,35) and Marks.BADGE_IMAGE == Vector2(26,27),"Option : cadenas, centre de la coche, médaille et laurier")
	check(Marks.CHECK_DISC == [7.5,Color("132d26")] and Marks.CHECK_RING == [6.5,Color("b1d5aa"),1.0] and Marks.CHECK_STROKE == [Vector2(30.5,35),Vector2(33.1,37.4),Vector2(37.4,32.7)],"Option : rond et trait de la coche")
	check(Marks.CHECK_INK == Color("dcf3bb") and is_equal_approx(Marks.CHECK_WIDTH,1.55) and Marks.MEDAL_DISC == [8.5,Color("283329")] and Marks.LAUREL_DISC == [8.0,Color("263328")],"Option : encre de la coche, fonds de la médaille et du laurier")
	check(Marks.MEDAL_ICON.resource_path == "res://assets/ui/icons/heroique_16.png" and Marks.MEDAL_ICON.get_size() == Vector2(16,16) and Marks.LAUREL_16.get_size() == Vector2(16,16),"Option : médaille du lot 5B et laurier, 16 px")
	check(Marks.LOCK_ICON.resource_path == Screen.LOCK_ICON.resource_path and Marks.HOURGLASS_ICON.resource_path == Screen.HOURGLASS_ICON.resource_path,"Cadenas et sablier de l'écran de campagne")
	for index in range(BIOMES.size()):
		var picture: Texture2D = Marks.BIOME_ICONS[index]
		check(same_picture(picture,"res://assets/ui/icons/biome_%s_24.png" % BIOMES[index]) and picture.get_size() == Vector2(24,24),"Biome %s : 24 px" % BIOMES[index])
		check(BIOME_NAMES[index] == Recalls.BIOME_NAMES[index+1],"Biome %d : nom partagé avec les rappels" % (index+1))
	for chapter in range(1,21):
		check(Marks.biome_icon(chapter) == Marks.BIOME_ICONS[(chapter-1)/2] and Marks.biome_name(chapter) == BIOME_NAMES[(chapter-1)/2],"Chapitre %d : un biome par paire de chapitres" % chapter)

# ---------------------------------------------------------------- choix de faction (56d60989)
func main_scene(profile: RefCounted) -> Main:
	var scene := Main.new();root.add_child(scene)
	scene.set_process(false);scene.map_view.frozen_ambient = true;scene.map_view.set_process(false)
	scene.meta_profile = profile;scene.home_progress_key = "";scene._update_interface()
	return scene

func verify_faction() -> void:
	var profile = Profile.new("")
	var scene := main_scene(profile)
	var snapshot: String = JSON.stringify(profile.data)
	for camp in range(2):
		var tint: Array = FACTION_TINTS[camp]
		var button: Button = scene.faction_buttons[camp]
		var talents: Button = scene.meta_buttons[camp]
		var panel: Control = button.get_parent()
		var card: Panel = panel.get_node_or_null("FactionCard%d" % camp)
		var tag: String = ["Alliance","Horde"][camp]
		check(card != null,tag+" : fond de colonne posé")
		if card == null: continue
		check(button.get_rect() == FACTION_BUTTONS[camp] and button.text == ["Alliance des Royaumes","Horde des Cendres"][camp],tag+" : bouton à sa place, nom conservé")
		check(card.position == button.position+CARD_SHIFT and card.size == CARD and card.get_index() < 2 and card.mouse_filter == Control.MOUSE_FILTER_IGNORE,tag+" : fond de colonne derrière la colonne, sans capter la souris")
		check(flat_is(card.get_theme_stylebox("panel"),tint[0],tint[1],9),tag+" : couleurs du fond de colonne")
		check(card.get_rect().encloses(talents.get_rect()) and card.get_rect().encloses(button.get_rect()) and card.get_rect().encloses(scene.home_progress[camp].get_rect()),tag+" : la colonne entoure le bouton, la synthèse et les talents")
		check(same_picture(button.icon,EMBLEMS[camp]) and button.icon.get_size() == Vector2(48,48) and button.icon_alignment == HORIZONTAL_ALIGNMENT_LEFT,tag+" : emblème de 48 px à gauche")
		check(button.get_theme_constant("icon_max_width") == 38 and button.get_theme_constant("h_separation") == 10 and button.get_theme_font_size("font_size") == 19,tag+" : emblème réduit à 38 px, écart de 10 px, nom à 19 px")
		for index in range(3):
			var state: String = ["normal","hover","pressed"][index]
			var style: StyleBoxFlat = box(button.get_theme_stylebox(state))
			check(flat_is(style,tint[2+index],tint[5],6) and style.content_margin_left == 14.0 and style.content_margin_right == 14.0,"%s : bouton %s" % [tag,state])
		for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
			check(button.get_theme_color(key) == Color(tint[7]),"%s : texte %s" % [tag,key])
		check(flat_is(button.get_theme_stylebox("focus"),"00000000",tint[6],6,2),tag+" : contour de focus de 2 px")
		check(flat_is(talents.get_theme_stylebox("normal"),tint[0],tint[5],6) and flat_is(talents.get_theme_stylebox("hover"),tint[2],tint[6],6) and flat_is(talents.get_theme_stylebox("pressed"),tint[4],tint[5],6) and flat_is(talents.get_theme_stylebox("focus"),"00000000",tint[6],6,2),tag+" : bouton des talents aux couleurs de la faction")
	# Parcours inchangés : chaque bouton ouvre sa campagne, les talents s'ouvrent, rien n'est écrit.
	for camp in [1,0]:
		scene.faction_buttons[camp].pressed.emit();await process_frame
		check(scene.campaign_menu.visible and scene.campaign_menu.faction == camp,"Choix de faction : %s ouvre sa campagne" % ["Alliance","Horde"][camp])
		scene.campaign_menu.close();await process_frame
	scene.meta_buttons[0].pressed.emit();await process_frame
	check(scene.meta_menu.visible,"Choix de faction : les talents s'ouvrent")
	scene.meta_menu.close();await process_frame
	check(snapshot == JSON.stringify(profile.data),"Choix de faction : profil inchangé")
	scene.free();await process_frame
	reached.append("faction")

# ---------------------------------------------------------------- progression (5f668ea7)
func verify_progression() -> void:
	var profile = Profile.new("")
	var scene := main_scene(profile)
	# Chaque nombre de points, au seuil et juste avant le suivant ; une faction sans talent investi, l'autre avec cinq rangs.
	var cases: int = 0
	for points in range(0,Model.MetaTalents.MAX_POINTS+1):
		var xps: Array[int] = [Experience.xp_for_points(points)]
		if points < Model.MetaTalents.MAX_POINTS: xps.append(Experience.xp_for_points(points+1)-1)
		for xp in xps:
			for camp in range(2):
				var bank: Dictionary = profile.data.banks[camp]
				bank.points = points;bank.xp = xp;bank.resource = [0,235,999999999][(points+camp)%3]
				bank.ranks = Profile.new("").data.banks[camp].ranks
				if camp == 0 and points >= 5: bank.ranks[0] = 5
			var snapshot: String = JSON.stringify(profile.data)
			scene._refresh_home_progress()
			for camp in range(2): verify_home(scene,camp,"%d points, %d XP" % [points,xp]);cases += 1
			check(snapshot == JSON.stringify(profile.data),"Progression : profil inchangé (%d points)" % points)
	check(cases == 2*(2*Model.MetaTalents.MAX_POINTS+1),"Progression : %d cas" % cases)
	# Retour des talents : la ligne des talents suit l'affectation.
	var fresh = Profile.new("");fresh.data.banks[0].points = 3;fresh.data.banks[0].xp = Experience.xp_for_points(3)
	scene.meta_profile = fresh;scene._refresh_home_progress()
	check(fresh.allocate(0,0),"Progression : un point affecté")
	scene._refresh_home_progress()
	check(scene.home_progress[0].label("Talents").text == "1 point actif · 2 à placer" and scene.meta_buttons[0].text == "Placer les points","Progression : synthèse rafraîchie au retour des talents")
	# Sauvegarde à vérifier, puis profil absent : messages d'origine, sans synthèse ni jauge.
	fresh.blocked = true;fresh.error = "Contrôle du profil";scene._refresh_home_progress()
	for camp in range(2):
		check(not scene.home_progress[camp].visible and scene.home_resources[camp].visible and scene.home_resources[camp].text == "PO : à vérifier" and scene.home_points[camp].text == "Talents : à vérifier" and scene.home_hints[camp].visible,"Sauvegarde à vérifier : messages d'origine (%d)" % camp)
	check(scene.meta_income.text.contains("Sauvegarde à vérifier"),"Sauvegarde à vérifier : alerte conservée")
	scene.meta_profile = null;scene._refresh_home_progress()
	for camp in range(2):
		check(not scene.home_progress[camp].visible and scene.home_resources[camp].visible and scene.home_resources[camp].text == "PO : indisponibles" and scene.meta_buttons[camp].disabled,"Profil indisponible : messages d'origine (%d)" % camp)
	fresh.blocked = false;fresh.error = "";scene.meta_profile = fresh;scene._refresh_home_progress()
	check(scene.home_progress[0].visible and not scene.home_resources[0].visible,"Profil rétabli : synthèse de retour")
	# Les talents s'ouvrent depuis le bouton « Placer les points ».
	scene.meta_buttons[0].pressed.emit();await process_frame
	check(scene.meta_menu.visible,"Progression : « Placer les points » ouvre les talents")
	scene.meta_menu.close();await process_frame
	scene.free();await process_frame
	reached.append("progression")

func verify_home(scene: Main, camp: int, tag: String) -> void:
	var bank: Dictionary = scene.meta_profile.data.banks[camp]
	var progress = scene.home_progress[camp]
	var active: int = Model.MetaTalents.spent(bank.ranks)
	var free: int = int(bank.points)-active
	var capped: bool = int(bank.points) >= 51
	tag = ["Alliance","Horde"][camp]+", "+tag
	check(progress.visible and progress.position == PROGRESS_AT[camp] and progress.size == PROGRESS and progress.mouse_filter == Control.MOUSE_FILTER_IGNORE,tag+" : synthèse sous les portraits")
	check(progress.get_global_rect().end.y < scene.meta_buttons[camp].get_global_rect().position.y,tag+" : synthèse au-dessus du bouton des talents")
	for label in [scene.home_resources[camp],scene.home_points[camp],scene.home_hp[camp],scene.home_hints[camp]]: check(not label.visible,tag+" : ancien libellé caché ("+label.text+")")
	var texts: Dictionary = {"Po":"%d PO" % int(bank.resource),"Hp":"%d PV au départ" % (Model.INITIAL_HP+Model.MetaTalents.extra_hp(camp,bank.ranks)),
		"Talents":"%d point%s actif%s · %d à placer" % [active,"s" if active != 1 else "","s" if active != 1 else "",free],
		"Xp":"Plafond de talents atteint" if capped else "%d / %d XP" % [int(bank.xp),Experience.xp_for_points(int(bank.points)+1)]}
	for spec in ROWS:
		var row: Control = progress.get_node(spec[0])
		var image: TextureRect = row.get_node("Icon")
		var label: Label = row.get_node("Label")
		var width: float = 350.0 if spec[0] == "Xp" and capped else spec[1].size.x
		var ink: Color = Color(XP_INKS[camp]) if spec[3].is_empty() else Color(spec[3])
		check(row.position == spec[1].position and row.size == Vector2(width,24),"%s : ligne %s" % [tag,spec[0]])
		check(same_picture(image.texture,spec[2]) and image.get_rect() == Rect2(0,0,24,24),"%s : image %s" % [tag,spec[0]])
		check(label.text == texts[spec[0]] and label.get_rect() == Rect2(ROW_TEXT,0,width-ROW_TEXT,24) and label.get_theme_font_size("font_size") == ROW_FONT and label.get_theme_color("font_color") == ink and label.vertical_alignment == VERTICAL_ALIGNMENT_CENTER and fits(label),"%s : %s (%s)" % [tag,spec[0],label.text])
		check(row.mouse_filter == (Control.MOUSE_FILTER_STOP if spec[0] == "Po" else Control.MOUSE_FILTER_IGNORE),"%s : survol de la ligne %s" % [tag,spec[0]])
	check(progress.get_node("Po").tooltip_text.begins_with("Pièces d’or persistantes") and scene.home_resources[camp].text == "%d PO %s" % [int(bank.resource),["Alliance","Horde"][camp]],tag+" : infobulle des PO conservée")
	var next: Label = progress.get_node("Next")
	var bar: ProgressBar = progress.get_node("Bar")
	check(next.visible != capped and next.text == "Prochain point" and next.get_rect() == NEXT and next.get_theme_font_size("font_size") == NEXT_FONT and next.get_theme_color("font_color") == Color(NEXT_INK) and next.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT,tag+" : « Prochain point »")
	check(bar.visible != capped and bar.get_rect() == BAR and not bar.show_percentage and flat_is(bar.get_theme_stylebox("background"),BAR_BACK,BAR_BACK,3) and flat_is(bar.get_theme_stylebox("fill"),XP_INKS[camp],XP_INKS[camp],3),tag+" : barre de 350 × 6 px")
	if not capped: check(bar.max_value == Experience.xp_for_points(int(bank.points)+1) and bar.value == int(bank.xp),tag+" : barre de l'XP vers le prochain seuil")
	check(scene.meta_buttons[camp].text == ("Placer les points" if free > 0 else "Préparer les talents") and not scene.meta_buttons[camp].disabled,tag+" : bouton des talents")

# ---------------------------------------------------------------- solde, récompenses et chapitres (76eca11d, ddeaebbc)
func campaign_profiles(faction: int) -> Array:
	var cases: Array = []
	for spec in [["neuf",0,0],["chapitre 4",37,0],["Héroïque ouvert",100,23],["Héroïque terminé",200,200],["bloqué",0,0]]:
		var profile = Profile.new("")
		receipts(profile,faction,0,spec[1]);receipts(profile,faction,1,spec[2])
		profile.data.banks[faction].resource = 4200;profile.data.banks[faction].xp = 7000
		if spec[0] == "bloqué": profile.blocked = true;profile.error = "Contrôle de la sauvegarde"
		cases.append([spec[0],profile])
	return cases

func verify_campaign() -> void:
	var menu := Screen.new();root.add_child(menu)
	var launched: Array[String] = []
	menu.mission_requested.connect(func(id: String) -> void: launched.append(id))
	var views: int = 0
	for faction in range(2):
		for item in campaign_profiles(faction):
			var profile = item[1]
			var snapshot: String = JSON.stringify(profile.data)
			menu.open(profile,faction,1)
			for difficulty in range(3):
				menu._difficulty(difficulty)
				var tag: String = "%s, %s, %s" % [["Alliance","Horde"][faction],item[0],Catalogue.DIFFICULTY_NAMES[difficulty]]
				verify_balance(menu,tag)
				for chapter in range(1,21):
					menu._chapter(chapter)
					if chapter in [1,20]: verify_chapters(menu,tag)
					for index in range(10):
						menu._select(index);views += 1
						verify_reward(menu,(chapter-1)*10+index+1,tag)
				# Lancement au bouton Jouer : même identifiant qu'avant.
				menu._chapter(1);menu._select(0)
				if not menu.start_button.disabled:
					launched.clear();menu._launch()
					check(launched == [Catalogue.id_for(1,difficulty)],tag+" : Jouer lance la mission 1")
			check(snapshot == JSON.stringify(profile.data),"%s, %s : profil inchangé" % [["Alliance","Horde"][faction],item[0]])
	check(views == 2*5*3*200,"Récompenses : %d vues" % views)
	menu.free();await process_frame
	reached.append("campagne")

func verify_balance(menu: Control, tag: String) -> void:
	var blocked: bool = menu.status.is_empty()
	check(blocked == menu.profile.blocked,tag+" : solde indisponible seulement sans progression")
	check(menu.balance.visible == blocked and (not blocked or menu.balance.text == "PO et XP : indisponibles"),tag+" : libellé du solde")
	var bank: Dictionary = menu.profile.data.banks[menu.faction]
	for index in range(2):
		var spec: Array = BALANCE[index]
		var item: Control = menu.balance_tags[index]
		check(item.visible != blocked and item.position == BALANCE_AT+spec[0] and item.size == Vector2(spec[1],28) and item.mouse_filter == Control.MOUSE_FILTER_IGNORE and item.plate == null,"%s : case %d du solde" % [tag,index])
		check(same_picture(item.image.texture,spec[2]) and item.image.get_rect() == TAG_ICON and item.image.modulate == Color.WHITE,"%s : image %d du solde" % [tag,index])
		if not blocked: check(item.label.text == ["%d PO" % int(bank.resource),"%d XP" % int(bank.xp)][index] and item.label.get_theme_color("font_color") == Color(spec[3]),"%s : montant %d du solde" % [tag,index])
		check(item.label.get_rect() == Rect2(TAG_TEXT_X,0,spec[1]-TAG_TEXT_TRIM,28) and item.label.get_theme_font_size("font_size") == TAG_FONT and fits(item.label),"%s : libellé %d du solde" % [tag,index])

## État attendu d'une mission, recalculé sans passer par l'écran.
func expected_state(menu: Control, number: int) -> String:
	if not Catalogue.definition(number).available: return "future"
	if menu.status.is_empty(): return "unavailable"
	if menu.status.missions[number-1]: return "completed"
	var ready: bool = Catalogue.difficulty_open(menu.difficulty,menu.statuses) and Catalogue.difficulty_playable(menu.difficulty)
	return "available" if ready and Catalogue.unlocked(number,menu.status) else "locked"

func verify_reward(menu: Control, number: int, tag: String) -> void:
	tag += ", mission %d" % number
	var state: String = expected_state(menu,number)
	check(menu._mission_state(number) == state,tag+" : état de la mission")
	var shown: bool = state != "unavailable" and state != "future" and Catalogue.difficulty_playable(menu.difficulty)
	check(menu.reward_card.visible == shown and menu.rewards.visible != shown and menu.reward_card.get_rect() == REWARDS and menu.reward_card.mouse_filter == Control.MOUSE_FILTER_IGNORE,tag+" : récompenses en cases ou texte d'origine")
	check(not menu.mission_detail.text.contains("Première victoire") and not menu.mission_detail.text.contains("Mission déjà réussie"),tag+" : plus de mention redondante à côté des vagues")
	check(menu.start_button.get_rect() == START,tag+" : bouton Jouer à sa place")
	if not shown: return
	var done: bool = state == "completed"
	var muted: bool = state == "locked"
	var caption: Label = menu.reward_caption
	check(caption.visible != done and caption.text == "Première victoire" and caption.get_rect() == REWARD_CAPTION and caption.get_theme_font_size("font_size") == 13 and caption.get_theme_color("font_color") == Color(REWARD_CAPTION_INKS[int(muted)]),tag+" : « Première victoire »")
	var done_tag = menu.reward_done
	check(done_tag.visible == done and done_tag.get_rect() == REWARD_DONE and done_tag.plate == null and same_picture(done_tag.image.texture,"res://assets/ui/icons/choisie_24.png") and done_tag.image.get_rect() == TAG_ICON,tag+" : coche des récompenses perçues")
	if done: check(done_tag.label.text == "Récompenses déjà perçues" and done_tag.label.get_theme_color("font_color") == Color(REWARD_DONE_INK) and done_tag.label.get_rect() == Rect2(TAG_TEXT_X,0,358-TAG_TEXT_TRIM,28) and fits(done_tag.label),tag+" : « Récompenses déjà perçues »")
	var amounts: Array[int] = [Catalogue.reward_po_for(number,menu.difficulty),Catalogue.reward_xp_for(number,menu.difficulty)]
	for index in range(2):
		var spec: Array = REWARD_TAGS[index]
		var item = menu.reward_tags[index]
		check(item.visible == (not done and amounts[index] > 0),"%s : case %s visible si le gain est positif" % [tag,spec[2]])
		check(item.position == spec[0] and item.size == REWARD_TAG and item.plate != null and item.plate.size == REWARD_TAG and same_picture(item.image.texture,spec[1]) and item.image.get_rect() == TAG_ICON,"%s : case %s" % [tag,spec[2]])
		if not item.visible: continue
		check(item.label.text == "+%d %s" % [amounts[index],spec[2]] and item.label.get_theme_color("font_color") == Color(REWARD_INKS[int(muted)][index]) and item.label.get_rect() == Rect2(TAG_TEXT_X,0,REWARD_TAG.x-TAG_TEXT_TRIM,28) and fits(item.label),"%s : gain %s" % [tag,item.label.text])
		check(flat_is(item.plate.get_theme_stylebox("panel"),PLATE_FILLS[int(muted)],PLATE_EDGES[int(muted)],4) and item.image.modulate == (Color(0.73,0.73,0.73) if muted else Color.WHITE),"%s : case %s %s" % [tag,spec[2],"atténuée" if muted else "ouverte"])
	if menu.difficulty == Catalogue.HEROIC: check(amounts[1] == 0 and not menu.reward_tags[1].visible,tag+" : l'Héroïque ne donne que des PO")

func verify_chapters(menu: Control, tag: String) -> void:
	for index in range(20):
		var number: int = index+1
		var button: Button = menu.chapter_buttons[index]
		var mark = menu.chapter_marks[index]
		var state: String = "unknown"
		if not menu.status.is_empty():
			var open: bool = Catalogue.difficulty_open(menu.difficulty,menu.statuses)
			state = "future" if not menu._chapter_has_content(number) or (open and not Catalogue.difficulty_playable(menu.difficulty)) else "ready" if open and Catalogue.difficulty_playable(menu.difficulty) else "locked"
		var results: Array = menu.status.missions.slice(index*10,index*10+10) if state == "ready" else []
		var line: String = "%s, chapitre %d" % [tag,number]
		check(mark.get_parent() == button and mark.position == Vector2.ZERO and mark.size == CHAPTER_BUTTON and button.size == CHAPTER_BUTTON and mark.mouse_filter == Control.MOUSE_FILTER_IGNORE,line+" : repère sur tout le bouton")
		check(mark.number == number and mark.state == state and mark.wins == results,line+" : état « %s »" % state)
		check(norm(mark.plan()) == chapter_plan(number,state,results) and mark.plan()[1][1] == mark.get_theme_default_font(),line+" : dessin du repère (biome, titre, cases ou état)")
		if state == "ready": check(results.count(true) == int(menu.status.chapters[index]),line+" : cases pleines = missions réussies")
		var detail: String = ("—" if menu.status.is_empty() else str(menu.status.chapters[index]))+"/10"
		check(button.text == "Chapitre %d · %s" % [number,detail],line+" : libellé complet gardé pour la navigation assistée")
		var hint: String = "%s · %s" % [button.text,BIOME_NAMES[index/2]] if state == "ready" else "Chapitre %d · %s\n%s" % [number,BIOME_NAMES[index/2],{"unknown":"Progression indisponible","locked":"Difficulté verrouillée","future":"À venir"}[state]]
		check(button.tooltip_text == hint,line+" : survol « %s »" % hint.replace("\n"," / "))
		for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_disabled_color","font_hover_pressed_color"]:
			check(button.get_theme_color(key) == Color.TRANSPARENT,"%s : texte transparent (%s)" % [line,key])
		check(menu.chapter_laurels[index].visible == menu.heroic_chapter_done(number) and menu.chapter_laurels[index].position == Vector2(153,9),line+" : laurier héroïque à sa place")
		check(button.focus_mode == Control.FOCUS_ALL,line+" : bouton toujours au clavier")

# ---------------------------------------------------------------- option de boutique (4d993c42)
func verify_option() -> void:
	var menu := Screen.new();root.add_child(menu)
	menu.shop_requested.connect(func(faction: int) -> void: requests.append(faction))
	check(menu.shop_button.text == "Boutique" and menu.shop_button.tooltip_text == "Choisissez votre unité supplémentaire avant la mission." and menu.shop_button.get_rect() == Rect2(292,744,330,38),"Bouton « Boutique » au libellé court, à sa place")
	var pick: Button = menu.shop_pick
	check(pick.get_parent() == menu.army_portraits[3] and pick.position == Vector2.ZERO and pick.size == SHOP_TILE.size and pick.flat and pick.focus_mode == Control.FOCUS_NONE and pick.mouse_default_cursor_shape == Control.CURSOR_POINTING_HAND,"Quatrième case cliquable sur toute sa surface, hors du parcours au clavier")
	check(menu.army_portraits[3].get_rect() == SHOP_TILE and menu.choice_marks.size() == 2 and menu.choice_marks[0].get_parent() == menu.army_portraits[3] and menu.choice_marks[1].get_parent() == menu.army_portraits[4],"Repères des quatrième et cinquième cases")
	var cases: int = 0
	for faction in range(2):
		var cards: Array = Shop.for_faction(faction).filter(func(card): return not Shop.is_heroic_unit(int(card.type)) and not card.get("retired",false))
		var specs: Array = [["empty","",false,false],["blocked","",false,false]]
		for card in cards: specs.append(["chosen",str(card.id),false,false]);specs.append(["boosted",str(card.id),false,false])
		specs.append(["chosen",str(cards[0].id),true,true]);specs.append(["empty","",true,true]);specs.append(["blocked","",true,true])
		for spec in specs:
			var profile = Profile.new("")
			var id: String = spec[1]
			if not id.is_empty(): profile.data.banks[faction].shop_owned[id] = 180;profile.data.banks[faction].shop_selected = id
			if spec[0] == "boosted": profile.data.banks[faction].shop_heroic = {id:180}
			if spec[2]: receipts(profile,faction,0,200);receipts(profile,faction,1,200)
			if spec[0] == "blocked": profile.blocked = true;profile.error = "Progression indisponible."
			var snapshot: String = JSON.stringify(profile.data)
			menu.difficulty = 1 if spec[3] else 0
			menu.open(profile,faction,1)
			verify_tile(menu,faction,spec[0],id,spec[3] and spec[0] != "blocked" and profile.heroic_unit_unlocked(faction),"%s, %s %s%s" % [["Alliance","Horde"][faction],spec[0],id," (Héroïque, unité héroïque débloquée)" if spec[3] else ""])
			check(snapshot == JSON.stringify(profile.data),"Option : profil inchangé (%s %s)" % [spec[0],id])
			menu.close();cases += 1
	check(cases > 20,"Option : %d cas" % cases)
	menu.free();await process_frame
	reached.append("option")

func verify_tile(menu: Control, faction: int, state: String, id: String, hero: bool, tag: String) -> void:
	var tile = menu.army_portraits[3]
	var mark = menu.choice_marks[0]
	check(mark.state == state and mark.position == Vector2.ZERO and mark.size == SHOP_TILE.size and mark.mouse_filter == Control.MOUSE_FILTER_IGNORE,tag+" : repère « %s »" % state)
	check(norm(mark.plan()) == choice_plan(state,SHOP_TILE.size),tag+" : dessin du repère « %s »" % state)
	check(tile.framed == (state in ["chosen","boosted"]),tag+" : cadre du portrait seulement pour une unité choisie")
	check(tile.hollow == id.is_empty() and (id.is_empty() or tile.texture != null),tag+" : portrait de l'unité choisie")
	check(not menu.shop_note.visible,tag+" : pied allégé, sans phrase")
	var name: String = "" if id.is_empty() else str(Shop.card(id).name)
	if state == "blocked":
		check(not menu.shop_pick.visible and tile.tooltip_text == "Option de boutique indisponible : vérifiez la progression.",tag+" : case bloquée, raison au survol")
	else:
		var hint: String = "Choisir l’unité de boutique" if state == "empty" else name+" · Choix fixé pendant la mission"+("\nAmélioration héroïque : +30 % de dégâts en Héroïque." if state == "boosted" else "")
		check(menu.shop_pick.visible and menu.shop_pick.tooltip_text == hint,tag+" : survol « %s »" % hint.replace("\n"," / "))
	if state != "blocked": # case cachée quand la progression est indisponible : rien à cliquer
		requests.clear();menu.shop_pick.pressed.emit()
		check(requests == [faction],tag+" : la case ouvre la boutique de la faction")
	requests.clear();menu.shop_button.pressed.emit()
	check(requests == [faction],tag+" : le bouton « Boutique » ouvre toujours la boutique")
	check(menu.army_portraits[4].visible == hero and menu.choice_marks[1].state == "hero",tag+" : cinquième case du héros, au laurier")
	check(norm(menu.choice_marks[1].plan()) == choice_plan("hero",menu.army_portraits[4].size),tag+" : dessin du laurier")

# ---------------------------------------------------------------- export
## Le script des repères et les seize icônes du lot 5B figurent dans les trois listes d'export.
func verify_export_lists() -> void:
	var root_path: String = ProjectSettings.globalize_path("res://")
	var presets: String = FileAccess.get_file_as_string(root_path.path_join("export_presets.cfg"))
	var script: String = FileAccess.get_file_as_string(root_path.path_join("Exporter_Windows.ps1"))
	var sources: String = FileAccess.get_file_as_string(root_path.path_join("tests/export_sources.py"))
	var items: Array[String] = ["scripts/menu_marks.gd"]
	for name in ["alliance_48","horde_48","talent_24","xp_24","choisie_24","heroique_16"]+Array(BIOMES.map(func(biome): return "biome_%s_24" % biome)): items.append("assets/ui/icons/%s.png" % name)
	check(items.size() == 17,"Export : 17 fichiers")
	for item in items:
		check(presets.contains("\"res://"+item+"\""),"export_presets.cfg déclare "+item)
		for path in ([item] if item.ends_with(".gd") else [item,item+".import"]):
			check(script.contains("'"+path.replace("/","\\")+"'"),"Exporter_Windows.ps1 déclare "+path)
			check(sources.contains("'"+path+"'"),"export_sources.py déclare "+path)
	reached.append("export")

# ---------------------------------------------------------------- dessin des repères
## Liste de dessin rendue comparable : images par leur chemin, police écartée (vérifiée à part), boîte par ses couleurs, rayon et contour.
func norm(plan: Array) -> Array:
	var out: Array = []
	for step in plan:
		var item: Array = step.duplicate()
		for index in range(item.size()):
			if item[index] is Texture2D: item[index] = item[index].resource_path
			elif item[index] is Font: item[index] = "police"
			elif item[index] is StyleBoxFlat: item[index] = [item[index].bg_color,item[index].border_color,item[index].corner_radius_top_left,item[index].border_width_left]
			elif item[index] is PackedVector2Array: item[index] = Array(item[index])
		out.append(item)
	return out

## Dessin attendu d'une ligne de chapitre, d'après la maquette ddeaebbc.
func chapter_plan(number: int, state: String, wins: Array) -> Array:
	var steps: Array = [["texture","res://assets/ui/icons/biome_%s_24.png" % BIOMES[(number-1)/2],Vector2(10,5),Color(1,1,1,1.0 if state == "ready" else 0.62)],
		["text","police",Vector2(42,16),"Chapitre %d" % number,13,Color("e1e6d5")]]
	if state == "ready":
		for index in range(10):
			var won: bool = index < wins.size() and bool(wins[index])
			steps.append(["rect",Rect2(Vector2(43+9*index,23),Vector2(7,5)),Color("90ba9d") if won else Color("668575"),won,-1.0 if won else 1.0])
	elif state == "unknown":
		steps.append(["line",Vector2(43,25),Vector2(54,25),Color("c2b18c"),1.0,false])
	else:
		steps.append(["texture","res://assets/ui/campaign/%s_12.png" % ("cadenas" if state == "locked" else "sablier"),Vector2(42,19),Color.WHITE])
	return steps

## Dessin attendu d'une case du pied de campagne, d'après la maquette 4d993c42.
func choice_plan(state: String, area: Vector2) -> Array:
	var fills: Dictionary = {"empty":"152f26","blocked":"161e1a"} # sinon transparent (Color.TRANSPARENT)
	var edges: Dictionary = {"empty":"87b4a1","blocked":"46554b","hero":"cda76b","chosen":"7fb7a0","boosted":"7fb7a0"}
	var steps: Array = [["style",[Color(fills.get(state,"ffffff00")),Color(edges[state]),5,1],Rect2(Vector2.ZERO,area)]]
	match state:
		"empty":
			steps.append_array([["line",Vector2(15,22),Vector2(27,22),Color("c4e0c3"),2.4,true],["line",Vector2(21,16),Vector2(21,28),Color("c4e0c3"),2.4,true]])
		"blocked":
			steps.append(["texture","res://assets/ui/campaign/cadenas_12.png",Vector2(15,16),Color("a7b3a5")])
		"hero":
			steps.append_array([["circle",Vector2(34,35),8.0,Color("263328"),true,-1.0],["texture","res://assets/ui/campaign/laurier_heroique_16.png",Vector2(26,27),Color.WHITE]])
		"boosted":
			steps.append_array([["circle",Vector2(34,35),8.5,Color("283329"),true,-1.0],["texture","res://assets/ui/icons/heroique_16.png",Vector2(26,27),Color.WHITE]])
		_:
			steps.append_array([["circle",Vector2(34,35),7.5,Color("132d26"),true,-1.0],["circle",Vector2(34,35),6.5,Color("b1d5aa"),false,1.0],
				["polyline",[Vector2(30.5,35),Vector2(33.1,37.4),Vector2(37.4,32.7)],Color("dcf3bb"),1.55]])
	return steps

## Un repère se redessine quand son état change, et seulement alors.
func verify_redraw() -> void:
	var holder := Control.new();root.add_child(holder)
	var chapter = Marks.ChapterMark.new();chapter.size = CHAPTER_BUTTON;holder.add_child(chapter)
	var choice = Marks.ChoiceMark.new();choice.size = SHOP_TILE.size;holder.add_child(choice)
	var counts: Array = [0,0]
	chapter.draw.connect(func() -> void: counts[0] += 1);choice.draw.connect(func() -> void: counts[1] += 1)
	await process_frame;await process_frame
	counts[0] = 0;counts[1] = 0
	chapter.show_chapter(3,"ready",[true,false]);choice.show_state("empty");await process_frame
	check(counts == [1,1],"Repères redessinés quand leur état change (%s)" % str(counts))
	chapter.show_chapter(3,"ready",[true,false]);choice.show_state("empty");await process_frame
	check(counts == [1,1],"Repères inchangés sans nouvel état (%s)" % str(counts))
	chapter.show_chapter(3,"ready",[true,true]);choice.show_state("chosen");await process_frame
	check(counts == [2,2],"Repères redessinés quand une mission est réussie ou l'unité choisie (%s)" % str(counts))
	chapter.show_chapter(3,"locked",[]);choice.show_state("blocked");await process_frame
	check(counts == [3,3],"Repères redessinés quand la difficulté ou le profil se ferme (%s)" % str(counts))
	holder.free();await process_frame
	reached.append("redessin")
