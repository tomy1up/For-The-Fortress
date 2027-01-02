extends SceneTree
## Écran de mission, seconde moitié du lot 1 (v0.296, maquettes de Codex acceptées par le porteur les 2 et 4 décembre 2026, branchement demandé : « Oui, enchaîne ») :
## pastilles de caractéristiques (fiche, aperçu avant recrutement, aperçu d'amélioration, choix de spécialisation), cartouches des touches 1 à 6 dégagés
## des défenseurs, des losanges et de la forteresse, maillon décalé hors d'une case compatible cachée. Affichage seulement : aucune règle ni valeur ne change.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
const Profile = preload("res://scripts/meta_profile.gd")
var checks: int = 0
var failures: int = 0
var breaths: int = 0
var seen: Dictionary = {}
## Haut des boutons du panneau de la fiche : recrues, puis vente et amélioration.
const OFFER_TOP: float = 92.0
const SHEET_BUTTON_TOP: float = 96.0
const ROW: float = 24.0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func note(key: String) -> void:
	seen[key] = seen.get(key,0)+1

func _initialize() -> void: call_deferred("run")

## Une image de temps en temps : le lanceur n'en accorde que 120 à une suite.
func breathe(every: int = 1) -> void:
	breaths += 1
	if breaths%every == 0: await process_frame

func run() -> void:
	root.size = Vector2i(1280,800)
	verify_chip_layout()
	for faction in range(2): await verify_faction(faction)
	await verify_keycaps()
	await verify_links()
	verify_source()
	print("Cas rencontrés : ",seen)
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- pastilles
func chip(text: String, mark: int = 0, barred: bool = false) -> Dictionary:
	return {"icon":"degats_16","picture":Portraits.icon("degats_16"),"text":text,"tip":"Infobulle "+text,"sign":mark,"barred":barred}

func verify_chip_layout() -> void:
	var font: Font = ThemeDB.fallback_font
	var chips := Portraits.StatChips.new();root.add_child(chips)
	var plain: Dictionary = chip("24");var gain: Dictionary = chip("24 → 30",1);var loss: Dictionary = chip("2,5 → 2,8 s",-1)
	chips.show_chips([plain],876.0,Vector2(8,4),font,14)
	var width: float = ceilf(font.get_string_size("24",HORIZONTAL_ALIGNMENT_LEFT,-1,14).x)
	check(chips.chip_width(plain) == 6.0+16.0+5.0+width+8.0,"Pastille : 6 px, icône de 16, 5 px, texte, 8 px")
	var signed: float = ceilf(font.get_string_size("24 → 30",HORIZONTAL_ALIGNMENT_LEFT,-1,14).x)
	check(chips.chip_width(gain) == 6.0+16.0+5.0+signed+6.0+16.0+4.0,"Pastille signée : signe de 16 px à 6 px du texte, 4 px du bord")
	check(chips.size == Vector2(876,24) and chips.rows() == 1 and chips.areas[0] == Rect2(0,0,chips.chip_width(plain),24),"Une pastille : une ligne de 24 px")
	check(chips.icon_area(0) == Rect2(6,4,16,16) and chips.sign_area(0) == Rect2(),"Icône centrée, pas de signe sans écart")
	var list: Array = [plain,gain,loss,plain,gain,loss,plain]
	chips.show_chips(list,200.0,Vector2(7,4),font,14)
	var rows: Dictionary = {}
	for index in range(list.size()):
		var area: Rect2 = chips.areas[index];rows[area.position.y] = true
		check(area.size == Vector2(chips.chip_width(list[index]),24.0),"Pastille %d : largeur selon son texte" % index)
		check(area.end.x <= 200.0 or area.position.x == 0.0,"Pastille %d : dans la largeur donnée" % index)
		if index > 0:
			var last: Rect2 = chips.areas[index-1]
			if area.position.y == last.position.y: check(area.position.x == last.end.x+7.0,"Pastille %d : 7 px après la précédente" % index)
			else: check(area.position == Vector2(0,last.position.y+28.0) and last.end.x+7.0+area.size.x > 200.0,"Pastille %d : à la ligne seulement si elle ne tient plus, 4 px plus bas" % index)
		check(chips._get_tooltip(area.get_center()) == list[index].tip,"Pastille %d : son infobulle" % index)
		if int(list[index].sign) != 0: check(chips.sign_area(index) == Rect2(area.end.x-4.0-16.0,area.position.y+4.0,16,16),"Pastille %d : signe au bout" % index)
	check(chips.rows() == rows.size() and rows.size() >= 3 and chips.size == Vector2(200,chips.areas[-1].end.y),"Lignes comptées, hauteur jusqu'à la dernière ligne")
	check(chips._get_tooltip(Vector2(-3,-3)) == "" and chips._get_tooltip(Vector2(199,chips.size.y+5)) == "","Pas d'infobulle hors des pastilles")
	chips.show_chips([],200.0,Vector2(7,4),font,14)
	check(chips.size.y == 0.0 and chips.rows() == 0 and chips.areas.is_empty(),"Sans pastille : aucune hauteur")
	chips.free()

