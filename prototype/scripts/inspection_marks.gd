extends RefCounted
## Statuts de la fiche d'inspection (v0.309), repris des maquettes de Codex acceptées pour le prototype par le porteur le 4 décembre 2026 :
## traits des champions (b3ad0fbd), protection de la Gardienne (b5f5a18b), régénération de Gueule-de-Vase (7055ce9e), relève (3a40a7e1),
## bouclier restant (d100ac1f) et effets temporaires (7ae98509). Attaquants des biomes (v0.310, maquettes acceptées le 5 décembre 2026) : Braises du Golem
## (28ae5a90), vol d'or du Crabe (dc8f7e35), charge du Bouquetin (76a5b2d8), rafale du Scorpion (b07ccb1c) et enfouissement de la Taupe (56681708).
## Statuts cumulés (v0.329, maquette a2018d08 acceptée le 11 décembre 2026) : bouclier ou traits, protection, capacité propre et malédiction ensemble,
## chacun dans le cadre de sa maquette.
## Rendu seulement : la fiche lit l'ennemi inspecté sans le modifier.
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Portraits = preload("res://scripts/portraits.gd")

const RIGHT_MARGIN := 10.0 # les cadres se replient à 10 px du bord droit de la fiche
const TEXT_LINE := 20.0 # effets temporaires sous une ligne de statut écrite
const BOTTOM := 29.0 # bas de la fiche sous la dernière rangée d'effets
const GROUP_GAP := 5.0 # statuts cumulés : écart des cadres, pas et hauteur des rangées, bas de la fiche sous la dernière
const GROUP_PITCH := 28.0
const GROUP_ROW := 24.0
const GROUP_BOTTOM := 30.0
const CURSE_TINT := Color("d3afe4")
const ORIGIN_TINT := Color("8da799")
const SLOW_TINT := Color("9ee3ed")
## Une famille de cadres par maquette : hauteur, écart et pas de repli.
const FAMILIES: Dictionary = {
	"traits":{"height":24.0,"gap":4.0,"pitch":28.0},
	"guard":{"height":22.0,"gap":5.0,"pitch":26.0},
	"drowned":{"height":22.0,"gap":5.0,"pitch":26.0},
	"revival":{"height":22.0,"gap":4.0,"pitch":26.0},
	"shield":{"height":24.0,"gap":5.0,"pitch":28.0},
	"effects":{"height":22.0,"gap":5.0,"pitch":26.0},
	"attacker":{"height":22.0,"gap":5.0,"pitch":26.0},
}
## Gueule-de-Vase : fond, bord et texte de chaque état.
const DROWNED_TONES: Dictionary = {"dry":["1b2926","406255","c4d2c8"],"heal":["18362a","507b56","d4edba"],"water":["192f34","4b6873","c3e2e4"],"curse":["28273a","646280","d3afe4"]}
## Attaquants des biomes : fond, bord et texte de chaque état (v0.310).
const ATTACKER_TONES: Dictionary = {
	"ember":["362b1e","936d46","f1d29e"],
	"idle":["282b27","506457","c6d6c6"],
	"ready":["222d26","647252","e9dfba"],
	"boost":["392d1e","9d7542","f6d69d"],
	"surface":["1b2926","406255","c4d2c8"],
	"burrowed":["282738","676382","e0d5f1"],
	"curse":["28273a","646280","d3afe4"],
}
const EMBER_TILE: Array[String] = ["252a24","6c563f"] # vignette de la Braise du Golem
const TICK_TINTS: Array[String] = ["142820","e9cf95"] # seuil de charge du Bouquetin : soutien sombre, trait clair
const EFFECT_WORDS: Dictionary = {"slow":"Ralenti","mark":"Marqué","loot":"Pillage","volatile":"Volatile"}
const EFFECT_CLOCKS: Dictionary = {"slow":"slow_until","mark":"marked_until","loot":"loot_until","volatile":"volatile_until"}
const GUARD_TIPS: Dictionary = {
	"idle":"Aucun voisin à portée ne bénéficie de cette protection.",
	"absorbed":"Part des dégâts des voisins que la Gardienne peut absorber.",
	"allies":"Nombre d’attaquants protégés.",
	"redirected":"Part des dégâts transférée à la Gardienne tant qu’elle tient.",
}
const CURSE_TIP := "Malédiction active."

