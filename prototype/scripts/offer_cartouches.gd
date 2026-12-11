extends RefCounted
## Encarts de forteresse et d'économie du détail des offres (v0.314), repris de cinq maquettes de Codex acceptées pour le prototype par le porteur
## le 5 décembre 2026 : Intérêts (200c59f7), Réparations (23dff8c7), Pacte de sang (2db2a195), Herse et Muraille vivante (d20f15c0), Dernier souffle (d2c65029).
## Lecture seule : les valeurs viennent des règles du modèle (`interest_gain`, `wave_end_fortress`, `wave_protections`, `last_stand_outcome`).
## Positions, tailles, polices et teintes reprises des ateliers de Codex ; libellés construits dans l'ordre de `_label` de `main.gd`.
const Model = preload("res://scripts/valley_model.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Parts = preload("res://scripts/mission_marks.gd")
const OfferMaps = preload("res://scripts/offer_maps.gd")
const OfferExamples = preload("res://scripts/offer_examples.gd")
const OfferGrowth = preload("res://scripts/offer_growth.gd")
const OfferDeployment = preload("res://scripts/offer_deployment.gd")
const OfferEnemies = preload("res://scripts/offer_enemies.gd")
const OfferSeal = preload("res://scripts/offer_seal.gd")

const INTEREST := "interest"
const REPAIRS := "repairs"
const PACT := "pact"
const PROTECTIONS := "protections"
const LAST_STAND := "last_stand"
## Encarts qui forment à eux seuls la fiche, avec le titre propre de la zone d'aperçu ; le Pacte se place au-dessus des lignes des défenseurs.
const ALONE: Array[String] = [INTEREST,REPAIRS,PROTECTIONS,LAST_STAND]
const TITLES: Dictionary = {
	INTEREST:"À la fin d’une vague gagnée, si ce solde est conservé",
	REPAIRS:"À la fin d’une vague gagnée, à partir de ces PV",
	PROTECTIONS:"Protection au début de chaque vague",
	LAST_STAND:"Une fois par partie, si la forteresse tombe à 0 PV",
}

const LABEL_INK := Color("e0dbbf")
const CAPTION_INK := Color("d4c195")
const SAME_INK := Color("b1c5b9")
const ARROW_INK := Color("c7d0c4")
const GAIN_INK := Color("d8e8cc")
const WORSE_INK := Color("f5b09f")
const GOLD_INK := Color("f5d490")
## Cadres : fond et bordure de 1 px, coins de 4 px.
const GOLD_FRAME: Array[String] = ["252e24","70613e"]
const CALM_FRAME: Array[String] = ["1d3028","586f55"]

## Intérêts : cadre de 544 × 91 px, pièces 24 px et repère « par vague » 16 px, solde en 17 px, gain en 20 px à droite,
## jauge de 405 × 8 px sur l'échelle du plafond, « 25 or max. » en 14 px.
const INTEREST_TILE := Vector2(544,91)
const INTEREST_ICON := Rect2(12,10,24,24)
const INTEREST_MARK := Rect2(27,25,16,16)
const INTEREST_CAPTION := Rect2(52,12,280,24)
const INTEREST_AMOUNT := Rect2(374,10,155,28)
const INTEREST_TRACK := Rect2(14,58,405,8)
const INTEREST_TRACK_COLOR := Color("4a4b39")
const INTEREST_FILL_COLOR := Color("deb365")
const INTEREST_LIMIT := Rect2(423,51,106,25)

## Réparations : cadre de 642 × 132 px, soin 24 px et repère 16 px, explication en 17 px, PV avant et après en 16 px,
## barre de 608 × 8 px en quatre segments (maximum, PV actuels, soins déjà acquis, gain du bonus), rappel des soins acquis en 14 px.
const REPAIRS_TILE := Vector2(642,132)
const REPAIRS_ICON := Rect2(14,11,24,24)
const REPAIRS_MARK := Rect2(29,25,16,16)
const REPAIRS_CAPTION := Rect2(53,12,560,25)
const REPAIRS_BEFORE := Rect2(15,44,240,22)
const REPAIRS_ARROW := Rect2(302,44,35,22)
const REPAIRS_AFTER := Rect2(383,44,240,22)
const REPAIRS_BAR := Rect2(15,71,608,8)
const REPAIRS_SEGMENTS: Array[String] = ["3c5147","789284","91aab3","c4e3a8"]
const REPAIRS_EXISTING := Rect2(15,91,450,24)
const REPAIRS_EXISTING_INK := Color("b1c9d0")

## Pacte de sang : cadre de 704 × 63 px au-dessus des défenseurs (82 px réservés), forteresse 24 px et repère de malus 16 px,
## PV avant et après en 17 px, moment et origine des PV en 14 px.
const PACT_TILE := Vector2(704,63)
const PACT_COLORS: Array[String] = ["252a25","795c49","55695b"] # fond, bordure quand le maximum baisse, bordure au plancher
const PACT_ICON := Rect2(12,9,24,24)
const PACT_MARK := Rect2(25,21,16,16)
const PACT_CAPTION := Rect2(49,8,265,24)
const PACT_WHEN := Rect2(49,34,290,22)
const PACT_BEFORE := Rect2(344,8,114,24)
const PACT_ARROW := Rect2(474,8,24,24)
const PACT_AFTER := Rect2(510,8,180,24)
const PACT_NOTE := Rect2(344,34,350,22)
const PACT_SPACE := 82.0

## Herse et Muraille vivante : cadre de 544 px (99 px pour une protection, 132 px pour deux), total en 19 px,
## une ligne de 33 px par protection : pictogramme 24 px, nom en 16 px, un losange de 10 px par passage au pas de 17 px, origine en 14 px.
const SHIELD_WIDTH := 544.0
const SHIELD_HEIGHTS: Array[float] = [99.0,132.0]
const SHIELD_CAPTION := Rect2(14,11,500,24)
const SHIELD_TOP := 45.0
const SHIELD_STEP := 33.0
const SHIELD_ICON := Rect2(14,3,24,24)
const SHIELD_NAME := Rect2(49,4,183,22)
const SHIELD_DIAMOND := Vector2(246,15)
const SHIELD_DIAMOND_STEP := 17.0
const SHIELD_DIAMOND_RADIUS := 5.0
const SHIELD_DIAMOND_COLORS: Array[String] = ["c1dba3","91ae78"]
const SHIELD_STATE := Rect2(366,4,164,22)
const SHIELD_KEPT_INK := Color("afc2b9")

## Dernier souffle : deux cadres de 307 × 86 px (coup fatal à x = 0, forteresse sauvée à x = 365) sur l'échelle du maximum après le sauvetage,
## flèche en 22 px ; titre en 16 px, PV en 17 px à droite, jauge de 283 × 8 px.
const STAND_TILE := Vector2(307,86)
const STAND_STEP := 365.0
const STAND_ARROW := Rect2(327,26,36,28)
const STAND_ICON := Rect2(12,10,24,24)
const STAND_CAPTION := Rect2(45,12,160,22)
const STAND_VALUE := Rect2(195,10,100,24)
const STAND_TRACK := Rect2(12,57,283,8)
const STAND_STYLES: Array = [["302927","775547","63483e","f5b09f","pv_24","Coup fatal"],["1d3028","586f55","4a5c50","c4e3a8","dernier_souffle_24","Forteresse sauvée"]]

## Valeurs d'un encart pour l'offre `code`, lues sur le modèle tel qu'il sera après le choix (ces bonus ne changent rien au choix) ; {} pour les autres offres.
## Forge ardente, Promotion, Ascension et zones d'effet : aperçus sur la miniature (`offer_maps.gd`, v0.315).
static func facts(code: int, model: RefCounted) -> Dictionary:
	if code in OfferMaps.CODES: return OfferMaps.facts(code,model)
	if code in OfferExamples.CODES: return OfferExamples.facts(code,model) # exemples calculés par le jeu (v0.316)
	if code in OfferGrowth.CODES: return OfferGrowth.facts(code,model) # Frénésie sanguinaire, Moral montant, Rage du désespoir (v0.317)
	if code in OfferDeployment.CODES: return OfferDeployment.facts(code,model) # placement et composition de la défense (v0.318)
	if code in OfferEnemies.CODES: return OfferEnemies.facts(code,model) # ennemis visés et ralentis (v0.319), Hiver éternel (v0.320)
	if code in OfferSeal.CODES: return OfferSeal.facts(code,model) # Sceau des anciens (v0.322)
	var owned: Array = model.bonuses.duplicate()
	owned.append(code)
	var hp: int = int(model.fortress_hp)
	var cap: int = int(model.max_hp)
	if code == Model.B_INTEREST:
		return {"kind":INTEREST,"balance":int(model.gold),"gain":Model.interest_gain(int(model.gold))}
	if code == Model.B_REPAIRS:
		return {"kind":REPAIRS,"hp":hp,"cap":cap,"existing":int(model.wave_end_fortress(model.bonuses).repaired),"after":int(model.wave_end_fortress(owned).repaired)}
	if code == Model.H_PACT:
		var end: Dictionary = model.wave_end_fortress(owned)
		return {"kind":PACT,"hp":hp,"cap":cap,"end_hp":int(end.hp),"end_cap":int(end.max)}
	if code == Model.B_GATE or code == Model.H_WALL:
		var shield: Dictionary = model.wave_protections(owned)
		return {"kind":PROTECTIONS,"offered":code,"gate":int(shield.gate),"wall":int(shield.wall)}
	if code == Model.B_LASTSTAND:
		var saved: Dictionary = model.last_stand_outcome()
		return {"kind":LAST_STAND,"cap":cap,"after":int(saved.hp),"next_cap":int(saved.max)}
	return {}

## Encart seul (Intérêts, Réparations, protections, Dernier souffle) ; rend la hauteur occupée.
static func draw(sheet: Control, values: Dictionary) -> float:
	match str(values.kind):
		INTEREST: return interest(sheet,values)
		REPAIRS: return repairs(sheet,values)
		PROTECTIONS: return protections(sheet,values)
		LAST_STAND: return last_stand(sheet,values)
	return 0.0

static func frame(parent: Control, at: Vector2, extent: Vector2, fill: String, border: String) -> Panel:
	var result := Panel.new()
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result.position = at
	result.size = extent
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color(fill)
	skin.border_color = Color(border)
	skin.set_border_width_all(1)
	skin.set_corner_radius_all(4)
	result.add_theme_stylebox_override("panel",skin)
	parent.add_child(result)
	return result

static func bar(parent: Control, area: Rect2, color: Color) -> ColorRect:
	var result := ColorRect.new()
	result.position = area.position
	result.size = area.size
	result.color = color
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(result)
	return result

static func right_label(parent: Control, text: String, area: Rect2, font_size: int, color: Color) -> Label:
	var result: Label = Parts.label(parent,text,area.position,area.size,font_size,color)
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return result

## Intérêts (R-43) : solde actuel, gain à la fin d'une vague gagnée s'il est conservé, part du plafond de 25 or.
static func interest(sheet: Control, values: Dictionary) -> float:
	var box: Panel = frame(sheet,Vector2.ZERO,INTEREST_TILE,GOLD_FRAME[0],GOLD_FRAME[1])
	Parts.picture(box,INTEREST_ICON,Portraits.icon("or_24"))
	Parts.picture(box,INTEREST_MARK,Portraits.icon("si_par_vague_16"))
	Parts.label(box,"Pour %d or en réserve" % int(values.balance),INTEREST_CAPTION.position,INTEREST_CAPTION.size,17,LABEL_INK)
	var gain: int = int(values.gain)
	right_label(box,("+%d or" if gain > 0 else "%d or") % gain,INTEREST_AMOUNT,20,GOLD_INK if gain > 0 else SAME_INK)
	bar(box,INTEREST_TRACK,INTEREST_TRACK_COLOR)
	bar(box,Rect2(INTEREST_TRACK.position,Vector2(roundf(INTEREST_TRACK.size.x*gain/Model.INTEREST_CAP),INTEREST_TRACK.size.y)),INTEREST_FILL_COLOR)
	right_label(box,"%d or max." % Model.INTEREST_CAP,INTEREST_LIMIT,14,CAPTION_INK)
	return INTEREST_TILE.y

## Réparations (R-41) : PV actuels, soins déjà acquis (versions Horde v0.271), gain du bonus jusqu'au maximum.
static func repairs(sheet: Control, values: Dictionary) -> float:
	var hp: int = int(values.hp)
	var cap: int = int(values.cap)
	var existing: int = int(values.existing)
	var after: int = int(values.after)
	var gain: int = after-existing
	var box: Panel = frame(sheet,Vector2.ZERO,REPAIRS_TILE,CALM_FRAME[0],CALM_FRAME[1])
	Parts.picture(box,REPAIRS_ICON,Portraits.icon("soin_24"))
	Parts.picture(box,REPAIRS_MARK,Portraits.icon("si_par_vague_16"))
	var explanation: String = ("+" if gain > 0 else "")+"%d PV grâce au bonus" % gain
	if hp == cap: explanation = "Forteresse déjà intacte"
	elif gain == 0: explanation = "Les soins déjà acquis suffisent"
	Parts.label(box,explanation,REPAIRS_CAPTION.position,REPAIRS_CAPTION.size,17,GAIN_INK if gain > 0 else SAME_INK)
	Parts.label(box,"%d / %d PV" % [hp,cap],REPAIRS_BEFORE.position,REPAIRS_BEFORE.size,16,LABEL_INK)
	Parts.label(box,"→",REPAIRS_ARROW.position,REPAIRS_ARROW.size,16,ARROW_INK)
	right_label(box,"%d / %d PV" % [after,cap],REPAIRS_AFTER,16,GAIN_INK)
	var bounds: Array[int] = [0,cap,0,hp,hp,existing,existing,after]
	for index in range(REPAIRS_SEGMENTS.size()):
		var start: float = roundf(REPAIRS_BAR.size.x*bounds[index*2]/cap)
		var end: float = roundf(REPAIRS_BAR.size.x*bounds[index*2+1]/cap)
		bar(box,Rect2(REPAIRS_BAR.position+Vector2(start,0),Vector2(end-start,REPAIRS_BAR.size.y)),Color(REPAIRS_SEGMENTS[index]))
	if existing > hp:
		Parts.label(box,"+%d PV de soins déjà acquis" % (existing-hp),REPAIRS_EXISTING.position,REPAIRS_EXISTING.size,14,REPAIRS_EXISTING_INK)
	return REPAIRS_TILE.y

## Pacte de sang (H-12) : PV et maximum à la fin de la prochaine vague gagnée, soins de fin de vague acquis compris ; au plancher de 1 PV, le maximum ne baisse plus.
static func pact(sheet: Control, values: Dictionary, top: float) -> void:
	var hp: int = int(values.hp)
	var cap: int = int(values.cap)
	var end_hp: int = int(values.end_hp)
	var end_cap: int = int(values.end_cap)
	var cut: bool = cap > end_cap
	var box: Panel = frame(sheet,Vector2(0,top),PACT_TILE,PACT_COLORS[0],PACT_COLORS[1] if cut else PACT_COLORS[2])
	Parts.picture(box,PACT_ICON,Portraits.icon("forteresse_24"))
	if cut: Parts.picture(box,PACT_MARK,Portraits.icon("si_malus_16"))
	var accent: Color = WORSE_INK if cut else SAME_INK
	Parts.label(box,"−1 PV max." if cut else "Plancher de 1 PV max. atteint",PACT_CAPTION.position,PACT_CAPTION.size,17,accent)
	Parts.label(box,"À la fin d’une vague gagnée",PACT_WHEN.position,PACT_WHEN.size,14,CAPTION_INK)
	Parts.label(box,"%d / %d PV" % [hp,cap],PACT_BEFORE.position,PACT_BEFORE.size,17,LABEL_INK)
	Parts.label(box,"→",PACT_ARROW.position,PACT_ARROW.size,17,CAPTION_INK)
	Parts.label(box,"%d / %d PV" % [end_hp,end_cap],PACT_AFTER.position,PACT_AFTER.size,17,accent)
	var note: String = "Avec les soins de fin de vague acquis" if end_hp > mini(hp,end_cap) else "À partir des PV actuels"
	Parts.label(box,note,PACT_NOTE.position,PACT_NOTE.size,14,SAME_INK)

## Herse (R-47) et Muraille vivante (H-11) : passages sans dégâts de chaque vague, celle de l'offre et celle déjà acquise.
static func protections(sheet: Control, values: Dictionary) -> float:
	var gate: int = int(values.gate)
	var wall: int = int(values.wall)
	var height: float = SHIELD_HEIGHTS[1 if gate > 0 and wall > 0 else 0]
	var box: Panel = frame(sheet,Vector2.ZERO,Vector2(SHIELD_WIDTH,height),CALM_FRAME[0],CALM_FRAME[1])
	var total: int = gate+wall
	Parts.label(box,"1 passage sans dégâts" if total == 1 else "%d passages sans dégâts" % total,SHIELD_CAPTION.position,SHIELD_CAPTION.size,19,GAIN_INK)
	var y: float = SHIELD_TOP
	if gate > 0:
		shield_row(box,y,Model.B_GATE,gate,int(values.offered) == Model.B_GATE)
		y += SHIELD_STEP
	if wall > 0: shield_row(box,y,Model.H_WALL,wall,int(values.offered) == Model.H_WALL)
	return height

static func shield_row(box: Control, y: float, code: int, count: int, offered: bool) -> void:
	var gate: bool = code == Model.B_GATE
	Parts.picture(box,Rect2(SHIELD_ICON.position+Vector2(0,y),SHIELD_ICON.size),Portraits.icon("herse_24" if gate else "forteresse_24"))
	Parts.label(box,"Herse" if gate else "Muraille vivante",SHIELD_NAME.position+Vector2(0,y),SHIELD_NAME.size,16,LABEL_INK)
	for index in range(count): diamond(box,SHIELD_DIAMOND+Vector2(SHIELD_DIAMOND_STEP*index,y))
	Parts.label(box,"Avec ce choix" if offered else "Déjà acquise",SHIELD_STATE.position+Vector2(0,y),SHIELD_STATE.size,14,GAIN_INK if offered else SHIELD_KEPT_INK)

## Un passage sans dégâts : losange plein bordé de 1 px.
static func diamond(parent: Control, anchor: Vector2) -> void:
	var r: float = SHIELD_DIAMOND_RADIUS
	var shape := PackedVector2Array([anchor+Vector2(-r,0),anchor+Vector2(0,-r),anchor+Vector2(r,0),anchor+Vector2(0,r),anchor+Vector2(-r,0)])
	var polygon := Polygon2D.new()
	polygon.polygon = shape
	polygon.color = Color(SHIELD_DIAMOND_COLORS[0])
	parent.add_child(polygon)
	var edge := Line2D.new()
	edge.points = shape
	edge.width = 1.0
	edge.antialiased = true
	edge.default_color = Color(SHIELD_DIAMOND_COLORS[1])
	parent.add_child(edge)

## Dernier souffle (R-53) : coup fatal à 0 PV, puis forteresse relevée (version Horde v0.271 : maximum relevé et soin complet).
static func last_stand(sheet: Control, values: Dictionary) -> float:
	var reference: int = int(values.next_cap)
	stand_state(sheet,0,0,int(values.cap),reference,false)
	Parts.label(sheet,"→",STAND_ARROW.position,STAND_ARROW.size,22,CAPTION_INK)
	stand_state(sheet,STAND_STEP,int(values.after),reference,reference,true)
	return STAND_TILE.y

static func stand_state(sheet: Control, x: float, hp: int, cap: int, reference: int, saved: bool) -> void:
	var style: Array = STAND_STYLES[1 if saved else 0]
	var box: Panel = frame(sheet,Vector2(x,0),STAND_TILE,style[0],style[1])
	Parts.picture(box,STAND_ICON,Portraits.icon(style[4]))
	var tint := Color(style[3])
	Parts.label(box,style[5],STAND_CAPTION.position,STAND_CAPTION.size,16,LABEL_INK)
	right_label(box,"%d / %d PV" % [hp,cap],STAND_VALUE,17,tint)
	bar(box,Rect2(STAND_TRACK.position,Vector2(roundf(STAND_TRACK.size.x*cap/reference),STAND_TRACK.size.y)),Color(style[2]))
	bar(box,Rect2(STAND_TRACK.position,Vector2(roundf(STAND_TRACK.size.x*hp/reference),STAND_TRACK.size.y)),tint)
