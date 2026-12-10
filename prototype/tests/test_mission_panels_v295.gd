extends SceneTree
## Écran de mission (v0.295, maquettes de Codex acceptées par le porteur du 2 au 4 décembre 2026, branchement demandé : « Oui, commence ») :
## portraits cadrés des défenseurs et des attaquants, pictogrammes du lot 5A dans les compteurs, la prévision et l'inspection, prix et places des recrues.
## Affichage seulement : aucune règle ni valeur ne change.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const MapView = preload("res://scripts/valley_view.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
const Report = preload("res://scripts/run_report.gd")
var checks: int = 0
var failures: int = 0
var breaths: int = 0
var seen: Dictionary = {}
## Réglages des maquettes de Codex : corps des valeurs, écart minimal libellé-valeur, place de la tour, hauteur réservée au prix.
const SIZES: Array[int] = [21,16,16]
const GAP: float = 8.0
const TOWER: float = 92.0
const ROW: float = 20.0
const ICONS: Array[String] = ["forteresse_24","or_24","ennemis_24"]
const CENTERS: Array[float] = [34.0,74.0,104.0]

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func _initialize() -> void: call_deferred("run")

## Une image de temps en temps : le lanceur n'en accorde que 120 à une suite.
func breathe(every: int = 10) -> void:
	breaths += 1
	if breaths%every == 0: await process_frame

func run() -> void:
	root.size = Vector2i(1280,800)
	verify_portraits()
	await verify_counters()
	await verify_forecasts()
	await verify_inspector()
	await verify_offers()
	print("Cas rencontrés : ",seen)
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func game(number: int, faction: int, heroic: bool = false, aux: int = -1) -> Node:
	var d: Dictionary = Catalogue.definition(number);var s = Main.new()
	s.model = Model.new(true,Model.Maps.for_id(str(d.map_id)));s.mission_definition = {}
	s.model.configure_wave_set(d.get("wave_set_id",""));s.model.configure_combat_affix(d.get("combat_affix",{}))
	s.model.configure_wave_reinforcements(Catalogue.wave_reinforcements(number,faction))
	if heroic:
		s.model.configure_difficulty(1);s.model.configure_heroic_unit(true)
		s.model.configure_recalled_affix(Catalogue.recalled_affix(number,1));s.model.configure_recalled_attackers(Catalogue.recalled_attackers(number,1))
	root.add_child(s);s.set_process(false);s._choose_faction(faction)
	if aux >= 0: s.model.change_auxiliary(aux)
	return s

func state(s: Node) -> String:
	return JSON.stringify([Report.build(s.model),str(s.model.rng.state),s.model.gold,s.model.fortress_hp,s.model.defenders,s.selected,s.speed,s.countdown_remaining])

