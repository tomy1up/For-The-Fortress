extends SceneTree
## Statuts cumulés dans la fiche d'inspection (v0.329), maquette de Codex a2018d08 acceptée pour le prototype par le porteur le 11 décembre 2026.
## Ordre : bouclier et traits, protection de la Gardienne, capacité propre, malédiction ; puis les effets temporaires sur leur rangée.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Marks = preload("res://scripts/inspection_marks.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const A = Model.Attackers
const LIMIT := 286.0 # 310 px de fiche, 14 px à gauche et 10 px à droite
var checks: int = 0
var failures: int = 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures += 1;push_error("ÉCHEC : "+message)

func _initialize() -> void: run.call_deferred()
func run() -> void:
	root.size = Vector2i(1280,800)
	for side in range(2):
		verify_alarm(side)
		verify_marsh(side)
		verify_single(side)
		verify_every_mix(side)
	print("COMBINED_INSPECTION_V329_TESTS checks=%d failures=%d" % [checks,failures])
	quit(1 if failures > 0 else 0)

func scene(side: int, map_id: String, affix: Variant = null) -> Node:
	var m := Model.new(true,Model.Maps.for_id(map_id))
	if affix != null: check(m.configure_combat_affix(affix),"Affixe de combat")
	var s = Main.new();root.add_child(s);s.set_process(false)
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	m.phase = "combat";m.wave = 8
	return s

func foe(s: Node, id: int, type: int, distance: float, traits: Array = []) -> Dictionary:
	var enemy: Dictionary = Model.make_enemy(id,type,0.0,s.model.faction,100)
	enemy.distance = distance
	if not s.model.routes.is_empty(): enemy.route_id = s.model.routes[0].id
	if not traits.is_empty(): s.model._make_champion(enemy,traits)
	return enemy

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

func label_of(card: Panel) -> String:
	for item in card.get_children():
		if item is Label: return item.text
	return ""

func fill_of(card: Panel) -> Color: return card.get_theme_stylebox("panel").bg_color

func picture_of(card: Panel) -> TextureRect:
	for item in card.get_children():
		if item is TextureRect: return item
	return null

## Fiche survolée : `rows` donne les libellés rangée par rangée ; le dernier rang peut être celui des effets. La partie ne change pas.
func check_sheet(s: Node, enemy: Dictionary, rows: Array, key: String) -> void:
	var m = s.model
	var before: String = var_to_str([m.enemies,m.curses,m.elapsed,m.fortress_hp,m.gold])
	check(hover(s,enemy),key+" : survolé")
	check(var_to_str([m.enemies,m.curses,m.elapsed,m.fortress_hp,m.gold]) == before,key+" : la fiche ne change pas la partie")
	var cards: Array = s.inspection_sheet.cards
	var flat: Array = [];for row in rows: flat.append_array(row)
	check(cards.map(label_of) == flat,"%s : %s" % [key,cards.map(label_of)])
	if cards.size() != flat.size(): return
	var index: int = 0
	for line in range(rows.size()):
		var x: float = 0.0
		for text in rows[line]:
			var card: Panel = cards[index]
			check(card.position == Vector2(x,28.0*line+(24.0-card.size.y)*0.5) or (text in ["Ralenti","Marqué"] and card.position == Vector2(x,28.0*line)),"%s : « %s » en %s" % [key,text,card.position])
			check(card.position.x+card.size.x <= LIMIT,"%s : « %s » à 10 px du bord" % [key,text])
			x += card.size.x+5.0;index += 1
	check(s.enemy_inspector.size.y == s.inspection_sheet.position.y+28.0*(rows.size()-1)+30.0,"%s : hauteur %s" % [key,s.enemy_inspector.size.y])
	check(s.enemy_inspector.get_global_rect().end.y <= 800.0,key+" : fiche dans l'écran")
	check(not s.enemy_status.visible,key+" : ligne écrite masquée")

