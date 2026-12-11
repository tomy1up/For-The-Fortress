extends SceneTree
## Détail d'une offre de bonus (v0.313) : cinq maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026.
## - Pictogrammes (e7e3fd30) : la bande de la carte à côté du titre de la fiche, 20 px après le titre mesuré, 2 px plus bas.
## - Effets sur les défenseurs (d6132c0b) : une ligne par défenseur, portrait, nom, valeurs avant et après (vert : avantage, corail : contrepartie).
## - Prix (6abb1d1b) : recrutement et améliorations côte à côte, portrait par recrue, « Achats déjà payés inchangés. ».
## - PV de la forteresse (c4c22ce5) : deux jauges sur une échelle commune, avant et après le choix.
## - Or de combat (1d671b4d) : cartouche du solde, du versement et du nouveau solde (Trésor de guerre, Fortune royale).
## Valeurs écrites telles quelles d'après les maquettes. Rendu seulement : la partie ne change pas.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const Sheet = preload("res://scripts/offer_sheet.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
const UPGRADES := ["Niveau 2","Niveau 3","Spécialisation"]
const PAID_CODES := [41,58] # Trésor de guerre, Fortune royale
const PRICE_CODES := [9,10,22,49,58,72] # Ateliers efficaces, Recrutement organisé, Marché noir, Levée en masse, Fortune royale, Arsenal royal
const GAUGE_CODES := [8,19,23,56] # Maçonnerie renforcée, Pari risqué, Forteresse blindée, Forteresse imprenable
## v0.314 : encarts seuls (Réparations, Intérêts, Herse, Dernier souffle, Muraille vivante) et encart du Pacte de sang au-dessus des lignes,
## vérifiés en détail par `test_offer_sheet_v314.gd` ; ici, leur place dans la fiche.
const Cartouches = preload("res://scripts/offer_cartouches.gd")
const CARTOUCHE_CODES := [40,42,46,52,70]
## v0.315 : aperçus sur la miniature, vérifiés en détail par `test_offer_sheet_v315.gd` ; ici, leur place dans la fiche.
## Seuls : Dernier rempart, Embuscade, Forge ardente, Dernier carré ; Promotion et Ascension au-dessus des lignes des défenseurs.
const OfferMaps = preload("res://scripts/offer_maps.gd")
const MAP_CODES := [28,29,62,74]
const LEVEL_CODES := [43,54]
## Exemples calculés par le jeu (v0.316) : Premier sang, Coup de grâce, Perce-armures, Chasseur et Prime des champions, Exécution.
const OfferExamples = preload("res://scripts/offer_examples.gd")
const EXAMPLE_CODES := [30,31,69,60,61,44]
## Bonus de dégâts qui grandissent (v0.317), vérifiés en détail par `test_offer_sheet_v317.gd` : Moral montant seul,
## Frénésie sanguinaire et Rage du désespoir au-dessus des lignes des défenseurs.
const OfferGrowth = preload("res://scripts/offer_growth.gd")
const GROWTH_ALONE := [32]
const GROWTH_ABOVE := [55,48]
## Placement et composition de la défense (v0.318), vérifiés en détail par `test_offer_sheet_v318.gd` : Formation serrée et Francs-tireurs sur la miniature,
## lignes des défenseurs concernés en dessous ; Armée variée, Doctrine unique et Supériorité numérique au-dessus des lignes des défenseurs.
const OfferDeployment = preload("res://scripts/offer_deployment.gd")
## Ennemis visés et ralentis (v0.319), vérifiés en détail par `test_offer_sheet_v319.gd` : liste des ennemis prévus seule (R-34, R-35, R-46) ou au-dessus
## des lignes des défenseurs (R-12), frise du premier tir seule (R-40, R-60).
const OfferEnemies = preload("res://scripts/offer_enemies.gd")
const OfferSeal = preload("res://scripts/offer_seal.gd")
const PLACEMENT_CODES := [25,26]
const COMPOSITION_CODES := [27,67,68]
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
	verify_static()
	verify_names()
	for side in range(2):
		await verify_strip(side)
		verify_sweep(side)
		verify_prices(side)
		verify_gold(side)
		verify_gauges(side)
		await verify_rebuild(side)
		verify_acquired(side)
	await verify_wheel()
	for key in ["seal_rows","seal_alone","rows","prices","paid","gauges","gauges_rows","gauges_text","text_only","wrapped_name","price_five","kept","rebuilt","wheel","text_lines","level_first","acquired_cleared","cartouche","pact_rows","pact_text","map_alone","levels_rows","levels_none","example_alone","growth_alone","growth_rows","growth_text","placement_none","placement_rows","composition_rows","composition_text","enemy_alone","aimed_rows"]:
		check(tally.get(key,0) > 0,"Cas rencontré : "+key)
	print("Cas rencontrés : ",tally)
	print("OFFER_SHEET_V313_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
## Choix d'un bonus à la vague 4, sur le Gué en Héroïque, avec `defenders` (types relatifs à la faction, niveau voulu).
func scene(side: int, defenders: Array = [], gold: int = 85, hp: int = 12, auxiliary: int = -1, heroic: bool = false) -> Node:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	var m := Model.new()
	check(m.configure_difficulty(1),"Héroïque")
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	if auxiliary >= 0: m.auxiliary_type = auxiliary
	m.heroic_unit_enabled = heroic
	m.gold = 100000
	for slot in range(defenders.size()):
		var entry: Array = defenders[slot]
		check(m.buy(slot,(0 if side == 0 else 3)+int(entry[0])),"Achat du défenseur %d" % slot)
		for step in range(int(entry[1])-1): check(m.upgrade(slot,0 if step == 2 else -1),"Amélioration du défenseur %d" % slot)
	m.gold = gold
	m.fortress_hp = hp
	m.wave = 4
	m.phase = "bonus"
	return s

## Propose `code` dans la carte `cell` parmi trois offres.
func offer(s: Node, code: int, cell: int = 0) -> void:
	var m = s.model
	var options: Array[int] = [code,(code+1)%75,(code+2)%75]
	m.bonus_offer.assign([options[(3-cell)%3],options[(4-cell)%3],options[(5-cell)%3]])
	m.heroic_choice = code >= 60

## Ouvre la fiche de `code`, placé dans la carte `cell` parmi trois offres.
func open(s: Node, code: int, cell: int = 0) -> void:
	offer(s,code,cell)
	s._update_bonus_panel()
	s._open_bonus_details(cell)

func width(item: Label, text: String, size: int) -> float:
	return item.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

## Hauteur attendue d'un texte à la ligne : ses lignes (hauteur réelle, police de repli comprise pour « → »), 3 px d'interligne (thème par défaut).
func text_tall(item: Label) -> float:
	var lines: int = item.get_line_count()
	return lines*item.get_line_height()+(lines-1)*3.0

## Libellé construit comme `_label` : la taille, posée avant la police, peut être portée à celle du texte en police par défaut (16 px).
func label_ok(item: Node, text: String, point: Vector2, extent: Vector2, font: int, ink: Color) -> bool:
	if not item is Label: return false
	var face: Font = item.get_theme_font("font")
	var natural := Vector2(maxf(width(item,text,16),width(item,text,font_of(item)))+1.0,maxf(face.get_height(16),face.get_height(font_of(item)))*maxi(1,item.get_line_count())+2.0)
	var sized: bool = item.size.x >= extent.x-0.01 and item.size.y >= extent.y-0.01 and item.size.x <= maxf(extent.x,natural.x)+0.01 and item.size.y <= maxf(extent.y,natural.y)
	return item.text == text and item.position.is_equal_approx(point) and sized and item.get_theme_font_size("font_size") == font \
		and item.get_theme_color("font_color") == ink and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func font_of(item: Label) -> int:
	return item.get_theme_font_size("font_size")

func flat_ok(item: Node, color: Color, border: Color = Color(0,0,0,0)) -> bool:
	if not item is Panel: return false
	var style: StyleBoxFlat = item.get_theme_stylebox("panel") as StyleBoxFlat
	var width_ok: bool = style != null and (style.border_width_left == (1 if border.a > 0 else 0)) and style.border_width_top == style.border_width_left and style.border_width_bottom == style.border_width_left and style.border_width_right == style.border_width_left
	return width_ok and style.bg_color == color and (border.a == 0 or style.border_color == border) and style.corner_radius_top_left == 4 and style.corner_radius_bottom_right == 4 and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func picture_ok(item: Node, area: Rect2, icon: String) -> bool:
	return item is TextureRect and item.position == area.position and item.size == area.size and item.texture == Portraits.icon(icon) and item.texture != null and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func all_ignore(node: Node) -> bool:
	for child in node.get_children():
		if child is Control and child.mouse_filter != Control.MOUSE_FILTER_IGNORE: return false
		if not all_ignore(child): return false
	return true

func state_of(m) -> String:
	return JSON.stringify([m.gold,m.fortress_hp,m.max_hp,m.bonuses,m.defenders,m.bonus_offer,m.wave,m.phase,str(m.rng.state)])

func number(text: String) -> float:
	return text.replace(",",".").to_float()

# ---------------------------------------------------------------- constantes
func verify_constants() -> void:
	check(Sheet.STRIP_GAP == 20.0 and Sheet.STRIP_DROP == 2.0,"Pictogrammes : 20 px après le titre, 2 px plus bas")
	check(Sheet.TITLE_PRICES == "Prix des prochains achats" and Sheet.TITLE_GOLD == "Or de combat" and Sheet.PAID_NOTE == "Achats déjà payés inchangés.","Titres et rappel des achats")
	check(Sheet.PAID_NOTE_RECT == Rect2(636,202,416,24) and Sheet.PAID_NOTE_FONT == 14 and Sheet.PAID_NOTE_INK == Color("a8bdb0"),"Rappel des achats : (636, 202), 416 × 24, 14 px")
	check(Sheet.BETTER_INK == Color("c1dba3") and Sheet.WORSE_INK == Color("f5b09f") and Sheet.SAME_INK == Color("b1c5b9") and Sheet.ARROW_INK == Color("c7d0c4") and Sheet.LABEL_INK == Color("e0dbbf") and Sheet.CAPTION_INK == Color("d4c195") and Sheet.TILE_COLOR == Color("172e27"),"Encres des maquettes")
	check(Sheet.ROW_WIDTH == 988.0 and Sheet.ROW_HEIGHT == 58.0 and Sheet.ROW_GAP == 6.0 and Sheet.ROW_COLORS == ["172e27","142920"] and Sheet.ROW_PORTRAIT == Rect2(7,7,40,44) and Sheet.ROW_NAME == Rect2(56,8,194,42) and Sheet.ROW_NAME_FONT == 15,"Lignes : 988 × 58 au pas de 64, portrait 40 × 44, nom en 15 px")
	# Noms des défenseurs (v0.322, maquette 1671ac6e) : nom sur 194 px, valeurs à x = 258 au pas de 144 px, 140 px utiles par colonne.
	check(Sheet.METRIC_X == 258.0 and Sheet.METRIC_STEP == 144.0 and Sheet.METRIC_COLUMNS == 5 and Sheet.METRIC_LINE == 48.0 and Sheet.METRIC_TOP == 8.0 and Sheet.METRIC_WIDTH == 140.0,"Valeurs : à x = 258, pas de 144 px, cinq par rangée, 48 px par rangée")
	check(Sheet.METRIC_NAME_HEIGHT == 19.0 and Sheet.METRIC_NAME_FONT == 13 and Sheet.METRIC_VALUE_WIDTH == 140.0 and Sheet.METRIC_VALUE_HEIGHT == 23.0 and Sheet.METRIC_VALUE_FONT == 16 and Sheet.METRIC_ARROW == "  →  ","Valeurs : libellé en 13 px, chiffres en 16 px")
	check(Sheet.PARAGRAPH_FONT == 15 and Sheet.PARAGRAPH_INK == Color("bbcbbf") and Sheet.PARAGRAPH_SIZE == Vector2(994,100) and Sheet.PARAGRAPH_GAP == 14.0 and Sheet.SHEET_WIDTH == 994.0,"Paragraphes en 15 px, 14 px entre eux")
	check(Sheet.PRICE_COLUMN == 501.0 and Sheet.PRICE_TILE == Vector2(476,34) and Sheet.PRICE_ROWS_TOP == 29.0 and Sheet.PRICE_PITCH == 37.0 and Sheet.PRICE_PITCH_UNDER_GOLD == 35.0,"Prix : cadres de 476 × 34 au pas de 501 et 37 px (35 sous l'or)")
	check(Sheet.PRICE_ICON == 24.0 and Sheet.PRICE_HEADER_X == 34.0 and Sheet.PRICE_HEADER_SIZE == Vector2(445,24) and Sheet.PRICE_HEADER_FONT == 17 and Sheet.PRICE_PORTRAIT == Rect2(5,2,28,30),"Prix : en-têtes en 17 px, portraits 28 × 30")
	check(Sheet.PRICE_NAME == Rect2(38,6,235,24) and Sheet.PRICE_NAME_FONT == 15 and Sheet.PRICE_BEFORE == Rect2(275,5,50,25) and Sheet.PRICE_ARROW == Rect2(337,5,25,25) and Sheet.PRICE_AFTER == Rect2(371,5,96,25) and Sheet.PRICE_FONT == 16,"Prix : nom, avant, flèche, après")
	check(Sheet.PRICE_SECTIONS == [["Recrutement","prix_recrue_24"],["Améliorations","prix_amelioration_24"]] and Sheet.UPGRADE_NAMES == UPGRADES,"Prix : colonnes et paliers")
	check(Sheet.GOLD_HEIGHT == 36.0 and Sheet.GOLD_SPACE == 43.0 and Sheet.GOLD_ONLY_HEIGHT == 42.0 and Sheet.GOLD_ICON == Rect2(10,6,24,24) and Sheet.GOLD_TEXT_X == 44.0 and Sheet.GOLD_TEXT_Y == 7.0 and Sheet.GOLD_TEXT_HEIGHT == 23.0,"Or : cartouche de 36 px, pièces en (10, 6), textes à x = 44")
	check(Sheet.GOLD_FONT == 16 and Sheet.GOLD_TEXT_GAP == 14.0 and Sheet.GOLD_SIGN == Vector2(17,22) and Sheet.GOLD_SIGN_STEP == 29.0 and Sheet.GOLD_STYLE == ["252e24","70613e"] and Sheet.GOLD_PAID_INK == Color("f5d490"),"Or : 16 px, signes de 17 px, cadre brun")
	check(Sheet.GOLD_TEXTS == ["%d or en réserve","%d or","%d or après le choix"],"Or : textes du cartouche")
	check(Sheet.GAUGE_TILE == Vector2(307,65) and Sheet.GAUGE_STEP == 365.0 and Sheet.GAUGE_SPACE == 82.0 and Sheet.GAUGE_ICON == Rect2(11,10,24,24) and Sheet.GAUGE_CAPTION == Rect2(45,12,128,22) and Sheet.GAUGE_CAPTION_FONT == 15,"PV : cadres de 307 × 65, 82 px réservés")
	check(Sheet.GAUGE_CAPTIONS == ["Actuel","Après le choix"] and Sheet.GAUGE_COUNT == Rect2(178,10,116,28) and Sheet.GAUGE_COUNT_FONT == 18 and Sheet.GAUGE_TRACK == Rect2(12,46,282,7) and Sheet.GAUGE_TRACK_COLOR == Color("4a5c50") and Sheet.GAUGE_BEFORE_INK == Color("a7bf81"),"PV : légendes, compte en 18 px, jauge de 282 px")
	check(Sheet.GAUGE_ARROW == Rect2(329,18,32,26) and Sheet.GAUGE_ARROW_FONT == 21,"PV : flèche en 21 px")
	for name in ["prix_recrue_24","prix_amelioration_24","or_24","pv_24"]: check(Portraits.icon(name) != null,"Pictogramme %s présent" % name)

# ---------------------------------------------------------------- fiche construite directement
func verify_static() -> void:
	check(Sheet.build({},[],"Ce bonus est déjà actif.").sheet == null,"Bonus déjà actif : texte seul")
	var quiet: Dictionary = {"purchases":[{"type":0,"before":50,"after":50}],"upgrades":[{"before":50,"after":50}],"hp_before":10,"hp_after":10,"max_before":20,"max_after":20,"gold_before":5,"gold_after":5}
	check(Sheet.build(quiet,[],"Aucun défenseur actuel concerné.").sheet == null,"Rien qui change : texte seul")
	# Sept valeurs : seconde rangée à 48 px, ligne de 106 px ; sens favorable lu dans chaque valeur.
	var changes: Array = []
	for index in range(7): changes.append({"label":"V%d" % index,"before":"1","after":"2" if index%2 == 0 else "0,5","better":index%2 == 0})
	var built: Dictionary = Sheet.build(quiet,[{"slot":3,"type":0,"level":2,"branch":-1,"name":"Archer elfe","changes":changes}],"Cibles\n\nArcher elfe\n...")
	var sheet: Control = built.sheet
	check(sheet != null and built.title == "" and not built.note,"Lignes : titre ordinaire, sans rappel des achats")
	var row: Panel = sheet.get_child(1) if sheet != null and sheet.get_child_count() > 1 else null
	check(row != null and sheet.get_child(0) is Label and sheet.get_child(0).text == "Cibles" and row.position == Vector2(0,ceilf(row.get_theme_font("font").get_height(15))+14.0),"Paragraphe puis ligne, 14 px plus bas")
	if row != null:
		check(row.size == Vector2(988,106) and row.get_meta("slot") == 3 and row.get_child_count() == 2+21,"Sept valeurs : ligne de 106 px, 21 libellés")
		var sixth: Label = row.get_child(2+5*3)
		check(sixth.text == "V5" and sixth.position == Vector2(258,56),"Sixième valeur : seconde rangée, à (258, 56)")
		check(row.get_child(2+5*3+2).get_theme_color("font_color") == Sheet.WORSE_INK and row.get_child(2+4*3+2).get_theme_color("font_color") == Sheet.BETTER_INK,"Sens favorable de chaque valeur")
		check(sheet.custom_minimum_size == Vector2(994,row.position.y+106+6),"Hauteur : dernière ligne et son écart")
		sheet.free()
	# Or versé sans prix : cartouche seul, 42 px ; ligne d'or du texte retirée.
	var paid: Dictionary = quiet.duplicate(true);paid.gold_after = 105
	built = Sheet.build(paid,[],"Or : 5 → 105")
	check(built.sheet != null and built.title == Sheet.TITLE_GOLD and not built.note and built.sheet.get_child_count() == 1 and built.sheet.custom_minimum_size.y == 42.0,"Or seul : cartouche, 42 px, sans le texte « Or : »")
	if built.sheet != null: built.sheet.free()
	# PV sans défenseur : jauges puis le reste du texte à 82 px, sans « PV actuels ».
	var walls: Dictionary = quiet.duplicate(true);walls.hp_after = 14;walls.max_after = 24
	built = Sheet.build(walls,[],"PV actuels : 10 → 14\nPV maximum : 20 → 24\n\nEffet immédiat, sans soin automatique ensuite.")
	var rest: Label = built.sheet.get_child(built.sheet.get_child_count()-1) if built.sheet != null else null
	check(rest != null and rest.text == "Effet immédiat, sans soin automatique ensuite." and rest.position == Vector2(0,82) and rest.size.x == 994.0 and rest.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART,"PV : le reste du texte sous les jauges")
	check(built.sheet != null and built.sheet.custom_minimum_size.y == 82.0+rest.size.y,"PV : hauteur des jauges et du texte")
	if built.sheet != null:
		root.add_child(built.sheet)
		check(rest.get_line_count() == 1 and rest.size.y >= text_tall(rest),"PV : le texte tient dans sa hauteur une fois affiché")
		built.sheet.free()
	# Texte de plusieurs lignes : l'interligne compte dans la hauteur à faire défiler.
	built = Sheet.build(walls,[],"PV actuels : 10 → 14\n\nPremière ligne.\nDeuxième ligne.\n\nTroisième paragraphe.")
	rest = built.sheet.get_child(built.sheet.get_child_count()-1) if built.sheet != null else null
	if built.sheet != null: root.add_child(built.sheet)
	check(rest != null and rest.get_line_count() == 4 and built.sheet.custom_minimum_size.y == 82.0+rest.size.y and rest.size.y >= text_tall(rest) and text_tall(rest) == 4*22.0+3*3.0,"PV : hauteur de quatre lignes (dont la ligne vide) et de leurs interlignes")
	if built.sheet != null: built.sheet.free()
	# Paragraphe de deux lignes avant un défenseur : la ligne part 2 × 22 + 14 px plus bas.
	built = Sheet.build(quiet,[{"slot":1,"type":0,"level":1,"branch":-1,"name":"Archer elfe","changes":[{"label":"Portée","before":"4","after":"4,5","better":true}]}],"Condition\nseconde ligne\n\nArcher elfe\nPortée : 4 → 4,5")
	row = built.sheet.get_child(1) if built.sheet != null and built.sheet.get_child_count() > 1 else null
	check(row != null and row.has_meta("slot") and row.position == Vector2(0,2*22.0+14.0),"Paragraphe de deux lignes : ligne du défenseur à 58 px")
	if built.sheet != null: built.sheet.free()
	# Prix : dans une colonne qui change, un prix inchangé garde l'encre neutre ; une hausse seule suffit à montrer la colonne.
	var mixed: Dictionary = quiet.duplicate(true)
	mixed.purchases = [{"type":0,"before":50,"after":40},{"type":1,"before":75,"after":75}]
	mixed.upgrades = [{"before":50,"after":60},{"before":100,"after":100},{"before":150,"after":150}]
	built = Sheet.build(mixed,[],"Prochains achats")
	sheet = built.sheet
	var faces: Array = sheet.get_children().filter(func(child: Node) -> bool: return child is Panel) if sheet != null else []
	check(faces.size() == 5 and built.title == Sheet.TITLE_PRICES and built.note,"Prix : deux colonnes, dont celle d'une seule hausse")
	if faces.size() == 5:
		check([faces[0].get_child(3).get_theme_color("font_color"),faces[1].get_child(3).get_theme_color("font_color"),faces[2].get_child(3).get_theme_color("font_color"),faces[3].get_child(3).get_theme_color("font_color")] == [Sheet.BETTER_INK,Sheet.SAME_INK,Sheet.WORSE_INK,Sheet.SAME_INK],"Prix : baisse verte, inchangé neutre, hausse corail")
		check(faces[2].position.x == 501.0 and faces[2].get_child(0).text == "Niveau 2","Prix : colonne des améliorations à 501 px")
	if sheet != null: sheet.free()

## Noms des 50 défenseurs dans leur cadre de 194 × 42 (v0.322) : tous sur une ligne, jamais sur les valeurs ; un nom plus long passerait à la ligne.
func verify_names() -> void:
	var quiet: Dictionary = {"purchases":[],"upgrades":[],"gold_before":0,"gold_after":0}
	var wrapped: int = 0
	for type in range(Model.ROSTER.size()):
		var name: String = Model.ROSTER[type].get("short_name",Model.ROSTER[type].name)
		var built: Dictionary = Sheet.build(quiet,[{"slot":0,"type":type,"level":1,"branch":-1,"name":name,"changes":[{"label":"Portée","before":"3","after":"3,5","better":true}]}],name+"\nPortée : 3 → 3,5")
		root.add_child(built.sheet) # comme dans le jeu : construite hors de l'arbre, puis posée dans la zone d'aperçu
		var title: Label = built.sheet.get_child(0).get_child(1)
		var lines: int = title.get_line_count()
		# Depuis la v0.322 (maquette 1671ac6e), tous les noms tiennent sur une ligne dans le cadre de 194 × 42.
		var tall: float = lines*title.get_line_height()+(lines-1)*title.get_theme_constant("line_spacing")
		check(title.text == name and title.size.x == 194.0 and title.size.y == maxf(42.0,tall) and title.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART,"%s : cadre de 194 × %d" % [name,int(title.size.y)])
		check(lines == 1 and width(title,name,15) <= 194.0 and title.position.y+tall <= Sheet.ROW_HEIGHT-2.0,"%s : une ligne de %.1f px dans la ligne" % [name,title.get_line_height()])
		check(title.position.x+title.size.x <= Sheet.METRIC_X,"%s : nom avant les valeurs" % name)
		check(width(title,str(Model.ROSTER[type].name),15) <= Sheet.PRICE_NAME.size.x,"%s : nom complet dans le cadre des prix" % name)
		if lines == 2: wrapped += 1;note("wrapped_name")
		built.sheet.free()
	check(wrapped == 0,"Aucun nom sur deux lignes depuis la v0.322 (%d)" % wrapped)
	# Un nom plus long que 194 px passerait encore à la ligne, dans sa ligne de 58 px.
	var long_name := "Chef de guerre vétéran des Cendres"
	var long_built: Dictionary = Sheet.build(quiet,[{"slot":0,"type":0,"level":1,"branch":-1,"name":long_name,"changes":[{"label":"Portée","before":"3","after":"3,5","better":true}]}],long_name+"\nPortée : 3 → 3,5")
	root.add_child(long_built.sheet)
	var long_title: Label = long_built.sheet.get_child(0).get_child(1)
	var long_tall: float = 2*long_title.get_line_height()+long_title.get_theme_constant("line_spacing")
	check(width(long_title,long_name,15) > 194.0 and long_title.get_line_count() == 2 and long_title.size == Vector2(194.0,maxf(42.0,long_tall)) and long_title.position.y+long_tall <= Sheet.ROW_HEIGHT-2.0,"Nom de plus de 194 px : deux lignes dans la ligne")
	note("wrapped_name")
	long_built.sheet.free()

# ---------------------------------------------------------------- pictogrammes
func verify_strip(side: int) -> void:
	var s = scene(side,[[0,1]])
	var strip = s.bonus_detail_strip
	check(strip.get_parent() == s.bonus_body and not strip.visible and s.bonus_paid_note.get_parent() == s.bonus_body,"Faction %d : bande et rappel dans la fiche, cachés hors fiche" % side)
	check(label_ok(s.bonus_paid_note,"Achats déjà payés inchangés.",Vector2(636,202),Vector2(416,24),14,Color("a8bdb0")) and s.bonus_paid_note.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT,"Rappel des achats aligné à droite")
	for code in range(Model.Campaign.BONUSES.size()):
		var cell: int = code%3
		open(s,code,cell)
		var key: String = Model.Campaign.BONUSES[code].code
		var title: Label = s.bonus_title
		var measured: float = width(title,title.text,26)
		check(title.text == Model.Campaign.BONUSES[code].name and strip.visible and strip.code == key and strip.faction == side and strip.offer,"%s : bande de l'offre dans sa fiche" % key)
		check(strip.position == title.position+Vector2(ceilf(measured)+20.0,2.0),"%s : 20 px après le titre, 2 px plus bas" % key)
		check(not strip.names().is_empty() and strip.names() == s.bonus_icon_strips[cell].names(),"%s : mêmes pictogrammes que la carte" % key)
		for name in strip.names(): check(Portraits.icon(name) != null,"%s : image %s" % [key,name])
		var bounds := Rect2(strip.position,strip.size)
		check(bounds.position.x >= 28.0 and bounds.end.x <= 1052.0 and bounds.end.y < s.bonus_descriptions[cell].position.y,"%s : bande dans la fiche, au-dessus de la description" % key)
		check(not s.bonus_icon_strips[cell].is_visible_in_tree() and not s.bonus_cards[cell].visible,"%s : carte et sa bande cachées" % key)
		check(not s.bonus_detail_state.visible,"%s : pas d'état de bonus acquis dans une offre" % key)
		if code%25 == 0:
			s._close_bonus_details()
			await process_frame
			check(not strip.visible and root.gui_get_focus_owner() == s.bonus_detail_buttons[cell],"%s : bande cachée au retour, focus sur la carte" % key)
	s._close_bonus_details()
	check(not strip.visible and not s.bonus_paid_note.visible,"Liste des offres : ni bande ni rappel")
	s.free()

# ---------------------------------------------------------------- toutes les offres
func verify_sweep(side: int) -> void:
	for defense in [[],[[0,1],[1,1],[2,1]],[[0,2],[1,3],[2,4],[0,1],[1,2],[2,1]]]:
		for hp in [2,12]:
			var s = scene(side,defense,85,hp,-1,true)
			for code in range(Model.Campaign.BONUSES.size()):
				offer(s,code,code%3)
				var before: String = state_of(s.model)
				open(s,code,code%3)
				expect_offer(s,code%3,code,"Faction %d, %d défenseurs, %d PV, %s" % [side,defense.size(),hp,Model.Campaign.BONUSES[code].code])
				check(state_of(s.model) == before,"%s : lecture seule" % Model.Campaign.BONUSES[code].code)
			s.free()

## Fiche ouverte de `code` dans la carte `cell` : parties attendues d'après l'aperçu du modèle.
func expect_offer(s: Node, cell: int, code: int, tag: String) -> void:
	var m = s.model
	var preview: Dictionary = m.bonus_preview(code)
	var text: String = Main._tie_percent(s._bonus_impact_text(code))
	var units: Array = s.impact_units.duplicate(true)
	var slots: Array = s.impact_slots.duplicate()
	var paid: bool = int(preview.gold_after) > int(preview.gold_before)
	var recruits: bool = preview.purchases.any(func(v: Dictionary) -> bool: return v.before != v.after)
	var upgrades: bool = preview.upgrades.any(func(v: Dictionary) -> bool: return v.before != v.after)
	var gauges: bool = preview.hp_before != preview.hp_after or preview.max_before != preview.max_after
	check(paid == (code in PAID_CODES) and (recruits or upgrades) == (code in PRICE_CODES) and gauges == (code in GAUGE_CODES),"%s : or, prix et PV attendus" % tag)
	var sheet: Control = s.bonus_sheets[cell]
	var scroller: ScrollContainer = s.bonus_impact_scrollers[cell]
	check(s.bonus_impacts[cell].text == text,"%s : texte de l'aperçu gardé" % tag)
	if code in CARTOUCHE_CODES:
		var facts: Dictionary = Cartouches.facts(code,m)
		check(sheet != null and sheet.get_parent() == scroller and not s.bonus_impacts[cell].visible and all_ignore(sheet) and sheet.get_child_count() == (3 if code == Model.B_LASTSTAND else 1),"%s : encart seul à la place du texte" % tag)
		check(s.bonus_impact_titles[cell].text == Cartouches.TITLES[facts.kind] and not s.bonus_paid_note.visible,"%s : titre de l'encart" % tag)
		note("cartouche")
		return
	if code in MAP_CODES:
		var values: Dictionary = OfferMaps.facts(code,m)
		var buttons: int = 0
		for child in sheet.get_children() if sheet != null else []:
			if child is Button: buttons += 1
		var expected: int = (1 if int(values.get("target",-1)) < 0 else 2) if values.kind == OfferMaps.FORGE else 3+buttons
		check(sheet != null and sheet.get_parent() == scroller and not s.bonus_impacts[cell].visible and sheet.get_child_count() == expected and sheet.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : aperçu seul à la place du texte" % tag)
		check(s.bonus_impact_titles[cell].text == OfferMaps.TITLES[values.kind] and not s.bonus_paid_note.visible,"%s : titre de l'aperçu" % tag)
		note("map_alone")
		return
	if code in EXAMPLE_CODES:
		var example: Dictionary = OfferExamples.facts(code,m)
		check(sheet != null and sheet.get_parent() == scroller and not s.bonus_impacts[cell].visible and all_ignore(sheet) and sheet.get_child_count() == (4 if code == Model.B_EXECUTE else 2),"%s : exemples seuls à la place du texte" % tag)
		check(s.bonus_impact_titles[cell].text == OfferExamples.TITLES[example.kind] and not s.bonus_paid_note.visible,"%s : titre des exemples" % tag)
		note("example_alone")
		return
	if code in GROWTH_ALONE:
		var growth: Dictionary = OfferGrowth.facts(code,m)
		check(sheet != null and sheet.get_parent() == scroller and not s.bonus_impacts[cell].visible and all_ignore(sheet) and sheet.get_child_count() == growth.waves.size()+2,"%s : frise seule à la place du texte" % tag)
		check(s.bonus_impact_titles[cell].text == OfferGrowth.TITLES[growth.kind] and not s.bonus_paid_note.visible,"%s : titre de la frise" % tag)
		note("growth_alone")
		return
	var enemy: Dictionary = OfferEnemies.facts(code,m) if code in OfferEnemies.CODES else {}
	if str(enemy.get("kind","")) in OfferEnemies.ALONE:
		# Ennemis visés (R-34, R-35, R-46 : en-tête, pictogramme, une carte par ennemi ou la phrase sans ennemi) et frise du premier tir (R-40 ; R-60 : portrait, nom
		# et durées par défenseur qui ralentit, puis l'allongement), v0.319 : à la place du texte.
		var slowed: int = enemy.get("units",[]).size()
		# Hiver éternel (H-05, v0.320) : trois bandes de distance et la note sur les champions.
		var expected: int = (2+maxi(1,enemy.enemies.size())) if enemy.kind == OfferEnemies.TARGETS else 4 if enemy.kind == OfferEnemies.WINTER else 1 if code != Model.B_STASIS else 1+2*slowed+1
		check(sheet != null and sheet.get_parent() == scroller and not s.bonus_impacts[cell].visible and all_ignore(sheet) and sheet.get_child_count() == expected,"%s : aperçu des ennemis seul à la place du texte" % tag)
		check(s.bonus_impact_titles[cell].text == OfferEnemies.TITLES[enemy.kind] and not s.bonus_paid_note.visible,"%s : titre de l'aperçu des ennemis" % tag)
		note("enemy_alone")
		return
	if code == Model.H_SEAL:
		# Sceau des anciens (v0.322) : cadres des rappels et du gain, affixe du biome, puis les lignes des défenseurs (détail vérifié par test_mock_ups_v322).
		var seal: Dictionary = OfferSeal.facts(code,m)
		var tiles: int = int(not str(seal.affix).is_empty())+int(int(seal.attacker) >= 0)+int(int(seal.gain) > 0)
		var rows: Array = sheet.get_children().filter(func(child: Node) -> bool: return child is Panel and child.has_meta("slot")) if sheet != null else []
		check(sheet != null and sheet.get_parent() == scroller and not s.bonus_impacts[cell].visible and all_ignore(sheet) and rows.size() == units.size() and sheet.get_child_count() == tiles+rows.size()+(0 if str(seal.native).is_empty() else 2),"%s : fiche du Sceau à la place du texte" % tag)
		check(s.bonus_impact_titles[cell].text == OfferSeal.TITLE and not s.bonus_paid_note.visible,"%s : titre de la fiche du Sceau" % tag)
		note("seal_rows" if not rows.is_empty() else "seal_alone")
		return
	var aimed: bool = str(enemy.get("kind","")) == OfferEnemies.DAMAGE_TARGETS
	var aimed_count: int = enemy.enemies.size() if aimed else 0
	var levels: bool = code in LEVEL_CODES
	var targets: int = OfferMaps.facts(code,m).targets.size() if levels else 0
	if levels and targets == 0:
		check(sheet != null and sheet.get_parent() == scroller and not s.bonus_impacts[cell].visible and sheet.get_child_count() == 1 and all_ignore(sheet) and units.is_empty(),"%s : explication seule, sans bénéficiaire" % tag)
		check(s.bonus_impact_titles[cell].text == "Aucun défenseur éligible","%s : titre sans bénéficiaire" % tag)
		note("levels_none")
		return
	var placed: bool = code in PLACEMENT_CODES
	var beneficiaries: int = OfferDeployment.facts(code,m).targets.size() if placed else 0
	if placed and beneficiaries == 0:
		# Formation serrée et Francs-tireurs sans bénéficiaire (v0.318) : la miniature et ses trois libellés, sans texte ni ligne.
		check(sheet != null and sheet.get_parent() == scroller and not s.bonus_impacts[cell].visible and sheet.get_child_count() == 4 and all_ignore(sheet) and units.is_empty(),"%s : miniature seule, sans bénéficiaire" % tag)
		check(s.bonus_impact_titles[cell].text == OfferDeployment.TITLES[OfferDeployment.PLACEMENT] and not s.bonus_paid_note.visible,"%s : titre du placement" % tag)
		note("placement_none")
		return
	var pact: bool = code == Model.H_PACT
	var above: bool = code in GROWTH_ABOVE
	var bloodlust: bool = code == Model.B_BLOODLUST
	var composed: bool = code in COMPOSITION_CODES
	var groups: int = OfferDeployment.facts(code,m).groups.size() if composed else 0
	if not (paid or recruits or upgrades or gauges or pact or above or placed or composed or aimed or levels or not units.is_empty()):
		check(sheet == null and s.bonus_impacts[cell].visible and s.bonus_impact_titles[cell].text == "Avec votre défense actuelle" and not s.bonus_paid_note.visible,"%s : texte seul" % tag)
		note("text_only")
		return
	check(sheet != null and sheet.get_parent() == scroller and not s.bonus_impacts[cell].visible and all_ignore(sheet) and sheet.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : fiche à la place du texte, souris laissée au défilement" % tag)
	if sheet == null: return
	check(s.bonus_impact_titles[cell].text == ("Or de combat" if paid else "Prix des prochains achats" if recruits or upgrades else OfferMaps.levels_title(OfferMaps.facts(code,m)) if levels else OfferDeployment.TITLES[OfferDeployment.PLACEMENT] if placed else OfferDeployment.TITLES[OfferDeployment.COMPOSITION] if composed else OfferEnemies.TITLES[OfferEnemies.DAMAGE_TARGETS] if aimed else "Avec votre défense actuelle"),"%s : titre de la zone" % tag)
	check(s.bonus_paid_note.visible == (recruits or upgrades),"%s : rappel des achats seulement avec les prix" % tag)
	var children: Array = sheet.get_children()
	var top: float = 0.0
	if paid:
		expect_receipt(children[0],int(preview.gold_before),int(preview.gold_after),tag)
		top = 43.0
		note("paid")
	if recruits or upgrades:
		expect_prices(sheet,preview,top,recruits,upgrades,35.0 if paid else 37.0,tag)
		note("prices")
		return
	if paid:
		check(children.size() == 1 and sheet.custom_minimum_size.y == 42.0,"%s : cartouche seul" % tag)
		return
	if gauges:
		expect_gauges(children,preview,tag)
		top = 82.0
		note("gauges")
	var paragraphs: PackedStringArray = text.split("\n\n")
	var head: Array[String] = []
	for number in range(paragraphs.size()-units.size()):
		if not (gauges and paragraphs[number].begins_with("PV actuels : ")): head.append(paragraphs[number])
	check(not gauges or paragraphs[0].begins_with("PV actuels : "),"%s : PV en tête du texte" % tag)
	if pact:
		# Encart du Pacte de sang (v0.314) : 704 × 63 en haut, 82 px réservés avant les lignes ou le texte.
		check(children[0] is Panel and children[0].position == Vector2(0,top) and children[0].size == Vector2(704,63),"%s : encart du Pacte en tête" % tag)
		top += 82.0
		note("pact_rows" if not units.is_empty() else "pact_text")
	if above:
		# Frénésie sanguinaire (640 × 110, 124 px réservés) et Rage du désespoir (deux cadres de 446 × 110, flèche et rappel des soins, 155 px réservés), v0.317.
		check(children[0] is Panel and children[0].position == Vector2(0,top) and children[0].size == (Vector2(640,110) if bloodlust else Vector2(446,110)),"%s : encart en tête" % tag)
		top += 124.0 if bloodlust else 155.0
		note("growth_rows" if not units.is_empty() else "growth_text")
	if composed:
		# Armée variée, Doctrine unique et Supériorité numérique (v0.318) : en-tête, gain, règle et un cadre de 70 px par groupe (ou « Aucun défenseur déployé »), 157 px réservés.
		check(children[0] is TextureRect and children[0].position == Vector2(0,top) and children[5].position.y == top+(72.0 if groups > 0 else 82.0),"%s : composition en tête" % tag)
		top += 157.0
		note("composition_rows" if not units.is_empty() else "composition_text")
	if aimed:
		# Chasse aux colosses (v0.319) : en-tête, pictogramme, une carte de 315 × 55 px par ennemi prévu (ou la phrase sans ennemi), « Dégâts par défenseur »,
		# puis les lignes ou le texte 40 px sous la liste.
		var listed: float = 88.0 if aimed_count == 0 else 39.0+61.0*ceilf(aimed_count/3.0)
		check(children[0] is Label and children[0].position == Vector2.ZERO and children[2+maxi(1,aimed_count)] is Label and children[2+maxi(1,aimed_count)].position == Vector2(0,listed+8.0),"%s : ennemis visés en tête" % tag)
		top = listed+40.0
		note("aimed_rows" if not units.is_empty() else "aimed_text")
	if placed:
		# Formation serrée et Francs-tireurs (v0.318) : miniature, trois libellés, un portrait par bénéficiaire, la légende, puis les lignes des défenseurs à y = 278.
		check(children[0] is Control and children[0].position == Vector2.ZERO and children[0].size == Vector2(539,230) and children[4+beneficiaries] is Label and children[4+beneficiaries].position == Vector2(0,248),"%s : miniature et légende du placement" % tag)
		check(slots == OfferDeployment.facts(code,m).targets,"%s : lignes des bénéficiaires" % tag)
		top = 278.0
		note("placement_rows")
	if levels:
		# Promotion et Ascension (v0.315) : une ligne de 498 × 35 px par bénéficiaire, la miniature, la légende, puis les lignes des défenseurs à y = 278.
		check(children[targets] is Control and children[targets].position == Vector2(525,0) and children[targets+1] is Label and children[targets+1].position == Vector2(0,248),"%s : miniature et légende des niveaux" % tag)
		top = 278.0
		note("levels_rows")
	var others: Array = children.slice((3 if gauges else 0)+(1 if pact else 0)+((1 if bloodlust else 4) if above else 0)+(5+maxi(1,groups) if composed else 0)+(beneficiaries+5 if placed else 0)+(targets+2 if levels else 0)+(3+maxi(1,aimed_count) if aimed else 0))
	if units.is_empty():
		if gauges: note("gauges_text")
		if head.is_empty(): check(others.is_empty(),"%s : rien sous les jauges" % tag)
		else:
			var rest: Label = others[0] if others.size() == 1 else null
			check(rest != null and rest.text == "\n\n".join(head) and rest.position == Vector2(0,top) and rest.size.x == 994.0 and rest.get_theme_font_size("font_size") == 15 and rest.get_theme_color("font_color") == Color("bbcbbf"),"%s : reste du texte sous les jauges" % tag)
			# Fiche affichée : le cadre du texte, fixé hors de l'arbre, couvre ses lignes (au plus 2 px de trop par ligne) et la fiche le contient.
			if rest != null: check(sheet.custom_minimum_size == Vector2(994,top+rest.size.y) and rest.size.y >= text_tall(rest) and rest.size.y <= text_tall(rest)+2*rest.get_line_count(),"%s : hauteur du texte sous les jauges (%d px pour %d px de texte)" % [tag,int(rest.size.y),int(text_tall(rest))])
			if rest != null and rest.get_line_count() > 1: note("text_lines")
		return
	note("rows")
	if gauges: note("gauges_rows")
	check(others.size() == head.size()+units.size() and slots.size() == units.size(),"%s : %d paragraphe(s) puis %d ligne(s)" % [tag,head.size(),units.size()])
	if others.size() != head.size()+units.size(): return
	for number in range(head.size()):
		var paragraph: Label = others[number]
		check(label_ok(paragraph,head[number],Vector2(0,top),Vector2(994,100),15,Color("bbcbbf")),"%s : paragraphe %d" % [tag,number])
		check(paragraph.position.x+width(paragraph,head[number].split("\n")[0],15) <= 994.0,"%s : paragraphe dans la zone" % tag)
		top += ceilf(paragraph.get_theme_font("font").get_height(15))*head[number].split("\n").size()+14.0
	for rank in range(units.size()):
		var row: Panel = others[head.size()+rank]
		var unit: Dictionary = units[rank]
		var defender: Dictionary = m.defenders[slots[rank]]
		var count: int = unit.changes.size()
		check(flat_ok(row,Color(["172e27","142920"][rank%2])) and row.position == Vector2(0,top) and row.size == Vector2(988,58+48*floorf(float(count-1)/5.0)) and row.get_meta("slot") == slots[rank],"%s : ligne %d" % [tag,rank])
		var portrait = row.get_child(0)
		check(portrait is Portraits.Portrait and portrait.position == Vector2(7,7) and portrait.size == Vector2(40,44) and portrait.texture == Portraits.unit(defender.type) and portrait.badge == Portraits.badge_for(defender.level,defender.get("branch",-1)),"%s : portrait de la ligne %d" % [tag,rank])
		var name: String = Model.ROSTER[defender.type].get("short_name",Model.ROSTER[defender.type].name)
		check(label_ok(row.get_child(1),name,Vector2(56,8),Vector2(194,42),15,Color("e0dbbf")),"%s : nom de la ligne %d" % [tag,rank])
		check(row.get_child_count() == 2+3*count,"%s : trois libellés par valeur" % tag)
		var shown: PackedStringArray = [name]
		for index in range(count):
			var at := Vector2(258+144*(index%5),8+48*floorf(float(index)/5.0))
			var caption: Label = row.get_child(2+3*index)
			var lead: Label = row.get_child(3+3*index)
			var value: Label = row.get_child(4+3*index)
			var before: String = lead.text.trim_suffix("  →  ")
			var measured: float = width(lead,lead.text,16)
			check(label_ok(caption,caption.text,at,Vector2(140,19),13,Color("d4c195")) and width(caption,caption.text,13) <= 140.0,"%s : libellé %s" % [tag,caption.text])
			check(lead.text.ends_with("  →  ") and label_ok(lead,lead.text,at+Vector2(0,19),Vector2(140,23),16,Color("b1c5b9")),"%s : valeur avant de %s" % [tag,caption.text])
			var lower_better: bool = caption.text == "Intervalle (s)"
			var better: bool = number(value.text) < number(before) if lower_better else number(value.text) > number(before)
			if is_equal_approx(number(value.text),number(before)): note("same_shown")
			else: check(value.get_theme_color("font_color") == (Color("c1dba3") if better else Color("f5b09f")),"%s : %s %s → %s en %s" % [tag,caption.text,before,value.text,"vert" if better else "corail"])
			check(value.position.is_equal_approx(at+Vector2(measured,19)) and is_equal_approx(value.size.x,140.0-measured) and value.size.y >= 23.0 and value.get_theme_font_size("font_size") == 16,"%s : nouvelle valeur après la flèche, jusqu'au bout de sa case" % tag)
			check(measured+width(value,value.text,16) <= 140.0,"%s : %s tient dans sa case" % [tag,caption.text])
			if lower_better and better: note("interval_green")
			if not lower_better and not better: note("coral")
			shown.append("%s : %s → %s" % [caption.text,before,value.text])
			if caption.text == "Niveau":
				check(index == 0,"%s : « Niveau » en première valeur" % tag)
				note("level_first")
		check("\n".join(shown) == paragraphs[paragraphs.size()-units.size()+rank],"%s : la ligne %d dit la même chose que le texte" % [tag,rank])
		if count > 5: note("two_metric_lines")
		top += row.size.y+6.0
	check(sheet.custom_minimum_size == Vector2(994,top),"%s : hauteur de la fiche" % tag)

func expect_receipt(receipt: Node, before: int, after: int, tag: String) -> void:
	check(flat_ok(receipt,Color("252e24"),Color("70613e")) and receipt.position == Vector2.ZERO and receipt.size.y == 36.0,"%s : cartouche de l'or" % tag)
	check(picture_ok(receipt.get_child(0),Rect2(10,6,24,24),"or_24"),"%s : pièces du cartouche" % tag)
	var texts: Array[String] = ["%d or en réserve" % before,"%d or" % (after-before),"%d or après le choix" % after]
	var x: float = 44.0
	var at: int = 1
	for index in range(3):
		var item: Label = receipt.get_child(at)
		var measured: float = ceilf(width(item,texts[index],16))
		check(label_ok(item,texts[index],Vector2(x,7),Vector2(measured+2,23),16,Color("f5d490") if index == 1 else Color("e0dbbf")),"%s : « %s »" % [tag,texts[index]])
		x += measured+14.0
		at += 1
		if index < 2:
			check(label_ok(receipt.get_child(at),"+" if index == 0 else "→",Vector2(x,7),Vector2(17,22),16,Color("d4c195")),"%s : signe %d" % [tag,index])
			x += 29.0
			at += 1
	check(receipt.get_child_count() == 6 and receipt.size.x == x and x < 994.0,"%s : cartouche de %d px" % [tag,int(x)])

func expect_prices(sheet: Control, preview: Dictionary, top: float, recruits: bool, upgrades: bool, pitch: float, tag: String) -> void:
	var children: Array = sheet.get_children().filter(func(child: Node) -> bool: return not (child is Panel and child.size.y == 36.0))
	var at: int = 0
	var rows: int = 0
	for column in [0,1]:
		if (column == 0 and not recruits) or (column == 1 and not upgrades): continue
		var x: float = 501.0 if column == 1 and recruits else 0.0
		var entries: Array = preview.purchases if column == 0 else preview.upgrades
		var present: bool = at+2+entries.size() <= children.size()
		check(present,"%s : colonne %s présente" % [tag,["Recrutement","Améliorations"][column]])
		if not present: return
		check(picture_ok(children[at],Rect2(x,top,24,24),["prix_recrue_24","prix_amelioration_24"][column]) and label_ok(children[at+1],["Recrutement","Améliorations"][column],Vector2(x+34,top),Vector2(445,24),17,Color("e0dbbf")),"%s : en-tête %s" % [tag,["Recrutement","Améliorations"][column]])
		at += 2
		for index in range(entries.size()):
			var value: Dictionary = entries[index]
			var face: Panel = children[at]
			var name: String = str(Model.ROSTER[value.type].name) if column == 0 else UPGRADES[index]
			check(flat_ok(face,Color("172e27")) and face.position == Vector2(x,top+29+pitch*index) and face.size == Vector2(476,34),"%s : cadre du prix %s" % [tag,name])
			check(label_ok(face.get_child(0),name,Vector2(38,6),Vector2(235,24),15,Color("e0dbbf")) and width(face.get_child(0),name,15) <= 235.0,"%s : nom %s" % [tag,name])
			check(label_ok(face.get_child(1),str(value.before),Vector2(275,5),Vector2(50,25),16,Color("b1c5b9")) and face.get_child(1).horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT,"%s : prix actuel de %s" % [tag,name])
			check(label_ok(face.get_child(2),"→",Vector2(337,5),Vector2(25,25),16,Color("c7d0c4")),"%s : flèche de %s" % [tag,name])
			var ink := Color("c1dba3") if int(value.after) < int(value.before) else Color("f5b09f") if int(value.after) > int(value.before) else Color("b1c5b9")
			check(label_ok(face.get_child(3),"%d or" % int(value.after),Vector2(371,5),Vector2(96,25),16,ink),"%s : nouveau prix de %s" % [tag,name])
			if column == 0: check(face.get_child_count() == 5 and face.get_child(4) is Portraits.Portrait and face.get_child(4).position == Vector2(5,2) and face.get_child(4).size == Vector2(28,30) and face.get_child(4).texture == Portraits.unit(value.type) and face.get_child(4).badge == Portraits.badge_for(1,-1),"%s : portrait de %s" % [tag,name])
			else: check(face.get_child_count() == 4,"%s : pas de portrait pour %s" % [tag,name])
			at += 1
		rows = maxi(rows,entries.size())
	check(at == children.size() and sheet.custom_minimum_size.y == top+29+pitch*rows and sheet.custom_minimum_size.y <= 250.0,"%s : prix sans défilement (%d px)" % [tag,int(sheet.custom_minimum_size.y)])
	if preview.purchases.size() == 5 and recruits: note("price_five")

func expect_gauges(children: Array, preview: Dictionary, tag: String) -> void:
	var scale: int = maxi(preview.max_before,preview.max_after)
	var accents: Array[Color] = [Color("a7bf81"),Color("f5b09f") if preview.hp_after < preview.hp_before else Color("c1dba3")]
	var values: Array = [[preview.hp_before,preview.max_before],[preview.hp_after,preview.max_after]]
	for side in range(2):
		var box: Node = children[0 if side == 0 else 2]
		check(flat_ok(box,Color("172e27")) and box.position == Vector2(365.0*side,0) and box.size == Vector2(307,65),"%s : cadre des PV %d" % [tag,side])
		check(picture_ok(box.get_child(0),Rect2(11,10,24,24),"pv_24") and label_ok(box.get_child(1),["Actuel","Après le choix"][side],Vector2(45,12),Vector2(128,22),15,Color("d4c195")),"%s : légende des PV %d" % [tag,side])
		check(label_ok(box.get_child(2),"%d / %d PV" % values[side],Vector2(178,10),Vector2(116,28),18,accents[side]) and box.get_child(2).horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT,"%s : %d / %d PV" % [tag,values[side][0],values[side][1]])
		var track: ColorRect = box.get_child(3)
		var fill: ColorRect = box.get_child(4)
		check(track.position == Vector2(12,46) and track.size == Vector2(roundf(282.0*values[side][1]/scale),7) and track.color == Color("4a5c50") and track.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : fond de la jauge %d" % [tag,side])
		check(fill.position == Vector2(12,46) and fill.size == Vector2(roundf(282.0*values[side][0]/scale),7) and fill.color == accents[side] and fill.size.x <= track.size.x and track.size.x <= 282.0,"%s : jauge %d" % [tag,side])
	check(label_ok(children[1],"→",Vector2(329,18),Vector2(32,26),21,Color("c7d0c4")),"%s : flèche des PV" % tag)

# ---------------------------------------------------------------- prix, or, PV dans le jeu
func verify_prices(side: int) -> void:
	var alternatives: Array[int] = []
	for type in range(Model.ROSTER.size()):
		if not Shop.for_type(type).is_empty() and int(Shop.for_type(type).faction) == side: alternatives.append(type)
	check(not alternatives.is_empty(),"Faction %d : alternatives de boutique" % side)
	for auxiliary in alternatives:
		var s = scene(side,[[0,1]],85,12,auxiliary,true)
		for code in PRICE_CODES:
			open(s,code,0)
			var preview: Dictionary = s.model.bonus_preview(code)
			check(preview.purchases.size() == 5,"%s : cinq recrues (boutique %d, unité héroïque)" % [Model.Campaign.BONUSES[code].code,auxiliary])
			expect_offer(s,0,code,"Faction %d, boutique %d, %s" % [side,auxiliary,Model.Campaign.BONUSES[code].code])
		s.free()
	# Prix appliqués après le choix : ceux de la fiche.
	for code in PRICE_CODES:
		var s = scene(side,[[0,1]],85,12,alternatives[0],true)
		open(s,code,0)
		var preview: Dictionary = s.model.bonus_preview(code)
		s._choose_bonus(0)
		for purchase in preview.purchases: check(s.model.purchase_cost(purchase.type) == purchase.after,"%s : prix de recrue appliqué" % Model.Campaign.BONUSES[code].code)
		for step in range(3): check(s.model._discounted_cost(Model.Progression.UPGRADE_COSTS[step],9,s.model.bonuses) == preview.upgrades[step].after,"%s : prix d'amélioration appliqué" % Model.Campaign.BONUSES[code].code)
		check(s.model.gold == preview.gold_after,"%s : or après le choix" % Model.Campaign.BONUSES[code].code)
		s.free()

func verify_gold(side: int) -> void:
	for code in PAID_CODES:
		for gold in [0,85,1234567,999999999]:
			var s = scene(side,[],gold,12,-1,true)
			open(s,code,1)
			expect_offer(s,1,code,"Faction %d, %s, %d or" % [side,Model.Campaign.BONUSES[code].code,gold])
			var after: int = s.model.bonus_preview(code).gold_after
			s._choose_bonus(1)
			check(s.model.gold == after,"%s : solde annoncé après le choix" % Model.Campaign.BONUSES[code].code)
			s.free()

func verify_gauges(side: int) -> void:
	for code in GAUGE_CODES:
		for defense in [[],[[0,1],[2,3]]]:
			for hp in [1,2,12,20]:
				var s = scene(side,defense,85,hp)
				open(s,code,2)
				var preview: Dictionary = s.model.bonus_preview(code)
				expect_offer(s,2,code,"Faction %d, %s, %d PV, %d défenseurs" % [side,Model.Campaign.BONUSES[code].code,hp,defense.size()])
				s._choose_bonus(2)
				check([s.model.fortress_hp,s.model.max_hp] == [preview.hp_after,preview.max_after],"%s : PV annoncés après le choix" % Model.Campaign.BONUSES[code].code)
				s.free()

# ---------------------------------------------------------------- fiches gardées, refaites, retirées
func verify_rebuild(side: int) -> void:
	var s = scene(side,[[0,1],[1,1],[2,1]],85,12)
	open(s,Model.B_FRENZY,0)
	var first: Control = s.bonus_sheets[0]
	s._update_interface();s._update_interface()
	check(first != null and s.bonus_sheets[0] == first and first.get_parent() == s.bonus_impact_scrollers[0],"Faction %d : fiche gardée tant que rien ne change" % side)
	if s.bonus_sheets[0] == first: note("kept")
	s.model.fortress_hp = 7
	s._update_interface()
	var second: Control = s.bonus_sheets[0]
	check(second != null and second != first and first.get_parent() == null and first.is_queued_for_deletion() and s.bonus_impact_scrollers[0].get_children().filter(func(child: Node) -> bool: return child is Control and child != s.bonus_impacts[0]).size() == 1,"Faction %d : fiche refaite, l'ancienne retirée" % side)
	if second != first: note("rebuilt")
	s._close_bonus_details()
	if s.model.rerolls_available() > 0:
		s._reroll_bonus()
		check(s.bonus_sheets[0] != second and second.get_parent() == null,"Faction %d : relance, fiches refaites" % side)
		note("rerolled")
	await process_frame
	s.free()

func verify_acquired(side: int) -> void:
	var s = scene(side,[[0,1],[1,1]],85,12)
	# Fiches des trois offres d'abord : elles doivent disparaître avec les bonus acquis.
	for cell in range(3):
		open(s,[Model.B_FRENZY,41,8][cell],cell)
		s._close_bonus_details()
	check(range(3).all(func(cell: int) -> bool: return s.bonus_sheets[cell] != null),"Faction %d : trois fiches d'offre avant les bonus acquis" % side)
	s.model.phase = "wave"
	s.model.bonuses.assign([Model.B_FRENZY,Model.B_ROYAL,8])
	s._show_bonuses()
	for cell in range(3):
		s._open_bonus_details(cell)
		check(s.bonus_detail_index == cell and not s.bonus_detail_strip.visible and not s.bonus_paid_note.visible,"Faction %d : bonus acquis %d sans bande ni rappel" % [side,cell])
		check(s.bonus_sheets[cell] == null and s.bonus_impacts[cell].visible and s.bonus_impact_titles[cell].text == "Bénéficiaires","Faction %d : bonus acquis %d en texte" % [side,cell])
		check(s.bonus_impact_scrollers[cell].get_children().filter(func(child: Node) -> bool: return child is Control and child != s.bonus_impacts[cell]).is_empty(),"Faction %d : fiche de l'offre retirée du bonus acquis %d" % [side,cell])
		note("acquired_cleared")
	s.free()

# ---------------------------------------------------------------- défilement à la molette au-dessus des lignes
func verify_wheel() -> void:
	var s = scene(0,[[0,1],[1,1],[2,1],[0,2],[1,2],[2,2]],85,12)
	open(s,Model.B_FRENZY,0)
	await process_frame
	await process_frame
	var scroller: ScrollContainer = s.bonus_impact_scrollers[0]
	var sheet: Control = s.bonus_sheets[0]
	check(sheet != null and scroller.get_v_scroll_bar().visible,"Six défenseurs : la fiche défile")
	var row: Control = sheet.get_children().filter(func(child: Node) -> bool: return child.has_meta("slot"))[1]
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_WHEEL_DOWN
	event.pressed = true
	event.position = row.get_global_rect().get_center()
	event.global_position = event.position
	root.push_input(event)
	var release: InputEventMouseButton = event.duplicate()
	release.pressed = false
	root.push_input(release)
	await process_frame
	check(scroller.scroll_vertical > 0,"Molette au-dessus d'une ligne : la fiche défile (%d)" % scroller.scroll_vertical)
	if scroller.scroll_vertical > 0: note("wheel")
	s.free()
