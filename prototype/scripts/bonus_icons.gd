extends RefCounted
## Pictogrammes des bonus (v0.297) : lot 5C de Codex, validé pour le prototype par le porteur le 2 décembre 2026, et ses deux maquettes de branchement
## acceptées le 3 décembre 2026 (offres de bonus et bonus acquis). Le pictogramme principal repère l'effet, la pastille de 16 px précise la condition,
## la flèche vers le bas (pastille « si_malus ») marque la statistique réduite d'une contrepartie. Les chiffres, seuils et règles restent dans le texte de la carte.
const Portraits = preload("res://scripts/portraits.gd")
const BonusIcons = preload("res://scripts/bonus_icons.gd") # pour la classe Strip ci-dessous

## Associations de `design/icones_interface.json` (manifeste de Codex), recopiées ici parce que le dossier `design/` n'est pas exporté ;
## `test_bonus_icons_v297.gd` vérifie qu'elles restent identiques. Pour chaque code : effets, contreparties, condition (vide s'il n'y en a pas).
const ENTRIES: Dictionary = {
	"R-01": [["degats"], [], ""], # Armes affûtées
	"R-02": [["cadence"], [], ""], # Exercice de tir
	"R-03": [["portee"], [], ""], # Postes d’observation
	"R-04": [["explosion"], [], ""], # Éclats meurtriers
	"R-05": [["rayon"], [], ""], # Propagation
	"R-06": [["degats"], [], "tir_direct"], # Impacts appuyés
	"R-07": [["degats"], [], "niveau_bas"], # Recrues aguerries
	"R-08": [["degats"], [], "niveau_haut"], # Vétérans
	"R-09": [["forteresse"], [], ""], # Maçonnerie renforcée
	"R-10": [["prix_amelioration"], [], ""], # Ateliers efficaces
	"R-11": [["prix_recrue"], [], ""], # Recrutement organisé
	"R-12": [["degats"], [], "lourds"], # Chasse aux colosses
	"R-13": [["degats"], [], "tir_rapide"], # Salves rapprochées
	"R-14": [["degats"], [], "tir_lent"], # Coups de maître
	"R-15": [["cibles"], [], ""], # Tir de barrage
	"R-16": [["brulure"], [], ""], # Sortilèges durables
	"R-17": [["degats"], [], "longue_portee"], # Vue dégagée
	"R-18": [["degats"], [], "courte_portee"], # Mêlée acharnée
	"R-19": [["soutien"], [], ""], # Soutien efficace
	"R-20": [["degats"], ["forteresse"], ""], # Pari risqué
	"R-21": [["cadence"], ["portee"], ""], # Cadence effrénée
	"R-22": [["portee"], ["degats"], ""], # Tir tendu
	"R-23": [["prix_recrue"], ["prix_amelioration"], ""], # Marché noir
	"R-24": [["forteresse"], ["degats"], ""], # Forteresse blindée
	"R-25": [["degats"], ["degats"], "niveau_haut"], # Élite sacrifiée
	"R-26": [["degats"], [], "groupes"], # Formation serrée
	"R-27": [["degats", "portee"], [], "isoles"], # Francs-tireurs
	"R-28": [["degats"], [], "varies"], # Armée variée
	"R-29": [["degats"], [], "pres_forteresse"], # Dernier rempart
	"R-30": [["degats"], [], "pres_entree"], # Embuscade
	"R-31": [["degats"], [], "indemnes"], # Premier sang
	"R-32": [["degats"], [], "blesses"], # Coup de grâce
	"R-33": [["degats"], [], "par_vague"], # Moral montant
	"R-34": [["degats"], [], "rapides"], # Chasseurs de rapides
	"R-35": [["degats"], [], "petits"], # Briseurs de hordes
	"R-36": [["butin"], [], ""], # Prime de butin
	"R-37": [["degats", "cadence"], [], ""], # Lames runiques
	"R-38": [["cibles", "explosion"], [], ""], # Écho des ricochets
	"R-39": [["brulure"], [], ""], # Malédiction tenace
	"R-40": [["ralentissement"], [], "premier_tir"], # Chausse-trappes
	"R-41": [["soin"], [], "par_vague"], # Réparations
	"R-42": [["or"], [], ""], # Trésor de guerre
	"R-43": [["or"], [], "par_vague"], # Intérêts
	"R-44": [["niveau"], [], ""], # Promotion
	"R-45": [["execution"], [], ""], # Exécution
	"R-46": [["degats"], [], "lourds"], # Tueur de géants
	"R-47": [["herse"], [], ""], # Herse
	"R-48": [["portee", "degats"], [], "longue_portee"], # Tir de couverture
	"R-49": [["degats"], [], "pv_perdus"], # Rage du désespoir
	"R-50": [["prix_recrue", "prix_amelioration"], [], ""], # Levée en masse
	"R-51": [["marque"], [], ""], # Marque du chasseur
	"R-52": [["butin"], [], ""], # Prime de guerre
	"R-53": [["dernier_souffle"], [], ""], # Dernier souffle
	"R-54": [["degats", "cadence"], [], ""], # Armée d’élite
	"R-55": [["niveau"], [], ""], # Ascension
	"R-56": [["degats"], [], "par_elimination"], # Frénésie sanguinaire
	"R-57": [["forteresse", "soin"], [], ""], # Forteresse imprenable
	"R-58": [["cibles", "rayon", "explosion"], [], ""], # Pluie de feu
	"R-59": [["or", "prix_recrue"], [], ""], # Fortune royale
	"R-60": [["ralentissement"], [], "premier_tir"], # Temps suspendu
	"H-01": [["degats"], [], "champions"], # Chasseur de champions
	"H-02": [["butin"], [], "champions"], # Prime des champions
	"H-03": [["niveau"], [], "par_vague"], # Forge ardente
	"H-04": [["sceau", "degats"], [], ""], # Sceau des anciens
	"H-05": [["ralentissement"], [], ""], # Hiver éternel
	"H-06": [["explosion_mort"], [], ""], # Charges en chaîne
	"H-07": [["degats", "portee"], [], "heros"], # Héros du rempart
	"H-08": [["degats"], [], "famille_unique"], # Doctrine unique
	"H-09": [["degats"], [], "nombre"], # Supériorité numérique
	"H-10": [["perce_armure", "degats"], [], "lourds"], # Perce-armures
	"H-11": [["herse"], [], ""], # Muraille vivante
	"H-12": [["degats"], ["forteresse"], "par_vague"], # Pacte de sang
	"H-13": [["prix_amelioration"], [], ""], # Arsenal royal
	"H-14": [["malediction"], [], "par_elimination"], # Fléau
	"H-15": [["degats"], [], "pres_forteresse"], # Dernier carré
}
## Horde, lorsque ses pictogrammes diffèrent de ceux de l'Alliance : rebonds au lieu d'explosions, malédiction au lieu de brûlure.
const HORDE_ENTRIES: Dictionary = {
	"R-04": [["rebond"], [], ""], # Éclats meurtriers
	"R-16": [["malediction"], [], ""], # Sortilèges durables
	"R-38": [["cibles", "rebond"], [], ""], # Écho des ricochets
	"R-39": [["malediction"], [], ""], # Malédiction tenace
}
## Motif sans version de 32 px : centré dans la case de l'offre à sa taille native de 24 px.
const NATIVE_24: Array[String] = ["or"]
## Pacte de sang (H-12) : la flèche sur la tour suffit, le déclenchement par vague est écrit sur la ligne de perte de PV.
const CONDITION_HIDDEN: Array[String] = ["H-12"]
## Pluie de feu (R-58) : cibles et rayon côte à côte sur la première ligne des bonus acquis, les dégâts secondaires sur la deuxième.
const SPLIT_FIRST_ROW: Array[String] = ["R-58"]
## Condition posée sur le second effet : le seuil de Perce-armures (« Lourds ») qualifie le gain de dégâts, pas le contournement des boucliers
## (maquette d2fee275 ; offres et bonus acquis alignés en v0.300, à la demande de Codex le 5 décembre 2026).
const CONDITION_ON_SECOND: Array[String] = ["H-10"]

