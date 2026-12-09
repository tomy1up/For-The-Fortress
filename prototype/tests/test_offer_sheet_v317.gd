extends SceneTree
## Bonus de dégâts qui grandissent, dans le détail des offres (v0.317) : trois maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026.
## - Frénésie sanguinaire (c95fe853, R-56) : éliminations, bonus dès le choix, chemin jusqu'au plafond.
## - Moral montant (97116a3d, R-33) : bonus de chaque vague restante.
## - Rage du désespoir (8a40f08c, R-49) : PV manquants de la forteresse et bonus qu'ils donnent.
## Valeurs écrites telles quelles d'après les ateliers de Codex. Chaque aperçu est comparé à la partie jouée : bonus de dégâts du moteur après le choix,
## après une élimination, à chaque vague suivante et après des soins.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const OfferGrowth = preload("res://scripts/offer_growth.gd")
const Portraits = preload("res://scripts/portraits.gd")
const CODES := [55,32,48]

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
	for side in range(2):
		for recent in [true,false]:
			verify_bloodlust_rule(side,recent)
			verify_morale_rule(side,recent)
			verify_despair_rule(side,recent)
	for side in range(2):
		await verify_drawing(side)
		verify_refresh(side)
	for key in ["rule_bloodlust","rule_bloodlust_cap","rule_morale","rule_morale_end","rule_despair","rule_despair_cap","rule_despair_heal",
			"draw_bloodlust_rows","draw_bloodlust_text","draw_bloodlust_cap","draw_morale","draw_despair_rows","draw_despair_text","draw_despair_cap","kept","rebuilt"]:
		check(tally.get(key,0) > 0,"Cas rencontré : "+key)
	print("Cas rencontrés : ",tally)
	print("OFFER_SHEET_V317_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
## Partie de campagne en Héroïque (bonus héroïques et champions du chapitre 9), un défenseur posé.
func campaign(side: int, recent: bool) -> RefCounted:
	var m := Model.new()
	check(m.configure_difficulty(1) and m.configure_heroic_bonuses(9) and m.configure_champions(9),"Héroïque, chapitre 9")
	m.faction = side
	m.rules_v271 = recent
	check(m.buy(0,0 if side == 0 else 3),"Achat")
	return m

func scene(side: int) -> Node:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	var m := Model.new()
	check(m.configure_difficulty(1) and m.configure_heroic_bonuses(14) and m.configure_champions(14),"Héroïque, chapitre 14")
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	return s

func offer(s: Node, code: int, wave: int = 4) -> void:
	var m = s.model
	m.wave = wave
	m.phase = "bonus"
	m.heroic_choice = false
	m.bonus_offer.assign([code,0,1])
	s._update_bonus_panel()
	s._open_bonus_details(0)

## Choix du bonus `code` à la vague `wave`, comme en jeu ; le second choix héroïque éventuel est laissé de côté.
func choose(m, code: int, wave: int = 4) -> void:
	m.wave = wave
	m.phase = "bonus"
	m.heroic_choice = false
	m.bonus_offer.assign([code,0,1])
	check(m.choose_bonus(code),"Bonus %d choisi" % code)
	m.heroic_choice = false
	m.bonus_offer.clear()
	m.phase = "finished"

func direct(m) -> float:
	return float(m.get_stats(0).direct_bonus)

func state_of(m) -> String:
	return JSON.stringify([m.gold,m.fortress_hp,m.max_hp,m.bonuses,m.defenders,m.bonus_offer,m.wave,m.phase,m.total_income,m.enemies,m.event_log.size(),m.killed,m.total_killed,m.faction,m.rules_v261,m.rules_v271,str(m.rng.state)])

func width(item: Label, text: String, size: int) -> float:
	return item.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

## Libellé construit comme `_label` : la taille, posée avant la police, peut être portée à celle du texte en police par défaut (16 px).
func label_ok(item: Node, text: String, area: Rect2, font: int, ink: String, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> bool:
	if not item is Label: return false
	var face: Font = item.get_theme_font("font")
	var natural := Vector2(maxf(width(item,text,16),width(item,text,font))+1.0,maxf(face.get_height(16),face.get_height(font))+2.0)
	var sized: bool = item.size.x >= area.size.x-0.01 and item.size.y >= area.size.y-0.01 and item.size.x <= maxf(area.size.x,natural.x)+0.01 and item.size.y <= maxf(area.size.y,natural.y)
	return item.text == text and item.position.is_equal_approx(area.position) and sized and item.get_theme_font_size("font_size") == font and item.get_theme_color("font_color") == Color(ink) \
		and item.mouse_filter == Control.MOUSE_FILTER_IGNORE and item.horizontal_alignment == align and width(item,text,font) <= area.size.x

func frame_ok(item: Node, area: Rect2, fill: String, border: String) -> bool:
	if not item is Panel: return false
	var style: StyleBoxFlat = item.get_theme_stylebox("panel") as StyleBoxFlat
	return style != null and style.bg_color == Color(fill) and style.border_color == Color(border) and style.border_width_left == 1 and style.border_width_top == 1 \
		and style.border_width_right == 1 and style.border_width_bottom == 1 and style.corner_radius_top_left == 4 and style.corner_radius_bottom_right == 4 \
		and item.position == area.position and item.size == area.size and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func picture_ok(item: Node, area: Rect2, texture: Texture2D) -> bool:
	return item is TextureRect and item.position == area.position and item.size == area.size and texture != null and item.texture == texture and item.mouse_filter == Control.MOUSE_FILTER_IGNORE \
		and item.expand_mode == TextureRect.EXPAND_IGNORE_SIZE and item.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED

func bar_ok(item: Node, area: Rect2, color: String) -> bool:
	return item is ColorRect and item.position == area.position and item.size == area.size and item.color == Color(color) and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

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
	check(OfferGrowth.CODES == [Model.B_BLOODLUST,Model.B_MORALE,Model.B_DESPAIR] and OfferGrowth.CODES == CODES,"Trois offres concernées")
	check(OfferGrowth.ALONE == ["morale"] and OfferGrowth.ABOVE == ["bloodlust","despair"],"Moral seul ; Frénésie et Rage au-dessus des défenseurs")
	check(OfferGrowth.TITLES == {"morale":"Bonus de dégâts dans les vagues restantes"},"Titre de la frise")
	check(OfferGrowth.HEIGHTS == {"bloodlust":110.0,"despair":140.0} and OfferGrowth.SPACES == {"bloodlust":124.0,"despair":155.0} and OfferGrowth.MORALE_HEIGHT == 198.0,"Hauteurs et places réservées")
	check(Model.Campaign.WAVES.size() == 10,"Dix vagues de campagne")
	for code in [0,Model.B_REPAIRS,Model.B_FIRST,Model.H_PACT,Model.B_GIANTS,Model.B_RAPID]:
		check(OfferGrowth.facts(code,Model.new()).is_empty(),"Offre %d : aucun aperçu de progression" % code)

# ---------------------------------------------------------------- règles partagées
## Frénésie : gain, plafond et éliminations restantes égaux au bonus de dégâts du moteur après le choix, puis après d'autres éliminations (atelier de Codex).
func verify_bloodlust_rule(side: int, recent: bool) -> void:
	for kills in [0,1,17,29,49,50,73]:
		var m = campaign(side,recent)
		m.total_killed = kills
		var tag: String = "Frénésie, faction %d, %d éliminations" % [side,kills]
		var before: String = state_of(m)
		var values: Dictionary = OfferGrowth.facts(Model.B_BLOODLUST,m)
		check(state_of(m) == before,"%s : lecture seule" % tag)
		var gain: int = mini(50,kills)
		check(values == {"kind":"bloodlust","kills":kills,"gain":gain,"cap":50,"remaining":50-gain},"%s : %s" % [tag,values])
		var base: float = direct(m)
		choose(m,Model.B_BLOODLUST)
		check(m.total_killed == kills and is_equal_approx(direct(m)-base,gain*0.01),"%s : +%d %% dès le choix" % [tag,gain])
		# Une élimination jouée de plus, puis le nombre d'éliminations annoncé pour atteindre le plafond.
		var enemy: Dictionary = Model.make_enemy(95,1,0.0,m.faction)
		m.enemies.assign([enemy])
		m._apply_damage({95:float(enemy.hp)+1.0})
		check(m.total_killed == kills+1 and is_equal_approx(direct(m)-base,mini(50,kills+1)*0.01),"%s : une élimination de plus" % tag)
		m.total_killed = kills+int(values.remaining)
		check(is_equal_approx(direct(m)-base,0.50),"%s : plafond après %d éliminations" % [tag,values.remaining])
		if int(values.remaining) > 0:
			m.total_killed -= 1
			check(direct(m)-base < 0.50-0.001,"%s : plafond pas encore atteint une élimination plus tôt" % tag)
		else:
			note("rule_bloodlust_cap")
		note("rule_bloodlust")

## Moral montant : bonus de chaque vague restante égal au bonus du moteur une fois la vague préparée (atelier de Codex).
func verify_morale_rule(side: int, recent: bool) -> void:
	for current in [2,4,6,8]:
		var m = campaign(side,recent)
		m.wave = current
		var tag: String = "Moral, faction %d, fin de vague %d" % [side,current]
		var before: String = state_of(m)
		var values: Dictionary = OfferGrowth.facts(Model.B_MORALE,m)
		check(state_of(m) == before,"%s : lecture seule" % tag)
		var want: Array = []
		for wave in range(current+1,11): want.append({"wave":wave,"gain":2*(wave-1)})
		check(values == {"kind":"morale","waves":want,"scale":18,"pace":2},"%s : %s" % [tag,values])
		var base: float = direct(m)
		choose(m,Model.B_MORALE,current)
		for entry in values.waves:
			check(m.prepare_next_wave() and m.wave == int(entry.wave),"%s : vague %d préparée" % [tag,entry.wave])
			check(is_equal_approx(direct(m)-base,float(entry.gain)/100.0),"%s : +%d %% en vague %d" % [tag,entry.gain,entry.wave])
			m.phase = "finished"
		check(m.wave == 10 and not m.prepare_next_wave(),"%s : la vague 10 est la dernière" % tag)
		check(OfferGrowth.facts(Model.B_MORALE,m).is_empty(),"%s : aucune vague restante après la dixième" % tag)
		note("rule_morale")
	# Vagues des offres (règles actuelles et anciennes) : huit tuiles au plus, la frise tient dans la zone de 994 px.
	var m = campaign(side,recent)
	for rules in [true,false]:
		m.rules_v232 = rules
		for wave in m.bonus_waves():
			m.wave = wave
			var tiles: int = OfferGrowth.facts(Model.B_MORALE,m).waves.size()
			check(tiles == 10-wave and 120*(tiles-1)+110 <= 994,"Moral, fin de vague %d : %d tuiles dans la zone" % [wave,tiles])
			note("rule_morale_end")

## Rage : PV, gain et plafond égaux au bonus du moteur après le choix, puis après les soins de fin de vague (atelier de Codex).
func verify_despair_rule(side: int, recent: bool) -> void:
	for state in [[20,20],[20,12],[20,6],[20,5],[20,2],[8,1],[24,10],[24,9],[24,8]]:
		var m = campaign(side,recent)
		m.max_hp = state[0]
		m.fortress_hp = state[1]
		var tag: String = "Rage, faction %d, %d / %d PV" % [side,state[1],state[0]]
		var before: String = state_of(m)
		var values: Dictionary = OfferGrowth.facts(Model.B_DESPAIR,m)
		check(state_of(m) == before,"%s : lecture seule" % tag)
		var gain: int = mini(45,3*(state[0]-state[1]))
		check(values == {"kind":"despair","hp":state[1],"max":state[0],"gain":gain,"cap":45,"pace":3},"%s : %s" % [tag,values])
		if gain == 45: note("rule_despair_cap")
		var base: float = direct(m)
		choose(m,Model.B_DESPAIR)
		check(m.fortress_hp == state[1] and is_equal_approx(direct(m)-base,gain*0.01),"%s : +%d %% dès le choix" % [tag,gain])
		# Soins de fin de vague (Réparations) : le bonus du moteur et l'aperçu suivent les PV soignés.
		m.bonuses.append(Model.B_REPAIRS)
		m._wave_cleared_bonuses()
		var healed: Dictionary = OfferGrowth.facts(Model.B_DESPAIR,m)
		check(m.fortress_hp >= state[1] and healed.hp == m.fortress_hp and healed.max == m.max_hp and is_equal_approx(direct(m)-base,healed.gain*0.01),"%s : après soins, %s" % [tag,healed])
		if healed.gain < gain: note("rule_despair_heal")
		note("rule_despair")

# ---------------------------------------------------------------- dessin
func verify_drawing(side: int) -> void:
	# Frénésie : avec et sans défenseur concerné, au plafond ; Rage : forteresse entamée, intacte, au plafond, juste avant, maximum de 24 PV ;
	# Moral : trois fins de vague.
	var cases: Array = [[55,17,1],[55,0,1],[55,1,1],[55,49,1],[55,73,1],[55,30,0],[32,2,1],[32,4,1],[32,8,1],[48,12,1],[48,20,1],[48,5,1],[48,14,0],[48,6,1],[48,10,1,24]]
	for case in cases:
		var code: int = case[0]
		var s = scene(side)
		var m = s.model
		if case[2] > 0: check(m.buy(0,0 if side == 0 else 3),"Achat")
		var wave: int = 4
		if code == Model.B_BLOODLUST: m.total_killed = case[1]
		if code == Model.B_MORALE: wave = case[1]
		if code == Model.B_DESPAIR:
			if case.size() > 3: m.max_hp = case[3]
			m.fortress_hp = case[1]
		var tag: String = "Faction %d, %s, %d" % [side,Model.Campaign.BONUSES[code].name,case[1]]
		offer(s,code,wave)
		var values: Dictionary = OfferGrowth.facts(code,m)
		var before: String = state_of(m)
		s._update_interface()
		check(state_of(m) == before,"%s : lecture seule" % tag)
		var sheet: Control = s.bonus_sheets[0]
		check(sheet != null and sheet.get_parent() == s.bonus_impact_scrollers[0] and not s.bonus_impacts[0].visible and all_ignore(sheet) and sheet.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : fiche à la place du texte" % tag)
		check(s.bonus_impact_titles[0].text == ("Bonus de dégâts dans les vagues restantes" if code == Model.B_MORALE else "Avec votre défense actuelle") and s.bonus_impact_titles[0].visible and not s.bonus_paid_note.visible,"%s : titre de la zone" % tag)
		check(s.bonus_impacts[0].text == Main._tie_percent(s._bonus_impact_text(code)),"%s : texte de l'aperçu gardé" % tag)
		if sheet == null:
			s.free()
			continue
		check(not await scrollbar(s),"%s : sans barre de défilement" % tag)
		match code:
			Model.B_BLOODLUST: draw_bloodlust(sheet,values,not s.impact_units.is_empty(),tag)
			Model.B_MORALE: draw_morale(sheet,values,wave,tag)
			Model.B_DESPAIR: draw_despair(sheet,values,not s.impact_units.is_empty(),tag)
		s.free()

## Lignes des défenseurs ou reste du texte à partir de `top`, après l'encart.
func below(sheet: Control, first: int, top: float, rows: bool, tag: String) -> void:
	check(sheet.get_child_count() > first,"%s : lignes ou texte sous l'encart" % tag)
	if sheet.get_child_count() <= first: return
	check(sheet.get_child(first).position.y == top,"%s : %s à y = %d" % [tag,"lignes" if rows else "texte",int(top)])
	if rows: check(sheet.get_child(first) is Panel and sheet.get_child(first).get_meta("slot",-1) == 0,"%s : ligne du défenseur" % tag)
	else: check(sheet.get_child(first) is Label and sheet.get_child_count() == first+1 and sheet.custom_minimum_size.y == top+sheet.get_child(first).size.y,"%s : texte sous l'encart" % tag)

func draw_bloodlust(sheet: Control, values: Dictionary, rows: bool, tag: String) -> void:
	var box = sheet.get_child(0)
	check(frame_ok(box,Rect2(0,0,640,110),"1f3128","6b825e") and box.get_child_count() == 8,"%s : cadre de 640 × 110 px" % tag)
	below(sheet,1,124.0,rows,tag)
	if box.get_child_count() != 8: return
	var kills: int = values.kills
	var gain: int = values.gain
	var remaining: int = values.remaining
	check(picture_ok(box.get_child(0),Rect2(14,11,24,24),Portraits.icon("degats_24")) and picture_ok(box.get_child(1),Rect2(29,24,16,16),Portraits.icon("si_par_elimination_16")),"%s : pictogrammes" % tag)
	check(label_ok(box.get_child(2),"%d ennemi%s éliminé%s" % [kills,"s" if kills != 1 else "","s" if kills != 1 else ""],Rect2(53,12,285,24),17,"e0dbbf"),"%s : compte" % tag)
	check(label_ok(box.get_child(3),"+%d %% aux dégâts dès le choix" % gain,Rect2(330,11,294,25),18,"d8e8cc",HORIZONTAL_ALIGNMENT_RIGHT),"%s : gain" % tag)
	check(bar_ok(box.get_child(4),Rect2(16,54,608,8),"46554b") and bar_ok(box.get_child(5),Rect2(16,54,roundf(608.0*gain/50.0),8),"bfdca2"),"%s : jauge" % tag)
	var note_text: String = "Plafond atteint" if remaining == 0 else "Encore %d élimination%s pour atteindre le plafond" % [remaining,"s" if remaining > 1 else ""]
	check(label_ok(box.get_child(6),note_text,Rect2(16,73,480,24),14,"b1c5b9"),"%s : « %s »" % [tag,note_text])
	check(label_ok(box.get_child(7),"+50 % max.",Rect2(519,73,105,24),14,"d4c195",HORIZONTAL_ALIGNMENT_RIGHT),"%s : plafond" % tag)
	note("draw_bloodlust_cap" if remaining == 0 else "draw_bloodlust_rows" if rows else "draw_bloodlust_text")

func draw_morale(sheet: Control, values: Dictionary, wave: int, tag: String) -> void:
	var tiles: int = values.waves.size()
	check(sheet.custom_minimum_size == Vector2(994,198) and sheet.get_child_count() == tiles+2,"%s : frise de 994 × 198 px, %d tuiles" % [tag,tiles])
	if sheet.get_child_count() != tiles+2: return
	for index in range(tiles):
		var entry: Dictionary = values.waves[index]
		var first: bool = index == 0
		var tile = sheet.get_child(index)
		check(frame_ok(tile,Rect2(120*index,0,110,153),"26372a" if first else "1d3028","809770" if first else "496153") and tile.get_child_count() == 4,"%s : tuile %d" % [tag,index])
		if tile.get_child_count() != 4: continue
		check(label_ok(tile.get_child(0),"Vague %d" % entry.wave,Rect2(5,12,100,24),15,"d4c195" if first else "b1c5b9",HORIZONTAL_ALIGNMENT_CENTER),"%s : vague %d" % [tag,entry.wave])
		check(label_ok(tile.get_child(1),"+%d %%" % entry.gain,Rect2(5,42,100,25),19,"d8e8cc",HORIZONTAL_ALIGNMENT_CENTER),"%s : +%d %%" % [tag,entry.gain])
		var height: float = roundf(59.0*entry.gain/18.0)
		check(bar_ok(tile.get_child(2),Rect2(44,78,22,59),"46554b") and bar_ok(tile.get_child(3),Rect2(44,137-height,22,height),"d2e7b6" if first else "94ad80"),"%s : barre de la vague %d" % [tag,entry.wave])
	check(picture_ok(sheet.get_child(tiles),Rect2(0,164,24,24),Portraits.icon("degats_24")),"%s : pictogramme" % tag)
	check(label_ok(sheet.get_child(tiles+1),"+2 points de bonus par vague jouée",Rect2(31,165,620,24),15,"b1c5b9"),"%s : pas du bonus" % tag)
	check(int(values.waves[-1].wave) == 10 and int(values.waves[0].wave) == wave+1,"%s : de la prochaine vague à la dixième" % tag)
	note("draw_morale")

func draw_despair(sheet: Control, values: Dictionary, rows: bool, tag: String) -> void:
	var hp: int = values.hp
	var cap: int = values.max
	var gain: int = values.gain
	var missing: int = cap-hp
	check(sheet.get_child_count() >= 4,"%s : deux cadres, flèche et rappel" % tag)
	if sheet.get_child_count() < 4: return
	below(sheet,4,155.0,rows,tag)
	var state: String = "%d PV manquant%s" % [missing,"s" if missing > 1 else ""] if missing > 0 else "Forteresse intacte"
	var rule: String = "Plafond atteint · +45 % maximum" if gain == 45 else "+3 % par PV manquant · +45 % maximum"
	var gauges: Array = [[0.0,"forteresse_24","PV de la forteresse","%d / %d PV" % [hp,cap],"acd08c","654f48",roundf(414.0*hp/cap),state],
		[493.0,"degats_24","Bonus de dégâts","+%d %%" % gain,"f1cd88","505442",roundf(414.0*gain/45.0),rule]]
	for index in range(2):
		var w: Array = gauges[index]
		var box = sheet.get_child(2*index)
		check(frame_ok(box,Rect2(w[0],0,446,110),"1f3128","647e59") and box.get_child_count() == 6,"%s : cadre %d" % [tag,index])
		if box.get_child_count() != 6: continue
		check(picture_ok(box.get_child(0),Rect2(14,11,24,24),Portraits.icon(w[1])) and label_ok(box.get_child(1),w[2],Rect2(50,12,242,24),17,"e0dbbf"),"%s : en-tête %d" % [tag,index])
		check(label_ok(box.get_child(2),w[3],Rect2(296,11,134,25),18,w[4],HORIZONTAL_ALIGNMENT_RIGHT),"%s : « %s »" % [tag,w[3]])
		check(bar_ok(box.get_child(3),Rect2(16,54,414,8),w[5]) and bar_ok(box.get_child(4),Rect2(16,54,w[6],8),w[4]),"%s : jauge %d" % [tag,index])
		check(label_ok(box.get_child(5),w[7],Rect2(16,73,417,24),14,"b1c5b9"),"%s : « %s »" % [tag,w[7]])
	check(label_ok(sheet.get_child(1),"→",Rect2(460,34,28,26),21,"d4c195"),"%s : flèche" % tag)
	check(label_ok(sheet.get_child(3),"Les soins peuvent réduire le bonus.",Rect2(0,116,950,24),14,"b1c5b9"),"%s : rappel des soins" % tag)
	note("draw_despair_cap" if gain == 45 else "draw_despair_rows" if rows else "draw_despair_text")

## Fiche gardée tant que rien ne change ; refaite quand les éliminations ou les PV changent.
func verify_refresh(side: int) -> void:
	var s = scene(side)
	check(s.model.buy(0,0 if side == 0 else 3),"Achat")
	s.model.total_killed = 17
	offer(s,Model.B_BLOODLUST)
	var first: Control = s.bonus_sheets[0]
	s._update_interface()
	check(first != null and s.bonus_sheets[0] == first,"Faction %d : aperçu gardé" % side)
	note("kept")
	s.model.total_killed = 18
	s._update_interface()
	var second: Control = s.bonus_sheets[0]
	check(second != null and second != first and second.get_child(0).get_child(2).text == "18 ennemis éliminés","Faction %d : aperçu refait après une élimination" % side)
	offer(s,Model.B_DESPAIR)
	var gauge: Control = s.bonus_sheets[0]
	s.model.fortress_hp -= 3
	s._update_interface()
	check(s.bonus_sheets[0] != gauge and s.bonus_sheets[0].get_child(2).get_child(2).text == "+9 %","Faction %d : aperçu refait après une perte de PV" % side)
	note("rebuilt")
	s.free()
