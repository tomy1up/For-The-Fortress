extends SceneTree
## Encarts de forteresse et d'économie du détail des offres (v0.314) : cinq maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026.
## - Intérêts (200c59f7) : solde, gain à la fin d'une vague gagnée, part du plafond de 25 or.
## - Réparations (23dff8c7) : PV actuels, soins déjà acquis, gain du bonus jusqu'au maximum.
## - Pacte de sang (2db2a195) : PV et maximum de fin de vague au-dessus des défenseurs (82 px réservés).
## - Herse et Muraille vivante (d20f15c0) : passages sans dégâts de chaque vague, celle de l'offre et celle déjà acquise.
## - Dernier souffle (d2c65029) : coup fatal, puis forteresse relevée.
## Valeurs écrites telles quelles d'après les ateliers de Codex. Chaque valeur annoncée est comparée à la partie jouée : fin de vague, arrivées, chute.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const Cartouches = preload("res://scripts/offer_cartouches.gd")
const Portraits = preload("res://scripts/portraits.gd")
const BALANCES := [0,9,10,85,249,250,380,1234567]
const GAINS := [0,0,1,8,24,25,25,25]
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
	verify_rules()
	for side in range(2):
		await verify_interest(side)
		await verify_repairs(side)
		await verify_pact(side)
		await verify_protections(side)
		await verify_last_stand(side)
		verify_refresh(side)
	for key in ["interest_gain","interest_zero","interest_cap","repairs_gain","repairs_intact","repairs_enough","repairs_existing","pact_cut","pact_floor","pact_healed","pact_text",
			"gate_alone","wall_alone","both","wall_legacy","stand_alliance","stand_horde","stand_legacy","refreshed","rule_end","rule_stand","rule_shield"]:
		check(tally.get(key,0) > 0,"Cas rencontré : "+key)
	print("Cas rencontrés : ",tally)
	print("OFFER_SHEET_V314_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
func scene(side: int, heroic_chapter: int = 0) -> Node:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	var m := Model.new()
	check(m.configure_difficulty(1),"Héroïque")
	if heroic_chapter > 0: check(m.configure_heroic_bonuses(heroic_chapter),"Bonus héroïques du chapitre %d" % heroic_chapter)
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	return s

## Propose `code` dans la première carte, à la vague `wave` (offre héroïque à partir du code 60).
func offer(s: Node, code: int, wave: int = 4) -> void:
	var m = s.model
	m.wave = wave
	m.phase = "bonus"
	m.heroic_choice = code >= 60
	m.bonus_offer.assign([code,Model.H_ARSENAL] if code >= 60 else [code,0,1])

## Ouvre la fiche de la première carte.
func show(s: Node) -> void:
	s._update_bonus_panel()
	s._open_bonus_details(0)

func open(s: Node, code: int, wave: int = 4) -> void:
	offer(s,code,wave)
	show(s)

func state_of(m) -> String:
	return JSON.stringify([m.gold,m.fortress_hp,m.max_hp,m.bonuses,m.defenders,m.bonus_offer,m.wave,m.phase,m.total_income,str(m.rng.state)])

func width(item: Label, text: String, size: int) -> float:
	return item.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

## Libellé construit comme `_label` : la taille, posée avant la police, peut être portée à celle du texte en police par défaut (16 px).
func label_ok(item: Node, text: String, point: Vector2, extent: Vector2, font: int, ink: Color, right: bool = false) -> bool:
	if not item is Label: return false
	var face: Font = item.get_theme_font("font")
	var natural := Vector2(maxf(width(item,text,16),width(item,text,font))+1.0,maxf(face.get_height(16),face.get_height(font))+2.0)
	var sized: bool = item.size.x >= extent.x-0.01 and item.size.y >= extent.y-0.01 and item.size.x <= maxf(extent.x,natural.x)+0.01 and item.size.y <= maxf(extent.y,natural.y)
	return item.text == text and item.position.is_equal_approx(point) and sized and item.get_theme_font_size("font_size") == font and item.get_theme_color("font_color") == ink \
		and item.mouse_filter == Control.MOUSE_FILTER_IGNORE and item.horizontal_alignment == (HORIZONTAL_ALIGNMENT_RIGHT if right else HORIZONTAL_ALIGNMENT_LEFT)

## Le texte tient dans son cadre, à sa police.
func fits(item: Node) -> bool:
	return item is Label and width(item,item.text,item.get_theme_font_size("font_size")) <= item.size.x

func frame_ok(item: Node, at: Vector2, extent: Vector2, fill: String, border: String) -> bool:
	if not item is Panel: return false
	var style: StyleBoxFlat = item.get_theme_stylebox("panel") as StyleBoxFlat
	return style != null and style.bg_color == Color(fill) and style.border_color == Color(border) and style.border_width_left == 1 and style.border_width_top == 1 \
		and style.border_width_right == 1 and style.border_width_bottom == 1 and style.corner_radius_top_left == 4 and style.corner_radius_bottom_right == 4 \
		and item.position == at and item.size == extent and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func picture_ok(item: Node, area: Rect2, icon: String) -> bool:
	return item is TextureRect and item.position == area.position and item.size == area.size and item.texture == Portraits.icon(icon) and item.texture != null and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func bar_ok(item: Node, area: Rect2, color: String) -> bool:
	return item is ColorRect and item.position == area.position and item.size == area.size and item.color == Color(color) and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func all_ignore(node: Node) -> bool:
	for child in node.get_children():
		if child is Control and child.mouse_filter != Control.MOUSE_FILTER_IGNORE: return false
		if not all_ignore(child): return false
	return true

## Fiche ouverte : encart à la place du texte (gardé, caché), titre propre, souris laissée au défilement, sans barre de défilement.
func expect_place(s: Node, kind: String, tag: String) -> Control:
	var sheet: Control = s.bonus_sheets[0]
	check(sheet != null and sheet.get_parent() == s.bonus_impact_scrollers[0] and not s.bonus_impacts[0].visible and all_ignore(sheet) and sheet.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : encart à la place du texte" % tag)
	var title: String = Cartouches.TITLES.get(kind,"Avec votre défense actuelle")
	check(s.bonus_impact_titles[0].text == title and s.bonus_impact_titles[0].visible and not s.bonus_paid_note.visible,"%s : titre « %s »" % [tag,title])
	check(s.bonus_impacts[0].text == Main._tie_percent(s._bonus_impact_text(s.model.bonus_offer[0])),"%s : texte de l'aperçu gardé" % tag)
	return sheet

func no_scroll(s: Node, tag: String) -> void:
	await process_frame
	await process_frame
	check(not s.bonus_impact_scrollers[0].get_v_scroll_bar().visible,"%s : sans barre de défilement" % tag)

## Passage d'un ennemi jusqu'à la forteresse (repris des ateliers de Codex) : il arrive dans la demi-seconde.
func arrival(m) -> void:
	if m.enemies.is_empty(): m.advance(float(m.spawn_schedule[m.spawned].time)-m.elapsed+0.001)
	check(m.enemies.size() == 1,"Un ennemi en route")
	if m.enemies.size() != 1: return
	var enemy: Dictionary = m.enemies[0]
	enemy.delay = m.elapsed-float(enemy.spawn_time)-(m.enemy_route_length(enemy)-0.25)/float(enemy.speed)
	m.advance(0.5)
	check(m.enemies.is_empty(),"Ennemi arrivé")

func start_passages(m, count: int) -> bool:
	if not m.prepare_next_wave(): return false
	m.spawn_schedule.clear()
	for index in range(count): m.spawn_schedule.append({"type":1,"time":float(index*2)})
	return m.start()

# ---------------------------------------------------------------- constantes
func verify_constants() -> void:
	check(Cartouches.TITLES == {"interest":"À la fin d’une vague gagnée, si ce solde est conservé","repairs":"À la fin d’une vague gagnée, à partir de ces PV",
		"protections":"Protection au début de chaque vague","last_stand":"Une fois par partie, si la forteresse tombe à 0 PV"},"Titres des zones d'aperçu")
	check(Cartouches.ALONE == ["interest","repairs","protections","last_stand"] and Cartouches.PACT == "pact","Encarts seuls et Pacte")
	check(Model.REPAIRS_PER_WAVE == 2 and Model.INTEREST_RATE == 0.10 and Model.INTEREST_CAP == 25 and Model.LASTSTAND_HP == 11 and Model.HORDE_LASTSTAND_MAX == 6,"Règles : +2 PV, 10 %, 25 or, 11 PV, +6 PV max. Horde")
	check(Cartouches.INTEREST_TILE == Vector2(544,91) and Cartouches.INTEREST_TRACK == Rect2(14,58,405,8) and Cartouches.INTEREST_LIMIT == Rect2(423,51,106,25),"Intérêts : 544 × 91, jauge 405 × 8")
	check(Cartouches.REPAIRS_TILE == Vector2(642,132) and Cartouches.REPAIRS_BAR == Rect2(15,71,608,8) and Cartouches.REPAIRS_SEGMENTS == ["3c5147","789284","91aab3","c4e3a8"],"Réparations : 642 × 132, barre 608 × 8 en quatre segments")
	check(Cartouches.PACT_TILE == Vector2(704,63) and Cartouches.PACT_SPACE == 82.0 and Cartouches.PACT_COLORS == ["252a25","795c49","55695b"],"Pacte : 704 × 63, 82 px réservés")
	check(Cartouches.SHIELD_WIDTH == 544.0 and Cartouches.SHIELD_HEIGHTS == [99.0,132.0] and Cartouches.SHIELD_TOP == 45.0 and Cartouches.SHIELD_STEP == 33.0 and Cartouches.SHIELD_DIAMOND == Vector2(246,15) and Cartouches.SHIELD_DIAMOND_STEP == 17.0,"Protections : 544 × 99 ou 132, lignes au pas de 33, losanges au pas de 17")
	check(Cartouches.STAND_TILE == Vector2(307,86) and Cartouches.STAND_STEP == 365.0 and Cartouches.STAND_ARROW == Rect2(327,26,36,28) and Cartouches.STAND_TRACK == Rect2(12,57,283,8),"Dernier souffle : deux cadres de 307 × 86 au pas de 365")
	check(Cartouches.facts(Model.B_FRENZY,Model.new()).is_empty() and Cartouches.facts(41,Model.new()).is_empty(),"Autres offres : pas d'encart")

# ---------------------------------------------------------------- règles du modèle = partie jouée
func verify_rules() -> void:
	for balance in range(0,400): check(Model.interest_gain(balance) == mini(25,balance/10),"Intérêts de %d or" % balance)
	check(Model.interest_gain(1234567) == 25 and Model.interest_gain(999999999) == 25,"Intérêts plafonnés")
	var extras: Array[int] = [Model.B_REPAIRS,8,Model.B_FORTRESS,Model.B_BASTION,Model.H_PACT]
	for side in range(2):
		for recent in [true,false]:
			for mask in range(32):
				for pair in [[1,1],[1,20],[12,20],[19,20],[20,20],[5,6],[30,32],[0,10]]:
					var m := Model.new()
					m.faction = side
					m.rules_v271 = recent
					for bit in range(5):
						if mask & (1 << bit): m.bonuses.append(extras[bit])
					m.bonuses.append(Model.B_INTEREST)
					m.max_hp = pair[1]
					m.fortress_hp = pair[0]
					m.gold = 137
					var projected: Dictionary = m.wave_end_fortress(m.bonuses)
					var expected_repairs: int = (2 if Model.B_REPAIRS in m.bonuses else 0)+((1 if 8 in m.bonuses else 0)+(2 if Model.B_FORTRESS in m.bonuses else 0)+(3 if Model.B_BASTION in m.bonuses else 0) if side == 1 and recent else 0)
					check(m.repairs_per_wave(m.bonuses) == expected_repairs,"Soins de fin de vague : %d PV (faction %d, %s)" % [expected_repairs,side,m.bonuses])
					var repaired_before: int = m.repaired_total
					m._wave_cleared_bonuses()
					check([m.fortress_hp,m.max_hp] == [int(projected.hp),int(projected.max)] and m.repaired_total-repaired_before == int(projected.repaired)-pair[0],"Fin de vague annoncée = jouée (faction %d, %s, %d/%d PV)" % [side,m.bonuses,pair[0],pair[1]])
					check(m.gold == 137+13,"Intérêts joués")
					note("rule_end")

# ---------------------------------------------------------------- Intérêts (R-43)
func verify_interest(side: int) -> void:
	for index in range(BALANCES.size()):
		var balance: int = BALANCES[index]
		var s = scene(side)
		var m = s.model
		m.gold = balance
		offer(s,Model.B_INTEREST)
		var before: String = state_of(m)
		show(s)
		var tag: String = "Faction %d, Intérêts, %d or" % [side,balance]
		check(state_of(m) == before,"%s : lecture seule" % tag)
		var sheet: Control = expect_place(s,"interest",tag)
		if sheet != null:
			var gain: int = GAINS[index]
			check(sheet.custom_minimum_size == Vector2(994,91) and sheet.get_child_count() == 1,"%s : un cadre, 91 px" % tag)
			var box: Node = sheet.get_child(0)
			check(frame_ok(box,Vector2.ZERO,Vector2(544,91),"252e24","70613e") and box.get_child_count() == 7,"%s : cadre doré" % tag)
			if box.get_child_count() == 7:
				check(picture_ok(box.get_child(0),Rect2(12,10,24,24),"or_24") and picture_ok(box.get_child(1),Rect2(27,25,16,16),"si_par_vague_16"),"%s : pièces et repère par vague" % tag)
				check(label_ok(box.get_child(2),"Pour %d or en réserve" % balance,Vector2(52,12),Vector2(280,24),17,Color("e0dbbf")) and fits(box.get_child(2)),"%s : solde" % tag)
				check(label_ok(box.get_child(3),("+%d or" if gain > 0 else "%d or") % gain,Vector2(374,10),Vector2(155,28),20,Color("f5d490") if gain > 0 else Color("b1c5b9"),true),"%s : gain %d or" % [tag,gain])
				check(bar_ok(box.get_child(4),Rect2(14,58,405,8),"4a4b39") and bar_ok(box.get_child(5),Rect2(14,58,roundf(405.0*gain/25),8),"deb365"),"%s : jauge du plafond" % tag)
				check(label_ok(box.get_child(6),"25 or max.",Vector2(423,51),Vector2(106,25),14,Color("d4c195"),true),"%s : plafond" % tag)
			note("interest_zero" if gain == 0 else "interest_cap" if gain == 25 else "interest_gain")
			await no_scroll(s,tag)
		# Gain joué à la fin d'une vague gagnée, solde conservé.
		var income: int = m.total_income
		check(m.choose_bonus(Model.B_INTEREST) and m.gold == balance,"%s : rien au choix" % tag)
		m._wave_cleared_bonuses()
		check(m.gold == balance+GAINS[index] and m.total_income == income+GAINS[index],"%s : +%d or joués" % [tag,GAINS[index]])
		s.free()

# ---------------------------------------------------------------- Réparations (R-41)
func verify_repairs(side: int) -> void:
	var cases: Array = []
	for missing in [0,1,2,8]: cases.append([missing,[]])
	if side == 1:
		for missing in [0,2,4,8]: cases.append([missing,[8,Model.B_FORTRESS]])
		cases.append([5,[Model.B_BASTION]])
	for entry in cases:
		var s = scene(side)
		var m = s.model
		var owned: Array = entry[1]
		m.bonuses.assign(owned)
		m.max_hp += 12 if not owned.is_empty() else 0
		var cap: int = m.max_hp
		var hp: int = cap-int(entry[0])
		m.fortress_hp = hp
		var acquired: int = (1 if 8 in owned else 0)+(2 if Model.B_FORTRESS in owned else 0)+(3 if Model.B_BASTION in owned else 0)
		var existing: int = mini(cap,hp+acquired)
		var after: int = mini(cap,existing+2)
		var gain: int = after-existing
		offer(s,Model.B_REPAIRS)
		var before: String = state_of(m)
		show(s)
		var tag: String = "Faction %d, Réparations, %d/%d PV, %s" % [side,hp,cap,owned]
		check(state_of(m) == before,"%s : lecture seule" % tag)
		var sheet: Control = expect_place(s,"repairs",tag)
		if sheet != null:
			check(sheet.custom_minimum_size == Vector2(994,132) and sheet.get_child_count() == 1,"%s : un cadre, 132 px" % tag)
			var box: Node = sheet.get_child(0)
			var extra: int = 1 if existing > hp else 0
			check(frame_ok(box,Vector2.ZERO,Vector2(642,132),"1d3028","586f55") and box.get_child_count() == 10+extra,"%s : cadre" % tag)
			if box.get_child_count() == 10+extra:
				check(picture_ok(box.get_child(0),Rect2(14,11,24,24),"soin_24") and picture_ok(box.get_child(1),Rect2(29,25,16,16),"si_par_vague_16"),"%s : soin et repère par vague" % tag)
				var explanation: String = "Forteresse déjà intacte" if hp == cap else "Les soins déjà acquis suffisent" if gain == 0 else "+%d PV grâce au bonus" % gain
				check(label_ok(box.get_child(2),explanation,Vector2(53,12),Vector2(560,25),17,Color("d8e8cc") if gain > 0 else Color("b1c5b9")) and fits(box.get_child(2)),"%s : « %s »" % [tag,explanation])
				check(label_ok(box.get_child(3),"%d / %d PV" % [hp,cap],Vector2(15,44),Vector2(240,22),16,Color("e0dbbf")) and label_ok(box.get_child(4),"→",Vector2(302,44),Vector2(35,22),16,Color("c7d0c4")),"%s : PV actuels" % tag)
				check(label_ok(box.get_child(5),"%d / %d PV" % [after,cap],Vector2(383,44),Vector2(240,22),16,Color("d8e8cc"),true),"%s : %d / %d PV après" % [tag,after,cap])
				var bounds: Array = [[0,cap],[0,hp],[hp,existing],[existing,after]]
				for index in range(4):
					var start: float = roundf(608.0*bounds[index][0]/cap)
					var end: float = roundf(608.0*bounds[index][1]/cap)
					check(bar_ok(box.get_child(6+index),Rect2(15+start,71,end-start,8),["3c5147","789284","91aab3","c4e3a8"][index]),"%s : segment %d" % [tag,index])
				if extra == 1: check(label_ok(box.get_child(10),"+%d PV de soins déjà acquis" % (existing-hp),Vector2(15,91),Vector2(450,24),14,Color("b1c9d0")),"%s : soins déjà acquis" % tag)
			note("repairs_intact" if hp == cap else "repairs_enough" if gain == 0 else "repairs_gain")
			if existing > hp: note("repairs_existing")
			await no_scroll(s,tag)
		check(m.choose_bonus(Model.B_REPAIRS) and m.fortress_hp == hp,"%s : rien au choix" % tag)
		m._wave_cleared_bonuses()
		check(m.fortress_hp == after,"%s : %d PV joués" % [tag,after])
		s.free()

# ---------------------------------------------------------------- Pacte de sang (H-12)
func verify_pact(side: int) -> void:
	for entry in [[12,20,[],true],[20,20,[],true],[12,20,[Model.B_REPAIRS],true],[1,1,[],true],[12,20,[],false],[18,20,[8,Model.B_FORTRESS],true]]:
		var s = scene(side,11)
		var m = s.model
		m.gold = 3000
		var armed: bool = entry[3]
		if armed:
			check(m.buy(0,0 if side == 0 else 3) and m.buy(1,2 if side == 0 else 4),"Défenseurs du Pacte")
		m.bonuses.assign(entry[2])
		var hp: int = entry[0]
		var cap: int = entry[1]
		m.max_hp = cap
		m.fortress_hp = hp
		var acquired: int = (2 if Model.B_REPAIRS in m.bonuses else 0)+((1 if 8 in m.bonuses else 0)+(2 if Model.B_FORTRESS in m.bonuses else 0) if side == 1 else 0)
		var end_cap: int = maxi(1,cap-1)
		var end_hp: int = mini(end_cap,mini(cap,hp+acquired))
		offer(s,Model.H_PACT)
		var before: String = state_of(m)
		show(s)
		var tag: String = "Faction %d, Pacte, %d/%d PV, %s, %d défenseurs" % [side,hp,cap,entry[2],2 if armed else 0]
		check(state_of(m) == before,"%s : lecture seule" % tag)
		var sheet: Control = expect_place(s,"pact",tag)
		if sheet != null and sheet.get_child_count() > 0:
			var cut: bool = cap > end_cap
			var box: Node = sheet.get_child(0)
			var marks: int = 1 if cut else 0
			check(frame_ok(box,Vector2.ZERO,Vector2(704,63),"252a25","795c49" if cut else "55695b") and box.get_child_count() == 7+marks,"%s : cadre du Pacte" % tag)
			if box.get_child_count() == 7+marks:
				var accent := Color("f5b09f") if cut else Color("b1c5b9")
				check(picture_ok(box.get_child(0),Rect2(12,9,24,24),"forteresse_24") and (not cut or picture_ok(box.get_child(1),Rect2(25,21,16,16),"si_malus_16")),"%s : forteresse et malus" % tag)
				check(label_ok(box.get_child(1+marks),"−1 PV max." if cut else "Plancher de 1 PV max. atteint",Vector2(49,8),Vector2(265,24),17,accent) and fits(box.get_child(1+marks)),"%s : effet" % tag)
				check(label_ok(box.get_child(2+marks),"À la fin d’une vague gagnée",Vector2(49,34),Vector2(290,22),14,Color("d4c195")),"%s : moment" % tag)
				check(label_ok(box.get_child(3+marks),"%d / %d PV" % [hp,cap],Vector2(344,8),Vector2(114,24),17,Color("e0dbbf")) and fits(box.get_child(3+marks)),"%s : PV actuels" % tag)
				check(label_ok(box.get_child(4+marks),"→",Vector2(474,8),Vector2(24,24),17,Color("d4c195")),"%s : flèche" % tag)
				check(label_ok(box.get_child(5+marks),"%d / %d PV" % [end_hp,end_cap],Vector2(510,8),Vector2(180,24),17,accent) and fits(box.get_child(5+marks)),"%s : %d / %d PV en fin de vague" % [tag,end_hp,end_cap])
				var healed: bool = end_hp > mini(hp,end_cap)
				check(label_ok(box.get_child(6+marks),"Avec les soins de fin de vague acquis" if healed else "À partir des PV actuels",Vector2(344,34),Vector2(350,22),14,Color("b1c5b9")),"%s : origine des PV" % tag)
				if healed: note("pact_healed")
			note("pact_cut" if cut else "pact_floor")
			# Sous l'encart, 82 px plus bas : les lignes des défenseurs, ou le texte de l'aperçu sans défenseur.
			var below: Array = sheet.get_children().slice(1)
			if armed:
				check(below.size() == s.impact_units.size() and below.size() == 2 and below.all(func(row: Node) -> bool: return row is Panel and row.has_meta("slot")),"%s : une ligne par défenseur" % tag)
				if not below.is_empty(): check(below[0].position == Vector2(0,82) and sheet.custom_minimum_size.y == 82.0+64.0*below.size(),"%s : lignes à 82 px" % tag)
			else:
				check(below.size() == 1 and below[0] is Label and below[0].position == Vector2(0,82) and below[0].text == s.bonus_impacts[0].text and sheet.custom_minimum_size.y == 82.0+below[0].size.y,"%s : texte sous l'encart" % tag)
				note("pact_text")
		check(m.choose_bonus(Model.H_PACT) and m.max_hp == cap and m.fortress_hp == hp,"%s : rien sur la forteresse au choix" % tag)
		m._wave_cleared_bonuses()
		check([m.fortress_hp,m.max_hp] == [end_hp,end_cap],"%s : %d / %d PV joués" % [tag,end_hp,end_cap])
		s.free()

# ---------------------------------------------------------------- Herse (R-47) et Muraille vivante (H-11)
func verify_protections(side: int) -> void:
	var cases: Array = []
	for code in [Model.B_GATE,Model.H_WALL]:
		for other in [false,true]: cases.append([code,other,false])
	cases.append([Model.H_WALL,true,true])
	cases.append([Model.B_GATE,true,true])
	cases.append([Model.H_WALL,false,true])
	for entry in cases:
		var code: int = entry[0]
		var other: bool = entry[1]
		var legacy: bool = entry[2]
		var s = scene(side)
		var m = s.model
		m.rules_v261 = not legacy
		if other: m.bonuses.append(Model.H_WALL if code == Model.B_GATE else Model.B_GATE)
		var gate: int = 1 if code == Model.B_GATE or other else 0
		var wall: int = (3 if legacy else 5) if code == Model.H_WALL or other else 0
		offer(s,code,6)
		var before: String = state_of(m)
		show(s)
		var tag: String = "Faction %d, %s, %s%s" % [side,Model.Campaign.BONUSES[code].code,"avec l'autre protection" if other else "seule"," (règles v0.260)" if legacy else ""]
		check(state_of(m) == before,"%s : lecture seule" % tag)
		var sheet: Control = expect_place(s,"protections",tag)
		if sheet != null:
			var both: bool = gate > 0 and wall > 0
			var height: float = 132.0 if both else 99.0
			check(sheet.custom_minimum_size == Vector2(994,height) and sheet.get_child_count() == 1,"%s : un cadre, %d px" % [tag,int(height)])
			var box: Node = sheet.get_child(0)
			var total: int = gate+wall
			check(frame_ok(box,Vector2.ZERO,Vector2(544,height),"1d3028","586f55") and box.get_child_count() == 1+(3+2*gate if gate > 0 else 0)+(3+2*wall if wall > 0 else 0),"%s : cadre" % tag)
			if box.get_child_count() > 0:
				check(label_ok(box.get_child(0),"1 passage sans dégâts" if total == 1 else "%d passages sans dégâts" % total,Vector2(14,11),Vector2(500,24),19,Color("d8e8cc")),"%s : %d passage(s)" % [tag,total])
			var at: int = 1
			var y: float = 45.0
			for row in [[Model.B_GATE,gate],[Model.H_WALL,wall]]:
				if int(row[1]) == 0 or at >= box.get_child_count(): continue
				var is_gate: bool = row[0] == Model.B_GATE
				var offered: bool = row[0] == code
				check(picture_ok(box.get_child(at),Rect2(14,y+3,24,24),"herse_24" if is_gate else "forteresse_24") and label_ok(box.get_child(at+1),"Herse" if is_gate else "Muraille vivante",Vector2(49,y+4),Vector2(183,22),16,Color("e0dbbf")),"%s : %s" % [tag,"Herse" if is_gate else "Muraille"])
				for index in range(int(row[1])):
					var polygon: Node = box.get_child(at+2+2*index)
					var edge: Node = box.get_child(at+3+2*index)
					var anchor := Vector2(246+17*index,y+15)
					var shape := PackedVector2Array([anchor+Vector2(-5,0),anchor+Vector2(0,-5),anchor+Vector2(5,0),anchor+Vector2(0,5),anchor+Vector2(-5,0)])
					check(polygon is Polygon2D and polygon.polygon == shape and polygon.color == Color("c1dba3") and edge is Line2D and edge.points == shape and edge.width == 1.0 and edge.antialiased and edge.default_color == Color("91ae78"),"%s : losange %d" % [tag,index])
				check(246.0+17.0*(int(row[1])-1)+5.0 < 366.0,"%s : losanges avant l'origine" % tag)
				var state: Node = box.get_child(at+2+2*int(row[1]))
				check(label_ok(state,"Avec ce choix" if offered else "Déjà acquise",Vector2(366,y+4),Vector2(164,22),14,Color("d8e8cc") if offered else Color("afc2b9")),"%s : origine de la %s" % [tag,"Herse" if is_gate else "Muraille"])
				at += 3+2*int(row[1])
				y += 33.0
			note("wall_legacy" if legacy and wall > 0 else "both" if both else "gate_alone" if gate > 0 else "wall_alone")
			await no_scroll(s,tag)
		# Passages joués : les `gate + wall` premiers sans dégâts, le suivant touche ; la vague suivante recommence.
		check(m.choose_bonus(code),"%s : choix" % tag)
		var hp: int = m.fortress_hp
		if start_passages(m,gate+wall+1):
			for index in range(gate+wall):
				arrival(m)
				check(m.fortress_hp == hp,"%s : passage %d sans dégâts" % [tag,index+1])
			arrival(m)
			check(m.fortress_hp < hp,"%s : passage %d touche" % [tag,gate+wall+1])
			check(m.phase == "finished","%s : vague finie" % tag)
			var renewed: int = m.fortress_hp
			if start_passages(m,1):
				arrival(m)
				check(m.fortress_hp == renewed,"%s : protection renouvelée à la vague suivante" % tag)
			note("rule_shield")
		else: check(false,"%s : vague de passages" % tag)
		s.free()

# ---------------------------------------------------------------- Dernier souffle (R-53)
func verify_last_stand(side: int) -> void:
	var cases: Array = [[1,false],[6,false],[11,false],[12,false],[20,false]]
	if side == 1: cases.append_array([[6,true],[20,true]])
	for entry in cases:
		var cap: int = entry[0]
		var legacy: bool = entry[1]
		var s = scene(side)
		var m = s.model
		m.rules_v271 = not legacy
		m.max_hp = cap
		m.fortress_hp = cap
		var boosted: bool = side == 1 and not legacy
		var next_cap: int = cap+6 if boosted else cap
		var after: int = next_cap if boosted else mini(cap,11)
		offer(s,Model.B_LASTSTAND,6)
		var before: String = state_of(m)
		show(s)
		var tag: String = "Faction %d, Dernier souffle, %d PV max.%s" % [side,cap," (règles v0.270)" if legacy else ""]
		check(state_of(m) == before,"%s : lecture seule" % tag)
		var sheet: Control = expect_place(s,"last_stand",tag)
		if sheet != null:
			check(sheet.custom_minimum_size == Vector2(994,86) and sheet.get_child_count() == 3,"%s : deux cadres et une flèche, 86 px" % tag)
			if sheet.get_child_count() == 3:
				check(label_ok(sheet.get_child(1),"→",Vector2(327,26),Vector2(36,28),22,Color("d4c195")),"%s : flèche" % tag)
				var states: Array = [[sheet.get_child(0),0,cap,false],[sheet.get_child(2),after,next_cap,true]]
				for state in states:
					var box: Node = state[0]
					var saved: bool = state[3]
					var tint: String = "c4e3a8" if saved else "f5b09f"
					check(frame_ok(box,Vector2(365 if saved else 0,0),Vector2(307,86),"1d3028" if saved else "302927","586f55" if saved else "775547") and box.get_child_count() == 5,"%s : cadre %s" % [tag,"sauvé" if saved else "fatal"])
					if box.get_child_count() != 5: continue
					check(picture_ok(box.get_child(0),Rect2(12,10,24,24),"dernier_souffle_24" if saved else "pv_24") and label_ok(box.get_child(1),"Forteresse sauvée" if saved else "Coup fatal",Vector2(45,12),Vector2(160,22),16,Color("e0dbbf")) and fits(box.get_child(1)),"%s : légende" % tag)
					check(label_ok(box.get_child(2),"%d / %d PV" % [state[1],state[2]],Vector2(195,10),Vector2(100,24),17,Color(tint),true) and fits(box.get_child(2)),"%s : %d / %d PV" % [tag,state[1],state[2]])
					check(bar_ok(box.get_child(3),Rect2(12,57,roundf(283.0*state[2]/next_cap),8),"4a5c50" if saved else "63483e") and bar_ok(box.get_child(4),Rect2(12,57,roundf(283.0*state[1]/next_cap),8),tint),"%s : jauge" % tag)
			note("stand_legacy" if legacy and side == 1 else "stand_horde" if boosted else "stand_alliance")
			await no_scroll(s,tag)
		# Chute jouée : la forteresse tombe à 0 PV et se relève une fois, puis tombe.
		check(m.choose_bonus(Model.B_LASTSTAND) and m.max_hp == cap and m.fortress_hp == cap,"%s : rien au choix" % tag)
		if start_passages(m,3):
			m.fortress_hp = 1
			arrival(m)
			check(m.last_stand_used and m.max_hp == next_cap and m.fortress_hp == after,"%s : relevée à %d / %d PV" % [tag,after,next_cap])
			m.fortress_hp = 1
			arrival(m)
			check(m.phase == "defeat" and m.fortress_hp == 0 and m.max_hp == next_cap,"%s : une seule fois" % tag)
			note("rule_stand")
		else: check(false,"%s : vague de chute" % tag)
		s.free()

# ---------------------------------------------------------------- encart refait quand la partie change
func verify_refresh(side: int) -> void:
	var s = scene(side)
	var m = s.model
	m.gold = 85
	open(s,Model.B_INTEREST)
	var first: Control = s.bonus_sheets[0]
	s._update_interface()
	check(s.bonus_sheets[0] == first,"Faction %d : encart gardé tant que rien ne change" % side)
	m.gold = 380
	s._update_interface()
	var second: Control = s.bonus_sheets[0]
	check(second != null and second != first and first.get_parent() == null,"Faction %d : encart refait quand l'or change" % side)
	if second != null:
		var box: Node = second.get_child(0)
		check(box.get_child(2).text == "Pour 380 or en réserve" and box.get_child(3).text == "+25 or","Faction %d : nouveau solde lu" % side)
		note("refreshed")
	s._close_bonus_details()
	m.fortress_hp = 5
	open(s,Model.B_REPAIRS)
	var repairs: Control = s.bonus_sheets[0]
	check(repairs != null and repairs.get_child(0).get_child(3).text == "5 / %d PV" % m.max_hp,"Faction %d : PV lus à l'ouverture" % side)
	s.free()