## Rang de l'effet qui porte la pastille de condition.
static func condition_rank(code: String, faction: int) -> int:
	return 1 if code in CONDITION_ON_SECOND and entry(code,faction)[0].size() > 1 else 0

## Offres : cases de 32 px au pas de 45 px, pastille à (20, 20) dans la case de l'effet qualifié (4 px de débord à droite et en bas).
const OFFER_CELL := 32
const OFFER_STEP := 45.0
const OFFER_BADGE := Vector2(20,20)
const OFFER_HEIGHT := 36.0
## Bonus acquis : motifs de 24 px en colonne au pas de 28 px, pastille à (13, 13) ; texte décalé de 40 px, 59 px pour Pluie de feu.
const LIST_ICON := 24
const LIST_STEP := 28.0
const LIST_BADGE := Vector2(13,13)
const LIST_SPLIT := 26.0
const LIST_WIDTH := 30.0
const LIST_SPLIT_WIDTH := 53.0
const LIST_TEXT_INSET := 40.0
const LIST_SPLIT_TEXT_INSET := 59.0
const BADGE := 16

## Effets, contreparties et condition d'un bonus pour une faction (0 Alliance, 1 Horde) ; listes vides pour un code inconnu.
static func entry(code: String, faction: int) -> Array:
	if faction == 1 and HORDE_ENTRIES.has(code): return HORDE_ENTRIES[code]
	return ENTRIES.get(code,[[],[],""])

