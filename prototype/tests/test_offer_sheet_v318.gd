extends SceneTree
## Placement et composition de la défense, dans le détail des offres (v0.318) : deux maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026.
## - Formation serrée (R-26) et Francs-tireurs (R-27), maquette 0e146cdd : bénéficiaires dorés sur la miniature, voisins reliés, portraits et gain.
## - Armée variée (R-28), Doctrine unique (H-08) et Supériorité numérique (H-09), maquette 743c0097 : types, familles ou défenseurs comptés, gain, groupes.
## Valeurs écrites telles quelles d'après les ateliers de Codex. Chaque aperçu est comparé à la partie jouée : bénéficiaires, dégâts et portée du moteur après le choix,
## sur les 181 cartes de la campagne pour le placement, avec les taux héroïques actuels et anciens pour la composition.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const Maps = preload("res://scripts/map_definition.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const OfferDeployment = preload("res://scripts/offer_deployment.gd")
const Portraits = preload("res://scripts/portraits.gd")
const CODES := [25,26,27,67,68]
const GOLD := "f5cb70"
const MUTED := "83ac9d"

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
	verify_placement_rules()
	for side in range(2):
		for recent in [true,false]: verify_composition_rules(side,recent)
	for side in range(2):
		await verify_placement_drawing(side)
		verify_composition_drawing(side)
		verify_refresh(side)
	for key in ["rule_tight","rule_tight_none","rule_lone","rule_lone_none","rule_links","rule_mixed","rule_mixed_cap","rule_doctrine","rule_doctrine_none","rule_numbers","rule_empty",
			"draw_placement_none","draw_placement_rows","draw_links","draw_mixed","draw_mixed_times","draw_doctrine","draw_numbers","draw_composition_empty","draw_composition_rows","kept","rebuilt"]:
		check(tally.get(key,0) > 0,"Cas rencontré : "+key)
	print("Cas rencontrés : ",tally)
	print("OFFER_SHEET_V318_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
func campaign_maps() -> Array[String]:
	var ids: Array[String] = []
	for number in range(1,201):
		var id: String = str(Catalogue.definition(number).get("map_id",""))
		if not id.is_empty() and id not in ids: ids.append(id)
	return ids

## Partie en Héroïque (bonus héroïques du chapitre 8), unité de boutique de la même famille que l'archer ou le lanceur de haches.
func composed_model(side: int, recent: bool) -> RefCounted:
	var m := Model.new()
	check(m.configure_difficulty(1) and m.configure_heroic_bonuses(8) and m.configure_heroic_unit(true),"Héroïque, chapitre 8, unité héroïque")
	m.faction = side
	m.rules_v261 = recent
	m.auxiliary_type = 10 if side == 0 else 16
	m.gold = 5000
	return m

func scene(side: int, map_id: String = "") -> Node:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	var m := Model.new(true,Maps.for_id(map_id) if not map_id.is_empty() else {})
	check(m.configure_difficulty(1) and m.configure_heroic_bonuses(8),"Héroïque, chapitre 8")
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	m.auxiliary_type = 10 if side == 0 else 16
	m.gold = 5000
	return s

## Offre ouverte comme en jeu : choix héroïque pour Doctrine unique et Supériorité numérique.
func offer(s: Node, code: int) -> void:
	var m = s.model
	m.wave = 6
	m.phase = "bonus"
	m.heroic_choice = code in [Model.H_DOCTRINE,Model.H_NUMBERS]
	m.bonus_offer.assign([code,Model.H_FORGE] if m.heroic_choice else [code,0,1])
	s._update_bonus_panel()
	s._open_bonus_details(0)

## Choix du bonus `code`, comme en jeu.
func choose(m, code: int) -> void:
	m.wave = 6
	m.phase = "bonus"
	m.heroic_choice = code in [Model.H_DOCTRINE,Model.H_NUMBERS]
	m.bonus_offer.assign([code,Model.H_FORGE] if m.heroic_choice else [code,0,1])
	check(m.choose_bonus(code),"Bonus %d choisi" % code)
	m.heroic_choice = false
	m.bonus_offer.clear()
	m.phase = "finished"

func stats_of(m) -> Array:
	var result: Array = []
	for slot in range(m.defenders.size()):
		result.append({} if m.defenders[slot].is_empty() else m.get_stats(slot))
	return result

func state_of(m) -> String:
	return JSON.stringify([m.gold,m.fortress_hp,m.max_hp,m.bonuses,m.defenders,m.bonus_offer,m.wave,m.phase,m.heroic_choice,m.total_income,m.enemies,m.event_log.size(),m.total_killed,m.faction,m.rules_v261,str(m.rng.state)])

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

func frame_ok(item: Node, area: Rect2, fill: String, border: String) -> bool:
	if not item is Panel: return false
	var style: StyleBoxFlat = item.get_theme_stylebox("panel") as StyleBoxFlat
	return style != null and style.bg_color == Color(fill) and style.border_color == Color(border) and style.border_width_left == 1 and style.border_width_top == 1 \
		and style.border_width_right == 1 and style.border_width_bottom == 1 and style.corner_radius_top_left == 4 and style.corner_radius_bottom_right == 4 \
		and item.position == area.position and item.size == area.size and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func picture_ok(item: Node, area: Rect2, texture: Texture2D) -> bool:
	return item is TextureRect and item.position == area.position and item.size == area.size and texture != null and item.texture == texture and item.mouse_filter == Control.MOUSE_FILTER_IGNORE \
		and item.expand_mode == TextureRect.EXPAND_IGNORE_SIZE and item.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED

func portrait_ok(item: Node, area: Rect2, type: int, level: int, branch: int) -> bool:
	return item is Portraits.Portrait and item.position == area.position and item.size == area.size and item.texture == Portraits.unit(type) and item.badge == Portraits.badge_for(level,branch)

func all_ignore(node: Node) -> bool:
	for child in node.get_children():
		if child is Control and child.mouse_filter != Control.MOUSE_FILTER_IGNORE: return false
		if not all_ignore(child): return false
	return true

func scrollbar(s: Node) -> bool:
	await process_frame
	await process_frame
	return s.bonus_impact_scrollers[0].get_v_scroll_bar().visible

# ---------------------------------------------------------------- constantes
func verify_constants() -> void:
	check(OfferDeployment.CODES == [Model.B_TIGHT,Model.B_LONE,Model.B_MIXED,Model.H_DOCTRINE,Model.H_NUMBERS] and OfferDeployment.CODES == CODES,"Cinq offres concernées")
	check(OfferDeployment.PLACEMENT_CODES == [25,26] and OfferDeployment.COMPOSITION_CODES == [27,67,68] and OfferDeployment.ABOVE == ["composition"],"Placement sur la miniature ; composition au-dessus des défenseurs")
	check(OfferDeployment.TITLES == {"placement":"Bénéficiaires avec la disposition actuelle","composition":"Bonus avec la composition actuelle"},"Titres des aperçus")
	check(OfferDeployment.PLACEMENT_HEIGHT == 234.0 and OfferDeployment.STATS_TOP == 278.0 and OfferDeployment.COMPOSITION_HEIGHT == 142.0 and OfferDeployment.COMPOSITION_SPACE == 157.0,"Hauteurs et places réservées")
	# Règles du combat (inchangées en v0.318) : valeurs nommées, égales à la description des bonus.
	check(Model.TIGHT_REACH == 3.0 and Model.TIGHT_BONUS == 0.15 and Model.LONE_REACH == 4.2 and Model.LONE_BONUS == 0.25 and Model.LONE_RANGE == 0.5 and Model.MIXED_STEP == 0.05 and Model.MIXED_TYPES == 4,"Valeurs des règles de placement et de composition")
	var texts: Array = [Model.Campaign.BONUSES[25].description,Model.Campaign.BONUSES[26].description,Model.Campaign.BONUSES[27].description]
	check(texts[0].contains("+15 %") and texts[0].contains("à 3 de distance") and texts[1].contains("+25 %") and texts[1].contains("+0,5 de portée") and texts[1].contains("4,2") and texts[2].contains("+5 %") and texts[2].contains("+20 %"),"Descriptions des bonus")
	check(OfferDeployment.LINK_EDGE == Color("172722") and OfferDeployment.LINK_WIDTHS == [4.5,2.5] and OfferDeployment.LINK_DASH == 6.0 and OfferDeployment.TARGET_INK == Color(GOLD),"Pointillé des voisins : 4,5 px foncé puis 2,5 px doré, tirets de 6 px")
	check(OfferDeployment.decimal(3.0) == "3" and OfferDeployment.decimal(4.2) == "4,2" and OfferDeployment.decimal(0.5) == "0,5","Nombres écrits à la française")
	for code in [0,Model.B_REPAIRS,Model.B_MORALE,Model.H_PACT,Model.H_FORGE,Model.B_PROMOTION,Model.B_RAPID]:
		check(OfferDeployment.facts(code,Model.new()).is_empty(),"Offre %d : aucun aperçu de déploiement" % code)

# ---------------------------------------------------------------- règles partagées
## Placement sur les 181 cartes : bénéficiaires, voisins reliés et gains égaux aux dégâts et à la portée du moteur après le choix (atelier de Codex) ;
## au plus six emplacements par carte, les portraits et les groupes tiennent dans la zone.
func verify_placement_rules() -> void:
	var ids: Array[String] = campaign_maps()
	check(ids.size() == 191,"191 cartes de campagne (%d)" % ids.size())
	var largest: int = 0
	for number in range(ids.size()):
		var id: String = ids[number]
		var side: int = number%2
		var probe := Model.new(true,Maps.for_id(id))
		var count: int = probe.slots.size()
		largest = maxi(largest,count)
		var patterns: Array = [range(mini(count,6)),range(count-1,maxi(-1,count-7),-1),range(0,count,2),[0],[count-1,0]]
		for pattern in patterns:
			for code in [Model.B_TIGHT,Model.B_LONE]:
				var m := Model.new(true,Maps.for_id(id))
				m.faction = side
				m.gold = 5000
				var occupied: Array[int] = []
				for rank in range(pattern.size()):
					check(m.buy(pattern[rank],(0 if side == 0 else 3)+rank%3),"%s : achat" % id)
					occupied.append(pattern[rank])
				occupied.sort()
				var tag: String = "%s, %s, %s" % [id,Model.Campaign.BONUSES[code].name,occupied]
				var before: String = state_of(m)
				var values: Dictionary = OfferDeployment.facts(code,m)
				check(state_of(m) == before,"%s : lecture seule" % tag)
				var expected: Array[int] = []
				for slot in occupied:
					var nearest: float = INF
					for other in occupied:
						if other != slot: nearest = minf(nearest,m.slots[slot].distance_to(m.slots[other]))
					if (nearest <= 3.0+Model.EPS) if code == Model.B_TIGHT else (nearest > 4.2+Model.EPS): expected.append(slot)
				var links: Array[Vector2i] = []
				if code == Model.B_TIGHT:
					for a in range(expected.size()):
						for b in range(a+1,expected.size()):
							if m.slots[expected[a]].distance_to(m.slots[expected[b]]) <= 3.0+Model.EPS: links.append(Vector2i(expected[a],expected[b]))
				check(values.kind == "placement" and values.tight == (code == Model.B_TIGHT) and values.map == id and values.faction == side and values.occupied == occupied,"%s : déploiement" % tag)
				check(values.targets == expected and values.links == links,"%s : bénéficiaires %s, liens %s" % [tag,values.targets,values.links])
				check(values.reach == (3.0 if code == Model.B_TIGHT else 4.2) and values.gain == (15 if code == Model.B_TIGHT else 25) and values.range == (0.0 if code == Model.B_TIGHT else 0.5),"%s : condition et gain" % tag)
				check(values.units.size() == expected.size(),"%s : un portrait par bénéficiaire" % tag)
				for rank in range(mini(values.units.size(),expected.size())):
					var unit: Dictionary = values.units[rank]
					var defender: Dictionary = m.defenders[expected[rank]]
					check(unit.slot == expected[rank] and unit.type == defender.type and unit.level == defender.level and unit.branch == int(defender.get("branch",-1)),"%s : bénéficiaire %d" % [tag,rank])
				if code == Model.B_TIGHT:
					for slot in expected: check(links.any(func(link: Vector2i) -> bool: return link.x == slot or link.y == slot),"%s : %d relié à un voisin" % [tag,slot])
				check(m.bonus_beneficiaries(code) == expected,"%s : bénéficiaires du modèle" % tag)
				var base: Array = stats_of(m)
				choose(m,code)
				var after: Array = stats_of(m)
				for slot in occupied:
					var active: bool = slot in expected
					check(is_equal_approx(float(after[slot].direct_bonus)-float(base[slot].direct_bonus),(0.15 if code == Model.B_TIGHT else 0.25) if active else 0.0),"%s : dégâts de %d" % [tag,slot])
					check(is_equal_approx(float(after[slot].range)-float(base[slot].range),0.5 if active and code == Model.B_LONE else 0.0),"%s : portée de %d" % [tag,slot])
				if code == Model.B_TIGHT: note("rule_tight" if not expected.is_empty() else "rule_tight_none")
				else: note("rule_lone" if not expected.is_empty() else "rule_lone_none")
				if links.size() > 1: note("rule_links")
	check(largest == 8,"Huit emplacements au plus par carte (%d)" % largest)
	check(OfferDeployment.placement_step(6) == 61.0 and range(1,largest+1).all(func(count: int) -> bool: return 561+OfferDeployment.placement_step(count)*(count-1)+48 <= 994 and (count < 2 or OfferDeployment.placement_step(count) >= 50.0)) and largest*103+(largest-1)*11 <= 994,"Portraits et groupes dans la zone")

## Composition : groupes, gain et règle égaux au bonus du moteur après le choix, avec les taux héroïques actuels et anciens (atelier de Codex).
func verify_composition_rules(side: int, recent: bool) -> void:
	var base: int = 0 if side == 0 else 3
	var aux: int = 10 if side == 0 else 16
	var hero: int = 48 if side == 0 else 49 # unité héroïque, sans famille de base : cinquième type, seconde famille
	var deployments: Array = [[],[base,base,aux],[base,base,base+1,base+1,base+2,aux],[base,aux,base],[base+1,base+2],[aux,base+1,base+2,base,aux,base+1],[base],[base,base+1,base+2,aux,hero],[hero]]
	for units in deployments:
		for code in [Model.B_MIXED,Model.H_DOCTRINE,Model.H_NUMBERS]:
			var m = composed_model(side,recent)
			for slot in range(units.size()): check(m.buy(slot,units[slot]),"Achat")
			if units.size() > 1: check(m.upgrade(0) and m.upgrade(0),"Niveau 3")
			var tag: String = "Faction %d, %s, %s, taux %s" % [side,Model.Campaign.BONUSES[code].name,units,"actuels" if recent else "anciens"]
			var before: String = state_of(m)
			var values: Dictionary = OfferDeployment.facts(code,m)
			check(state_of(m) == before,"%s : lecture seule" % tag)
			var keys: Array = []
			var groups: Array = []
			for slot in range(units.size()):
				var key: int = Model.family(units[slot]) if code == Model.H_DOCTRINE else slot if code == Model.H_NUMBERS else units[slot]
				if key not in keys:
					keys.append(key)
					groups.append([])
				var defender: Dictionary = m.defenders[slot]
				groups[keys.find(key)].append({"slot":slot,"type":units[slot],"level":int(defender.level),"branch":int(defender.get("branch",-1)),"after":int(defender.level)})
			var count: int = groups.size()
			var gain: int = mini(4,count)*5 if code == Model.B_MIXED else ((80 if recent else 50) if count == 1 else 0) if code == Model.H_DOCTRINE else (15 if recent else 10)*count
			var rule: String = "+5 % par type · +20 % maximum" if code == Model.B_MIXED else "Une seule famille requise" if code == Model.H_DOCTRINE else "+%d %% par défenseur" % (15 if recent else 10)
			var story: Array = [["Types de défenseurs déployés","si_varies_16"],["Familles déployées","si_famille_unique_16"],["Défenseurs déployés","si_nombre_16"]][[Model.B_MIXED,Model.H_DOCTRINE,Model.H_NUMBERS].find(code)]
			check(values == {"kind":"composition","code":code,"groups":groups,"gain":gain,"collapsed":code == Model.B_MIXED,"story":story[0],"mark":story[1],"rule":rule},"%s : %s" % [tag,values])
			var widths: float = 0.0
			for group in groups: widths += maxf(103.0,14.0+48.0*(1 if code == Model.B_MIXED else group.size()))+11.0
			check(widths <= 994.0+11.0,"%s : groupes dans la zone" % tag)
			var stats: Array = stats_of(m)
			choose(m,code)
			var after: Array = stats_of(m)
			for slot in range(units.size()):
				check(is_equal_approx(float(after[slot].direct_bonus)-float(stats[slot].direct_bonus),gain*0.01),"%s : +%d %% pour %d" % [tag,gain,slot])
			if units.is_empty(): note("rule_empty")
			match code:
				Model.B_MIXED: note("rule_mixed_cap" if count > 4 else "rule_mixed")
				Model.H_DOCTRINE: note("rule_doctrine" if gain > 0 else "rule_doctrine_none")
				Model.H_NUMBERS: note("rule_numbers")

# ---------------------------------------------------------------- dessin
## Placement : défenseur seul, trois isolés, déploiement mixte sur une carte à trois entrées (ateliers de Codex), carte pleine.
func verify_placement_drawing(side: int) -> void:
	var cases: Array = [["valley_ford",[0]],["valley_ford",[0,2,5]],["mine_crystals",[]],["valley_ford",[0,1,2,3,4,5]]]
	for case in cases:
		for code in [Model.B_TIGHT,Model.B_LONE]:
			var s = scene(side,case[0])
			var m = s.model
			var pattern: Array = case[1] if not case[1].is_empty() else mixed(m)
			for rank in range(pattern.size()): check(m.buy(pattern[rank],(0 if side == 0 else 3)+rank%3),"Achat")
			if pattern.size() > 1: check(m.upgrade(pattern[0]) and m.upgrade(pattern[0]),"Niveau 3")
			var tag: String = "Faction %d, %s, %s, %s" % [side,Model.Campaign.BONUSES[code].name,case[0],pattern]
			offer(s,code)
			var values: Dictionary = OfferDeployment.facts(code,m)
			var before: String = state_of(m)
			s._update_interface()
			check(state_of(m) == before,"%s : lecture seule" % tag)
			var sheet: Control = s.bonus_sheets[0]
			check(sheet != null and sheet.get_parent() == s.bonus_impact_scrollers[0] and not s.bonus_impacts[0].visible and all_ignore(sheet) and sheet.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : fiche à la place du texte" % tag)
			check(s.bonus_impact_titles[0].text == "Bénéficiaires avec la disposition actuelle" and s.bonus_impact_titles[0].visible and not s.bonus_paid_note.visible,"%s : titre de la zone" % tag)
			check(s.bonus_impacts[0].text == Main._tie_percent(s._bonus_impact_text(code)),"%s : texte de l'aperçu gardé" % tag)
			if sheet == null:
				s.free()
				continue
			var count: int = values.targets.size()
			check(await scrollbar(s) == (count > 0),"%s : défilement seulement avec des lignes" % tag)
			draw_placement(sheet,values,s.impact_slots,tag)
			s.free()

## Emplacements de l'atelier de Codex : deux voisins à 3 ou moins et un défenseur sans voisin à 4,2 ou moins.
func mixed(m) -> Array:
	for i in range(m.slots.size()):
		for j in range(i+1,m.slots.size()):
			if m.slots[i].distance_to(m.slots[j]) > 3.0: continue
			for k in range(m.slots.size()):
				if k in [i,j]: continue
				if minf(m.slots[k].distance_to(m.slots[i]),m.slots[k].distance_to(m.slots[j])) > 4.2: return [i,j,k]
	return []

func draw_placement(sheet: Control, values: Dictionary, slots: Array, tag: String) -> void:
	var tight: bool = values.tight
	var targets: Array = values.targets
	var count: int = targets.size()
	var map = sheet.get_child(0)
	check(map is OfferDeployment.LinkMap and map.position == Vector2.ZERO and map.size == Vector2(539,230) and map.faction == values.faction and map.definition.get("id","") == values.map,"%s : miniature de 539 × 230 px" % tag)
	if not map is OfferDeployment.LinkMap: return
	check(map.links == values.links,"%s : voisins reliés %s" % [tag,map.links])
	var layout: Dictionary = map.geometry()
	var strokes: Array = []
	for link in values.links:
		strokes.append([layout.slots[link.x],layout.slots[link.y],Color("172722"),4.5])
		strokes.append([layout.slots[link.x],layout.slots[link.y],Color(GOLD),2.5])
	check(map.strokes(layout) == strokes,"%s : pointillés des voisins" % tag)
	check(map.get_child_count() == 2*values.occupied.size(),"%s : un repère par défenseur posé" % tag)
	for rank in range(mini(values.occupied.size(),map.get_child_count()/2)):
		var slot: int = values.occupied[rank]
		var chosen: bool = slot in targets
		var point: Vector2 = layout.slots[slot]
		var half: Vector2 = Vector2(9.0,5.2) if chosen else Vector2(6.0,3.2)
		var marker = map.get_child(2*rank)
		var pin = map.get_child(2*rank+1)
		var shape := PackedVector2Array([point+Vector2(0,-half.y),point+Vector2(half.x,0),point+Vector2(0,half.y),point+Vector2(-half.x,0),point+Vector2(0,-half.y)])
		check(marker is Line2D and marker.points == shape and marker.default_color == Color(GOLD if chosen else MUTED) and marker.width == (3.0 if chosen else 2.0) and marker.antialiased,"%s : losange de %d" % [tag,slot])
		check(pin is ColorRect and pin.size == Vector2(4,4) and pin.position == point-Vector2(2,2) and pin.color == Color(GOLD if chosen else MUTED),"%s : point de %d" % [tag,slot])
	check(label_ok(sheet.get_child(1),"Aucun défenseur concerné" if count == 0 else "%d défenseur%s en doré" % [count,"s" if count > 1 else ""],Rect2(561,4,426,31),21,GOLD if count > 0 else "b1c5b9"),"%s : compte" % tag)
	check(label_ok(sheet.get_child(2),"Voisin à 3 ou moins" if tight else "Aucun voisin à 4,2 ou moins",Rect2(561,44,426,25),17,"e0dbbf"),"%s : condition" % tag)
	check(label_ok(sheet.get_child(3),"+15 % de dégâts" if tight else "+25 % de dégâts · +0,5 de portée",Rect2(561,79,426,25),17,"d8e8cc"),"%s : gain" % tag)
	for rank in range(count):
		var unit: Dictionary = values.units[rank]
		check(portrait_ok(sheet.get_child(4+rank),Rect2(561+61*rank,131,48,52),unit.type,unit.level,unit.branch),"%s : portrait %d" % [tag,rank])
	if count == 0:
		check(sheet.get_child_count() == 4 and sheet.custom_minimum_size == Vector2(994,234),"%s : miniature seule, 234 px" % tag)
		note("draw_placement_none")
		return
	check(label_ok(sheet.get_child(4+count),"Statistiques des défenseurs concernés",Rect2(0,248,990,24),14,"d4c195"),"%s : légende des statistiques" % tag)
	check(sheet.get_child_count() > 5+count and sheet.get_child(5+count).position.y == 278.0,"%s : lignes à y = 278" % tag)
	var rows: Array = sheet.get_children().filter(func(child: Node) -> bool: return child is Panel and child.has_meta("slot"))
	check(rows.map(func(row: Panel) -> int: return int(row.get_meta("slot"))) == targets and slots == targets,"%s : une ligne par bénéficiaire" % tag)
	note("draw_placement_rows")
	if not values.links.is_empty(): note("draw_links")

## Composition : sans défenseur, trois défenseurs de deux types et d'une famille, six défenseurs (ateliers de Codex), armée d'une famille.
func verify_composition_drawing(side: int) -> void:
	var base: int = 0 if side == 0 else 3
	var aux: int = 10 if side == 0 else 16
	for units in [[],[base,base,aux],[base,base,base+1,base+1,base+2,aux],[base,aux,base]]:
		for code in [Model.B_MIXED,Model.H_DOCTRINE,Model.H_NUMBERS]:
			var s = scene(side)
			var m = s.model
			for slot in range(units.size()): check(m.buy(slot,units[slot]),"Achat")
			if units.size() > 1: check(m.upgrade(0),"Niveau 2")
			if units.size() > 5: check(m.upgrade(2) and m.upgrade(2) and m.upgrade(2,1) and int(m.defenders[2].branch) == 1,"Spécialisation") # portrait de type sans insigne
			var tag: String = "Faction %d, %s, %s" % [side,Model.Campaign.BONUSES[code].name,units]
			offer(s,code)
			var values: Dictionary = OfferDeployment.facts(code,m)
			var before: String = state_of(m)
			s._update_interface()
			check(state_of(m) == before,"%s : lecture seule" % tag)
			var sheet: Control = s.bonus_sheets[0]
			check(sheet != null and sheet.get_parent() == s.bonus_impact_scrollers[0] and not s.bonus_impacts[0].visible and all_ignore(sheet) and sheet.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : fiche à la place du texte" % tag)
			check(s.bonus_impact_titles[0].text == "Bonus avec la composition actuelle" and s.bonus_impact_titles[0].visible and not s.bonus_paid_note.visible,"%s : titre de la zone" % tag)
			check(s.bonus_impacts[0].text == Main._tie_percent(s._bonus_impact_text(code)),"%s : texte de l'aperçu gardé" % tag)
			if sheet != null: draw_composition(sheet,values,not s.impact_units.is_empty(),tag)
			s.free()

func draw_composition(sheet: Control, values: Dictionary, rows: bool, tag: String) -> void:
	var groups: Array = values.groups
	var collapsed: bool = values.collapsed
	var gain: int = values.gain
	check(picture_ok(sheet.get_child(0),Rect2(0,0,24,24),Portraits.icon("degats_24")) and picture_ok(sheet.get_child(1),Rect2(14,12,16,16),Portraits.icon(values.mark)),"%s : pictogrammes" % tag)
	check(label_ok(sheet.get_child(2),"%s · %d" % [values.story,groups.size()],Rect2(43,1,349,29),20,"e0dbbf"),"%s : compte" % tag)
	check(label_ok(sheet.get_child(3),"+%d %% aux dégâts" % gain,Rect2(400,1,440,29),20,"d8e8cc" if gain > 0 else "b1c5b9"),"%s : gain" % tag)
	check(label_ok(sheet.get_child(4),values.rule,Rect2(43,36,760,25),15,"b1c5b9"),"%s : règle" % tag)
	var x: float = 0.0
	for index in range(groups.size()):
		var units: Array = groups[index]
		var shown: int = 1 if collapsed else units.size()
		var box = sheet.get_child(5+index)
		var wide: float = maxf(103.0,14.0+48.0*shown)
		var times: bool = collapsed and units.size() > 1
		check(frame_ok(box,Rect2(x,72,wide,70),"1f3128","536b55") and box.get_child_count() == shown+(1 if times else 0),"%s : groupe %d" % [tag,index])
		for rank in range(mini(shown,box.get_child_count())):
			var unit: Dictionary = units[rank]
			check(portrait_ok(box.get_child(rank),Rect2(7+48*rank,9,42,49),unit.type,1 if collapsed else unit.level,-1 if collapsed else unit.branch),"%s : portrait %d du groupe %d" % [tag,rank,index])
		if times:
			check(label_ok(box.get_child(shown),"×%d" % units.size(),Rect2(56,24,42,25),16,"d4c195"),"%s : ×%d" % [tag,units.size()])
			note("draw_mixed_times")
		x += wide+11.0
	check(x <= 994.0+11.0,"%s : groupes dans la zone" % tag)
	var first: int = 5+maxi(1,groups.size())
	if groups.is_empty():
		check(label_ok(sheet.get_child(5),"Aucun défenseur déployé",Rect2(0,82,930,26),16,"b1c5b9"),"%s : aucun défenseur" % tag)
		note("draw_composition_empty")
	check(sheet.get_child_count() > first and sheet.get_child(first).position.y == 157.0,"%s : lignes ou texte à y = 157" % tag)
	if sheet.get_child_count() > first:
		if rows: check(sheet.get_child(first) is Panel and sheet.get_child(first).has_meta("slot"),"%s : lignes des défenseurs" % tag)
		else: check(sheet.get_child(first) is Label and sheet.get_child_count() == first+1 and sheet.custom_minimum_size.y == 157.0+sheet.get_child(first).size.y,"%s : texte sous l'encart" % tag)
	if rows: note("draw_composition_rows")
	match int(values.code):
		Model.B_MIXED: note("draw_mixed")
		Model.H_DOCTRINE: note("draw_doctrine")
		Model.H_NUMBERS: note("draw_numbers")

## Fiche gardée tant que rien ne change ; refaite quand la défense change.
func verify_refresh(side: int) -> void:
	var s = scene(side)
	var base: int = 0 if side == 0 else 3
	check(s.model.buy(0,base),"Achat")
	offer(s,Model.B_LONE)
	var first: Control = s.bonus_sheets[0]
	s._update_interface()
	check(first != null and s.bonus_sheets[0] == first,"Faction %d : aperçu gardé" % side)
	note("kept")
	s.model.phase = "preparation"
	check(s.model.buy(1,base+1),"Second achat")
	offer(s,Model.B_LONE)
	var second: Control = s.bonus_sheets[0]
	var lone: int = s.model.bonus_beneficiaries(Model.B_LONE).size()
	var shown: String = "Aucun défenseur concerné" if lone == 0 else "%d défenseur%s en doré" % [lone,"s" if lone > 1 else ""]
	check(second != null and second != first and second.get_child(1).text == shown,"Faction %d : aperçu refait après un achat (%s)" % [side,shown])
	offer(s,Model.B_MIXED)
	var mixed_sheet: Control = s.bonus_sheets[0]
	check(mixed_sheet.get_child(2).text == "Types de défenseurs déployés · 2","Faction %d : deux types" % side)
	s.model.phase = "preparation"
	check(s.model.buy(2,base+2),"Troisième achat")
	offer(s,Model.B_MIXED)
	check(s.bonus_sheets[0] != mixed_sheet and s.bonus_sheets[0].get_child(2).text == "Types de défenseurs déployés · 3" and s.bonus_sheets[0].get_child(3).text == "+15 % aux dégâts","Faction %d : aperçu refait après un achat" % side)
	note("rebuilt")
	s.free()
