extends RefCounted
## Ennemis visés et ralentis, dans le détail des offres (v0.319) : deux maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026.
## - Chasse aux colosses (R-12), Chasseurs de rapides (R-34), Briseurs de hordes (R-35) et Tueur de géants (R-46), maquette 479d1833 :
##   les ennemis prévus dans les vagues restantes que le bonus vise, chacun avec la première vague où il revient ; dégâts par défenseur conservés sous la liste pour R-12.
## - Chausse-trappes (R-40) et Temps suspendu (R-60), maquette 993e260c : durée du ralentissement au premier tir direct sur l'échelle de 8 s,
##   et l'allongement des ralentissements des défenseurs pour Temps suspendu.
## - Hiver éternel (H-05), maquette 16f48775 acceptée le 9 décembre 2026 (v0.320) : distance parcourue en 5 s par le même ennemi à vitesse de base, avec Hiver éternel dès l'entrée
##   et avec Hiver éternel et un ralentissement, aux facteurs des règles en cours.
## Rendu seulement : la prévision des vagues, les cibles et les gains sont lus sur le modèle et sur la règle du combat, sans rien changer.
## Valeurs reprises des ateliers de Codex ; libellés construits comme `_label` de `main.gd`. Habillage de prototype à confirmer.
const Model = preload("res://scripts/valley_model.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Parts = preload("res://scripts/mission_marks.gd")
const OfferMaps = preload("res://scripts/offer_maps.gd")

const TARGETS := "cibles" # liste seule, à la place du texte (R-34, R-35, R-46)
const DAMAGE_TARGETS := "cibles_et_degats" # liste au-dessus des dégâts par défenseur (R-12)
const SLOWS := "ralentissements" # frise seule, à la place du texte (R-40, R-60)
const WINTER := "hiver" # trois distances parcourues, seules, à la place du texte (H-05)
const TARGET_CODES: Array[int] = [Model.B_COLOSSUS,Model.B_FASTHUNT,Model.B_SMALLHUNT,Model.B_GIANTS]
const SLOW_CODES: Array[int] = [Model.B_CALTROPS,Model.B_STASIS]
const CODES: Array[int] = [Model.B_COLOSSUS,Model.B_FASTHUNT,Model.B_SMALLHUNT,Model.B_GIANTS,Model.B_CALTROPS,Model.B_STASIS,Model.H_WINTER]
const ALONE: Array[String] = [TARGETS,SLOWS,WINTER]
const TITLES: Dictionary = {TARGETS:"Ennemis concernés dans les vagues restantes",DAMAGE_TARGETS:"Ennemis concernés dans les vagues restantes",SLOWS:"Premier tir direct reçu · Une fois par ennemi",
	WINTER:"Distance parcourue en 5 s · Même ennemi"}
## Ennemis visés et gain de chaque bonus : ceux de la règle du combat (`_damage_with_bonuses`, `_victim_bonus`).
const CATEGORIES: Dictionary = {Model.B_COLOSSUS:Model.COLOSSUS_TYPES,Model.B_FASTHUNT:Model.FAST_ENEMY_TYPES,Model.B_SMALLHUNT:Model.SMALL_ENEMY_TYPES,Model.B_GIANTS:Model.HEAVY_ENEMY_TYPES}
const GAINS: Dictionary = {Model.B_COLOSSUS:Model.COLOSSUS_BONUS,Model.B_FASTHUNT:Model.FASTHUNT_BONUS,Model.B_SMALLHUNT:Model.SMALLHUNT_BONUS,Model.B_GIANTS:Model.GIANTS_BONUS}

const LABEL_INK := Color("e0dbbf")
const GAIN_INK := Color("d8e8cc")
const SAME_INK := Color("b1c5b9")
const CAPTION_INK := Color("d4c195")

## Cibles (479d1833) : « Dégâts +N % » en 20 px et le pictogramme des dégâts ; cartes de 315 × 55 px sur trois colonnes au pas de 331 px, rangées au pas de 61 px
## depuis y = 39 ; portrait de l'ennemi 42 × 39, nom en 16 px, « Dès la vague N » en 13 px. Sans ennemi prévu : une phrase en 16 px, 88 px de haut.
## Chasse aux colosses : « Dégâts par défenseur » en 14 px 8 px sous la liste, puis les lignes des défenseurs 40 px sous la liste.
const TARGET_HEADER := Rect2(0,0,150,29)
const TARGET_HEADER_TEXT := "Dégâts +%d %%"
const TARGET_ICON := Rect2(154,0,24,24)
const CARD_SIZE := Vector2(315,55)
const CARD_STEP := Vector2(331,61)
const CARD_TOP := 39.0
const CARD_COLUMNS := 3
const CARD_FILL := "1d3028"
const CARD_PORTRAIT := Rect2(9,8,42,39)
const CARD_NAME := Rect2(61,5,248,24)
const CARD_WAVE := Rect2(61,29,240,22)
const CARD_WAVE_TEXT := "Dès la vague %d"
const NO_TARGET := Rect2(0,50,960,24)
const NO_TARGET_TEXT := "Aucun ennemi prévu ne correspond à ce bonus."
const NO_TARGET_HEIGHT := 88.0
const DAMAGE_CAPTION_TEXT := "Dégâts par défenseur"
const DAMAGE_CAPTION_GAP := 8.0
const DAMAGE_CAPTION_SIZE := Vector2(990,24)
const DAMAGE_ROWS_GAP := 40.0

## Ralentissements (993e260c) : cadre de 652 × 116 px ; pictogramme du ralentissement et repère du premier tir ; vitesse et durée en 18 px ;
## ligne de temps de 605 px sur 8 s (la plus longue durée), remplie jusqu'à la fin de l'effet, marquée d'un trait de 3 × 17 px ; « Impact » et « Fin de cet effet » en 14 px.
## Temps suspendu : une ligne par défenseur dont le ralentissement s'allonge (portrait 40 × 44, nom et durées en 17 px), puis l'allongement en 14 px.
const SLOW_PANEL := Rect2(0,0,652,116)
const SLOW_FILL := "1d3028"
const SLOW_EDGE := "506e68"
const SLOW_ICON := Rect2(14,12,24,24)
const SLOW_BADGE := Rect2(28,26,16,16)
const SLOW_SPEED := Rect2(53,12,320,25)
const SLOW_SPEED_TEXT := "Vitesse de l’ennemi ×%s"
const SLOW_TIME := Rect2(396,12,240,25)
const SLOW_TIME_TEXT := "%s s de ralentissement"
const SLOW_TIME_INK := Color("a7e4f0")
const TRACK := Rect2(16,54,605,9)
const TRACK_INK := Color("42564d")
const FILL_INK := Color("95d4e4")
const MARKER_SIZE := Vector2(3,17)
const MARKER_OFFSET := Vector2(-2,-4) # le trait part 2 px avant la fin du remplissage, 4 px au-dessus de la ligne
const MARKER_INK := Color("c9f3f8")
const IMPACT := Rect2(16,78,120,23)
const IMPACT_TEXT := "Impact"
const END_TEXT := "Fin de cet effet"
const END_SIZE := Vector2(125,23)
const END_MIN_X := 115.0
const END_BACK := 90.0 # le libellé finit sous la fin de l'effet
const STRETCH_PORTRAIT := Rect2(4,133,40,44)
const STRETCH_NAME := Rect2(57,134,480,25)
const STRETCH_NAME_TEXT := "%s · %s → %s s"
const STRETCH_NOTE := Rect2(57,163,590,23)
const STRETCH_NOTE_ALONE := Rect2(0,133,590,23) # sans défenseur qui ralentit : l'allongement seul, pour les futures recrues
const STRETCH_NOTE_TEXT := "+%d %% à la durée des ralentissements de vos défenseurs"
const STRETCH_STEP := 50.0

## Hiver éternel (16f48775) : trois rangées de 929 × 49 px au pas de 59 px (fond des tuiles, bord `4b6154`) ; libellé en 17 px ; trait de 492 px pour la distance
## à vitesse de base, rempli selon le facteur de vitesse, portrait de l'ennemi au point atteint ; « Vitesse ×N » en 16 px aligné à droite ; rappel des champions Insensibles en 15 px.
const WINTER_SECONDS := 5 # durée illustrée ; le ralentissement est supposé actif pendant tout l'intervalle
const WINTER_ROW := Vector2(929,49)
const WINTER_STEP := 59.0
const WINTER_FILL := "1d3028"
const WINTER_EDGE := "4b6154"
const WINTER_CAPTIONS: Array[String] = ["Vitesse de base","Hiver éternel dès l’entrée","Hiver éternel + ralentissement"]
const WINTER_INKS: Array[Color] = [Color("b1c5b9"),Color("a7e4f0"),Color("94b6e2")]
const WINTER_CAPTION := Rect2(12,13,285,24)
const WINTER_TRAIL := Rect2(283,23,492,7)
const WINTER_PORTRAIT := Rect2(-14,-12,26,29) # placé au bout du remplissage : x = 269 + remplissage, y = 11
const WINTER_PORTRAIT_TYPE := 0 # même ennemi sur les trois rangées
const WINTER_VALUE := Rect2(791,13,124,23)
const WINTER_VALUE_TEXT := "Vitesse ×%s"
const WINTER_NOTE := Rect2(0,186,910,25)
const WINTER_NOTE_TEXT := "Hiver éternel s’applique aussi aux champions Insensibles."
const WINTER_HEIGHT := 223.0

## Valeurs de l'aperçu, lues sans rien changer ; {} pour une autre offre, ou pour les ralentissements des règles d'avant la v0.254 (ralentis à l'apparition) :
## le détail garde alors sa présentation précédente.
static func facts(code: int, model: RefCounted) -> Dictionary:
	if code in TARGET_CODES: return target_facts(code,model)
	if code in SLOW_CODES and model.rules_v254: return slow_facts(code,model)
	if code == Model.H_WINTER: return winter_facts(model)
	return {}

## Facteurs de vitesse de l'ennemi par rapport à sa vitesse de base : Hiver éternel dès l'entrée (`hv("winter")`, ×0,7, ou ×0,8 avec les règles d'avant la v0.261),
## puis avec un ralentissement temporaire (×0,6) ; le combat multiplie les deux (`_heroic_spawn`, `distance_at`).
static func winter_facts(model: RefCounted) -> Dictionary:
	var rate: float = float(model.hv("winter"))
	return {"kind":WINTER,"code":Model.H_WINTER,"faction":int(model.faction),"seconds":WINTER_SECONDS,"rates":[1.0,rate,rate*Model.SLOW_FACTOR]}

## Ennemis prévus dans les vagues restantes que le bonus vise, un par type, avec la première vague où il revient (ordre de la prévision).
static func target_facts(code: int, model: RefCounted) -> Dictionary:
	var kinds: Array = CATEGORIES[code]
	var enemies: Array[Dictionary] = []
	var seen: Array[int] = []
	for wave in range(int(model.wave)+1,Model.Campaign.WAVES.size()+1):
		for group in model.forecast_for_routes(wave).get("groups",[]):
			var type: int = int(group.type)
			if type not in kinds or type in seen: continue
			seen.append(type)
			enemies.append({"type":type,"name":str(group.name),"wave":wave})
	return {"kind":DAMAGE_TARGETS if code == Model.B_COLOSSUS else TARGETS,"code":code,"gain":roundi(100.0*float(GAINS[code])),"faction":int(model.faction),"enemies":enemies}

## Durée au premier tir direct après le choix (Temps suspendu l'emporte, comme `_trap_on_first_hit`) ; défenseurs dont le ralentissement s'allonge (`bonus_preview`).
static func slow_facts(code: int, model: RefCounted) -> Dictionary:
	var owned: Array = model.bonuses.duplicate()
	owned.append(code)
	var stasis: bool = code == Model.B_STASIS
	var units: Array[Dictionary] = []
	if stasis:
		for unit in model.bonus_preview(code).get("units",[]):
			var before: float = float(unit.before.get("slow_seconds",0.0))
			var after: float = float(unit.after.get("slow_seconds",0.0))
			if is_equal_approx(before,after): continue
			var defender: Dictionary = model.defenders[int(unit.slot)]
			var type: int = int(defender.type)
			units.append({"slot":int(unit.slot),"type":type,"level":int(defender.level),"branch":int(defender.get("branch",-1)),
				"name":str(Model.ROSTER[type].get("short_name",Model.ROSTER[type].name)),"before":before,"after":after})
	return {"kind":SLOWS,"code":code,"seconds":Model.STASIS_HIT_SECONDS if Model.B_STASIS in owned else Model.CALTROPS_HIT_SECONDS,"scale":Model.STASIS_HIT_SECONDS,
		"factor":Model.SLOW_FACTOR,"stretch":roundi(100.0*(Model.STASIS_SLOW-1.0)) if stasis else 0,"units":units}

## Nombre écrit comme `_number` de `main.gd` : deux décimales au plus, virgule.
static func number(value: float) -> String:
	return ("%.2f" % value).trim_suffix("0").trim_suffix("0").trim_suffix(".").replace(".",",")

## Aperçu seul (cibles des R-34, R-35 et R-46, ralentissements, Hiver éternel) ; rend la hauteur de la fiche.
static func draw(sheet: Control, values: Dictionary) -> float:
	match str(values.kind):
		SLOWS: return slows(sheet,values)
		WINTER: return winter(sheet,values)
	return targets(sheet,values)

## Hiver éternel : une rangée par facteur de vitesse, puis le rappel des champions Insensibles ; rend la hauteur.
static func winter(sheet: Control, values: Dictionary) -> float:
	var rates: Array = values.rates
	for rank in range(rates.size()):
		var rate: float = float(rates[rank])
		var box: Panel = OfferMaps.panel(sheet,Rect2(Vector2(0,WINTER_STEP*rank),WINTER_ROW),WINTER_FILL,WINTER_EDGE)
		Parts.label(box,WINTER_CAPTIONS[rank],WINTER_CAPTION.position,WINTER_CAPTION.size,17,LABEL_INK)
		strip(box,WINTER_TRAIL,TRACK_INK)
		var filled: ColorRect = strip(box,Rect2(WINTER_TRAIL.position,Vector2(roundf(WINTER_TRAIL.size.x*rate),WINTER_TRAIL.size.y)),WINTER_INKS[rank])
		Parts.picture(box,Rect2(WINTER_TRAIL.position+Vector2(filled.size.x,0)+WINTER_PORTRAIT.position,WINTER_PORTRAIT.size),Portraits.enemy(WINTER_PORTRAIT_TYPE,int(values.faction)))
		var value: Label = Parts.label(box,WINTER_VALUE_TEXT % number(rate),WINTER_VALUE.position,WINTER_VALUE.size,16,WINTER_INKS[rank])
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	Parts.label(sheet,WINTER_NOTE_TEXT,WINTER_NOTE.position,WINTER_NOTE.size,15,SAME_INK)
	return WINTER_HEIGHT

## Liste des ennemis visés, à partir de y = 0 ; rend sa hauteur.
static func targets(sheet: Control, values: Dictionary) -> float:
	Parts.label(sheet,TARGET_HEADER_TEXT % int(values.gain),TARGET_HEADER.position,TARGET_HEADER.size,20,GAIN_INK)
	Parts.picture(sheet,TARGET_ICON,Portraits.icon("degats_24"))
	var enemies: Array = values.enemies
	if enemies.is_empty():
		Parts.label(sheet,NO_TARGET_TEXT,NO_TARGET.position,NO_TARGET.size,16,SAME_INK)
		return NO_TARGET_HEIGHT
	for rank in range(enemies.size()):
		var enemy: Dictionary = enemies[rank]
		var card: Panel = OfferMaps.panel(sheet,Rect2(Vector2(CARD_STEP.x*(rank%CARD_COLUMNS),CARD_TOP+CARD_STEP.y*(rank/CARD_COLUMNS)),CARD_SIZE),CARD_FILL)
		Parts.picture(card,CARD_PORTRAIT,Portraits.enemy(int(enemy.type),int(values.faction)))
		Parts.label(card,str(enemy.name),CARD_NAME.position,CARD_NAME.size,16,LABEL_INK)
		Parts.label(card,CARD_WAVE_TEXT % int(enemy.wave),CARD_WAVE.position,CARD_WAVE.size,13,SAME_INK)
	return CARD_TOP+CARD_STEP.y*ceili(enemies.size()/float(CARD_COLUMNS))

## Chasse aux colosses : la liste en tête de la fiche, puis « Dégâts par défenseur » ; rend la position des lignes des défenseurs (ou du reste du texte).
static func damage_targets(sheet: Control, values: Dictionary) -> float:
	var height: float = targets(sheet,values)
	Parts.label(sheet,DAMAGE_CAPTION_TEXT,Vector2(0,height+DAMAGE_CAPTION_GAP),DAMAGE_CAPTION_SIZE,14,CAPTION_INK)
	return height+DAMAGE_ROWS_GAP

## Frise du ralentissement au premier tir, et pour Temps suspendu l'allongement des ralentissements des défenseurs ; rend la hauteur.
static func slows(sheet: Control, values: Dictionary) -> float:
	var box: Panel = OfferMaps.panel(sheet,SLOW_PANEL,SLOW_FILL,SLOW_EDGE)
	Parts.picture(box,SLOW_ICON,Portraits.icon("ralentissement_24"))
	Parts.picture(box,SLOW_BADGE,Portraits.icon("si_premier_tir_16"))
	Parts.label(box,SLOW_SPEED_TEXT % number(float(values.factor)),SLOW_SPEED.position,SLOW_SPEED.size,18,GAIN_INK)
	var time: Label = Parts.label(box,SLOW_TIME_TEXT % number(float(values.seconds)),SLOW_TIME.position,SLOW_TIME.size,18,SLOW_TIME_INK)
	time.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var filled: float = roundf(TRACK.size.x*float(values.seconds)/float(values.scale))
	strip(box,TRACK,TRACK_INK)
	strip(box,Rect2(TRACK.position,Vector2(filled,TRACK.size.y)),FILL_INK)
	strip(box,Rect2(TRACK.position+Vector2(filled,0)+MARKER_OFFSET,MARKER_SIZE),MARKER_INK)
	Parts.label(box,IMPACT_TEXT,IMPACT.position,IMPACT.size,14,SAME_INK)
	Parts.label(box,END_TEXT,Vector2(maxf(END_MIN_X,TRACK.position.x+filled-END_BACK),IMPACT.position.y),END_SIZE,14,SAME_INK)
	if int(values.code) != Model.B_STASIS: return SLOW_PANEL.size.y
	var units: Array = values.units
	var note: String = STRETCH_NOTE_TEXT % int(values.stretch)
	if units.is_empty():
		Parts.label(sheet,note,STRETCH_NOTE_ALONE.position,STRETCH_NOTE_ALONE.size,14,SAME_INK)
		return STRETCH_NOTE_ALONE.end.y
	for rank in range(units.size()):
		var unit: Dictionary = units[rank]
		var portrait := Portraits.Portrait.new(Rect2(STRETCH_PORTRAIT.position+Vector2(0,STRETCH_STEP*rank),STRETCH_PORTRAIT.size))
		sheet.add_child(portrait)
		Portraits.show_unit(portrait,int(unit.type),int(unit.level),int(unit.branch))
		Parts.label(sheet,STRETCH_NAME_TEXT % [unit.name,number(float(unit.before)),number(float(unit.after))],STRETCH_NAME.position+Vector2(0,STRETCH_STEP*rank),STRETCH_NAME.size,17,LABEL_INK)
	var last: float = STRETCH_STEP*(units.size()-1)
	Parts.label(sheet,note,STRETCH_NOTE.position+Vector2(0,last),STRETCH_NOTE.size,14,SAME_INK)
	return STRETCH_NOTE.end.y+last

## Bande de couleur de la frise.
static func strip(parent: Control, area: Rect2, ink: Color) -> ColorRect:
	var result := ColorRect.new()
	result.color = ink
	result.position = area.position
	result.size = area.size
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(result)
	return result