## Pastille de condition, si elle s'affiche.
static func condition_badge(code: String, faction: int) -> String:
	var condition: String = entry(code,faction)[2]
	return "" if condition.is_empty() or code in CONDITION_HIDDEN else "si_"+condition

## Images à poser, dans l'ordre de dessin : nom de fichier (sans extension) et rectangle dans la bande. La pastille de condition suit l'effet qu'elle qualifie,
## chaque contrepartie porte la flèche (lot 5C : R-08, R-17, R-25 et H-12 ; maquettes du 3 décembre 2026).
static func layout(code: String, faction: int, offer: bool) -> Array[Dictionary]:
	var pieces: Array[Dictionary] = []
	var data: Array = entry(code,faction)
	var badge: String = condition_badge(code,faction)
	var target: int = condition_rank(code,faction)
	var split: bool = not offer and code in SPLIT_FIRST_ROW
	var cursor: float = 0.0
	for rank in range(data[0].size()+data[1].size()):
		var penalty: bool = rank >= data[0].size()
		var motif: String = data[1][rank-data[0].size()] if penalty else data[0][rank]
		var mark: String = "si_malus" if penalty else badge if rank == target else ""
		if offer:
			var edge: int = LIST_ICON if motif in NATIVE_24 else OFFER_CELL
			var inset: float = float(OFFER_CELL-edge)*0.5
			pieces.append({"name":"%s_%d" % [motif,edge],"rect":Rect2(cursor+inset,inset,edge,edge)})
			if not mark.is_empty(): pieces.append({"name":mark+"_16","rect":Rect2(Vector2(cursor,0.0)+OFFER_BADGE,Vector2(BADGE,BADGE))})
			cursor += OFFER_STEP
			continue
		var point := Vector2(LIST_SPLIT,0.0) if split and rank == 1 else Vector2(0.0,cursor)
		pieces.append({"name":"%s_%d" % [motif,LIST_ICON],"rect":Rect2(point,Vector2(LIST_ICON,LIST_ICON))})
		if not mark.is_empty(): pieces.append({"name":mark+"_16","rect":Rect2(point+LIST_BADGE,Vector2(BADGE,BADGE))})
		if not split or rank != 1: cursor += LIST_STEP
	return pieces

## Fiche de chapitre héroïque (v0.299, maquette de Codex d2fee275 acceptée par le porteur le 4 décembre 2026) : motifs de 24 px en ligne au pas
## de 30 px, pastille à (12, 11) sur l'effet qualifié, seulement sans contrepartie ; la condition de Perce-armures (« Lourds ») accompagne les dégâts.
const HEROIC_STEP := 30.0
const HEROIC_BADGE := Vector2(12,11)

static func heroic_layout(code: String, faction: int) -> Array[Dictionary]:
	var pieces: Array[Dictionary] = []
	var data: Array = entry(code,faction)
	var badge: String = condition_badge(code,faction) if data[1].is_empty() else ""
	var target: int = condition_rank(code,faction)
	for rank in range(data[0].size()+data[1].size()):
		var penalty: bool = rank >= data[0].size()
		var motif: String = data[1][rank-data[0].size()] if penalty else data[0][rank]
		var point := Vector2(HEROIC_STEP*rank,0.0)
		pieces.append({"name":"%s_%d" % [motif,LIST_ICON],"rect":Rect2(point,Vector2(LIST_ICON,LIST_ICON))})
		var mark: String = "si_malus" if penalty else badge if rank == target else ""
		if not mark.is_empty(): pieces.append({"name":mark+"_16","rect":Rect2(point+HEROIC_BADGE,Vector2(BADGE,BADGE))})
	return pieces

## Premier motif d'effet d'un bonus (encart héroïque, v0.299), vide pour un code inconnu.
static func first_effect(code: String, faction: int) -> String:
	var data: Array = entry(code,faction)
	return "" if data[0].is_empty() else "%s_%d" % [data[0][0],LIST_ICON]

