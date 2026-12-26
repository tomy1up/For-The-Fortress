extends SceneTree
## Repères de la v0.320 : trois maquettes de Codex acceptées pour le prototype par le porteur le 9 décembre 2026.
## - Capacités dans la prévision (89d760cc) : « Protège » (bouclier dessiné) pour la Gardienne, « Soin · eau » pour Gueule-de-Vase, « Relève » pour le Revenant,
##   dans le cadre des capacités des biomes (v0.311) ; le balayage des 200 missions est dans test_forecast_marks_v311.gd.
## - Dégâts de passage groupés : la bulle garde « −N PV » à gauche ; plusieurs arrivées ajoutent un filet, le pictogramme des ennemis et « ×N ».
## - Prochain rang d'un talent (261cc9d7) : description, bandeau « Prochain rang » et coût ou blocage dans la place du texte de la fiche.
## Valeurs écrites telles quelles d'après les ateliers de Codex ; les rejeux des ateliers donnent des images identiques au pixel (fiche design/Reperes_v0320.md).
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Marks = preload("res://scripts/forecast_marks.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Screen = preload("res://scripts/meta_screen.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Linked = preload("res://scripts/meta_talents_linked.gd")
const ROW_WIDTH := 282.0
const SHIELD := [Vector2(5,6),Vector2(10,4),Vector2(15,6),Vector2(14,11),Vector2(10,15),Vector2(6,11),Vector2(5,6)]
const NEXT_STATES := ["available","locked","prerequisite","exclusive","unfunded","capped"]

var checks: int = 0
var failures: int = 0
var tally: Dictionary = {}

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func note(key: String) -> void:
	tally[key] = tally.get(key,0)+1

func _initialize() -> void: call_deferred("run")

func run() -> void:
	root.size = Vector2i(1280,800)
	verify_shield()
	for side in range(2): verify_forecast(side)
	verify_breach()
	await verify_breach_view()
	await verify_talents()
	for key in ["shield_full","shield_icon","drowned","revenant","guard","fatal_icon","breach_single","breach_group","breach_view",
			"rank_band","rank_none","rank_14","rank_13","rank_11","rank_available","rank_closed","rank_cleared","rank_invested","rank_blocked","rank_too_long"]:
		check(tally.get(key,0) > 0,"Cas rencontré : "+key)
	print("Cas rencontrés : ",tally)
	print("MARKS_V320_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func text_width(label: Control, text: String, size: int) -> float:
	return label.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

# ---------------------------------------------------------------- capacités dans la prévision
func verify_shield() -> void:
	check(Marks.GUARD_SHIELD == SHIELD and Marks.GUARD_SHIELD_LINE == [Vector2(10,7),Vector2(10,12)] and Marks.GUARD_SHIELD_INKS == ["bde4e9","172b33","467482"],"Bouclier de la maquette : sept points, filet central, trois couleurs")
	check(Marks.ABILITY_TINTS[Model.Banks.GUARD_TYPE] == "bde4e9" and Marks.ABILITY_TINTS[Model.Drowned.TYPE] == "c4e6ad" and Marks.ABILITY_TINTS[Model.Revenant.TYPE] == "d3afe4","Teintes : Gardienne, Gueule-de-Vase, Revenant")
	var m := Model.new()
	var guard: Dictionary = Marks.ability(m,Model.Banks.GUARD_TYPE)
	var drowned: Dictionary = Marks.ability(m,Model.Drowned.TYPE)
	var revenant: Dictionary = Marks.ability(m,Model.Revenant.TYPE)
	check(guard.text == "Protège" and guard.icon == null and guard.shield and guard.tint == Color("bde4e9"),"Gardienne : « Protège », bouclier dessiné à la place du pictogramme")
	check(drowned.text == "Soin · eau" and drowned.icon == Portraits.icon("soin_24") and drowned.icon != null and not drowned.shield,"Gueule-de-Vase : « Soin · eau », pictogramme du soin")
	var glyph: Texture2D = revenant.icon
	check(revenant.text == "Relève" and glyph is AtlasTexture and glyph.atlas == View.CHAMPION_TRAITS_TEXTURE and not revenant.shield,"Revenant : « Relève », pictogramme du trait")
	if glyph is AtlasTexture:
		check(glyph.region == Rect2(11*12,0,11,11) and Model.Champions.TRAITS.find("revenant") == 11 and glyph.filter_clip,"Revenant : douzième case de la planche des traits, 11 × 11")
	check(Marks.ability(m,Model.Eagle.TYPE).is_empty() and Marks.ability(m,Model.Garrison.TYPE).is_empty() and Marks.ability(m,0).is_empty(),"Aigle, Garnison et ennemis de base : pas de repère")
	# Cadre réutilisé d'une ligne à l'autre : le bouclier suit le profil.
	var row := Control.new()
	row.size = Vector2(ROW_WIDTH,40)
	root.add_child(row)
	var threat := Label.new()
	threat.add_theme_font_size_override("font_size",12)
	threat.position = Vector2(162,22)
	row.add_child(threat)
	var card := Marks.Ability.new()
	row.add_child(card)
	check(card.shield.size() == 3 and card.shield.all(func(part: Node2D) -> bool: return not part.visible and part.get_parent() == card),"Bouclier caché à la création")
	var fill: Polygon2D = card.shield[0]
	var outline: Line2D = card.shield[1]
	var detail: Line2D = card.shield[2]
	check(Array(fill.polygon) == SHIELD and fill.color == Color("bde4e9") and fill.position == Vector2.ZERO,"Bouclier : remplissage bde4e9 sur les points de la maquette")
	check(Array(outline.points) == SHIELD and outline.width == 1.5 and outline.default_color == Color("172b33") and outline.antialiased,"Bouclier : contour 172b33 de 1,5 px, lissé")
	check(Array(detail.points) == [Vector2(10,7),Vector2(10,12)] and detail.width == 1.0 and detail.default_color == Color("467482") and not detail.antialiased,"Bouclier : filet central 467482 de 1 px")
	check(card.get_children().find(fill) > card.get_children().find(card.icon) and card.get_children().find(detail) > card.get_children().find(outline) and card.get_children().find(outline) > card.get_children().find(fill),"Bouclier dessiné après le cadre, contour puis filet")
	threat.text = "−2 PV"
	card.place(guard,Model.Banks.GUARD_TYPE,ROW_WIDTH,threat)
	var full: float = 26.0+ceilf(text_width(card.text,"Protège",10))
	check(card.visible and card.text.visible and card.size == Vector2(full,18) and card.icon.texture == null and card.shield.all(func(part: Node2D) -> bool: return part.visible),"Gardienne : cadre entier, bouclier visible")
	note("shield_full")
	# Menace qui laisse entre 20 px et la largeur du cadre entier : pictogramme seul.
	var long_threat: String = ""
	for candidate in ["−4 PV · Défaite","−20 PV · Défaite","−200 PV · Défaite","−2000 PV · Défaite"]:
		var room: float = ROW_WIDTH-(threat.position.x+text_width(threat,candidate,12))-6.0
		if room >= 20.0 and room < full:
			long_threat = candidate
			break
	check(not long_threat.is_empty(),"Une menace qui ne laisse place qu'au pictogramme")
	threat.text = long_threat
	card.place(guard,Model.Banks.GUARD_TYPE,ROW_WIDTH,threat)
	check(card.visible and not card.text.visible and card.size == Vector2(20,18) and card.shield.all(func(part: Node2D) -> bool: return part.visible),"Gardienne, menace longue : bouclier seul dans 20 px")
	note("shield_icon")
	threat.text = "−2 PV"
	card.place(drowned,Model.Drowned.TYPE,ROW_WIDTH,threat)
	check(card.visible and card.icon.texture == drowned.icon and card.shield.all(func(part: Node2D) -> bool: return not part.visible),"Gueule-de-Vase sur le même cadre : bouclier retiré")
	card.place(guard,Model.Banks.GUARD_TYPE,ROW_WIDTH,threat)
	card.place({},Model.Banks.GUARD_TYPE,ROW_WIDTH,threat)
	check(not card.visible,"Sans capacité : cadre retiré")
	row.free()

## Mission telle que la campagne la lance (renforts, affixe, attaquants rappelés), vague en préparation, comme test_forecast_marks_v311.gd.
func scene(side: int, number: int, wave: int, difficulty: int = 0) -> Node:
	var runtime: Dictionary = Catalogue.runtime(Catalogue.id_for(number,difficulty))
	var m := Model.new(true,Model.Maps.for_id(runtime.map_id))
	check(m.configure_wave_set(runtime.get("wave_set_id","ford")) and m.configure_combat_affix(runtime.get("combat_affix",{})),"Mission %d : rencontres et affixe" % number)
	check(m.configure_enemy_hp(Catalogue.faction_hp_percent(number,side,difficulty)) and m.configure_difficulty(difficulty),"PV et difficulté de la mission %d" % number)
	check(m.configure_wave_reinforcements(Catalogue.wave_reinforcements(number,side)) and m.configure_recalled_affix(Catalogue.recalled_affix(number,difficulty)) and m.configure_recalled_attackers(Catalogue.recalled_attackers(number,difficulty)),"Renforts et rappels de la mission %d" % number)
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	m.wave = wave
	s._update_wave_forecast(Vector2.ZERO)
	check(s.forecast_panel.visible,"Mission %d, vague %d : prévision affichée" % [number,wave])
	return s

func row_of(s: Node, type: int) -> int:
	for index in range(s.forecast_data.groups.size()):
		if int(s.forecast_data.groups[index].type) == type: return index
	return -1

## Missions des maquettes : 11 (vague 4, Gardienne), 51 (vague 2, Gueule-de-Vase), 197 Héroïque (vague 7, Revenant) ; puis forteresse à 1 PV.
func verify_forecast(side: int) -> void:
	for info in [[11,4,0,Model.Banks.GUARD_TYPE,"Protège","guard"],[51,2,0,Model.Drowned.TYPE,"Soin · eau","drowned"],[197,7,1,Model.Revenant.TYPE,"Relève","revenant"]]:
		var s = scene(side,info[0],info[1],info[2])
		var tag := "Camp %d, mission %d, vague %d" % [side,info[0],info[1]]
		var index: int = row_of(s,info[3])
		check(index >= 0,tag+" : ligne du profil %d" % info[3])
		if index < 0:
			s.free()
			continue
		var card = s.forecast_abilities[index]
		var row: Control = s.forecast_rows[index]
		check(card.visible and card.text.visible and card.text.text == info[4] and card.position == Vector2(ROW_WIDTH-card.size.x,20) and card.size.y == 18.0,tag+" : « %s » au bord droit" % info[4])
		check(card.shield.all(func(part: Node2D) -> bool: return part.visible == (info[3] == Model.Banks.GUARD_TYPE)),tag+" : bouclier pour la seule Gardienne")
		check(card.text.get_theme_color("font_color") == Color(str(Marks.ABILITY_TINTS[info[3]])) and row.tooltip_text.contains("\n"+["Gardienne","Gueule-de-Vase","Revenant"][["guard","drowned","revenant"].find(info[5])]+" :"),tag+" : teinte et règle au survol")
		note(info[5])
		var hp: int = s.model.fortress_hp
		s.model.fortress_hp = 1
		s._update_wave_forecast(Vector2.ZERO)
		var threat: Label = s.forecast_threats[index]
		var room: float = ROW_WIDTH-(threat.position.x+text_width(threat,threat.text,12))-6.0
		var full: float = 26.0+ceilf(text_width(card.text,info[4],10))
		check(threat.text.ends_with("· Défaite"),tag+", 1 PV : menace fatale")
		if full > room:
			check(card.visible == (room >= 20.0) and (not card.visible or (not card.text.visible and card.size.x == 20.0)),tag+", 1 PV : pictogramme seul")
			note("fatal_icon")
		else: check(card.visible and card.text.visible,tag+", 1 PV : cadre entier")
		s.model.fortress_hp = hp
		s.free()

# ---------------------------------------------------------------- dégâts de passage groupés
func verify_breach() -> void:
	var face: Font = ThemeDB.fallback_font
	check(View.BREACH_GROUP_ICON == preload("res://assets/ui/icons/ennemis_24.png") and View.BREACH_GROUP_INKS == [Color("e1dbcd"),Color("eddfd6")],"Groupe : pictogramme des ennemis e1dbcd, nombre eddfd6")
	for pair in [[1,1],[1,20],[0,0]]:
		check(View.breach_text(pair[0],pair[1]) == "−%d PV" % pair[1] and View.breach_group(pair[0]) == "" and View.breach_group_layout(face,pair[0],pair[1],Vector2.ZERO).is_empty(),"Une arrivée (%d PV) : perte seule" % pair[1])
		var loss: float = ceilf(face.get_string_size("−%d PV" % pair[1],HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)
		check(View.breach_width(face,pair[0],pair[1]) == loss+48.0,"Une arrivée : largeur de la v0.293")
		note("breach_single")
	for pair in [[2,3],[3,3],[3,2],[12,40],[10,10]]:
		var count: int = pair[0]
		var damage: int = pair[1]
		var corner := Vector2(400,120)
		var loss: float = ceilf(face.get_string_size("−%d PV" % damage,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)
		var group: float = ceilf(face.get_string_size("×%d" % count,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x)
		var tag := "%d arrivées, −%d PV" % [count,damage]
		check(View.breach_text(count,damage) == "−%d PV" % damage and View.breach_group(count) == "×%d" % count,tag+" : « −%d PV » puis « ×%d »" % [damage,count])
		check(View.breach_width(face,count,damage) == 36.0+loss+31.0+group+10.0,tag+" : largeur de la maquette")
		var layout: Dictionary = View.breach_group_layout(face,count,damage,corner)
		var split: float = corner.x+44.0+loss
		check(layout.line == [Vector2(split,126),Vector2(split,144)],tag+" : filet 8 px après la perte, de y + 6 à y + 24")
		check(layout.icon == Rect2(split+5,126,18,18) and layout.text == "×%d" % count and layout.text_at == Vector2(split+24,140),tag+" : pictogramme 18 × 18, nombre à 24 px du filet")
		check(layout.text_at.x+group <= corner.x+View.breach_width(face,count,damage)-8.0,tag+" : le nombre tient dans la bulle")
		note("breach_group")

## Bulle dessinée sur le plateau : la place choisie tient compte de la largeur du groupe.
func verify_breach_view() -> void:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	s._choose_faction(0,Model.new())
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	for pair in [[1,4],[3,3],[12,40]]:
		s.map_view.breach_feedback = {"count":pair[0],"damage":pair[1]}
		s.map_view.queue_redraw()
		await process_frame
		check(not is_nan(s.map_view._breach_shift),"Bulle %d arrivée(s) : dessinée" % pair[0])
		note("breach_view")
	s.free()

# ---------------------------------------------------------------- prochain rang d'un talent
func invest(profile: Profile, faction: int, amount: int, tree: int) -> void:
	for _point in range(amount):
		var next := -1
		var bank: Dictionary = profile.data.banks[faction]
		for offset in range(Linked.NODE_COUNT):
			var i := (tree*21+offset)%Linked.NODE_COUNT
			if Linked.allocation_error(bank.ranks,i,bank.points,faction).is_empty():
				next = i
				break
		check(next >= 0 and profile.allocate(faction,next),"Rang investi")

## Profils de l'atelier de Codex : neuf, trois arbres avancés, un arbre complet, un point, sauvegarde à vérifier. Profils éphémères (aucun fichier).
func make_profile(faction: int, setup: int) -> Profile:
	var profile := Profile.new("")
	var bank: Dictionary = profile.data.banks[faction]
	match setup:
		1,2,3:
			bank.points = 51
			bank.xp = 10000
			invest(profile,faction,32,setup-1)
		4:
			bank.points = 51
			bank.xp = 10000
			invest(profile,faction,51,0)
		5:
			bank.points = 1
			bank.xp = Profile.Experience.xp_for_points(1)
		6:
			profile.blocked = true
			profile.error = "Contrôle de la sauvegarde"
	return profile

## Hauteur des lignes d'un libellé, calculée indépendamment : lignes × hauteur, plus l'interligne entre elles.
func lines_height(item: Control, text: String, width: float, size: int) -> float:
	var probe := Label.new()
	probe.text = text
	probe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	probe.add_theme_font_size_override("font_size",size)
	item.add_child(probe)
	probe.size = Vector2(width,1)
	var lines: int = probe.get_line_count()
	var result: float = lines*probe.get_line_height()+maxi(0,lines-1)*probe.get_theme_constant("line_spacing")
	probe.free()
	return result

func check_band(menu: Screen, index: int, tag: String) -> void:
	var state: String = menu._node_state(index)
	var source: Label = menu.detail_text
	var lines: PackedStringArray = source.text.split("\n")
	var body: Control = menu.next_rank
	var gain: String = "" if menu.profile.blocked else menu._rank_gain(index)
	if gain.is_empty() or lines.size() != 3:
		check(body == null and source.self_modulate.a == 1.0,tag+" : fiche d'origine, sans bandeau")
		note("rank_none")
		if menu.profile.blocked: note("rank_blocked")
		return
	check(lines[1] == "Prochain rang · "+gain,tag+" : texte d'origine gardé sous le bandeau")
	check(body != null and body.get_parent() == source.get_parent() and body.position == source.position and body.size == Vector2(source.size.x,75) and source.self_modulate.a == 0.0,tag+" : bandeau à la place du texte, texte d'origine transparent")
	if body == null or body.get_child_count() != 3: return
	var description: Label = body.get_child(0)
	var band: Panel = body.get_child(1)
	var note_label: Label = body.get_child(2)
	check(band.get_child_count() == 2,tag+" : titre et gains dans le bandeau")
	var title: Label = band.get_child(0)
	var figures: Label = band.get_child(1)
	var open: bool = state == "available"
	check(description.text == lines[0] and title.text == "Prochain rang" and figures.text == gain.replace(" et ses alternatives","") and note_label.text == lines[2],tag+" : description, gains abrégés, coût ou blocage")
	var style: StyleBoxFlat = band.get_theme_stylebox("panel")
	check(style.bg_color == Color("1e382b" if open else "1b322b") and style.border_color == Color("4a6b55") and style.border_width_left == 1 and style.border_width_bottom == 1 and style.corner_radius_top_left == 4 and style.corner_radius_bottom_right == 4,tag+" : bandeau %s" % ("clair (rang disponible)" if open else "sombre"))
	check(description.get_theme_color("font_color") == Color("e0dbbf") and title.get_theme_color("font_color") == Color("e7d19c") and figures.get_theme_color("font_color") == Color("d5ebc7" if open else "c3d6c6") and note_label.get_theme_color("font_color") == Color("bccfc1" if open else "e8d0a6"),tag+" : couleurs de la maquette")
	check([body,description,band,title,figures,note_label].all(func(item: Control) -> bool: return item.mouse_filter == Control.MOUSE_FILTER_IGNORE),tag+" : le survol reste aux talents")
	# Taille : la plus grande des quatre où les trois parties tiennent dans 75 px, coût en 13 px au plus.
	var width: float = source.size.x
	var chosen: int = -1
	for size in [14,13,12,11]:
		var used: float = lines_height(body,lines[0],width,size)+maxf(lines_height(body,figures.text,width-128,size),lines_height(body,"Prochain rang",108,size))+6.0+lines_height(body,lines[2],width,mini(size,13))+6.0
		if used <= 75.0:
			chosen = size
			break
	var size: int = figures.get_theme_font_size("font_size")
	check(chosen == size and description.get_theme_font_size("font_size") == size and title.get_theme_font_size("font_size") == size and note_label.get_theme_font_size("font_size") == mini(size,13),tag+" : %d px, la plus grande taille qui tient" % chosen)
	note("rank_%d" % size)
	check(description.position == Vector2.ZERO and description.size.x == width and band.position == Vector2(0,description.size.y+3) and band.size.x == width,tag+" : bandeau 3 px sous la description, sur toute la largeur")
	check(title.position == Vector2(8,3) and title.size.x == 108 and figures.position == Vector2(118,3) and figures.size.x == width-128,tag+" : titre à (8, 3) sur 108 px, gains à (118, 3)")
	check(band.size.y == maxf(figures.size.y,title.size.y)+6.0 and note_label.position == Vector2(0,band.get_rect().end.y+3) and note_label.get_rect().end.y <= 75.0,tag+" : coût 3 px sous le bandeau, dans les 75 px")
	note("rank_band")
	note("rank_available" if open else "rank_closed")

func verify_talents() -> void:
	var menu := Screen.new()
	root.add_child(menu)
	var states: Dictionary = {}
	for faction in range(2):
		for setup in range(7):
			var profile := make_profile(faction,setup)
			menu.open(profile,faction)
			var before := JSON.stringify(profile.data)
			var children: int = menu.detail_text.get_parent().get_child_count()-(1 if menu.next_rank != null else 0)
			for index in range(Linked.NODE_COUNT):
				menu._inspect(index)
				var state: String = menu._node_state(index)
				states[state] = states.get(state,0)+1
				check_band(menu,index,"Camp %d, profil %d, talent %d (%s)" % [faction,setup,index,state])
			check(JSON.stringify(profile.data) == before,"Camp %d, profil %d : lecture sans effet sur le profil" % [faction,setup])
			check(menu.detail_text.get_parent().get_child_count() == children+(1 if menu.next_rank != null else 0),"Camp %d, profil %d : un seul bandeau à la fois" % [faction,setup])
			await process_frame
	check(states.size() == 8 and tally.get("rank_band",0) == 100,"882 fiches, huit états, cent bandeaux (atelier de Codex)")
	# Après un bandeau, une fiche sans gain le retire ; un rang investi le met à jour.
	var profile := make_profile(0,1)
	menu.open(profile,0)
	var open_index: int = range(Linked.NODE_COUNT).filter(func(i: int) -> bool: return menu._node_state(i) == "available" and not menu._rank_gain(i).is_empty()).front()
	var full_index: int = range(Linked.NODE_COUNT).filter(func(i: int) -> bool: return menu._node_state(i) == "maximum").front()
	menu._inspect(open_index)
	check(menu.next_rank != null,"Rang disponible : bandeau")
	menu._inspect(full_index)
	check(menu.next_rank == null and menu.detail_text.self_modulate.a == 1.0,"Rang maximum ensuite : bandeau retiré, texte d'origine visible")
	note("rank_cleared")
	menu._inspect(open_index)
	var gain_before: String = menu._rank_gain(open_index)
	menu._allocate(open_index)
	check_band(menu,open_index,"Après investissement")
	check(menu.next_rank == null or menu.next_rank.get_child(1).get_child(1).text == menu._rank_gain(open_index).replace(" et ses alternatives",""),"Après investissement : gains du rang suivant")
	check(gain_before != menu._rank_gain(open_index),"Le rang investi change les gains affichés")
	note("rank_invested")
	# Repli en 13 px : depuis la v0.344 (talents du chaman), plus aucune fiche ne tombe juste dans cette taille à la largeur de l'écran. Une vraie fiche, rétrécie, y passe.
	var full_width: float = menu.detail_text.size.x
	menu._inspect(open_index)
	var open_gain: String = menu._rank_gain(open_index)
	for narrow in range(int(full_width),200,-4):
		menu.detail_text.size.x = narrow
		menu._show_next_rank(open_gain,menu._node_state(open_index) == "available")
		if menu.next_rank != null and menu.next_rank.get_child(0).get_theme_font_size("font_size") == 13:
			check_band(menu,open_index,"Fiche rétrécie à %d px" % narrow)
			break
	menu.detail_text.size.x = full_width
	menu._inspect(open_index)
	# Rien ne tient, même en 11 px : description sur deux lignes en 11 px (2 × 16 + 3), bandeau d'une ligne (16 + 6), coût d'une ligne (16) font 73 px,
	# 79 px avec les deux écarts de 3 px. La fiche d'origine reste.
	var source: Label = menu.detail_text
	var kept_text: String = source.text
	var kept_width: float = source.size.x
	var wide: String = "Les défenseurs de cette ligne gagnent un peu de portée à chaque rang investi dans ce talent de la forteresse"
	var short_gain: String = "portée +1"
	var short_note: String = "Coût : 1 point"
	var found: float = -1.0
	for probe_width in range(300,1180,4):
		if lines_height(source,wide,probe_width,11) == 35.0 and lines_height(source,short_gain,probe_width-128,11) == 16.0 and lines_height(source,short_note,probe_width,11) == 16.0:
			found = probe_width
			break
	check(found > 0.0,"Largeur où la description tient sur deux lignes en 11 px")
	if found > 0.0:
		var children: int = source.get_parent().get_child_count()-(1 if menu.next_rank != null else 0)
		source.size.x = found
		source.text = wide+"\nProchain rang · "+short_gain+"\n"+short_note
		menu._show_next_rank(short_gain,true)
		check(menu.next_rank == null and source.self_modulate.a == 1.0 and source.get_parent().get_child_count() == children,"73 px sans les écarts, 79 px avec : fiche d'origine, sans bandeau")
		note("rank_too_long")
	source.size.x = kept_width
	source.text = kept_text
	menu.free()