func game(faction: int, aux: int, heroic: bool) -> Node:
	var d: Dictionary = Catalogue.definition(2);var s = Main.new()
	s.meta_profile = Profile.new("")
	s.model = Model.new(true,Model.Maps.for_id(str(d.map_id)));s.mission_definition = {}
	s.model.configure_wave_set(d.get("wave_set_id",""));s.model.configure_combat_affix(d.get("combat_affix",{}))
	if heroic: s.model.configure_difficulty(1);s.model.configure_heroic_unit(true)
	root.add_child(s);s.set_process(false);s._choose_faction(faction)
	if aux >= 0: s.model.change_auxiliary(aux)
	return s

func state(s: Node) -> String:
	return JSON.stringify([str(s.model.rng.state),s.model.gold,s.model.fortress_hp,s.model.defenders,s.model.bonuses,s.selected,s.pending_slot])

func icons(chips: Array) -> Array[String]:
	var result: Array[String] = []
	for item in chips: result.append(str(item.icon))
	return result

## Tous les défenseurs jouables de la faction : unités de base, chaque option de boutique, unité héroïque.
func verify_faction(faction: int) -> void:
	var options: Array[int] = [-1]
	for type in range(Model.ROSTER.size()):
		var card: Dictionary = Shop.for_type(type)
		if not card.is_empty() and card.faction == faction and not Shop.is_heroic_unit(type) and type not in [46,47]: options.append(type)
	var done: Dictionary = {}
	for aux in options:
		await breathe()
		var s = game(faction,aux,aux < 0)
		for type in s.model.available_types():
			if done.has(type): continue
			done[type] = true
			verify_unit(s,type,"Faction %d, %s (%d)" % [faction,Model.ROSTER[type].name,type])
		s.free()
	check(done.size() == options.size()+3,"Faction %d : %d défenseurs vérifiés" % [faction,done.size()])

func verify_unit(s: Node, type: int, tag: String) -> void:
	var m = s.model
	m.gold = 90000
	verify_purchase(s,type,tag)
	for branch in range(2):
		m.gold = 90000
		check(m.buy(0,type),tag+" : recrutement")
		s._select_slot(0)
		for level in range(1,4):
			if branch == 0: verify_sheet(s,type,tag+", niveau %d" % level)
			var error: String = m.upgrade_error(0,0 if level == 3 else -1)
			if not error.is_empty():
				note("amélioration refusée");break
			if level < 3:
				if branch == 0: verify_upgrade(s,type,tag+", niveau %d" % level)
				check(m.upgrade(0),tag+" : amélioration")
				continue
			s._upgrade()
			check(s.pending_slot == 0,tag+" : choix de spécialisation ouvert")
			if branch == 0: verify_specialisation(s,type,tag)
			s._choose_branch(branch)
			check(s.pending_slot < 0 and int(m.defenders[0].level) == 4 and int(m.defenders[0].branch) == branch,tag+" : branche %d choisie" % branch)
			verify_sheet(s,type,tag+", branche %d" % branch)
		check(m.sell(0),tag+" : vente")
		s._update_interface()

