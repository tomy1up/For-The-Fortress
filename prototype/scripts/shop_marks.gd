extends RefCounted
## Repères de la boutique (v0.302, seconde moitié du lot 5 « Boutique et talents ») : maquettes de Codex acceptées par le porteur pour le
## prototype le 3 décembre 2026, états des recrues (d44c12ec) et avantages et compromis du comparatif (1980a4b5). Réglages recopiés des
## scripts de maquette de Codex ; icônes des lots 5A et 5B. Habillage de prototype : le porteur juge sur la version publiée.
## L'affichage ne modifie jamais le profil.

const ShopMarks = preload("res://scripts/shop_marks.gd") # pour les classes ci-dessous
const TalentMarks = preload("res://scripts/talent_marks.gd")
const Model = preload("res://scripts/valley_model.gd")
const MapView = preload("res://scripts/valley_view.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")

## Motifs des lots 5A et 5B, à leur taille native.
const ICONS: Dictionary = {
	"possedee_24":preload("res://assets/ui/icons/possedee_24.png"),"choisie_24":preload("res://assets/ui/icons/choisie_24.png"),
	"heroique_16":preload("res://assets/ui/icons/heroique_16.png"),"po_16":preload("res://assets/ui/icons/po_16.png"),
	"or_16":preload("res://assets/ui/icons/or_16.png"),"degats_16":preload("res://assets/ui/icons/degats_16.png"),
	"cadence_16":preload("res://assets/ui/icons/cadence_16.png"),"portee_16":preload("res://assets/ui/icons/portee_16.png"),
	"rebond_16":preload("res://assets/ui/icons/rebond_16.png"),"explosion_16":preload("res://assets/ui/icons/explosion_16.png"),
	"cibles_16":preload("res://assets/ui/icons/cibles_16.png"),"rayon_16":preload("res://assets/ui/icons/rayon_16.png"),
	"brulure_16":preload("res://assets/ui/icons/brulure_16.png"),"malediction_16":preload("res://assets/ui/icons/malediction_16.png")}
const LOCK := "lock" # cadenas fermé, tracé par le jeu
const LOCK_INK := Color("e2be86")

## Dessin en liste : celles de `TalentMarks.paint`, plus ["box", rectangle, fond, filet, arrondi, épaisseur du filet].
static func paint(canvas: CanvasItem, plan: Array) -> void:
	for step in plan:
		if step[0] == "box":
			var frame := StyleBoxFlat.new();frame.set_corner_radius_all(step[4]);frame.set_border_width_all(step[5])
			frame.bg_color = step[2];frame.border_color = step[3];canvas.draw_style_box(frame,step[1])
		else: TalentMarks.paint(canvas,[step])

## Cadenas fermé de 16 px : anse, deux montants, corps et trou de serrure.
static func lock_plan() -> Array:
	return [["arc",Vector2(8,7),3.2,PI,TAU,12,LOCK_INK,1.5,true],["line",Vector2(4.8,7),Vector2(4.8,8.5),LOCK_INK,1.5,true],
		["line",Vector2(11.2,7),Vector2(11.2,8.5),LOCK_INK,1.5,true],["rect",Rect2(3.2,8,9.6,6),LOCK_INK,false,1.4],
		["circle",Vector2(8,11),0.8,LOCK_INK,true,-1.0,false]]

## Motif décoratif, transparent à la souris : un motif des lots 5A et 5B à sa taille native, ou le cadenas fermé. Aucun si `tag` est vide.
class Mark extends Control:
	var tag: String = ""
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE;focus_mode = Control.FOCUS_NONE;visible = false
	func show_tag(value: String, at: Vector2) -> void:
		tag = value;visible = not value.is_empty();position = at
		size = Vector2.ONE*ShopMarks.width_of(value) if visible else Vector2.ZERO
		queue_redraw()
	func plan() -> Array:
		if tag.is_empty(): return []
		if tag == ShopMarks.LOCK: return ShopMarks.lock_plan()
		return [["texture",ShopMarks.ICONS[tag],Vector2.ZERO,Color.WHITE]]
	func _draw() -> void: ShopMarks.paint(self,plan())

static func width_of(tag: String) -> int: return 24 if tag.ends_with("_24") else 16

# --- États des recrues (d44c12ec) ----------------------------------------------------------------------------------------------------------
const STATUS_AREA := Rect2(24,392,544,28) # statut de la carte, comme le pose `ShopScreen._ready`
const STATUS_INDENT := 32.0 # place réservée au motif devant le statut
const STATUS_SLOT := Vector2(24,28) # le motif est centré dans cette case
const BUY_MARK_AT := Vector2(16,13)
const CHOSEN_AT := Vector2(14,9)
const CHOSEN_INK := Color("c4e0c3") # « Option choisie », bouton inactif