func text_width(label: Label, text: String = "") -> float:
	return label.get_theme_font("font").get_string_size(label.text if text.is_empty() else text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x

# ---------------------------------------------------------------- portraits
func verify_portraits() -> void:
	var files: Array[String] = []
	for file in DirAccess.get_files_at("res://assets/ui/portraits/defenders"): if file.ends_with(".png"): files.append(file)
	check(files.size() == 48,"48 portraits de défenseurs (%d)" % files.size())
	for type in range(Model.ROSTER.size()):
		var cropped: Texture2D = Portraits.defender_portrait(type)
		var retired: bool = type in [46,47]
		check((cropped == null) == retired,"Défenseur %d (%s) : portrait cadré%s" % [type,Model.ROSTER[type].name," absent, type retiré" if retired else ""])
		check(Portraits.unit(type) == (Portraits.silhouette(type) if retired else cropped) and Portraits.unit(type) != null,"Défenseur %d : le portrait cadré, sinon la silhouette" % type)
		if cropped == null: continue
		check(cropped.get_size() == Vector2(64,64) and Portraits.is_cropped(cropped) and not Portraits.is_cropped(Portraits.silhouette(type)),"Défenseur %d : 64 × 64 px, reconnu comme cadré" % type)
		for extent in [Vector2(30,30),Vector2(30,32),Vector2(40,44),Vector2(42,46),Vector2(62,60),Vector2(60,70)]:
			for framed in [true,false]:
				var portrait := Portraits.Portrait.new(Rect2(Vector2.ZERO,extent),framed)
				Portraits.show_unit(portrait,type,2)
				var room: Rect2 = Rect2(Vector2.ZERO,extent).grow(-2.0 if framed else 0.0)
				var area: Rect2 = portrait.picture_area()
				check(room.grow(0.01).encloses(area) and is_equal_approx(area.size.x,area.size.y) and (is_equal_approx(area.size.x,room.size.x) or is_equal_approx(area.size.y,room.size.y)),"Défenseur %d, cadre %s : portrait entier, carré, à la taille du cadre" % [type,extent])
				check(area.get_center().distance_to(room.get_center()) < 0.01,"Défenseur %d, cadre %s : portrait centré" % [type,extent])
				check(portrait.badge == "2" and portrait.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS,"Défenseur %d : pastille de niveau gardée, filtre lisse" % type)
				portrait.free()
	# Silhouettes des types retirés : toujours posées en bas.
	for type in [46,47]:
		var portrait := Portraits.Portrait.new(Rect2(0,0,30,32));Portraits.show_unit(portrait,type)
		check(is_equal_approx(portrait.picture_area().end.y,30.0),"Type retiré %d : silhouette posée en bas" % type);portrait.free()
	var identities: Dictionary = {}
	for faction in range(2):
		for profile in range(-1,20):
			var identity: Dictionary = Model.Enemies.for_profile(profile,faction)
			var picture: Texture2D = Portraits.enemy(profile,faction)
			if identity.is_empty():
				check(picture == null,"Profil %d : aucune image inventée" % profile);continue
			identities[identity.id] = true
			check(picture != null and picture == Portraits.enemy_portrait(identity.id) and picture.resource_path == "res://assets/ui/portraits/enemies/%s.png" % identity.id and picture.get_size() == Vector2(64,64),"Attaquant %s face à la faction %d : son portrait cadré" % [identity.id,faction])
	files.clear()
	for file in DirAccess.get_files_at("res://assets/ui/portraits/enemies"): if file.ends_with(".png"): files.append(file.get_basename())
	files.sort();var ids: Array = identities.keys();ids.sort()
	check(files == ids,"Un portrait par identité du catalogue, ni plus ni moins (%d fichiers, %d identités)" % [files.size(),ids.size()])
	for name in ["forteresse_24","or_24","ennemis_24","pv_16","forteresse_16","or_16"]:
		var icon: Texture2D = Portraits.icon(name)
		check(icon != null and icon.get_size() == Vector2.ONE*int(name.get_slice("_",1)) and Portraits.icon(name) == icon,"Pictogramme %s : chargé à sa taille, une seule fois" % name)
	check(Portraits.icon("inconnu_16") == null,"Pictogramme inconnu : rien")

# ---------------------------------------------------------------- compteurs
func verify_counters() -> void:
	for faction in range(2):
		var s = game(124,faction)
		check(s.counter_icons.size() == 3 and s.counter_captions.size() == 3,"Faction %d : trois compteurs" % faction)
		for row in range(3):
			var icon: TextureRect = s.counter_icons[row];var caption: Label = s.counter_captions[row]
			var value: Label = [s.hp_label,s.gold_label,s.tally_label][row]
			check(icon.texture == Portraits.icon(ICONS[row]) and icon.position.x == 22 and icon.size == Vector2(24,24) and is_equal_approx(icon.position.y+12,CENTERS[row]),"Ligne %d : pictogramme 24 px en début de ligne" % row)
			check(caption.position.x == icon.position.x+32 and caption.get_theme_font_size("font_size") == 14 and is_equal_approx(caption.position.y+caption.size.y*0.5,CENTERS[row]),"Ligne %d : libellé 32 px après le pictogramme, corps 14" % row)
			check(value.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT and is_equal_approx(value.get_rect().end.x,256.0) and value.position.x == 22 and is_equal_approx(value.position.y+value.size.y*0.5,CENTERS[row]),"Ligne %d : valeur alignée sur le bord de la jauge, survol sur toute la ligne" % row)
			check(icon.mouse_filter == Control.MOUSE_FILTER_IGNORE and caption.mouse_filter == Control.MOUSE_FILTER_IGNORE,"Ligne %d : seul le compteur capte le survol" % row)
		check(is_equal_approx(s.fortress_bar.get_rect().end.x,256.0),"La jauge finit là où s'alignent les valeurs")
		var cases: Array = [["preparation",20,20,150,0.0],["combat",20,20,150,0.0],["combat",5,20,150,1.0],["finished",10,20,150,0.0],["defeat",0,20,150,0.0],["victory",20,20,3720,0.0],["preparation",101,120,99999,0.0],["combat",1999,2000,999999,0.0]]
		for case in cases:
			var m = s.model
			m.phase = case[0];m.active = case[0] == "combat";m.fortress_hp = case[1];m.max_hp = case[2];m.gold = case[3];s.breach_remaining = case[4]
			var before: String = state(s)
			s._update_interface()
			var tag: String = "Faction %d, %s, %d / %d PV, %d or" % [faction,case[0],case[1],case[2],case[3]]
			check(s.hp_label.text == "%d / %d PV" % [case[1],case[2]] and s.counter_captions[0].text == "Forteresse","%s : PV de la forteresse" % tag)
			check(s.hp_label.get_theme_color("font_color") == (Color("ef9b89") if case[4] > 0.0 else Color("e2d5ad")),"%s : couleur de brèche gardée" % tag)
			check(s.gold_label.text == str(case[3]) and s.counter_captions[1].text == "Or de combat" and s.gold_label.tooltip_text.begins_with("Or temporaire de cette partie") and s.gold_label.mouse_filter == Control.MOUSE_FILTER_STOP,"%s : or de combat et son infobulle" % tag)
			var tally: Array[String] = s._combat_tally_parts()
			var expected: Array = [] if case[0] == "preparation" else ["Ennemis restants",str(maxi(0,m.planned_enemies()-m.killed-m.escaped))] if case[0] == "combat" else ["Éliminés","%d / %d" % [m.killed,m.planned_enemies()]]
			check(tally == expected and s.counter_captions[2].text == ("" if expected.is_empty() else expected[0]) and s.tally_label.text == ("" if expected.is_empty() else expected[1]) and s.counter_icons[2].visible == not expected.is_empty(),"%s : compteur d'ennemis selon la phase (%s)" % [tag,tally])
			check(s._combat_tally_text() == ("" if expected.is_empty() else "%s : %s" % [expected[0],str(expected[1]).replace(" / "," sur ")]),"%s : forme rédigée inchangée pour les relevés" % tag)
			check(s.tally_label.tooltip_text.is_empty() == expected.is_empty(),"%s : infobulle des ennemis seulement s'il y a un compte" % tag)
			for row in range(3):
				var value: Label = [s.hp_label,s.gold_label,s.tally_label][row]
				if value.text.is_empty(): continue
				var caption_end: float = s.counter_captions[row].position.x+text_width(s.counter_captions[row])
				var start: float = 256.0-text_width(value)
				var size: int = value.get_theme_font_size("font_size")
				check(caption_end+GAP <= start+0.01,"%s, ligne %d : au moins 8 px entre libellé et valeur (%s)" % [tag,row,value.text])
				check(size <= SIZES[row] and (size == SIZES[row] or caption_end+GAP > 256.0-value.get_theme_font("font").get_string_size(value.text,HORIZONTAL_ALIGNMENT_LEFT,-1,size+1).x),"%s, ligne %d : corps de référence, réduit seulement au besoin (%d)" % [tag,row,size])
				seen["police réduite" if size < SIZES[row] else "police de référence"] = seen.get("police réduite" if size < SIZES[row] else "police de référence",0)+1
			check(s.tally_label.get_rect().end.y <= s.combat_numbers_button.position.y,"%s : compteurs au-dessus de « Chiffres du combat »" % tag)
			check(state(s) == before,"%s : l'affichage ne change pas la partie" % tag)
			await breathe(4)
		s.free()

# ---------------------------------------------------------------- prévision
func verify_forecasts() -> void:
	for number in range(1,201):
		for faction in range(2):
			for heroic in [false,true]:
				await breathe(16)
				var s = game(number,faction,heroic)
				var m = s.model
				for wave in [1,4,7,10]:
					m.wave = wave;m.phase = "preparation";m.spawn_schedule = Model.Campaign.schedule(wave,m.wave_set_id,m.extra_groups())
					m.fortress_hp = [m.max_hp,3,1,m.max_hp][wave/3]
					s._update_wave_forecast(Vector2.ZERO)
					verify_forecast(s,"Mission %d, faction %d, %s, vague %d" % [number,faction,"Héroïque" if heroic else "Normal",wave])
				s.free()

func verify_forecast(s: Node, tag: String) -> void:
	var groups: Array = s.forecast_data.groups
	for index in range(groups.size()):
		var group: Dictionary = groups[index]
		var icons: Array = s.forecast_icons[index]
		var hp: Label = s.forecast_details[index];var threat: Label = s.forecast_threats[index]
		var fatal: bool = group.fortress_damage >= s.model.fortress_hp
		check(icons[0].texture == Portraits.icon("pv_16") and icons[1].texture == Portraits.icon("forteresse_16") and icons[0].position == Vector2(50,23),"%s, groupe %d : cœur au début de la ligne des statistiques" % [tag,index+1])
		check(hp.text == "%s PV" % Report.whole_hp(group.hp) and hp.position.x == icons[0].position.x+20,"%s, groupe %d : PV d'un ennemi, 20 px après le cœur (%s)" % [tag,index+1,hp.text])
		check(threat.text == "−%d PV%s" % [group.fortress_damage," · Défaite" if fatal else ""] and threat.get_theme_color("font_color") == (Main.FATAL_INK if fatal else Color("bbcbbf")) and hp.get_theme_color("font_color") == Color("d9e3d8"),"%s, groupe %d : menace, corail seulement si fatale" % [tag,index+1])
		var tower: float = icons[1].position.x
		check(threat.position.x == tower+20.0 and (tower == 50.0+TOWER or tower == 50.0+20.0+text_width(hp)+6.0),"%s, groupe %d : tour à 92 px du cœur, plus loin seulement si les PV l'exigent" % [tag,index+1])
		seen["tour décalée" if tower > 50.0+TOWER else "tour à 92"] = seen.get("tour décalée" if tower > 50.0+TOWER else "tour à 92",0)+1
		check(hp.position.x+text_width(hp) <= tower-4.0 and tower+20.0+text_width(threat) <= 282.0,"%s, groupe %d : PV, tour et menace tiennent dans la ligne sans se toucher" % [tag,index+1])
		if fatal: seen["groupe fatal"] = seen.get("groupe fatal",0)+1
	if not groups.is_empty() and s.model.wave == 10 and s.model.faction == 0:
		var kept: String = s.forecast_details[0].text
		s.forecast_details[0].text = "123 456,78 PV";s._place_forecast_threat(0)
		var moved: float = s.forecast_icons[0][1].position.x
		check(moved > 50.0+TOWER and s.forecast_details[0].position.x+text_width(s.forecast_details[0]) <= moved-4.0 and s.forecast_threats[0].position.x == moved+20.0 and s.forecast_threats[0].get_rect().end.x <= 282.0,"%s : des PV très longs repoussent la tour" % tag)
		s.forecast_details[0].text = kept;s._place_forecast_threat(0)
		check(s.forecast_icons[0][1].position.x == 50.0+TOWER or kept.length() > 9,"%s : la tour revient à 92 px" % tag)
	var footer: float = s.forecast_reward.position.y
	check(s.forecast_reward.text == "+%d or si tous éliminés" % s.forecast_data.income and s.forecast_reward_icon.texture == Portraits.icon("or_16") and s.forecast_reward_icon.position == Vector2(14,footer+3) and s.forecast_reward.position.x == 34,"%s : pièce et butin maximal au pied" % tag)
	check(s.forecast_reward.position.x+text_width(s.forecast_reward) <= 296.0,"%s : pied dans le panneau" % tag)

# ---------------------------------------------------------------- inspection
func verify_inspector() -> void:
	for faction in range(2):
		for percent in [100,137]:
			var s = game(26,faction);s.model.enemy_hp_percent = percent
			s.model.phase = "combat";s.model.active = true
			for profile in range(19):
				for hp in [20,8,1]:
					await breathe(12)
					var enemy: Dictionary = Model.make_enemy(500+profile,profile,0.0)
					if enemy.is_empty(): continue
					enemy.distance = 12.0;enemy.hp = enemy.max_hp*0.4137
					if not s.model.routes.is_empty(): enemy.route_id = s.model.routes[profile%s.model.routes.size()].id
					s.model.enemies.assign([enemy]);s.model.fortress_hp = hp
					var before: String = state(s)
					var event := InputEventMouseMotion.new();event.position = s.map_view.get_global_transform()*MapView.enemy_bounds(enemy,faction,s.model.enemy_route_points(enemy),s.model.enemy_route_length(enemy)).get_center()
					s._input(event);s._update_interface()
					var tag: String = "Faction %d, PV à %d %%, profil %d, forteresse à %d PV" % [faction,percent,profile,hp]
					if not s.enemy_inspector.visible:
						check(false,"%s : inspection ouverte" % tag);continue
					var fatal: bool = enemy.fortress_damage >= hp
					check(s.enemy_health.text == s._enemy_health_value(enemy)+" PV" and s._enemy_health_text(enemy) == "PV : "+s._enemy_health_value(enemy),"%s : PV au format de la campagne (%s)" % [tag,s.enemy_health.text])
					# v0.303 (PV entiers, décision du porteur du 5 décembre 2026) : plus aucune décimale, quels que soient les PV ennemis.
					check(not s.enemy_health.text.contains(",") and s.enemy_health.text == "%s / %s PV" % [Report.whole_hp(enemy.hp),Report.whole_hp(enemy.max_hp)],"%s : PV entiers à toute difficulté" % tag)
					check(s.enemy_health_bar.value == enemy.hp and s.enemy_health_bar.max_value == enemy.max_hp,"%s : jauge aux valeurs exactes" % tag)
					check(s.enemy_threat.text == "−%d PV à la forteresse" % enemy.fortress_damage and s.enemy_threat.get_theme_color("font_color") == (Main.FATAL_INK if fatal else Color("e0dbbf")),"%s : menace" % tag)
					check(s.enemy_defeat.visible == fatal and s.enemy_defeat.text == "Défaite si cet ennemi passe","%s : « Défaite » seulement si l'arrivée est fatale" % tag)
					check(s.enemy_reward.text == "+%d or si éliminé" % enemy.reward and s.enemy_reward.get_theme_color("font_color") == Color("e5c779"),"%s : butin" % tag)
					var lines: Array = [s.enemy_health,s.enemy_threat,s.enemy_reward]
					for index in range(3):
						var icon: TextureRect = s.enemy_icons[index]
						check(icon.texture == Portraits.icon(["pv_16","forteresse_16","or_16"][index]) and icon.position.x == 14 and lines[index].position.x == 36 and absf(icon.get_rect().get_center().y-lines[index].get_rect().get_center().y) <= 2.0,"%s, ligne %d : pictogramme en début de ligne, texte décalé de 22 px" % [tag,index])
					var frame: Rect2 = s.enemy_portrait.get_parent().get_rect()
					for label in [s.enemy_threat,s.enemy_defeat,s.enemy_reward]:
						if not label.visible: continue
						check(label.position.x+text_width(label) <= frame.position.x-2.0,"%s : « %s » ne touche pas le portrait" % [tag,label.text])
					check(s.enemy_threat.get_rect().end.y <= s.enemy_defeat.position.y+1.0 and s.enemy_defeat.get_rect().end.y <= s.enemy_reward.position.y+1.0 and s.enemy_reward.get_rect().end.y <= s.enemy_status.position.y,"%s : lignes empilées sans se recouvrir" % tag)
					check(s.enemy_portrait.texture == Portraits.enemy_portrait(Model.Enemies.for_profile(profile,faction).id),"%s : portrait cadré" % tag)
					check(state(s) == before,"%s : inspecter ne change pas la partie" % tag)
					seen["inspection fatale" if fatal else "inspection"] = seen.get("inspection fatale" if fatal else "inspection",0)+1
			s.free()

# ---------------------------------------------------------------- recrues
func verify_offers() -> void:
	for faction in range(2):
		var extras: Array[int] = [-1]
		for type in range(Model.ROSTER.size()):
			var card: Dictionary = Shop.for_type(type)
			if not card.is_empty() and card.faction == faction and not Shop.is_heroic_unit(type) and type not in [46,47]: extras.append(type)
		for aux in extras:
			for heroic in [false,true]:
				await breathe(4)
				var s = game(2,faction,heroic,aux)
				var types: Array[int] = s.model.available_types()
				check(types.size() == (3 if aux < 0 else 4)+(1 if heroic else 0),"Faction %d, option %d : %d offres" % [faction,aux,types.size()])
				seen["%d offres" % types.size()] = seen.get("%d offres" % types.size(),0)+1
				s.model.gold = 5000
				s.model.buy(0,types[0]);s.model.buy(1,types[0]);s.model.buy(2,types[1])
				if heroic: s.model.buy(3,types[-1])
				s.model.gold = s.model.purchase_cost(types[1])+1 # assez pour la deuxième recrue, pas pour les plus chères
				for situation in ["slot","no_slot","combat","modal"]:
					s.selected = -1;s.overview_open = false
					s.model.phase = "preparation";s.model.active = false
					if situation != "no_slot": s._select_slot(5)
					if situation == "combat": s.model.phase = "combat";s.model.active = true
					if situation == "modal": s.overview_open = true
					var before: String = state(s)
					s._update_interface()
					verify_buttons(s,"Faction %d, option %d%s, %s" % [faction,aux," et héros" if heroic else "",situation],situation == "modal")
					if s.selected >= 0: check(s.details_label.text == "Un défenseur par emplacement.","Faction %d, %s : la limite par type se lit sur les losanges" % [faction,situation])
					check(state(s) == before,"Faction %d, option %d, %s : l'affichage ne change pas la partie" % [faction,aux,situation])
				s.overview_open = false
				s.free()

func verify_buttons(s: Node, tag: String, modal: bool) -> void:
	var types: Array[int] = s.model.available_types()
	for index in range(types.size()):
		var button: Button = s.buy_buttons[index]
		if not button.visible: continue
		var type: int = types[index]
		var offer = s.buy_offers[index]
		var error: String = s.model.purchase_error(s.selected,type)
		var expected: String = "idle" if modal else "ready" if error.is_empty() else "limit" if error in ["Une seule unité héroïque par mission.","Deux exemplaires de ce type sont déjà déployés."] else "poor" if error == "Or insuffisant." else "idle"
		var name: String = "%s, %s" % [tag,Model.ROSTER[type].name]
		seen["offre "+expected] = seen.get("offre "+expected,0)+1
		check(offer.state == expected and s._offer_state(error,modal) == expected,"%s : état « %s » d'après la cause du modèle (%s)" % [name,expected,error])
		check(button.disabled == (modal or not error.is_empty()) and s.buy_portraits[index].faded == button.disabled,"%s : retour d'état du bouton inchangé" % name)
		check(offer.price == s.model.purchase_cost(type) and offer.owned == s.model.count_type(type) and offer.limit == (1 if Shop.is_heroic_unit(type) else 2),"%s : prix, exemplaires et limite du modèle" % name)
		check(button.text == s._fit_caption(str(Model.ROSTER[type].get("short_name",Model.ROSTER[type].name)),button.size.x-offer.margin-6.0,12 if types.size() == 5 else 13 if types.size() == 4 else 14) and not button.text.contains("%d or" % offer.price),"%s : nom seul dans le texte du bouton" % name)
		var margin: float = button.get_theme_stylebox("normal").content_margin_left
		check(offer.size == button.size and offer.position == Vector2.ZERO and offer.margin == margin,"%s : ligne du prix sur tout le bouton" % name)
		check(offer.coin_area() == Rect2(margin-1.0,31,16,16) and offer.price_origin() == Vector2(margin+18.0,43),"%s : pièce et prix aux places de la maquette" % name)
		check(is_equal_approx(offer.diamond_center(offer.limit-1).x,button.size.x-11.0) and (offer.limit < 2 or is_equal_approx(offer.diamond_center(1).x-offer.diamond_center(0).x,12.0)),"%s : losanges justifiés à droite, pas de 12 px" % name)
		check(Rect2(Vector2.ZERO,button.size).encloses(offer.diamonds_area()) and offer.price_origin().x+offer.price_width()+4.0 <= offer.diamonds_area().position.x,"%s : losanges dans le bouton, loin du prix" % name)
		check(offer.price_ink() == (Color("f5b5a2") if expected == "poor" else Color("ead198") if expected == "ready" else Color("a5b4aa")),"%s : couleur du prix" % name)
		var font: Font = button.get_theme_font("font");var size: int = button.get_theme_font_size("font_size")
		check((button.text.count("\n")+1)*font.get_height(size) <= button.size.y-ROW and button.size.y == 52 and button.get_theme_stylebox("normal").content_margin_bottom == ROW and button.get_theme_stylebox("disabled").content_margin_bottom == ROW,"%s : le nom tient au-dessus de la ligne du prix" % name)
		for line in button.text.split("\n"): check(margin+font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x <= button.size.x,"%s : « %s » tient dans le bouton" % [name,line])
		if button.text.contains("\n"): seen["nom sur deux lignes"] = seen.get("nom sur deux lignes",0)+1