## Dégâts, intervalle, portée, puis l'effet secondaire : explosion ou rebond, dégâts sur la durée.
func verify_stats(s: Node, chips: Array, stats: Dictionary, type: int, tag: String) -> void:
	check(chips.size() >= 3 and icons(chips.slice(0,3)) == ["degats_16","cadence_16","portee_16"],tag+" : dégâts, intervalle, portée")
	if chips.size() < 3: return
	check(chips[0].text == s._number(stats.damage) and chips[1].text == "%s s / tir" % s._number(stats.interval) and chips[2].text == "%s unités" % s._number(stats.range),tag+" : valeurs du modèle")
	var expected: Array[String] = [];var texts: Array[String] = []
	var family: int = Model.family(type);var cap: int = int(stats.get("secondary_cap",0))
	if family in [2,4] and cap > 0:
		expected.append("explosion_16");texts.append("%s × %d autres max." % [s._number(stats.secondary_damage),cap])
	elif family == 3 and cap > 0:
		expected.append("rebond_16");texts.append("%s × %d max." % [s._number(stats.secondary_damage),cap])
	if float(stats.get("curse_damage",0.0)) > 0.0:
		expected.append("brulure_16" if type in View.FIRE_CURSE_TYPES else "malediction_16")
		texts.append("%s à %s" % [s._number(stats.curse_damage),"1, 2 et 3 s" if Model.B_TENACIOUS in s.model.bonuses else "1 s et 2 s"])
	check(icons(chips.slice(3)) == expected,tag+" : effets %s" % str(expected))
	for index in range(mini(expected.size(),chips.size()-3)): check(chips[3+index].text == texts[index],tag+" : texte de l'effet « %s »" % texts[index])
	for item in expected: note("effet "+item)
	for item in chips: check(item.picture != null and not str(item.tip).is_empty() and int(item.sign) == 0 and not bool(item.barred),tag+" : pastille %s illustrée, avec infobulle, sans signe" % item.icon)

func verify_tooltips(s: Node, tag: String) -> void:
	for index in range(s.detail_chips.chips.size()):
		check(s.detail_chips._get_tooltip(s.detail_chips.areas[index].get_center()) == s.detail_chips.chips[index].tip,tag+" : infobulle de la pastille %d" % index)

## Place de la ligne de texte et des pastilles, au-dessus des boutons du panneau.
func verify_layout(s: Node, chips_first: bool, bottom: float, tag: String) -> void:
	var top: float = s.details_top
	var label: Label = s.details_label;var chips: Control = s.detail_chips
	check(chips.visible and chips.rows() == 1 and chips.size.x == label.size.x,tag+" : une ligne de pastilles sur la largeur de la fiche (%d lignes)" % chips.rows())
	check(chips.position == Vector2(label.position.x,top if chips_first else top+ROW) and label.position.y == (top+ROW if chips_first else top) and label.size.y == 22.0,tag+" : texte %s les pastilles" % ("sous" if chips_first else "sur"))
	check(maxf(chips.position.y+chips.size.y,label.position.y+label.size.y) <= bottom,tag+" : au-dessus des boutons")
	check(label.get_theme_font_size("font_size") == 14,tag+" : texte en corps 14")
	var width: float = label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
	note("texte de fiche plus large que la fiche" if width > label.size.x else "texte de fiche sur une ligne")
	verify_tooltips(s,tag)

func verify_purchase(s: Node, type: int, tag: String) -> void:
	var m = s.model;var offer: int = m.available_types().find(type);var cost: int = m.purchase_cost(type)
	for case in [[false,90000],[true,90000],[false,cost-1],[true,cost]]:
		s.inspection_numbers_visible = case[0];m.gold = case[1]
		s._select_slot(0);s.hovered_purchase = offer
		var before: String = state(s)
		s._update_interface()
		var here: String = tag+", recrue%s avec %d or" % [" chiffrée" if case[0] else "",case[1]]
		check(state(s) == before,here+" : l'affichage ne change pas la partie")
		check(s.details_top == 36.0,here+" : zone de la fiche à 36 px, au-dessus des recrues")
		var stats: Dictionary = m.purchase_preview_stats(0,type)
		var chips: Array = s.detail_chips.chips
		verify_stats(s,chips.slice(0,chips.size()-1),stats,type,here)
		var poor: bool = case[1] < cost
		var price: Dictionary = chips[-1] if not chips.is_empty() else {}
		check(not price.is_empty() and price.icon == "or_16" and price.text == "%d or" % cost and bool(price.barred) == poor and int(price.sign) == 0,here+" : prix en dernier, pièce barrée seulement si l'or manque")
		check(not price.is_empty() and price.tip == "Prix : %d or" % cost+(" · Or insuffisant" if poor else ""),here+" : infobulle du prix")
		check(s.details_label.text == (s._recruit_effect(stats,type) if case[0] else s._recruit_role(type)),here+" : effet détaillé en vue chiffrée, rôle sinon")
		verify_layout(s,case[0],OFFER_TOP,here)
	s.hovered_purchase = -1;s.inspection_numbers_visible = false;m.gold = 90000
	s._update_interface()