# Cor d'alarme sur le Golem et le Bouquetin
func verify_alarm(side: int) -> void:
	var s = scene(side,str(Catalogue.runtime(Catalogue.id_for(71,0)).map_id),Catalogue.ALARM_AFFIX)
	var m = s.model
	var golem := foe(s,40,A.GOLEM,6.5)
	m.enemies.assign([golem])
	m.elapsed = float(m.combat_affix.interval);m._biome_affix_pulses()
	golem.slow_until = m.elapsed+2.0
	var shield: String = "Bouclier · "+Marks.number(golem.shield)
	check_sheet(s,golem,[[shield],["2 Braises à l’élimination",""],["Ralenti"]],"%d : Golem sous le Cor" % side)
	var cards: Array = s.inspection_sheet.cards
	check(fill_of(cards[0]) == Color("192e32") and fill_of(cards[1]) == Color("362b1e") and picture_of(cards[1]).texture == Portraits.icon("explosion_mort_24") and picture_of(cards[2]).texture == Portraits.enemy(A.EMBER,side),"%d : bouclier, Braises et vignette gardent leurs dessins" % side)
	s.free()
	s = scene(side,str(Catalogue.runtime(Catalogue.id_for(31,0)).map_id),Catalogue.ALARM_AFFIX);m = s.model
	var ibex := foe(s,41,A.IBEX,6.5)
	m.enemies.assign([ibex])
	m.elapsed = float(m.combat_affix.interval);m._biome_affix_pulses()
	shield = "Bouclier · "+Marks.number(ibex.shield)
	hover(s,ibex)
	var one_row: bool = s.inspection_sheet.cards[0].size.x+5.0+s.inspection_sheet.cards[1].size.x <= LIMIT
	check_sheet(s,ibex,[[shield,"Charge sous 50 % de vie"]] if one_row else [[shield],["Charge sous 50 % de vie"]],"%d : Bouquetin sous le Cor" % side)
	check(s.inspection_sheet.ticks.size() == 2 and fill_of(s.inspection_sheet.cards[1]) == Color("222d26"),"%d : seuil sur la jauge et cadre de la charge" % side)
	s.free()

# Gardienne avec Gueule-de-Vase, puis avec un champion
func verify_marsh(side: int) -> void:
	var s = scene(side,"marsh_stagnant");var m = s.model
	var drowned := foe(s,42,Model.Drowned.TYPE,float(m.map_definition.flooded[0].from)+1.5)
	drowned.hp *= 0.7
	var guard := foe(s,43,Model.Banks.GUARD_TYPE,drowned.distance-1.6)
	m.enemies.assign([guard,drowned])
	check_sheet(s,drowned,[["25 % des dégâts redirigés"],["Régénère · 5 % des PV max./s"]],"%d : Gueule-de-Vase protégée" % side)
	check(fill_of(s.inspection_sheet.cards[0]) == Color("182e2d") and fill_of(s.inspection_sheet.cards[1]) == Color("18362a"),"%d : protection et soin gardent leurs teintes" % side)
	var champion := foe(s,44,1,drowned.distance,["shield","revenant"])
	m.enemies.assign([guard,champion]);m.curses.assign([{"enemy_id":champion.id,"source_id":0,"damage":4.8}])
	champion.marked_until = m.elapsed+3.0
	check_sheet(s,champion,[["Bouclier · "+Marks.number(champion.shield),"Relève · 40 % PV"],["25 % des dégâts redirigés","Maudit"],["Marqué"]],"%d : champion protégé et maudit" % side)
	var cards: Array = s.inspection_sheet.cards
	check(cards[0].tooltip_text == Model.Champions.describe(["shield"]) and cards[2].tooltip_text == Marks.GUARD_TIPS.redirected and cards[3].tooltip_text == "Malédiction active." and fill_of(cards[3]) == Color("28273a"),"%d : infobulles de chaque famille" % side)
	# Lien rompu : la fiche revient à la seule famille du champion, au pas de sa maquette.
	guard.hp = 0.0;hover(s,champion)
	check(s.inspection_sheet.cards.map(label_of) == ["Bouclier · "+Marks.number(champion.shield),"Relève · 40 % PV","Maudit","Marqué"],"%d : lien rompu" % side)
	s.free()

# Une seule famille : fiches d'avant, sans groupes
func verify_single(side: int) -> void:
	var s = scene(side,"marsh_stagnant");var m = s.model
	var plain := foe(s,1,1,6.0);plain.shield = 4.0
	for case in [[plain,[],2],[foe(s,2,1,6.0,["regen","haste"]),[],2],[foe(s,3,Model.Banks.GUARD_TYPE,6.0),[{}],2],[foe(s,4,A.GOLEM,6.0),[],2],[foe(s,5,Model.Revenant.TYPE,6.0),[],1],[foe(s,6,Model.Drowned.TYPE,0.5),[],1]]:
		for cursed in [false,true]:
			m.curses.assign([{"enemy_id":case[0].id,"source_id":0,"damage":1.0}] if cursed else [])
			var state: Dictionary = Marks.status(m,case[0],case[1],0.5)
			check(not state.has("groups") and state.cards.size() == case[2]+int(cursed),"%d : une seule famille pour %d : %s" % [side,case[0].type,state])
	s.free()