## Statuts de l'ennemi inspecté : famille de la maquette qui s'applique et cadres dans l'ordre. Priorité : bouclier, relève, traits du champion,
## protection de la Gardienne, régénération de Gueule-de-Vase, capacité d'un attaquant des biomes. Famille vide : la ligne écrite d'avant reste (origine, malédiction).
## Plusieurs familles à la fois : `cards` les contient toutes et `groups` donne, dans l'ordre, la famille et le nombre de cadres de chacune.
## Bouquetin avant sa charge : `tick` donne la part des PV où la jauge reçoit le trait du seuil.
static func status(model, enemy: Dictionary, links: Array, shield_ratio: float) -> Dictionary:
	var id: int = int(enemy.id)
	var cursed: bool = model.curses.any(func(curse: Dictionary) -> bool: return int(curse.enemy_id) == id)
	var guard: bool = int(enemy.type) == Model.Banks.GUARD_TYPE
	var native: bool = int(enemy.type) == Model.Revenant.TYPE
	var champion: bool = enemy.get("champion",false)
	var traits: Array = enemy.get("traits",[]).duplicate() if champion else []
	if native and not "revenant" in traits: traits.push_front("revenant")
	var shield: float = float(enemy.get("shield",0.0))
	var family: String = ""
	var cards: Array = []
	if "shield" in traits or shield > 0.0:
		family = "shield"
		var spent: bool = shield <= 0.0
		var text: String = "Bouclier brisé" if spent else "Bouclier · %s" % (number(shield) if shield >= 0.01 else "< 0,01")
		cards.append(card(text,"trait:shield",Model.Champions.COLORS.shield,Model.Champions.describe(["shield"]) if champion else "",spent,-1.0 if spent else shield_ratio))
		for id_trait in traits:
			if id_trait != "shield": cards.append(trait_card(enemy,id_trait,native))
	elif "revenant" in traits:
		family = "revival"
		for id_trait in traits: cards.append(trait_card(enemy,id_trait,native))
	elif champion:
		family = "traits"
		for id_trait in traits: cards.append(trait_card(enemy,id_trait,native))
	elif guard or not links.is_empty():
		family = "guard"
		cards.append_array(guard_cards(enemy,links))
	elif int(enemy.type) == Model.Drowned.TYPE:
		family = "drowned"
		cards.append_array(drowned_cards(model,enemy))
	elif not attacker_cards(model,enemy).is_empty():
		family = "attacker"
		cards.append_array(attacker_cards(model,enemy))
	var groups: Array = [[family,cards.size()]]
	if family in ["shield","traits","revival"]: # la protection et la capacité propre gardent leurs cadres à la suite (a2018d08)
		for own in [["guard",guard_cards(enemy,links)],["drowned",drowned_cards(model,enemy)],["attacker",attacker_cards(model,enemy)]]:
			if not own[1].is_empty(): groups.append([own[0],own[1].size()]);cards.append_array(own[1])
	elif family == "guard": # un voisin protégé garde sa capacité
		for own in [["drowned",drowned_cards(model,enemy)],["attacker",attacker_cards(model,enemy)]]:
			if not own[1].is_empty(): groups.append([own[0],own[1].size()]);cards.append_array(own[1])
	if groups.size() == 1 and family == "shield" and not champion and not native: cards.append(card(origin(model,enemy),"",ORIGIN_TINT))
	if not family.is_empty() and cursed:
		cards.append(card("Maudite" if guard or int(enemy.type) == Model.Attackers.MOLE else "Maudit","curse",CURSE_TINT,CURSE_TIP,false,-1.0,"curse"))
		if groups.size() > 1: groups.append(["guard",1])
	var result: Dictionary = {"family":family,"cards":cards}
	if groups.size() > 1: result.groups = groups
	if int(enemy.type) == Model.Attackers.IBEX and not enemy.get("charged",false): result.tick = Model.Attackers.CHARGE_THRESHOLD
	return result