func verify_sheet(s: Node, type: int, tag: String) -> void:
	var m = s.model;var defender: Dictionary = m.defenders[0]
	for numbers in [false,true]:
		s.inspection_numbers_visible = numbers
		var before: String = state(s)
		s._update_interface()
		var here: String = tag+(", fiche chiffrée" if numbers else ", fiche")
		check(state(s) == before,here+" : l'affichage ne change pas la partie")
		var stats: Dictionary = m.get_stats(0);var chips: Array = s.detail_chips.chips
		verify_stats(s,chips.slice(0,chips.size()-1) if numbers else chips,stats,type,here)
		if numbers:
			check(not chips.is_empty() and chips[-1].icon == "or_16" and chips[-1].text == "%d or investis" % defender.paid and int(chips[-1].sign) == 0,here+" : or investi en dernier")
			check(s.details_label.text == s._effect_text(stats,type),here+" : effet détaillé sous les pastilles")
		else: check(s.details_label.text == (s._specialisation_pitch(type,defender.branch) if defender.level == 4 else s._recruit_role(type)),here+" : rôle ou spécialisation au-dessus des pastilles")
		check(s.details_top == 41.0,here+" : zone de la fiche à 41 px")
		verify_layout(s,numbers,SHEET_BUTTON_TOP,here)
		# Malédiction tenace : une échéance de plus dans la pastille.
		if float(stats.get("curse_damage",0.0)) > 0.0 and defender.level == 1 and not numbers:
			m.bonuses.append(Model.B_TENACIOUS);s._update_interface()
			verify_stats(s,s.detail_chips.chips,m.get_stats(0),type,here+", Malédiction tenace")
			check(str(s.detail_chips.chips[-1].text).ends_with("à 1, 2 et 3 s"),here+" : trois échéances avec Malédiction tenace")
			m.bonuses.erase(Model.B_TENACIOUS);s._update_interface()
			note("malédiction tenace")
	s.inspection_numbers_visible = false
	s._update_interface()

## Valeur affichée qui change : signe du gain ou du recul, selon le sens utile de la valeur.
func verify_comparison(s: Node, chips: Array, current: Dictionary, future: Dictionary, everything: bool, tag: String) -> void:
	var rules: Dictionary = {"degats_16":["damage",true],"cadence_16":["interval",false],"portee_16":["range",true]}
	var changed: Array[String] = []
	for icon in ["degats_16","cadence_16","portee_16"]:
		if s._number(float(current[rules[icon][0]])) != s._number(float(future[rules[icon][0]])): changed.append(icon)
	for item in chips:
		var moved: bool = str(item.text).contains(" → ")
		check(moved == (int(item.sign) != 0),tag+" : flèche et signe ensemble (%s)" % item.icon)
		check(str(item.tip).ends_with(" (gain)") == (int(item.sign) > 0) and str(item.tip).ends_with(" (recul)") == (int(item.sign) < 0),tag+" : gain ou recul dans l'infobulle (%s)" % item.icon)
		check(item.picture != null and not bool(item.barred),tag+" : pastille %s illustrée" % item.icon)
		if rules.has(item.icon):
			var key: String = rules[item.icon][0];var before: float = float(current[key]);var after: float = float(future[key])
			check(moved == (item.icon in changed),tag+" : %s comparé" % item.icon)
			if moved: check(int(item.sign) == (1 if (after > before) == rules[item.icon][1] else -1),tag+" : %s, %s → %s : signe %d" % [item.icon,before,after,item.sign])
			note("gain" if int(item.sign) > 0 else "recul" if int(item.sign) < 0 else "égal")
	if everything:
		check(icons(chips.slice(0,3)) == ["degats_16","cadence_16","portee_16"],tag+" : dégâts, intervalle et portée toujours là")
		var secondary: bool = int(current.get("secondary_cap",0)) > 0 or int(future.get("secondary_cap",0)) > 0
		var family: int = Model.family(int(s.model.defenders[0].type))
		if secondary and family in [2,3,4]:
			check("cibles_16" in icons(chips) and "rayon_16" in icons(chips),tag+" : limite de cibles et rayon en vue chiffrée")
			for item in chips: if item.icon == "rayon_16": check(str(item.text).begins_with("<"),tag+" : rayon en limite stricte")
	else:
		for item in chips: check(int(item.sign) != 0,tag+" : seules les valeurs qui changent")
		for icon in changed: check(icon in icons(chips),tag+" : %s qui change est montré" % icon)

