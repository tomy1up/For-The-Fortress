extends SceneTree
## Capacités des attaquants des biomes dans la fiche d'inspection (v0.310) : maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026.
## - Braises du Golem (28ae5a90) : « 2 Braises à l’élimination » et la vignette de la Braise ; la Braise garde sa ligne écrite.
## - Vol d'or du Crabe pilleur (dc8f7e35) : or que le Crabe emporterait s'il passait, plafonné à 20, ou « Aucun or à voler ».
## - Charge du Bouquetin (76a5b2d8) : seuil sur la jauge et « Charge sous 50 % de vie », puis la charge en cours, puis « Charge utilisée ».
## - Rafale du Scorpion (b07ccb1c) : « Vitesse normale » ou « Rafale · Vitesse ×2 », seulement avec la Tempête de sable.
## - Taupe (56681708) : « En surface » ou « Sous terre · À couvert ».
## Les situations passent par les vraies règles du modèle (éclatement, charge, rafale, enfouissement). Rendu seulement : la fiche ne change pas la partie.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Marks = preload("res://scripts/inspection_marks.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const A = Model.Attackers
var checks: int = 0
var failures: int = 0
var seen: Dictionary = {}

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func note(key: String) -> void:
	seen[key] = seen.get(key,0)+1

func _initialize() -> void: call_deferred("run")