static func card(text: String, icon: String, tint: Color, tip: String = "", spent: bool = false, fill: float = -1.0, tone: String = "") -> Dictionary:
	return {"text":text,"icon":icon,"tint":tint,"tip":tip,"spent":spent,"fill":fill,"tone":tone}

static func trait_card(enemy: Dictionary, id_trait: String, native: bool) -> Dictionary:
	var tip: String = Model.Champions.describe([id_trait]) if enemy.get("champion",false) and id_trait in enemy.get("traits",[]) else ""
	if id_trait == "revenant":
		var share: float = Model.Revenant.RISE_FRACTION if native else Model.Champions.REVENANT_FRACTION
		var spent: bool = enemy.get("risen",false)
		return card("Relève utilisée" if spent else "Relève · %d %% PV" % roundi(share*100.0),"trait:revenant",Model.Champions.COLORS.revenant,tip,spent)
	return card(Model.Champions.NAMES.get(id_trait,id_trait),"trait:"+id_trait,Model.Champions.COLORS.get(id_trait,Color.WHITE),tip)

## Gardienne : part absorbée et voisins protégés ; voisin : part redirigée tant que le lien tient.
static func guard_cards(enemy: Dictionary, links: Array) -> Array:
	var share: int = roundi(Model.Banks.SHARE*100.0)
	if int(enemy.type) == Model.Banks.GUARD_TYPE:
		if links.is_empty(): return [card("Aucun voisin protégé","guard_idle",ORIGIN_TINT,GUARD_TIPS.idle)]
		return [card("%d %% absorbés" % share,"guard",ORIGIN_TINT,GUARD_TIPS.absorbed),card("%d protégé%s" % [links.size(),"s" if links.size() != 1 else ""],"allies",ORIGIN_TINT,GUARD_TIPS.allies)]
	if links.is_empty(): return []
	return [card("%d %% des dégâts redirigés" % share,"guard",ORIGIN_TINT,GUARD_TIPS.redirected)]

## Gueule-de-Vase : au sec, régénère dans l'eau, ou dans l'eau à pleine vie.
static func drowned_cards(model, enemy: Dictionary) -> Array:
	if int(enemy.type) != Model.Drowned.TYPE: return []
	var in_water: bool = model.enemy_in_water(enemy)
	if in_water and float(enemy.hp) < float(enemy.max_hp): return [card("Régénère · %d %% des PV max./s" % roundi(Model.Drowned.REGEN_PER_SECOND*100.0),"heal",ORIGIN_TINT,"",false,-1.0,"heal")]
	if in_water: return [card("Dans l’eau · PV au max.","marsh",ORIGIN_TINT,"",false,-1.0,"water")]
	return [card("Au sec · Soin inactif","marsh",ORIGIN_TINT,"",false,-1.0,"dry")]