func verify_upgrade(s: Node, type: int, tag: String) -> void:
	var m = s.model;var cost: int = m.upgrade_cost(0)
	var current: Dictionary = m.get_stats(0);var future: Dictionary = m.upgrade_preview_stats(0)
	for case in [[false,90000],[true,90000],[false,cost-1]]:
		s.inspection_numbers_visible = case[0];m.gold = case[1];s.hovered_upgrade = true
		var before: String = state(s)
		s._update_interface()
		var here: String = tag+", aperçu d'amélioration%s avec %d or" % [" chiffré" if case[0] else "",case[1]]
		check(state(s) == before,here+" : l'affichage ne change pas la partie")
		check(s.title_label.text.begins_with("APERÇU NIVEAU %d" % (int(m.defenders[0].level)+1)),here+" : titre de l'aperçu")
		var chips: Array = s.detail_chips.chips
		verify_comparison(s,chips,current,future,case[0],here)
		if case[0]: check(s.details_label.text == s._effect_text(future,type),here+" : effet détaillé après amélioration")
		elif case[1] >= cost: check(s.details_label.text == "Prix : %d or · Or restant : %d" % [cost,case[1]-cost],here+" : prix et or restant")
		else: check(s.details_label.text == "Prix : %d or" % cost,here+" : prix seul quand l'or manque")
		if chips.is_empty(): note("amélioration sans écart visible")
		else: verify_layout(s,true,SHEET_BUTTON_TOP,here)
	s.hovered_upgrade = false;s.inspection_numbers_visible = false;m.gold = 90000
	s._update_interface()

func verify_specialisation(s: Node, type: int, tag: String) -> void:
	var m = s.model;var current: Dictionary = m.get_stats(0)
	s.specialisation_numbers_visible = false;s._update_specialisation_choices()
	for branch in range(2):
		check(not s.specialisation_chips[branch].visible and s.specialisation_chips[branch].chips.is_empty() and not s.specialisation_stats[branch].visible,tag+", branche %d : pastilles seulement avec les chiffres" % branch)
	var before: String = state(s)
	s.specialisation_numbers_visible = true;s._update_specialisation_choices()
	check(state(s) == before,tag+" : la comparaison ne change pas la partie")
	for branch in range(2):
		var here: String = tag+", spécialisation %d" % branch
		var chips: Control = s.specialisation_chips[branch];var button: Button = s.specialisation_buttons[branch]
		check(chips.visible and not s.specialisation_stats[branch].visible and chips.size.x == 362.0 and chips.gap == Vector2(7,4),here+" : pastilles sur 362 px, 7 px et 4 px d'écart")
		check(chips.position == Vector2(18,126+branch*224+70) and chips.position.y+chips.size.y <= button.position.y-4.0,here+" : pastilles sous la description, au-dessus du bouton")
		var description: Label = s.specialisation_descriptions[branch]
		var lines: float = description.get_line_count()*description.get_line_height()+(description.get_line_count()-1)*description.get_theme_constant("line_spacing")
		check(description.get_theme_font_size("font_size") == 13 and description.position.y+lines <= chips.position.y,here+" : description au-dessus des pastilles (%d lignes de %d px)" % [description.get_line_count(),description.get_line_height()])
		note("description sur %d ligne(s)" % description.get_line_count())
		verify_comparison(s,chips.chips,current,m.get_stats(0,branch),true,here)
		note("spécialisation sur %d ligne(s)" % chips.rows())
		for index in range(chips.chips.size()): check(chips._get_tooltip(chips.areas[index].get_center()) == chips.chips[index].tip,here+" : infobulle %d" % index)

# ---------------------------------------------------------------- touches
## Relevé de la maquette de Codex (4 décembre 2026) : 200 missions, deux factions, quatre peuplements. Refait le 2 janvier 2027 avec les champs de bataille propres des missions 11 à 20.
const KEYCAP_FIRST: Array = [305,4,338,0,0] # défenseur, autre losange, forteresse, autre cartouche, hors zone
const KEYCAP_FINAL: Array = [163,0,36,0,0]
const KEYCAP_MOVED: int = 442
const KEYCAP_SPARE_USED: int = 166

