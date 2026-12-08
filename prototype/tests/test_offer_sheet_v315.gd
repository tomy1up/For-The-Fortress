extends SceneTree
## Aperçus sur la miniature du détail des offres (v0.315) : trois maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026.
## - Forge ardente (22597391) : défenseur qui gagnerait un niveau à la prochaine vague gagnée, déploiement inchangé, et son emplacement.
## - Promotion et Ascension (750bfbf9) : défenseurs améliorés dès le choix, leurs emplacements, puis leurs lignes sous la légende des statistiques.
## - Zones d'effet (0aaf160f) : partie du trajet où Dernier rempart, Embuscade et Dernier carré s'appliquent, route par route, avec un bouton par entrée.
## Valeurs écrites telles quelles d'après les ateliers de Codex. Chaque aperçu est comparé à la partie jouée : fin de vague, choix, dégâts selon la position.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const Maps = preload("res://scripts/map_definition.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const OfferMaps = preload("res://scripts/offer_maps.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Miniature = preload("res://scripts/campaign_miniature.gd")
const GOLD := "f5cb70"
const MUTED := "83ac9d"
const ZONE_CODES := [28,29,74]
## Miniature de zone qui note, pendant son dessin, le tracé de la zone puis le décor.
class Probe extends OfferMaps.RouteMap:
	var calls: Array[String] = []
	func _draw_route_marks(layout: Dictionary) -> void:
		calls.append("zone")
		super._draw_route_marks(layout)
	func pieces(layout: Dictionary) -> Array[Dictionary]:
		calls.append("décor")
		return super.pieces(layout)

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
	verify_forge_rule()
	verify_zone_rules()
	await verify_drawing()
	for side in range(2):
		await verify_forge(side)
		await verify_levels(side)
		await verify_zones(side)
		await verify_keyboard(side)
		verify_refresh(side)
	for key in ["rule_forge","rule_zone","band","forge_target","forge_tie","forge_nobody","forge_maxed","forge_six","levels_some","levels_six","levels_none","levels_top",
			"zone_single","zone_entries","zone_old","zone_selected","keyboard","drawn","forge_kept","forge_rebuilt","zone_kept"]:
		check(tally.get(key,0) > 0,"Cas rencontré : "+key)
	print("Cas rencontrés : ",tally)
	print("OFFER_SHEET_V315_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
## Partie en Héroïque (bonus héroïques du chapitre 14) sur `map_id` (le Gué par défaut), défenseurs posés et améliorés pour de vrai :
## `levels` donne le niveau par emplacement (0 : vide), `types` le type relatif à la faction (par défaut emplacement modulo 3).
func scene(side: int, map_id: String = "", levels: Array = [], types: Array = []) -> Node:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	var m := Model.new(true,Maps.for_id(map_id) if not map_id.is_empty() else {})
	check(m.configure_difficulty(1) and m.configure_heroic_bonuses(14),"Héroïque, chapitre 14")
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	m.gold = 50000
	for slot in range(levels.size()):
		if levels[slot] == 0: continue
		var type: int = (0 if side == 0 else 3)+(types[slot] if slot < types.size() else slot%3)
		check(m.buy(slot,type),"Achat en %d" % slot)
		for level in range(1,levels[slot]): check(m.upgrade(slot),"Amélioration en %d" % slot)
	return s

## Propose `code` dans la première carte à la vague 4 (offre héroïque à partir du code 60).
func offer(s: Node, code: int) -> void:
	var m = s.model
	m.wave = 4
	m.phase = "bonus"
	m.heroic_choice = code >= 60
	m.bonus_offer.assign([code,Model.H_ARSENAL] if code >= 60 else [code,0,1])

func show(s: Node) -> void:
	s._update_bonus_panel()
	s._open_bonus_details(0)

func state_of(m) -> String:
	return JSON.stringify([m.gold,m.fortress_hp,m.max_hp,m.bonuses,m.defenders,m.bonus_offer,m.wave,m.phase,m.total_income,str(m.rng.state)])

func width(item: Label, text: String, size: int) -> float:
	return item.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

## Libellé construit comme `_label` : la taille, posée avant la police, peut être portée à celle du texte en police par défaut (16 px).
func label_ok(item: Node, text: String, area: Rect2, font: int, ink: String) -> bool:
	if not item is Label: return false
	var face: Font = item.get_theme_font("font")
	var natural := Vector2(maxf(width(item,text,16),width(item,text,font))+1.0,maxf(face.get_height(16),face.get_height(font))+2.0)
	var sized: bool = item.size.x >= area.size.x-0.01 and item.size.y >= area.size.y-0.01 and item.size.x <= maxf(area.size.x,natural.x)+0.01 and item.size.y <= maxf(area.size.y,natural.y)
	return item.text == text and item.position.is_equal_approx(area.position) and sized and item.get_theme_font_size("font_size") == font and item.get_theme_color("font_color") == Color(ink) \
		and item.mouse_filter == Control.MOUSE_FILTER_IGNORE and item.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT and width(item,text,font) <= area.size.x

## Cadre à coins de 4 px, bordé de 1 px si `border` est donné.
func frame_ok(item: Node, area: Rect2, fill: String, border: String = "") -> bool:
	if not item is Panel: return false
	var style: StyleBoxFlat = item.get_theme_stylebox("panel") as StyleBoxFlat
	var edge: int = 0 if border.is_empty() else 1
	return style != null and style.bg_color == Color(fill) and (border.is_empty() or style.border_color == Color(border)) and style.border_width_left == edge and style.border_width_top == edge \
		and style.border_width_right == edge and style.border_width_bottom == edge and style.corner_radius_top_left == 4 and style.corner_radius_bottom_right == 4 \
		and item.position == area.position and item.size == area.size and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func picture_ok(item: Node, area: Rect2, icon: String) -> bool:
	return item is TextureRect and item.position == area.position and item.size == area.size and item.texture == Portraits.icon(icon) and item.texture != null and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func portrait_ok(item: Node, area: Rect2, defender: Dictionary) -> bool:
	return item is Portraits.Portrait and item.position == area.position and item.size == area.size and item.texture == Portraits.unit(defender.type) \
		and item.badge == Portraits.badge_for(defender.level,defender.get("branch",-1)) and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func all_ignore(node: Node) -> bool:
	for child in node.get_children():
		if child is Control and child.mouse_filter != Control.MOUSE_FILTER_IGNORE and not child is Button: return false
		if not all_ignore(child): return false
	return true

## Miniature de la carte jouée, à sa place, avec un repère par défenseur posé (losange puis point), doré pour les bénéficiaires.
func expect_map(map: Node, area: Rect2, m, targets: Array, tag: String) -> void:
	check(map is Control and map.get_script() == Miniature and map.position == area.position and map.size == area.size and map.faction == m.faction \
		and map.definition.get("id","") == m.map_definition.id and map.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : miniature de %s" % [tag,m.map_definition.id])
	if not map is Control or map.get_script() != Miniature: return
	var points: PackedVector2Array = map.geometry().slots
	var occupied: Array[int] = []
	for slot in range(m.defenders.size()):
		if not m.defenders[slot].is_empty(): occupied.append(slot)
	var children: Array = map.get_children()
	check(points.size() == m.defenders.size() and children.size() == 2*occupied.size(),"%s : %d repères" % [tag,occupied.size()])
	if children.size() != 2*occupied.size(): return
	for rank in range(occupied.size()):
		var slot: int = occupied[rank]
		var chosen: bool = slot in targets
		var w: float = 9.0 if chosen else 6.0
		var h: float = 5.2 if chosen else 3.2
		var p: Vector2 = points[slot]
		var line = children[2*rank]
		var pin = children[2*rank+1]
		check(line is Line2D and line.points == PackedVector2Array([p+Vector2(0,-h),p+Vector2(w,0),p+Vector2(0,h),p+Vector2(-w,0),p+Vector2(0,-h)]) and line.width == (3.0 if chosen else 2.0) \
			and line.default_color == Color(GOLD if chosen else MUTED) and line.antialiased,"%s : losange de l'emplacement %d" % [tag,slot])
		check(pin is ColorRect and pin.size == Vector2(4,4) and pin.position == p-Vector2(2,2) and pin.color == Color(GOLD if chosen else MUTED) and pin.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : point de l'emplacement %d" % [tag,slot])

## Fiche ouverte : aperçu à la place du texte (gardé, caché), titre attendu.
func expect_place(s: Node, title: String, tag: String) -> Control:
	var sheet: Control = s.bonus_sheets[0]
	check(sheet != null and sheet.get_parent() == s.bonus_impact_scrollers[0] and not s.bonus_impacts[0].visible and all_ignore(sheet) and sheet.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : aperçu à la place du texte" % tag)
	check(s.bonus_impact_titles[0].text == title and s.bonus_impact_titles[0].visible and not s.bonus_paid_note.visible,"%s : titre « %s »" % [tag,title])
	check(s.bonus_impacts[0].text == Main._tie_percent(s._bonus_impact_text(s.model.bonus_offer[0])),"%s : texte de l'aperçu gardé" % tag)
	return sheet

func scrollbar(s: Node) -> bool:
	await process_frame
	await process_frame
	return s.bonus_impact_scrollers[0].get_v_scroll_bar().visible

## Point à la distance `d` le long de `path`.
func point_at(path: Array, d: float) -> Vector2:
	var walked := 0.0
	for i in range(1,path.size()):
		var step: float = Vector2(path[i-1]).distance_to(path[i])
		if walked+step >= d: return Vector2(path[i-1]).lerp(path[i],(d-walked)/step)
		walked += step
	return Vector2(path[-1])

func polyline_length(points: PackedVector2Array) -> float:
	var total := 0.0
	for i in range(1,points.size()): total += points[i-1].distance_to(points[i])
	return total

# ---------------------------------------------------------------- constantes
func verify_constants() -> void:
	check(OfferMaps.CODES == [Model.H_FORGE,Model.B_PROMOTION,Model.B_ASCENSION,Model.B_LAST,Model.B_AMBUSH,Model.H_LAST_SQUARE] and [Model.H_FORGE,Model.B_PROMOTION,Model.B_ASCENSION,Model.B_LAST,Model.B_AMBUSH,Model.H_LAST_SQUARE] == [62,43,54,28,29,74],"Six offres concernées")
	check(OfferMaps.ALONE == [OfferMaps.FORGE,OfferMaps.ZONE],"Forge et zones seules")
	check(OfferMaps.TITLES == {OfferMaps.FORGE:"À la prochaine vague gagnée, avec cette défense",OfferMaps.ZONE:"Zone d’effet sur le trajet des ennemis"},"Titres de Codex")
	check(OfferMaps.LEVELS_TITLE == "%d défenseur%s amélioré%s dès le choix · Gratuit" and OfferMaps.NO_LEVELS_TITLE == "Aucun défenseur éligible","Titres des niveaux")
	check(OfferMaps.FORGE_SIZE == Vector2(994,196) and OfferMaps.FORGE_TILE == Vector2(445,94) and OfferMaps.FORGE_MAP == Rect2(464,0,365,186) and OfferMaps.FRAME == ["1d3028","586f55"],"Forge : fiche, cadre, miniature")
	check(OfferMaps.LEVEL_ROW == Vector2(498,35) and OfferMaps.LEVEL_STEP == 39.0 and OfferMaps.LEVELS_MAP == Rect2(525,0,440,230) and OfferMaps.STATS_TOP == 278.0 and OfferMaps.LEVELS_HEIGHT == 234.0,"Niveaux : lignes, miniature, statistiques")
	check(OfferMaps.ZONE_SIZE == Vector2(994,244) and OfferMaps.ZONE_MAP == Rect2(0,0,575,240) and OfferMaps.ZONE_BUTTON == Rect2(605,111,105,36) and OfferMaps.ZONE_BUTTON_STEP == 116.0,"Zones : fiche, miniature, boutons")
	check(OfferMaps.TARGET_INK == Color(GOLD) and OfferMaps.OTHER_INK == Color(MUTED) and OfferMaps.ZONE_INK == Color("a7e4f0") and OfferMaps.LEVEL_INK == Color("c4e3a8"),"Teintes de Codex")
	check(OfferMaps.RouteMap.BAND_EDGE == Color("193237") and OfferMaps.RouteMap.BAND_INK == Color("a7e4f0") and OfferMaps.RouteMap.PIN_INK == Color("c9f3f8") and OfferMaps.RouteMap.BAND_WIDTHS == [9.0,5.0] and OfferMaps.RouteMap.PIN_RADII == [5.0,3.0],"Tracé de la zone")
	check(OfferMaps.facts(0,Model.new()).is_empty() and OfferMaps.facts(Model.B_REPAIRS,Model.new()).is_empty(),"Autres offres : aucun aperçu sur la miniature")

# ---------------------------------------------------------------- règles partagées
## Forge : l'emplacement annoncé est celui que la fin de vague fait monter, sur 64 défenses de trois emplacements et six défenses de six emplacements.
func verify_forge_rule() -> void:
	var defenses: Array = []
	for a in range(4):
		for b in range(4):
			for c in range(4): defenses.append(["",[a,b,c]])
	for six in [[2,2,1,3,1,2],[3,3,3,3,3,3],[1,1,1,1,1,1],[0,0,0,0,0,2],[3,0,2,0,1,0],[0,0,0,0,0,0]]: defenses.append(["mine_crystals",six])
	for side in range(2):
		for entry in defenses:
			var m := Model.new(true,Maps.for_id(entry[0]) if not entry[0].is_empty() else {})
			m.faction = side
			m.gold = 50000
			var levels: Array = entry[1]
			var expected: int = -1
			for slot in range(levels.size()):
				if levels[slot] == 0: continue
				check(m.buy(slot,(0 if side == 0 else 3)+slot%3),"Achat")
				for level in range(1,levels[slot]): m.upgrade(slot)
				if levels[slot] < 3 and (expected < 0 or levels[slot] < levels[expected]): expected = slot
			check(m.forge_target() == expected,"Forge %s, faction %d : emplacement %d" % [levels,side,expected])
			var before: Array = m.defenders.duplicate(true)
			var gold: int = m.gold
			m.bonuses.append(Model.H_FORGE)
			m._wave_cleared_bonuses()
			var changed: Array[int] = []
			for slot in range(before.size()):
				if not before[slot].is_empty() and m.defenders[slot].level != before[slot].level: changed.append(slot)
			check(changed == ([] if expected < 0 else [expected]) and (expected < 0 or m.defenders[expected].level == before[expected].level+1) and m.gold == gold,"Forge %s, faction %d : fin de vague jouée = annoncée" % [levels,side])
			note("rule_forge")

## Zones : sur les 181 cartes de la campagne, chaque route, dans les deux factions, avec les règles actuelles et les anciennes : le bonus du combat change
## exactement à la limite annoncée ; le tracé de la miniature est la partie de la route mesurée sur le plateau, reportée sur la miniature.
func verify_zone_rules() -> void:
	var ids: Array[String] = []
	for number in range(1,201):
		var id: String = str(Catalogue.definition(number).get("map_id",""))
		if not id.is_empty() and id not in ids: ids.append(id)
	check(ids.size() == 181,"181 cartes de campagne (%d)" % ids.size())
	var drawn := OfferMaps.RouteMap.new()
	drawn.size = OfferMaps.ZONE_MAP.size
	for id in ids:
		var m := Model.new(true,Maps.for_id(id))
		var routes: Array = m.map_definition.get("routes",[m.map_definition])
		check(routes.size() == maxi(1,m.routes.size()),"%s : routes du plateau" % id)
		drawn.show_map(id)
		var layout: Dictionary = drawn.geometry()
		check(layout.paths.size() == routes.size(),"%s : une ligne de la miniature par route" % id)
		var board: PackedVector2Array = layout.board
		var factor: float = (board[1].x-board[0].x)/(2.0*float(m.map_definition.size.x))
		for side in range(2):
			for recent in [true,false]:
				m.faction = side
				m.rules_v271 = recent
				m.rules_v261 = recent
				var expected: Dictionary = {
					Model.B_LAST:[false,0.65,0.25],
					Model.B_AMBUSH:[true,0.5 if side == 1 and recent else 0.35,0.25],
					Model.H_LAST_SQUARE:[false,0.75 if recent else 0.80,1.50 if recent else 1.00]}
				for code in ZONE_CODES:
					var rule: Dictionary = m.zone_rule(code)
					var want: Array = expected[code]
					check(rule.near_entry == want[0] and is_equal_approx(rule.threshold,want[1]) and is_equal_approx(rule.bonus,want[2]),"%s, faction %d, %s : zone de %d" % [id,side,"actuelle" if recent else "ancienne",code])
					for index in range(routes.size()):
						var route: Dictionary = routes[index]
						var length: float = float(route.path_length)
						var victim: Dictionary = {"type":1,"route_id":route.get("id","main"),"distance":0.0}
						check(is_equal_approx(m.enemy_route_length(victim),length) and is_equal_approx(Maps.measured_length(route.path_points),length),"%s : longueur de la route %d" % [id,index])
						for delta in [-0.001,0.001]:
							victim.distance = length*(float(rule.threshold)+delta)
							var inside: bool = delta < 0 if rule.near_entry else delta > 0
							check(is_equal_approx(m._victim_bonus("direct",victim,[code]),float(want[2]) if inside else 0.0),"%s, route %d, %d : bonus de part et d'autre de la limite" % [id,index,code])
						note("rule_zone")
						if side == 1 or not recent: continue
						# Tracé : la partie du plateau entre les limites, puis son report sur la miniature (projection isométrique de la miniature).
						var start: float = 0.0 if rule.near_entry else float(rule.threshold)
						var end: float = float(rule.threshold) if rule.near_entry else 1.0
						var on_board: PackedVector2Array = OfferMaps.RouteMap.band(PackedVector2Array(route.path_points),route.path_points,start,end)
						check(absf(polyline_length(on_board)-(end-start)*length) < 0.001 and on_board[0].distance_to(point_at(route.path_points,start*length)) < 0.001 \
							and on_board[-1].distance_to(point_at(route.path_points,end*length)) < 0.001,"%s, route %d, %d : zone sur le plateau" % [id,index,code])
						var on_map: PackedVector2Array = OfferMaps.RouteMap.band(layout.paths[index],route.path_points,start,end)
						var same: bool = on_map.size() == on_board.size()
						for k in range(mini(on_map.size(),on_board.size())):
							same = same and on_map[k].distance_to(board[0]+Miniature.project(on_board[k])*factor) < 0.01
						check(same,"%s, route %d, %d : zone reportée sur la miniature" % [id,index,code])
						drawn.start = start
						drawn.end = end
						drawn.selected = index
						check(drawn.highlighted(layout) == on_map and drawn.limit(on_map) == (on_map[-1] if rule.near_entry else on_map[0]),"%s, route %d : tracé et limite dessinés" % [id,index])
						note("band")
	drawn.free()

## La miniature dessine le tracé de la zone avant le décor (sur la chaussée, sous les pièces), au Gué et à la Grotte aux Cristaux.
func verify_drawing() -> void:
	for id in ["valley_ford","mine_crystals"]:
		var probe := Probe.new()
		probe.size = OfferMaps.ZONE_MAP.size
		probe.end = 0.5
		probe.show_map(id)
		root.add_child(probe)
		await process_frame
		await process_frame
		check(probe.calls.size() >= 2 and probe.calls.slice(0,2) == ["zone","décor"],"%s : tracé dessiné avant le décor (%s)" % [id,probe.calls])
		note("drawn")
		probe.free()

# ---------------------------------------------------------------- Forge ardente (H-03)
func verify_forge(side: int) -> void:
	# Défense, types relatifs, carte, bénéficiaire attendu, cas.
	var cases: Array = [[[0,1,1],[0,0,0],"",1,"forge_tie"],[[3,2,3],[],"",1,"forge_target"],[[2,1,1],[],"",1,"forge_target"],[[3,3,3],[],"",-1,"forge_maxed"],
		[[],[],"",-1,"forge_nobody"],[[2,2,1,3,1,2],[],"mine_crystals",2,"forge_six"]]
	for entry in cases:
		var s = scene(side,entry[2],entry[0],entry[1])
		var m = s.model
		var tag: String = "Faction %d, Forge %s" % [side,entry[0]]
		offer(s,Model.H_FORGE)
		var before: String = state_of(m)
		show(s)
		check(state_of(m) == before,"%s : lecture seule" % tag)
		var target: int = entry[3]
		check(m.forge_target() == target,"%s : bénéficiaire %d" % [tag,target])
		var sheet: Control = expect_place(s,OfferMaps.TITLES[OfferMaps.FORGE],tag)
		if sheet == null: continue
		check(sheet.custom_minimum_size == Vector2(994,196) and sheet.get_child_count() == (1 if target < 0 else 2),"%s : fiche de 994 × 196 px" % tag)
		# Fiche de hauteur fixe : la barre de défilement se contrôle sur deux cas, pour tenir dans les 120 images de la régression.
		if entry[4] in ["forge_nobody","forge_six"]: check(not await scrollbar(s),"%s : sans barre de défilement" % tag)
		var box = sheet.get_child(0)
		check(frame_ok(box,Rect2(0,0,445,94),"1d3028","586f55"),"%s : cadre" % tag)
		if target < 0:
			check(box.get_child_count() == 3 and picture_ok(box.get_child(0),Rect2(14,15,24,24),"niveau_24"),"%s : pictogramme du niveau" % tag)
			var reason: String = "Aucun défenseur déployé" if entry[0].is_empty() else "Tous les défenseurs sont au moins niveau 3"
			check(label_ok(box.get_child(1),reason,Rect2(50,14,375,25),17,"d4c195"),"%s : « %s »" % [tag,reason])
			check(label_ok(box.get_child(2),"Une future recrue pourra en bénéficier.",Rect2(50,47,375,23),14,"b1c5b9"),"%s : rappel" % tag)
		else:
			var unit: Dictionary = m.defenders[target]
			check(box.get_child_count() == 5 and portrait_ok(box.get_child(0),Rect2(15,13,57,65),unit),"%s : portrait du bénéficiaire" % tag)
			check(label_ok(box.get_child(1),str(Model.ROSTER[unit.type].name),Rect2(90,14,330,25),18,"e0dbbf"),"%s : nom" % tag)
			check(picture_ok(box.get_child(2),Rect2(90,48,24,24),"niveau_24"),"%s : pictogramme du niveau" % tag)
			check(label_ok(box.get_child(3),"Niveau %d  →  %d" % [unit.level,unit.level+1],Rect2(124,48,150,25),17,"c4e3a8"),"%s : niveau gagné" % tag)
			check(label_ok(box.get_child(4),"Gratuit",Rect2(343,50,80,22),15,"c4e3a8"),"%s : gratuit" % tag)
			expect_map(sheet.get_child(1),Rect2(464,0,365,186),m,[target],tag)
		note(entry[4])
		# Partie jouée : le choix ne change aucun niveau ; la fin de vague gagnée fait monter le bénéficiaire annoncé, sans or.
		var defenders: Array = m.defenders.duplicate(true)
		var gold: int = m.gold
		check(m.choose_bonus(Model.H_FORGE) and m.defenders == defenders and m.gold == gold,"%s : choix sans effet immédiat" % tag)
		m._wave_cleared_bonuses()
		for slot in range(defenders.size()):
			if defenders[slot].is_empty(): continue
			check(m.defenders[slot].level == defenders[slot].level+int(slot == target) and m.defenders[slot].paid == defenders[slot].paid,"%s : niveau joué en %d" % [tag,slot])
		check(m.gold == gold,"%s : or inchangé" % tag)
		s.free()

# ---------------------------------------------------------------- Promotion (R-44) et Ascension (R-55)
func verify_levels(side: int) -> void:
	var cases: Array = [[[1,2,3],"","levels_some"],[[1,2,3,1,2,3],"mine_crystals","levels_some"],[[1,1,1,1,1,1],"mine_crystals","levels_six"],[[3,3,3],"","levels_none"],[[],"","levels_none"]]
	for code in [Model.B_PROMOTION,Model.B_ASCENSION]:
		for entry in cases:
			var s = scene(side,entry[1],entry[0])
			var m = s.model
			var tag: String = "Faction %d, %s %s" % [side,Model.Campaign.BONUSES[code].name,entry[0]]
			offer(s,code)
			var before: String = state_of(m)
			show(s)
			check(state_of(m) == before,"%s : lecture seule" % tag)
			var targets: Array[int] = []
			for slot in range(m.defenders.size()):
				if m.defenders[slot].is_empty(): continue
				var level: int = m.defenders[slot].level
				if (code == Model.B_PROMOTION and level == 1) or (code == Model.B_ASCENSION and level <= 2): targets.append(slot)
			var count: int = targets.size()
			var title: String = "Aucun défenseur éligible" if count == 0 else "%d défenseur%s amélioré%s dès le choix · Gratuit" % [count,"s" if count > 1 else "","s" if count > 1 else ""]
			var sheet: Control = expect_place(s,title,tag)
			if sheet == null: continue
			var children: Array = sheet.get_children()
			if count == 0:
				check(children.size() == 1 and label_ok(children[0],"Ce bonus s’applique aux défenseurs déjà déployés et admissibles au moment du choix.",Rect2(0,0,970,25),16,"b1c5b9") \
					and sheet.custom_minimum_size == Vector2(994,234),"%s : explication seule" % tag)
				check(not await scrollbar(s),"%s : sans barre de défilement" % tag)
				note("levels_none")
			else:
				check(children.size() == count+2+count,"%s : %d lignes, miniature, légende, %d lignes de statistiques" % [tag,count,count])
				for rank in range(count):
					var card = children[rank]
					var unit: Dictionary = m.defenders[targets[rank]]
					var after: int = 2 if code == Model.B_PROMOTION else 3
					check(frame_ok(card,Rect2(0,39*rank,498,35),"1d3028") and card.get_child_count() == 3,"%s : ligne %d" % [tag,rank])
					if card.get_child_count() != 3: continue
					check(portrait_ok(card.get_child(0),Rect2(7,1,29,33),unit),"%s : portrait %d" % [tag,rank])
					check(label_ok(card.get_child(1),str(Model.ROSTER[unit.type].name),Rect2(48,7,245,24),16,"e0dbbf"),"%s : nom %d" % [tag,rank])
					check(label_ok(card.get_child(2),"Niveau %d  →  %d" % [unit.level,after],Rect2(332,7,153,24),16,"c4e3a8"),"%s : niveau %d" % [tag,rank])
				expect_map(children[count],Rect2(525,0,440,230),m,targets,tag)
				check(label_ok(children[count+1],"Statistiques après amélioration",Rect2(0,248,990,24),14,"d4c195"),"%s : légende des statistiques" % tag)
				var rows: Array = children.slice(count+2)
				var top: float = 278.0
				for row in rows:
					check(row is Panel and row.position == Vector2(0,top) and row.get_meta("slot") in targets,"%s : ligne de statistiques à y = %d" % [tag,int(top)])
					top += row.size.y+6.0
				check(sheet.custom_minimum_size == Vector2(994,top),"%s : hauteur de la fiche" % tag)
				check(await scrollbar(s),"%s : statistiques accessibles en faisant défiler" % tag)
				note(entry[2])
				# À l'ouverture, l'aperçu repart du haut.
				s.bonus_impact_scrollers[0].scroll_vertical = 250
				await process_frame
				var scrolled: bool = s.bonus_impact_scrollers[0].scroll_vertical > 0
				s._close_bonus_details()
				s._open_bonus_details(0)
				check(scrolled and s.bonus_impact_scrollers[0].scroll_vertical == 0 and s.bonus_sheets[0] == sheet,"%s : repart du haut à l'ouverture" % tag)
				note("levels_top")
			# Partie jouée : les niveaux annoncés dès le choix, sans or ni prix payé changé.
			var defenders: Array = m.defenders.duplicate(true)
			var gold: int = m.gold
			check(m.choose_bonus(code) and m.gold == gold,"%s : choix gratuit" % tag)
			for slot in range(defenders.size()):
				if defenders[slot].is_empty(): continue
				var want: int = (2 if code == Model.B_PROMOTION else 3) if slot in targets else defenders[slot].level
				check(m.defenders[slot].level == want and m.defenders[slot].paid == defenders[slot].paid,"%s : niveau joué en %d" % [tag,slot])
			s.free()

# ---------------------------------------------------------------- zones d'effet (R-29, R-30, H-15)
func verify_zones(side: int) -> void:
	for code in ZONE_CODES:
		for map_id in ["","mine_crystals"]:
			for recent in [true,false]:
				var s = scene(side,map_id,[1,1,1])
				var m = s.model
				m.rules_v271 = recent
				m.rules_v261 = recent
				var tag: String = "Faction %d, %s, %s, règles %s" % [side,Model.Campaign.BONUSES[code].name,m.map_definition.id,"actuelles" if recent else "anciennes"]
				offer(s,code)
				var before: String = state_of(m)
				show(s)
				check(state_of(m) == before,"%s : lecture seule" % tag)
				var rule: Dictionary = m.zone_rule(code)
				var sheet: Control = expect_place(s,"Zone d’effet sur le trajet des ennemis",tag)
				if sheet == null:
					s.free()
					continue
				var routes: int = maxi(1,m.routes.size())
				var buttons: int = routes if routes > 1 else 0
				check(sheet.custom_minimum_size == Vector2(994,244) and sheet.get_child_count() == 3+buttons,"%s : fiche de 994 × 244 px, %d bouton(s)" % [tag,buttons])
				# Même fiche de 244 px avec les anciennes règles : barre de défilement contrôlée avec les règles actuelles (budget de 120 images).
				if recent: check(not await scrollbar(s),"%s : sans barre de défilement" % tag)
				var map = sheet.get_child(0)
				var near: bool = rule.near_entry
				check(map is OfferMaps.RouteMap and map.position == Vector2.ZERO and map.size == Vector2(575,240) and map.faction == side and map.definition.get("id","") == m.map_definition.id \
					and map.mouse_filter == Control.MOUSE_FILTER_IGNORE and map.selected == 0 and map.get_child_count() == 0,"%s : miniature de la zone" % tag)
				check(map is OfferMaps.RouteMap and map.start == (0.0 if near else rule.threshold) and map.end == (rule.threshold if near else 1.0),"%s : zone de %s" % [tag,"l'entrée" if near else "la fin"])
				var gain: int = roundi(float(rule.bonus)*100.0)
				check(label_ok(sheet.get_child(1),"Dégâts +%d %%" % gain,Rect2(605,12,365,35),23,"a7e4f0"),"%s : « Dégâts +%d %% »" % [tag,gain])
				var limit: String = ("Avant %d %% du trajet" if near else "Après %d %% du trajet") % roundi(float(rule.threshold)*100.0)
				check(label_ok(sheet.get_child(2),limit,Rect2(605,56,360,30),17,"e0dbbf"),"%s : « %s »" % [tag,limit])
				var group: ButtonGroup = null
				for index in range(buttons):
					var button = sheet.get_child(3+index)
					check(button is Button and button.text == "Entrée %d" % (index+1) and button.position == Vector2(605+116*index,111) and button.size == Vector2(105,36) \
						and button.get_theme_font_size("font_size") == 15 and button.toggle_mode and button.mouse_filter == Control.MOUSE_FILTER_STOP and button.focus_mode == Control.FOCUS_ALL \
						and button.button_pressed == (index == 0),"%s : bouton de l'entrée %d" % [tag,index+1])
					if not button is Button: continue
					if index == 0: group = button.button_group
					check(group != null and button.button_group == group,"%s : un seul groupe de boutons" % tag)
					var styles_ok: bool = true
					for state in ["normal","hover","disabled"]:
						var style: StyleBoxFlat = button.get_theme_stylebox(state) as StyleBoxFlat
						styles_ok = styles_ok and style != null and style.bg_color == Color("28493d" if state == "hover" else "193028" if state == "disabled" else "1c3b31") \
							and style.border_color == Color("738c67" if state == "hover" else "3c5a46") and style.border_width_top == 1 and style.corner_radius_top_left == 6
					for state in ["pressed","hover_pressed"]:
						var active: StyleBoxFlat = button.get_theme_stylebox(state) as StyleBoxFlat
						styles_ok = styles_ok and active != null and active.bg_color == Color("264952") and active.border_color == Color("a7e4f0") and active.border_width_top == 1 and active.corner_radius_top_left == 4
					check(styles_ok,"%s : styles du bouton %d" % [tag,index+1])
				# Chaque entrée : sa zone, une seule entrée choisie.
				for index in range(routes):
					if index > 0 and buttons > 0:
						var button: Button = sheet.get_child(3+index)
						button.button_pressed = true
						button.pressed.emit()
						var others: bool = true
						for other in range(buttons): others = others and (sheet.get_child(3+other).button_pressed == (other == index))
						check(map.selected == index and others,"%s : entrée %d choisie" % [tag,index+1])
						note("zone_selected")
					var layout: Dictionary = map.geometry()
					var route: Dictionary = map.definition.get("routes",[map.definition])[index]
					check(map.highlighted(layout) == OfferMaps.RouteMap.band(layout.paths[index],route.path_points,map.start,map.end) and map.highlighted(layout).size() >= 2,"%s : zone de l'entrée %d" % [tag,index+1])
				if buttons > 0:
					# La fiche est gardée tant que rien ne change : l'entrée choisie aussi.
					s._update_interface()
					check(s.bonus_sheets[0] == sheet and map.selected == routes-1,"%s : entrée gardée" % tag)
					note("zone_kept")
				note("zone_entries" if buttons > 0 else "zone_single")
				if not recent: note("zone_old")
				# Partie jouée : le choix n'ajoute que le bonus.
				var gold: int = m.gold
				var defenders: Array = m.defenders.duplicate(true)
				check(m.choose_bonus(code) and code in m.bonuses and m.gold == gold and m.defenders == defenders,"%s : choix" % tag)
				s.free()

## Navigation au clavier entre les entrées : flèche droite vers l'entrée suivante, validation pour la choisir.
func verify_keyboard(side: int) -> void:
	var s = scene(side,"mine_crystals",[1,1,1])
	offer(s,Model.B_AMBUSH)
	show(s)
	await process_frame
	var sheet: Control = s.bonus_sheets[0]
	var first: Button = sheet.get_child(3)
	var second: Button = sheet.get_child(4)
	first.grab_focus()
	await process_frame
	var right := InputEventAction.new()
	right.action = "ui_right"
	right.pressed = true
	root.push_input(right)
	await process_frame
	check(root.gui_get_focus_owner() == second,"Faction %d : flèche droite vers l'entrée 2" % side)
	for pressed in [true,false]:
		var accept := InputEventAction.new()
		accept.action = "ui_accept"
		accept.pressed = pressed
		root.push_input(accept)
	await process_frame
	check(second.button_pressed and not first.button_pressed and sheet.get_child(0).selected == 1,"Faction %d : entrée 2 choisie au clavier" % side)
	note("keyboard")
	s.free()

## Forge : fiche gardée tant que rien ne change, refaite quand la défense change (nouveau bénéficiaire).
func verify_refresh(side: int) -> void:
	var s = scene(side,"",[1,1,0])
	var m = s.model
	offer(s,Model.H_FORGE)
	show(s)
	var first: Control = s.bonus_sheets[0]
	s._update_interface()
	check(s.bonus_sheets[0] == first,"Faction %d : aperçu de la Forge gardé" % side)
	note("forge_kept")
	# Pendant le choix, la défense ne change pas en partie : le modèle passe un instant en préparation pour améliorer l'emplacement 0.
	m.phase = "preparation"
	check(m.upgrade(0),"Amélioration")
	m.phase = "bonus"
	s._update_interface()
	var second: Control = s.bonus_sheets[0]
	check(second != null and second != first and first.get_parent() == null and m.forge_target() == 1,"Faction %d : aperçu refait, nouveau bénéficiaire" % side)
	if second != null and second != first and second.get_child_count() == 2:
		var points: PackedVector2Array = second.get_child(1).geometry().slots
		check(second.get_child(1).get_child(3).position == points[1]-Vector2(2,2) and second.get_child(1).get_child(3).color == Color(GOLD) and second.get_child(1).get_child(1).color == Color(MUTED),"Faction %d : repère doré sur le nouveau bénéficiaire" % side)
		note("forge_rebuilt")
	s.free()
