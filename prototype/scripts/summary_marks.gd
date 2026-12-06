extends RefCounted
## Repères dessinés du bilan de partie (v0.298), repris des maquettes de Codex acceptées pour le prototype par le porteur :
## chiffres clés de l'onglet Essentiel (72d04170), composition des dégâts des défenseurs (c4d3ae91) et PV de la forteresse
## par vague (d19edcc8) le 3 décembre 2026 ; vagues jouées par chaque défenseur (d2ce8f95), frise des pertes (2b0f26cb),
## sort du boss final (47de8103) et arrivées par entrée (c9b280ff) le 5 décembre 2026 ; résultat de chaque vague (286261e8)
## et message d'export du rapport (5352226a), acceptés le 5 décembre 2026, branchés en v0.304.
## Rendu seulement : les chiffres viennent du relevé de la partie, que rien ici ne modifie.

const View = preload("res://scripts/valley_view.gd")

# Tuiles de l'onglet Essentiel : pictogramme dans un cadre de 36 px, textes à partir de x = 64, 16 px de marge à droite.
const TILE_ICONS: Array[String] = ["forteresse_24","ennemis_24","or_24"]
const TILE_TINTS: Array[Color] = [Color("708e7d"),Color("738d83"),Color("9e845c")]
const PO_ICON := "po_24"
const PO_TINT := Color("a4a171")
const TILE_MARK := Rect2(16,35,36,36)
const TILE_TEXT_X := 64.0
const TILE_TEXT_MARGIN := 80.0 # 64 à gauche, 16 à droite
const TILE_MIN_FONT := 12
const PO_GAIN := Color("c5dcab") # versement de PO positif et confirmé
const PO_NONE := Color("b6c8bc") # versement nul
const HEALTH_TRACK := Rect2(16,88,0,8) # largeur : celle de la tuile moins 32 px

# Colonne « PV forteresse » de l'onglet Vagues.
const FORTRESS_ICON := "pv_16"
const FORTRESS_HEADING := "PV forteresse"
const FORTRESS_SHIFT := 21.0
const FORTRESS_AREA := Rect2(320,0,116,25)

# Barres des défenseurs : dégâts directs, explosions et rebonds, dégâts sur la durée.
const DAMAGE_FIELDS: Array[String] = ["direct_hp","secondary_hp","curse_hp"]
const DAMAGE_TINTS: Array[Color] = [Color("e6c987"),Color("82c9ca"),Color("c5a4ec")]
const DAMAGE_NAMES: Array[String] = ["Dégâts directs","Explosions et rebonds","Dégâts sur la durée"]
const DAMAGE_WIDTH := 150
const DAMAGE_AREA := Rect2(550,33,150,9)
const LEGEND_Y := 585.0
const LEGEND_STEP := 185.0

# Vagues jouées par chaque défenseur : une case par vague.
const PRESENCE_STEP := 8.6
const PRESENCE_CELL := Vector2(7,10)
const PRESENCE_ROW := Vector2(360,14)
const PRESENCE_HEADER := Vector2(384,143)

# Frise des pertes de l'onglet Essentiel.
const LOSS_CHART := Vector2(24,310)
const LOSS_BUTTON := Vector2(55,72)
const LOSS_STEP := 61.0
const LOSS_TOP := 31.0
const LOSS_HEIGHT := 33.0

# Sort du boss final.
const BOSS_CARD := Vector2(24,480)
const BOSS_LABELS := {"not_reached":"Vague 10 non atteinte","not_spawned":"Pas encore apparu","killed":"Éliminé","escaped":"Forteresse atteinte","present":"Encore en chemin","unknown":"Issue inconnue"}
const BOSS_PENDING: Array[String] = ["not_reached","not_spawned","unknown"]

# Arrivées par entrée.
const ROUTE_STEP := 66.0
const ROUTE_HEADING := "À la forteresse"
const ROUTE_HEADING_WIDTH := 107.0

# Colonne « Résultat » de l'onglet Vagues (v0.304) : coche, croix, tiret ou point d'interrogation dans une réserve de 18 × 18 px.
const RESULT_STATES: Array[String] = ["Terminée","Défaite","Non relevée","Non jouée"]
const RESULT_SIZE := Vector2(18,18)

