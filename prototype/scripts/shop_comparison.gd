extends RefCounted
## Habillage du comparatif de la boutique (v0.325), posé sur le tableau de `ShopScreen` et reconstruit à chaque fiche.
## Maquettes acceptées de Codex, cumulées dans son atelier « cibles-comparatif-323 » :
## - lignes d'effets (2819948b écarts, 037f20fc vétérans, 5c089aa0 trajet, 40caea29 profils, 7f2e3255 blessure, 7c7c451b aura,
##   96f1b674 butin, 33fb98b3 marque, 8407d943 ralenti, 76cbbc7d durée, fdb3c29f explosion) ;
## - pied d'état (e3f6eea0), navigation (3212e59b), comparaison au renfort choisi (efb656e1) ;
## - jauges de portée (70a7baf2), de cadence (73dcb7cb), de prix (46a0a650), de dégâts (7092ca61) et silhouettes des cibles (18c47560).
## v0.326, d'après l'atelier « duree-comparatif-323 » : rayon et rebonds (93839c34), dégâts par voisin (4bbac051), total de la durée (6e81cacb).
## Couleurs, tailles et libellés : habillage de prototype à confirmer.

const Model = preload("res://scripts/valley_model.gd")
const ShopMarks = preload("res://scripts/shop_marks.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Cards = preload("res://scripts/shop_catalogue.gd")

const PRICE_SCALE := 105.0 # or de combat pour 105 px : prix le plus haut des recrues et unités de base comparables
const DAMAGE_SCALE := 80.0 # dégâts directs pour 105 px, échelle commune aux dégâts secondaires (accord provisoire du 13 décembre 2026)
const RANGE_CASES := 7 # segments de la jauge de portée : portée la plus longue du catalogue au niveau 1
const RHYTHM_SECONDS := 6.0 # fenêtre des tirs théoriques
const BAR := Vector2(105,7)
const PRICE_INKS := ["534d37","eab961"]
const DAMAGE_INKS := ["563e3b","ff9574"]
const CURSE_TRACK := "403849"
const SPREAD_INKS := ["78e1dd","285451","fff1bf"] # contour, fond, points
const RANGE_INKS := ["3b554e","97d8d4"]
const GATE_TRACK := "345247"
const DELTA_INKS: Dictionary = {true:["244338","83bda5","daf4cb"],false:["4a312e","d69988","ffcab8"]} # fond, filet, texte
const RHYTHM_TIP := "Un trait par tir sur 6 s, avec une cible à portée dès le départ."
const NAV_TIPS := ["Recrue précédente","Recrue suivante"]

var shop # ShopScreen ; pas de type pour éviter une dépendance circulaire entre les deux scripts
var layer: Control # calque de la fiche affichée
var position_label: Label
var nav_buttons: Array[Button] = []
var nav_tiles: Array = []
var switcher: Button # « Comparer à mon renfort » ou « Voir la fiche détaillée »
var current: int = -1 # rang de la fiche dans le catalogue de la faction
var paired: bool = false # comparaison au renfort choisi affichée
var requested: bool = false # le joueur a demandé la comparaison au renfort ; gardée pendant la navigation

func _init(owner_shop) -> void:
	shop = owner_shop
	position_label = shop.label_at(shop.comparison_panel,"",Rect2(780,20,136,36),17)
	position_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT;position_label.add_theme_color_override("font_color",Color("edd497"))
	for side in range(2):
		var button: Button = shop.button_at("",Rect2(46 if side == 0 else 1126,362,108,76),shop._step_comparison.bind(2*side-1),shop.comparison_overlay)
		var tile := Portraits.Portrait.new(Rect2(36 if side == 0 else 8,6,64,64),false);button.add_child(tile)
		var arrow: Label = shop.label_at(button,"‹" if side == 0 else "›",Rect2(3 if side == 0 else 73,9,32,55),35)
		arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER;arrow.add_theme_color_override("font_color",Color("f6dc96"))
		button.name = "Previous" if side == 0 else "Next"
		nav_buttons.append(button);nav_tiles.append(tile)

static func number(value: float) -> String: return str(value).trim_suffix(".0").replace(".",",")

## Fiche des renforts du catalogue que le joueur peut comparer à la recrue `card` : vide si le profil est bloqué, sans choix, ou si le choix est cette recrue.
static func reference_for(profile: RefCounted, faction: int, card: Dictionary) -> Dictionary:
	if profile == null or profile.blocked: return {}
	var reference: Dictionary = Cards.card(profile.data.banks[faction].shop_selected)
	return {} if reference.is_empty() or reference.id == card.id else reference

## Retire l'habillage tout de suite, mais ne le libère qu'en fin d'image : le bouton de bascule qui le reconstruit en fait partie.
func clear() -> void:
	if layer != null:
		if layer.get_parent() != null: layer.get_parent().remove_child(layer)
		layer.queue_free()
	layer = null;switcher = null

## Habille la fiche `index` du catalogue, déjà remplie par `ShopScreen._show_comparison`.
func decorate(index: int, card: Dictionary) -> void:
	clear()
	current = index
	var reference: Dictionary = reference_for(shop.profile,shop.faction,card)
	paired = requested and not reference.is_empty()
	layer = Control.new();layer.name = "Decor";layer.mouse_filter = Control.MOUSE_FILTER_IGNORE;shop.comparison_panel.add_child(layer)
	if paired: _pair_view(card,reference)
	else:
		_delta_boxes(card.family,card.type)
		_trigger(card);_timeline(card);_slow(card);_mark(card);_loot(card);_aura(card)
		_wound(card);_profiles(card);_path(card);_veterans(card)
	if not reference.is_empty():
		switcher = shop.button_at("Voir la fiche détaillée" if paired else "Comparer à mon renfort",Rect2(24,shop.comparison_close.position.y,295,38),shop._toggle_comparison,layer)
		switcher.name = "Switcher"
		var portrait := Portraits.Portrait.new(Rect2(7,3,33,32),false);switcher.add_child(portrait)
		Portraits.show_unit(portrait,card.type if paired else reference.type)
	shop.comparison_note.hide();shop.comparison_note_mark.hide()
	_footer(card)
	var types: Array = [reference.type if paired else card.family,card.type]
	_reach(types);_rhythm(types);_cost(types);_power(types)
	if not paired: _crowds(card);_spreads(card);_bystanders(card)
	position_label.text = "%d / %d" % [index+1,shop.all_cards.size()]
	for side in range(2):
		var target: int = index+2*side-1
		var active: bool = target >= 0 and target < shop.all_cards.size()
		nav_buttons[side].visible = active;nav_buttons[side].disabled = not active
		if active:
			Portraits.show_unit(nav_tiles[side],shop.all_cards[target].type)
			nav_buttons[side].tooltip_text = shop.all_cards[target].name
			nav_buttons[side].accessibility_name = "%s : %s" % [NAV_TIPS[side],shop.all_cards[target].name]

# ---------------------------------------------------------------- aides de tracé
func _line(parent: Node, text: String, x: float, y: float, width: float, size: int, ink: String) -> Label:
	var label: Label = shop.label_at(parent,text,Rect2(x,y,width,23),size);label.add_theme_color_override("font_color",Color(ink));return label

func _band(at: Vector2, area: Vector2, ink: String, parent: Node = null) -> Panel:
	var band := Panel.new();band.position = at;band.size = area;band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new();style.bg_color = Color(ink);style.set_corner_radius_all(4);band.add_theme_stylebox_override("panel",style)
	(layer if parent == null else parent).add_child(band);return band

func _icon(parent: Node, path: String, at: Vector2) -> void:
	var icon := TextureRect.new();icon.texture = load(path);icon.position = at;icon.mouse_filter = Control.MOUSE_FILTER_IGNORE;parent.add_child(icon)

func _rect(parent: Node, at: Vector2, area: Vector2, ink: String) -> ColorRect:
	var rect := ColorRect.new();rect.position = at;rect.size = area;rect.color = Color(ink);rect.mouse_filter = Control.MOUSE_FILTER_IGNORE;parent.add_child(rect);return rect

## Pastille d'écart chiffré (2819948b) : 98 × 26 px, vert si l'unité de boutique y gagne.
func _delta_box(parent: Node, at: Vector2, text: String, good: bool, tip: String = "") -> Panel:
	var box := Panel.new();box.position = at;box.size = Vector2(98,26)
	box.mouse_filter = Control.MOUSE_FILTER_PASS if not tip.is_empty() else Control.MOUSE_FILTER_IGNORE;box.tooltip_text = tip
	var inks: Array = DELTA_INKS[good]
	var style := StyleBoxFlat.new();style.set_border_width_all(1);style.set_corner_radius_all(5);style.bg_color = Color(inks[0]);style.border_color = Color(inks[1])
	box.add_theme_stylebox_override("panel",style);parent.add_child(box)
	var label: Label = shop.label_at(box,text,Rect2(0,0,98,26),15)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER;label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER;label.add_theme_color_override("font_color",Color(inks[2]))
	box.name = "Delta";return box

func _signed(delta: float) -> String: return ("+" if delta > 0.0 else "−")+number(absf(delta))

## Barre de 105 × 7 px sur une échelle commune à toutes les fiches.
func _bar(parent: Node, at: Vector2, value: float, scale: float, inks: Array) -> void:
	_rect(parent,at,BAR,inks[0])
	_rect(parent,at,Vector2(roundi(value*BAR.x/scale),BAR.y),inks[1])

func _impact(parent: Node, x: float, y: float, value: float) -> void: _bar(parent,Vector2(x,y),value,DAMAGE_SCALE,DAMAGE_INKS)

## Agrandit le panneau de `amount` px pour une ligne d'effet posée au-dessus du pied, en le gardant centré.
func _expand(amount: float) -> void:
	shop.comparison_panel.size.y += amount;shop.comparison_panel.position.y -= amount/2.0
	for item in [shop.comparison_note,shop.comparison_note_mark,shop.comparison_close]: item.position.y += amount

## Décale de `amount` px les lignes du tableau à partir de `first` et les pastilles posées sous `top` ; masque celles des
## `hidden` premiers pixels (ligne remplacée).
func _push_rows(first: int, top: float, amount: float, hidden: float = 0.0) -> void:
	for child in layer.get_children():
		if child.position.y < top: continue
		if child.position.y < top+hidden: child.hide()
		else: child.position.y += amount
	for row in range(first,8):
		for cell in shop.comparison_rows[row]: cell.position.y += amount
		shop.comparison_icons[row].position.y += amount

func _hide_row(row: int) -> void:
	for cell in shop.comparison_rows[row]: cell.hide()
	shop.comparison_icons[row].hide()

# ---------------------------------------------------------------- écarts chiffrés (2819948b)
func _delta_boxes(base_type: int, type: int) -> void:
	var base: Dictionary = Model.ROSTER[base_type];var alternative: Dictionary = Model.ROSTER[type]
	var fields: Array[String] = ["price","damage","interval","range","secondary_damage","secondary_cap","radius"]
	for row in range(mini(8,fields.size())):
		var badge: Control = shop.comparison_badges[row]
		if not badge.visible: continue
		var delta: float = snappedf(float(alternative[fields[row]])-float(base[fields[row]]),0.0001)
		var text: String = _signed(delta)+(" or" if row == 0 else " s" if row == 2 else "")
		_delta_box(layer,Vector2(806,shop.comparison_rows[row][0].position.y+1),text,shop.comparison_trends[row].good,badge.tooltip_text)
		badge.hide()

# ---------------------------------------------------------------- explosion à la mort de la cible (fdb3c29f)
func _trigger(card: Dictionary) -> void:
	var alternative: Dictionary = Model.ROSTER[card.type]
	if not alternative.has("volatile_seconds"): return
	var top: float = shop.comparison_rows[4][0].position.y
	var values: Array = [["Déclenchement","À l’impact","Si la cible meurt dans les %s s" % number(alternative.volatile_seconds)]]
	for row in range(4,7):
		var cells: Array = shop.comparison_rows[row]
		values.append(["Rayon de l’explosion (cases)" if row == 6 else cells[0].text,cells[1].text,number(alternative.volatile_damage) if row == 4 else cells[2].text])
		_hide_row(row)
	_band(Vector2(14,top-4),Vector2(912,32),"213d33")
	for line in range(4):
		var y: float = top-3+line*35
		var icon := ShopMarks.Mark.new();layer.add_child(icon);icon.show_tag(["cadence_16","explosion_16","cibles_16","rayon_16"][line],Vector2(24,y+7))
		for column in range(3):
			var label: Label = shop.label_at(layer,values[line][column].replace(" maximum"," max."),Rect2([48,324,624][column],y,261 if column == 0 else 285,30),16)
			if line == 0: label.add_theme_color_override("font_color",Color("f6d794" if column == 2 else "cfe4d3"))

# ---------------------------------------------------------------- dégâts sur la durée (76cbbc7d)
func _timeline(card: Dictionary) -> void:
	if not Model.ROSTER[card.type].has("curse_damage"): return
	var row: int = shop.comparison_curse_row
	var cells: Array = shop.comparison_rows[row]
	var y: float = cells[0].position.y-6
	_hide_row(row)
	_line(layer,"Dégâts sur la durée",24,y,260,16,"dedbc4")
	_line(layer,"Après un tir isolé",24,y+22,260,14,"b1c8b9")
	for side in range(2):
		var type: int = card.family if side == 0 else card.type
		var amount: float = float(Model.ROSTER[type].get("curse_damage",0.0))
		var x: float = 324+side*300
		if amount <= 0.0:
			_line(layer,"Aucun",x,y+10,200,16,"b1c8b9");continue
		var tag: String = ShopMarks.curse_icon(type)
		var value: String = number(amount)
		var icon := ShopMarks.Mark.new();layer.add_child(icon);icon.show_tag(tag,Vector2(x,y+3))
		var ink: String = "ffc188" if tag == "brulure_16" else "d6bcfa"
		var total: float = curse_total(amount)
		_line(layer,"Brûlure" if tag == "brulure_16" else "Malédiction",x+22,y,99,15,ink)
		_line(layer,number(total)+" max.",x+120,y,64,14,ink).name = "CurseTotal%d" % side
		_bar(layer,Vector2(x+184,y+8),total,DAMAGE_SCALE,[CURSE_TRACK,ink]) # 6e81cacb
		for tick in range(2):
			var left: float = x+tick*125
			_band(Vector2(left,y+23),Vector2(35,19),"2a4941")
			_line(layer,str(tick+1)+" s",left+8,y+22,27,13,"c0e0d4")
			_line(layer,value,left+43,y+20,50,16,"f0ebda")
		_line(layer,"→",x+89,y+19,30,17,"8bb29e")

## Total maximal d'un tir isolé, sans bonus : les échéances que le combat programme vraiment (6e81cacb).
static func curse_total(amount: float) -> float:
	var probe: Model = Model.new()
	probe._apply_curse(1,1,amount)
	var effect: Dictionary = probe.curses[0]
	return float(effect.ticks_left)*float(effect.damage)

# ---------------------------------------------------------------- effets posés au-dessus du pied : ralenti, marque, butin, aura
func _effect_band(height: float, grow: float, ink: String, icon: String, icon_y: float) -> Panel:
	var top: float = shop.comparison_note.position.y-6
	_expand(grow)
	var band: Panel = _band(Vector2(14,top),Vector2(912,height),ink)
	_icon(band,icon,Vector2(6,icon_y));return band

func _slow(card: Dictionary) -> void: # 8407d943
	var alternative: Dictionary = Model.ROSTER[card.type]
	if not alternative.has("slow_seconds"): return
	var band: Panel = _effect_band(35.0,42.0,"193739","res://assets/ui/icons/ralentissement_24.png",5)
	_line(band,"Vitesse de la cible",34,6,260,16,"d0e8e5")
	_line(band,"Inchangée",310,6,260,16,"bdcfca")
	_line(band,"−%d %% pendant %s s" % [roundi((1.0-Model.SLOW_FACTOR)*100),number(alternative.slow_seconds)],610,6,285,16,"9ee3ed")

func _mark(card: Dictionary) -> void: # 33fb98b3
	var alternative: Dictionary = Model.ROSTER[card.type]
	if not alternative.has("mark_seconds"): return
	var band: Panel = _effect_band(48.0,56.0,"30283e","res://assets/ui/icons/marque_24.png",12)
	_line(band,"Cible marquée",34,3,260,16,"f4e3fa")
	_line(band,"Dégâts des autres défenseurs",34,24,270,14,"d5c6e1")
	_line(band,"Aucune marque",310,12,260,16,"d0cbd8")
	_line(band,"+%d %% pendant %s s" % [roundi(alternative.mark_bonus*100),number(alternative.mark_seconds)],610,12,285,16,"edb7ff")

func _loot(card: Dictionary) -> void: # 96f1b674
	var alternative: Dictionary = Model.ROSTER[card.type]
	if not alternative.has("loot_seconds"): return
	var band: Panel = _effect_band(48.0,56.0,"393322","res://assets/ui/icons/butin_24.png",12)
	_line(band,"Or de combat",34,3,260,16,"ffedc8")
	_line(band,"Si la cible est éliminée dans les %s s" % number(alternative.loot_seconds),34,24,273,14,"e6d5aa")
	_line(band,"Gain normal",310,12,260,16,"dfd7c8")
	_line(band,"+%d %%" % roundi(alternative.loot_bonus*100),610,12,285,16,"ffce65")

func _aura(card: Dictionary) -> void: # 7c7c451b
	var alternative: Dictionary = Model.ROSTER[card.type]
	if not alternative.has("aura_radius"): return
	var band: Panel = _effect_band(48.0,56.0,"1b4037","res://assets/ui/icons/soutien_24.png",12)
	_line(band,"Dégâts des autres défenseurs",34,3,270,16,"daf2ec")
	_line(band,"Dans un rayon de %s cases" % number(alternative.aura_radius),34,24,273,14,"b4d7cf")
	_line(band,"Aucun bonus",310,12,260,16,"ceddd5")
	_line(band,"+%d %%" % roundi(alternative.aura_bonus*100),610,12,285,16,"8ff2c5")

# ---------------------------------------------------------------- lignes de dégâts directs supplémentaires
## Bandeau d'une variante des dégâts directs : libellé, valeurs des deux unités, barres, multiplicateur et pastille d'écart.
func _damage_band(top: float, width: float, ink: String, caption: String, caption_width: float, caption_ink: String = "eee9dc") -> Panel:
	var band: Panel = _band(Vector2(14,top),Vector2(width,36),ink)
	_icon(band,"res://assets/ui/icons/degats_24.png",Vector2(6,6))
	_line(band,caption,34,6,caption_width,16,caption_ink)
	return band

func _damage_values(band: Panel, base_damage: float, hit: float, note: String, note_ink: String, note_width: float, value_ink: String = "eee9dc") -> void:
	_line(band,number(base_damage),310,6,260,16,value_ink)
	_impact(band,370,15,base_damage);_impact(band,670,15,hit)
	_line(band,number(hit),610,6,90,16,"fff0df")
	if not note.is_empty(): _line(band,note,502,6,note_width,15 if note_width == 90.0 else 14,note_ink)

func _wound(card: Dictionary) -> void: # 7f2e3255
	var alternative: Dictionary = Model.ROSTER[card.type]
	if not alternative.has("wounded_bonus"): return
	var base: Dictionary = Model.ROSTER[card.family]
	var hit: float = snappedf(alternative.damage*Model.target_multiplier(alternative,{"hp":50.0,"max_hp":100.0}),0.01)
	shop.comparison_rows[1][0].text = "Dégâts · cible intacte"
	var top: float = shop.comparison_rows[2][0].position.y-4
	_push_rows(2,top,42);_expand(42)
	var band: Panel = _damage_band(top,912,"402e29","Dégâts · cible déjà blessée",270,"ffe4db")
	_damage_values(band,base.damage,hit,"(+%d %%)" % roundi(alternative.wounded_bonus*100),"ffbf90",90.0,"f0e5df")
	var delta: float = snappedf(hit-base.damage,0.01)
	_delta_box(band,Vector2(792,5),_signed(delta),delta > 0.0)

func _profiles(card: Dictionary) -> void: # 40caea29
	var alternative: Dictionary = Model.ROSTER[card.type]
	if not alternative.has("heavy_mult"): return
	var base: Dictionary = Model.ROSTER[card.family]
	var heavy: bool = alternative.has("small_mult")
	var groups: Array = [Model.HEAVY_ENEMY_TYPES,Model.SMALL_ENEMY_TYPES] if heavy else [Model.FAST_ENEMY_TYPES,Model.HEAVY_ENEMY_TYPES]
	var names: Array = ["ennemi lourd","petit ennemi"] if heavy else ["ennemi rapide","ennemi lourd"]
	shop.comparison_rows[1][0].text = "Dégâts · autres ennemis"
	var top: float = shop.comparison_rows[2][0].position.y-4
	_push_rows(2,top,84);_expand(84)
	for line in range(2):
		var multiplier: float = Model.target_multiplier(alternative,{"type":groups[line][0]})
		var hit: float = snappedf(alternative.damage*multiplier,0.01)
		var band: Panel = _damage_band(top+42*line,784,"1b4037" if multiplier > 1.0 else "402e29","Dégâts · "+names[line],270)
		_damage_values(band,base.damage,hit,"(×"+number(multiplier)+")","8ff2c5" if multiplier > 1.0 else "ffbf90",90.0)
		_row_delta(top+42*line,hit,base.damage)

func _row_delta(top: float, hit: float, base_damage: float) -> void:
	var delta: float = snappedf(hit-base_damage,0.01)
	if not is_zero_approx(delta): _delta_box(layer,Vector2(806,top+5),_signed(delta),delta > 0.0)

## Remplace la ligne des dégâts directs par trois bandeaux (trajet, vétérans).
func _replace_damage_row() -> float:
	var top: float = shop.comparison_rows[1][0].position.y-4
	_push_rows(2,top,84,42);_hide_row(1);_expand(84)
	return top

## Multiplicateur du trajet aux trois étapes : avant 35 % du chemin, de 35 % à 65 % inclus, après 65 % (`ValleyModel.progress_multiplier`).
static func path_multipliers(stats: Dictionary) -> Array[float]:
	return [float(stats.get("entrance_mult",1.0)),1.0,float(stats.get("exit_mult",1.0))]

func _path(card: Dictionary) -> void: # 5c089aa0
	var alternative: Dictionary = Model.ROSTER[card.type]
	if not alternative.has("entrance_mult"): return
	var base: Dictionary = Model.ROSTER[card.family]
	var top: float = _replace_damage_row()
	var multipliers: Array[float] = path_multipliers(alternative)
	for stage in range(3):
		var multiplier: float = multipliers[stage]
		var hit: float = snappedf(alternative.damage*multiplier,0.01)
		var band: Panel = _damage_band(top+42*stage,784,"1b4037" if multiplier > 1.0 else "402e29" if multiplier < 1.0 else "19332c","Dégâts · "+["entrée","milieu","fin du trajet"][stage],177)
		for segment in range(3):
			var active: bool = segment == stage
			_rect(band,Vector2([212,242,268][segment],13 if active else 16),Vector2([28,24,28][segment],10 if active else 4),"f7df99" if active else "66817b")
		_damage_values(band,base.damage,hit,"(×"+number(multiplier)+")" if multiplier != 1.0 else "","8ff2c5" if multiplier > 1.0 else "ffbf90",90.0)
		_row_delta(top+42*stage,hit,base.damage)

## Bonus de l'unité-pivot après `waves` vagues survécues (`ValleyModel.pivot_bonus`).
static func pivot_after(stats: Dictionary, waves: int) -> float: return minf(0.9,float(stats.get("pivot_bonus",0.0))*waves)

func _veterans(card: Dictionary) -> void: # 037f20fc
	var alternative: Dictionary = Model.ROSTER[card.type]
	if not alternative.has("pivot_bonus"): return
	var base: Dictionary = Model.ROSTER[card.family]
	var top: float = _replace_damage_row()
	var names: Dictionary = {0:"Dégâts à l’achat",1:"Après 1 vague",6:"Après 6 vagues"}
	for line in range(3):
		var waves: int = [0,1,6][line]
		var bonus: float = pivot_after(alternative,waves)
		var hit: float = snappedf(alternative.damage*(1.0+bonus),0.01)
		var band: Panel = _damage_band(top+42*line,784,"1b4037" if waves == 6 else "19332c",names[waves],171)
		for segment in range(6): _rect(band,Vector2(208+15*segment,13),Vector2(12,10),"f7df99" if segment < waves else "506961")
		_damage_values(band,base.damage,hit,"+%d %%" % roundi(bonus*100)+(" max." if waves == 6 else " / vague") if waves > 0 else "","8ff2c5",99.0)
		_row_delta(top+42*line,hit,base.damage)

# ---------------------------------------------------------------- pied d'état (e3f6eea0)
func _part(x: float, y: float, tag: String, text: String, ink: String, value: float = -1.0, total: float = 1.0) -> void:
	var mark := ShopMarks.Mark.new();layer.add_child(mark)
	var width: int = ShopMarks.width_of(tag)
	mark.show_tag(tag,Vector2(x,y+12-width/2.0))
	_line(layer,text,x+width+8,y,262,15,ink)
	if value < 0.0: return
	_rect(layer,Vector2(x,y+25),Vector2(260,4),GATE_TRACK)
	var filled: int = mini(259,roundi(260.0*value/total))
	if filled > 0: _rect(layer,Vector2(x,y+25),Vector2(filled,4),ink)

func _footer(card: Dictionary) -> void:
	var profile: RefCounted = shop.profile
	var faction: int = shop.faction
	var bank: Dictionary = profile.data.banks[faction]
	var y: float = shop.comparison_note.position.y
	var state: Dictionary = ShopMarks.card_state(profile,faction,card)
	if profile.blocked: _part(24,y,ShopMarks.LOCK,state.status,"f5cc8c")
	elif bank.shop_owned.has(card.id):
		_part(24,y,"possedee_24","Débloquée définitivement","c5e7cc")
		if state.chosen: _part(324,y,"choisie_24","Renfort choisi","a7edbf")
		if profile.heroic_upgraded(faction,card.id): _part(624,y,"heroique_16","Amélioration acquise","ebd0ff")
	else:
		var wins: int = int(profile.campaign_status(faction).completed)
		var needed: int = int(card.get("unlock_missions",0))
		var missing: int = int(card.po)-int(bank.resource)
		_part(24,y,"po_16","Déblocage · %d PO" % card.po,"efe4c9")
		if wins < needed: _part(324,y,ShopMarks.LOCK,"%d / %d missions réussies" % [wins,needed],"b4d7d1",wins,needed)
		if missing > 0: _part(624,y,"po_16","Il manque %d PO" % missing,"f6ce83",bank.resource,card.po)
		if profile.shop_error(faction,card.id).is_empty():
			_part(324,y,"","Achat possible","a7edbf")
			_part(624,y,"po_16","Après achat · %d PO" % (-missing),"f6ce83")
	if not paired: _line(layer,shop.comparison_note.text.split("\n")[1],48,y+34,820,15,"e3e1cb")

# ---------------------------------------------------------------- comparaison au renfort choisi (efb656e1)
func _pair_view(card: Dictionary, reference: Dictionary) -> void:
	shop.comparison_title.text = "Comparer les renforts"
	shop.comparison_headers[1].text = reference.name
	Portraits.show_unit(shop.comparison_portraits[0],reference.type)
	var base: Dictionary = Model.ROSTER[reference.type];var alternative: Dictionary = Model.ROSTER[card.type]
	var keys: Array[String] = ["price","damage","interval","range"]
	for row in range(8):
		var cells: Array = shop.comparison_rows[row]
		if row >= 4:
			_hide_row(row);shop.comparison_badges[row].hide();shop.comparison_trends[row].clear();continue
		cells[1].text = number(base[keys[row]])+(" s" if row == 2 else "")
		if row == 1: cells[0].text = "Dégâts directs de base"
		shop.comparison_trends[row].show_change(base[keys[row]],alternative[keys[row]],row in [1,3])
		shop.comparison_badges[row].show_change(shop.comparison_trends[row].direction,shop.comparison_trends[row].good,cells[0].position.y)
	_delta_boxes(reference.type,card.type)
	shop.comparison_panel.size.y = 550;shop.comparison_panel.position.y = 125
	shop.comparison_note.position.y = 448
	_line(layer,card.name,24,418,460,15,"f3dca7")
	shop.comparison_close.position.y = 494
	_part(382,71,"choisie_24","Renfort choisi","a7edbf")
	for side in range(2):
		var entry: Dictionary = [reference,card][side]
		var x: float = 324+300*side
		_line(layer,entry.role,x,326,285,14,"f3dca7")
		var tile := Portraits.Portrait.new(Rect2(x,365,36,38),false);layer.add_child(tile);Portraits.show_unit(tile,entry.family)
		_line(layer,Model.ROSTER[entry.family].name,x+44,373,244,15,"c7dbd1")
	_line(layer,"Rôle",24,326,260,16,"eee9dc")
	_line(layer,"Talents partagés avec",24,373,260,16,"eee9dc")

# ---------------------------------------------------------------- jauges des quatre premières lignes
func _reach(types: Array) -> void: # 70a7baf2
	var cells: Array = shop.comparison_rows[3]
	cells[0].text = "Portée en cases"
	var y: float = cells[0].position.y+10
	for side in range(2):
		var value: float = float(Model.ROSTER[types[side]].range)
		for case in range(RANGE_CASES):
			var at := Vector2(368+side*300+case*18,y)
			_rect(layer,at,Vector2(16,7),RANGE_INKS[0])
			var length: int = roundi(clampf(value-case,0.0,1.0)*16)
			if length > 0: _rect(layer,at,Vector2(length,7),RANGE_INKS[1])

## Instants des tirs théoriques sur 6 s, en millisecondes : un tir dès le départ puis un par intervalle.
static func shot_times(interval: float) -> Array[int]:
	var times: Array[int] = []
	var step: int = roundi(interval*1000)
	if step <= 0: return times
	for t in range(0,roundi(RHYTHM_SECONDS*1000),step): times.append(t)
	return times

func _rhythm(types: Array) -> void: # 73dcb7cb
	var y: float = shop.comparison_rows[2][0].position.y
	_line(layer,"Tirs sur 6 s",206,y+2,112,14,"efd99f")
	for side in range(2):
		var track := Control.new();track.name = "Rhythm%d" % side;track.position = Vector2(384+300*side,y+2);track.size = Vector2(108,24)
		track.mouse_filter = Control.MOUSE_FILTER_PASS;track.tooltip_text = RHYTHM_TIP;layer.add_child(track)
		_rect(track,Vector2(0,11),Vector2(108,2),"4e6354")
		for t in shot_times(float(Model.ROSTER[types[side]].interval)): _rect(track,Vector2(roundi(105.0*t/6000.0),6),Vector2(3,12),"f7cd78")

func _cost(types: Array) -> void: # 46a0a650
	var cells: Array = shop.comparison_rows[0]
	cells[0].text = "Recrutement en or de combat"
	for side in range(2): _bar(layer,Vector2(384+300*side,cells[0].position.y+11),float(Model.ROSTER[types[side]].price),PRICE_SCALE,PRICE_INKS)

func _power(types: Array) -> void: # 7092ca61
	var cells: Array = shop.comparison_rows[1]
	if not cells[0].visible: return
	for side in range(2): _impact(layer,384+300*side,cells[0].position.y+11,float(Model.ROSTER[types[side]].damage))

## Silhouettes des ennemis supplémentaires (18c47560) : une par voisin possible, sans la cible principale.
class Crowd extends Control:
	var count: int = 0
	func _draw() -> void:
		var tone := Color("f8bc88")
		for index in range(count):
			var head := Vector2(7+18*index,5)
			draw_circle(head,4,tone,true,-1,true)
			draw_polyline(PackedVector2Array([head+Vector2(-5,10),head+Vector2(-4,8),head+Vector2(-2,7),head+Vector2(2,7),head+Vector2(4,8),head+Vector2(5,10)]),tone,3,true)
			draw_rect(Rect2(head+Vector2(-5,8),Vector2(10,4)),tone)

func _crowds(card: Dictionary) -> void:
	var base: Dictionary = Model.ROSTER[card.family];var alternative: Dictionary = Model.ROSTER[card.type]
	if not base.has("secondary_damage") and not alternative.has("secondary_damage"): return
	var cells: Array = shop.comparison_rows[5]
	var special: bool = alternative.has("volatile_seconds")
	for side in range(2):
		var amount: int = int((base if side == 0 else alternative).get("secondary_cap",0))
		if amount <= 0: continue
		if not special: cells[side+1].text = "%d max." % amount
		var people := Crowd.new();people.name = "Crowd%d" % side;people.count = amount;people.mouse_filter = Control.MOUSE_FILTER_IGNORE
		people.position = Vector2(390+300*side,shop.comparison_rows[4][0].position.y-3+2*35+5 if special else cells[0].position.y+5);people.size = Vector2(86,18)
		layer.add_child(people)

## Repère du rayon de l'explosion ou de la distance d'un rebond (93839c34), même échelle dans les deux colonnes.
class Spread extends Control:
	var radius: float = 1.0
	var bounce: bool = false
	func _draw() -> void:
		var ink := Color(SPREAD_INKS[0]);var glow := Color(SPREAD_INKS[2])
		if bounce:
			var start := Vector2(7,15);var end := start+Vector2(roundi(50*radius),0)
			draw_line(start,end,ink,2)
			draw_circle(start,4,glow,true,-1,true);draw_circle(end,4,glow,true,-1,true)
			draw_polyline(PackedVector2Array([end+Vector2(-13,-5),end+Vector2(-7,0),end+Vector2(-13,5)]),ink,2,true)
		else:
			var centre := Vector2(50,15);var ring := PackedVector2Array()
			for step in range(65):
				var angle: float = TAU*step/64
				ring.append(centre+Vector2(22*cos(angle),8*sin(angle))*radius)
			draw_colored_polygon(ring,Color(SPREAD_INKS[1]))
			draw_polyline(ring,ink,1.6,true)
			draw_line(centre,centre+Vector2(roundi(22*radius),0),ink,2)
			draw_circle(centre,3,glow,true,-1,true)

func _spreads(card: Dictionary) -> void:
	var base: Dictionary = Model.ROSTER[card.family];var alternative: Dictionary = Model.ROSTER[card.type]
	if not base.has("secondary_damage") and not alternative.has("secondary_damage"): return
	var cells: Array = shop.comparison_rows[6]
	var special: bool = alternative.has("volatile_seconds")
	if not special: cells[0].text = "Distance par rebond (cases)" if card.family == 3 else "Rayon de l’explosion (cases)"
	for side in range(2):
		var stats: Dictionary = base if side == 0 else alternative
		var amount: float = float(stats.get("volatile_radius",stats.get("radius",0.0)))
		if amount <= 0.0: continue
		var shape := Spread.new();shape.name = "Spread%d" % side;shape.radius = amount;shape.bounce = card.family == 3
		shape.position = Vector2(384+300*side,shop.comparison_rows[4][0].position.y+102 if special else cells[0].position.y-1);shape.size = Vector2(100,30)
		shape.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(shape)

## Dégâts sur un seul voisin (4bbac051), sur l'échelle des dégâts directs.
func _bystanders(card: Dictionary) -> void:
	var base: Dictionary = Model.ROSTER[card.family];var alternative: Dictionary = Model.ROSTER[card.type]
	if not base.has("secondary_damage") and not alternative.has("secondary_damage"): return
	var special: bool = alternative.has("volatile_seconds")
	var y: float = shop.comparison_rows[4][0].position.y+(44 if special else 11)
	for side in range(2):
		var stats: Dictionary = base if side == 0 else alternative
		var amount: float = float(stats.get("volatile_damage",stats.get("secondary_damage",0.0)))
		if amount > 0.0: _impact(layer,384+300*side,y,amount)