## Attaquants des biomes (v0.310) : Braises du Golem, vol possible du Crabe, charge du Bouquetin, rafale du Scorpion (seulement avec la Tempête de sable),
## Taupe en surface ou sous terre. Un état sans effet en cours est atténué (`spent`).
static func attacker_cards(model, enemy: Dictionary) -> Array:
	var at: float = model.elapsed
	var boosted: bool = enemy.has("boost_until") and float(enemy.boost_until) > at and float(enemy.get("boost_start",INF)) <= at
	match int(enemy.type):
		Model.Attackers.GOLEM:
			return [card("%d Braises à l’élimination" % Model.Attackers.EMBERS,"explosion_mort_24",ORIGIN_TINT,"",false,-1.0,"ember"),card("","portrait:%d:%d" % [Model.Attackers.EMBER,model.faction],ORIGIN_TINT)]
		Model.Attackers.CRAB:
			var theft: int = mini(int(model.gold),Model.Attackers.CRAB_THEFT)
			if theft <= 0: return [card("Aucun or à voler","or_16",ORIGIN_TINT,"",true,-1.0,"idle")]
			return [card("−%d or si passage réussi" % theft,"or_16",ORIGIN_TINT,"",false,-1.0,"ember")]
		Model.Attackers.IBEX:
			if not enemy.get("charged",false): return [card("Charge sous %d %% de vie" % roundi(Model.Attackers.CHARGE_THRESHOLD*100.0),"si_rapides_16",ORIGIN_TINT,"",false,-1.0,"ready")]
			if boosted: return [card("Charge · Vitesse +%d %%" % roundi(float(enemy.boost_rate)*100.0),"si_rapides_16",ORIGIN_TINT,"",false,-1.0,"boost")]
			return [card("Charge utilisée","si_rapides_16",ORIGIN_TINT,"",true,-1.0,"idle")]
		Model.Attackers.SCORPION:
			if not model.storm_enabled(): return []
			if boosted and model.storm_active_now(): return [card("Rafale · Vitesse ×%s" % number(1.0+float(enemy.boost_rate)),"affix:sandstorm",ORIGIN_TINT,"",false,-1.0,"boost")]
			return [card("Vitesse normale","affix:sandstorm",ORIGIN_TINT,"",true,-1.0,"idle")]
		Model.Attackers.MOLE:
			if model.enemy_underground(enemy): return [card("Sous terre · À couvert","biome_mines_24",ORIGIN_TINT,"",false,-1.0,"burrowed")]
			return [card("En surface","biome_mines_24",ORIGIN_TINT,"",true,-1.0,"surface")]
	return []

static func origin(model, enemy: Dictionary) -> String:
	return Model.Enemies.origin_label(Model.Enemies.for_profile(enemy.type,model.faction).origin)

## Texte des cadres, dans l'ordre (ligne de statut lue par les captures de contrôle).
static func summary(state: Dictionary) -> String:
	return " · ".join(state.cards.map(func(entry: Dictionary) -> String: return entry.text).filter(func(text: String) -> bool: return not text.is_empty()))

## Effets temporaires visibles sur le plateau, avec les secondes de combat restantes arrondies à l'entier supérieur. Le ralentissement attend l'arrivée
## du projectile, comme son repère ; la marque, le pillage et la volatilité suivent les badges du plateau.
static func effects(model, view, enemy: Dictionary) -> Array:
	var at: float = model.elapsed
	var keys: Array[String] = View.enemy_badges(enemy,at,model.shots)
	if float(enemy.get("slow_until",-1.0)) > at and not view.slow_display_pending(enemy): keys.push_front("slow")
	var result: Array = []
	for key in keys: result.append({"key":key,"seconds":ceili(maxf(0.0,float(enemy[EFFECT_CLOCKS[key]])-at))})
	return result

## Format des nombres de l'inspecteur (repris de `main.gd`).
static func number(value: float) -> String:
	return ("%.2f" % value).trim_suffix("0").trim_suffix("0").trim_suffix(".").replace(".", ",")

