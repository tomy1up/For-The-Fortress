extends SceneTree
## Pictogrammes des bonus (v0.297, lot 2 de la revue de lisibilité, branchement demandé par le porteur : « Oui, lot 2 ») : lot 5C de Codex validé
## le 2 décembre 2026, maquettes des offres et des bonus acquis acceptées le 3 décembre 2026. Affichage seulement : aucune règle ni valeur ne change.
## Reprend les deux scénarios de Codex (toutes les offres par trois, puis de trois à huit bonus acquis) et compare les tailles de police des chiffres
## à celles de ses mesures.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const BonusIcons = preload("res://scripts/bonus_icons.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Profile = preload("res://scripts/meta_profile.gd")
## Tailles de police des chiffres relevées par Codex sur ses maquettes (`design/essais/offres_bonus_v0294/Mesures.json`
## et `design/essais/bonus_acquis_v0294/Mesures.json`) : 168 offres et 988 bonus acquis.
const CODEX_OFFER_SIZES: Dictionary = {22:4,23:4,24:4,25:156}
const CODEX_LIST_SIZES: Dictionary = {13:16,14:18,15:30,16:28,17:412,19:484}
## Les 13 effets dessinés pour le lot 5C (en 24 et 32 px) ; les 26 pastilles de condition sont toutes celles du manifeste, plus la flèche.
const LOT_5C_EFFECTS: Array[String] = ["butin","dernier_souffle","execution","explosion_mort","herse","marque","perce_armure","prix_amelioration","prix_recrue","ralentissement","sceau","soin","soutien"]
var checks: int = 0
var failures: int = 0
var seen: Dictionary = {}
var offer_sizes: Dictionary = {}
var list_sizes: Dictionary = {}
var scope_sizes: Dictionary = {}
var used: Dictionary = {}

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func note(key: String) -> void:
	seen[key] = seen.get(key,0)+1

func _initialize() -> void: call_deferred("run")

func run() -> void:
	root.size = Vector2i(1280,800)
	verify_manifest()
	verify_layout_rules()
	for side in range(2): await verify_offers(side)
	for side in range(2):
		for columns in [3,4,5,6,7,8]: await verify_acquired(side,columns)
	check(offer_sizes == CODEX_OFFER_SIZES,"Offres : mêmes tailles de police que la maquette de Codex %s (obtenu %s)" % [CODEX_OFFER_SIZES,offer_sizes])
	check(list_sizes == CODEX_LIST_SIZES,"Bonus acquis : mêmes tailles de police que la maquette de Codex %s (obtenu %s)" % [CODEX_LIST_SIZES,list_sizes])
	await verify_switch_back()
	verify_export_lists()
	print("Polices des chiffres, offres : ",offer_sizes," ; bonus acquis : ",list_sizes," ; portée des bonus acquis : ",scope_sizes)
	print("Cas rencontrés : ",seen)
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- données
## Les associations recopiées dans le jeu sont celles du manifeste de Codex, bonus par bonus et faction par faction.
func verify_manifest() -> void:
	var path: String = ProjectSettings.globalize_path("res://").path_join("../design/icones_interface.json")
	var manifest: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	check(manifest is Dictionary and manifest.has("bonus"),"Manifeste des icônes lisible : "+path)
	if not manifest is Dictionary: return
	var catalogue: Array = Model.Campaign.BONUSES
	check(manifest.bonus.size() == catalogue.size() and BonusIcons.ENTRIES.size() == catalogue.size(),"75 bonus dans le manifeste, le catalogue et le jeu")
	var horde_changes: int = 0
	for index in range(manifest.bonus.size()):
		var row: Dictionary = manifest.bonus[index]
		check(str(row.code) == str(catalogue[index].code),"Même ordre que le catalogue : "+str(row.code))
		for side in range(2):
			var part: Dictionary = row["alliance" if side == 0 else "horde"]
			var expected: Array = [Array(part.icons),Array(part.malus),str(part.condition)]
			check(BonusIcons.entry(str(row.code),side) == expected,"%s, faction %d : %s" % [row.code,side,expected])
			check(not part.icons.is_empty(),"%s : au moins un effet" % row.code)
		var differs: bool = JSON.stringify(row.horde) != JSON.stringify(row.alliance)
		if differs: horde_changes += 1
		check(BonusIcons.HORDE_ENTRIES.has(str(row.code)) == differs,"%s : variante Horde seulement si le manifeste diffère" % row.code)
	check(horde_changes == 4 and BonusIcons.HORDE_ENTRIES.size() == 4,"Quatre bonus changent de pictogramme côté Horde")
	check(BonusIcons.entry("X-99",0) == [[],[],""],"Code inconnu : aucune image")

