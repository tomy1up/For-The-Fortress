extends SceneTree
## Comparatif de la boutique (v0.325) : habillage branché d'après les maquettes acceptées de Codex, réunies dans son atelier
## « cibles-comparatif-323 » : écarts chiffrés, lignes d'effets, pied d'état, navigation, comparaison au renfort choisi, jauges et cibles.
## Les attentes sont recalculées depuis le catalogue et le modèle de combat, avec quelques valeurs relevées dans les fiches de Codex.
## v0.326, atelier « duree-comparatif-323 » : repères de rayon et de rebond (93839c34), barres de dégâts par voisin (4bbac051),
## total de la durée et sa jauge (6e81cacb).
## v0.327, ateliers « trajet-comparatif-323 » à « choixfixe-comparatif-324 » : trajet de la cible, exemples de la marque, du butin, de l'aura
## et de la cible blessée, portraits des ennemis, position sur la route, paliers des vétérans, délai des explosions, rôles, talents communs,
## déblocage du renfort comparé, statut des recrues voisines, coche du renfort choisi près du portrait.
## Aucune attente d'image : le lanceur de tests arrête Godot après 120 images.

const ShopScreen = preload("res://scripts/shop_screen.gd")
const ShopComparison = preload("res://scripts/shop_comparison.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Model = preload("res://scripts/valley_model.gd")
const Portraits = preload("res://scripts/portraits.gd")
const ShopMarks = preload("res://scripts/shop_marks.gd")
const GAIN := ["244338","83bda5","daf4cb"]
const TRADEOFF := ["4a312e","d69988","ffcab8"]
const TALENTS := "Les talents de cette famille s’appliquent aux deux unités."
const TREE := Vector2(24,26) # ligne « Défenseurs du même arbre » (2 janvier 2027) : px ajoutés au panneau, puis au pied en plus du panneau
## Pictogrammes de rôle de l'atelier « roles-comparatif-324 », par type à partir de 6 (cd4fc758).
const ROLE_TAGS := "cadence degats rebond explosion portee degats cadence explosion prix_recrue brulure portee degats cadence explosion prix_recrue brulure cibles execution perce_armure si_rapides rebond execution perce_armure si_rapides ralentissement marque soutien ralentissement marque soutien butin si_pres_entree forteresse explosion_mort xp butin si_pres_entree forteresse explosion_mort xp"

var checks: int = 0
var failures: int = 0
var tally: Dictionary = {}

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func note(key: String) -> void:
	tally[key] = int(tally.get(key,0))+1

func _initialize() -> void: call_deferred("run")

func run() -> void:
	root.size = Vector2i(1280,800)
	verify_scales()
	for side in range(2):
		verify_details(side)
		await process_frame
		verify_footer(side)
		await process_frame
		verify_pairs(side)
		await process_frame
		verify_offers(side)
		await process_frame
		verify_navigation(side)
		await process_frame
	# Signalement de Codex (14 décembre 2026) : la coche détachée d'un profil sans renfort choisi est libérée avec la boutique.
	var fresh := open_shop(Profile.new(""),0)
	var detached: Control = fresh.chosen_check
	check(detached.get_parent() == null,"Coche détachée sans renfort choisi")
	fresh.free()
	check(not is_instance_valid(detached),"La coche détachée est libérée avec la boutique")
	for key in ["volatile","curse","slow","mark","loot","aura","wound","profiles","path","veterans","crowd","crowd_special","spread","spread_bounce","spread_special","bystander","bystander_special","curse_total","travel","ally_example","coins","health_pills","enemy_tiles","road","veteran_stages","delay","roles","common_family","separate_family","offer_owned","offer_locked","offer_buy","offer_coins","neighbour_status","neighbour_plain","delta_gain","delta_tradeoff",
			"pair","pair_self","pair_back","no_reference","nav_keys","nav_buttons","nav_pages","nav_ends","escape","requested_kept","requested_reset",
			"footer_blocked","footer_owned","footer_chosen","footer_heroic","footer_missions","footer_po","footer_buy","footer_full","same_tree"]:
		check(tally.get(key,0) > 0,"Cas rencontré : "+key)
	print("Cas rencontrés : ",tally)
	print("SHOP_COMPARISON_V325_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- aides
static func num(value: float) -> String: return str(value).trim_suffix(".0").replace(".",",")
static func signed(delta: float) -> String: return ("+" if delta > 0.0 else "−")+num(absf(delta))

func profile_with(side: int, wins: int, resource: int) -> Profile:
	var p := Profile.new("")
	p.data.serial = wins
	for number in range(1,wins+1): p.data.banks[side].mission_rewards[Catalogue.id_for(number)] = {"reward":0,"xp":0,"run_id":number}
	p.data.banks[side].resource = resource
	return p

func open_shop(p: Profile, side: int) -> ShopScreen:
	var shop := ShopScreen.new()
	root.add_child(shop)
	shop.open(p,side)
	return shop

## Ouvre le comparatif de la recrue `n` du catalogue comme le joueur : page, puis bouton Comparer.
func compare(shop: ShopScreen, n: int) -> Dictionary:
	if shop.comparison_overlay.visible: shop._close_comparison()
	shop.page = n/2;shop.refresh();shop._compare(n%2)
	return shop.all_cards[n]

func rel(shop: ShopScreen, node: Control) -> Vector2: return node.global_position-shop.comparison_panel.global_position

func decor(shop: ShopScreen) -> Array:
	if shop.comparison.layer == null: return []
	return shop.comparison.layer.find_children("*","Control",true,false).filter(func(node): return node.is_visible_in_tree())

func label_at(shop: ShopScreen, text: String, at: Vector2, size: int = -1, ink: String = "") -> bool:
	for node in decor(shop):
		if node is Label and node.text == text and rel(shop,node) == at and (size < 0 or node.get_theme_font_size("font_size") == size) and (ink.is_empty() or node.get_theme_color("font_color") == Color(ink)): return true
	return false

func has_text(shop: ShopScreen, text: String) -> bool:
	return decor(shop).any(func(node): return node is Label and node.text == text)

func rect_at(shop: ShopScreen, at: Vector2, area: Vector2, ink: String) -> bool:
	for node in decor(shop):
		if node is ColorRect and rel(shop,node) == at and node.size == area and node.color == Color(ink): return true
	return false

func rects_at(shop: ShopScreen, at: Vector2) -> Array:
	return decor(shop).filter(func(node): return node is ColorRect and rel(shop,node) == at)

func panel_at(shop: ShopScreen, at: Vector2, area: Vector2, ink: String) -> bool:
	for node in decor(shop):
		if node is Panel and rel(shop,node) == at and node.size == area and node.get_theme_stylebox("panel").bg_color == Color(ink): return true
	return false

func mark_at(shop: ShopScreen, tag: String, at: Vector2) -> bool:
	for node in decor(shop):
		if node is ShopMarks.Mark and node.tag == tag and rel(shop,node) == at: return true
	return false

func icon_at(shop: ShopScreen, path: String, at: Vector2) -> bool:
	for node in decor(shop):
		if node is TextureRect and node.texture == load(path) and rel(shop,node) == at: return true
	return false

func deltas(shop: ShopScreen) -> Array:
	return decor(shop).filter(func(node): return node is Panel and node.size == Vector2(98,26))

func delta_is(shop: ShopScreen, at: Vector2, text: String, good: bool, tag: String) -> void:
	var found: Array = deltas(shop).filter(func(node): return rel(shop,node) == at)
	check(found.size() == 1,"%s : une pastille d'écart en %s (%d)" % [tag,str(at),found.size()])
	if found.size() != 1: return
	var box: Panel = found[0]
	var inks: Array = GAIN if good else TRADEOFF
	var style: StyleBoxFlat = box.get_theme_stylebox("panel")
	var label: Label = box.get_child(0)
	check(label.text == text and style.bg_color == Color(inks[0]) and style.border_color == Color(inks[1]) and label.get_theme_color("font_color") == Color(inks[2]) and style.corner_radius_top_left == 5 and style.border_width_top == 1,"%s : pastille « %s » (%s)" % [tag,text,label.text])
	check(label.get_theme_font_size("font_size") == 15 and label.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER and text_width(label) < 90.0,"%s : texte centré de la pastille" % tag)
	note("delta_gain" if good else "delta_tradeoff")

func text_width(label: Label) -> float:
	return label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x

func bar_is(shop: ShopScreen, at: Vector2, value: float, scale: float, inks: Array, tag: String) -> void:
	var found: Array = rects_at(shop,at)
	var width: int = roundi(value*105.0/scale)
	check(found.size() == 2 and found[0].size == Vector2(105,7) and found[0].color == Color(inks[0]) and found[1].size == Vector2(width,7) and found[1].color == Color(inks[1]),"%s : barre de %s sur %s (%d px)" % [tag,num(value),num(scale),width])

# ---------------------------------------------------------------- échelles communes
func verify_scales() -> void:
	var prices: Array[float] = [];var damages: Array[float] = [];var ranges: Array[float] = []
	for side in range(2):
		for card in Shop.for_faction(side):
			for type in [card.family,card.type]:
				prices.append(float(Model.ROSTER[type].price));damages.append(float(Model.ROSTER[type].damage));ranges.append(float(Model.ROSTER[type].range))
	check(prices.max() == ShopComparison.PRICE_SCALE and ShopComparison.PRICE_SCALE == 105.0,"Prix : 105 or pour 105 px, le plus cher du catalogue (%s)" % num(prices.max()))
	check(damages.max() <= ShopComparison.DAMAGE_SCALE and ShopComparison.DAMAGE_SCALE == 80.0,"Dégâts directs : échelle de 80, au-dessus du catalogue (%s)" % num(damages.max()))
	check(ranges.max() <= ShopComparison.RANGE_CASES and ShopComparison.RANGE_CASES == 7 and ranges.max() > 6.0,"Portée : sept cases, maximum du catalogue (%s)" % num(ranges.max()))
	for interval in [0.7,0.9,1.0,1.25,2.0,3.5,4.0]:
		var times: Array[int] = ShopComparison.shot_times(interval)
		check(times.size() == ceili(6000.0/roundi(interval*1000)) and times[0] == 0 and times[-1] < 6000,"Tirs sur 6 s à %s s : %s" % [num(interval),str(times)])
	check(ShopComparison.shot_times(4.0) == [0,4000] and ShopComparison.shot_times(0.9).size() == 7 and ShopComparison.shot_times(0.9)[-1] == 5400,"Mousquetaire à 0 et 4 s, Fronde sept fois de 0 à 5,4 s")
	for card in Shop.for_faction(0)+Shop.for_faction(1):
		for field in card.stats:
			check(is_equal_approx(float(card.stats[field]),float(Model.ROSTER[card.type].get(field,-1.0))),"%s : %s du catalogue = combat (%s)" % [card.name,field,str(card.stats[field])])
	for card in Shop.for_faction(0)+Shop.for_faction(1):
		if not Model.ROSTER[card.type].has("entrance_mult"): continue
		var early: bool = float(Model.ROSTER[card.type].entrance_mult) > 1.0
		var expected: String = "×1,8 contre les ennemis en %s de trajet, ×0,4 contre ceux en %s de trajet." % (["début","fin"] if early else ["fin","début"])
		check(card.tradeoff == expected and not card.tradeoff.contains("tiers"),"%s : description du trajet à 35 %% et 65 %% (« %s »)" % [card.name,card.tradeoff])
	var m: Model = Model.new()
	m.path_length = 100.0
	for side in range(2):
		for card in Shop.for_faction(side):
			var stats: Dictionary = Model.ROSTER[card.type]
			if not stats.has("entrance_mult"): continue
			var expected: Array[float] = ShopComparison.path_multipliers(stats)
			for position in [0.0,34.99,35.0,50.0,65.0,65.01,100.0]:
				var stage: int = 0 if position < 35.0 else 2 if position > 65.0 else 1
				check(is_equal_approx(m.progress_multiplier(stats,{"distance":position}),expected[stage]),"%s : trajet à %s %% (×%s)" % [card.name,num(position),num(expected[stage])])

# ---------------------------------------------------------------- fiche détaillée
func layout_of(card: Dictionary) -> Dictionary:
	var base: Dictionary = Model.ROSTER[card.family];var alt: Dictionary = Model.ROSTER[card.type]
	var rows: int = 4+(3 if base.has("secondary_damage") or alt.has("secondary_damage") else 0)+(1 if float(alt.get("curse_damage",0.0)) > 0.0 else 0)
	var footer: float = 154+rows*42+12
	var insert: float = 42.0 if alt.has("wounded_bonus") else 84.0 if alt.has("heavy_mult") or alt.has("entrance_mult") or alt.has("pivot_bonus") else 0.0
	var band: float = 42.0 if alt.has("slow_seconds") else 56.0 if alt.has("mark_seconds") or alt.has("loot_seconds") or alt.has("aura_radius") else 0.0
	var tops: Array[float] = []
	for row in range(8): tops.append(154.0+row*42+(insert if row >= 2 else 0.0))
	return {"rows":rows,"footer":footer,"insert":insert,"band":band,"tops":tops,"tree":footer+band+insert-8.0,"note":footer+band+insert+TREE.x+TREE.y,"close":footer+70+band+insert+TREE.x,
		"height":footer+124+band+insert+TREE.x,"y":(800.0-(footer+124))/2.0-(band+insert+TREE.x)/2.0,"replaced":alt.has("entrance_mult") or alt.has("pivot_bonus")}

func verify_details(side: int) -> void:
	var p := profile_with(side,200,100000)
	var shop := open_shop(p,side)
	var before := JSON.stringify(p.data)
	for n in range(shop.all_cards.size()):
		var card: Dictionary = compare(shop,n)
		var tag: String = card.name
		var base: Dictionary = Model.ROSTER[card.family];var alt: Dictionary = Model.ROSTER[card.type]
		var expected: Dictionary = layout_of(card)
		var tops: Array = expected.tops
		check(shop.comparison_overlay.visible and shop.comparison_title.text == "Comparer · "+card.name and not shop.comparison.paired and shop.comparison.current == n,"%s : fiche détaillée" % tag)
		check(shop.comparison_table.size() == expected.rows,"%s : %d lignes au tableau" % [tag,expected.rows])
		check(shop.comparison_panel.size.y == expected.height and shop.comparison_panel.position.y == expected.y,"%s : panneau de %s px, centré (%s, %s)" % [tag,num(expected.height),num(shop.comparison_panel.size.y),num(shop.comparison_panel.position.y)])
		check(shop.comparison_note.position.y == expected.note and shop.comparison_close.position.y == expected.close,"%s : pied et retour sous les lignes d'effets" % tag)
		check(Rect2(0,0,1280,800).encloses(shop.comparison_panel.get_global_rect()),"%s : comparatif dans la fenêtre" % tag)
		for row in range(8):
			if row < expected.rows: check(shop.comparison_rows[row][0].position.y == tops[row] and shop.comparison_rows[row][2].position.y == tops[row],"%s, ligne %d : hauteur %s" % [tag,row,num(tops[row])])
		check(shop.comparison_rows[0][0].text == "Recrutement en or de combat" and shop.comparison_rows[3][0].text == "Portée en cases","%s : libellés des jauges" % tag)
		check(label_at(shop,"Tirs sur 6 s",Vector2(206,tops[2]+2),14,"efd99f"),"%s : légende de la cadence" % tag)
		check(not shop.comparison_note.visible and not shop.comparison_note_mark.visible and not has_text(shop,TALENTS),"%s : plus de phrase sur les talents sous le pied d'état" % tag)
		verify_tree(shop,card,expected)
		verify_rows_deltas(shop,card,expected)
		verify_bars(shop,card,[card.family,card.type],tops,not expected.replaced)
		verify_effects(shop,card,expected)
		verify_crowds(shop,card,tops)
		var close_rect: Rect2 = shop.comparison_close.get_rect()
		for node in decor(shop):
			if node.get_parent() != shop.comparison.layer or node == shop.comparison.switcher: continue
			check(node.position.y+node.size.y <= close_rect.position.y and node.position.x+node.size.x <= shop.comparison_panel.size.x,"%s : %s au-dessus du retour, dans le panneau" % [tag,node.name])
			if node is Label: check(text_width(node) <= node.size.x+0.5,"%s : « %s » tient dans sa place" % [tag,node.text])
		for row in shop.comparison_rows:
			for label in row:
				if label.visible: check(text_width(label) <= label.size.x,"%s : « %s » tient sur sa ligne" % [tag,label.text])
		check(shop.comparison_close.has_focus(),"%s : focus sur le retour" % tag)
	shop._close_comparison()
	check(JSON.stringify(p.data) == before,"Faction %d : consulter ne change pas le profil" % side)
	shop.free()

## Défenseurs du même arbre : deux exemplaires sans la recrue, quatre avec elle, et le combat les accepte vraiment (ni plus, ni moins).
func verify_tree(shop: ShopScreen, card: Dictionary, expected: Dictionary) -> void:
	var tag: String = card.name
	var band: Panel = shop.comparison.layer.get_node_or_null("SameTree")
	check(band != null and band.position == Vector2(14,expected.tree) and band.size == Vector2(912,42),"%s : ligne de l'arbre au-dessus du pied" % tag)
	if band == null: return
	note("same_tree")
	for node in decor(shop):
		if node == band or band.is_ancestor_of(node) or node.get_parent() != shop.comparison.layer or not node is Panel or not node.visible: continue
		check(not Rect2(node.position,node.size).intersects(band.get_rect()),"%s : %s ne touche pas la ligne de l'arbre" % [tag,node.name])
	var model := Model.new(true)
	check(model.configure_auxiliary(card.type),"%s : recrue choisie pour la mission" % tag)
	model.select_faction(card.faction);model.gold = 100000
	var bought: Dictionary = {};var slot: int = 0
	for type in [card.family,card.type]:
		bought[type] = 0
		for attempt in range(3):
			if model.buy(slot,type): bought[type] += 1;slot += 1
	var totals: Array = [bought[card.family],bought[card.family]+bought[card.type]]
	check(totals == [2,4],"%s : le combat accepte %s défenseurs de l'arbre" % [tag,totals])
	var frames: Array = band.get_children().filter(func(node): return node is Panel and node.name != "Delta")
	var wanted: Array = []
	for side in range(2):
		check(label_at(shop,"%d max." % totals[side],Vector2(324+300*side,expected.tree+9),16,"f3efe0"),"%s : %d max." % [tag,totals[side]])
		for copy in range(totals[side]): wanted.append([Vector2(366+300*side+31*copy,4),card.type if copy >= bought[card.family] else card.family,copy >= bought[card.family]])
	check(frames.size() == wanted.size(),"%s : %d portraits" % [tag,frames.size()])
	for index in range(mini(frames.size(),wanted.size())):
		var frame: Panel = frames[index];var style: StyleBoxFlat = frame.get_theme_stylebox("panel")
		check(frame.position == wanted[index][0] and frame.size == Vector2(29,34) and frame.get_child(0).texture == Portraits.unit(wanted[index][1]) and style.border_color == Color("f0c75e" if wanted[index][2] else "4f8270"),"%s : portrait %d de la ligne" % [tag,index])
	check(label_at(shop,"Défenseurs du même arbre",Vector2(48,expected.tree+9),16,"f3dca7") and icon_at(shop,"res://assets/ui/icons/soutien_24.png",Vector2(20,expected.tree+9)),"%s : libellé et pictogramme" % tag)
	delta_is(shop,Vector2(806,expected.tree+8),"+%d" % bought[card.type],true,"%s, défenseurs ajoutés" % tag)

func verify_rows_deltas(shop: ShopScreen, card: Dictionary, expected: Dictionary) -> void:
	var base: Dictionary = Model.ROSTER[card.family];var alt: Dictionary = Model.ROSTER[card.type]
	var fields: Array = [["price",false," or"],["damage",true,""],["interval",false," s"],["range",true,""]]
	if base.has("secondary_damage") and alt.has("secondary_damage"): fields += [["secondary_damage",true,""],["secondary_cap",true,""],["radius",true,""]]
	var count: int = 0
	for row in range(fields.size()):
		if row == 1 and expected.replaced: continue
		var delta: float = snappedf(float(alt[fields[row][0]])-float(base[fields[row][0]]),0.0001)
		if is_zero_approx(delta): continue
		var good: bool = (delta > 0.0) == fields[row][1]
		delta_is(shop,Vector2(806,expected.tops[row]+1),signed(delta)+fields[row][2],good,"%s, ligne %d" % [card.name,row])
		var boxes: Array = deltas(shop).filter(func(node): return rel(shop,node) == Vector2(806,expected.tops[row]+1))
		if boxes.size() == 1: check(boxes[0].tooltip_text == ("Avantage de l’unité de boutique" if good else "Contrepartie de l’unité de boutique") and boxes[0].mouse_filter == Control.MOUSE_FILTER_PASS,"%s, ligne %d : sens de l'écart au survol" % [card.name,row])
		count += 1
	check(shop.comparison_badges.all(func(badge): return not badge.visible),"%s : la pastille chiffrée remplace la pastille + ou −" % card.name)
	var extra: int = 0
	if alt.has("wounded_bonus"): extra = 1
	for kind in ["heavy_mult","entrance_mult","pivot_bonus"]:
		if alt.has(kind): extra = -1
	if extra >= 0: check(deltas(shop).size() == count+extra+1,"%s : %d pastilles d'écart, celle de l'arbre comprise (%d)" % [card.name,count+extra+1,deltas(shop).size()])

func verify_bars(shop: ShopScreen, card: Dictionary, types: Array, tops: Array, damage_row: bool) -> void:
	var tag: String = card.name
	for side in range(2):
		var stats: Dictionary = Model.ROSTER[types[side]]
		bar_is(shop,Vector2(384+300*side,tops[0]+11),stats.price,105.0,["534d37","eab961"],tag+", prix")
		if damage_row: bar_is(shop,Vector2(384+300*side,tops[1]+11),stats.damage,80.0,["563e3b","ff9574"],tag+", dégâts")
		var filled: float = 0.0
		for case in range(7):
			var at := Vector2(368+300*side+18*case,tops[3]+10)
			var found: Array = rects_at(shop,at)
			var length: int = roundi(clampf(float(stats.range)-case,0.0,1.0)*16)
			check(found.size() == (2 if length > 0 else 1) and found[0].size == Vector2(16,7) and found[0].color == Color("3b554e") and (length == 0 or (found[1].size == Vector2(length,7) and found[1].color == Color("97d8d4"))),"%s : case %d de la portée" % [tag,case])
			filled += length
		check(absf(filled/16.0-float(stats.range)) <= 0.032,"%s : la jauge de portée suit %s cases" % [tag,num(stats.range)])
		var track: Control = shop.comparison.layer.get_node_or_null("Rhythm%d" % side)
		check(track != null and rel(shop,track) == Vector2(384+300*side,tops[2]+2) and track.size == Vector2(108,24) and track.tooltip_text == ShopComparison.RHYTHM_TIP and track.mouse_filter == Control.MOUSE_FILTER_PASS,"%s : tracé des tirs sur 6 s" % tag)
		if track == null: continue
		var ticks: Array = track.get_children().slice(1)
		var times: Array[int] = ShopComparison.shot_times(float(stats.interval))
		check(ticks.size() == ceili(6000.0/roundi(float(stats.interval)*1000)) and ticks.size() == times.size(),"%s : %d tirs en 6 s à %s s" % [tag,ticks.size(),num(stats.interval)])
		var rail: ColorRect = track.get_child(0)
		check(rail.position == Vector2(0,11) and rail.size == Vector2(108,2) and rail.color == Color("4e6354"),"%s : rail des tirs" % tag)
		for index in range(mini(ticks.size(),times.size())):
			check(ticks[index].position == Vector2(roundi(105.0*times[index]/6000.0),6) and ticks[index].size == Vector2(3,12) and ticks[index].color == Color("f7cd78"),"%s : trait du tir %d" % [tag,index])

func verify_effects(shop: ShopScreen, card: Dictionary, expected: Dictionary) -> void:
	var tag: String = card.name
	var base: Dictionary = Model.ROSTER[card.family];var alt: Dictionary = Model.ROSTER[card.type]
	var tops: Array = expected.tops
	var table: Array = shop.comparison_table
	if alt.has("volatile_seconds"):
		note("volatile")
		var top: float = tops[4]
		check(panel_at(shop,Vector2(14,top-4),Vector2(912,32),"213d33"),"%s : bandeau du déclenchement" % tag)
		var lines: Array = [["Déclenchement","À l’impact","Si la cible meurt sous 4 s"],[table[4][0],table[4][1],"80"],[table[5][0],table[5][1].replace(" maximum"," max."),table[5][2]],["Rayon de l’explosion (cases)",table[6][1],table[6][2]]]
		check(table[5][2] == "Tous dans le rayon" and table[6][2] == "1,4","%s : réaction en chaîne au tableau" % tag)
		for line in range(4):
			var y: float = top-3+line*35
			check(mark_at(shop,["cadence_16","explosion_16","cibles_16","rayon_16"][line],Vector2(24,y+7)),"%s : pictogramme de la ligne %d" % [tag,line])
			for column in range(3): check(label_at(shop,lines[line][column],Vector2([48,354,654][column] if line == 0 else [48,324,624][column],y),16),"%s : « %s »" % [tag,lines[line][column]])
		note("delay")
		for column in range(2):
			var symbol: Node = shop.comparison.layer.get_node_or_null("Trigger%d" % column)
			check(symbol is TextureRect and symbol.texture == load("res://assets/ui/icons/"+["explosion_24.png","explosion_mort_24.png"][column]) and rel(shop,symbol) == Vector2(324+300*column,top) and symbol.tooltip_text == ["Explosion immédiate","Chaque nouveau tir renouvelle le délai de 4 s."][column],"%s : pictogramme du déclenchement %d" % [tag,column])
		for second in range(5):
			var segment: Node = shop.comparison.layer.get_node_or_null("Delay%d" % second)
			check((segment != null) == (second < int(alt.volatile_seconds)),"%s : un segment par seconde de délai (%d)" % [tag,second])
			if segment != null: check(rel(shop,segment) == Vector2(856+15*second,top+8) and segment.size == Vector2(12,8) and segment.color == Color("f6d794") and segment.tooltip_text == "1 segment = 1 s. Chaque nouveau tir renouvelle le délai." and segment.mouse_filter == Control.MOUSE_FILTER_STOP,"%s : segment %d du délai" % [tag,second])
		for row in range(4,7): check(not shop.comparison_rows[row][0].visible and not shop.comparison_icons[row].visible,"%s : ligne %d remplacée" % [tag,row])
	if float(alt.get("curse_damage",0.0)) > 0.0:
		note("curse")
		var row: int = expected.rows-1
		var y: float = tops[row]-6
		check(shop.comparison_curse_row == row and not shop.comparison_rows[row][0].visible and not shop.comparison_icons[row].visible,"%s : ligne des dégâts sur la durée remplacée" % tag)
		check(label_at(shop,"Dégâts sur la durée",Vector2(24,y),16) and label_at(shop,"Après un tir isolé",Vector2(24,y+22),14),"%s : libellés de la durée" % tag)
		for column in range(2):
			var type: int = card.family if column == 0 else card.type
			var amount: float = float(Model.ROSTER[type].get("curse_damage",0.0))
			var x: float = 324+column*300
			if amount <= 0.0:
				check(label_at(shop,"Aucun",Vector2(x,y+10),16),"%s : aucune durée pour l'unité de base" % tag);continue
			var fire: bool = ShopMarks.curse_icon(type) == "brulure_16"
			var ink: String = "ffc188" if fire else "d6bcfa"
			check(mark_at(shop,"brulure_16" if fire else "malediction_16",Vector2(x,y+3)) and label_at(shop,"Brûlure" if fire else "Malédiction",Vector2(x+22,y),15,ink),"%s : nom de la durée" % tag)
			# 6e81cacb : deux échéances à 1 et 2 s, hors impact initial, pour un tir isolé sans bonus.
			note("curse_total")
			var total: Label = shop.comparison.layer.get_node_or_null("CurseTotal%d" % column)
			check(total != null and total.text == num(2.0*amount)+" max." and rel(shop,total) == Vector2(x+120,y) and text_width(total) < 64 and total.get_theme_font_size("font_size") == 14 and total.get_theme_color("font_color") == Color(ink),"%s : total de la durée %s max. (%s)" % [tag,num(2.0*amount),"absent" if total == null else "%s %s %s" % [total.text,str(rel(shop,total)),str(total.size)]])
			check(is_equal_approx(ShopComparison.curse_total(amount),2.0*amount),"%s : le combat programme deux échéances de %s" % [tag,num(amount)])
			bar_is(shop,Vector2(x+184,y+8),2.0*amount,80.0,["403849",ink],tag+", durée")
			for tick in range(2):
				check(panel_at(shop,Vector2(x+tick*125,y+23),Vector2(35,19),"2a4941") and label_at(shop,"%d s" % (tick+1),Vector2(x+tick*125+8,y+22),13) and label_at(shop,num(amount),Vector2(x+tick*125+43,y+20),16),"%s : %s après %d s" % [tag,num(amount),tick+1])
			check(label_at(shop,"→",Vector2(x+89,y+19),17),"%s : flèche de la durée" % tag)
	var effect_top: float = expected.footer-6
	if alt.has("slow_seconds"):
		note("slow")
		check(panel_at(shop,Vector2(14,effect_top),Vector2(912,35),"193739") and icon_at(shop,"res://assets/ui/icons/ralentissement_24.png",Vector2(20,effect_top+5)),"%s : bandeau du ralentissement" % tag)
		check(label_at(shop,"Trajet de la cible en 3 s",Vector2(48,effect_top+6),16) and label_at(shop,"Vitesse normale",Vector2(324,effect_top+6),16) and label_at(shop,"Vitesse −40 %",Vector2(624,effect_top+6),16,"9ee3ed"),"%s : trajet de la cible en 3 s" % tag)
		# f36b3373 : la cible ralentie parcourt 60 % de la distance normale, à chaque seconde des 3 s.
		var model: Model = Model.new(true)
		var slowed := {"spawn_time":model.elapsed,"speed":1.0};var normal := {"spawn_time":model.elapsed,"speed":1.0}
		model._slow_enemy(slowed,float(alt.slow_seconds))
		for second in [1,2,3]: check(is_equal_approx(model.distance_at(slowed,model.elapsed+second),Model.SLOW_FACTOR*model.distance_at(normal,model.elapsed+second)),"%s : trajet ralenti à %d s" % [tag,second])
		note("travel")
		for column in range(2):
			var path: Node = shop.comparison.layer.find_child("Travel%d" % column,true,false)
			check(path != null and rel(shop,path) == Vector2(14+457+300*column,effect_top) and path.size == Vector2(118,35) and is_equal_approx(path.ratio,[1.0,Model.SLOW_FACTOR][column]) and path.mouse_filter == Control.MOUSE_FILTER_PASS and path.tooltip_text.begins_with("Distance parcourue en 3 s"),"%s : trajet %d" % [tag,column])
	for effect in [["mark_seconds","mark","30283e","marque_24",["Cible marquée","Exemple · tir direct d’un allié","Sans marque","+55 % pendant 4 s" if card.faction == 0 else "+20 % pendant 4 s"],"edb7ff"],
			["loot_seconds","loot","393322","butin_24",["Or de combat · exemple","Cible éliminée dans les 4 s","Gain normal","Pillage  +120 %"],"ffce65"],
			["aura_radius","aura","1b4037","soutien_24",["Aura · rayon de 4,2 cases","Exemple · tir direct d’un allié","Hors de l’aura","Dans l’aura  +40 %"],"8ff2c5"]]:
		if not alt.has(effect[0]): continue
		note(effect[1])
		var texts: Array = effect[4]
		check(panel_at(shop,Vector2(14,effect_top),Vector2(912,48),effect[2]) and icon_at(shop,"res://assets/ui/icons/%s.png" % effect[3],Vector2(20,effect_top+12)),"%s : bandeau %s" % [tag,effect[1]])
		check(label_at(shop,texts[0],Vector2(48,effect_top+2),16) and label_at(shop,texts[1],Vector2(48,effect_top+23),14),"%s : titre de l'exemple %s" % [tag,effect[1]])
		if effect[1] == "loot": verify_loot(shop,card,effect_top,texts)
		else: verify_ally(shop,card,effect_top,texts,effect[1])
	if alt.has("aura_radius"): check(is_equal_approx(float(alt.aura_radius),Model.AURA_RADIUS),"%s : rayon affiché = rayon du combat" % tag)
	if alt.has("wounded_bonus"):
		note("wound")
		var hit: float = snappedf(alt.damage*(1.0+alt.wounded_bonus),0.01)
		check(num(hit) == ("12,35" if card.type == 23 else "7,4"),"%s : %s sur cible blessée (fiche de Codex ; Lanceur double baissé en v0.356)" % [tag,num(hit)])
		check(shop.comparison_rows[1][0].text == "Dégâts · cible intacte","%s : ligne des dégâts sur cible intacte" % tag)
		check(panel_at(shop,Vector2(14,234),Vector2(912,36),"402e29") and label_at(shop,"Dégâts · cible blessée",Vector2(48,240),16,"ffe4db"),"%s : bandeau de la cible blessée" % tag)
		check(label_at(shop,num(base.damage),Vector2(324,240),16) and label_at(shop,num(hit),Vector2(624,240),16) and label_at(shop,"(+%d %%)" % roundi(alt.wounded_bonus*100),Vector2(530,240),15,"ffcc75"),"%s : valeurs sur cible blessée" % tag)
		var gain_left: int = roundi(alt.damage*105.0/80.0)
		check(rect_at(shop,Vector2(684+gain_left,249),Vector2(roundi(hit*105.0/80.0)-gain_left,7),"ffcc75"),"%s : part du bonus sur la barre" % tag)
		check(is_equal_approx(Model.target_multiplier(alt,{"hp":99.99,"max_hp":100.0}),1.0+alt.wounded_bonus) and is_equal_approx(Model.target_multiplier(alt,{"hp":100.0,"max_hp":100.0}),1.0),"%s : bonus dès le premier PV perdu" % tag)
		note("health_pills")
		for pill in range(2):
			var node: Node = shop.comparison.layer.get_node_or_null("Health%d" % pill)
			check(node is Panel and rel(shop,node) == Vector2(226,[197.0,239.0][pill]) and node.size == Vector2(88,26) and node.get_theme_stylebox("panel").bg_color == Color(["283d38","592e2c"][pill]) and node.tooltip_text == ["Tous les PV.","Le bonus s’applique dès que la cible a perdu des PV."][pill] and node.mouse_filter == Control.MOUSE_FILTER_PASS,"%s : pastille de PV %d" % [tag,pill])
			check(icon_at(shop,"res://assets/ui/icons/"+["pv_16.png","si_pv_perdus_16.png"][pill],Vector2(232,[202.0,244.0][pill])) and label_at(shop,["100 %","< 100 %"][pill],Vector2(252,[198.0,240.0][pill]),14,["d9eddd","ffd2bb"][pill]),"%s : contenu de la pastille %d" % [tag,pill])
		bar_is(shop,Vector2(384,249),base.damage,80.0,["563e3b","ff9574"],tag+", blessée");bar_is(shop,Vector2(684,249),hit,80.0,["563e3b","ff9574"],tag+", blessée")
		delta_is(shop,Vector2(806,239),signed(snappedf(hit-base.damage,0.01)),hit > base.damage,tag+", blessée")
	if alt.has("heavy_mult"):
		note("profiles")
		var heavy: bool = alt.has("small_mult")
		var names: Array = ["ennemi lourd","petit ennemi"] if heavy else ["ennemi rapide","ennemi lourd"]
		var multipliers: Array = [alt.heavy_mult,alt.small_mult] if heavy else [alt.fast_mult,alt.heavy_mult]
		check(shop.comparison_rows[1][0].text == "Dégâts · autres ennemis","%s : ligne des autres ennemis" % tag)
		for line in range(2):
			var top: float = 234+42*line
			var hit: float = snappedf(alt.damage*multipliers[line],0.01)
			var group: Array = [Model.HEAVY_ENEMY_TYPES,Model.SMALL_ENEMY_TYPES][line] if heavy else [Model.FAST_ENEMY_TYPES,Model.HEAVY_ENEMY_TYPES][line]
			check(is_equal_approx(Model.target_multiplier(alt,{"type":group[0]}),multipliers[line]),"%s : multiplicateur du combat contre %s" % [tag,names[line]])
			var title: String = {"ennemi lourd":"Lourds","petit ennemi":"Petits","ennemi rapide":"Rapides"}[names[line]]
			check(panel_at(shop,Vector2(14,top),Vector2(784,36),"1b4037" if multipliers[line] > 1.0 else "402e29") and label_at(shop,title,Vector2(24,top+6),16) and not icon_at(shop,"res://assets/ui/icons/degats_24.png",Vector2(20,top+6)),"%s : bandeau %s" % [tag,names[line]])
			check(label_at(shop,num(hit),Vector2(624,top+6),16) and label_at(shop,"+80 %" if multipliers[line] > 1.0 else "−50 %",Vector2(530,top+6),15,"8ff2c5" if multipliers[line] > 1.0 else "ffbf90"),"%s : %s contre %s" % [tag,num(hit),names[line]])
			note("enemy_tiles")
			for index in range(group.size()):
				var tile: Array = shop.comparison.layer.find_children("Enemy%d" % group[index],"",true,false).filter(func(node): return rel(shop,node).y == top+3)
				check(tile.size() == 1 and rel(shop,tile[0]) == Vector2(14+93+30*index,top+3) and tile[0].size == Vector2(28,30) and tile[0].texture == Portraits.enemy(group[index],card.faction) and tile[0].tooltip_text == Portraits.EnemyCatalogue.for_profile(group[index],card.faction).name and rel(shop,tile[0]).x+28 <= 14+303,"%s : portrait %s parmi les %s" % [tag,Portraits.EnemyCatalogue.for_profile(group[index],card.faction).name,title])
			for kind in range(19): check(is_equal_approx(Model.target_multiplier(alt,{"type":kind,"hp":100,"max_hp":100}),multipliers[line] if kind in group else (multipliers[1-line] if kind in ([Model.HEAVY_ENEMY_TYPES,Model.SMALL_ENEMY_TYPES][1-line] if heavy else [Model.FAST_ENEMY_TYPES,Model.HEAVY_ENEMY_TYPES][1-line]) else 1.0)),"%s : multiplicateur du type %d" % [tag,kind])
			bar_is(shop,Vector2(684,top+15),hit,80.0,["563e3b","ff9574"],"%s, %s" % [tag,names[line]])
			var delta: float = snappedf(hit-base.damage,0.01)
			if is_zero_approx(delta): check(deltas(shop).filter(func(node): return rel(shop,node) == Vector2(806,top+5)).is_empty(),"%s : pas de pastille sans écart contre %s" % [tag,names[line]])
			else: delta_is(shop,Vector2(806,top+5),signed(delta),delta > 0.0,"%s, %s" % [tag,names[line]])
	if alt.has("entrance_mult"):
		note("path")
		var multipliers: Array[float] = ShopComparison.path_multipliers(alt)
		var values: Array = ["39,6","22","8,8"] if alt.entrance_mult > 1.0 else ["14,4","36","64,8"] if card.faction == 0 else ["10","25","45"] # Baliste de guerre baissée en v0.356
		check(not shop.comparison_rows[1][0].visible and not shop.comparison_icons[1].visible,"%s : ligne des dégâts remplacée" % tag)
		for stage in range(3):
			var top: float = 192+42*stage
			var hit: float = snappedf(alt.damage*multipliers[stage],0.01)
			check(num(hit) == values[stage],"%s : %s à l'étape %d (fiche de Codex)" % [tag,num(hit),stage])
			check(panel_at(shop,Vector2(14,top),Vector2(784,36),"1b4037" if multipliers[stage] > 1.0 else "402e29" if multipliers[stage] < 1.0 else "19332c") and label_at(shop,"Dégâts · "+["entrée","milieu","fin"][stage],Vector2(48,top+6),16),"%s : bandeau de l'étape %d" % [tag,stage])
			for segment in range(3):
				var active: bool = segment == stage
				check(rect_at(shop,Vector2(14+[164,201,233][segment],top+(26 if active else 27)),Vector2([35,30,35][segment],5 if active else 3),"f7df99" if active else "66817b"),"%s : segment %d de l'étape %d" % [tag,segment,stage])
			var expected_note: String = ["+80 %","","−60 %"][stage] if alt.entrance_mult > 1.0 else ["−60 %","","+80 %"][stage]
			check(label_at(shop,num(hit),Vector2(624,top+6),16) and (stage == 1 or label_at(shop,expected_note,Vector2(530,top+6),15)) and not has_text(shop,"(×%s)" % num(multipliers[stage])),"%s : valeur et écart de l'étape %d" % [tag,stage])
			note("road")
			var walkers: Array = decor(shop).filter(func(node): return node.name == "Walker" and rel(shop,node).y == top)
			var keeps: Array = decor(shop).filter(func(node): return node.name == "Keep" and rel(shop,node).y == top+2)
			var zones: Array = decor(shop).filter(func(node): return node.name == "Stage" and rel(shop,node).y == top)
			check(walkers.size() == 1 and rel(shop,walkers[0]).x == 14+[165,200,234][stage] and walkers[0].size == Vector2(32,26) and walkers[0].texture == Portraits.enemy(0,card.faction),"%s : loup sur l'étape %d" % [tag,stage])
			check(keeps.size() == 1 and rel(shop,keeps[0]).x == 14+271 and keeps[0].size == Vector2(31,31) and keeps[0].texture == Portraits.fortress(card.faction),"%s : forteresse au bout de la route, étape %d" % [tag,stage])
			check(zones.size() == 1 and rel(shop,zones[0]).x == 14+161 and zones[0].size == Vector2(142,36) and zones[0].mouse_filter == Control.MOUSE_FILTER_PASS and zones[0].tooltip_text == ["Moins de 35 % du trajet parcouru.","De 35 à 65 % du trajet, bornes incluses.","Plus de 65 % du trajet parcouru."][stage],"%s : bornes de l'étape %d au survol" % [tag,stage])
			var walked: Model = Model.new(true);walked.path_length = 100.0
			check(is_equal_approx(walked.progress_multiplier(alt,{"distance":[0.0,50.0,100.0][stage]}),multipliers[stage]),"%s : multiplicateur du combat à l'étape %d" % [tag,stage])
			if stage != 1: delta_is(shop,Vector2(806,top+5),signed(snappedf(hit-base.damage,0.01)),hit > base.damage,"%s, étape %d" % [tag,stage])
			bar_is(shop,Vector2(684,top+15),hit,80.0,["563e3b","ff9574"],"%s, étape %d" % [tag,stage])
	if alt.has("pivot_bonus"):
		note("veterans")
		var m: Model = Model.new(true)
		m.configure_auxiliary(card.type);m.select_faction(card.faction);m.gold = 5000
		check(m.buy(3,card.type),"%s : achat pour mesurer le bonus" % tag)
		for waves in [0,1,6,9]:
			m.wave = 1+waves
			check(is_equal_approx(m.pivot_bonus(m.defenders[3]),ShopComparison.pivot_after(alt,waves)),"%s : bonus après %d vagues" % [tag,waves])
		var notes: Array = ["","+16 % / vague","+90 % max."]
		for line in range(3):
			var waves: int = [0,1,6][line]
			var top: float = 192+42*line
			var hit: float = snappedf(alt.damage*(1.0+ShopComparison.pivot_after(alt,waves)),0.01)
			check(panel_at(shop,Vector2(14,top),Vector2(784,36),"1b4037" if waves == 6 else "19332c") and label_at(shop,["Dégâts à l’achat","Après 1 vague","Après 6 vagues"][line],Vector2(48,top+6),16),"%s : bandeau après %d vagues" % [tag,waves])
			note("veteran_stages")
			for stage in range(7):
				var bonus: float = minf(0.9,0.16*stage)
				var slot: Array = decor(shop).filter(func(node): return node.name == "Stage%d" % stage and rel(shop,node).y == top+1)
				var height: int = roundi(13*(1.0+bonus))
				var stage_text: String = "À l’achat" if stage == 0 else "Après 1 vague" if stage == 1 else "Après %d vagues" % stage
				check(slot.size() == 1 and rel(shop,slot[0]).x == 14+185+16*stage and slot[0].size == Vector2(16,34) and slot[0].mouse_filter == Control.MOUSE_FILTER_PASS and slot[0].tooltip_text == "%s · %s dégâts (+%d %%)" % [stage_text,num(snappedf(alt.damage*(1.0+bonus),0.01)),roundi(100*bonus)],"%s : palier %d après %d vagues" % [tag,stage,waves])
				if slot.size() != 1: continue
				var bar: ColorRect = slot[0].get_child(0)
				check(bar.position == Vector2(2,30-height) and bar.size == Vector2(12,height) and bar.color == Color("f7df99" if stage <= waves else "506961"),"%s : hauteur du palier %d (%d px)" % [tag,stage,height])
				check((slot[0].get_child_count() == 2) == (stage == waves) and (stage != waves or (slot[0].get_child(1).position == Vector2(2,32) and slot[0].get_child(1).size == Vector2(12,2) and slot[0].get_child(1).color == Color("fff9e4"))),"%s : repère du palier courant %d" % [tag,stage])
			check(label_at(shop,num(hit),Vector2(624,top+6),16) and (line == 0 or label_at(shop,notes[line],Vector2(516,top+6),14,"f7df99")),"%s : %s après %d vagues" % [tag,num(hit),waves])
			var left: int = roundi(alt.damage*105.0/80.0)
			check(rect_at(shop,Vector2(684+left,top+15),Vector2(roundi(hit*105.0/80.0)-left,7),"f7df99") == (waves > 0),"%s : part du bonus après %d vagues" % [tag,waves])
			if waves > 0: delta_is(shop,Vector2(806,top+5),signed(snappedf(hit-base.damage,0.01)),hit > base.damage,"%s, %d vagues" % [tag,waves])

## Exemple d'un tir direct allié sous marque (186ac461) ou dans l'aura (d99a4b99), recalculé par le combat.
func verify_ally(shop: ShopScreen, card: Dictionary, top: float, texts: Array, kind: String) -> void:
	var alt: Dictionary = Model.ROSTER[card.type]
	var ally: int = 1 if card.faction == 0 else 4
	var values: Array = []
	if kind == "mark":
		var m: Model = Model.new(true)
		var stats: Dictionary = Model.ROSTER[ally].duplicate();stats.reference_damage = stats.damage;stats.direct_bonus = 0.0
		var victim := {"type":1,"marked_until":float(alt.mark_seconds),"mark_bonus":alt.mark_bonus}
		values = [m.damage_for(stats,"direct",{}),m.damage_for(stats,"direct",victim)]
		m.elapsed = float(alt.mark_seconds)
		check(is_equal_approx(m.damage_for(stats,"direct",victim),values[0]),"%s : marque terminée après %s s" % [card.name,num(alt.mark_seconds)])
	else:
		var m: Model = Model.new(true)
		m.configure_auxiliary(card.type);m.select_faction(card.faction);m.gold = 5000
		check(m.buy(1,card.type) and m.buy(2,ally),"%s : achat du porteur de l'aura et de l'allié" % card.name)
		for distance in [4.21,4.19]:
			m.slots[2] = m.slots[1]+Vector2(distance,0)
			values.append(m.damage_for(m.get_stats(2),"direct",{"type":1}))
		check(is_zero_approx(m.guardian_aura(1)),"%s : le porteur ne reçoit pas sa propre aura" % card.name)
	check(values[1] > values[0],"%s : l'effet augmente le tir allié (%s → %s)" % [card.name,num(values[0]),num(values[1])])
	note("ally_example")
	for column in range(2):
		var x: float = 14+310+300*column
		var tiles: Array = decor(shop).filter(func(node): return node.name == "Ally%d" % column)
		check(tiles.size() == 1 and rel(shop,tiles[0]) == Vector2(x,top+4) and tiles[0].size == Vector2(43,40) and tiles[0].texture == Portraits.unit(ally) and tiles[0].mouse_filter == Control.MOUSE_FILTER_PASS and tiles[0].tooltip_text.begins_with(Model.ROSTER[ally].name+" · "),"%s : portrait de l'allié %d" % [card.name,column])
		check(label_at(shop,texts[2+column],Vector2(x+53,top+1),15) and label_at(shop,num(values[column]),Vector2(x+53,top+22),16,"fff0df"),"%s : %s %s" % [card.name,texts[2+column],num(values[column])])
		bar_is(shop,Vector2(x+107,top+30),values[column],80.0,["563e3b","ff9574"],"%s, exemple %d" % [card.name,column])
	var left: int = roundi(values[0]*105.0/80.0)
	check(rect_at(shop,Vector2(14+610+107+left,top+30),Vector2(roundi(values[1]*105.0/80.0)-left,7),"df98fb" if kind == "mark" else "70e5ac"),"%s : part du bonus sur la barre" % card.name)

## Exemple du pillage (51496917) : pièces d'une élimination ordinaire et sous pillage, recalculées par le combat.
func verify_loot(shop: ShopScreen, card: Dictionary, top: float, texts: Array) -> void:
	var alt: Dictionary = Model.ROSTER[card.type]
	var gains: Array = []
	for elapsed in [0.0,float(alt.loot_seconds)+0.01]:
		var probe: Model = Model.new(true);probe.elapsed = elapsed
		var victim := {"type":1,"id":1,"hp":0.0,"distance":1.0,"reward":5,"loot_until":float(alt.loot_seconds),"loot_bonus":alt.loot_bonus}
		var before: int = probe.gold;var survivors: Array[Dictionary] = [];var blasts: Array[Dictionary] = []
		probe._settle_enemy(victim,survivors,blasts)
		gains.append(probe.gold-before)
	check(gains[1] == 5,"%s : gain normal hors pillage" % card.name)
	note("coins")
	for column in range(2):
		var x: float = 14+310+300*column
		var amount: int = [5,gains[0]][column]
		check(label_at(shop,texts[2+column],Vector2(x,top+1),15,["e6d5aa","ffce65"][column]) and label_at(shop,"%d or" % amount,Vector2(x,top+22),16),"%s : %d or (%s)" % [card.name,amount,texts[2+column]])
		var coins: Array = decor(shop).filter(func(node): return node is TextureRect and node.texture == load("res://assets/ui/icons/or_16.png") and rel(shop,node).y == top+26 and rel(shop,node).x >= x and rel(shop,node).x < x+290)
		check(coins.size() == amount,"%s : %d pièces dans la colonne %d" % [card.name,amount,column])
		var lefts: Array = coins.map(func(node): return rel(shop,node).x);lefts.sort()
		for c in range(lefts.size()): check(lefts[c] == x+58+18*c+(6 if c >= 5 else 0) and lefts[c]+16 <= 14+912,"%s : pièce %d alignée, les gains du pillage à part" % [card.name,c])
	check(rect_at(shop,Vector2(14+610+150,top+26),Vector2(2,16),"f9d998"),"%s : séparation des pièces du pillage" % card.name)

func verify_crowds(shop: ShopScreen, card: Dictionary, tops: Array) -> void:
	var base: Dictionary = Model.ROSTER[card.family];var alt: Dictionary = Model.ROSTER[card.type]
	var special: bool = alt.has("volatile_seconds")
	for side in range(2):
		var stats: Dictionary = base if side == 0 else alt
		var amount: int = int(stats.get("secondary_cap",0))
		var crowd: Control = shop.comparison.layer.get_node_or_null("Crowd%d" % side)
		check((crowd != null) == (amount > 0),"%s : silhouettes seulement avec un plafond (%d)" % [card.name,amount])
		if crowd == null: continue
		note("crowd_special" if special else "crowd")
		check(crowd.count == amount and rel(shop,crowd) == Vector2(390+300*side,394.0 if special else tops[5]+5) and crowd.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : %d silhouettes" % [card.name,amount])
		if not special: check(shop.comparison_rows[5][side+1].text == "%d max." % amount and shop.comparison_table[5][side+1] == "%d maximum" % amount,"%s : « %d max. » devant les silhouettes" % [card.name,amount])
	verify_spreads(shop,card,tops)

## Rayon ou rebond (93839c34) et dégâts sur un seul voisin (4bbac051).
func verify_spreads(shop: ShopScreen, card: Dictionary, tops: Array) -> void:
	var base: Dictionary = Model.ROSTER[card.family];var alt: Dictionary = Model.ROSTER[card.type]
	var area: bool = base.has("secondary_damage") or alt.has("secondary_damage")
	var special: bool = alt.has("volatile_seconds")
	if area:
		var label: String = "Rayon de l’explosion (cases)" if special or card.family != 3 else "Distance par rebond (cases)"
		var cells: Array = shop.comparison_rows[6]
		check((not special and cells[0].visible and cells[0].text == label) or (special and label_at(shop,label,Vector2(48,424),16)),"%s : libellé « %s »" % [card.name,label])
	for side in range(2):
		var stats: Dictionary = base if side == 0 else alt
		var radius: float = float(stats.get("volatile_radius",stats.get("radius",0.0))) if area else 0.0
		var shape: Control = shop.comparison.layer.get_node_or_null("Spread%d" % side)
		check((shape != null) == (radius > 0.0),"%s : repère de rayon seulement avec un effet secondaire (%s)" % [card.name,num(radius)])
		if shape != null:
			note("spread_special" if special else ("spread_bounce" if card.family == 3 else "spread"))
			check(is_equal_approx(shape.radius,radius) and shape.bounce == (card.family == 3) and rel(shop,shape) == Vector2(384+300*side,424.0 if special else tops[6]-1) and shape.size == Vector2(100,30) and shape.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : repère de %s cases" % [card.name,num(radius)])
			check(radius <= 1.7 and (shape.bounce and 7+roundi(50*radius) <= 104 or not shape.bounce and 22*radius <= 50),"%s : repère dans sa place de 100 px" % card.name)
			check(not special or shop.comparison_table[6][side+1] == num(radius),"%s : rayon affiché %s" % [card.name,num(radius)])
		var hit: float = float(stats.get("volatile_damage",stats.get("secondary_damage",0.0))) if area else 0.0
		var at := Vector2(384+300*side,366.0 if special else tops[4]+11) if area else Vector2(-1,-1)
		if hit > 0.0:
			note("bystander_special" if special else "bystander")
			bar_is(shop,at,hit,80.0,["563e3b","ff9574"],"%s, dégâts sur un voisin" % card.name)
		elif area: check(rects_at(shop,at).is_empty(),"%s : pas de barre sans dégâts secondaires" % card.name)

# ---------------------------------------------------------------- pied d'état
func part_is(shop: ShopScreen, x: float, y: float, tag: String, text: String, ink: String, value: float = -1.0, total: float = 1.0) -> bool:
	var width: int = 24 if tag.ends_with("_24") else 16
	if not tag.is_empty() and not mark_at(shop,tag,Vector2(x,y+12-width/2)): return false
	if not label_at(shop,text,Vector2(x+width+8,y),15,ink): return false
	if value < 0.0: return rects_at(shop,Vector2(x,y+25)).is_empty()
	var found: Array = rects_at(shop,Vector2(x,y+25))
	var filled: int = mini(259,roundi(260.0*value/total))
	if found.is_empty() or found[0].size != Vector2(260,4) or found[0].color != Color("345247"): return false
	return found.size() == (2 if filled > 0 else 1) and (filled == 0 or (found[1].size == Vector2(filled,4) and found[1].color == Color(ink)))

func verify_footer(side: int) -> void:
	for sample in [["rich",200,100000],["poor",0,0],["partial",80,1000],["edge",120,599],["blocked",80,1000],["owned",200,100000]]:
		var p := profile_with(side,sample[1],sample[2])
		var shop := open_shop(p,side)
		var cards: Array = shop.all_cards
		if sample[0] == "blocked": p.blocked = true
		if sample[0] == "owned":
			for card in cards: check(p.buy_shop_unit(side,card.id),"Achat de %s pour le pied d'état" % card.name)
			check(p.select_shop_unit(side,cards[3].id),"Choix de la quatrième recrue")
			check(p.buy_heroic_upgrade(side,cards[5].id),"Amélioration de %s" % cards[5].name)
		shop.refresh()
		var before := JSON.stringify(p.data)
		for n in range(cards.size()):
			var card: Dictionary = compare(shop,n)
			var y: float = shop.comparison_note.position.y
			var tag: String = "%s (%s)" % [card.name,sample[0]]
			var bank: Dictionary = p.data.banks[side]
			var state: Dictionary = ShopMarks.card_state(p,side,card)
			var parts: int = decor(shop).filter(func(node): return node is Label and node.position.y == y and node.position.x in [48.0,56.0,348.0,356.0,648.0,656.0]).size()
			if p.blocked:
				note("footer_blocked")
				check(part_is(shop,24,y,ShopMarks.LOCK,state.status,"f5cc8c") and parts == 1,"%s : seule la progression indisponible" % tag)
			elif bank.shop_owned.has(card.id):
				note("footer_owned")
				check(part_is(shop,24,y,"possedee_24","Débloquée définitivement","c5e7cc"),"%s : recrue débloquée" % tag)
				check(part_is(shop,682,71,"choisie_24","Renfort choisi","a7edbf") == state.chosen and not part_is(shop,324,y,"choisie_24","Renfort choisi","a7edbf"),"%s : coche du renfort choisi près de son portrait seulement s'il l'est" % tag)
				check(not has_text(shop,"Amélioration acquise") and (shop.comparison.layer.get_node_or_null("Chip1") != null) == p.heroic_upgraded(side,card.id),"%s : pastille héroïque dans l'en-tête seulement si acquise (v0.328)" % tag)
				check(parts == 1,"%s : pied de %d parties" % [tag,parts])
				if state.chosen: note("footer_chosen")
				if p.heroic_upgraded(side,card.id): note("footer_heroic")
			else:
				var wins: int = sample[1]
				var needed: int = int(card.get("unlock_missions",0))
				var missing: int = int(card.po)-int(bank.resource)
				check(part_is(shop,24,y,"po_16","Déblocage · %d PO" % card.po,"efe4c9"),"%s : prix du déblocage" % tag)
				if wins < needed:
					note("footer_missions")
					check(part_is(shop,324,y,ShopMarks.LOCK,"%d / %d missions réussies" % [wins,needed],"b4d7d1",wins,needed),"%s : jauge des missions" % tag)
				if missing > 0:
					note("footer_po")
					check(part_is(shop,624,y,"po_16","Il manque %d PO" % missing,"f6ce83",bank.resource,card.po),"%s : jauge des PO" % tag)
				var possible: bool = p.shop_error(side,card.id).is_empty()
				check(possible == (wins >= needed and missing <= 0),"%s : achat possible si les deux conditions sont remplies" % tag)
				if possible:
					note("footer_buy")
					check(part_is(shop,324,y,"","Achat possible","a7edbf") and part_is(shop,624,y,"po_16","Après achat · %d PO" % -missing,"f6ce83"),"%s : achat possible et solde après achat" % tag)
				if wins < needed and missing > 0: note("footer_full")
				check(parts == 1+int(wins < needed)+int(missing > 0)+(2 if possible else 0),"%s : pied de %d parties" % [tag,parts])
			check(y+29 < shop.comparison_close.position.y and shop.comparison.layer.has_node("SameTree"),"%s : pied et jauges au-dessus du retour, ligne de l'arbre gardée" % tag)
		shop._close_comparison()
		check(JSON.stringify(p.data) == before,"Faction %d (%s) : profil inchangé" % [side,sample[0]])
		shop.free()

# ---------------------------------------------------------------- comparaison au renfort choisi
func verify_pairs(side: int) -> void:
	var p := profile_with(side,200,100000)
	var shop := open_shop(p,side)
	var cards: Array = shop.all_cards
	compare(shop,0)
	check(shop.comparison.switcher == null,"Faction %d : aucun renfort choisi, pas de bascule" % side)
	note("no_reference")
	for card in cards: p.buy_shop_unit(side,card.id)
	for r in [0,7,19]:
		var reference: Dictionary = cards[r]
		check(p.select_shop_unit(side,reference.id),"Choix de %s" % reference.name)
		var before := JSON.stringify(p.data)
		for n in range(cards.size()):
			var card: Dictionary = compare(shop,n)
			var tag: String = "%s face à %s" % [card.name,reference.name]
			if n == r:
				note("pair_self")
				check(shop.comparison.switcher == null and not shop.comparison.paired,"%s : pas de comparaison avec soi-même" % tag)
				shop.comparison.requested = true;shop._show_comparison(n)
				check(not shop.comparison.paired and shop.comparison_title.text == "Comparer · "+card.name,"%s : la demande reste sans effet sur sa propre fiche" % tag)
				continue
			var switcher: Button = shop.comparison.switcher
			check(switcher != null and switcher.text == "Comparer à mon renfort" and switcher.position == Vector2(24,shop.comparison_close.position.y) and switcher.size == Vector2(295,38),"%s : bouton « Comparer à mon renfort »" % tag)
			if switcher == null: continue
			check(switcher.get_child(0).texture == Portraits.unit(reference.type),"%s : portrait du renfort sur le bouton" % tag)
			switcher.pressed.emit()
			note("pair")
			var base: Dictionary = Model.ROSTER[reference.type];var alt: Dictionary = Model.ROSTER[card.type]
			check(shop.comparison.paired and shop.comparison_title.text == "Comparer les renforts" and shop.comparison_headers[1].text == reference.name and shop.comparison_headers[2].text == card.name,"%s : titres des renforts" % tag)
			check(shop.comparison_portraits[0].texture == Portraits.unit(reference.type) and shop.comparison_portraits[1].texture == Portraits.unit(card.type),"%s : portraits des deux renforts" % tag)
			check(decor(shop).all(func(node: Node): return not String(node.name).begins_with("Spread") and not String(node.name).begins_with("CurseTotal")),"%s : ni repère de rayon ni total de durée entre renforts" % tag)
			check(shop.comparison_panel.size.y == 550 and shop.comparison_panel.position.y == 125 and shop.comparison_note.position.y == 448 and shop.comparison_close.position.y == 494,"%s : panneau compact" % tag)
			var keys: Array = ["price","damage","interval","range"]
			for row in range(8):
				var cells: Array = shop.comparison_rows[row]
				if row >= 4:
					check(not cells[0].visible and not shop.comparison_icons[row].visible and not shop.comparison_badges[row].visible,"%s : ligne %d masquée" % [tag,row]);continue
				check(cells[0].visible and cells[1].text == num(base[keys[row]])+(" s" if row == 2 else ""),"%s : valeur du renfort ligne %d" % [tag,row])
				var delta: float = snappedf(float(alt[keys[row]])-float(base[keys[row]]),0.0001)
				var found: Array = deltas(shop).filter(func(node): return rel(shop,node) == Vector2(806,154+row*42+1))
				check(found.size() == (0 if is_zero_approx(delta) else 1),"%s : écart ligne %d" % [tag,row])
				if not is_zero_approx(delta): delta_is(shop,Vector2(806,154+row*42+1),signed(delta)+[" or",""," s",""][row],(delta > 0.0) == (row in [1,3]),"%s, ligne %d" % [tag,row])
			check(shop.comparison_rows[1][0].text == "Dégâts directs de base","%s : dégâts directs de base" % tag)
			verify_bars(shop,card,[reference.type,card.type],[154,196,238,280],true)
			check(part_is(shop,382,71,"choisie_24","Renfort choisi","a7edbf") and not part_is(shop,682,71,"choisie_24","Renfort choisi","a7edbf"),"%s : repère du renfort choisi" % tag)
			verify_offer(shop,p,side,card,tag)
			var common: bool = reference.family == card.family
			note("common_family" if common else "separate_family")
			for column in range(2):
				var entry: Dictionary = [reference,card][column]
				var x: float = 324+300*column
				var role_tag: String = ROLE_TAGS.split(" ")[entry.type-6]
				var size: int = 16 if role_tag.begins_with("si_") else 24
				var chip: Node = shop.comparison.layer.get_node_or_null("Role%d" % entry.type)
				var title: String = {9:"Explosion à l’impact",39:"Mort de la cible sous 4 s",44:"Mort de la cible sous 4 s",40:"Dégâts croissants par vague",45:"Dégâts croissants par vague"}.get(entry.type,entry.role)
				check(chip is Panel and rel(shop,chip) == Vector2(x-6,320) and chip.size == Vector2(288,36) and chip.tooltip_text == "Par rapport à l’unité de base (%s)\n%s" % [Model.ROSTER[entry.family].name,entry.tradeoff] and chip.mouse_filter == Control.MOUSE_FILTER_STOP,"%s : bandeau du rôle de %s" % [tag,entry.name])
				check(icon_at(shop,"res://assets/ui/icons/%s_%d.png" % [role_tag,size],Vector2(x+12-size/2,338-size/2)) and label_at(shop,title,Vector2(x+30,326),14,"f3dca7"),"%s : rôle « %s » de %s" % [tag,title,entry.name])
				note("roles")
				var family: String = Model.ROSTER[entry.family].name
				var tiles: Array = decor(shop).filter(func(node): return node is Portraits.Portrait and node.name == "Family%d" % column)
				if common and column == 1: check(tiles.is_empty(),"%s : un seul portrait de famille commune" % tag);continue
				var width: int = roundi(shop.comparison_headers[1].get_theme_font("font").get_string_size(family,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)
				var left: float = 612-(44+width)/2 if common else x
				check(tiles.size() == 1 and rel(shop,tiles[0]) == Vector2(left,365) and tiles[0].texture == Portraits.unit(entry.family) and label_at(shop,family,Vector2(left+44,373),15),"%s : famille de %s" % [tag,entry.name])
				if common:
					check(left > 478,"%s : famille commune centrée entre les colonnes" % tag)
					for joint_side in range(2):
						var joint: Node = shop.comparison.layer.get_node_or_null("Joint%d" % joint_side)
						var u: float = 462+300*joint_side
						check(joint is Line2D and joint.points == PackedVector2Array([Vector2(u,356),Vector2(u,384),Vector2(left-10 if joint_side == 0 else left+44+width+10,384)]) and joint.default_color == Color("78ad98") and joint.width == 2,"%s : lien %d vers la famille commune" % [tag,joint_side])
			check(label_at(shop,"Rôle",Vector2(24,326),16) and label_at(shop,"Talents en commun" if common else "Talents partagés avec",Vector2(24,373),16) and not has_text(shop,TALENTS) and not shop.comparison.layer.has_node("SameTree") and not label_at(shop,card.name,Vector2(24,418),15),"%s : rôle et talents, sans la note générique" % tag)
			check(decor(shop).filter(func(node): return node.get_script() != null and node.get("count") != null).is_empty(),"%s : pas de silhouettes entre renforts" % tag)
			switcher = shop.comparison.switcher
			check(switcher != null and switcher.text == "Voir la fiche détaillée" and switcher.has_focus() and switcher.get_child(0).texture == Portraits.unit(card.type),"%s : bouton de retour à la fiche détaillée" % tag)
			if switcher != null and n%5 == 0:
				switcher.pressed.emit()
				note("pair_back")
				check(not shop.comparison.paired and shop.comparison_title.text == "Comparer · "+card.name and shop.comparison.switcher.has_focus(),"%s : retour à la fiche détaillée" % tag)
		check(JSON.stringify(p.data) == before,"Faction %d : comparer les renforts ne change ni choix ni achat" % side)
	p.blocked = true
	compare(shop,1)
	check(shop.comparison.switcher == null,"Faction %d : profil bloqué, pas de bascule" % side)
	shop._close_comparison()
	shop._toggle_comparison()
	check(not shop.comparison_overlay.visible,"Faction %d : bascule sans effet hors du comparatif" % side)
	shop.free()

# ---------------------------------------------------------------- navigation
func key(code: Key) -> InputEventKey:
	var event := InputEventKey.new();event.keycode = code;event.pressed = true;return event

func verify_navigation(side: int) -> void:
	var p := profile_with(side,200,100000)
	var shop := open_shop(p,side)
	var cards: Array = shop.all_cards
	var before := JSON.stringify(p.data)
	var prev: Button = shop.comparison.nav_buttons[0];var next: Button = shop.comparison.nav_buttons[1]
	check(prev.get_parent() == shop.comparison_overlay and prev.position == Vector2(46,362) and next.position == Vector2(1126,362) and prev.size == Vector2(108,76),"Faction %d : boutons de navigation sur le voile" % side)
	check(shop.comparison.nav_tiles[0].position == Vector2(36,6) and shop.comparison.nav_tiles[1].position == Vector2(8,6) and shop.comparison.nav_tiles[0].size == Vector2(64,64),"Faction %d : portraits des voisines" % side)
	check(shop.comparison.position_label.position == Vector2(780,20) and shop.comparison.position_label.get_parent() == shop.comparison_panel,"Faction %d : rang dans la faction en haut à droite" % side)
	compare(shop,0)
	for n in range(cards.size()):
		check(shop.comparison.current == n and shop.page == n/2 and shop.comparison_headers[2].text == cards[n].name and shop.comparison.position_label.text == "%d / %d" % [n+1,cards.size()],"Faction %d : fiche %d" % [side,n])
		for direction in range(2):
			var target: int = n+2*direction-1
			var button: Button = shop.comparison.nav_buttons[direction]
			var active: bool = target >= 0 and target < cards.size()
			check(button.visible == active and button.disabled == not active,"Faction %d, fiche %d : direction %d %s" % [side,n,direction,"active" if active else "masquée"])
			var badge: Node = button.get_node("Status")
			if active:
				var state: Dictionary = ShopMarks.card_state(shop.profile,side,cards[target])
				var status_tag: String = "choisie_24" if state.chosen else state.status_tag
				var radius: int = ShopMarks.width_of(status_tag)/2
				note("neighbour_plain" if status_tag.is_empty() else "neighbour_status")
				check(button.tooltip_text == cards[target].name+"\n"+("Renfort choisi" if state.chosen else "Achat possible" if status_tag.is_empty() else state.status),"Faction %d, fiche %d : statut de la voisine au survol" % [side,n])
				check(badge.visible == not status_tag.is_empty() and (status_tag.is_empty() or (badge.tag == status_tag and badge.position == Vector2((19 if direction == 0 else 89)-radius,55-radius))) and button.get_node("Arrow").position.y == (9.0 if status_tag.is_empty() else -4.0),"Faction %d, fiche %d : pastille de statut de la voisine (%s)" % [side,n,status_tag])
			if active: check(button.accessibility_name == ["Recrue précédente","Recrue suivante"][direction]+" : "+cards[target].name and shop.comparison.nav_tiles[direction].texture == Portraits.unit(cards[target].type),"Faction %d, fiche %d : voisine %s" % [side,n,cards[target].name])
			else: note("nav_ends")
		if n%2 == 1 and n+1 < cards.size(): note("nav_pages")
		if n < cards.size()-1:
			if n%3 == 0: next.pressed.emit();note("nav_buttons")
			else: shop._input(key(KEY_RIGHT));note("nav_keys")
		check(shop.comparison_close.has_focus(),"Faction %d : focus sur le retour après la navigation" % side)
	shop._input(key(KEY_RIGHT))
	check(shop.comparison.current == cards.size()-1,"Faction %d : pas de fiche après la dernière" % side)
	shop._input(key(KEY_LEFT));prev.pressed.emit()
	check(shop.comparison.current == cards.size()-3 and shop.page == (cards.size()-3)/2,"Faction %d : retour en arrière, au clavier puis au clic" % side)
	shop._unhandled_key_input(key(KEY_ESCAPE))
	check(not shop.comparison_overlay.visible and shop.page == (cards.size()-3)/2 and root.gui_get_focus_owner() == shop.compare_buttons[(cards.size()-3)%2] and shop.comparison.layer == null,"Faction %d : Échap ramène à la page de la dernière fiche, sur son bouton Comparer" % side)
	note("escape")
	var page: int = shop.page
	shop._input(key(KEY_LEFT));shop._step_comparison(-1)
	check(not shop.comparison_overlay.visible and shop.page == page,"Faction %d : flèches sans effet hors du comparatif" % side)
	# Hors du comparatif, les flèches restent au focus de la page : un vrai événement doit quitter le bouton Comparer.
	var focused: Control = root.gui_get_focus_owner()
	root.push_input(key(KEY_LEFT if (cards.size()-3)%2 == 1 else KEY_RIGHT))
	check(root.gui_get_focus_owner() != focused and root.gui_get_focus_owner() != null and not shop.comparison_overlay.visible,"Faction %d : hors du comparatif, la flèche déplace le focus de la page" % side)
	compare(shop,2)
	root.push_input(key(KEY_RIGHT))
	check(shop.comparison.current == 3 and shop.comparison_close.has_focus(),"Faction %d : dans le comparatif, un vrai événement de flèche change de fiche sans déplacer le focus" % side)
	shop._close_comparison()
	# La demande de comparaison au renfort suit la navigation, mais le bouton Comparer rouvre la fiche détaillée.
	for card in cards: p.buy_shop_unit(side,card.id)
	p.select_shop_unit(side,cards[0].id)
	before = JSON.stringify(p.data)
	compare(shop,4)
	shop.comparison.switcher.pressed.emit()
	shop._input(key(KEY_RIGHT))
	check(shop.comparison.paired and shop.comparison.current == 5 and shop.comparison_title.text == "Comparer les renforts","Faction %d : la comparaison au renfort reste pendant la navigation" % side)
	note("requested_kept")
	shop._input(key(KEY_LEFT));shop._input(key(KEY_LEFT));shop._input(key(KEY_LEFT));shop._input(key(KEY_LEFT));shop._input(key(KEY_LEFT))
	check(shop.comparison.current == 0 and not shop.comparison.paired and shop.comparison.switcher == null,"Faction %d : sur la fiche du renfort lui-même, détail habituel" % side)
	shop._input(key(KEY_RIGHT))
	check(shop.comparison.paired and shop.comparison.current == 1,"Faction %d : la demande reprend sur la fiche suivante" % side)
	shop._close_comparison();compare(shop,6)
	check(not shop.comparison.paired and shop.comparison_title.text == "Comparer · "+cards[6].name,"Faction %d : le bouton Comparer rouvre la fiche détaillée" % side)
	note("requested_reset")
	check(JSON.stringify(p.data) == before,"Faction %d : naviguer ne change ni choix ni achat" % side)
	shop._close_comparison()
	shop.free()

## Bandeau de déblocage de la recrue comparée au renfort choisi (c94b8d83).
func verify_offer(shop: ShopScreen, p: Profile, side: int, card: Dictionary, tag: String) -> void:
	var band: Node = shop.comparison.layer.get_node_or_null("Offer")
	check(band is Panel and rel(shop,band) == Vector2(14,413) and band.size == Vector2(912,66) and band.get_theme_stylebox("panel").bg_color == Color("213d33"),"%s : bandeau de déblocage du renfort comparé" % tag)
	if band == null: return
	check(label_at(shop,card.name,Vector2(88,421),15,"f3dca7") and band.get_child(0) is Portraits.Portrait and band.get_child(0).texture == Portraits.unit(card.type),"%s : nom et portrait dans le bandeau" % tag)
	var bank: Dictionary = p.data.banks[side]
	var wins: int = int(p.campaign_status(side).completed);var needed: int = int(card.get("unlock_missions",0));var missing: int = int(card.po)-int(bank.resource)
	if bank.shop_owned.has(card.id):
		note("offer_owned")
		check(part_is(shop,88,447,"possedee_24","Renfort débloqué","c5e7cc"),"%s : renfort débloqué" % tag)
	else:
		check(part_is(shop,88,447,"po_16","Déblocage · %d PO" % card.po,"efe4c9"),"%s : prix du déblocage" % tag)
		if wins < needed:
			note("offer_locked");check(part_is(shop,332,430,ShopMarks.LOCK,"%d / %d missions réussies" % [wins,needed],"b4d7d1",wins,needed),"%s : missions manquantes" % tag)
		else: check(part_is(shop,332,433,"choisie_24","Missions requises réussies" if missing > 0 else "Achat possible","a7edbf"),"%s : missions réussies" % tag)
		if missing > 0: note("offer_coins");check(part_is(shop,632,430,"po_16","Il manque %d PO" % missing,"f6ce83",bank.resource,card.po),"%s : PO manquantes" % tag)
		elif wins < needed: check(part_is(shop,632,433,"po_16","Solde · %d PO" % bank.resource,"f6ce83"),"%s : solde" % tag)
		else: note("offer_buy");check(part_is(shop,632,433,"po_16","Après achat · %d PO" % (-missing),"f6ce83"),"%s : solde après achat" % tag)

## Renfort comparé pas encore débloqué (c94b8d83) et statut des voisines (00907c6e), avec 80 missions réussies et 1 000 PO.
func verify_offers(side: int) -> void:
	var p := profile_with(side,80,1000)
	var shop := open_shop(p,side)
	var cards: Array = shop.all_cards
	check(p.buy_shop_unit(side,cards[0].id) and p.select_shop_unit(side,cards[0].id),"Faction %d : premier renfort débloqué et choisi" % side)
	var before := JSON.stringify(p.data)
	for n in range(1,cards.size()):
		compare(shop,n)
		shop.comparison.requested = true;shop._show_comparison(n)
		check(shop.comparison.paired,"%s : comparaison au renfort choisi" % cards[n].name)
		verify_offer(shop,p,side,cards[n],cards[n].name)
		for direction in range(2):
			var target: int = n+2*direction-1
			if target < 0 or target >= cards.size(): continue
			var button: Button = shop.comparison.nav_buttons[direction]
			var state: Dictionary = ShopMarks.card_state(p,side,cards[target])
			var status_tag: String = "choisie_24" if state.chosen else state.status_tag
			var badge: Node = button.get_node("Status")
			note("neighbour_plain" if status_tag.is_empty() else "neighbour_status")
			check(button.tooltip_text == cards[target].name+"\n"+("Renfort choisi" if state.chosen else "Achat possible" if status_tag.is_empty() else state.status) and badge.visible == not status_tag.is_empty() and (status_tag.is_empty() or badge.tag == status_tag),"%s : statut de la voisine %s (%s)" % [cards[n].name,cards[target].name,status_tag])
	shop._close_comparison()
	check(JSON.stringify(p.data) == before,"Faction %d : la comparaison ne change pas le profil" % side)
	shop.free()