## Cadres de la fiche : statuts, puis effets temporaires sur une rangée à part. Les rangées se replient à 10 px du bord droit et la fiche grandit d'autant.
## Reconstruits seulement quand leur contenu change.
class Sheet extends Control:
	var shown: String = ""
	var extent: float = 0.0
	var cards: Array[Panel] = []
	var ticks: Array[ColorRect] = [] # seuil de charge du Bouquetin sur la jauge de vie (v0.310)

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

	## Pose les cadres de `state` et de `effects` ; rend la hauteur de la fiche (`base` sans cadre replié). `bar` : jauge de vie, dans la fiche.
	func refresh(state: Dictionary, effects: Array, base: float, width: float, bar: Rect2 = Rect2()) -> float:
		var key: String = var_to_str([state,effects,base,width,position,bar])
		if key == shown: return extent
		shown = key
		for item in cards: item.free()
		cards.clear()
		for item in ticks: item.free()
		ticks.clear()
		if state.has("tick") and bar.size.x > 0.0: threshold(bar,float(state.tick))
		var limit: float = width-position.x-RIGHT_MARGIN
		var family: String = state.family
		var height: float = base
		var effects_at := Vector2(0,TEXT_LINE)
		if state.has("groups"):
			var bottom: float = place_groups(state,limit)
			if not effects.is_empty(): bottom = place("effects",effects,Vector2(0,bottom+GROUP_PITCH),limit)
			height = position.y+bottom+GROUP_BOTTOM
		elif not family.is_empty():
			var last: float = place(family,state.cards,Vector2.ZERO,limit)
			height += last
			effects_at = Vector2(0,last+float(FAMILIES[family].pitch))
		if not effects.is_empty() and not state.has("groups"):
			var last_effect: float = place("effects",effects,effects_at,limit)
			height = maxf(height,position.y+last_effect+BOTTOM)
		visible = not cards.is_empty()
		extent = height
		return height

	## Cadres d'une famille à partir de `start` ; rend l'ordonnée de leur dernière rangée.
	func place(family: String, entries: Array, start: Vector2, limit: float) -> float:
		var cursor: Vector2 = start
		for entry in entries:
			var item: Panel = effect_card(entry) if family == "effects" else status_card(family,entry)
			if cursor.x > start.x and cursor.x+item.size.x > limit: cursor = Vector2(start.x,cursor.y+float(FAMILIES[family].pitch))
			item.position = cursor
			cursor.x += item.size.x+float(FAMILIES[family].gap)
		return cursor.y

	## Statuts cumulés (a2018d08) : un groupe passe entier à la rangée suivante quand il ne tient plus ; un groupe plus large que la fiche se replie cadre
	## par cadre. Les cadres de 22 px sont centrés dans la rangée de 24 px. Rend l'ordonnée de la dernière rangée.
	func place_groups(state: Dictionary, limit: float) -> float:
		var cursor := Vector2.ZERO
		var first: int = 0
		for group in state.groups:
			var items: Array[Panel] = []
			var span: float = -GROUP_GAP
			for entry in state.cards.slice(first,first+int(group[1])):
				var item: Panel = status_card(group[0],entry)
				items.append(item)
				span += item.size.x+GROUP_GAP
			first += int(group[1])
			if cursor.x > 0.0 and cursor.x+span > limit: cursor = Vector2(0,cursor.y+GROUP_PITCH)
			for item in items:
				if cursor.x > 0.0 and cursor.x+item.size.x > limit: cursor = Vector2(0,cursor.y+GROUP_PITCH)
				item.position = cursor+Vector2(0,(GROUP_ROW-item.size.y)*0.5)
				cursor.x += item.size.x+GROUP_GAP
		return cursor.y

	## Trait du seuil sur la jauge de vie (maquette 76a5b2d8) : 2 px clairs sur un soutien sombre qui déborde d'un pixel.
	func threshold(bar: Rect2, share: float) -> void:
		var limit: float = bar.position.x+roundf(bar.size.x*share)
		for extra in [false,true]:
			var part := ColorRect.new()
			part.position = Vector2(limit-(1 if extra else 2),bar.position.y-(0 if extra else 1))-position
			part.size = Vector2(2,bar.size.y) if extra else Vector2(4,bar.size.y+2)
			part.color = Color(TICK_TINTS[int(extra)])
			part.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(part)
			ticks.append(part)

	func frame(tip: String, fill: Color, edge: Color) -> Panel:
		var item := Panel.new()
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE if tip.is_empty() else Control.MOUSE_FILTER_STOP
		item.tooltip_text = tip
		var style := StyleBoxFlat.new()
		style.bg_color = fill
		style.border_color = edge
		style.set_border_width_all(1)
		style.set_corner_radius_all(4)
		item.add_theme_stylebox_override("panel",style)
		add_child(item)
		cards.append(item)
		return item

	func picture(parent: Control, area: Rect2, texture: Texture2D, nearest: bool, alpha: float = 1.0) -> TextureRect:
		var icon := TextureRect.new()
		icon.position = area.position
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if nearest else CanvasItem.TEXTURE_FILTER_LINEAR
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.focus_mode = Control.FOCUS_NONE
		parent.add_child(icon)
		icon.size = area.size
		icon.texture = texture
		icon.modulate.a = alpha
		return icon

	## Libellé en 12 px centré verticalement ; rend sa largeur arrondie au pixel supérieur.
	func words(parent: Control, text: String, at: Vector2, extent_size: Vector2, color: Color) -> Label:
		var label := Label.new()
		label.text = text
		label.position = at
		label.size = extent_size
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_size_override("font_size",12)
		label.add_theme_color_override("font_color",color)
		parent.add_child(label)
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		return label

	static func measure(label: Label) -> int:
		return ceili(label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x)

	## Pictogramme d'un trait, tiré de la planche des champions du plateau (cellules de 11 px au pas de 12 px).
	static func glyph(id_trait: String) -> Texture2D:
		var texture := AtlasTexture.new()
		texture.atlas = View.CHAMPION_TRAITS_TEXTURE
		texture.region = Rect2(Model.Champions.TRAITS.find(id_trait)*View.CHAMPION_ICON_STEP,0,View.CHAMPION_ICON_SIZE,View.CHAMPION_ICON_SIZE)
		texture.filter_clip = true
		return texture

	func status_card(family: String, entry: Dictionary) -> Panel:
		var icon: String = entry.icon
		var tint: Color = entry.tint
		var spent: bool = entry.spent
		var texture: Texture2D = null
		if icon.begins_with("trait:"): texture = glyph(icon.trim_prefix("trait:"))
		elif icon == "curse": texture = Portraits.icon("malediction_16")
		var item: Panel
		match family:
			"traits": # maquette b3ad0fbd
				item = frame(entry.tip,Color("1b3028"),Color("4c6455").lerp(tint,0.28))
				picture(item,Rect2(6,4,16,16) if icon == "curse" else Rect2(1,1,22,22),texture,true)
				item.size = Vector2(25+measure(words(item,entry.text,Vector2(25,0),Vector2(0,24),Color("dce5d8")))+4,24)
			"guard": # maquette b5f5a18b
				var curse: bool = icon == "curse"
				item = frame(entry.tip,Color("28273a") if curse else Color("182e2d"),Color("646280") if curse else Color("38574d") if icon == "guard_idle" else Color("50716e"))
				if icon in ["guard","guard_idle"]: guard_shield(item,icon == "guard_idle")
				else: picture(item,Rect2(5,3,16,16),texture if curse else Portraits.icon("ennemis_16"),false)
				item.size = Vector2(29+measure(words(item,entry.text,Vector2(23,0),Vector2(0,22),Color("d3afe4") if curse else Color("d4e5e0"))),22)
			"drowned": # maquette 7055ce9e
				var tone: Array = DROWNED_TONES[entry.tone]
				item = frame(entry.tip,Color(tone[0]),Color(tone[1]))
				picture(item,Rect2(5,3,16,16),texture if icon == "curse" else Portraits.icon("soin_24" if icon == "heal" else "biome_marais_24"),false,0.62 if entry.tone == "dry" else 1.0)
				item.size = Vector2(32+measure(words(item,entry.text,Vector2(25,0),Vector2(0,22),Color(tone[2]))),22)
			"revival": # maquette 3a40a7e1
				item = frame(entry.tip,Color("27302c") if spent else Color("222637"),Color("46584d") if spent else Color("4c6455").lerp(tint,0.42))
				picture(item,Rect2(1,0,22,22) if texture is AtlasTexture else Rect2(4,3,16,16),texture,true,0.53 if spent else 1.0)
				item.size = Vector2(29+measure(words(item,entry.text,Vector2(25,0),Vector2(0,22),Color("d4ded2") if spent else Color("ece4ef"))),22)
			"attacker": # attaquants des biomes, maquettes 28ae5a90, dc8f7e35, 76a5b2d8, b07ccb1c et 56681708
				if icon.begins_with("portrait:"): # vignette de la Braise
					var parts: PackedStringArray = icon.split(":")
					item = frame(entry.tip,Color(EMBER_TILE[0]),Color(EMBER_TILE[1]))
					picture(item,Rect2(3,1,20,20),Portraits.enemy(int(parts[1]),int(parts[2])),false)
					item.size = Vector2(26,22)
				else:
					var tone: Array = ATTACKER_TONES[entry.tone]
					item = frame(entry.tip,Color(tone[0]),Color(tone[1]))
					var art: Texture2D = texture if icon == "curse" else Portraits.affix(icon.trim_prefix("affix:")) if icon.begins_with("affix:") else Portraits.icon(icon)
					picture(item,Rect2(5,3,16,16),art,false,0.62 if spent else 1.0)
					item.size = Vector2(32+measure(words(item,entry.text,Vector2(25,0),Vector2(0,22),Color(tone[2]))),22)
			_: # bouclier, maquette d100ac1f
				item = frame(entry.tip,Color("27302c") if spent else Color("192e32"),Color("46584d") if spent else Color("49665d").lerp(tint,0.42))
				if texture != null: picture(item,Rect2(1,1,22,22) if texture is AtlasTexture else Rect2(4,4,16,16),texture,true,0.53 if spent else 1.0)
				var left: int = 25 if texture != null else 7
				var end: int = left+measure(words(item,entry.text,Vector2(left,0),Vector2(0,24),Color("d4ded2") if spent else Color("ece4ef")))+7
				if float(entry.fill) >= 0.0:
					bar(item,Color("32413c"),Rect2(end,9,38,6))
					if float(entry.fill) > 0.0: bar(item,Color("edc871"),Rect2(end,9,maxf(1,roundf(38*float(entry.fill))),6))
					end += 45
				item.size = Vector2(end,24)
		return item

	## Effet temporaire (maquette 7ae98509) : pictogramme du plateau, nom et secondes restantes.
	func effect_card(entry: Dictionary) -> Panel:
		var key: String = entry.key
		var tint: Color = View.FX_BADGE_COLORS.get(key,SLOW_TINT)
		var item: Panel = frame("",Color("172b27").lerp(tint,0.07),Color("4a655a").lerp(tint,0.4))
		var textures: Dictionary = {"slow":Portraits.icon("ralentissement_24"),"mark":View.FX_MARK,"loot":View.FX_LOOT,"volatile":View.FX_VOLATILE}
		picture(item,Rect2(4,3,16,16),textures[key],false)
		var end: int = 27+measure(words(item,EFFECT_WORDS[key],Vector2(23,0),Vector2(0,22),Color("e1e9e2")))
		var clock: Label = words(item,"%d s" % int(entry.seconds),Vector2(end,0),Vector2(23,22),tint.lightened(0.28))
		clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		item.size = Vector2(end+5+maxi(23,measure(clock)),22)
		return item

	func bar(parent: Control, color: Color, area: Rect2) -> void:
		var fill := ColorRect.new()
		fill.color = color
		fill.position = area.position
		fill.size = area.size
		fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(fill)

	## Bouclier de la Gardienne, au dessin et à la palette du repère du plateau ; atténué sans voisin protégé.
	func guard_shield(parent: Control, muted: bool) -> void:
		var shape := PackedVector2Array([Vector2(7,7),Vector2(12,5),Vector2(17,7),Vector2(16,12),Vector2(12,16),Vector2(8,12),Vector2(7,7)])
		var fill := Polygon2D.new()
		fill.polygon = shape
		fill.color = Color("7c9c9b") if muted else Color("bde4e9")
		parent.add_child(fill)
		var outline := Line2D.new()
		outline.points = shape
		outline.width = 1.5
		outline.default_color = Color("172b33")
		outline.antialiased = true
		parent.add_child(outline)
		var detail := Line2D.new()
		detail.points = PackedVector2Array([Vector2(12,8),Vector2(12,13)])
		detail.width = 1.0
		detail.default_color = Color("467482")
		parent.add_child(detail)
