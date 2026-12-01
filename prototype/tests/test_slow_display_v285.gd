extends SceneTree
## Repère de ralentissement affiché à l'arrivée du projectile (v0.285) : Mage de givre, Chaman des marais et Paladin. Affichage seulement : le modèle ralentit dès le tir.
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
## type : délai entre le tir et l'arrivée visible.
const ARRIVALS: Dictionary = {30:0.48,33:0.52}
var checks: int = 0
var failures: int = 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func _initialize() -> void:
	verify_rule()
	for type in ARRIVALS: verify_game(type)
	verify_no_other()
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func shot_of(type: int, time: float, target: int = 5) -> Dictionary:
	return {"time":time,"slot":2,"type":type,"target_id":target,"from":Vector2(3,2),"to":Vector2(6,3),"secondary":[],"radius":0.0}

func verify_rule() -> void:
	var m := Model.new(true);var view := View.new();view.model = m
	check(View.SLOW_DISPLAY_TYPES == [View.FROST_TYPE,View.WISP_TYPE,View.PALADIN_TYPE] and View.FROST_TYPE == 30 and View.WISP_TYPE == 33,"Trois unités entravantes, et elles seules")
	for type in View.SLOW_DISPLAY_TYPES:
		var shot: Dictionary = shot_of(type,5.0)
		var arrival: float = View.launch_delay(shot)+View.flight_time(shot)
		if ARRIVALS.has(type): check(is_equal_approx(arrival,ARRIVALS[type]),"Type %d : arrivée à %s s" % [type,ARRIVALS[type]])
		check(arrival > 0.0 and arrival < View.LONGEST_LANDING,"Type %d : arrivée couverte par la fenêtre d'affichage" % type)
		var enemy := {"id":5,"slow_start":5.0,"slow_until":8.0}
		m.shots.assign([shot])
		for age in [0.0,arrival*0.5,arrival-0.01]:
			m.elapsed = 5.0+age;check(view.slow_display_pending(enemy),"Type %d, %.2f s : repère en attente" % [type,age])
		for age in [arrival+0.001,1.0,1.5,2.9]:
			m.elapsed = 5.0+age;check(not view.slow_display_pending(enemy),"Type %d, %.2f s : repère affiché" % [type,age])
		# Tir suivant sur une cible déjà ralentie : aucun clignotement.
		m.shots.assign([shot,shot_of(type,6.6)])
		for age in [1.6,1.8,2.2]: m.elapsed = 5.0+age;check(not view.slow_display_pending(enemy),"Type %d : le tir suivant ne cache pas le repère" % type)
		# Deux tirs rapprochés : la première arrivée affiche le repère.
		m.shots.assign([shot,shot_of(type,5.1)])
		m.elapsed = 5.0+arrival+0.001;check(not view.slow_display_pending(enemy),"Type %d : première arrivée" % type)
		# Le ralentissement ne vient pas de ce tir : piège posé plus tôt, autre cible, autre unité.
		m.shots.assign([shot]);m.elapsed = 5.1
		check(not view.slow_display_pending({"id":5,"slow_start":4.2,"slow_until":8.0}),"Type %d : ralentissement antérieur au tir, déjà affiché" % type)
		check(not view.slow_display_pending({"id":6,"slow_start":5.0,"slow_until":8.0}),"Type %d : autre ennemi" % type)
		check(not view.slow_display_pending({"id":5}),"Type %d : ennemi qui n'est plus ralenti" % type)
		m.shots.assign([shot_of(0,5.0)]);check(not view.slow_display_pending(enemy),"Piège déclenché par une autre unité : affiché aussitôt")
		m.shots.clear();check(not view.slow_display_pending(enemy),"Ralentissement à l'entrée de la carte : affiché aussitôt")
	view.free()

## Vraie partie : l'ennemi est ralenti dès le tir, et le repère apparaît à l'arrivée du projectile, une seule fois par ralentissement.
func verify_game(type: int) -> void:
	var faction: int = int(Shop.for_type(type).faction)
	var m := Model.new(true);check(m.configure_auxiliary(type),"Type %d ouvert" % type);m.select_faction(faction);m.gold = 5000;m.max_hp = 100000;m.fortress_hp = 100000
	check(m.buy(1,type) and m.buy(3,type),"Type %d acheté deux fois" % type)
	var view := View.new();view.model = m
	m.start()
	var waits: int = 0;var shown_before: int = 0;var flicker: int = 0;var visible: Dictionary = {}
	for step in range(3000):
		m.advance(0.01)
		if not m.active: break
		for enemy in m.enemies:
			if not Model.enemy_is_slowed(enemy): visible.erase(int(enemy.id));continue
			var pending: bool = view.slow_display_pending(enemy)
			var age: float = m.elapsed-float(enemy.slow_start)
			if pending:
				waits += 1
				if age > ARRIVALS[type]+0.011: shown_before += 1
				if visible.has(int(enemy.id)): flicker += 1
			else: visible[int(enemy.id)] = true
			if age < ARRIVALS[type]-0.011 and not pending: shown_before += 1
	check(waits > 0,"Type %d : attentes observées (%d)" % [type,waits])
	check(shown_before == 0,"Type %d : jamais affiché avant l'arrivée, jamais en retard (%d écarts)" % [type,shown_before])
	check(flicker == 0,"Type %d : jamais caché une fois affiché (%d)" % [type,flicker])
	view.free()

## Aucune autre unité ne ralentit sa cible.
func verify_no_other() -> void:
	for type in range(Model.ROSTER.size()):
		check((float(Model.ROSTER[type].get("slow_seconds",0.0)) > 0.0) == (type in View.SLOW_DISPLAY_TYPES),"%s : entravante connue de l'affichage" % Model.ROSTER[type].name)
