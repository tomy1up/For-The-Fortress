extends SceneTree
## Maillon sur les cases libres où recruter un partenaire de proximité (v0.290, maquette 62a48555 de Codex, intégration demandée par le porteur). Affichage seulement : le modèle n'est
## jamais modifié, et chaque case marquée crée vraiment une synergie.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
var checks: int = 0
var failures: int = 0
var mission: int = 1

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func _process(_delta: float) -> bool:
	if mission <= 200:
		for number in range(mission,mini(mission+10,201)): verify_map(number)
		mission += 10
		return false
	verify_states()
	verify_units()
	for faction in range(2): verify_screen(faction)
	verify_source()
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)
	return true

func fresh(number: int, faction: int) -> RefCounted:
	var m := Model.new(true,Model.Maps.for_id(str(Catalogue.definition(number).map_id)))
	m.select_faction(faction);m.gold = 90000
	return m

## Sur chaque carte et pour chaque emplacement : les cases marquées sont exactement celles où recruter une famille attendue crée la synergie.
func verify_map(number: int) -> void:
	var faction: int = number%2
	for slot in range(Model.Maps.for_id(str(Catalogue.definition(number).map_id)).slots.size()):
		var m: RefCounted = fresh(number,faction)
		var type: int = faction*3+slot%3
		m.buy(slot,type)
		var before: String = "%d %s %s" % [m.gold,m.defenders,m.rng.state]
		var missing: Dictionary = View.missing_proximity(m,slot)
		check(before == "%d %s %s" % [m.gold,m.defenders,m.rng.state],"Mission %d, E%d : le modèle n'est pas touché" % [number,slot+1])
		var wanted: Array[int] = []
		for other in range(m.slots.size()): if other != slot and m.slots[slot].distance_squared_to(m.slots[other]) <= 25.0: wanted.append(other)
		var others: Array[int] = []
		for family in range(faction*3,faction*3+3): if family != type: others.append(family)
		if wanted.is_empty():
			check(missing.is_empty(),"Mission %d, E%d : aucune case assez proche" % [number,slot+1])
			continue
		var families: Array = missing.families.duplicate();families.sort()
		check(missing.slots == wanted and families == others,"Mission %d, E%d : cases et familles attendues" % [number,slot+1])
		for other in range(m.slots.size()):
			if other == slot: continue
			var partner: int = others[other%2]
			m.buy(other,partner)
			var active: bool = Model.Campaign.PROXIMITY.any(func(rule): return other in m.synergy_partners(slot,rule))
			check(active == (other in wanted),"Mission %d, E%d : recruter en E%d %s la synergie" % [number,slot+1,other+1,"crée" if other in wanted else "ne crée pas"])
			m.sell(other)

## Ce que le maillon suit : familles restantes, cases libres, achats ouverts, aperçus.
func verify_states() -> void:
	for faction in range(2):
		var m: RefCounted = fresh(1,faction)
		check(View.missing_proximity(m,-1).is_empty() and View.missing_proximity(m,0).is_empty() and View.missing_proximity(null,0).is_empty(),"Rien sans sélection, sans défenseur ou sans partie")
		m.buy(0,faction*3)
		var all: Array = View.missing_proximity(m,0).slots
		check(all.size() >= 2,"Deux cases ou plus autour de E1")
		m.buy(all[0],faction*3+1)
		var left: Dictionary = View.missing_proximity(m,0)
		check(left.families == [faction*3+2] and all[0] not in left.slots,"La famille servie et la case prise disparaissent")
		for other in range(1,all.size()): m.buy(all[other],faction*3+1 if other == 1 else faction*3)
		check(View.missing_proximity(m,0).is_empty() if all.size() <= 3 else true,"Plus de case libre assez proche : plus de maillon")
		m = fresh(1,faction);m.buy(0,faction*3)
		m.synergies_enabled = false;check(View.missing_proximity(m,0).is_empty(),"Synergies désactivées : aucun maillon");m.synergies_enabled = true
		m.max_hp = 9000;m.fortress_hp = 9000
		var view := View.new();view.model = m;view.selected = 0
		check(view.open_synergy_slots() == View.missing_proximity(m,0).slots,"Cases marquées en préparation")
		view.selected = 3;check(view.open_synergy_slots().is_empty(),"Case vide sélectionnée : aucun maillon");view.selected = 0
		for state in ["purchase_preview","upgrade_preview","preview_synergy_unit"]:
			view.set(state,{"range":3.0,"type":faction*3});check(view.open_synergy_slots().is_empty(),"Aucun maillon pendant un aperçu (%s)" % state);view.set(state,{})
		m.start();m.advance(1.0)
		check(m.active and view.open_synergy_slots().is_empty(),"Aucun maillon pendant le combat")
		m.advance(10000.0)
		check(m.phase == "finished" and not view.open_synergy_slots().is_empty(),"Les cases reviennent entre les vagues")
		view.free()