func keycap_count(m: RefCounted, places: Array[int], obstacles: Dictionary, totals: Array) -> void:
	for slot in range(places.size()):
		var box: Rect2 = View.keycap_area(View.project(m.slots[slot]),places[slot]).grow(1.0)
		var contacts: Dictionary = View.keycap_contacts(box,slot,obstacles)
		totals[0] += int(contacts.body);totals[1] += int(contacts.diamond);totals[2] += int(contacts.fortress)
		var crowded: bool = false
		for other in range(places.size()):
			if other != slot and View.keycap_area(View.project(m.slots[other]),places[other]).grow(1.0).intersects(box): crowded = true
		totals[3] += int(crowded);totals[4] += int(not View.KEYCAP_ZONE.encloses(box))

func verify_keycaps() -> void:
	var count: int = View.KEYCAP_PLACES.size()+View.KEYCAP_SPARES.size()
	check(View.KEYCAP_PLACES.size() == 5 and View.KEYCAP_SPARES.size() == 6 and View.KEYCAP_USUAL == 3 and View.KEYCAP_DIAGONALS == [3,4],"Cinq places, six places de repli")
	for place in range(count):
		var line: Array = View.keycap_place(place)
		var box := Rect2(line[0]-View.KEYCAP_SIZE*0.5,View.KEYCAP_SIZE)
		check(is_equal_approx(absf(line[1].x)/26.0+absf(line[1].y)/13.0,1.0),"Place %d : trait parti du bord du losange" % place)
		check(box.grow(0.01).has_point(line[2]) and not box.grow(-0.01).has_point(line[2]),"Place %d : trait arrivé au bord du cartouche" % place)
		if place >= View.KEYCAP_PLACES.size(): check(absf(line[0].cross(line[1])) < 0.01 and absf(line[0].cross(line[2])) < 0.01,"Place %d : trait dans l'axe du centre de la case au cartouche" % place)
	# Trait d'une place de repli : cas construits, car sur les cartes de la campagne aucun trait candidat ne croise un autre losange.
	var lone := View.new();var built: Array[Vector2] = [Vector2(500,300),Vector2(540,318)];var far: Array[Vector2] = [Vector2(500,300),Vector2(800,300)]
	var empty := {"bodies":[],"castle":Vector2(-1000,-1000),"fortress":Rect2(-1000,-1000,10,10)}
	var crossing: Dictionary = empty.duplicate();crossing.diamonds = [View.slot_diamond(built[0]),View.slot_diamond(built[1])]
	var apart: Dictionary = empty.duplicate();apart.diamonds = [View.slot_diamond(far[0]),View.slot_diamond(far[1])]
	var blocked: Dictionary = apart.duplicate();blocked.bodies = [Rect2(515,305,6,6)]
	check(not lone._keycap_line_clear(built,[5,0],0,5,crossing),"Trait qui traverse un autre losange : refusé")
	check(lone._keycap_line_clear(far,[5,0],0,5,apart),"Trait dégagé : accepté")
	check(not lone._keycap_line_clear(far,[5,0],0,5,blocked),"Trait qui traverse un défenseur : refusé")
	lone.free()
	var first_totals: Array = [0,0,0,0,0];var final_totals: Array = [0,0,0,0,0];var moved: int = 0;var spares: int = 0
	for number in range(1,201):
		if number%25 == 0: await breathe()
		var m := Model.new(true,Model.Maps.for_id(str(Catalogue.definition(number).map_id)))
		var view := View.new();view.model = m
		var points: Array[Vector2] = []
		for slot in m.slots: points.append(View.project(slot))
		for faction in range(2):
			for army in range(4):
				m.reset();m.select_faction(faction);m.gold = 90000
				for slot in range(m.slots.size()): if army == 1 or (army == 2 and slot%2 == 0) or (army == 3 and slot%2 == 1): m.buy(slot,faction*3+slot%3)
				var tag: String = "Mission %d, faction %d, peuplement %d" % [number,faction,army]
				var obstacles: Dictionary = view.marker_obstacles()
				var first: Array[int] = view.keycap_places(false);var final: Array[int] = view.keycap_places()
				keycap_count(m,first,obstacles,first_totals);keycap_count(m,final,obstacles,final_totals)
				var posed: Array[Rect2] = []
				for slot in range(m.slots.size()):
					# Étape 1 : la première des cinq places dégagée ; sans place dégagée, l'une des trois places usuelles.
					var clean: Array[int] = []
					for place in range(View.KEYCAP_PLACES.size()):
						var box: Rect2 = View.keycap_area(points[slot],place).grow(1.0)
						if not View.KEYCAP_ZONE.encloses(box) or posed.any(func(other: Rect2) -> bool: return other.intersects(box)): continue
						var contacts: Dictionary = View.keycap_contacts(box,slot,obstacles)
						if not contacts.body and not contacts.diamond and not (place in View.KEYCAP_DIAGONALS and contacts.fortress): clean.append(place)
					check(first[slot] == clean[0] if not clean.is_empty() else first[slot] < View.KEYCAP_USUAL,tag+", touche %d : première place dégagée" % (slot+1))
					posed.append(View.keycap_area(points[slot],first[slot]).grow(1.0))
					# Étape 2 : un cartouche ne quitte sa place que s'il y touchait quelque chose, pour une place sans contact au trait dégagé.
					spares += int(final[slot] >= View.KEYCAP_PLACES.size())
					if final[slot] == first[slot]: continue
					moved += 1
					var before: Dictionary = View.keycap_contacts(View.keycap_area(points[slot],first[slot]).grow(1.0),slot,obstacles)
					var after: Dictionary = View.keycap_contacts(View.keycap_area(points[slot],final[slot]).grow(1.0),slot,obstacles)
					check(before.body or before.diamond or before.fortress,tag+", touche %d : déplacée seulement si elle touchait" % (slot+1))
					check(not after.body and not after.diamond and not after.fortress,tag+", touche %d : nouvelle place sans contact" % (slot+1))
					check(view._keycap_line_clear(points,final,slot,final[slot],obstacles),tag+", touche %d : trait dégagé" % (slot+1))
		view.free()
	check(first_totals == KEYCAP_FIRST,"Étape 1 : contacts %s (attendu %s)" % [str(first_totals),str(KEYCAP_FIRST)])
	check(final_totals == KEYCAP_FINAL,"Affinage : contacts %s, comme le relevé de la maquette %s" % [str(final_totals),str(KEYCAP_FINAL)])
	check(moved == KEYCAP_MOVED and spares == KEYCAP_SPARE_USED,"Affinage : %d cartouches déplacés, %d sur une place de repli" % [moved,spares])