## Taille de la bande : largeur des cases occupées (offre) ou de la colonne (bonus acquis).
static func extent(code: String, faction: int, offer: bool) -> Vector2:
	var data: Array = entry(code,faction)
	var count: int = data[0].size()+data[1].size()
	if offer: # jusqu'au bord de la dernière case, ou de sa pastille (4 px de débord)
		var right: float = 0.0
		for piece in layout(code,faction,true): right = maxf(right,piece.rect.end.x)
		return Vector2(right,OFFER_HEIGHT)
	var split: bool = code in SPLIT_FIRST_ROW
	var rows: int = count-1 if split and count > 1 else count
	return Vector2(LIST_SPLIT_WIDTH if split else LIST_WIDTH,LIST_STEP*rows+1.0 if rows > 0 else 0.0)

## Décalage du texte d'un bonus acquis vers la droite, pour laisser la place à la colonne.
# États des bonus acquis (v0.305) : maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026 : Dernier souffle (e999b439),
# protections de la forteresse (408e6724), versements d'or (6ad58132), états avec les pictogrammes intégrés (a9f28ece) et états dans les fiches (001bbdc7).
# Dans la liste, cadre de 22 px à 5 px au-dessus du bouton de détail, sans pictogramme (la colonne de la carte le montre déjà) ; dans la fiche,
# à 16 px après le titre, avec le pictogramme de l'effet à 16 px. Losanges de 10 px au pas de 13 px : plein = protection encore disponible.
const STATE_CODES: Array[String] = ["R-47","H-11","R-53"] # Herse, Muraille vivante, Dernier souffle
const STATE_ICONS: Dictionary = {"R-47":"herse_24","H-11":"forteresse_16","R-53":"dernier_souffle_24"}
const STATE_HEIGHT := 22.0
const STATE_ABOVE_BUTTON := 27.0 # cadre de 22 px, 5 px au-dessus du bouton de détail
const STATE_TITLE_GAP := 16.0 # après la fin du titre de la fiche
const STATE_TITLE_DROP := 9.0
const DIAMOND_STEP := 13.0
const DIAMOND_LIST_X := 11.0 # centre du premier losange, liste
const DIAMOND_DETAIL_X := 28.0 # centre du premier losange, fiche (après le pictogramme)
const LAST_STAND_LIST_WIDTH := 90.0
const LAST_STAND_DETAIL_WIDTH := 102.0
const PAID_GOLD := "%d or versés" # première ligne de l'effet de Trésor de guerre (R-42) et de Fortune royale (R-59) acquis

## État d'un bonus acquis à repère, vide pour les autres : protections {total, remaining} ou Dernier souffle {used}. Même source que le compteur
## de combat proposé par Codex : la Herse est disponible si `gate_wave` diffère de la vague affichée ; la Muraille retire `wall_blocked` de
## `hv("wall")` si `wall_wave` est la vague affichée ; entre deux vagues, la vague affichée est la suivante. Lecture seule.
static func acquired_state(code: String, model: RefCounted) -> Dictionary:
	var wave: int = int(model.wave)+int(model.phase == "finished")
	if code == "R-47":
		return {"total":1,"remaining":int(int(model.gate_wave) != wave)}
	if code == "H-11":
		var capacity: int = int(model.hv("wall"))
		return {"total":capacity,"remaining":maxi(0,capacity-(int(model.wall_blocked) if int(model.wall_wave) == wave else 0))}
	if code == "R-53":
		return {"used":bool(model.last_stand_used)}
	return {}

## Texte du survol d'un repère d'état.
static func state_tooltip(state: Dictionary) -> String:
	if state.has("used"): return "Dernier souffle utilisé dans cette mission." if state.used else "Dernier souffle disponible dans cette mission."
	return "Protections restantes : %d / %d · Réserve par vague." % [state.remaining,state.total]

## Largeur du repère : losanges ou libellé, et la place du pictogramme dans la fiche.
static func state_width(state: Dictionary, detail: bool) -> float:
	if state.has("used"): return LAST_STAND_DETAIL_WIDTH if detail else LAST_STAND_LIST_WIDTH
	return (29.0 if detail else 10.0)+DIAMOND_STEP*int(state.total)

static func text_inset(code: String) -> float:
	return LIST_SPLIT_TEXT_INSET if code in SPLIT_FIRST_ROW else LIST_TEXT_INSET