## Unités de boutique et de héros : la famille de combat décide.
func verify_units() -> void:
	for type in range(6,Model.ROSTER.size()):
		var family: int = Model.family(type)
		if family < 0: continue
		var m: RefCounted = fresh(1,0 if family < 3 else 1)
		m.defenders[0] = {"type":type,"level":1,"branch":-1,"instance_id":1,"paid":0,"ready_at":0.0,"attacks":0}
		var missing: Dictionary = View.missing_proximity(m,0)
		var first: int = 0 if family < 3 else 3
		var wanted: Array = [first,first+1,first+2].filter(func(f): return f != family)
		var found: Array = missing.get("families",[]).duplicate();found.sort()
		check(found == wanted,"%s : familles attendues %s" % [Model.ROSTER[type].name,wanted])

## Ligne courte et infobulles : partenaire nommé, règle de distance, plus aucun numéro d'emplacement.
func verify_screen(faction: int) -> void:
	var scene = Main.new();root.add_child(scene);scene.set_process(false);scene._choose_faction(faction);scene.model.gold = 5000
	var number := RegEx.create_from_string("\\bE[1-6]\\b")
	scene.selected = 0;scene.map_view.selected = 0;scene._buy(0)
	scene.hovered_purchase = -1;scene._update_interface()
	var names: Array = View.missing_proximity(scene.model,0).families.map(func(f): return Model.ROSTER[f].name)
	check(names.size() == 2 and scene.hint_label.text == "Partenaire à recruter · "+" ou ".join(names),"Deux partenaires possibles (%s)" % scene.hint_label.text)
	check(not scene.map_view.open_synergy_slots().is_empty(),"Les cases sont marquées sur le plateau")
	check(scene.hint_label.tooltip_text.contains("Partenaire à 5 cases au plus.") and number.search(scene.hint_label.tooltip_text) == null,"Infobulle : règle de distance, aucun numéro")
	var place: int = scene.map_view.open_synergy_slots()[0]
	scene.model.buy(place,faction*3+1);scene._update_interface()
	check(scene.synergy_row != null and scene.hint_label.text.is_empty() and scene.synergy_row.get_child(-1) is Label and scene.synergy_row.get_child(-1).text == "Partenaire à recruter · "+str(Model.ROSTER[faction*3+2].name),"Le partenaire restant, après le portrait du partenaire actif (v0.321)")
	check(scene.hint_label.tooltip_text.contains("Active avec") and number.search(scene.hint_label.tooltip_text) == null,"Infobulle : synergie active sans numéro")
	var places: Array = scene.map_view.open_synergy_slots()
	if not places.is_empty():
		scene.model.buy(places[0],faction*3+2);scene._update_interface()
		check(scene.synergy_row != null and scene.synergy_row.get_child_count() == 3 and scene.synergy_row.get_child(-1) is Panel,"Tout est formé : un portrait par partenaire, plus rien à recruter (v0.321)")
	var free_slot: int = -1
	for slot in range(6): if scene.model.defenders[slot].is_empty(): free_slot = slot
	check(number.search(scene._preview_synergy_tooltip(free_slot,{"type":faction*3+1,"level":1,"branch":-1})) == null,"Infobulle d'aperçu : aucun numéro")
	scene._start();scene.selected = 0;scene.map_view.selected = 0;scene._update_interface()
	check(scene.map_view.open_synergy_slots().is_empty() and not scene.hint_label.text.begins_with("Partenaire à recruter"),"En combat : ni maillon ni invitation à recruter")
	scene.free()

func verify_source() -> void:
	var source: String = FileAccess.get_file_as_string("res://scripts/valley_view.gd")
	var start: int = source.find("func _draw() -> void:")
	var body: String = source.substr(start,source.find("\nfunc ",start+10)-start)
	var mark: int = body.find("if index in open_slots: _draw_open_synergy_slot(center,diamond,link_spots.get(index,center))")
	check(mark > body.find("draw_colored_polygon(diamond, SLOT_FILL)") and mark < body.find("for item in _stage: item.draw.call()"),"Maillon posé sur la case, sous les volumes")
	check(View.OPEN_SLOT_COLOR == Color("8bd5e6"),"Couleur de la maquette")
