extends RefCounted
## Placement et composition de la défense, dans le détail des offres (v0.318) : deux maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026.
## - Formation serrée (R-26) et Francs-tireurs (R-27), maquette 0e146cdd : bénéficiaires en doré sur la miniature, voisins de Formation serrée reliés
##   en pointillé, portraits et gain à droite ; les lignes des défenseurs concernés suivent sous la légende des statistiques.
## - Armée variée (R-28), Doctrine unique (H-08) et Supériorité numérique (H-09), maquette 743c0097 : ce que le bonus compte (types, familles ou défenseurs),
##   le gain obtenu et les groupes de portraits, au-dessus des lignes des défenseurs.
## Lecture seule : bénéficiaires de `bonus_beneficiaries`, distances et gains des règles du combat (`TIGHT_REACH`, `LONE_REACH`, `MIXED_STEP`, `hv`),
## gain actuel lu sur `_extra_bonus_effects`, la règle que `get_stats` applique. Habillage de prototype à confirmer.
const Model = preload("res://scripts/valley_model.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Parts = preload("res://scripts/mission_marks.gd")
const Miniature = preload("res://scripts/campaign_miniature.gd")
const OfferMaps = preload("res://scripts/offer_maps.gd")

const PLACEMENT := "placement"
const COMPOSITION := "composition"
const PLACEMENT_CODES: Array[int] = [Model.B_TIGHT,Model.B_LONE]
const COMPOSITION_CODES: Array[int] = [Model.B_MIXED,Model.H_DOCTRINE,Model.H_NUMBERS]
const CODES: Array[int] = [Model.B_TIGHT,Model.B_LONE,Model.B_MIXED,Model.H_DOCTRINE,Model.H_NUMBERS]
## Placement forme la fiche avec sa miniature, les défenseurs concernés en dessous ; la composition se place au-dessus des défenseurs.
const ABOVE: Array[String] = [COMPOSITION]
const TITLES: Dictionary = {PLACEMENT:"Bénéficiaires avec la disposition actuelle",COMPOSITION:"Bonus avec la composition actuelle"}

const LABEL_INK := Color("e0dbbf")
const GAIN_INK := Color("d8e8cc")
const SAME_INK := Color("b1c5b9")
const CAPTION_INK := Color("d4c195")
const TARGET_INK := Color("f5cb70")

# Placement (0e146cdd) : miniature de 539 × 230 px ; à droite, compte en 21 px (doré s'il y a des bénéficiaires), condition et gain en 17 px,
# un portrait de 48 × 52 px par bénéficiaire au pas de 61 px ; légende des statistiques en 14 px à y = 248, lignes des défenseurs à partir de y = 278.
# Voisins de Formation serrée : pointillé de 4,5 px foncé puis 2,5 px doré (tirets de 6 px), sur la chaussée, sous le décor et les repères.
const PLACEMENT_HEIGHT := 234.0
const PLACEMENT_MAP := Rect2(0,0,539,230)
const PLACEMENT_COUNT := Rect2(561,4,426,31)
const PLACEMENT_RULE := Rect2(561,44,426,25)
const PLACEMENT_GAIN := Rect2(561,79,426,25)
const PLACEMENT_PORTRAIT := Rect2(561,131,48,52)
const SHEET_RIGHT := 994.0 # bord droit utile de la fiche
const PLACEMENT_STEP := 61.0
const STATS_CAPTION := Rect2(0,248,990,24)
const STATS_CAPTION_TEXT := "Statistiques des défenseurs concernés"
const STATS_TOP := 278.0
const NOBODY := "Aucun défenseur concerné"
const SOMEBODY := "%d défenseur%s en doré"
const LINK_EDGE := Color("172722")
const LINK_WIDTHS: Array[float] = [4.5,2.5]
const LINK_DASH := 6.0

# Composition (743c0097) : dégâts 24 px et repère 16 px en (14, 12), compte en 20 px, gain en 20 px (gris s'il est nul), règle en 15 px ;
# groupes de 70 px de haut à y = 72, larges de 14 px plus 48 px par portrait (103 px au moins), 11 px entre eux ; portraits de 42 × 49 px au pas de 48 px.
# Armée variée : un portrait de niveau 1 par type et « ×N » en 16 px. 157 px réservés au-dessus des défenseurs.
const COMPOSITION_HEIGHT := 142.0
const COMPOSITION_SPACE := 157.0
const COMPOSITION_ICON := Rect2(0,0,24,24)
const COMPOSITION_MARK := Rect2(14,12,16,16)
const COMPOSITION_COUNT := Rect2(43,1,349,29)
const COMPOSITION_GAIN := Rect2(400,1,440,29)
const COMPOSITION_RULE := Rect2(43,36,760,25)
const GROUP_TOP := 72.0
const GROUP_HEIGHT := 70.0
const GROUP_GAP := 11.0
const GROUP_MIN := 103.0
const GROUP_MARGIN := 14.0
const GROUP_FILL := "1f3128"
const GROUP_EDGE := "536b55"
const GROUP_PORTRAIT := Rect2(7,9,42,49)
const GROUP_STEP := 48.0
const GROUP_TIMES := Rect2(56,24,42,25)
const NONE_DEPLOYED := Rect2(0,82,930,26)
const NONE_DEPLOYED_TEXT := "Aucun défenseur déployé"
## Ce que compte chaque bonus : libellé et repère 16 px.
const STORIES: Dictionary = {Model.B_MIXED:["Types de défenseurs déployés","si_varies_16"],Model.H_DOCTRINE:["Familles déployées","si_famille_unique_16"],Model.H_NUMBERS:["Défenseurs déployés","si_nombre_16"]}
const DOCTRINE_RULE := "Une seule famille requise"

## Miniature avec les voisins de Formation serrée reliés : tracés dans l'accroche de `campaign_miniature.gd`, avant les pièces de décor.
class LinkMap extends Miniature:
	var links: Array[Vector2i] = []

	## Traits des liens dans l'ordre du dessin, pour chaque lien le pointillé foncé puis le doré : [départ, arrivée, teinte, épaisseur].
	func strokes(layout: Dictionary) -> Array:
		var result: Array = []
		for link in links:
			if link.x >= layout.slots.size() or link.y >= layout.slots.size(): continue
			result.append([layout.slots[link.x],layout.slots[link.y],LINK_EDGE,LINK_WIDTHS[0]])
			result.append([layout.slots[link.x],layout.slots[link.y],TARGET_INK,LINK_WIDTHS[1]])
		return result

	func _draw_route_marks(layout: Dictionary) -> void:
		for stroke in strokes(layout): draw_dashed_line(stroke[0],stroke[1],stroke[2],stroke[3],LINK_DASH,true,true)

## Valeurs de l'aperçu de l'offre `code`, lues sur le modèle ; {} pour les autres offres.
static func facts(code: int, model: RefCounted) -> Dictionary:
	if code in PLACEMENT_CODES: return placement_facts(code,model)
	if code in COMPOSITION_CODES: return composition_facts(code,model)
	return {}

## Formation serrée et Francs-tireurs : bénéficiaires du déploiement actuel, voisins reliés, distance de la condition et gains de la règle.
static func placement_facts(code: int, model: RefCounted) -> Dictionary:
	var tight: bool = code == Model.B_TIGHT
	var occupied: Array[int] = []
	for slot in range(model.defenders.size()):
		if not model.defenders[slot].is_empty(): occupied.append(slot)
	var targets: Array[int] = model.bonus_beneficiaries(code)
	var units: Array[Dictionary] = []
	for slot in targets: units.append(OfferMaps.unit_of(model.defenders[slot],slot,int(model.defenders[slot].level)))
	var links: Array[Vector2i] = []
	if tight:
		for first in range(targets.size()):
			for second in range(first+1,targets.size()):
				if model.slots[targets[first]].distance_to(model.slots[targets[second]]) <= Model.TIGHT_REACH+Model.EPS: links.append(Vector2i(targets[first],targets[second]))
	return {"kind":PLACEMENT,"tight":tight,"map":str(model.map_definition.get("id","")),"faction":int(model.faction),"occupied":occupied,"targets":targets,"units":units,"links":links,
		"reach":Model.TIGHT_REACH if tight else Model.LONE_REACH,"gain":roundi(100.0*(Model.TIGHT_BONUS if tight else Model.LONE_BONUS)),"range":0.0 if tight else Model.LONE_RANGE}

## Armée variée, Doctrine unique et Supériorité numérique : groupes comptés (types, familles ou défenseurs, dans l'ordre des emplacements),
## gain actuel lu sur la règle du combat et rappel de la règle.
static func composition_facts(code: int, model: RefCounted) -> Dictionary:
	var keys: Array[int] = []
	var groups: Array = []
	var gain: int = 0
	var measured: bool = false
	for slot in range(model.defenders.size()):
		var unit: Dictionary = model.defenders[slot]
		if unit.is_empty(): continue
		if not measured:
			gain = roundi(100.0*float(model._extra_bonus_effects(slot,unit,int(unit.level),[code]).common))
			measured = true
		var key: int = Model.family(int(unit.type)) if code == Model.H_DOCTRINE else slot if code == Model.H_NUMBERS else int(unit.type)
		if key not in keys:
			keys.append(key)
			groups.append([])
		groups[keys.find(key)].append(OfferMaps.unit_of(unit,slot,int(unit.level)))
	var rule: String = DOCTRINE_RULE
	if code == Model.B_MIXED: rule = "+%d %% par type · +%d %% maximum" % [roundi(100.0*Model.MIXED_STEP),roundi(100.0*Model.MIXED_STEP*Model.MIXED_TYPES)]
	if code == Model.H_NUMBERS: rule = "+%d %% par défenseur" % roundi(100.0*float(model.hv("numbers")))
	return {"kind":COMPOSITION,"code":code,"groups":groups,"gain":gain,"collapsed":code == Model.B_MIXED,"story":STORIES[code][0],"mark":STORIES[code][1],"rule":rule}

## Distance ou portée en français : « 3 », « 4,2 », « 0,5 ».
static func decimal(value: float) -> String:
	if is_equal_approx(value,roundf(value)): return "%d" % roundi(value)
	return ("%.1f" % value).replace(".",",")

## Écart entre deux portraits : resserré au-delà de six bénéficiaires, pour rester dans la fiche.
static func placement_step(count: int) -> float:
	return PLACEMENT_STEP if count <= 6 else floorf((SHEET_RIGHT-PLACEMENT_PORTRAIT.end.x)/(count-1))

## Placement : miniature, compte, condition, gain et portraits ; rend le haut des lignes des défenseurs (0 sans bénéficiaire : rien en dessous).
static func placement(sheet: Control, values: Dictionary) -> float:
	var map := LinkMap.new()
	map.position = PLACEMENT_MAP.position
	map.size = PLACEMENT_MAP.size
	map.faction = int(values.faction)
	map.links.assign(values.links)
	sheet.add_child(map)
	map.show_map(str(values.map))
	var layout: Dictionary = map.geometry()
	if not layout.is_empty():
		for slot in values.occupied:
			if slot < layout.slots.size(): OfferMaps.mark(map,layout.slots[slot],slot in values.targets)
	var count: int = values.targets.size()
	var tight: bool = bool(values.tight)
	Parts.label(sheet,NOBODY if count == 0 else SOMEBODY % [count,"s" if count > 1 else ""],PLACEMENT_COUNT.position,PLACEMENT_COUNT.size,21,TARGET_INK if count > 0 else SAME_INK)
	Parts.label(sheet,("Voisin à %s ou moins" if tight else "Aucun voisin à %s ou moins") % decimal(float(values.reach)),PLACEMENT_RULE.position,PLACEMENT_RULE.size,17,LABEL_INK)
	var gain: String = "+%d %% de dégâts" % int(values.gain)
	if float(values.range) > 0.0: gain += " · +%s de portée" % decimal(float(values.range))
	Parts.label(sheet,gain,PLACEMENT_GAIN.position,PLACEMENT_GAIN.size,17,GAIN_INK)
	var step: float = placement_step(count)
	for rank in range(count):
		OfferMaps.portrait(sheet,Rect2(PLACEMENT_PORTRAIT.position+Vector2(step*rank,0),PLACEMENT_PORTRAIT.size),values.units[rank])
	if count == 0: return 0.0
	Parts.label(sheet,STATS_CAPTION_TEXT,STATS_CAPTION.position,STATS_CAPTION.size,14,CAPTION_INK)
	return STATS_TOP

## Composition, à `top` dans la fiche : en-tête, gain, règle et groupes de portraits, ou « Aucun défenseur déployé ».
static func composition(sheet: Control, values: Dictionary, top: float) -> void:
	var at := Vector2(0,top)
	Parts.picture(sheet,Rect2(COMPOSITION_ICON.position+at,COMPOSITION_ICON.size),Portraits.icon("degats_24"))
	Parts.picture(sheet,Rect2(COMPOSITION_MARK.position+at,COMPOSITION_MARK.size),Portraits.icon(str(values.mark)))
	var groups: Array = values.groups
	Parts.label(sheet,"%s · %d" % [str(values.story),groups.size()],COMPOSITION_COUNT.position+at,COMPOSITION_COUNT.size,20,LABEL_INK)
	var gain: int = int(values.gain)
	Parts.label(sheet,"+%d %% aux dégâts" % gain,COMPOSITION_GAIN.position+at,COMPOSITION_GAIN.size,20,GAIN_INK if gain > 0 else SAME_INK)
	Parts.label(sheet,str(values.rule),COMPOSITION_RULE.position+at,COMPOSITION_RULE.size,15,SAME_INK)
	var x: float = 0.0
	for units in groups:
		x += group(sheet,Vector2(x,top+GROUP_TOP),units,bool(values.collapsed))+GROUP_GAP
	if groups.is_empty(): Parts.label(sheet,NONE_DEPLOYED_TEXT,NONE_DEPLOYED.position+at,NONE_DEPLOYED.size,16,SAME_INK)

## Un groupe : cadre, portraits (un seul de niveau 1 et « ×N » pour Armée variée) ; rend sa largeur.
static func group(sheet: Control, at: Vector2, units: Array, collapsed: bool) -> float:
	var shown: int = 1 if collapsed else units.size()
	var width: float = maxf(GROUP_MIN,GROUP_MARGIN+GROUP_STEP*shown)
	var box: Panel = OfferMaps.panel(sheet,Rect2(at,Vector2(width,GROUP_HEIGHT)),GROUP_FILL,GROUP_EDGE)
	for rank in range(shown):
		var unit: Dictionary = units[rank]
		var face: Dictionary = {"type":unit.type,"level":1,"branch":-1} if collapsed else unit
		OfferMaps.portrait(box,Rect2(GROUP_PORTRAIT.position+Vector2(GROUP_STEP*rank,0),GROUP_PORTRAIT.size),face)
	if collapsed and units.size() > 1: Parts.label(box,"×%d" % units.size(),GROUP_TIMES.position,GROUP_TIMES.size,16,CAPTION_INK)
	return width