## Règles de pose des deux maquettes, et fichiers présents à la bonne taille.
func verify_layout_rules() -> void:
	var catalogue: Array = Model.Campaign.BONUSES
	for data in catalogue:
		var code: String = str(data.code)
		for side in range(2):
			var entry: Array = BonusIcons.entry(code,side)
			var count: int = entry[0].size()+entry[1].size()
			var badge: String = BonusIcons.condition_badge(code,side)
			for offer in [true,false]:
				var pieces: Array[Dictionary] = BonusIcons.layout(code,side,offer)
				check(pieces.size() == count+entry[1].size()+(0 if badge.is_empty() else 1),"%s : un motif par effet et contrepartie, une flèche par contrepartie, une pastille au plus" % code)
				var area := Rect2(Vector2.ZERO,BonusIcons.extent(code,side,offer))
				var cell: int = 0
				for rank in range(pieces.size()):
					var piece: Dictionary = pieces[rank]
					var name: String = piece.name
					used[name] = true
					var path: String = Portraits.ICON_ROOT+name+".png"
					var picture: Texture2D = load(path) if ResourceLoader.exists(path) else null
					check(picture != null and Vector2(picture.get_size()) == piece.rect.size,"%s : %s présent à la taille %s" % [code,name,piece.rect.size])
					check(area.encloses(piece.rect),"%s : %s dans la bande %s" % [code,name,area])
					if name.begins_with("si_"):
						var host: Rect2 = pieces[rank-1].rect
						if offer: check(piece.rect.position == Vector2(45.0*(cell-1),0.0)+Vector2(20,20),"%s : pastille à (20, 20) dans la case qu'elle qualifie" % code)
						else: check(piece.rect.position == host.position+Vector2(13,13),"%s : pastille à (13, 13) sur le motif qu'elle qualifie" % code)
						check(rank > 0 and not pieces[rank-1].name.begins_with("si_"),"%s : pastille posée après son motif" % code)
						continue
					if offer:
						var edge: float = 24.0 if name.begins_with("or_") else 32.0
						check(piece.rect == Rect2(45.0*cell+(32.0-edge)*0.5,(32.0-edge)*0.5,edge,edge),"%s : case %d au pas de 45 px, or centré à 24 px" % [code,cell])
						check(name.ends_with("_32") or name == "or_24","%s : motifs de 32 px dans une offre (%s)" % [code,name])
					else:
						check(name.ends_with("_24"),"%s : motifs de 24 px dans les bonus acquis (%s)" % [code,name])
						if code != "R-58": check(piece.rect.position == Vector2(0.0,28.0*cell),"%s : colonne au pas de 28 px" % code)
					cell += 1
				if offer: check(area.size.x <= 292.0 and area.size.y == 36.0,"%s : bande d'offre dans la largeur de la carte" % code)
				else: check(area.size.x == (53.0 if code == "R-58" else 30.0) and area.size.x < BonusIcons.text_inset(code),"%s : colonne plus étroite que le décalage du texte" % code)
	# Points de branchement de la fiche 5C et des deux maquettes.
	check(names(BonusIcons.layout("R-25",0,true)) == ["degats_32","si_niveau_haut_16","degats_32","si_malus_16"],"Élite sacrifiée : Vétérans sur le gain, flèche sur la baisse")
	check(names(BonusIcons.layout("R-17",1,true)) == ["degats_32","si_longue_portee_16"],"Vue dégagée : portée longue sur la ligne de dégâts")
	check(names(BonusIcons.layout("R-08",0,false)) == ["degats_24","si_niveau_haut_16"],"Vétérans : chevron double")
	check(names(BonusIcons.layout("H-12",0,true)) == ["degats_32","forteresse_32","si_malus_16"],"Pacte de sang : la flèche sur la tour suffit")
	check(names(BonusIcons.layout("R-22",0,true)) == ["portee_32","degats_32","si_malus_16"],"Tir tendu : flèche rouge avec l'épée")
	check(names(BonusIcons.layout("R-21",0,false)) == ["cadence_24","portee_24","si_malus_16"],"Cadence effrénée : flèche sur la portée")
	# v0.300 : « Lourds » qualifie le gain de dégâts ; offres et bonus acquis suivent la fiche héroïque (demande de Codex du 5 décembre 2026).
	check(names(BonusIcons.layout("H-10",1,true)) == ["perce_armure_32","degats_32","si_lourds_16"],"Perce-armures : pastille sur les dégâts dans l'offre")
	check(BonusIcons.layout("H-10",0,true)[2].rect == Rect2(Vector2(BonusIcons.OFFER_STEP,0)+BonusIcons.OFFER_BADGE,Vector2(16,16)),"Perce-armures : pastille dans la case des dégâts")
	check(names(BonusIcons.layout("H-10",0,false)) == ["perce_armure_24","degats_24","si_lourds_16"] and BonusIcons.layout("H-10",0,false)[2].rect.position == Vector2(0,BonusIcons.LIST_STEP)+BonusIcons.LIST_BADGE,"Perce-armures : pastille sur les dégâts dans les bonus acquis")
	check(names(BonusIcons.layout("R-04",0,true)) == ["explosion_32"] and names(BonusIcons.layout("R-04",1,true)) == ["rebond_32"],"Éclats meurtriers : explosion, rebond côté Horde")
	check(BonusIcons.layout("R-42",0,true) == [{"name":"or_24","rect":Rect2(4,4,24,24)}],"Trésor de guerre : or natif de 24 px centré dans la case")
	check(BonusIcons.layout("R-43",0,true)[1] == {"name":"si_par_vague_16","rect":Rect2(20,20,16,16)},"Intérêts : pastille à (20, 20) sur l'or centré")
	var rain: Array[Dictionary] = BonusIcons.layout("R-58",0,false)
	check(rain.map(func(p): return p.rect.position) == [Vector2(0,0),Vector2(26,0),Vector2(0,28)],"Pluie de feu : cibles et rayon sur la première ligne, explosion sur la deuxième")
	check(BonusIcons.extent("R-58",0,false) == Vector2(53,57) and BonusIcons.extent("R-06",0,true) == Vector2(36,36) and BonusIcons.text_inset("R-58") == 59.0 and BonusIcons.text_inset("R-01") == 40.0,"Pluie de feu : colonne de 53 px, texte à 59 px")
	check(BonusIcons.extent("R-22",0,false) == Vector2(30,57) and BonusIcons.extent("R-22",0,true) == Vector2(81,36),"Tir tendu : deux lignes ; deux cases, flèche comprise")
	for motif in LOT_5C_EFFECTS:
		check(used.has(motif+"_24") and used.has(motif+"_32"),"Lot 5C : %s utilisé en 24 et 32 px" % motif)
	var badges: Array = used.keys().filter(func(name): return str(name).begins_with("si_"))
	check(badges.size() == 26,"Lot 5C : les 26 pastilles servent (obtenu %d)" % badges.size())