# ---------------------------------------------------------------- maillon
## Relevé de la maquette de Codex (2 décembre 2026), refait le 2 janvier 2027 avec les champs de bataille propres des missions 11 à 20 : 200 missions, deux factions, six cases, trois unités de base.
const LINK_ELIGIBLE: int = 13440
const LINK_FRAGILE: int = 243
const LINK_BLIND: int = 78
const LINK_FOUND: int = 241

func link_spot_free(view: Node2D, obstacles: Dictionary, board: PackedVector2Array, placed: Array[Rect2], center: Vector2, slot: int, offset: Vector2) -> bool:
	var spot: Vector2 = center+offset;var box := Rect2(spot-View.LINK_SPOT*0.5,View.LINK_SPOT)
	for corner in View.box_polygon(box): if not Geometry2D.is_point_in_polygon(corner,board): return false
	for other in range(obstacles.diamonds.size()): if other != slot and View.box_touches_shape(box,obstacles.diamonds[other]): return false
	if obstacles.bodies.any(func(body: Rect2) -> bool: return body.intersects(box)) or placed.any(func(other: Rect2) -> bool: return other.intersects(box)): return false
	for shape in View.FORTRESS_OUTLINE: if View.box_touches_shape(Rect2(box.position-obstacles.castle,box.size),PackedVector2Array(shape)): return false
	var line: Array = View.link_line(center,spot);var length: float = line[0].distance_to(line[1])
	for step in range(3): if View.link_hidden(line[1].move_toward(line[0],minf(float(step),length)),obstacles): return false
	return true