# Message d'export du rapport (v0.304) : sous le bouton d'export, dans le pied commun aux quatre onglets.
const FOOTER_EXTRA := 26.0 # panneau du bilan agrandi vers le bas
const REPORT_NOTE_GAP := 6.0 # entre le bas du bouton d'export et le message
const REPORT_SAVED := "Rapport enregistré"
const REPORT_FAILED := "Export impossible"
const REPORT_OPEN_FAILED := "Ouverture impossible"
const REPORT_SAVED_TINT := Color("bde1a4")
const REPORT_FAILED_TINT := Color("f1ac99")

## Police réduite d'un point à la fois, jusqu'à 12 px, pour que le texte tienne sur la largeur du libellé.
static func fit(label: Label, nominal: int) -> void:
	label.clip_text = true
	var font: Font = label.get_theme_font("font")
	for px in range(nominal,TILE_MIN_FONT-1,-1):
		label.add_theme_font_size_override("font_size",px)
		if font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x <= label.size.x+0.001: return

## Pertes (au combat) et soins (pendant la vague) d'un relevé, comme dans l'infobulle de la ligne.
static func fortress_movement(record: Dictionary, lost: int) -> Vector2i:
	return Vector2i(lost,maxi(0,int(record.hp_after)-int(record.hp_before)+lost))

## Limites en pixels des trois parts d'une barre, calculées sur les cumuls arrondis : la longueur totale reste exacte.
static func damage_widths(data: Dictionary, highest: float) -> Array[int]:
	var widths: Array[int] = []
	var partial: float = 0.0
	var previous: int = 0
	for field in DAMAGE_FIELDS:
		partial += float(data[field])
		var edge: int = roundi(DAMAGE_WIDTH*partial/maxf(1.0,highest))
		widths.append(edge-previous)
		previous = edge
	return widths

## Pictogramme d'une tuile dans son cadre arrondi.
class TileMark extends Control:
	var motif: Texture2D
	var tint: Color

	func _init(picture: Texture2D = null, color: Color = Color.WHITE) -> void:
		motif = picture;tint = color
		mouse_filter = Control.MOUSE_FILTER_IGNORE;focus_mode = Control.FOCUS_NONE

	func _draw() -> void:
		var frame := StyleBoxFlat.new()
		frame.bg_color = Color("20382f")
		frame.border_color = tint
		frame.set_border_width_all(1)
		frame.set_corner_radius_all(7)
		draw_style_box(frame,Rect2(Vector2.ZERO,size))
		if motif != null: draw_texture(motif,(size-Vector2(motif.get_size()))/2.0)

## Jauge des PV restants de la forteresse : verte pleine, jaune doux, ambrée jusqu'au quart, vide à contour corail à zéro.
class HealthTrack extends Control:
	var ratio: float = 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE;focus_mode = Control.FOCUS_NONE

	func show_ratio(value: float) -> void:
		var next: float = clampf(value,0.0,1.0)
		if next != ratio: ratio = next;queue_redraw()

	func border() -> Color:
		return Color("bd8274") if ratio <= 0.25 else Color("567064")

	## Couleur du remplissage ; transparente quand la forteresse n'a plus de PV.
	func fill() -> Color:
		return Color.TRANSPARENT if ratio <= 0.0 else Color("e2ad76") if ratio <= 0.25 else Color("b1ba77") if ratio < 1.0 else Color("9ecea7")

	func fill_width() -> float:
		return maxf(2,roundf((size.x-2)*ratio)) if ratio > 0.0 else 0.0

	func _draw() -> void:
		var track := StyleBoxFlat.new()
		track.bg_color = Color("1d3329")
		track.border_color = border()
		track.set_border_width_all(1)
		track.set_corner_radius_all(3)
		draw_style_box(track,Rect2(Vector2.ZERO,size))
		if ratio <= 0.0: return
		var paint := StyleBoxFlat.new()
		paint.bg_color = fill()
		paint.set_corner_radius_all(2)
		draw_style_box(paint,Rect2(1,1,fill_width(),size.y-2))