## Toutes les combinaisons de type, bouclier, traits, protection et malédiction, avec les quatre effets : ordre, cadres complets, rien hors de la fiche ni de l'écran.
func verify_every_mix(side: int) -> void:
	var s = scene(side,str(Catalogue.runtime(Catalogue.id_for(111,0)).map_id),Catalogue.runtime(Catalogue.id_for(111,0)).combat_affix);var m = s.model
	check(m.storm_enabled(),"Tempête de sable : le Scorpion a sa capacité")
	var mixed: int = 0;var lowest: float = 0.0
	var sheet := Marks.Sheet.new();s.enemy_inspector.add_child(sheet);sheet.position = Vector2(14,182)
	for type in [1,Model.Banks.GUARD_TYPE,Model.Drowned.TYPE,Model.Revenant.TYPE,A.GOLEM,A.CRAB,A.IBEX,A.SCORPION,A.MOLE]:
		for traits in [[],["regen","galvanizing"],["shield","revenant"],["shield","galvanizing"]]:
			if not traits.is_empty() and type not in Model.Champions.ELIGIBLE_TYPES: continue
			for shielded in [false,true]:
				for links in [[],[{}]]:
					for cursed in [false,true]:
						var enemy := foe(s,9,type,6.0,traits)
						if shielded: enemy.shield = 1234.56
						m.curses.assign([{"enemy_id":9,"source_id":0,"damage":1.0}] if cursed else [])
						var state: Dictionary = Marks.status(m,enemy,links,0.5)
						var key: String = "%d : type %d, %s, %s, %s, %s" % [side,type,traits,shielded,links.size(),cursed]
						var own: Array = Marks.drowned_cards(m,enemy)+Marks.attacker_cards(m,enemy)
						var expected: Array = Marks.guard_cards(enemy,links)+own
						for entry in expected: check(state.cards.has(entry),"%s : « %s » gardé" % [key,entry.text])
						check(state.cards.filter(func(entry): return entry.icon == "curse").size() == int(cursed and not state.family.is_empty()),key+" : malédiction une fois")
						var ranks: Array = state.cards.map(func(entry): return 4 if entry.icon == "curse" else 1 if entry in Marks.guard_cards(enemy,links) else 2 if entry in own else 0)
						var sorted: Array = ranks.duplicate();sorted.sort()
						check(ranks == sorted,"%s : ordre %s" % [key,ranks])
						if state.has("groups"):
							mixed += 1
							var total: int = 0;for group in state.groups: total += int(group[1])
							check(total == state.cards.size() and state.groups.size() >= 2 and not state.cards.any(func(entry): return entry.text == Marks.origin(m,enemy)),key+" : groupes complets, sans la ligne d'origine")
						var effects: Array = ["slow","mark","loot","volatile"].map(func(name): return {"key":name,"seconds":9})
						var height: float = sheet.refresh(state,effects,212.0,310.0)
						lowest = maxf(lowest,height)
						check(sheet.cards.size() == state.cards.size()+4 and sheet.cards.all(func(card): return card.position.x+card.size.x <= LIMIT and 182.0+card.position.y+card.size.y < height),key+" : tout tient dans la fiche")
						for a in range(sheet.cards.size()):
							for b in range(a+1,sheet.cards.size()):
								if sheet.cards[a].get_rect().intersects(sheet.cards[b].get_rect()): check(false,"%s : cadres %d et %d superposés" % [key,a,b])
	check(mixed > 20 and 96.0+lowest <= 800.0,"%d : %d combinaisons, fiche la plus haute %s px" % [side,mixed,lowest])
	# Un groupe reste entier : si son premier cadre tient encore mais pas le second, les deux passent à la rangée suivante.
	var lead: Dictionary = Marks.card("Un libellé assez long","guard",Color.WHITE);var tail: Dictionary = Marks.card("Suite","guard",Color.WHITE)
	sheet.refresh({"family":"guard","cards":[lead,tail,lead],"groups":[["guard",1],["guard",2]]},[],190.0,310.0)
	var widths: Array = sheet.cards.map(func(card): return card.size.x)
	check(widths[0]+5.0+widths[1] <= LIMIT and widths[0]+widths[1]+widths[2]+10.0 > LIMIT,"%d : situation du groupe à cheval (%s)" % [side,widths])
	check(sheet.cards[1].position == Vector2(0,29) and sheet.cards[2].position == Vector2(widths[1]+5.0,29),"%d : groupe entier sur la rangée suivante" % side)
	# Un groupe plus large que la fiche se replie cadre par cadre, sans déborder.
	var wide: Array = [];for n in range(4): wide.append(Marks.card("Un libellé assez long","guard",Color.WHITE))
	sheet.refresh({"family":"guard","cards":wide+[Marks.card("Suite","curse",Color.WHITE)],"groups":[["guard",4],["guard",1]]},[],190.0,310.0)
	check(sheet.cards.all(func(card): return card.position.x+card.size.x <= LIMIT) and sheet.cards[2].position.y > sheet.cards[0].position.y,"%d : groupe trop large replié" % side)
	s.free()