func run() -> void:
	root.size = Vector2i(1280,800)
	verify_constants()
	for side in range(2):
		verify_data(side)
		verify_golem(side)
		verify_crab(side)
		verify_ibex(side)
		verify_scorpion(side)
		verify_mole(side)
		verify_combined(side)
	print("Cas rencontrés : ",seen)
	print("BIOME_INSPECTION_V310_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
func mission(number: int, side: int, affix: bool = true) -> Node:
	var runtime: Dictionary = Catalogue.runtime(Catalogue.id_for(number,0))
	var m := Model.new(true,Model.Maps.for_id(runtime.map_id))
	check(m.configure_wave_set(runtime.wave_set_id) and m.configure_enemy_hp(Catalogue.faction_hp_percent(number,side,0)),"Vagues de la mission %d" % number)
	if affix and runtime.get("combat_affix") != null: check(m.configure_combat_affix(runtime.combat_affix),"Affixe de la mission %d" % number)
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	return s

func start(s: Node, schedule: Array) -> void:
	s.model.spawn_schedule.assign(schedule)
	check(s.model.start(),"Combat lancé")

func hover(s: Node, enemy: Dictionary) -> bool:
	var m = s.model
	var area: Rect2 = View.enemy_bounds(enemy,m.faction,m.enemy_route_points(enemy),m.enemy_route_length(enemy))
	s.inspection_pointer = area.get_center()
	if s.map_view.enemy_at(s.inspection_pointer) != enemy.id:
		for y in range(int(area.position.y),int(area.end.y)):
			for x in range(int(area.position.x),int(area.end.x)):
				if s.map_view.enemy_at(Vector2(x,y)) == enemy.id: s.inspection_pointer = Vector2(x,y)
	s._update_interface()
	return s.enemy_inspector.visible and s.map_view.inspected_enemy_id == enemy.id

func snapshot(s: Node) -> String:
	var m = s.model
	return var_to_str([m.enemies,m.curses,m.elapsed,m.fortress_hp,m.gold,m.total_killed,m.shots,m.affix_events])

func curse(s: Node, enemy: Dictionary) -> void:
	s.model.curses.assign([{"enemy_id":enemy.id,"source_id":0,"damage":4.8}])

func labels_of(card: Panel) -> Array:
	return card.get_children().filter(func(item: Node) -> bool: return item is Label)

func width_of(text: String, card: Panel) -> int:
	return ceili(labels_of(card)[0].get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x)

func ticks_of(s: Node) -> Array:
	return s.inspection_sheet.get_children().filter(func(item: Node) -> bool: return item is ColorRect)

## Fiche du jeu sur l'ennemi survolé : cadres de la maquette, chacun conforme, sur une rangée qui tient dans la fiche ; partie inchangée.
## `expected` : [[texte, pictogramme, teinte, atténué], ...] ; pictogramme « portrait » pour la vignette de la Braise.
func check_row(s: Node, enemy: Dictionary, expected: Array, key: String) -> void:
	var before: String = snapshot(s)
	check(hover(s,enemy),key+" : survolé")
	check(snapshot(s) == before,key+" : la fiche ne change pas la partie")
	var sheet = s.inspection_sheet
	var state: Dictionary = Marks.status(s.model,enemy,s.map_view.inspected_protection_links(),s.map_view._shield_ratio(enemy))
	check(state.family == "attacker","%s : famille des attaquants (%s)" % [key,state.family])
	var words: Array = expected.filter(func(entry: Array) -> bool: return entry[1] != "portrait").map(func(entry: Array) -> String: return entry[0])
	check(not s.enemy_status.visible and s.enemy_status.text == " · ".join(words),"%s : ligne écrite masquée, résumé « %s »" % [key,s.enemy_status.text])
	check(sheet.visible and sheet.position == s.enemy_status.position and sheet.get_index() == s.enemy_inspector.get_child_count()-1,key+" : cadres sur la ligne de statut, au-dessus de la fiche")
	var cards: Array = sheet.cards.filter(func(card: Panel) -> bool: return labels_of(card).size() < 2)
	check(cards.size() == expected.size(),"%s : %d cadres (%d)" % [key,expected.size(),cards.size()])
	var x: float = 0.0
	for index in range(mini(cards.size(),expected.size())):
		var card: Panel = cards[index]
		var entry: Array = expected[index]
		var label: String = "%s, cadre %d" % [key,index]
		check(card.position == Vector2(x,0),"%s : en (%d, 0) (%s)" % [label,x,card.position])
		var style: StyleBoxFlat = card.get_theme_stylebox("panel")
		check(style.border_width_left == 1 and style.border_width_top == 1 and style.border_width_right == 1 and style.border_width_bottom == 1 and style.corner_radius_top_left == 4 and style.corner_radius_bottom_right == 4,label+" : bord de 1 px, coins de 4 px")
		var tip: String = "Malédiction active." if entry[1] == "malediction_16" else ""
		check(card.tooltip_text == tip and card.mouse_filter == (Control.MOUSE_FILTER_IGNORE if tip.is_empty() else Control.MOUSE_FILTER_STOP),"%s : infobulle « %s »" % [label,card.tooltip_text])
		var pictures: Array = card.get_children().filter(func(item: Node) -> bool: return item is TextureRect)
		check(pictures.size() == 1 and pictures[0].texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR and pictures[0].expand_mode == TextureRect.EXPAND_IGNORE_SIZE and pictures[0].stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED and pictures[0].mouse_filter == Control.MOUSE_FILTER_IGNORE,label+" : une image lissée, ajustée")
		if entry[1] == "portrait":
			check(style.bg_color == Color("252a24") and style.border_color == Color("6c563f") and labels_of(card).is_empty(),label+" : vignette de la Braise")
			check(pictures[0].texture == Portraits.enemy(A.EMBER,s.model.faction) and pictures[0].texture != null and Rect2(pictures[0].position,pictures[0].size) == Rect2(3,1,20,20) and pictures[0].modulate.a == 1.0,label+" : portrait de la Braise en 20 × 20")
			check(card.size == Vector2(26,22),label+" : vignette de 26 × 22")
		else:
			var tone: Array = Marks.ATTACKER_TONES[entry[2]]
			check(style.bg_color == Color(tone[0]) and style.border_color == Color(tone[1]),"%s : teintes %s" % [label,entry[2]])
			var texture: Texture2D = Portraits.affix("sandstorm") if entry[1] == "sandstorm" else Portraits.icon(entry[1])
			check(pictures[0].texture == texture and texture != null and Rect2(pictures[0].position,pictures[0].size) == Rect2(5,3,16,16),"%s : pictogramme %s en (5, 3)" % [label,entry[1]])
			check(is_equal_approx(pictures[0].modulate.a,0.62 if entry[3] else 1.0),"%s : %s" % [label,"atténué" if entry[3] else "opaque"])
			var text: Label = labels_of(card)[0]
			check(text.text == entry[0] and text.position == Vector2(25,0) and text.get_theme_font_size("font_size") == 12 and text.get_theme_color("font_color") == Color(tone[2]) and text.vertical_alignment == VERTICAL_ALIGNMENT_CENTER and text.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : « %s » en 12 px à x = 25 (%s)" % [label,entry[0],text.text])
			check(card.size == Vector2(32+width_of(entry[0],card),22),label+" : 22 px de haut, 7 px après le texte")
		x += card.size.x+5.0
	check(x-5.0 <= s.enemy_inspector.size.x-sheet.position.x-10.0,"%s : une rangée qui tient dans la fiche (%d px)" % [key,x-5.0])
	var effects: bool = sheet.cards.size() > cards.size()
	check(effects or s.enemy_inspector.size.y == (212.0 if s.enemy_entry.visible else 190.0),"%s : fiche à sa taille (%s)" % [key,s.enemy_inspector.size.y])
	check_tick(s,enemy,key)

## Seuil de charge du Bouquetin : trait clair de 2 px sur un soutien sombre de 4 px, à la moitié de la jauge réelle, retiré dès la charge.
func check_tick(s: Node, enemy: Dictionary, key: String) -> void:
	var ticks: Array = ticks_of(s)
	var ready: bool = int(enemy.type) == A.IBEX and not enemy.get("charged",false)
	check(ticks.size() == (2 if ready else 0),"%s : %s" % [key,"seuil sur la jauge" if ready else "pas de seuil"])
	if not ready or ticks.size() != 2: return
	var bar: ProgressBar = s.enemy_health_bar
	var limit: float = bar.position.x+roundf(bar.size.x*A.CHARGE_THRESHOLD)
	var at: Vector2 = s.inspection_sheet.position
	check(Rect2(ticks[0].position+at,ticks[0].size) == Rect2(limit-2,bar.position.y-1,4,bar.size.y+2) and ticks[0].color == Color("142820"),"%s : soutien sombre de 4 px (%s)" % [key,Rect2(ticks[0].position+at,ticks[0].size)])
	check(Rect2(ticks[1].position+at,ticks[1].size) == Rect2(limit-1,bar.position.y,2,bar.size.y) and ticks[1].color == Color("e9cf95"),key+" : trait clair de 2 px")
	check(ticks.all(func(part: ColorRect) -> bool: return part.mouse_filter == Control.MOUSE_FILTER_IGNORE),key+" : seuil sans souris")
	check(bar.size.x > 0.0 and absf(limit-(bar.position.x+bar.size.x*0.5)) <= 0.5,key+" : seuil à la moitié de la jauge")

func written(s: Node, enemy: Dictionary, key: String) -> void:
	check(hover(s,enemy),key+" : survolé")
	check(s.enemy_status.visible and not s.inspection_sheet.visible and s.inspection_sheet.cards.is_empty() and ticks_of(s).is_empty(),key+" : ligne écrite, sans cadre")
	check(s.enemy_status.text.begins_with(Marks.origin(s.model,enemy)),"%s : origine (%s)" % [key,s.enemy_status.text])

# ---------------------------------------------------------------- valeurs des maquettes
func verify_constants() -> void:
	check(Marks.FAMILIES.attacker == {"height":22.0,"gap":5.0,"pitch":26.0},"Cadres des attaquants : 22 px de haut, écart de 5 px, repli au pas de 26 px")
	check(Marks.ATTACKER_TONES == {"ember":["362b1e","936d46","f1d29e"],"idle":["282b27","506457","c6d6c6"],"ready":["222d26","647252","e9dfba"],"boost":["392d1e","9d7542","f6d69d"],"surface":["1b2926","406255","c4d2c8"],"burrowed":["282738","676382","e0d5f1"],"curse":["28273a","646280","d3afe4"]},"Teintes des cinq maquettes")
	check(Marks.EMBER_TILE == ["252a24","6c563f"] and Marks.TICK_TINTS == ["142820","e9cf95"],"Vignette de la Braise et seuil de charge")
	check(A.EMBERS == 2 and A.CRAB_THEFT == 20 and A.CHARGE_THRESHOLD == 0.5 and A.CHARGE_RATE == 0.7 and A.STORM_RATE == 1.0,"Valeurs lues par les cadres")
	for name in ["explosion_mort_24","or_16","si_rapides_16","biome_mines_24","malediction_16"]: check(Portraits.icon(name) != null,"Pictogramme %s" % name)
	check(Portraits.affix("sandstorm") != null,"Pictogramme de la Tempête de sable")

# ---------------------------------------------------------------- données
func verify_data(side: int) -> void:
	var s = mission(71,side)
	var m = s.model
	var golem: Dictionary = Model.make_enemy(1,A.GOLEM,0.0,side)
	golem.distance = 6.0
	check(Marks.status(m,golem,[],0.0) == {"family":"attacker","cards":[Marks.card("2 Braises à l’élimination","explosion_mort_24",Color("8da799"),"",false,-1.0,"ember"),Marks.card("","portrait:%d:%d" % [A.EMBER,side],Color("8da799"))]},"%d : Golem, Braises et vignette" % side)
	check(Marks.summary(Marks.status(m,golem,[],0.0)) == "2 Braises à l’élimination","%d : résumé sans la vignette" % side)
	curse(s,golem)
	check(Marks.status(m,golem,[],0.0).cards[-1] == Marks.card("Maudit","curse",Color("d3afe4"),"Malédiction active.",false,-1.0,"curse"),"%d : Golem maudit" % side)
	m.curses.clear()
	var ember: Dictionary = Model.make_enemy(2,A.EMBER,0.0,side)
	check(Marks.status(m,ember,[],0.0) == {"family":"","cards":[]},"%d : la Braise garde sa ligne écrite" % side)
	var crab: Dictionary = Model.make_enemy(3,A.CRAB,0.0,side)
	for case in [[100,"−20 or si passage réussi",false],[20,"−20 or si passage réussi",false],[19,"−19 or si passage réussi",false],[1,"−1 or si passage réussi",false],[0,"Aucun or à voler",true]]:
		m.gold = case[0]
		check(Marks.status(m,crab,[],0.0).cards == [Marks.card(case[1],"or_16",Color("8da799"),"",case[2],-1.0,"idle" if case[2] else "ember")],"%d : Crabe avec %d or" % [side,case[0]])
	var ibex: Dictionary = Model.make_enemy(4,A.IBEX,0.0,side)
	check(Marks.status(m,ibex,[],0.0) == {"family":"attacker","cards":[Marks.card("Charge sous 50 % de vie","si_rapides_16",Color("8da799"),"",false,-1.0,"ready")],"tick":0.5},"%d : Bouquetin prêt, seuil à 50 %%" % side)
	ibex.charged = true;ibex.boost_start = m.elapsed-0.5;ibex.boost_until = m.elapsed+1.5;ibex.boost_rate = 0.7
	check(Marks.status(m,ibex,[],0.0) == {"family":"attacker","cards":[Marks.card("Charge · Vitesse +70 %","si_rapides_16",Color("8da799"),"",false,-1.0,"boost")]},"%d : charge en cours, sans seuil" % side)
	ibex.boost_start = m.elapsed+0.5
	check(Marks.status(m,ibex,[],0.0).cards[0].text == "Charge utilisée","%d : charge pas encore commencée à cet instant : utilisée" % side)
	ibex.boost_start = m.elapsed-2.0;ibex.boost_until = m.elapsed-0.1
	check(Marks.status(m,ibex,[],0.0).cards[0].text == "Charge utilisée","%d : échéance de la charge passée, avant son effacement : utilisée" % side)
	ibex.erase("boost_start");ibex.erase("boost_until");ibex.erase("boost_rate")
	check(Marks.status(m,ibex,[],0.0).cards == [Marks.card("Charge utilisée","si_rapides_16",Color("8da799"),"",true,-1.0,"idle")],"%d : charge utilisée, atténuée" % side)
	var scorpion: Dictionary = Model.make_enemy(5,A.SCORPION,0.0,side)
	check(not m.storm_enabled() and Marks.status(m,scorpion,[],0.0) == {"family":"","cards":[]},"%d : Scorpion sans Tempête de sable, ligne écrite" % side)
	var mole: Dictionary = Model.make_enemy(6,A.MOLE,0.0,side)
	mole.distance = 1.0
	check(Marks.status(m,mole,[],0.0).cards == [Marks.card("En surface","biome_mines_24",Color("8da799"),"",true,-1.0,"surface")],"%d : Taupe en surface" % side)
	mole.distance = A.BURROW_SURFACE+0.5
	check(m.enemy_underground(mole) and Marks.status(m,mole,[],0.0).cards == [Marks.card("Sous terre · À couvert","biome_mines_24",Color("8da799"),"",false,-1.0,"burrowed")],"%d : Taupe sous terre" % side)
	curse(s,mole)
	check(Marks.status(m,mole,[],0.0).cards[-1].text == "Maudite","%d : Taupe maudite" % side)
	m.curses.clear()
	# Priorités : champion, bouclier du Cor.
	m._make_champion(crab,["haste"])
	check(Marks.status(m,crab,[],0.0).family == "traits","%d : Crabe champion : ses traits" % side)
	golem.shield = 5.0
	var state: Dictionary = Marks.status(m,golem,[],0.5)
	check(state.family == "shield" and state.cards.map(func(entry: Dictionary) -> String: return entry.text) == ["Bouclier · 5","2 Braises à l’élimination",""] and state.cards[1].icon == "explosion_mort_24" and str(state.cards[2].icon).begins_with("portrait:"),"%d : bouclier du Cor sur le Golem : Braises et vignette dans leurs cadres (v0.329)" % side)
	ibex.erase("charged");ibex.shield = 5.0
	state = Marks.status(m,ibex,[],0.5)
	check(state.family == "shield" and state.cards[1].text == "Charge sous 50 % de vie" and state.tick == 0.5,"%d : bouclier du Cor sur le Bouquetin : seuil gardé" % side)
	var plain: Dictionary = Model.make_enemy(7,1,0.0,side)
	check(not Marks.status(m,plain,[],0.0).has("tick"),"%d : pas de seuil hors du Bouquetin" % side)
	note("données")
	s.free()

# ---------------------------------------------------------------- Golem de magma (28ae5a90)
func verify_golem(side: int) -> void:
	var s = mission(71,side)
	var m = s.model
	start(s,[{"type":A.GOLEM,"time":0.0}])
	m.advance(10.0)
	var golem: Dictionary = m.enemies[0]
	check_row(s,golem,[["2 Braises à l’élimination","explosion_mort_24","ember",false],["","portrait"]],"%d : Golem" % side)
	m._apply_curse(0,golem.id,1.0)
	check_row(s,golem,[["2 Braises à l’élimination","explosion_mort_24","ember",false],["","portrait"],["Maudit","malediction_16","curse",false]],"%d : Golem maudit" % side)
	m._apply_damage({golem.id:float(golem.hp)+1.0})
	check(m.enemies.size() == A.EMBERS and m.enemies.all(func(enemy: Dictionary) -> bool: return enemy.type == A.EMBER),"%d : éclatement en deux Braises" % side)
	m.advance(0.7)
	written(s,m.enemies[0],"%d : Braise" % side)
	note("Golem")
	s.free()

# ---------------------------------------------------------------- Crabe pilleur (dc8f7e35)
func verify_crab(side: int) -> void:
	var s = mission(171,side)
	var m = s.model
	start(s,[{"type":A.CRAB,"time":0.0},{"type":1,"time":0.5}])
	m.advance(6.0)
	var crab: Dictionary = m.enemies[0]
	for case in [[100,"−20 or si passage réussi",false],[7,"−7 or si passage réussi",false],[0,"Aucun or à voler",true]]:
		m.gold = case[0]
		check_row(s,crab,[[case[1],"or_16","idle" if case[2] else "ember",case[2]]],"%d : Crabe, %d or" % [side,case[0]])
	m.gold = 7
	curse(s,crab)
	check_row(s,crab,[["−7 or si passage réussi","or_16","ember",false],["Maudit","malediction_16","curse",false]],"%d : Crabe maudit" % side)
	m.curses.clear()
	written(s,m.enemies[1],"%d : fantassin témoin" % side)
	# Le vol réel suit la valeur annoncée.
	var length: float = m.enemy_route_length(crab)
	crab.delay = m.elapsed-(length-0.4)/float(crab.speed)
	m.enemies.assign([crab])
	m.advance(1.0)
	check(m.gold == 0 and m.affix_events.filter(func(item: Dictionary) -> bool: return item.kind == "theft" and item.amount == 7).size() == 1,"%d : le Crabe emporte les 7 or annoncés" % side)
	note("Crabe")
	s.free()

# ---------------------------------------------------------------- Bouquetin des crêtes (76a5b2d8)
func verify_ibex(side: int) -> void:
	var s = mission(31,side)
	var m = s.model
	start(s,[{"type":A.IBEX,"time":0.0},{"type":1,"time":1.5}])
	m.advance(4.0)
	var ibex: Dictionary = m.enemies[0]
	check_row(s,ibex,[["Charge sous 50 % de vie","si_rapides_16","ready",false]],"%d : Bouquetin prêt" % side)
	check(s.enemy_entry.visible == not m.routes.is_empty(),"%d : ligne de l'entrée selon la carte" % side)
	m._apply_damage({ibex.id:float(ibex.max_hp)*0.5})
	check(not ibex.get("charged",false),"%d : au seuil, pas encore de charge" % side)
	check_row(s,ibex,[["Charge sous 50 % de vie","si_rapides_16","ready",false]],"%d : Bouquetin au seuil" % side)
	m._apply_damage({ibex.id:1.0})
	check(ibex.charged and is_equal_approx(float(ibex.boost_rate),0.7),"%d : charge déclenchée sous le seuil" % side)
	m.advance(0.65)
	check_row(s,ibex,[["Charge · Vitesse +70 %","si_rapides_16","boost",false]],"%d : Bouquetin en charge" % side)
	written(s,m.enemies[1],"%d : fantassin témoin" % side)
	m.advance(2.0)
	check(not ibex.has("boost_until"),"%d : fin de la charge" % side)
	curse(s,ibex)
	check_row(s,ibex,[["Charge utilisée","si_rapides_16","idle",true],["Maudit","malediction_16","curse",false]],"%d : charge utilisée, maudit" % side)
	note("Bouquetin")
	s.free()

# ---------------------------------------------------------------- Scorpion des dunes (b07ccb1c)
func verify_scorpion(side: int) -> void:
	var s = mission(111,side)
	var m = s.model
	start(s,[{"type":A.SCORPION,"time":0.0},{"type":1,"time":6.0},{"type":A.SCORPION,"time":13.0}])
	m.advance(11.0)
	var first: Dictionary = m.enemies[0]
	check(m.storm_status().state == "warning","%d : alerte de tempête" % side)
	check_row(s,first,[["Vitesse normale","sandstorm","idle",true]],"%d : Scorpion pendant l'alerte" % side)
	m.advance(3.0)
	check(m.storm_status().state == "active" and first.boost_rate == 1.0,"%d : rafale" % side)
	check_row(s,first,[["Rafale · Vitesse ×2","sandstorm","boost",false]],"%d : Scorpion dans la rafale" % side)
	var late: Dictionary = m.enemies[2]
	curse(s,late)
	check_row(s,late,[["Rafale · Vitesse ×2","sandstorm","boost",false],["Maudit","malediction_16","curse",false]],"%d : Scorpion arrivé pendant la rafale, maudit" % side)
	m.curses.clear()
	written(s,m.enemies[1],"%d : fantassin témoin" % side)
	m.advance(4.0)
	check(not m.storm_active_now() and not first.has("boost_until"),"%d : après la rafale" % side)
	check_row(s,first,[["Vitesse normale","sandstorm","idle",true]],"%d : Scorpion après la rafale" % side)
	s.free()
	s = mission(111,side,false)
	m = s.model
	start(s,[{"type":A.SCORPION,"time":0.0}])
	m.advance(11.0)
	check(not m.storm_enabled(),"%d : sans tempête" % side)
	written(s,m.enemies[0],"%d : Scorpion sans tempête" % side)
	note("Scorpion")
	s.free()

# ---------------------------------------------------------------- Taupe des galeries (56681708)
func verify_mole(side: int) -> void:
	var s = mission(131,side,false)
	var m = s.model
	m.phase = "combat"
	m.wave = 4
	var mole: Dictionary = Model.make_enemy(40,A.MOLE,0.0,side,m.enemy_hp_percent)
	if not m.routes.is_empty(): mole.route_id = m.routes[0].id
	mole.hp *= 0.73
	m.enemies.assign([mole])
	var length: float = m.enemy_route_length(mole)
	var boundary: float = A.BURROW_CYCLE+A.BURROW_SURFACE
	for state in [["surface",boundary-0.35,false],["bord",boundary,false],["sous terre",boundary+0.65,true],["remontée",2.0*A.BURROW_CYCLE,false],["dernière case",length-0.25,false]]:
		mole.distance = state[1]
		m.elapsed = mole.distance/float(mole.speed)
		check(m.enemy_underground(mole) == state[2],"%d : Taupe %s" % [side,state[0]])
		check_row(s,mole,[["Sous terre · À couvert","biome_mines_24","burrowed",false] if state[2] else ["En surface","biome_mines_24","surface",true]],"%d : Taupe, %s" % [side,state[0]])
	mole.distance = boundary+0.65
	m.elapsed = mole.distance/float(mole.speed)
	curse(s,mole)
	check_row(s,mole,[["Sous terre · À couvert","biome_mines_24","burrowed",false],["Maudite","malediction_16","curse",false]],"%d : Taupe enfouie, maudite" % side)
	note("Taupe")
	s.free()

# ---------------------------------------------------------------- effets, passage d'un ennemi à l'autre
func verify_combined(side: int) -> void:
	var s = mission(31,side)
	var m = s.model
	start(s,[{"type":A.IBEX,"time":0.0},{"type":1,"time":1.5}])
	m.advance(4.0)
	var ibex: Dictionary = m.enemies[0]
	var plain: Dictionary = m.enemies[1]
	ibex.marked_until = m.elapsed+3.2
	check_row(s,ibex,[["Charge sous 50 % de vie","si_rapides_16","ready",false]],"%d : Bouquetin marqué" % side)
	var effects: Array = s.inspection_sheet.cards.filter(func(card: Panel) -> bool: return labels_of(card).size() == 2)
	check(effects.size() == 1 and effects[0].position == Vector2(0,26) and labels_of(effects[0])[1].text == "4 s","%d : marque un pas de 26 px sous le cadre" % side)
	check(s.enemy_inspector.size.y == s.inspection_sheet.position.y+26.0+29.0,"%d : fiche agrandie pour l'effet (%s)" % [side,s.enemy_inspector.size.y])
	var first: Panel = s.inspection_sheet.cards[0]
	var tick: ColorRect = ticks_of(s)[0]
	s._update_interface()
	check(is_instance_valid(first) and s.inspection_sheet.cards[0] == first and is_instance_valid(tick),"%d : cadres et seuil gardés tant que rien ne change" % side)
	written(s,plain,"%d : ennemi ordinaire ensuite" % side)
	check(not is_instance_valid(tick),"%d : seuil retiré" % side)
	check(hover(s,ibex) and ticks_of(s).size() == 2,"%d : retour au Bouquetin, seuil remis" % side)
	m._apply_damage({ibex.id:float(ibex.hp)*0.6})
	s._update_interface()
	check(ibex.charged and ticks_of(s).is_empty() and s.inspection_sheet.cards[0].get_children().filter(func(item: Node) -> bool: return item is Label)[0].text == "Charge · Vitesse +70 %","%d : seuil retiré dès la charge" % side)
	note("ensemble")
	s.free()