## Pertes (corail, signe moins) et soins (vert, signe plus) d'une vague, sur l'échelle commune du bilan.
class FortressMarks extends Control:
	const LOSS := Color("f0aa95")
	const HEAL := Color("a6d9ac")
	const TRACK := Color("395448")
	const NONE := Color("adbbb0")
	var lost: int = 0
	var healed: int = 0
	var scale_max: int = 1

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE;focus_mode = Control.FOCUS_NONE

	func show_wave(loss: int, heal: int, top: int) -> void:
		lost = loss;healed = heal;scale_max = maxi(1,top);queue_redraw()

	## Largeur du trait d'une valeur, au moins 2 px si elle est positive.
	func bar_width(amount: int) -> float:
		return maxf(2.0,roundf(76.0*amount/scale_max)) if amount > 0 else 0.0

	## Lignes à dessiner : [texte, valeur, ligne de base, teinte, taille de police]. Avec un soin, la perte et le soin
	## se superposent en 10 px ; sinon la perte seule, en 12 px.
	func lines() -> Array:
		var loss_text: String = "−%d" % lost if lost > 0 else "0"
		var loss_tint: Color = LOSS if lost > 0 else NONE
		if healed > 0: return [[loss_text,lost,11,loss_tint,10],["+%d" % healed,healed,22,HEAL,10]]
		return [[loss_text,lost,17,loss_tint,12]]

	func _draw() -> void:
		var font: Font = get_theme_default_font()
		for line in lines():
			draw_string(font,Vector2(0,line[2]),line[0],HORIZONTAL_ALIGNMENT_LEFT,-1,line[4],line[3])
			var bar := Rect2(31,line[2]-8,76,4)
			draw_rect(bar,TRACK)
			if line[1] > 0:
				bar.size.x = bar_width(line[1])
				draw_rect(bar,line[3])

## Barre d'un défenseur : longueur des PV retirés, partagée entre dégâts directs, explosions et rebonds, dégâts sur la durée.
class Composition extends Control:
	var widths: Array[int] = []
	var share: float = 0.0 # longueur relative au meilleur défenseur du bilan

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE;focus_mode = Control.FOCUS_NONE

	func show_parts(parts: Array[int], ratio: float) -> void:
		widths = parts;share = ratio;queue_redraw()

	func _draw() -> void:
		var frame := StyleBoxFlat.new()
		frame.bg_color = Color("22392f")
		frame.set_corner_radius_all(2)
		draw_style_box(frame,Rect2(Vector2.ZERO,size))
		var x: int = 0
		for index in range(widths.size()):
			if widths[index] > 0: draw_rect(Rect2(x,0,widths[index],size.y),DAMAGE_TINTS[index])
			x += widths[index]

## Vagues jouées par un défenseur : case pleine s'il était là, vide sinon, tiret pour une vague sans relevé.
## En tête de colonne, la même frise porte les numéros des vagues.
class Timeline extends Control:
	var recorded: Array[int] = []
	var present: Array[int] = []
	var sold: bool = false
	var header: bool = false

	func _init(numbers: bool = false) -> void:
		header = numbers;size = Vector2(PRESENCE_STEP*9+PRESENCE_CELL.x,PRESENCE_CELL.y)
		mouse_filter = Control.MOUSE_FILTER_IGNORE;focus_mode = Control.FOCUS_NONE

	## État d'une case : « relevé absent » (tiret), « absent » (case vide), « présent » ou « vendu » (case pleine atténuée).
	func cell(wave: int) -> String:
		if wave not in recorded: return "sans relevé"
		if wave not in present: return "absent"
		return "vendu" if sold else "présent"

	func _draw() -> void:
		var font: Font = ThemeDB.fallback_font
		for index in range(10):
			var wave: int = index+1
			var x: float = index*PRESENCE_STEP
			if header:
				var number: String = str(wave)
				var wide: float = font.get_string_size(number,HORIZONTAL_ALIGNMENT_LEFT,-1,8).x
				draw_string(font,Vector2(x+(7.0-wide)*0.5,8),number,HORIZONTAL_ALIGNMENT_LEFT,-1,8,Color("9fb1a5"))
				continue
			var state: String = cell(wave)
			if state == "sans relevé":
				draw_line(Vector2(x+1,5),Vector2(x+6,5),Color("577061"),1)
				continue
			var area := Rect2(x,0,PRESENCE_CELL.x,PRESENCE_CELL.y)
			draw_rect(area,Color("b1cf9d") if state == "présent" else Color("c2ab86") if state == "vendu" else Color("233c30"))
			if state == "absent": draw_rect(area,Color("587164"),false,1)