func verify_links() -> void:
	check(View.LINK_SHIFTS.size() == 20 and View.LINK_SPOT == Vector2(18,12) and View.LINK_VISIBLE_RUN == 12 and View.LINK_NEAR == 2.0,"Vingt places de maillon de 18 × 12 px")
	var line: Array = View.link_line(Vector2(100,100),Vector2(132,100))
	check(line[0].is_equal_approx(Vector2(126,100)) and line[1].is_equal_approx(Vector2(123,100)),"Trait du bord du losange au bord du maillon")
	var eligible: int = 0;var fragile: int = 0;var blind: int = 0;var found: int = 0;var stuck: Array = [];var fallback: Array = []
	for number in range(1,201):
		if number%25 == 0: await breathe()
		var m := Model.new(true,Model.Maps.for_id(str(Catalogue.definition(number).map_id)))
		var view := View.new();view.model = m
		var board: PackedVector2Array = view._board_outline()
		for faction in range(2):
			for slot in range(m.slots.size()):
				for unit in range(3):
					m.reset();m.select_faction(faction);m.gold = 90000
					m.buy(slot,faction*3+unit);view.selected = slot
					var open: Array = view.open_synergy_slots();eligible += open.size()
					var spots: Dictionary = view.open_link_spots(open)
					var obstacles: Dictionary = view.marker_obstacles()
					var tag: String = "Mission %d, faction %d, défenseur %d en case %d" % [number,faction,unit,slot+1]
					check(spots.size() == open.size(),tag+" : un maillon par case compatible")
					var placed: Array[Rect2] = []
					for other in open:
						var center: Vector2 = View.project(m.slots[other]);var spot: Vector2 = spots.get(other,center)
						var hidden: bool = View.link_hidden(center,obstacles)
						var best: int = 0
						if hidden:
							var diamond: PackedVector2Array = View.slot_diamond(center)
							for side in range(4): best = maxi(best,View.longest_visible_run(diamond[side],diamond[(side+1)%4],obstacles))
						if not hidden or best >= View.LINK_VISIBLE_RUN:
							check(spot == center,tag+", case %d : maillon au centre tant que la case se lit" % (other+1))
							continue
						fragile += 1;blind += int(best == 0)
						var choices: Array = View.LINK_SHIFTS.filter(func(offset: Vector2) -> bool: return link_spot_free(view,obstacles,board,placed,center,other,offset))
						if spot == center or spot-center == View.LINK_FALLBACK:
							# Sans place parmi les vingt essais : place de repli (v0.312, maquette ebd7c40f), sinon le centre.
							(fallback if spot != center else stuck).append([number,faction,slot,other,unit])
							check(choices.is_empty(),tag+", case %d : maillon sans place parmi les vingt essais" % (other+1))
							continue
						found += 1
						check(not choices.is_empty() and spot-center == choices[0],tag+", case %d : première place libre" % (other+1))
						placed.append(Rect2(spot-View.LINK_SPOT*0.5,View.LINK_SPOT))
		view.free()
	check(eligible == LINK_ELIGIBLE and fragile == LINK_FRAGILE and blind == LINK_BLIND,"Maillons : %d repères, %d contours fragiles, %d sans point visible" % [eligible,fragile,blind])
	check(found == LINK_FOUND,"Maillons : %d places trouvées, comme la maquette" % found)
	check(fallback == [[192,0,2,5,0],[192,0,2,5,2]] and stuck.is_empty(),"Maillons sans place parmi les vingt essais, sur la place de repli : %s ; restés au centre : %s" % [str(fallback),str(stuck)])

func verify_source() -> void:
	var view: String = FileAccess.get_file_as_string("res://scripts/valley_view.gd").replace("\r\n","\n")
	var start: int = view.find("func _draw() -> void:")
	var body: String = view.substr(start,view.find("\nfunc ",start+10)-start)
	check(body.find("var link_spots: Dictionary = open_link_spots(open_slots)") > 0 and body.find("var link_spots") < body.find("_draw_open_synergy_slot(center,diamond,link_spots.get(index,center))"),"Maillons placés avant le dessin des cases")
	var numbers: String = view.substr(view.find("func _draw_slot_numbers() -> void:"),1200)
	check(numbers.contains("keycap_place(places[index])") and numbers.contains("draw_line(center+place[1],center+place[2]"),"Trait du cartouche selon sa place")
	var main: String = FileAccess.get_file_as_string("res://scripts/main.gd").replace("\r\n","\n")
	var choices: String = main.substr(main.find("func _update_specialisation_choices() -> void:"),3000)
	check(not choices.contains("specialisation_stats[branch].text"),"Plus de comparaison en texte dans la fenêtre de spécialisation")