func names(pieces: Array[Dictionary]) -> Array[String]:
	var result: Array[String] = []
	for piece in pieces: result.append(str(piece.name))
	return result

# ---------------------------------------------------------------- écrans
func scene_for(side: int, heroic_chapter: int = 0) -> Node:
	var scene = Main.new()
	scene.meta_profile = Profile.new("")
	if heroic_chapter > 0:
		check(scene.model.configure_difficulty(1) and scene.model.configure_heroic_bonuses(heroic_chapter),"Héroïque, chapitre %d" % heroic_chapter)
	root.add_child(scene)
	scene.set_process(false)
	scene._choose_faction(side)
	scene.map_view.frozen_ambient = true
	scene.map_view.set_process(false)
	scene.model.gold = 10000
	return scene

func fingerprint(scene: Node) -> String:
	return JSON.stringify([str(scene.model.rng.state),scene.model.gold,scene.model.fortress_hp,scene.model.max_hp,scene.model.defenders,scene.model.bonuses,scene.model.bonus_offer,scene.model.phase])

func text_bottom(label: Label) -> float:
	return label.position.y+label.get_line_count()*label.get_line_height()

## Toutes les offres par trois, puis les trois exemples de la maquette, dans chaque faction (scénario de Codex).
func verify_offers(side: int) -> void:
	var scene: Node = scene_for(side)
	for slot in range(6): check(scene.model.buy(slot,side*3+slot%3),"Achat %d" % slot)
	scene.model.phase = "bonus"
	scene.model.wave = 3
	var catalogue: Array = Model.Campaign.BONUSES
	var indices: Dictionary = {}
	for index in range(catalogue.size()): indices[str(catalogue[index].code)] = index
	var examples: Array = [["R-06","R-22","R-17"],["R-24","R-25","R-05"],["H-06","H-12","H-13"]]
	var groups: Array = []
	for first in range(0,catalogue.size(),3): groups.append(range(first,mini(first+3,catalogue.size())))
	for row in examples: groups.append(row.map(func(key): return indices[key]))
	for number in range(groups.size()):
		var codes: Array = groups[number]
		scene.model.bonus_offer.assign(codes)
		scene.model.heroic_choice = str(catalogue[codes[0]].code).begins_with("H")
		scene._update_interface()
		var snapshot: String = fingerprint(scene)
		for slot in range(codes.size()):
			var code: String = str(catalogue[codes[slot]].code)
			var card: Panel = scene.bonus_cards[slot]
			var strip: Control = scene.bonus_icon_strips[slot]
			var effect: Label = scene.bonus_effects[slot]
			var title: Label = scene.bonus_names[slot]
			var scope: Label = scene.bonus_scopes[slot]
			check(strip.is_visible_in_tree() and strip.get_parent() == card,"%s : bande visible dans sa carte" % code)
			check(strip.names() == names(BonusIcons.layout(code,side,true)) and strip.offer,"%s : motifs de l'offre" % code)
			check(strip.position == Vector2(18,59) and strip.size == BonusIcons.extent(code,side,true),"%s : bande à 18 px du bord et 59 px du haut" % code)
			check(strip.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s : la bande ne capte pas la souris" % code)
			check(Rect2(Vector2.ZERO,card.size).encloses(strip.get_rect()),"%s : bande dans la carte" % code)
			check(text_bottom(title) <= card.position.y+strip.position.y,"%s : le nom finit avant la bande" % code)
			check(card.position.y+strip.position.y+strip.size.y < effect.position.y,"%s : la bande finit avant les chiffres" % code)
			check(effect.position == card.position+Vector2(18,104) and effect.size.x == 292.0,"%s : chiffres à y = 230, sur 292 px de large" % code)
			check(effect.get_line_count()*effect.get_line_height() <= 74,"%s : chiffres en entier dans leurs 74 px" % code)
			check(text_bottom(effect) <= scope.position.y,"%s : chiffres au-dessus de la portée" % code)
			check(scope.position == card.position+Vector2(18,184) and scope.get_theme_font_size("font_size") == 16,"%s : portée inchangée, à 16 px" % code)
			var content: Dictionary = scene._bonus_card_content(codes[slot])
			check(effect.text == scene._tie_percent(content.effect) and scope.text == scene._tie_percent(content.scope),"%s : textes de la carte inchangés" % code)
			var px: int = effect.get_theme_font_size("font_size")
			offer_sizes[px] = offer_sizes.get(px,0)+1
			note("offre "+("héroïque" if code.begins_with("H") else "normale"))
		check(fingerprint(scene) == snapshot,"Offres : l'affichage ne change pas la partie")
		if number >= groups.size()-examples.size():
			scene.bonus_detail_buttons[1].pressed.emit()
			check(scene.bonus_detail_index == 1 and scene.bonus_details_back.has_focus(),"Détail de l'offre ouvert")
			check(scene.bonus_icon_strips.all(func(s): return not s.is_visible_in_tree()),"Détail : les bandes disparaissent avec les cartes")
			scene.bonus_details_back.pressed.emit()
			check(scene.bonus_detail_index == -1 and scene.bonus_detail_buttons[1].has_focus() and fingerprint(scene) == snapshot,"Retour du détail : focus rendu, partie identique")
			check(scene.bonus_icon_strips[1].is_visible_in_tree(),"Retour du détail : bande revenue")
		if number%6 == 0: await process_frame
	scene.free()

## De trois à huit bonus acquis (Héroïque à partir de cinq), tous les bonus de la faction, puis l'exemple de la maquette (scénario de Codex).
func verify_acquired(side: int, columns: int) -> void:
	var scene: Node = scene_for(side,0 if columns < 5 else 10 if columns <= 6 else 20)
	for slot in range(6):
		check(scene.model.buy(slot,side*3+slot%3),"Achat %d" % slot)
		for level in range(slot%3): check(scene.model.upgrade(slot),"Amélioration %d" % slot)
	scene.overview_open = true
	if columns >= 5: scene.model.wave = 9
	var catalogue: Array = Model.Campaign.BONUSES
	var indices: Dictionary = {}
	for index in range(catalogue.size()): indices[str(catalogue[index].code)] = index
	var demo: Array = ["R-05","R-21","R-22","R-24","R-25","R-58","H-06","H-12"]
	if columns == 7: demo = ["R-22","R-24","R-25","R-58","H-06","H-12","H-13"]
	var groups: Array = []
	for first in range(0,catalogue.size(),columns):
		var selected: Array = range(first,mini(first+columns,catalogue.size()))
		while selected.size() < columns: selected.append(selected.size())
		groups.append(selected)
	groups.append(demo.slice(0,columns).map(func(key): return indices[key]))
	var two_rows: bool = columns > 4
	for number in range(groups.size()):
		var codes: Array = groups[number]
		scene.model.bonuses.assign(codes)
		scene._update_interface()
		var snapshot: String = fingerprint(scene)
		for slot in range(codes.size()):
			var code: String = str(catalogue[codes[slot]].code)
			var card: Panel = scene.bonus_cards[slot]
			var strip: Control = scene.bonus_icon_strips[slot]
			var effect: Label = scene.bonus_effects[slot]
			var title: Label = scene.bonus_names[slot]
			var scope: Label = scene.bonus_scopes[slot]
			var button: Button = scene.bonus_detail_buttons[slot]
			var portraits: Array = scene.bonus_audiences[slot]
			var inset: float = BonusIcons.text_inset(code)
			var inner: float = card.size.x-36.0
			check(strip.is_visible_in_tree() and strip.get_parent() == card,"%s : colonne visible dans sa carte" % code)
			check(strip.names() == names(BonusIcons.layout(code,side,false)) and not strip.offer,"%s : motifs des bonus acquis" % code)
			check(strip.position == Vector2(18,48 if two_rows else 80) and strip.size == BonusIcons.extent(code,side,false),"%s : colonne au bord gauche des chiffres" % code)
			check(effect.position == card.position+Vector2(18+inset,48 if two_rows else 80) and is_equal_approx(effect.size.x,inner-inset),"%s : chiffres décalés de %d px" % [code,inset])
			check(scope.position.x == effect.position.x and is_equal_approx(scope.size.x,inner-inset),"%s : portée décalée comme les chiffres" % code)
			check(button.position.x == card.position.x+18 and (not portraits[0].visible or portraits[0].position.x == card.position.x+18),"%s : portraits et bouton à leur place" % code)
			var effect_height: float = scope.position.y-effect.position.y-4.0
			var limit: float = portraits[0].position.y if portraits[0].visible else button.position.y
			var scope_height: float = limit-scope.position.y-3.0
			check(text_bottom(title) <= effect.position.y,"%s : le nom finit avant les chiffres" % code)
			check(effect.get_line_count()*effect.get_line_height() <= effect_height,"%s : chiffres en entier (%d px)" % [code,effect_height])
			check(scope.get_line_count()*scope.get_line_height() <= scope_height,"%s : portée en entier (%d px)" % [code,scope_height])
			check(Rect2(Vector2.ZERO,card.size).encloses(strip.get_rect()),"%s : colonne dans la carte" % code)
			check(card.position.y+strip.position.y+strip.size.y < limit,"%s : colonne au-dessus des portraits et du bouton" % code)
			check(card.position.x+strip.position.x+strip.size.x < effect.position.x,"%s : colonne à gauche des chiffres" % code)
			var content: Dictionary = scene._bonus_card_content(codes[slot])
			# Bonus acquis (v0.305) : Trésor de guerre et Fortune royale montrent l'or versé (« N or versés ») sur leur première ligne.
			var expected: String = scene._tie_percent(content.effect)
			if code == "R-42": expected = "100 or versés"
			if code == "R-59": expected = scene._tie_percent("150 or versés\nPrix −20 %")
			check(effect.text == expected and scope.text == scene._tie_percent(content.scope),"%s : textes de la carte inchangés (or versé pour R-42 et R-59)" % code)
			var px: int = effect.get_theme_font_size("font_size")
			list_sizes[px] = list_sizes.get(px,0)+1
			var scope_px: int = scope.get_theme_font_size("font_size")
			scope_sizes[scope_px] = scope_sizes.get(scope_px,0)+1
			note("%d bonus acquis" % columns)
		check(fingerprint(scene) == snapshot,"Bonus acquis : l'affichage ne change pas la partie")
		if number == groups.size()-1:
			var chosen: int = codes.size()-1
			scene.bonus_detail_buttons[chosen].pressed.emit()
			check(scene.bonus_detail_index == chosen and scene.bonus_details_back.has_focus(),"Détail d'un bonus acquis ouvert")
			check(scene.bonus_icon_strips.all(func(s): return not s.is_visible_in_tree()),"Détail : les colonnes disparaissent avec les cartes")
			scene.bonus_details_back.pressed.emit()
			check(scene.bonus_detail_index == -1 and scene.bonus_detail_buttons[chosen].has_focus() and fingerprint(scene) == snapshot,"Retour du détail : focus rendu, partie identique")
		if number%4 == 0: await process_frame
	scene.free()

## Les mêmes cartes servent aux bonus acquis puis aux offres : la bande, la police de la portée et la place des chiffres reviennent à celles de l'offre.
## Dans les 988 présentations de la maquette, la portée tient toujours à 16 px : une portée réduite est simulée pour vérifier le retour à 16 px.
func verify_switch_back() -> void:
	check(scope_sizes == {16:988},"Bonus acquis : portée toujours à 16 px dans les présentations de la maquette (obtenu %s)" % scope_sizes)
	var scene: Node = scene_for(0,20)
	for slot in range(6): check(scene.model.buy(slot,slot%3),"Achat %d" % slot)
	scene.model.wave = 9
	var rain: int = 57 # Pluie de feu : colonne la plus large
	check(str(Model.Campaign.BONUSES[rain].code) == "R-58","Pluie de feu au rang 57 du catalogue")
	scene.model.bonuses.assign([rain,0,1,2,3,4,5,6])
	scene.overview_open = true
	scene._update_interface()
	check(scene.bonus_effects[0].position.x == scene.bonus_cards[0].position.x+18+59,"Pluie de feu : chiffres décalés de 59 px dans les bonus acquis")
	scene.bonus_scopes[0].add_theme_font_size_override("font_size",13)
	scene.overview_open = false
	scene.model.phase = "bonus"
	scene.model.bonus_offer.assign([rain,1,2])
	scene._update_interface()
	check(scene.bonus_scopes[0].get_theme_font_size("font_size") == 16,"Offre après les bonus acquis : portée revenue à 16 px")
	check(scene.bonus_icon_strips[0].offer and scene.bonus_icon_strips[0].position == Vector2(18,59) and scene.bonus_icon_strips[0].names() == names(BonusIcons.layout("R-58",0,true)),"Offre après les bonus acquis : bande d'offre")
	check(scene.bonus_effects[0].position == scene.bonus_cards[0].position+Vector2(18,104) and scene.bonus_scopes[0].position.x == scene.bonus_cards[0].position.x+18,"Offre après les bonus acquis : chiffres et portée sans décalage")
	# Même écran, partie suivante dans l'autre faction : le motif suit la faction (Éclats meurtriers : explosion, puis rebond).
	var shards: int = 3
	check(str(Model.Campaign.BONUSES[shards].code) == "R-04","Éclats meurtriers au rang 3 du catalogue")
	scene.model.bonus_offer.assign([shards,1,2])
	scene._update_interface()
	check(scene.bonus_icon_strips[0].names() == ["explosion_32"],"Alliance : explosion")
	scene.choosing_faction = true # comme `_reset` à la fin d'une partie
	scene.model.reset()
	scene._choose_faction(1)
	scene.map_view.frozen_ambient = true
	scene.map_view.set_process(false)
	scene.model.phase = "bonus"
	scene.model.bonus_offer.assign([shards,1,2])
	scene._update_interface()
	check(scene.model.faction == 1 and scene.bonus_icon_strips[0].names() == ["rebond_32"],"Partie suivante côté Horde : rebond sur la même carte")
	await process_frame
	scene.free()

# ---------------------------------------------------------------- export
## Le script et les 52 images du lot 5C figurent dans les trois listes d'export (un oubli empêche le jeu exporté de démarrer).
func verify_export_lists() -> void:
	var root_path: String = ProjectSettings.globalize_path("res://")
	var presets: String = FileAccess.get_file_as_string(root_path.path_join("export_presets.cfg"))
	var script: String = FileAccess.get_file_as_string(root_path.path_join("Exporter_Windows.ps1"))
	var sources: String = FileAccess.get_file_as_string(root_path.path_join("tests/export_sources.py"))
	var files: Array[String] = ["scripts/bonus_icons.gd"]
	for motif in LOT_5C_EFFECTS:
		for edge in [24,32]: files.append("assets/ui/icons/%s_%d.png" % [motif,edge])
	for name in used.keys():
		if str(name).begins_with("si_"): files.append("assets/ui/icons/%s.png" % name)
	check(files.size() == 53,"Script et 52 images à déclarer (obtenu %d)" % files.size())
	for file in files:
		var imports: Array[String] = [file]
		if not file.ends_with(".gd"): imports.append(file+".import")
		for item in imports:
			if not item.ends_with(".import"): check(presets.contains("\"res://"+item+"\""),"export_presets.cfg déclare "+item)
			check(script.contains("'"+item.replace("/","\\")+"'"),"Exporter_Windows.ps1 déclare "+item)
			check(sources.contains("'"+item+"'"),"export_sources.py déclare "+item)