## Ce que montre une carte, d'après les contrôles du profil. Priorité de la maquette : sauvegarde à vérifier, amélioration acquise, unité
## acquise, seuil de missions, puis budget. Le bouton d'amélioration montre un cadenas tant que l'Héroïque n'est pas ouvert.
static func card_state(profile: RefCounted, faction: int, card: Dictionary) -> Dictionary:
	var bank: Dictionary = profile.data.banks[faction]
	var owned: bool = bank.shop_owned.has(card.id)
	var upgraded: bool = profile.heroic_upgraded(faction,card.id)
	var state := {"status":"","status_tag":"","buy":"Débloquer · %d PO" % card.po,"buy_tag":"","chosen":bank.shop_selected == card.id and not profile.blocked}
	if owned: state.buy = "Amélioration acquise" if upgraded else "Améliorer · %d PO" % card.po
	if profile.blocked:
		state.status = "Progression indisponible";state.status_tag = LOCK
	elif upgraded:
		state.status = "+%d %% de dégâts · Héroïque et Mythique" % roundi(Model.HEROIC_UPGRADE_BONUS*100.0);state.status_tag = "heroique_16"
	elif owned:
		state.status = "Débloquée définitivement";state.status_tag = "possedee_24"
		state.buy_tag = LOCK if not Catalogue.difficulty_open(Catalogue.HEROIC,profile.campaign_statuses(faction)) else "po_16"
	else:
		if int(card.get("unlock_missions",0)) > int(profile.campaign_status(faction).completed):
			state.status = "Dès %d missions réussies" % int(card.unlock_missions);state.status_tag = LOCK
		elif not profile.shop_error(faction,card.id).is_empty():
			state.status = "PO insuffisantes";state.status_tag = "po_16"
		state.buy_tag = "po_16"
	return state

## Position du motif de statut dans la carte : centré dans sa case, au début de la ligne.
static func status_mark_at(tag: String) -> Vector2:
	var width: int = width_of(tag)
	return STATUS_AREA.position+Vector2((int(STATUS_SLOT.x)-width)/2,(int(STATUS_SLOT.y)-width)/2)

# --- Avantages et compromis du comparatif (1980a4b5) ---------------------------------------------------------------------------------------
const BENEFIT_X := 754.0
const BENEFIT_DROP := 7.0 # sous le haut de la ligne
const BENEFIT_SIZE := Vector2(18,16)
const BENEFIT_INKS: Dictionary = {true:["244338","83bda5","daf4cb"],false:["4a312e","d69988","ffcab8"]} # fond, filet, signe
const BENEFIT_TIPS: Dictionary = {true:"Avantage de l’unité de boutique",false:"Contrepartie de l’unité de boutique"}
const ROW_ICON_DROP := 7.0
const LABEL_INDENT := 24.0 # retrait du libellé derrière son pictogramme
const NOTE_ICON_DROP := 3.0

## Pastille de 18 × 16 px : + si l'unité de boutique y gagne, − si c'est une contrepartie. Le sens est rappelé au survol.
class Benefit extends Control:
	var good: bool = false
	func _init() -> void:
		size = ShopMarks.BENEFIT_SIZE;mouse_filter = Control.MOUSE_FILTER_PASS;focus_mode = Control.FOCUS_NONE;visible = false
	func show_change(direction: int, is_good: bool, row_top: float) -> void:
		visible = direction != 0;good = is_good;position = Vector2(ShopMarks.BENEFIT_X,row_top+ShopMarks.BENEFIT_DROP)
		tooltip_text = ShopMarks.BENEFIT_TIPS[good] if visible else ""
		queue_redraw()
	func plan() -> Array:
		if not visible: return []
		var inks: Array = ShopMarks.BENEFIT_INKS[good]
		var steps: Array = [["box",Rect2(Vector2.ZERO,size),Color(inks[0]),Color(inks[1]),4,1],["line",Vector2(5,8),Vector2(13,8),Color(inks[2]),1.8,true]]
		if good: steps.append(["line",Vector2(9,4),Vector2(9,12),Color(inks[2]),1.8,true])
		return steps
	func _draw() -> void: ShopMarks.paint(self,plan())

## Pictogramme d'une ligne de zone ou de dégâts sur la durée : dégâts de la zone (rebond ou explosion), autres ennemis touchés, distance.
static func area_icons(family: int) -> Array[String]:
	return ["rebond_16" if family == 3 else "explosion_16","cibles_16","rayon_16"]

static func curse_icon(type: int) -> String:
	return "brulure_16" if type in MapView.FIRE_CURSE_TYPES else "malediction_16"
