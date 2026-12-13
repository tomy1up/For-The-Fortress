extends RefCounted
## Sceau des anciens (H-04) dans le détail des offres (v0.322) : maquette 450658d4 de Codex, acceptée pour le prototype par le porteur le 10 décembre 2026.
## « Effets du Sceau sur la mission » : jusqu'à trois cadres de 307 × 115 px au pas de 326 px, dans cet ordre :
## - l'affixe rappelé, « Affixe rappelé annulé » ;
## - l'attaquant rappelé, ses PV à l'apparition avant mutation (champion), avant → après le facteur du Sceau ;
## - « Vos défenseurs » et le gain de dégâts, seulement s'il existe (aucun avec les règles d'avant la v0.261).
## Puis l'affixe du biome, « toujours actif », et les lignes des dégâts par défenseur, 169 px sous le haut (130 sans affixe du biome).
## Une mission peut n'avoir qu'un rappel d'attaquant ou qu'un rappel d'affixe : seuls les cadres utiles se suivent, à partir de la gauche.
## Rendu seulement : rappels, PV, facteur de PV et gain sont lus sur le modèle (`scaled_enemy_hp`, `hv`), comme le combat (`_heroic_spawn`,
## `_damage_with_bonuses`), sans rien changer. Valeurs reprises de l'atelier de Codex ; libellés construits comme `_label` de `main.gd`.
const Model = preload("res://scripts/valley_model.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Parts = preload("res://scripts/mission_marks.gd")
const OfferMaps = preload("res://scripts/offer_maps.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")

const SEAL := "sceau"
const CODES: Array[int] = [Model.H_SEAL]
const TITLE := "Effets du Sceau sur la mission"
## Cadre : fond, bord de 1 px et coins de 4 px ; pictogramme de 32 px, titre en 16 px, résultat en 18 px, précision en 14 px.
const TILE := Vector2(307,115)
const TILE_STEP := 326.0
const TILE_FILL := "1d3028"
const TILE_EDGE := "60765b"
const TILE_ICON := Rect2(11,10,32,32)
const TILE_TITLE := Rect2(53,13,242,25)
const TILE_TITLE_FONT := 16
const TILE_RESULT := Rect2(12,54,285,27)
const TILE_RESULT_FONT := 18
const TILE_DETAIL := Rect2(12,83,285,23)
const TILE_DETAIL_FONT := 14
const TITLE_INK := Color("d4c195")
const RESULT_INK := Color("d8e8cc")
const DETAIL_INK := Color("b1c5b9")
const AFFIX_RESULT := "Affixe rappelé annulé"
const ATTACKER_RESULT := "%d → %d PV"
const ATTACKER_DETAIL := "Attaquant rappelé · PV avant mutation"
const DEFENDERS_TITLE := "Vos défenseurs"
const DEFENDERS_ICON := "degats_32" # dessin natif à 32 px (v0.323, choix de Codex 8128dd95, accepté par le porteur le 12 décembre 2026)
const DEFENDERS_RESULT := "+%d %% aux dégâts"
const DEFENDERS_DETAIL := "Dès le choix"
## Affixe du biome sous les cadres : pictogramme de 24 px, texte en 15 px.
const NATIVE_ICON := Rect2(0,131,24,24)
const NATIVE_TEXT := Rect2(35,132,940,23)
const NATIVE_FONT := 15
const NATIVE_CAPTION := "%s · Affixe du biome toujours actif"
## Haut des lignes des défenseurs, avec et sans affixe du biome ; hauteur minimale de la fiche.
const ROWS_TOP := 169.0
const ROWS_TOP_WITHOUT_NATIVE := 130.0
const HEIGHT := 196.0

## Valeurs de l'aperçu, lues sans rien changer ; {} pour une autre offre.
## PV de l'attaquant rappelé : à l'apparition dans cette mission (`make_enemy`), puis multipliés par le facteur du Sceau (`hv("seal_hp")`, ×0,4, ou ×0,6
## avec les règles d'avant la v0.261) ; arrondis à l'affichage seulement. Gain des défenseurs : `hv("seal_damage")` (+15 %, ou rien avant la v0.261).
static func facts(code: int, model: RefCounted) -> Dictionary:
	if code not in CODES: return {}
	var type: int = -1 if model.recalled_attackers.is_empty() else int(model.recalled_attackers[0][1])
	var before: float = 0.0 if type < 0 else Model.scaled_enemy_hp(type,int(model.enemy_hp_percent))
	return {"kind":SEAL,"code":code,"faction":int(model.faction),"affix":str(model.recalled_affix.get("id","")),"native":str(model.combat_affix.get("id","")),
		"attacker":type,"hp_before":before,"hp_after":before*float(model.hv("seal_hp")),"gain":roundi(100.0*float(model.hv("seal_damage")))}

## PV écrits dans le cadre de l'attaquant : entiers, au moins 1.
static func shown_hp(value: float) -> int:
	return maxi(1,roundi(value))

## Cadres puis affixe du biome ; rend le haut des lignes des défenseurs.
static func draw(sheet: Control, values: Dictionary) -> float:
	var x: float = 0.0
	var affix: String = str(values.affix)
	if not affix.is_empty():
		tile(sheet,x,str(Catalogue.AFFIX_NAMES.get(affix,"")),Portraits.affix(affix),AFFIX_RESULT,"")
		x += TILE_STEP
	var type: int = int(values.attacker)
	if type >= 0:
		tile(sheet,x,str(Model.Enemies.for_profile(type,int(values.faction)).name),Portraits.enemy(type,int(values.faction)),
			ATTACKER_RESULT % [shown_hp(float(values.hp_before)),shown_hp(float(values.hp_after))],ATTACKER_DETAIL)
		x += TILE_STEP
	if int(values.gain) > 0:
		tile(sheet,x,DEFENDERS_TITLE,Portraits.icon(DEFENDERS_ICON),DEFENDERS_RESULT % int(values.gain),DEFENDERS_DETAIL)
	var native: String = str(values.native)
	if native.is_empty(): return ROWS_TOP_WITHOUT_NATIVE
	Parts.picture(sheet,NATIVE_ICON,Portraits.affix(native))
	Parts.label(sheet,NATIVE_CAPTION % str(Catalogue.AFFIX_NAMES.get(native,"")),NATIVE_TEXT.position,NATIVE_TEXT.size,NATIVE_FONT,DETAIL_INK)
	return ROWS_TOP

## Un cadre : pictogramme, titre, résultat et précision (absente pour l'affixe rappelé).
static func tile(sheet: Control, x: float, title: String, icon: Texture2D, result: String, detail: String) -> Panel:
	var box: Panel = OfferMaps.panel(sheet,Rect2(Vector2(x,0),TILE),TILE_FILL,TILE_EDGE)
	Parts.picture(box,TILE_ICON,icon)
	Parts.label(box,title,TILE_TITLE.position,TILE_TITLE.size,TILE_TITLE_FONT,TITLE_INK)
	Parts.label(box,result,TILE_RESULT.position,TILE_RESULT.size,TILE_RESULT_FONT,RESULT_INK)
	if not detail.is_empty(): Parts.label(box,detail,TILE_DETAIL.position,TILE_DETAIL.size,TILE_DETAIL_FONT,DETAIL_INK)
	return box
