extends ColorRect
## Read-only mission briefing. Identities and HP come from the combat model.
const Model=preload("res://scripts/valley_model.gd")
const Catalogue=preload("res://scripts/campaign_catalogue.gd")
const Art=preload("res://scripts/enemy_art.gd")
## Fiches de l'écran (v0.299, maquette de Codex 6e517f3b acceptée par le porteur le 4 décembre 2026) : cœur pour les PV, tour pour la perte de la
## forteresse, pastille « × » pour l'effectif ; autant de fiches que de types, dans une zone qui défile dès la quatrième rangée (la grille de neuf
## cachait le dixième type, souvent le boss, erreur relevée par Codex).
const HEALTH_ICON := preload("res://assets/ui/icons/pv_16.png")
const FORTRESS_ICON := preload("res://assets/ui/icons/forteresse_16.png")
const CARD_SIZE := Vector2(356,140)
const CARD_STEP := Vector2(384,152)
const LIST_AREA := Rect2(24,106,1140,450)
const LIST_WIDTH := 1124.0
const COLUMNS := 3
signal closed
var panel: Panel
var heading: Label
var subtitle: Label
var note: Label
var close_button: Button
var wave_filter: OptionButton
var cards: Array[Panel]=[]
var scroll: ScrollContainer
var grid: Control
var entries: Array[Dictionary]=[]
var mission_number: int=0
var faction: int=-1
var difficulty: int=0 # difficulté de campagne affichée (v0.257)

static func encounter_data(number: int,camp: int,difficulty: int=0) -> Array[Dictionary]:
	var definition: Dictionary=Catalogue.definition(number)
	var result: Array[Dictionary]=[]
	if camp not in [0,1] or definition.is_empty() or not definition.available: return result
	var found: Dictionary={}
	for wave in range(1,definition.waves+1):
		for spawn in Model.Campaign.schedule(wave,definition.get("wave_set_id","ford"),Catalogue.wave_reinforcements(number,camp)+Catalogue.recalled_attackers(number,difficulty)): # attaquants rappelés de l'Héroïque (v0.259)
			if found.has(spawn.type):
				var existing: Dictionary = found[spawn.type]
				existing.total += 1
				existing.last_wave = wave
				existing.wave_counts[wave] = existing.wave_counts.get(wave, 0)+1
				continue
			var enemy: Dictionary=Model.make_enemy(0,spawn.type,0,camp,Catalogue.faction_hp_percent(number,camp,difficulty)) # PV réellement joués par cette faction (réduction de la Horde et rééquilibrage v0.232)
			enemy.first_wave = wave
			enemy.last_wave = wave
			enemy.total = 1
			enemy.wave_counts = {wave: 1}
			found[spawn.type] = enemy
			result.append(enemy)
	return result

func label_at(parent: Control,text: String,area: Rect2,size: int=16) -> Label:
	var label:=Label.new();label.text=text;label.position=area.position;label.size=area.size
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size",size);label.add_theme_color_override("font_color",Color("dedbc4"));parent.add_child(label);return label
func box(parent: Control,area: Rect2) -> Panel:
	var control:=Panel.new();control.position=area.position;control.size=area.size
	var style:=StyleBoxFlat.new();style.bg_color=Color("122a21");style.border_color=Color("41604b");style.set_border_width_all(1);style.set_corner_radius_all(8)
	control.add_theme_stylebox_override("panel",style);parent.add_child(control);return control
## Hauteur de la liste pour `count` fiches : au moins la zone visible, sinon jusqu'au bas de la dernière rangée.
static func list_height(count: int) -> float:
	return maxf(LIST_AREA.size.y,ceilf(count/float(COLUMNS))*CARD_STEP.y-(CARD_STEP.y-CARD_SIZE.y))

