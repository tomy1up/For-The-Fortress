extends SceneTree
## Écran des talents, première moitié du lot 5 « Boutique et talents » (v0.301, branchement demandé par le porteur : « Oui, lot 5 »).
## Maquettes de Codex acceptées pour le prototype : pictogrammes (89b89949), en-tête (ddb37627), prochain palier (cb24e403), prérequis
## (8f820d37) et confirmation de réinitialisation (1ed8b98f). Rendu seulement : aucune règle ni valeur de jeu ne change, le profil n'est jamais
## modifié par l'affichage. Scénarios repris des scripts d'atelier de Codex, puis étendus à tous les nœuds, points et paliers.
const Screen = preload("res://scripts/meta_screen.gd")
const TalentMarks = preload("res://scripts/talent_marks.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Linked = preload("res://scripts/meta_talents_linked.gd")
const Experience = preload("res://scripts/talent_experience.gd")
const Fixture = preload("res://tests/xp_fixture.gd")

## Réglages écrits dans les maquettes de Codex (et non relus dans le jeu, pour qu'une constante modifiée par erreur soit vue).
const ICONS: Dictionary = {0:"forteresse",1:"degats",3:"rebond",4:"malediction",5:"explosion",6:"portee"}
const ICON_AT := Vector2(9,4)
const NODE_SCALE := Vector2(42.0/52.0,42.0/52.0)
const EMBLEMS: Array[String] = ["res://assets/ui/icons/alliance_48.png","res://assets/ui/icons/horde_48.png"]
const TALENT_24 := "res://assets/ui/icons/talent_24.png"
const XP_24 := "res://assets/ui/icons/xp_24.png"
const HEADER_EMBLEM := Rect2(32,18,38,38)
const STATUS := Rect2(32,62,384,39)
const PROGRESS := Rect2(924,52,324,52)
const XP_TONES: Array[String] = ["9ad4f5","edac83"]
const CHIP_SIZE := Vector2(28,22)
const TIER_COUNT := 3456 # 192 répartitions × 3 arbres × 6 paliers, comme la maquette
const PREREQ_SHEETS := 756
const PREREQ_MARKS := 72
const RESET_NAMES: Array[String] = ["Alliance des Royaumes","Horde des Cendres"]

var checks := 0
var failures := 0
var reached: Array[String] = [] # parties menées à leur terme (une erreur d'exécution arrête une fonction sans compter d'échec)

func _initialize() -> void: call_deferred("run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		if failures <= 40: push_error(message)

func run() -> void:
	await verify_nodes()
	await verify_header()
	await verify_tiers()
	await verify_prerequisites()
	await verify_reset()
	await verify_redraw()
	verify_export()
	check(reached == ["noeuds","entete","paliers","prerequis","reinitialisation","redessin","export"],"Toutes les parties vont à leur terme : %s" % str(reached))
	print("TALENTS_V301_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func screen_for(profile: RefCounted, faction: int) -> Screen:
	var screen := Screen.new();root.add_child(screen);screen.open(profile,faction)
	return screen

func record_points(p: Profile, faction: int, amount: int) -> void:
	for _point in range(amount):
		var bank: Dictionary = p.data.banks[faction]
		for index in range(bank.ranks.size()):
			if p.allocate(faction,index): break

# --- Pictogrammes (89b89949) -----------------------------------------------------------------------------------------------------------------
func glyph_for(effect: Dictionary) -> int:
	if effect.has("hp"): return 0
	if effect.has("range"): return 6
	if effect.has("curse"): return 4
	if effect.has("secondary"): return 3 if effect.get("types",[]) == [3] else 5
	return 1

## Dessin attendu d'un nœud : rang, pictogramme à sa taille native, puis les marques d'avant la v0.301 (étoile, pastille, coins).
func node_plan(node: Button, strength: float) -> Array:
	var font: Font = node.get_theme_font("font")
	var width: float = font.get_string_size(node.rank_text,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
	var steps: Array = [["transform",Vector2.ZERO,0.0,NODE_SCALE],["text",font,Vector2((52-width)/2,48),node.rank_text,15,Color("efdfae")],
		["transform",Vector2.ZERO,0.0,Vector2.ONE],["texture",load("res://assets/ui/icons/%s_24.png" % ICONS[node.glyph]),ICON_AT,Color(1,1,1,strength)],
		["transform",Vector2.ZERO,0.0,NODE_SCALE]]
	if node.major:
		var star := Vector2(9,9)
		steps.append(["polygon",PackedVector2Array([star+Vector2(0,-6),star+Vector2(2,-2),star+Vector2(6,0),star+Vector2(2,2),star+Vector2(0,6),star+Vector2(-2,2),star+Vector2(-6,0),star+Vector2(-2,-2)]),Color("f0d38b") if node.lit else Color("84734e")])
	var badge := Vector2(44,8)
	var color: Color = Color("a9d48a") if node.state == "available" else Color("e5c779") if node.state in ["maximum","unfunded","capped"] else Color("9ba89f")
	steps.append(["circle",badge,8.0,Color("101b16"),true,-1.0,false]);steps.append(["arc",badge,8.0,0.0,TAU,24,color,1.0,true])
	if node.state in ["locked","blocked","prerequisite"]:
		steps.append(["arc",badge+Vector2(0,-1),3.0,PI,TAU,10,color,1.5,true]);steps.append(["rect",Rect2(badge+Vector2(-4,-1),Vector2(8,6)),color,false,1.5])
	else:
		var symbol: String = {"available":"+","maximum":"✓","exclusive":"×","unfunded":"!","capped":"!"}.get(node.state,"?")
		steps.append(["text",font,badge+Vector2(-font.get_string_size(symbol,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x/2,4),symbol,13,color])
	if node.highlighted:
		for pair in [[Vector2(-3,-3),Vector2(1,1)],[Vector2(55,-3),Vector2(-1,1)],[Vector2(55,55),Vector2(-1,-1)],[Vector2(-3,55),Vector2(1,-1)]]:
			steps.append(["line",pair[0],pair[0]+Vector2(pair[1].x*7,0),Color("f0e6bf"),2.0,true])
			steps.append(["line",pair[0],pair[0]+Vector2(0,pair[1].y*7),Color("f0e6bf"),2.0,true])
	return steps

func node_profile(faction: int, kind: String) -> Profile:
	var p := Profile.new("")
	if kind in ["mixte","mixte_bloque"]:
		Fixture.unlock(p,faction,22)
		for index in [0,5,6,1,7,9]:
			while Linked.allocation_error(p.data.banks[faction].ranks,index,22,faction).is_empty():
				var current: Array = p.data.banks[faction].ranks.duplicate();current[index] += 1;p.data.banks[faction].ranks = current
	elif kind == "plafond":
		p.data.banks[faction].xp = 10000;p.data.banks[faction].points = Experience.points_for_xp(10000);record_points(p,faction,51)
	p.blocked = kind in ["bloque","mixte_bloque"]
	return p

func verify_nodes() -> void:
	var seen: Dictionary = {}
	for faction in range(2):
		for kind in ["neuf","mixte","plafond","bloque","mixte_bloque"]:
			var p := node_profile(faction,kind)
			var before := JSON.stringify(p.data)
			var screen := screen_for(p,faction)
			var ranks: Array = Linked.normalize(p.data.banks[faction].ranks)
			for focus in [0,9,40]:
				screen.nodes[focus].grab_focus()
				for index in range(Linked.NODE_COUNT):
					var node = screen.nodes[index]
					var definition: Dictionary = Linked.node(faction,index)
					var available: bool = not p.blocked and Linked.allocation_error(ranks,index,int(p.data.banks[faction].points),faction).is_empty()
					var lit: bool = available or ranks[index] > 0
					check(node.glyph == glyph_for(definition.effect) and node.lit == lit and node.highlighted == (index == focus),"Nœud %d (%s) : catégorie, éclairage et sélection" % [index,kind])
					var strength: float = 1.0 if lit else 0.44 if p.blocked else 0.64
					check(node.plan() == node_plan(node,strength),"Nœud %d (%s, %s) : pictogramme %s à %d %% et marques d'origine" % [index,kind,["Alliance","Horde"][faction],ICONS.get(node.glyph,"?"),int(strength*100)])
					seen[node.glyph] = true
			check(JSON.stringify(p.data) == before,"Le profil n'est pas modifié par l'affichage des nœuds (%s)" % kind)
			screen.free()
	check(seen.keys().size() == 6,"Les six pictogrammes apparaissent dans les arbres : %s" % str(seen.keys()))
	for glyph in ICONS:
		var picture: Texture2D = TalentMarks.EFFECT_ICONS[glyph]
		check(picture == load("res://assets/ui/icons/%s_24.png" % ICONS[glyph]) and picture.get_size() == Vector2(24,24),"Motif %s du lot 5A en 24 px" % ICONS[glyph])
	reached.append("noeuds")

# --- En-tête (ddb37627) ----------------------------------------------------------------------------------------------------------------------
func readable(value: int) -> String:
	var digits := str(value)
	var split := digits.length()-3
	while split > 0:
		digits = digits.insert(split," ");split -= 3
	return digits

func style_is(panel: Control, fill: String, edge: String, radius: int, width: int) -> bool:
	var style: StyleBoxFlat = panel.get_theme_stylebox("panel")
	return style.bg_color == Color(fill) and (width == 0 or style.border_color == Color(edge)) and style.border_width_top == width and style.border_width_left == width and style.corner_radius_top_left == radius and style.corner_radius_bottom_right == radius

## Taille d'un libellé construit comme dans les scripts de Codex : taille posée avant la police (le moteur la relève alors à la hauteur de la
## police par défaut), avec retour à la ligne pour l'en-tête (`label_at`), sans pour la fenêtre (`text_at`).
func codex_size(parent: Control, text: String, area: Rect2, font_size: int, wrap: bool) -> Vector2:
	var reference := Label.new();reference.text = text;reference.position = area.position;reference.size = area.size
	reference.add_theme_font_size_override("font_size",font_size)
	if wrap: reference.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(reference)
	var measured: Vector2 = reference.size
	reference.free()
	return measured

func text_is(label: Label, text: String, area: Rect2, font_size: int, ink: String, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> bool:
	var fits: bool = label.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x <= area.size.x
	var wrap: bool = label.autowrap_mode != TextServer.AUTOWRAP_OFF
	return label.text == text and label.position == area.position and label.size == codex_size(label.get_parent(),text,area,font_size,wrap) and label.get_theme_font_size("font_size") == font_size \
		and label.get_theme_color("font_color") == Color(ink) and label.horizontal_alignment == align and label.vertical_alignment == VERTICAL_ALIGNMENT_CENTER \
		and label.mouse_filter == Control.MOUSE_FILTER_IGNORE and fits

func picture_is(item: Control, path: String, area: Rect2) -> bool:
	return item is TextureRect and item.texture == load(path) and item.get_rect() == area and item.expand_mode == TextureRect.EXPAND_IGNORE_SIZE \
		and item.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED and item.mouse_filter == Control.MOUSE_FILTER_IGNORE

func verify_header_values(screen: Screen, faction: int, label: String) -> void:
	var bank: Dictionary = screen.profile.data.banks[faction]
	var header = screen.header
	var points: int = int(bank.points);var xp: int = int(bank.xp)
	var free: int = points-Linked.spent(bank.ranks)
	var capped: bool = points == 51
	var tone: String = XP_TONES[faction]
	check(header.get_parent() == screen and header.position == Vector2.ZERO and header.mouse_filter == Control.MOUSE_FILTER_IGNORE and screen.heading.position.x == 78.0,"%s : calque d'en-tête et titre décalé à x = 78" % label)
	check(picture_is(header.emblem,EMBLEMS[faction],HEADER_EMBLEM) and header.emblem.visible,"%s : emblème de la faction en 38 px à (32, 18)" % label)
	check(header.status.visible and header.status.get_rect() == STATUS and style_is(header.status,"152d24","3c5847",5,1) and header.status.mouse_filter == Control.MOUSE_FILTER_STOP and header.status.tooltip_text == screen.balance.tooltip_text and screen.balance.tooltip_text.contains("PO"),"%s : compteur de points, infobulle des points et des PO" % label)
	check(picture_is(header.status.get_child(0),TALENT_24,Rect2(8,7,24,24)),"%s : pictogramme talent du compteur" % label)
	check(text_is(header.free_label,"%d à placer" % free,Rect2(40,0,145,39),18,"f0d48a" if free > 0 else "c3cbc0"),"%s : %d à placer" % [label,free])
	check(header.status.get_child(2).get_rect() == Rect2(190,8,1,23) and style_is(header.status.get_child(2),"40564b","",5,0),"%s : séparateur du compteur" % label)
	check(text_is(header.unlocked_label,"%d / 51 débloqués" % points,Rect2(204,0,171,39),15,"d0d5bd"),"%s : %d / 51 débloqués" % [label,points])
	check(header.progress.visible and header.progress.get_rect() == PROGRESS and style_is(header.progress,"132820","374d41",5,1) and header.progress.mouse_filter == Control.MOUSE_FILTER_STOP and header.progress.tooltip_text == screen.xp_label.tooltip_text and screen.xp_label.tooltip_text.contains("première victoire"),"%s : panneau du prochain point et son infobulle" % label)
	check(picture_is(header.progress.get_child(0),XP_24,Rect2(8,4,24,24)),"%s : pictogramme d'XP" % label)
	check(text_is(header.next_label,"Plafond atteint" if capped else "Prochain point",Rect2(38,1,139,27),15,"e3dfc5"),"%s : titre du panneau" % label)
	check(header.remaining_label.visible == not capped and header.rail.visible == not capped,"%s : reste et jauge seulement sous le plafond" % label)
	if not capped:
		var lower: int = Experience.xp_for_points(points);var upper: int = Experience.xp_for_points(points+1)
		var portion: float = float(xp-lower)/float(upper-lower)
		check(text_is(header.remaining_label,"Encore %d XP" % (upper-xp),Rect2(177,1,137,27),13,tone,HORIZONTAL_ALIGNMENT_RIGHT),"%s : encore %d XP" % [label,upper-xp])
		check(header.rail.get_rect() == Rect2(9,43,306,4) and style_is(header.rail,"0b1713","",5,0),"%s : rail de la jauge" % label)
		check(header.fill.visible == (portion > 0.0) and is_equal_approx(header.fill.size.x,306.0*portion) and header.fill.position == Vector2(9,43) and header.fill.size.y == 4.0 and style_is(header.fill,tone,"",5,0),"%s : jauge à %.3f de l'intervalle" % [label,portion])
	else:
		check(not header.fill.visible,"%s : pas de jauge au plafond" % label)
	check(text_is(header.total_label,"XP cumulée · "+readable(xp),Rect2(38,25,275,17),12,"b6c8bc"),"%s : XP cumulée %s" % [label,readable(xp)])
	check(screen.balance.self_modulate.a == 0.0 and screen.xp_label.self_modulate.a == 0.0 and screen.xp_bar.self_modulate.a == 0.0 and screen.balance.mouse_filter == Control.MOUSE_FILTER_IGNORE and screen.xp_label.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : libellés d'origine transparents, texte conservé" % label)
	check(screen.balance.text.ends_with("%d XP" % xp) and (capped or screen.xp_label.text.ends_with("%d XP" % (Experience.xp_for_points(points+1)-xp))),"%s : libellés d'origine à jour" % label)

func verify_header() -> void:
	check(readable(0) == "0" and TalentMarks.readable_number(999) == "999" and TalentMarks.readable_number(1000) == "1 000" and TalentMarks.readable_number(2353) == "2 353" and TalentMarks.readable_number(1000000000) == "1 000 000 000","Milliers séparés par une espace")
	for faction in range(2):
		for points in range(52):
			for late in [false,true]:
				if late and points == 51: continue
				var p := Profile.new("")
				var bank: Dictionary = p.data.banks[faction]
				bank.xp = Experience.xp_for_points(points+1)-1 if late else Experience.xp_for_points(points)
				bank.points = Experience.points_for_xp(bank.xp)
				record_points(p,faction,points/2)
				var before := JSON.stringify(p.data)
				var screen := screen_for(p,faction)
				check(int(bank.points) == points,"Profil de %d points" % points)
				verify_header_values(screen,faction,"%s, %d points%s" % [["Alliance","Horde"][faction],points," (juste avant le suivant)" if late else ""])
				check(JSON.stringify(p.data) == before,"L'en-tête ne modifie pas le profil (%d points)" % points)
				screen.free()
		# Ateliers de Codex : 1 750 XP et 5 points placés, puis un point de plus ; un milliard d'XP ; sauvegarde à vérifier.
		var p := Profile.new("");var bank: Dictionary = p.data.banks[faction]
		bank.xp = 1750;bank.points = Experience.points_for_xp(1750);record_points(p,faction,5)
		var screen := screen_for(p,faction)
		verify_header_values(screen,faction,"Atelier 1 750 XP")
		var spent: int = Linked.spent(p.data.banks[faction].ranks) # chaque point remplace la banque de la faction
		screen._allocate(1)
		check(Linked.spent(p.data.banks[faction].ranks) == spent+1,"Un point placé au clavier ou à la souris")
		verify_header_values(screen,faction,"Après un point placé")
		screen._request_reset();screen.confirm.confirmed.emit()
		verify_header_values(screen,faction,"Après réinitialisation")
		screen.free()
		p = Profile.new("");bank = p.data.banks[faction];bank.xp = 1000000000;bank.points = Experience.points_for_xp(bank.xp)
		screen = screen_for(p,faction)
		verify_header_values(screen,faction,"Un milliard d'XP")
		screen.free()
		p = Profile.new("");p.blocked = true;p.error = "Contrôle de la sauvegarde"
		screen = screen_for(p,faction)
		var header = screen.header
		check(header.emblem.visible and header.emblem.texture == load(EMBLEMS[faction]) and screen.heading.position.x == 78.0 and not header.status.visible and not header.progress.visible,"Sauvegarde à vérifier : emblème seul, compteurs retirés")
		check(screen.balance.self_modulate.a == 1.0 and screen.xp_label.self_modulate.a == 1.0 and screen.xp_bar.self_modulate.a == 1.0 and screen.balance.mouse_filter == Control.MOUSE_FILTER_STOP and screen.xp_label.mouse_filter == Control.MOUSE_FILTER_STOP,"Sauvegarde à vérifier : l'alerte d'origine revient avec son infobulle")
		check(screen.balance.text.contains("indisponibles") and screen.xp_label.text == "XP indisponible","Sauvegarde à vérifier : valeurs masquées")
		screen.free()
	reached.append("entete")

# --- Prochain palier (cb24e403) --------------------------------------------------------------------------------------------------------------
func invest(profile: Profile, faction: int, tree: int, count: int) -> void:
	for _point in range(count):
		var bank: Dictionary = profile.data.banks[faction]
		for local in range(21):
			var i := Linked.index_for(tree,local)
			if Linked.allocation_error(bank.ranks,i,bank.points,faction).is_empty():
				profile.allocate(faction,i);break

func tier_profile(faction: int, allocations: Array[int], blocked: bool = false) -> Profile:
	var profile := Profile.new("")
	var bank: Dictionary = profile.data.banks[faction]
	bank.points = mini(51,allocations[0]+allocations[1]+allocations[2]+3)
	bank.xp = Experience.xp_for_points(bank.points)
	for tree in range(3): invest(profile,faction,tree,allocations[tree])
	profile.blocked = blocked;profile.error = "Contrôle de la sauvegarde" if blocked else ""
	return profile

var tier_checks := 0

func verify_tier_chips(screen: Screen, label: String) -> void:
	var ranks: Array = Linked.normalize(screen.profile.data.banks[screen.faction].ranks)
	for tree in range(3):
		var chip = screen.tier_chips[tree]
		var row := -1
		for tier in range(1,7):
			var threshold: int = Linked.THRESHOLDS[tier]
			var spent: int = mini(threshold,Linked.lower_spent(ranks,tree,tier))
			tier_checks += 1
			check(screen.tier_labels[tree*7+tier].text == str(threshold) and screen.tier_labels[tree*7+tier].tooltip_text.contains("%d/%d" % [spent,threshold]),"%s, arbre %d : seuil %d et son infobulle" % [label,tree,threshold])
			if row < 0 and spent < threshold and not screen.profile.blocked: row = tier
		for tier in range(7):
			check(screen.tier_labels[tree*7+tier].self_modulate.a == (0.0 if tier == row else 1.0),"%s, arbre %d : seul le chiffre du palier jaugé s'efface" % [label,tree])
		check(chip.visible == (row >= 0) and chip.get_parent() == screen.tracks[tree],"%s, arbre %d : une jauge au premier palier fermé" % [label,tree])
		if row < 0: continue
		var threshold: int = Linked.THRESHOLDS[row]
		var spent: int = mini(threshold,Linked.lower_spent(ranks,tree,row))
		var value := "%d/%d" % [spent,threshold]
		var font: Font = ThemeDB.fallback_font
		check(chip.position == Vector2(1,screen.tier_labels[tree*7+row].position.y-2) and chip.size == CHIP_SIZE and chip.mouse_filter == Control.MOUSE_FILTER_IGNORE and style_is(chip,"152720","42564d",3,1),"%s, arbre %d : capsule de 28 × 22 px sur le seuil %d" % [label,tree,threshold])
		check(chip.caption.size == Vector2(28,16) and chip.caption.plan() == [["text",font,Vector2((28-font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x)*0.5,12.0),value,10,Color("c3cec4")]] and font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x <= 28,"%s, arbre %d : ratio %s centré en 10 px" % [label,tree,value])
		check(chip.rail.get_rect() == Rect2(3,17,22,2) and chip.rail.color == Color("101915") and chip.fill.visible == (spent > 0) and chip.fill.position == Vector2(3,17) and is_equal_approx(chip.fill.size.x,22.0*spent/threshold) and chip.fill.size.y == 2.0 and chip.fill.color == Color("9bbaaa"),"%s, arbre %d : jauge %s" % [label,tree,value])

func verify_tiers() -> void:
	var screen := Screen.new();root.add_child(screen)
	tier_checks = 0
	for faction in range(2):
		for tree in range(3):
			for filled in range(32):
				var counts: Array[int] = [0,0,0];counts[tree] = filled
				var profile := tier_profile(faction,counts)
				var before := JSON.stringify(profile.data)
				screen.open(profile,faction)
				verify_tier_chips(screen,"%s, %d points dans l'arbre %d" % [["Alliance","Horde"][faction],filled,tree])
				check(JSON.stringify(profile.data) == before,"Les jauges ne modifient pas le profil")
	check(tier_checks == TIER_COUNT,"%d seuils contrôlés, comme la maquette : %d" % [TIER_COUNT,tier_checks])
	screen.open(tier_profile(1,[27,12,12]),1)
	verify_tier_chips(screen,"Horde avancée")
	check(screen.tier_chips[0].visible and screen.tier_chips[0].caption.value == "27/30","Horde avancée : 27/30 au palier 30")
	for faction in range(2):
		screen.open(tier_profile(faction,[0,0,0],true),faction)
		verify_tier_chips(screen,"Sauvegarde à vérifier")
		check(not screen.tier_chips[0].visible and not screen.tier_chips[1].visible and not screen.tier_chips[2].visible,"Sauvegarde à vérifier : aucune jauge")
	# Seuil franchi au clavier (atelier « alliance_seuil ») : 4/5, Espace sur le premier talent, puis 5/10.
	screen.open(tier_profile(0,[4,0,0]),0)
	screen.nodes[0].grab_focus()
	check(screen.tier_chips[0].caption.value == "4/5","Seuil 5 à 4/5 avant le point")
	for down in [true,false]:
		var key := InputEventKey.new();key.keycode = KEY_SPACE;key.pressed = down;root.push_input(key)
	await process_frame
	check(screen.boards[0].opened[1] and screen.tier_chips[0].caption.value == "5/10" and screen.tier_chips[0].position.y == screen.tier_labels[2].position.y-2,"Le palier 5 s'ouvre au clavier et la jauge passe au seuil 10 : %s" % screen.tier_chips[0].caption.value)
	verify_tier_chips(screen,"Après le seuil franchi")
	screen.free()
	reached.append("paliers")

# --- Prérequis (8f820d37) --------------------------------------------------------------------------------------------------------------------
func prereq_profile(faction: int, tree: int, build: bool, blocked: bool = false) -> Profile:
	var p := Profile.new("")
	var bank: Dictionary = p.data.banks[faction]
	bank.points = 12;bank.xp = Experience.xp_for_points(12)
	if build:
		for i in [0,0,0,0,0,5,5,5]: p.allocate(faction,Linked.index_for(tree,i))
	p.blocked = blocked;p.error = "Contrôle de la sauvegarde" if blocked else ""
	return p

func prereq_plan(index: int) -> Array:
	var route: PackedVector2Array = Screen.TreeTracks.link_route(index)
	var tint := Color("acd7c9")
	var last: Vector2 = route[-1]
	var m: Rect2 = Rect2(Screen.TreeTracks.button_position(Linked.parent_index(index)),Vector2(42,42)).grow(4)
	return [["polyline",route,Color("162b26"),5.0,true],["polyline",route,tint,2.0,true],
		["polygon",PackedVector2Array([last+Vector2(0,1),last+Vector2(-4,-4),last+Vector2(4,-4)]),tint],
		["polyline",PackedVector2Array([m.position+Vector2(6,5),m.position+Vector2(0,5),Vector2(m.position.x,m.end.y-5),Vector2(m.position.x+6,m.end.y-5)]),tint,1.5,true],
		["polyline",PackedVector2Array([Vector2(m.end.x-6,m.position.y+5),Vector2(m.end.x,m.position.y+5),m.end-Vector2(0,5),m.end-Vector2(6,5)]),tint,1.5,true]]

## Repère attendu : dans l'arbre du talent consulté, seulement si son parent direct reste à terminer et que la progression est disponible.
func verify_prereq_marks(screen: Screen, index: int, label: String) -> bool:
	var ranks: Array = Linked.normalize(screen.profile.data.banks[screen.faction].ranks)
	var position: Vector2i = Linked.coordinates(index)
	var wanted: bool = not screen.profile.blocked and ranks[index] < Linked.MAX_RANKS[position.y] and Linked.parent_index(index) >= 0 and not Linked.parent_complete(ranks,index)
	check(wanted == (screen._node_state(index) == "prerequisite"),"%s : état « prerequisite » du talent %d" % [label,index])
	for tree in range(3):
		var mark = screen.prerequisites[tree]
		var expected: Array = prereq_plan(index) if wanted and tree == position.x else []
		check(mark.plan() == expected and mark.get_parent() == screen.tracks[tree] and screen.tracks[tree].get_child(-1) == mark and mark.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : repère du talent %d dans l'arbre %d" % [label,index,tree])
	return wanted

func verify_prerequisites() -> void:
	var screen := Screen.new();root.add_child(screen)
	var sheets := 0;var marks := 0
	for faction in range(2):
		for tree in range(3):
			for blocked in [false,true]:
				var p := prereq_profile(faction,tree,false,blocked)
				screen.open(p,faction)
				var before := JSON.stringify(p.data)
				for index in range(Linked.NODE_COUNT):
					screen._inspect(index);sheets += 1
					if verify_prereq_marks(screen,index,"%s, arbre %d%s" % [["Alliance","Horde"][faction],tree,", bloqué" if blocked else ""]): marks += 1
				check(JSON.stringify(p.data) == before,"Les repères ne modifient pas le profil")
	check(sheets == PREREQ_SHEETS and marks == PREREQ_MARKS,"%d fiches et %d prérequis repérés, comme la maquette : %d et %d" % [PREREQ_SHEETS,PREREQ_MARKS,sheets,marks])
	# Ateliers : talent majeur de l'Alliance, longue flèche de la Horde, au focus ; puis parent terminé.
	for sample in [[0,0,9],[1,2,18]]:
		var child := Linked.index_for(sample[1],sample[2])
		screen.open(prereq_profile(sample[0],sample[1],false),sample[0])
		screen.nodes[child].grab_focus()
		check(screen.inspected == child and verify_prereq_marks(screen,child,"Atelier %d" % child),"Le focus sur le talent %d montre son prérequis" % child)
		screen.nodes[Linked.index_for(sample[1],0)].grab_focus()
		check(not verify_prereq_marks(screen,screen.inspected,"Retour au premier talent"),"Le repère disparaît en changeant de talent")
	screen.open(prereq_profile(0,0,true),0)
	screen.nodes[Linked.index_for(0,7)].grab_focus()
	check(not verify_prereq_marks(screen,screen.inspected,"Parent terminé") and screen._node_state(screen.inspected) == "available","Parent terminé : flèche habituelle")
	# Après un point : le parent terminé efface le repère sur le talent consulté.
	var p := prereq_profile(0,0,false)
	screen.open(p,0)
	var child := Linked.index_for(0,7) # parent direct sur la première rangée, rang 3
	screen._inspect(child)
	check(verify_prereq_marks(screen,child,"Avant les points du parent"),"Parent à terminer avant les points")
	for _rank in range(Linked.MAX_RANKS[Linked.coordinates(Linked.parent_index(child)).y]): screen._allocate(Linked.parent_index(child))
	screen._inspect(child)
	check(not verify_prereq_marks(screen,child,"Parent terminé par les points"),"Le repère disparaît quand le parent est terminé")
	screen.free()
	reached.append("prerequis")

# --- Confirmation de réinitialisation (1ed8b98f) ---------------------------------------------------------------------------------------------
func reset_sample(faction: int, example: int) -> Screen:
	var profile := Profile.new("")
	for camp in range(2):
		var bank: Dictionary = profile.data.banks[camp]
		bank.points = 51 if camp == 1 and example == 3 else [8,17][camp]
		bank.resource = [235,68][camp]
		bank.xp = Experience.xp_for_points(bank.points)
	for camp in range(2):
		record_points(profile,camp,51 if camp == 1 and example == 3 else 1 if camp == 0 and example == 2 else [5,10][camp])
	return screen_for(profile,faction)

func key(window: Window, code: Key) -> void:
	for down in [true,false]:
		var event := InputEventKey.new();event.keycode = code;event.pressed = down;window.push_input(event)

func amount_is(panel: Control, title: String, value: String, at: Vector2, fill: String, edge: String) -> bool:
	return panel is Panel and panel.position == at and panel.size == Vector2(214,74) and style_is(panel,fill,edge,7,1) and panel.mouse_filter == Control.MOUSE_FILTER_IGNORE \
		and dialog_text_is(panel.get_child(0),title,Rect2(0,7,214,21),14,"c4ceba",HORIZONTAL_ALIGNMENT_CENTER) \
		and dialog_text_is(panel.get_child(1),value,Rect2(0,28,214,39),30,"f2ead0",HORIZONTAL_ALIGNMENT_CENTER)

## Libellé de la fenêtre : même réglage que `text_is`, sans retour à la ligne (la maquette pose la taille avant la police).
func dialog_text_is(label: Label, text: String, area: Rect2, font_size: int, ink: String, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> bool:
	return text_is(label,text,area,font_size,ink,align) and label.autowrap_mode == TextServer.AUTOWRAP_OFF

func verify_sheet(screen: Screen, label: String) -> void:
	var quote: Dictionary = screen.reset_quote
	var side: int = quote.faction
	var sheet = screen.reset_sheet
	var parts: Array = sheet.get_children()
	check(screen.confirm.visible and screen.shield.visible and screen.shield.color == Color("030906a6") and screen.shield.mouse_filter == Control.MOUSE_FILTER_IGNORE and screen.shield.get_parent() == screen and screen.shield.anchor_right == 1.0 and screen.shield.anchor_bottom == 1.0 and screen.shield.get_index() == screen.get_child_count()-1,"%s : voile #030906a6 sur l'écran" % label)
	check(screen.confirm.get_label().self_modulate.a == 0.0 and screen.confirm.dialog_text.contains("%d → %d" % [quote.free_before,quote.free_after]),"%s : texte d'origine conservé, transparent" % label)
	check(sheet.get_parent() == screen.confirm and sheet.mouse_filter == Control.MOUSE_FILTER_IGNORE and parts.size() == 11,"%s : fiche dans la fenêtre" % label)
	check(picture_is(parts[0],EMBLEMS[side],Rect2(0,0,38,38)),"%s : emblème en 38 px" % label)
	check(dialog_text_is(parts[1],RESET_NAMES[side],Rect2(46,2,420,32),19,["b8dbf4","ffc69d"][side]),"%s : nom de la faction" % label)
	check(dialog_text_is(parts[2],"Gratuit",Rect2(472,2,138,32),15,"e1cf9d",HORIZONTAL_ALIGNMENT_RIGHT) and quote.price == 0,"%s : « Gratuit » au tarif de 0 PO" % label)
	check(picture_is(parts[3],TALENT_24,Rect2(0,45,24,24)) and dialog_text_is(parts[4],"Points à placer",Rect2(28,44,582,25),16,"dedac2"),"%s : points à placer" % label)
	check(amount_is(parts[5],"Avant",str(quote.free_before),Vector2(0,75),"172b25","40564b"),"%s : avant %d" % [label,quote.free_before])
	check(amount_is(parts[6],"Après",str(quote.free_after),Vector2(396,75),["233e4b","49352b"][side],["7ba9c0","bf8d6a"][side]),"%s : après %d" % [label,quote.free_after])
	check(dialog_text_is(parts[7],"→",Rect2(223,80,164,34),28,"d7c69a",HORIZONTAL_ALIGNMENT_CENTER),"%s : flèche" % label)
	check(dialog_text_is(parts[8],"+%d %s" % [quote.active,"point rendu" if quote.active == 1 else "points rendus"],Rect2(223,114,164,24),15,"d7c69a",HORIZONTAL_ALIGNMENT_CENTER),"%s : +%d rendus" % [label,quote.active])
	check(dialog_text_is(parts[9],"Les talents appris sont retirés. Vous gardez vos PO et votre XP.",Rect2(0,160,610,25),15,"d7dfd1") and dialog_text_is(parts[10],"L’autre faction garde ses talents.",Rect2(0,185,610,22),14,"b4c6b7"),"%s : conséquences" % label)
	check(screen.confirm.get_ok_button().text == "Réinitialiser les talents" and screen.confirm.get_cancel_button().text == "Annuler" and screen.confirm.get_cancel_button().has_focus(),"%s : boutons, focus sur Annuler" % label)
	# La fenêtre place la fiche comme son texte, dans sa zone intérieure (610 px à l'écran ; sans affichage, le moteur la réduit).
	check(sheet.position == Vector2(20,20) and sheet.get_rect() == screen.confirm.get_label().get_rect(),"%s : fiche dans la zone intérieure de la fenêtre" % label)

func verify_reset() -> void:
	for index in range(4):
		var faction := index%2
		var screen := reset_sample(faction,index)
		var bank: Dictionary = screen.profile.data.banks[faction]
		var before := JSON.stringify(screen.profile.data)
		var previous: Dictionary = bank.duplicate(true)
		var other := JSON.stringify(screen.profile.data.banks[1-faction])
		check(not screen.shield.visible,"Atelier %d : pas de voile avant la demande" % index)
		screen._request_reset()
		verify_sheet(screen,"Atelier %d" % index)
		check(JSON.stringify(screen.profile.data) == before,"Atelier %d : ouvrir la fenêtre ne change rien" % index)
		if index in [0,2]:
			key(screen.confirm,KEY_ENTER if index == 0 else KEY_SPACE)
		else:
			if index == 3: bank.resource += 1
			screen.confirm.get_ok_button().grab_focus()
			await process_frame
			key(screen.confirm,KEY_SPACE)
		await process_frame
		check(not screen.confirm.visible and not screen.shield.visible,"Atelier %d : fenêtre et voile fermés au clavier" % index)
		check(JSON.stringify(screen.profile.data.banks[1-faction]) == other,"Atelier %d : l'autre faction garde ses talents" % index)
		if index == 1:
			bank = screen.profile.data.banks[faction] # la réinitialisation remplace la banque de la faction
			check(bank.points == previous.points and bank.xp == previous.xp and bank.resource == previous.resource and bank.resets == previous.resets+1 and Linked.spent(bank.ranks) == 0,"Confirmation au clavier : talents retirés, PO, XP et points gardés")
		elif index == 3:
			check(Linked.spent(bank.ranks) == 51 and screen.notice.text.contains("préparation a changé"),"Aperçu devenu obsolète : rien n'est retiré")
		else:
			check(JSON.stringify(screen.profile.data) == before,"Annulation au clavier : rien ne change")
		screen.free()
	var screen := reset_sample(0,2)
	screen._request_reset()
	check(screen.reset_sheet.returned.text == "+1 point rendu","Un seul point : « point rendu » au singulier")
	screen.close()
	check(not screen.confirm.visible and not screen.shield.visible,"Fermer l'écran retire la fenêtre et le voile")
	screen.free()
	screen = reset_sample(1,0)
	screen._request_reset();screen.confirm.canceled.emit()
	check(not screen.shield.visible and screen.reset_quote.is_empty(),"Annuler retire le voile")
	screen.profile.data.banks[1].ranks = Linked.empty_ranks();screen.refresh();screen._request_reset()
	check(screen.reset_button.disabled and not screen.confirm.visible and not screen.shield.visible,"Aucun talent investi : bouton désactivé, pas de fenêtre")
	screen.free()
	reached.append("reinitialisation")

# --- Redessin --------------------------------------------------------------------------------------------------------------------------------
func verify_redraw() -> void:
	var p := prereq_profile(0,0,false)
	var screen := screen_for(p,0)
	await process_frame
	var counts: Array[int] = [0,0]
	screen.prerequisites[0].draw.connect(func() -> void: counts[0] += 1)
	screen.tier_chips[0].caption.draw.connect(func() -> void: counts[1] += 1)
	screen._inspect(Linked.index_for(0,7))
	await process_frame
	check(counts[0] == 1,"Le repère se dessine quand le talent consulté attend son parent : %s" % str(counts))
	screen._inspect(Linked.index_for(0,0))
	await process_frame
	check(counts[0] == 2,"Le repère s'efface en changeant de talent : %s" % str(counts))
	var caption_draws: int = counts[1]
	screen._allocate(Linked.index_for(0,0))
	await process_frame
	check(counts[1] == caption_draws+1 and screen.tier_chips[0].caption.value == "1/5","La jauge se redessine après un point : %s" % str(counts))
	screen.free()
	reached.append("redessin")

# --- Export ----------------------------------------------------------------------------------------------------------------------------------
func verify_export() -> void:
	var preset := FileAccess.get_file_as_string("res://export_presets.cfg")
	var exporter := FileAccess.get_file_as_string("res://Exporter_Windows.ps1")
	var sources := FileAccess.get_file_as_string("res://tests/export_sources.py")
	check(preset.contains("\"res://scripts/talent_marks.gd\"") and exporter.contains("'scripts\\talent_marks.gd'") and sources.contains("'scripts/talent_marks.gd'"),"Script des repères dans les trois listes d'export")
	for path in ICONS.values().map(func(name): return "assets/ui/icons/%s_24.png" % name)+["assets/ui/icons/talent_24.png","assets/ui/icons/xp_24.png","assets/ui/icons/alliance_48.png","assets/ui/icons/horde_48.png"]:
		check(preset.contains("\"res://"+path+"\"") and exporter.contains("'"+path.replace("/","\\")+"'") and sources.contains("'"+path+"'") and sources.contains("'"+path+".import'"),"Image %s dans les trois listes d'export" % path)
	reached.append("export")