## Bande dessinée dans une carte de bonus ; elle disparaît avec la carte à l'ouverture du détail. Ne capte pas la souris.
class Strip extends Control:
	var code: String = ""
	var faction: int = -1
	var offer: bool = true
	var pieces: Array[Dictionary] = []

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE;focus_mode = Control.FOCUS_NONE

	## Appelé à chaque image tant que le panneau est ouvert : rien à refaire sans changement.
	func show_bonus(key: String, side: int, in_offer: bool) -> void:
		if key == code and side == faction and in_offer == offer: return
		code = key;faction = side;offer = in_offer
		pieces = BonusIcons.layout(key,side,in_offer)
		size = BonusIcons.extent(key,side,in_offer)
		queue_redraw()

	## Noms des images posées, dans l'ordre de dessin.
	func names() -> Array[String]:
		var result: Array[String] = []
		for piece in pieces: result.append(str(piece.name))
		return result

	func _draw() -> void:
		for piece in pieces:
			var picture: Texture2D = Portraits.icon(piece.name)
			if picture != null: draw_texture_rect(picture,piece.rect,false)

## Repère d'état d'un bonus acquis (v0.305), dans la liste ou dans la fiche. Laisse passer le clic ; le survol donne l'état en toutes lettres.
class StateChip extends Panel:
	var code: String = ""
	var state: Dictionary = {}
	var detail: bool = false

	func _init(in_detail: bool = false) -> void:
		detail = in_detail;mouse_filter = Control.MOUSE_FILTER_PASS;focus_mode = Control.FOCUS_NONE

	## Appelé à chaque image tant que le panneau est ouvert : rien à refaire sans changement.
	func show_state(key: String, value: Dictionary) -> void:
		if key == code and value == state: return
		code = key;state = value.duplicate()
		for child in get_children(): remove_child(child);child.queue_free()
		var used: bool = bool(state.used) if state.has("used") else int(state.get("remaining",0)) == 0
		var last_stand: bool = state.has("used")
		var style := StyleBoxFlat.new()
		style.bg_color = Color("292b30") if used and last_stand else Color("172e27") if used else Color("20382b")
		style.border_color = Color("76777d") if used and last_stand else Color("49665a") if used else Color("748f65")
		style.set_border_width_all(1)
		style.set_corner_radius_all(4)
		add_theme_stylebox_override("panel",style)
		size = Vector2(BonusIcons.state_width(state,detail),BonusIcons.STATE_HEIGHT)
		tooltip_text = BonusIcons.state_tooltip(state)
		accessibility_name = tooltip_text
		if detail:
			var picture := TextureRect.new()
			picture.position = Vector2(5,3)
			picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
			picture.focus_mode = Control.FOCUS_NONE
			picture.texture = Portraits.icon(BonusIcons.STATE_ICONS[key])
			picture.modulate.a = 0.6 if used else 1.0
			add_child(picture)
			picture.size = Vector2(16,16)
		if last_stand:
			var caption := Label.new()
			caption.text = "Utilisé" if used else "Disponible"
			caption.position = Vector2(27,0) if detail else Vector2(7,0)
			caption.size = Vector2(75,22) if detail else Vector2(76,22)
			caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
			caption.add_theme_font_size_override("font_size",13)
			caption.add_theme_color_override("font_color",Color("d4d1dc") if used else Color("dcebc9"))
			caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			add_child(caption)
		else:
			for cell in range(int(state.total)):
				var anchor := Vector2((BonusIcons.DIAMOND_DETAIL_X if detail else BonusIcons.DIAMOND_LIST_X)+BonusIcons.DIAMOND_STEP*cell,11)
				var ready: bool = cell < int(state.remaining)
				var shape := PackedVector2Array([anchor+Vector2(-5,0),anchor+Vector2(0,-5),anchor+Vector2(5,0),anchor+Vector2(0,5),anchor+Vector2(-5,0)])
				var polygon := Polygon2D.new()
				polygon.polygon = shape
				polygon.color = Color("c1dba3") if ready else Color("20332b")
				add_child(polygon)
				var edge := Line2D.new()
				edge.points = shape
				edge.width = 1.0
				edge.antialiased = true
				edge.default_color = Color("91ae78") if ready else Color("577066")
				add_child(edge)

	## Nombre de losanges pleins et vides, pour les tests.
	func diamonds() -> Vector2i:
		var full: int = 0;var empty: int = 0
		for child in get_children():
			if child is Polygon2D:
				if child.color == Color("c1dba3"): full += 1
				else: empty += 1
		return Vector2i(full,empty)