## Crée les fiches manquantes : portrait, origine et nom à leur place, puis la ligne PV et forteresse, l'effectif et les vagues d'apparition.
## « Details » garde la phrase complète, cachée, pour les tests et la lecture du texte.
func _ensure_cards(count: int) -> void:
	while cards.size() < count:
		var index: int=cards.size()
		var card:=box(grid,Rect2(Vector2((index%COLUMNS)*CARD_STEP.x,(index/COLUMNS)*CARD_STEP.y),CARD_SIZE));cards.append(card)
		card.mouse_filter=Control.MOUSE_FILTER_PASS # infobulle des vagues, sans retenir la molette de la liste
		var portrait:=TextureRect.new();portrait.name="Portrait";portrait.position=Vector2(10,12);portrait.size=Vector2(90,90)
		portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE;card.add_child(portrait)
		label_at(card,"",Rect2(10,110,90,22),12).name="Origin"
		label_at(card,"",Rect2(110,10,242,40),16).name="Name"
		var details: Label=label_at(card,"",Rect2(110,58,242,72),14);details.name="Details";details.hide()
		var stats:=Control.new();stats.name="Stats";stats.position=Vector2(110,55);stats.size=Vector2(242,71);stats.mouse_filter=Control.MOUSE_FILTER_IGNORE;card.add_child(stats)
		for item in [["HealthIcon",HEALTH_ICON,Vector2(0,5)],["FortressIcon",FORTRESS_ICON,Vector2(118,5)]]:
			var icon:=TextureRect.new();icon.name=item[0];icon.texture=item[1];icon.position=item[2];icon.size=Vector2(16,16);icon.mouse_filter=Control.MOUSE_FILTER_IGNORE;stats.add_child(icon)
		for item in [["Health",Rect2(21,0,95,26),15,"e9dec5"],["Threat",Rect2(139,0,103,26),15,"e9dec5"],["Waves",Rect2(76,42,166,23),13,"b6c8bc"]]:
			var text: Label=label_at(stats,"",item[1],item[2]);text.name=item[0];text.add_theme_color_override("font_color",Color(item[3]));text.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;text.size=item[1].size
		var rule:=ColorRect.new();rule.name="Rule";rule.color=Color("41604b");rule.position=Vector2(0,33);rule.size=Vector2(242,1);rule.mouse_filter=Control.MOUSE_FILTER_IGNORE;stats.add_child(rule)
		var quantity: Panel=box(stats,Rect2(0,42,66,23));quantity.name="Quantity";quantity.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var amount: Label=label_at(quantity,"",Rect2(0,0,66,23),14);amount.name="Amount";amount.add_theme_color_override("font_color",Color("ead29b"))
		amount.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;amount.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER

## « Vague 4 », « Vagues 4 à 10 » si l'ennemi revient à chaque vague, sinon « Entre les vagues 4 et 9 ».
static func appearances(enemy: Dictionary) -> String:
	if enemy.first_wave == enemy.last_wave: return "Vague %d" % enemy.first_wave
	if enemy.wave_counts.size() == enemy.last_wave-enemy.first_wave+1: return "Vagues %d à %d" % [enemy.first_wave,enemy.last_wave]
	return "Entre les vagues %d et %d" % [enemy.first_wave,enemy.last_wave]

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);color=Color(0.02,0.04,0.035,0.96)
	panel=box(self,Rect2(50,40,1180,720))
	heading=label_at(panel,"",Rect2(24,18,1132,36),26)
	subtitle=label_at(panel,"",Rect2(24,60,865,28),16)
	wave_filter = OptionButton.new()
	wave_filter.position = Vector2(922, 51)
	wave_filter.size = Vector2(234, 38)
	wave_filter.item_selected.connect(_show_wave)
	panel.add_child(wave_filter)
	scroll=ScrollContainer.new();scroll.position=LIST_AREA.position;scroll.size=LIST_AREA.size
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;panel.add_child(scroll)
	grid=Control.new();grid.custom_minimum_size=Vector2(LIST_WIDTH,LIST_AREA.size.y);grid.mouse_filter=Control.MOUSE_FILTER_IGNORE;scroll.add_child(grid)
	_ensure_cards(9)
	note=label_at(panel,"",Rect2(24,574,1132,68),16)
	close_button=Button.new();close_button.text="Retour au parcours · Échap";close_button.position=Vector2(800,658);close_button.size=Vector2(356,38)
	for state in ["normal","hover","pressed","focus"]:
		var style:=StyleBoxFlat.new();style.bg_color=Color("1d3b30");style.border_color=Color("d0bb7d") if state in ["hover","focus"] else Color("426252")
		style.set_border_width_all(2 if state=="focus" else 1);style.set_corner_radius_all(6);close_button.add_theme_stylebox_override(state,style)
	close_button.add_theme_font_size_override("font_size",16);close_button.pressed.connect(close);panel.add_child(close_button)
	hide()
