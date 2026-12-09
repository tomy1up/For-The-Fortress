extends RefCounted
## Bonus de dégâts qui grandissent, dans le détail des offres (v0.317) : trois maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026.
## - Frénésie sanguinaire (c95fe853, R-56) : éliminations depuis le début de la partie, bonus acquis dès le choix et chemin jusqu'au plafond.
## - Moral montant (97116a3d, R-33) : bonus de chaque vague restante, à partir de la prochaine ; la frise remplace l'aperçu des défenseurs,
##   qui se fonde sur la vague qui vient de se terminer.
## - Rage du désespoir (8a40f08c, R-49) : PV manquants de la forteresse et bonus qu'ils donnent.
## Frénésie et Rage se placent au-dessus des lignes des défenseurs, comme le Pacte de sang (v0.314).
## Les gains viennent de la règle du combat (`_extra_bonus_effects`, celle que `get_stats` applique) : lue sur la partie en cours pour l'état actuel,
## sur un modèle d'essai pour les autres vagues, le plafond et le pas, sans rien changer à la partie. Habillage de prototype à confirmer.
const Model = preload("res://scripts/valley_model.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Parts = preload("res://scripts/mission_marks.gd")

const BLOODLUST := "bloodlust"
const MORALE := "morale"
const DESPAIR := "despair"
const CODES: Array[int] = [Model.B_BLOODLUST,Model.B_MORALE,Model.B_DESPAIR]
## Moral montant forme la fiche seul, avec le titre propre de la zone ; Frénésie et Rage se placent au-dessus des défenseurs.
const ALONE: Array[String] = [MORALE]
const ABOVE: Array[String] = [BLOODLUST,DESPAIR]
const TITLES: Dictionary = {MORALE:"Bonus de dégâts dans les vagues restantes"}
## Hauteur dessinée et place réservée au-dessus des défenseurs (Frénésie, Rage).
const HEIGHTS: Dictionary = {BLOODLUST:110.0,DESPAIR:140.0}
const SPACES: Dictionary = {BLOODLUST:124.0,DESPAIR:155.0}

const LABEL_INK := Color("e0dbbf")
const GAIN_INK := Color("d8e8cc")
const SAME_INK := Color("b1c5b9")
const CAPTION_INK := Color("d4c195")
const FILL := "1f3128"
const TRACK := "46554b"
const ENOUGH := 100000 # éliminations ou PV manquants d'essai, au-delà de tout plafond
const SEARCH_LIMIT := 1000 # éliminations cherchées au plus pour atteindre le plafond de Frénésie

# Frénésie sanguinaire (c95fe853) : cadre de 640 × 110 px, dégâts 24 px et repère « par élimination » 16 px, compte en 17 px, gain en 18 px à droite,
# jauge de 608 × 8 px sur l'échelle du plafond, chemin jusqu'au plafond et « +50 % max. » en 14 px.
const BLOODLUST_TILE := Vector2(640,110)
const BLOODLUST_EDGE := "6b825e"
const BLOODLUST_ICON := Rect2(14,11,24,24)
const BLOODLUST_MARK := Rect2(29,24,16,16)
const BLOODLUST_COUNT := Rect2(53,12,285,24)
const BLOODLUST_GAIN := Rect2(330,11,294,25)
const BLOODLUST_TRACK := Rect2(16,54,608,8)
const BLOODLUST_FILL := "bfdca2"
const BLOODLUST_NOTE := Rect2(16,73,480,24)
const BLOODLUST_LIMIT := Rect2(519,73,105,24)

# Moral montant (97116a3d) : une tuile de 110 × 153 px par vague restante au pas de 120 px, la prochaine en évidence ;
# vague en 15 px, gain en 19 px, barre de 22 × 59 px sur l'échelle de la dernière vague ; pas du bonus en 15 px sous la frise.
const MORALE_HEIGHT := 198.0
const MORALE_TILE := Vector2(110,153)
const MORALE_STEP := 120.0
const MORALE_STYLES: Array = [["26372a","809770","d4c195","d2e7b6"],["1d3028","496153","b1c5b9","94ad80"]] # fond, bordure, vague, barre : prochaine vague, puis les suivantes
const MORALE_WAVE := Rect2(5,12,100,24)
const MORALE_GAIN := Rect2(5,42,100,25)
const MORALE_TRACK := Rect2(44,78,22,59)
const MORALE_ICON := Rect2(0,164,24,24)
const MORALE_PACE := Rect2(31,165,620,24)

# Rage du désespoir (8a40f08c) : deux cadres de 446 × 110 px (forteresse à x = 0, bonus à x = 493) séparés par une flèche en 21 px ;
# pictogramme 24 px, titre en 17 px, valeur en 18 px à droite, jauge de 414 × 8 px, note en 14 px ; rappel des soins en 14 px dessous.
const DESPAIR_TILE := Vector2(446,110)
const DESPAIR_EDGE := "647e59"
const DESPAIR_STEP := 493.0
const DESPAIR_ICON := Rect2(14,11,24,24)
const DESPAIR_TITLE := Rect2(50,12,242,24)
const DESPAIR_VALUE := Rect2(296,11,134,25)
const DESPAIR_TRACK := Rect2(16,54,414,8)
const DESPAIR_NOTE := Rect2(16,73,417,24)
const DESPAIR_ARROW := Rect2(460,34,28,26)
const DESPAIR_HEALS := Rect2(0,116,950,24)
const DESPAIR_HEALS_TEXT := "Les soins peuvent réduire le bonus."
const DESPAIR_STYLES: Array = [["forteresse_24","PV de la forteresse","acd08c","654f48"],["degats_24","Bonus de dégâts","f1cd88","505442"]] # pictogramme, titre, teinte, fond de jauge

## Valeurs de l'aperçu de `code`, lues sur le moteur sans changer `model` ; {} pour les autres offres (et pour Moral montant sans vague restante).
static func facts(code: int, model: RefCounted) -> Dictionary:
	if code == Model.B_BLOODLUST:
		var kills: int = int(model.total_killed)
		var gain: int = percent(model,code)
		var test: RefCounted = trial(model)
		test.total_killed = ENOUGH
		var cap: int = percent(test,code)
		# Éliminations encore nécessaires : la première où la règle du combat atteint son plafond.
		var remaining: int = 0
		test.total_killed = kills
		while percent(test,code) < cap and remaining < SEARCH_LIMIT:
			remaining += 1
			test.total_killed = kills+remaining
		return {"kind":BLOODLUST,"kills":kills,"gain":gain,"cap":cap,"remaining":remaining}
	if code == Model.B_MORALE:
		var final: int = Model.Campaign.WAVES.size()
		var test: RefCounted = trial(model)
		var waves: Array = []
		for number in range(int(model.wave)+1,final+1):
			test.wave = number
			waves.append({"wave":number,"gain":percent(test,code)})
		if waves.is_empty(): return {}
		test.wave = final
		var scale: int = percent(test,code)
		test.wave = final-1
		return {"kind":MORALE,"waves":waves,"scale":scale,"pace":scale-percent(test,code)}
	if code == Model.B_DESPAIR:
		var test: RefCounted = trial(model)
		test.max_hp = ENOUGH
		test.fortress_hp = 0
		var cap: int = percent(test,code)
		test.max_hp = 1
		return {"kind":DESPAIR,"hp":int(model.fortress_hp),"max":int(model.max_hp),"gain":percent(model,code),"cap":cap,"pace":percent(test,code)}
	return {}

## Gain de tous les dégâts que la règle du combat donne au bonus `code` dans l'état de `model`, en points de pourcentage.
static func percent(model: RefCounted, code: int) -> int:
	return roundi(100.0*float(model._extra_bonus_effects(-1,{"type":0},1,[code]).common))

## Modèle d'essai : même faction et mêmes règles que la partie, pour lire la règle dans un autre état.
static func trial(model: RefCounted) -> RefCounted:
	var test = Model.new()
	test.faction = int(model.faction)
	test.rules_v261 = bool(model.rules_v261)
	test.rules_v271 = bool(model.rules_v271)
	return test

## Moral montant seul ; rend la hauteur occupée.
static func draw(sheet: Control, values: Dictionary) -> float:
	if str(values.kind) == MORALE: return morale(sheet,values)
	return 0.0

## Frénésie ou Rage, au-dessus des défenseurs à partir de `top`.
static func draw_above(sheet: Control, values: Dictionary, top: float) -> void:
	match str(values.kind):
		BLOODLUST: bloodlust(sheet,values,top)
		DESPAIR: despair(sheet,values,top)

static func frame(parent: Control, at: Vector2, extent: Vector2, fill: String, edge: String) -> Panel:
	var result := Panel.new()
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result.position = at
	result.size = extent
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color(fill)
	skin.border_color = Color(edge)
	skin.set_border_width_all(1)
	skin.set_corner_radius_all(4)
	result.add_theme_stylebox_override("panel",skin)
	parent.add_child(result)
	return result

static func label(parent: Control, text: String, area: Rect2, font_size: int, ink: Color, alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var result: Label = Parts.label(parent,text,area.position,area.size,font_size,ink)
	result.horizontal_alignment = alignment
	return result

static func bar(parent: Control, area: Rect2, color: String) -> ColorRect:
	var result := ColorRect.new()
	result.color = Color(color)
	result.position = area.position
	result.size = area.size
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(result)
	return result

static func plural(count: int) -> String:
	return "s" if count > 1 else ""

# ---------------------------------------------------------------- Frénésie sanguinaire
static func bloodlust(sheet: Control, values: Dictionary, top: float) -> void:
	var kills: int = int(values.kills)
	var gain: int = int(values.gain)
	var cap: int = int(values.cap)
	var remaining: int = int(values.remaining)
	var box: Panel = frame(sheet,Vector2(0,top),BLOODLUST_TILE,FILL,BLOODLUST_EDGE)
	Parts.picture(box,BLOODLUST_ICON,Portraits.icon("degats_24"))
	Parts.picture(box,BLOODLUST_MARK,Portraits.icon("si_par_elimination_16"))
	var many: String = "s" if kills != 1 else "" # « 0 ennemis éliminés », comme la maquette
	label(box,"%d ennemi%s éliminé%s" % [kills,many,many],BLOODLUST_COUNT,17,LABEL_INK)
	label(box,"+%d %% aux dégâts dès le choix" % gain,BLOODLUST_GAIN,18,GAIN_INK,HORIZONTAL_ALIGNMENT_RIGHT)
	bar(box,BLOODLUST_TRACK,TRACK)
	bar(box,Rect2(BLOODLUST_TRACK.position,Vector2(roundf(BLOODLUST_TRACK.size.x*gain/maxi(1,cap)),BLOODLUST_TRACK.size.y)),BLOODLUST_FILL)
	var note: String = "Plafond atteint" if remaining == 0 else "Encore %d élimination%s pour atteindre le plafond" % [remaining,plural(remaining)]
	label(box,note,BLOODLUST_NOTE,14,SAME_INK)
	label(box,"+%d %% max." % cap,BLOODLUST_LIMIT,14,CAPTION_INK,HORIZONTAL_ALIGNMENT_RIGHT)

# ---------------------------------------------------------------- Moral montant
static func morale(sheet: Control, values: Dictionary) -> float:
	var scale: int = int(values.scale)
	for index in range(values.waves.size()):
		var entry: Dictionary = values.waves[index]
		var style: Array = MORALE_STYLES[0 if index == 0 else 1]
		var tile: Panel = frame(sheet,Vector2(MORALE_STEP*index,0),MORALE_TILE,style[0],style[1])
		label(tile,"Vague %d" % int(entry.wave),MORALE_WAVE,15,Color(style[2]),HORIZONTAL_ALIGNMENT_CENTER)
		label(tile,"+%d %%" % int(entry.gain),MORALE_GAIN,19,GAIN_INK,HORIZONTAL_ALIGNMENT_CENTER)
		bar(tile,MORALE_TRACK,TRACK)
		var height: float = roundf(MORALE_TRACK.size.y*int(entry.gain)/scale) if scale > 0 else 0.0
		bar(tile,Rect2(MORALE_TRACK.position.x,MORALE_TRACK.end.y-height,MORALE_TRACK.size.x,height),style[3])
	Parts.picture(sheet,MORALE_ICON,Portraits.icon("degats_24"))
	var pace: int = int(values.pace)
	label(sheet,"+%d point%s de bonus par vague jouée" % [pace,plural(pace)],MORALE_PACE,15,SAME_INK)
	return MORALE_HEIGHT

# ---------------------------------------------------------------- Rage du désespoir
static func despair(sheet: Control, values: Dictionary, top: float) -> void:
	var hp: int = int(values.hp)
	var cap: int = int(values.max)
	var missing: int = cap-hp
	var gain: int = int(values.gain)
	var limit: int = int(values.cap)
	var state: String = "%d PV manquant%s" % [missing,plural(missing)] if missing > 0 else "Forteresse intacte"
	despair_gauge(sheet,Vector2(0,top),DESPAIR_STYLES[0],"%d / %d PV" % [hp,cap],state,float(hp)/maxi(1,cap))
	label(sheet,"→",Rect2(DESPAIR_ARROW.position+Vector2(0,top),DESPAIR_ARROW.size),21,CAPTION_INK)
	var rule: String = ("Plafond atteint · +%d %% maximum" % limit) if gain >= limit else ("+%d %% par PV manquant · +%d %% maximum" % [int(values.pace),limit])
	despair_gauge(sheet,Vector2(DESPAIR_STEP,top),DESPAIR_STYLES[1],"+%d %%" % gain,rule,float(gain)/maxi(1,limit))
	label(sheet,DESPAIR_HEALS_TEXT,Rect2(DESPAIR_HEALS.position+Vector2(0,top),DESPAIR_HEALS.size),14,SAME_INK)

static func despair_gauge(sheet: Control, at: Vector2, style: Array, value: String, note: String, ratio: float) -> void:
	var box: Panel = frame(sheet,at,DESPAIR_TILE,FILL,DESPAIR_EDGE)
	Parts.picture(box,DESPAIR_ICON,Portraits.icon(style[0]))
	label(box,style[1],DESPAIR_TITLE,17,LABEL_INK)
	label(box,value,DESPAIR_VALUE,18,Color(style[2]),HORIZONTAL_ALIGNMENT_RIGHT)
	bar(box,DESPAIR_TRACK,style[3])
	bar(box,Rect2(DESPAIR_TRACK.position,Vector2(roundf(DESPAIR_TRACK.size.x*ratio),DESPAIR_TRACK.size.y)),style[2])
	label(box,note,DESPAIR_NOTE,14,SAME_INK)
