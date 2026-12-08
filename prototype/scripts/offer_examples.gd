extends RefCounted
## Exemples calculés par le jeu dans le détail des offres (v0.316) : quatre maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026.
## - Seuils de PV (b381e1a6) : Premier sang (R-31) et Coup de grâce (R-32), un ennemi d'exemple de part et d'autre de la condition.
## - Perce-armures (53a1c48c, H-10) : protections ignorées et dégâts contre les lourds, pour un tir direct de 20 dégâts de base.
## - Champions et boss (be94bd1c) : Chasseur de champions (H-01) et Prime des champions (H-02) sur un champion mutant et le boss.
## - Exécution (a365a5fd, R-45) : un coup de 1 PV sur quatre cibles à 100 PV maximum.
## Les valeurs viennent du moteur : `_victim_bonus` pour les seuils ; pour les autres, les tirs et les coups sont joués sur un modèle d'essai de même faction
## et de mêmes règles (`damage_for`, `_apply_damage`), sans rien changer à la partie en cours. Habillage de prototype à confirmer.
const Model = preload("res://scripts/valley_model.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Parts = preload("res://scripts/mission_marks.gd")

const THRESHOLDS := "thresholds"
const PIERCE := "pierce"
const HUNTER := "hunter"
const BOUNTY := "bounty"
const EXECUTE := "execute"
const CODES: Array[int] = [Model.B_FIRST,Model.B_FINISH,Model.H_PIERCE,Model.H_HUNTER,Model.H_CHAMPION_GOLD,Model.B_EXECUTE]
const ALONE: Array[String] = [THRESHOLDS,PIERCE,HUNTER,BOUNTY,EXECUTE]
const TITLES: Dictionary = {
	THRESHOLDS:"Exemples pour un ennemi à 100 PV maximum",
	PIERCE:"Exemples pour un tir direct de 20 dégâts de base",
	HUNTER:"Exemples pour un tir de 20 dégâts de base",
	BOUNTY:"Exemples de butin à l’élimination",
	EXECUTE:"Exemples pour un coup de 1 PV sur des cibles à 100 PV maximum"}

const LABEL_INK := Color("e0dbbf")
const GAIN_INK := Color("d8e8cc")
const SAME_INK := Color("b1c5b9")
const NOTE_INK := Color("afc2b9")
const FILL := "1d3028"
const EDGE := "4b6154"
const EDGE_THRESHOLD := "809770" # cadre de l'état qui donne le bonus (seuils)
const EDGE_ACTIVE := "738e68" # cadre d'un exemple où le bonus agit (champions, exécution)
const EXAMPLE_MAX := 100.0 # PV maximum des ennemis d'exemple (seuils, exécution)
const SHOT := 20.0 # dégâts de base du tir d'exemple (Perce-armures, champions)
const SHIELD := 20.0 # bouclier de l'exemple de Perce-armures
const HIT := 1.0 # coup de l'exemple d'Exécution
const FOOT_SOLDIER := 1 # fantassin (Alliance) ou guerrier (Horde) : ennemi ordinaire des exemples
const HEAVY := 3 # ennemi lourd de l'exemple de Perce-armures
const BOSS := 7

# Seuils de PV (b381e1a6)
const THRESHOLD_HEIGHT := 142.0
const THRESHOLD_TILE := Vector2(414,125)
const THRESHOLD_STEP := 434.0
const THRESHOLD_ICON := Rect2(13,10,24,24)
const THRESHOLD_CONDITION := Rect2(45,11,252,22)
const THRESHOLD_VALUE := Rect2(296,11,103,22)
const THRESHOLD_TRACK := Rect2(15,49,384,9)
const THRESHOLD_TRACK_COLORS: Array[String] = ["43524a","a4bf81"]
const THRESHOLD_DAMAGE := Rect2(13,77,24,24)
const THRESHOLD_IDLE_ALPHA := 0.63
const THRESHOLD_READOUT := Rect2(45,80,352,24)
const THRESHOLD_CASES: Dictionary = {Model.B_FIRST:[[100.0,"PV au maximum"],[99.0,"PV entamés"]],Model.B_FINISH:[[50.0,"À la moitié des PV"],[49.0,"Sous la moitié des PV"]]}

# Perce-armures (53a1c48c)
const PIERCE_HEIGHT := 182.0
const PIERCE_TILE := Vector2(482,170)
const PIERCE_RIGHT := 500.0
const PIERCE_ICON := Rect2(13,11,24,24)
const PIERCE_BADGE := Rect2(27,24,16,16)
const PIERCE_HEADING := Rect2(51,11,390,24)
const PIERCE_ROW_NAME := Vector2(16,260)
const PIERCE_ROW_VALUE := Vector2(277,185)
const PIERCE_ROWS: Array[float] = [57.0,97.0,106.0] # bouclier, Blindé (à gauche) ; lourd (à droite)
const PIERCE_KEPT := Rect2(16,138,440,23)
const PIERCE_GAIN := Rect2(16,57,430,30)

# Champions et boss (be94bd1c)
const CHAMPION_HEIGHT := 124.0
const CHAMPION_TILE := Vector2(460,112)
const CHAMPION_STEP := 480.0
const CHAMPION_PORTRAIT := Rect2(13,15,62,70)
const CHAMPION_BADGE := Rect2(57,68,16,16)
const CHAMPION_NAME := Rect2(90,14,350,27)
const CHAMPION_RESULT := Rect2(90,47,350,28)
const CHAMPION_DETAIL := Rect2(90,79,350,21)
const CHAMPION_TRAIT := "haste" # trait du champion mutant d'exemple
const BOSS_BADGE := "res://assets/ui/combat/waves/vague_finale_24.png"

# Exécution (a365a5fd)
const EXECUTE_HEIGHT := 196.0
const EXECUTE_TILE := Vector2(473,86)
const EXECUTE_PLACES: Array[Vector2] = [Vector2(0,0),Vector2(492,0),Vector2(0,101),Vector2(492,101)]
const EXECUTE_PORTRAIT := Rect2(10,11,47,63)
const EXECUTE_NAME := Rect2(70,12,255,24)
const EXECUTE_VALUES := Rect2(339,12,125,24)
const EXECUTE_CUE := Rect2(70,47,24,24)
const EXECUTE_RESULT := Rect2(104,48,344,24)
## Cas d'Exécution : type d'ennemi, intitulé ("" : nom de l'ennemi), PV avant le coup.
const EXECUTE_CASES: Array = [[FOOT_SOLDIER,"Seuil exact",11.0],[FOOT_SOLDIER,"Sous le seuil",10.0],[BOSS,"",10.0],[Model.Revenant.TYPE,"",10.0]]

## Valeurs de l'aperçu de `code`, lues sur le moteur sans changer `model` ; {} pour les autres offres.
static func facts(code: int, model: RefCounted) -> Dictionary:
	var faction: int = int(model.faction)
	if code == Model.B_FIRST or code == Model.B_FINISH:
		var samples: Array = []
		for entry in THRESHOLD_CASES[code]:
			var victim: Dictionary = {"type":FOOT_SOLDIER,"hp":float(entry[0]),"max_hp":EXAMPLE_MAX}
			samples.append({"hp":roundi(entry[0]),"label":str(entry[1]),"gain":roundi(model._victim_bonus("direct",victim,[code])*100.0),
				"all_damage":model._victim_bonus("secondary",victim,[code]) > 0.0 and model._victim_bonus("curse",victim,[code]) > 0.0})
		return {"kind":THRESHOLDS,"code":code,"samples":samples}
	if code == Model.H_PIERCE:
		var shots: Dictionary = {}
		for key in ["shield","armored","heavy"]:
			var pair: Array[int] = []
			for pierce in [false,true]:
				var result: Dictionary = shot(trial(model,[Model.H_PIERCE] if pierce else []),HEAVY if key == "heavy" else FOOT_SOLDIER,"" if key == "heavy" else key)
				pair.append(int(result.dealt))
				if key == "shield" and pierce: shots.kept = result.shield >= SHIELD
			shots[key] = pair
		return {"kind":PIERCE,"shots":shots,"gain":roundi(float(model.hv("pierce_heavy"))*100.0)}
	if code == Model.H_HUNTER or code == Model.H_CHAMPION_GOLD:
		var values: Dictionary = {"kind":HUNTER if code == Model.H_HUNTER else BOUNTY,"faction":faction,"boss_name":str(Model.Enemies.for_profile(BOSS,faction).name),"gain":roundi(float(model.hv("hunter"))*100.0)}
		for key in ["champion","boss"]:
			var pair: Array = []
			for owned in [[],[code]]: pair.append(kill(trial(model,owned),BOSS if key == "boss" else FOOT_SOLDIER,key == "champion"))
			values[key] = pair
		return values
	if code == Model.B_EXECUTE:
		var cases: Array = []
		for entry in EXECUTE_CASES:
			var outcome: Dictionary = strike(trial(model,[Model.B_EXECUTE]),int(entry[0]),float(entry[2]))
			outcome.name = str(entry[1]) if not str(entry[1]).is_empty() else str(Model.Enemies.for_profile(int(entry[0]),faction).name)
			cases.append(outcome)
		return {"kind":EXECUTE,"faction":faction,"cases":cases}
	return {}

## Modèle d'essai : même faction et mêmes règles que la partie, champions actifs (boucliers des champions), avec les seuls bonus `owned`.
static func trial(model: RefCounted, owned: Array) -> RefCounted:
	var test = Model.new()
	test.configure_champions(1)
	test.faction = int(model.faction)
	test.rules_v261 = bool(model.rules_v261)
	test.rules_v271 = bool(model.rules_v271)
	test.bonuses.assign(owned)
	return test

## Tir direct de 20 dégâts de base, sans autre modificateur : PV retirés et bouclier restant.
static func shot(test: RefCounted, kind: int, protection: String) -> Dictionary:
	var enemy: Dictionary = Model.make_enemy(95,kind,0.0,int(test.faction))
	if not protection.is_empty(): test._make_champion(enemy,[protection])
	if protection == "shield": enemy.shield = SHIELD
	var before: float = float(enemy.hp)
	var amount: float = test.damage_for({"reference_damage":SHOT,"direct_bonus":0.0},"direct",enemy)
	test.enemies.assign([enemy])
	test._apply_damage({95:amount})
	return {"dealt":roundi(before-float(enemy.hp)),"shield":float(enemy.get("shield",0.0))}

## Tir de 20 dégâts de base puis élimination : dégâts du tir et or reçu.
static func kill(test: RefCounted, kind: int, champion: bool) -> Dictionary:
	var enemy: Dictionary = Model.make_enemy(95,kind,0.0,int(test.faction))
	if champion: test._make_champion(enemy,[CHAMPION_TRAIT])
	var damage: int = roundi(test.damage_for({"reference_damage":SHOT,"direct_bonus":0.0},"direct",enemy))
	var gold: int = int(test.gold)
	test.enemies.assign([enemy])
	test._apply_damage({95:float(enemy.hp)+1.0})
	return {"damage":damage,"reward":int(test.gold)-gold}

## Coup de 1 PV sur une cible à `hp` PV sur 100 : PV après le coup (avant l'exécution), exécution, relève et PV finaux.
static func strike(test: RefCounted, kind: int, hp: float) -> Dictionary:
	var enemy: Dictionary = Model.make_enemy(95,kind,0.0,int(test.faction))
	enemy.hp = hp
	enemy.max_hp = EXAMPLE_MAX
	enemy.risen = false
	test.enemies.assign([enemy])
	test.event_log.clear()
	test._apply_damage({95:HIT})
	var executed: bool = test.event_log.any(func(line): return " exécution " in str(line))
	return {"type":kind,"before":roundi(hp),"after":roundi(hp-HIT),"executed":executed,"risen":bool(enemy.get("risen",false)),"hp":roundi(maxf(0.0,float(enemy.hp)))}

## Aperçu seul ; rend la hauteur occupée.
static func draw(sheet: Control, values: Dictionary) -> float:
	match str(values.kind):
		THRESHOLDS: return thresholds(sheet,values)
		PIERCE: return pierce(sheet,values)
		HUNTER, BOUNTY: return champions(sheet,values)
		EXECUTE: return execute(sheet,values)
	return 0.0

static func frame(parent: Control, at: Vector2, extent: Vector2, border: String) -> Panel:
	var result := Panel.new()
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result.position = at
	result.size = extent
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color(FILL)
	skin.border_color = Color(border)
	skin.set_border_width_all(1)
	skin.set_corner_radius_all(4)
	result.add_theme_stylebox_override("panel",skin)
	parent.add_child(result)
	return result

static func label(parent: Control, text: String, area: Rect2, font_size: int, ink: Color) -> Label:
	return Parts.label(parent,text,area.position,area.size,font_size,ink)

static func bar(parent: Control, area: Rect2, color: String) -> ColorRect:
	var result := ColorRect.new()
	result.color = Color(color)
	result.position = area.position
	result.size = area.size
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(result)
	return result

# ---------------------------------------------------------------- Seuils de PV
static func thresholds(sheet: Control, values: Dictionary) -> float:
	for index in range(values.samples.size()):
		var sample: Dictionary = values.samples[index]
		var gain: int = int(sample.gain)
		var box := frame(sheet,Vector2(THRESHOLD_STEP*index,0),THRESHOLD_TILE,EDGE_THRESHOLD if gain > 0 else EDGE)
		Parts.picture(box,THRESHOLD_ICON,Portraits.icon("pv_24"))
		label(box,str(sample.label),THRESHOLD_CONDITION,17,LABEL_INK)
		label(box,"%d / %d PV" % [int(sample.hp),roundi(EXAMPLE_MAX)],THRESHOLD_VALUE,17,LABEL_INK).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		bar(box,THRESHOLD_TRACK,THRESHOLD_TRACK_COLORS[0])
		bar(box,Rect2(THRESHOLD_TRACK.position,Vector2(roundf(THRESHOLD_TRACK.size.x*float(sample.hp)/EXAMPLE_MAX),THRESHOLD_TRACK.size.y)),THRESHOLD_TRACK_COLORS[1])
		Parts.picture(box,THRESHOLD_DAMAGE,Portraits.icon("degats_24")).modulate.a = 1.0 if gain > 0 else THRESHOLD_IDLE_ALPHA
		var readout: String = ("+%d %% · %s" % [gain,"Tous les dégâts" if sample.all_damage else "Dégâts directs"]) if gain > 0 else "Bonus inactif"
		label(box,readout,THRESHOLD_READOUT,17,GAIN_INK if gain > 0 else SAME_INK)
	return THRESHOLD_HEIGHT

# ---------------------------------------------------------------- Perce-armures
static func pierce(sheet: Control, values: Dictionary) -> float:
	var shots: Dictionary = values.shots
	var left := frame(sheet,Vector2.ZERO,PIERCE_TILE,EDGE)
	heading(left,"Protections ignorées","perce_armure_24","")
	pierce_row(left,PIERCE_ROWS[0],"Bouclier de %d points" % roundi(SHIELD),shots.shield)
	pierce_row(left,PIERCE_ROWS[1],"Ennemi Blindé",shots.armored)
	if shots.kept: label(left,"Le bouclier reste en place.",PIERCE_KEPT,14,NOTE_INK)
	var right := frame(sheet,Vector2(PIERCE_RIGHT,0),PIERCE_TILE,EDGE)
	heading(right,"Dégâts contre les lourds","degats_24","si_lourds_16")
	label(right,"+%d %% de dégâts" % int(values.gain),PIERCE_GAIN,22,GAIN_INK)
	pierce_row(right,PIERCE_ROWS[2],"Ennemi lourd sans protection",shots.heavy)
	return PIERCE_HEIGHT

static func heading(panel: Control, text: String, icon: String, badge: String) -> void:
	Parts.picture(panel,PIERCE_ICON,Portraits.icon(icon))
	if not badge.is_empty(): Parts.picture(panel,PIERCE_BADGE,Portraits.icon(badge))
	label(panel,text,PIERCE_HEADING,17,LABEL_INK)

static func pierce_row(panel: Control, top: float, text: String, pair: Array) -> void:
	label(panel,text,Rect2(PIERCE_ROW_NAME.x,top,PIERCE_ROW_NAME.y,24),16,LABEL_INK)
	label(panel,"%d  →  %d PV retirés" % [int(pair[0]),int(pair[1])],Rect2(PIERCE_ROW_VALUE.x,top,PIERCE_ROW_VALUE.y,24),16,GAIN_INK)

# ---------------------------------------------------------------- Champions et boss
static func champions(sheet: Control, values: Dictionary) -> float:
	var hunter: bool = values.kind == HUNTER
	var champion: Array = values.champion
	var boss: Array = values.boss
	var bonus: int = int(champion[1].reward)-int(champion[0].reward)
	champion_card(sheet,0.0,FOOT_SOLDIER,int(values.faction),Portraits.icon("si_champions_16"),"Champion mutant",
		"+%d %% de dégâts" % int(values.gain) if hunter else "+%d or par champion" % bonus,
		"%d → %d dégâts" % [champion[0].damage,champion[1].damage] if hunter else "%d → %d or · butin doublé inclus" % [champion[0].reward,champion[1].reward],true)
	var boss_active: bool = int(boss[1].damage) > int(boss[0].damage) if hunter else int(boss[1].reward) > int(boss[0].reward)
	champion_card(sheet,CHAMPION_STEP,BOSS,int(values.faction),load(BOSS_BADGE),str(values.boss_name),
		("+%d %% de dégâts" % int(values.gain)) if hunter else ("+%d or" % (int(boss[1].reward)-int(boss[0].reward)) if boss_active else "Butin inchangé"),
		"%d → %d dégâts" % [boss[0].damage,boss[1].damage] if hunter else "%d or dans cet exemple" % int(boss[1].reward),boss_active)
	return CHAMPION_HEIGHT

static func champion_card(sheet: Control, x: float, kind: int, faction: int, badge: Texture2D, title: String, result: String, detail: String, active: bool) -> void:
	var box := frame(sheet,Vector2(x,0),CHAMPION_TILE,EDGE_ACTIVE if active else EDGE)
	Parts.picture(box,CHAMPION_PORTRAIT,Portraits.enemy(kind,faction))
	Parts.picture(box,CHAMPION_BADGE,badge)
	label(box,title,CHAMPION_NAME,18,LABEL_INK)
	label(box,result,CHAMPION_RESULT,19,GAIN_INK if active else SAME_INK)
	label(box,detail,CHAMPION_DETAIL,14,SAME_INK)

# ---------------------------------------------------------------- Exécution
static func execute(sheet: Control, values: Dictionary) -> float:
	for index in range(values.cases.size()):
		var case: Dictionary = values.cases[index]
		var executed: bool = case.executed
		var box := frame(sheet,EXECUTE_PLACES[index],EXECUTE_TILE,EDGE_ACTIVE if executed else EDGE)
		Parts.picture(box,EXECUTE_PORTRAIT,Portraits.enemy(int(case.type),int(values.faction)))
		label(box,str(case.name),EXECUTE_NAME,17,LABEL_INK)
		label(box,"%d → %d PV" % [int(case.before),int(case.after)],EXECUTE_VALUES,17,LABEL_INK)
		Parts.picture(box,EXECUTE_CUE,Portraits.icon("execution_24" if executed else "pv_24"))
		label(box,outcome(case),EXECUTE_RESULT,16,GAIN_INK if executed else SAME_INK)
	return EXECUTE_HEIGHT

## Résultat d'un coup tel que le moteur l'a joué.
static func outcome(case: Dictionary) -> String:
	if case.executed and case.risen: return "Exécuté, puis se relève à %d PV" % int(case.hp)
	if case.executed: return "Exécuté"
	if int(case.type) == BOSS and int(case.hp) == int(case.after): return "Le boss est immunisé à l’exécution"
	return "Survit à %d %% de ses PV" % roundi(100.0*float(case.hp)/EXAMPLE_MAX)