func open(number: int,camp: int,for_difficulty: int=0) -> bool:
	var data: Array[Dictionary]=encounter_data(number,camp,for_difficulty)
	if data.is_empty():
		close();return false
	mission_number=number;faction=camp;difficulty=for_difficulty;entries=data
	var definition: Dictionary=Catalogue.definition(number)
	heading.text="Rencontres · Mission %d · %s"%[number,"Alliance" if camp==0 else "Horde"]+(" · "+Catalogue.DIFFICULTY_NAMES[for_difficulty] if for_difficulty>0 else "")
	wave_filter.clear()
	wave_filter.add_item("Toute la mission")
	for wave in range(1, definition.waves+1):
		wave_filter.add_item("Vague %d" % wave)
	wave_filter.select(0)
	_show_wave(0)
	note.text="Les unités neutres sont communes aux deux factions. Les autres attaquants viennent du camp adverse."
	if Model.Banks.Unique.base_set(str(definition.get("wave_set_id","")))==Model.Banks.ID:
		note.text="La tortue encaisse %d %% des dégâts de ses voisins proches, dans la limite de ses PV.\nElle ne protège ni les autres tortues ni les boss."%int(Model.Banks.SHARE*100)
	if definition.get("wave_set_id","")==Model.Garrison.ID:
		note.text="La Garnison est l'unité d'élite de la citadelle : %d PV de base, vitesse %s, elle accompagne les vagues 5, 7, 9 et 10."%[int(Model.Garrison.DEFINITION.hp),str(Model.Garrison.DEFINITION.speed).replace(".",",")]
	if definition.get("wave_set_id","")==Model.Revenant.ID:
		note.text="Le revenant est un attaquant neutre (%d PV de base, vitesse %s) qui se relève une fois avec la moitié de ses PV maximum, à partir de la vague 4."%[int(Model.Revenant.DEFINITION.hp),str(Model.Revenant.DEFINITION.speed).replace(".",",")]
	if definition.get("wave_set_id","")==Model.Eagle.ID:
		note.text="L'aigle des cimes est un attaquant neutre rapide et fragile (%d PV de base, vitesse %s) qui arrive en groupes serrés à partir de la vague 3."%[int(Model.Eagle.DEFINITION.hp),str(Model.Eagle.DEFINITION.speed).replace(".",",")]
	if Model.Attackers.valid_set(definition.get("wave_set_id","")):
		note.text=Model.Attackers.rule_for_set(str(definition.wave_set_id))
	if definition.get("wave_set_id","")==Model.Drowned.ID:
		note.text="Gueule-de-Vase régénère %d %% de ses PV maximum par seconde dans les tronçons inondés du chemin."%roundi(Model.Drowned.REGEN_PER_SECOND*100.0)
	show();close_button.grab_focus();return true

func _show_wave(wave: int) -> void:
	var definition: Dictionary = Catalogue.definition(mission_number)
	var visible_entries: Array[Dictionary] = []
	var total := 0
	for enemy in entries:
		var count: int = enemy.total if wave == 0 else enemy.wave_counts.get(wave, 0)
		if count > 0:
			total += count
			visible_entries.append(enemy)
	_ensure_cards(visible_entries.size())
	grid.custom_minimum_size.y=list_height(visible_entries.size());scroll.scroll_vertical=0 # retour en haut à chaque filtre
	var scope := "%d vagues" % definition.waves if wave == 0 else "Vague %d sur %d" % [wave, definition.waves]
	subtitle.text="%s · %s · %d ennemis prévus · PV : %d %%"%[definition.title,scope,total,Catalogue.faction_hp_percent(mission_number,faction,difficulty)]
	for index in range(cards.size()):
		var card: Panel=cards[index];card.visible=index<visible_entries.size()
		if not card.visible: continue
		var enemy: Dictionary=visible_entries[index]
		var atlas:=AtlasTexture.new();atlas.atlas=Art.TEXTURES[enemy.identity_id];atlas.region=Art.FRAMES[enemy.identity_id].source
		card.get_node("Portrait").texture=atlas;card.get_node("Portrait").modulate=Art.placeholder_tint(enemy.identity_id)
		card.get_node("Name").text=enemy.name
		card.get_node("Origin").text=Model.Enemies.origin_label(enemy.origin)
		var wave_details := PackedStringArray()
		for appearance in enemy.wave_counts:
			wave_details.append("Vague %d · %d" % [appearance, enemy.wave_counts[appearance]])
		card.tooltip_text = "\n".join(wave_details)
		var waves := "Vague %d" % enemy.first_wave
		if enemy.last_wave != enemy.first_wave:
			waves = "1re vague %d · Dernière %d" % [enemy.first_wave, enemy.last_wave]
		var count: int = enemy.total if wave == 0 else enemy.wave_counts[wave]
		if wave > 0:
			waves = "Vague %d" % wave
		# PV entiers (décision du porteur du 5 décembre 2026) : arrondi au plus proche, au moins 1 PV pour un ennemi vivant ; le modèle garde sa précision.
		var health: String=str(maxi(1,roundi(enemy.max_hp)) if enemy.max_hp > 0.0 else 0)
		card.get_node("Details").text="%d prévu%s · %s PV chacun\nForteresse : −%d PV par passage\n%s"%[
			count, "s" if count > 1 else "", health, enemy.fortress_damage, waves]
		card.get_node("Stats/Health").text=health+" PV"
		card.get_node("Stats/Threat").text="−%d PV"%enemy.fortress_damage
		card.get_node("Stats/Quantity/Amount").text="×%d"%count
		card.get_node("Stats/Waves").text=appearances(enemy) if wave == 0 else "" # sur une vague filtrée, son numéro est déjà en tête
func close() -> void:
	var was_visible: bool=visible;hide();entries.clear();mission_number=0;faction=-1
	if was_visible: closed.emit()
func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		close();get_viewport().set_input_as_handled()