## Barre d'une vague dans la frise des pertes ; point clair sur la première perte, barre plus claire pour la plus forte.
class WaveBar extends Control:
	var loss: int = 0
	var peak: int = 1
	var played: bool = true
	var first: bool = false

	func _init() -> void:
		size = LOSS_BUTTON;mouse_filter = Control.MOUSE_FILTER_IGNORE;focus_mode = Control.FOCUS_NONE

	func show_wave(amount: int, top: int, recorded: bool, opening: bool) -> void:
		loss = amount;peak = maxi(1,top);played = recorded;first = opening;queue_redraw()

	## Hauteur de la barre, au moins 2 px si la perte est positive.
	func bar_height() -> float:
		return maxf(2,roundf(LOSS_HEIGHT*loss/peak)) if loss > 0 else 0.0

	## Les plus fortes pertes, égalités comprises, sont les plus claires.
	func tint() -> Color:
		return Color("f0a08d") if loss == peak else Color("bc7768")

	func _draw() -> void:
		draw_line(Vector2(5,38),Vector2(50,38),Color("668378") if played else Color("40584d"),1)
		if loss > 0:
			var height: float = bar_height()
			draw_rect(Rect2(15,38-height,25,height),tint())
			if first: draw_circle(Vector2(27.5,38-height-3),2.3,Color("eed9a3"),true,-1,true)
		if not played: draw_line(Vector2(24,28),Vector2(31,28),Color("748a7f"),1.0,true)

## Pastilles des entrées aux couleurs du plateau, numéro et effectif ; dans l'onglet Vagues, précédées de « À la forteresse ».
class RouteBadges extends Control:
	var values: Array[int] = []
	var heading: bool = false

	func _init(titled: bool = false) -> void:
		heading = titled;mouse_filter = Control.MOUSE_FILTER_IGNORE;focus_mode = Control.FOCUS_NONE

	func show_values(counts: Array[int]) -> void:
		values = counts;size = Vector2(start()+ROUTE_STEP*values.size()-6.0 if not values.is_empty() else 0.0,19);queue_redraw()

	func start() -> float:
		return ROUTE_HEADING_WIDTH if heading else 0.0

	func _label(at: Vector2, text: String, width: float, color: Color) -> void:
		draw_string(ThemeDB.fallback_font,at,text,HORIZONTAL_ALIGNMENT_CENTER,width,13,color)

	func _draw() -> void:
		if heading: draw_string(ThemeDB.fallback_font,Vector2(0,14),ROUTE_HEADING,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("d4d7bd"))
		for index in range(values.size()):
			var x: float = start()+index*ROUTE_STEP
			var card := StyleBoxFlat.new()
			card.bg_color = Color("1b322a")
			card.border_color = Color("456254")
			card.set_border_width_all(1)
			card.set_corner_radius_all(4)
			draw_style_box(card,Rect2(x,0,60,19))
			draw_circle(Vector2(x+12,9.5),6.5,View.entry_color(index),true,-1,true)
			_label(Vector2(x+2,14),str(index+1),20,Color("142722"))
			_label(Vector2(x+26,14),str(values[index]),31,Color("eae4cd") if values[index] else Color("adbbb0"))

## Résultat d'une vague : la forme distingue les quatre états sans les couleurs. L'infobulle et le nom accessible gardent le libellé.
class WaveResult extends Control:
	var status: String = ""

	func _init() -> void:
		size = RESULT_SIZE;mouse_filter = Control.MOUSE_FILTER_PASS;focus_mode = Control.FOCUS_NONE

	func show_result(label: String) -> void:
		status = label;tooltip_text = label;accessibility_name = label;queue_redraw()

	func tint() -> Color:
		return Color("bddea6") if status == "Terminée" else Color("f6ad99") if status == "Défaite" else Color("e2be86") if status == "Non relevée" else Color("899f94")

	func _draw() -> void:
		var color: Color = tint()
		if status == "Non jouée":
			draw_line(Vector2(5,9),Vector2(13,9),color,1.3,true)
			return
		draw_circle(Vector2(9,9),8,Color("263a30") if status == "Terminée" else Color("422a28") if status == "Défaite" else Color("383225"),true,-1,true)
		draw_arc(Vector2(9,9),7.5,0,TAU,24,color,1,true)
		if status == "Terminée":
			draw_polyline(PackedVector2Array([Vector2(5,9),Vector2(8,12),Vector2(13,6)]),color,1.4,true)
		elif status == "Défaite":
			draw_line(Vector2(6,6),Vector2(12,12),color,1.4,true)
			draw_line(Vector2(6,12),Vector2(12,6),color,1.4,true)
		else:
			draw_string(ThemeDB.fallback_font,Vector2(0,13),"?",HORIZONTAL_ALIGNMENT_CENTER,18,12,color)
