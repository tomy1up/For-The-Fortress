extends SceneTree
## Lot 4 de la revue de lisibilité (v0.292, « Oui, lot 4 » du porteur) : portraits, pictogrammes, points, barres et flèches montrent les données réelles, tiennent dans leur panneau et ne
## touchent aucun texte. Affichage seulement ; aussi la correction des fins de ligne de la v0.291 (textes décalés d'une ligne sur les fiches des chapitres 13 et 17).
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const Report = preload("res://scripts/run_report.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Shop = preload("res://scripts/shop_catalogue.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Portraits = preload("res://scripts/portraits.gd")
const View = preload("res://scripts/valley_view.gd")
var checks: int = 0
var failures: int = 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ÉCHEC : "+text)

func _initialize() -> void: call_deferred("run")

## Laisse passer une image de temps en temps (appels différés de l'interface) ; le lanceur n'en accorde que 120 à une suite.
var breaths: int = 0
func breathe() -> void:
	breaths += 1
	if breaths%5 == 0: await process_frame

func run() -> void:
	await verify_pictures()
	for c in [[1,0,-1,false],[1,1,-1,false],[85,1,-1,false],[173,1,45,false],[28,0,22,false],[124,0,40,true],[124,1,20,true]]: await verify_recruits(c[0],c[1],c[2],c[3])
	await verify_affixes()
	for faction in range(2): await verify_bonuses(faction)
	for faction in range(2): await verify_summary(faction)
	for faction in range(2): await verify_menus(faction)
	verify_sources()
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- images
func verify_pictures() -> void:
	for type in range(Model.ROSTER.size()):
		var art: GDScript = View.defender_art(type)
		var picture: Texture2D = Portraits.unit(type)
		var outline: Texture2D = Portraits.silhouette(type)
		check(art.TEXTURES.has(type) and outline is AtlasTexture and outline.atlas == art.TEXTURES[type] and outline.region == art.FRAMES[type].source,"Défenseur %d : sa silhouette du plateau" % type)
		# Portrait cadré de Codex dans les petits cadres depuis la v0.295 ; silhouette pour les deux types retirés.
		check(picture == (outline if type in [46,47] else Portraits.defender_portrait(type)) and (type in [46,47] or picture.resource_path == "res://assets/ui/portraits/defenders/defender_%02d.png" % type),"Défenseur %d : portrait cadré, sinon silhouette" % type)
		check(Portraits.unit(type) == picture,"Défenseur %d : image réutilisée" % type)
	check(Portraits.unit(-1) == null,"Aucune image sans défenseur")
	for faction in range(2):
		for profile in range(19): check(Portraits.enemy(profile,faction) != null,"Attaquant %d face à la faction %d : une image" % [profile,faction])
		check(Portraits.fortress(faction) != null,"Forteresse de la faction %d" % faction)
	for id in Catalogue.AFFIX_NAMES: check(Portraits.affix(str(id)) != null,"Affixe %s : un pictogramme" % id)
	for id in View.AFFIX_ICONS:
		if id == "alarm": continue # hors du bandeau de combat, le Cor garde son cor dessiné (v0.323)
		check(Portraits.affix(str(id)) == View.AFFIX_ICONS[id][-1],"Affixe %s : le pictogramme de son effet en cours" % id)
	check(Portraits.affix("alarm") not in View.AFFIX_ICONS.alarm,"Cor d'alarme : son cor dessiné hors du bandeau")
	check(Portraits.affix("") == null and Portraits.affix("inconnu") == null,"Aucun pictogramme sans affixe")
	for case in [[1,-1,""],[2,-1,"2"],[3,-1,"3"],[4,0,"4A"],[4,1,"4B"]]: check(Portraits.badge_for(case[0],case[1]) == case[2],"Pastille du niveau %d : « %s »" % [case[0],case[2]])
	# L'image garde ses proportions, reste dans son cadre, pieds posés en bas.
	for type in range(Model.ROSTER.size()):
		for extent in [Vector2(30,32),Vector2(42,46),Vector2(62,60)]:
			var portrait := Portraits.Portrait.new(Rect2(Vector2.ZERO,extent))
			Portraits.show_unit(portrait,type,4,0)
			var area: Rect2 = portrait.picture_area()
			var source: Vector2 = portrait.texture.get_size()
			var room: Rect2 = Rect2(Vector2.ZERO,extent).grow(-2.0)
			check(Rect2(Vector2.ZERO,extent).grow(0.01).encloses(area) and is_equal_approx(area.size.x/area.size.y,source.x/source.y) and (is_equal_approx(area.get_center().y,room.get_center().y) if Portraits.is_cropped(portrait.texture) else is_equal_approx(area.end.y,extent.y-2.0)),"Défenseur %d : portrait entier, à ses proportions, centré s'il est cadré, sinon posé en bas" % type)
			if type%10 == 0: await breathe()
			check(portrait.badge == "4A" and not portrait.hollow and portrait.badge_area().position.x > 0.0 and portrait.badge_area().end.x <= extent.x+2.01,"Défenseur %d : pastille au coin" % type)
			Portraits.show_unit(portrait,-1);check(portrait.hollow and portrait.texture == null and portrait.badge.is_empty(),"Case vide")
			portrait.free()
	var trend := Portraits.Trend.new()
	for case in [[1.0,2.0,true,1,true],[2.0,1.0,true,-1,false],[2.0,1.0,false,-1,true],[1.0,2.0,false,1,false],[1.5,1.5,true,0,false]]:
		trend.show_change(case[0],case[1],case[2])
		check(trend.direction == case[3] and (case[3] == 0 or trend.good == case[4]),"Flèche de %s à %s" % [case[0],case[1]])
	trend.clear();check(trend.direction == 0,"Flèche effacée");trend.free()
	var gauge := Portraits.Gauge.new(Rect2(0,0,80,6))
	for case in [[-1.0,0.0],[0.0,0.0],[0.4,0.4],[3.0,1.0]]: gauge.show_share(case[0]);check(is_equal_approx(gauge.share,case[1]),"Barre bornée")
	gauge.free()

# ---------------------------------------------------------------- mission
func game(number: int, faction: int, aux: int, heroic: bool) -> Node:
	var d: Dictionary = Catalogue.definition(number);var s = Main.new()
	s.model = Model.new(true,Model.Maps.for_id(str(d.map_id)));s.mission_definition = {}
	s.model.configure_wave_set(d.get("wave_set_id",""));s.model.configure_combat_affix(d.get("combat_affix",{}))
	if heroic:
		s.model.configure_difficulty(1);s.model.configure_heroic_unit(true)
		s.model.configure_recalled_affix(Catalogue.recalled_affix(number,1));s.model.configure_recalled_attackers(Catalogue.recalled_attackers(number,1))
	root.add_child(s);s.set_process(false);s._choose_faction(faction)
	if aux >= 0: s.model.change_auxiliary(aux)
	s.model.gold = 5000;s.model.rng.seed = number;return s

func verify_recruits(number: int, faction: int, aux: int, heroic: bool) -> void:
	var s = game(number,faction,aux,heroic)
	var tag: String = "Mission %d, faction %d" % [number,faction]
	var types: Array = s.model.available_types()
	for gold in [5000,80]:
		s.model.gold = gold;s._select_slot(5)
		for index in range(s.buy_buttons.size()):
			var button: Button = s.buy_buttons[index]
			check(button.visible == (index < types.size()),"%s : un bouton par type" % tag)
			if not button.visible: continue
			var type: int = types[index]
			var limit: int = 1 if Shop.is_heroic_unit(type) else 2
			check(s.buy_portraits[index].texture == Portraits.unit(type) and s.buy_portraits[index].badge.is_empty(),"%s : portrait de %s" % [tag,Model.ROSTER[type].name])
			check(s.buy_portraits[index].faded == button.disabled,"%s : portrait estompé quand l'achat est impossible" % tag)
			# Prix et places dessinés sous le nom depuis la v0.295 (pièce, montant, losanges).
			check(s.buy_offers[index].owned == s.model.count_type(type) and s.buy_offers[index].limit == limit,"%s : un losange par exemplaire" % tag)
			check(s.buy_offers[index].price == s.model.purchase_cost(type) and not button.text.contains("%d or" % s.model.purchase_cost(type)) and not button.text.contains("/"),"%s : nom seul dans le texte, prix dessiné (%s)" % [tag,button.text])
			check(button.text.replace("\n"," ").begins_with(str(Model.ROSTER[type].get("short_name",Model.ROSTER[type].name))),"%s : nom complet (%s)" % [tag,button.text])
			check(Rect2(330,608,926,152).encloses(button.get_global_rect()) and button.size == Vector2(168.0 if types.size() == 5 else 211.5 if types.size() == 4 else 278.0,52.0),"%s : bouton dans le panneau, à sa taille (%s)" % [tag,button.size])
			check(Rect2(Vector2.ZERO,button.size).encloses(s.buy_portraits[index].get_rect()) and Rect2(Vector2.ZERO,button.size).encloses(s.buy_offers[index].diamonds_area()),"%s : portrait et losanges dans le bouton" % tag)
			var font: Font = button.get_theme_font("font");var size: int = button.get_theme_font_size("font_size")
			var margin: float = button.get_theme_stylebox("normal").content_margin_left
			check(s.buy_portraits[index].get_rect().end.x <= margin+0.5,"%s : le texte commence après le portrait" % tag)
			for line in button.text.split("\n"): check(margin+font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x <= button.size.x,"%s : « %s » tient dans son bouton" % [tag,line])
			check(s.buy_offers[index].price_origin().x+s.buy_offers[index].price_width() < s.buy_offers[index].diamonds_area().position.x,"%s : le prix ne touche pas les losanges" % tag)
			check((button.text.count("\n")+1)*font.get_height(size) <= button.size.y-s.OFFER_ROW,"%s : le nom tient au-dessus du prix" % tag)
		if gold == 5000:
			s.model.buy(0,types[0]);s.model.buy(1,types[0]);s.model.buy(2,types[1])
			if heroic: s.model.buy(3,types[-1])
	await breathe()
	check(s.details_label.get_rect().position.y+2*s.details_label.get_line_height()+3 <= 92.0,"%s : deux lignes au-dessus des boutons" % tag)
	for caption in ["Mage","Un nom de recrue vraiment très long","Sansespace","Éclaireur-observateur"]:
		var fitted: String = s._fit_caption(caption,60.0,12)
		check(fitted.replace("\n"," ").replace("- ","-") == caption and fitted.count("\n") == (1 if caption.begins_with("Un nom") or caption.contains("-") else 0),"Nom coupé au plus près du milieu : %s" % fitted)
	check(s._fit_caption("Éclaireur-observateur",60.0,12) == "Éclaireur-\nobservateur","Trait d'union gardé en fin de ligne (v0.295)")
	s.free()

func verify_affixes() -> void:
	for number in range(1,201):
		if number%10 == 0: await breathe()
		for heroic in range(2):
			var definition: Dictionary = Catalogue.definition(number)
			var affix: String = str(definition.get("combat_affix",{}).get("id",""))
			var recalled: String = str(Catalogue.recalled_affix(number,1).get("id","")) if heroic == 1 else ""
			if heroic == 1 and recalled.is_empty(): continue
			var s = game(number,0,-1,heroic == 1);s._update_interface()
			var expected: Array[String] = []
			for id in [affix,recalled]: if not id.is_empty(): expected.append(id)
			if not recalled.is_empty(): # un cadre par affixe quand un rappel est prévu (v0.312, maquette f55e3c03) : la ligne et ses pictogrammes sont cachés
				var cards: Array = s.affix_cards.get_children() if s.affix_cards != null else []
				check(cards.size() == expected.size() and not s.affix_label.visible and s.affix_icons.all(func(icon): return not icon.visible),"Mission %d : un cadre par affixe" % number)
				for index in range(mini(cards.size(),expected.size())):
					check(cards[index].get_child(0).texture == Portraits.affix(expected[index]),"Mission %d : pictogramme de %s" % [number,expected[index]])
					for label in s.map_view.entry_label_layouts(): check(not cards[index].get_global_rect().intersects(label.area),"Mission %d : le cadre de l'affixe ne touche pas %s" % [number,str(label.number)])
				if not cards.is_empty(): check(cards[-1].get_global_rect().end.x <= 560.0,"Mission %d : les cadres tiennent dans l'en-tête" % number)
				s.free()
				continue
			for index in range(2):
				check(s.affix_icons[index].visible == (index < expected.size()),"Mission %d : un pictogramme par affixe" % number)
				if index < expected.size(): check(s.affix_icons[index].texture == Portraits.affix(expected[index]),"Mission %d : pictogramme de %s" % [number,expected[index]])
			if not expected.is_empty():
				var font: Font = s.affix_label.get_theme_font("font")
				var last: float = s.affix_icons[expected.size()-1].get_rect().end.x
				check(s.affix_label.position.x >= last and s.affix_label.position.x+font.get_string_size(s.affix_label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x <= 560.0,"Mission %d : la ligne suit ses pictogrammes" % number)
				for label in s.map_view.entry_label_layouts(): check(not Rect2(s.affix_label.global_position,Vector2(font.get_string_size(s.affix_label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x,20)).intersects(label.area),"Mission %d : la ligne de l'affixe ne touche pas %s" % [number,str(label.number)])
			s.free()
	var plain = game(124,0,-1,true);plain._update_interface()
	check(plain.affix_cards.get_child_count() == 2 and plain.affix_cards.get_child(1).get_child(0).modulate.a == 1.0,"Affixe rappelé actif : pictogramme net")
	plain.model.bonuses.append(Model.H_SEAL);plain._update_interface()
	check(plain.model.active_recalled_affix().is_empty() and plain.affix_cards.get_child(1).get_child(0).modulate.a < 1.0 and plain.affix_cards.get_child(0).get_child(0).modulate.a == 1.0,"Sceau des anciens : seul le rappel s'estompe")
	plain.free()

# ---------------------------------------------------------------- bonus
func armed(faction: int) -> Node:
	var s = game(28,faction,[22,20][faction],false)
	for slot in range(6):
		s.model.buy(slot,s.model.available_types()[slot%4])
		for level in range([1,2,3,4,4,2][slot]-1): s.model.upgrade(slot,slot%2 if s.model.defenders[slot].level == 3 else -1)
	s.model.gold = 900;return s

func changed(m: RefCounted, code: int) -> Array[int]:
	var slots: Array[int] = []
	for unit in m.bonus_preview(code).get("units",[]):
		var differs: bool = int(unit.level_after) > int(m.defenders[unit.slot].level)
		for field in unit.after:
			if (unit.after[field] is float or unit.after[field] is int) and unit.before.has(field) and not is_equal_approx(float(unit.before[field]),float(unit.after[field])): differs = true
		for component in ["direct","secondary","curse"]:
			if code == 11 and not is_equal_approx(unit.large_before[component],unit.large_after[component]): differs = true
		if differs: slots.append(int(unit.slot))
	return slots

func verify_bonuses(faction: int) -> void:
	var s = armed(faction)
	s.model.wave = 4;s.model.phase = "bonus"
	var shown: int = 0
	for code in range(Model.Campaign.BONUSES.size()):
		await breathe()
		var expected: Array[int] = []
		if s._bonus_concerns_units(code): expected = changed(s.model,code)
		var before: String = JSON.stringify([s.model.bonuses,s.model.defenders,s.model.gold,s.model.fortress_hp,str(s.model.rng.state)])
		s.model.bonus_offer.assign([code]);s.bonus_impact_keys.fill("");s._update_interface()
		var beneficiaries: Array[int] = s.model.bonus_beneficiaries(code)
		check(not s._bonus_concerns_units(code) or beneficiaries == expected,"Bonus %d, faction %d : bénéficiaires %s, attendus %s" % [code,faction,beneficiaries,expected])
		check(before == JSON.stringify([s.model.bonuses,s.model.defenders,s.model.gold,s.model.fortress_hp,str(s.model.rng.state)]),"Bonus %d : lecture seule" % code)
		var row: Array = s.bonus_audiences[0]
		for rank in range(6):
			check(row[rank].visible == (rank < expected.size()),"Bonus %d : un portrait par bénéficiaire" % code)
			if not row[rank].visible: continue
			shown += 1
			var unit: Dictionary = s.model.defenders[expected[rank]]
			check(row[rank].texture == Portraits.unit(unit.type) and row[rank].badge == Portraits.badge_for(unit.level,unit.branch) and row[rank].tooltip_text.contains(Model.ROSTER[unit.type].name),"Bonus %d : portrait, niveau et nom du bénéficiaire" % code)
			check(s.bonus_cards[0].get_rect().encloses(row[rank].get_rect()) and not row[rank].get_rect().intersects(s.bonus_detail_buttons[0].get_rect()),"Bonus %d : portraits dans la carte" % code)
			var scope: Label = s.bonus_scopes[0]
			check(row[rank].position.y >= scope.position.y+scope.get_line_count()*scope.get_line_height()-2.0 and row[rank].get_rect().end.y <= s.bonus_notes[0].position.y+1.0,"Bonus %d : portraits entre les bénéficiaires et la remarque" % code)
		check(not s.bonus_notes[0].text.contains("concerné%s" % "s") and (expected.is_empty() or not s.bonus_notes[0].text.contains("défenseurs concernés")),"Bonus %d : plus de compte écrit (%s)" % [code,s.bonus_notes[0].text])
		check(s.bonus_notes[0].get_line_count()*s.bonus_notes[0].get_line_height() <= s.bonus_notes[0].size.y,"Bonus %d : la remarque tient" % code)
		# Détail : une ligne par défenseur cité, avec son portrait et son nom (v0.313, maquette d6132c0b : la fiche remplace le texte).
		s._open_bonus_details(0)
		var slots: Array = s.impact_slots
		var sheet: Control = s.bonus_sheets[0]
		var rows: Array = [] if sheet == null else sheet.get_children().filter(func(child: Node) -> bool: return child.has_meta("slot"))
		# Moral montant (v0.317, maquette 97116a3d) : la frise des vagues restantes remplace les lignes des défenseurs.
		var frieze: bool = code == Model.B_MORALE
		check(rows.size() == (0 if frieze else slots.size()),"Bonus %d : une ligne par défenseur cité (%d, %d)" % [code,rows.size(),slots.size()])
		for rank in range(mini(rows.size(),slots.size())):
			var unit: Dictionary = s.model.defenders[slots[rank]]
			var portrait = rows[rank].get_child(0)
			check(int(rows[rank].get_meta("slot")) == slots[rank] and portrait.texture == Portraits.unit(unit.type) and portrait.badge == Portraits.badge_for(unit.level,unit.branch),"Bonus %d : portrait de la ligne %d" % [code,rank])
			check(rows[rank].get_child(1).text == str(Model.ROSTER[unit.type].get("short_name",Model.ROSTER[unit.type].name)),"Bonus %d : nom de la ligne %d" % [code,rank])
		check(slots.is_empty() or (sheet != null and not s.bonus_impacts[0].visible),"Bonus %d : la fiche remplace le texte devant des défenseurs" % code)
		check(not s.bonus_audiences[0][0].visible,"Bonus %d : pas de seconde rangée dans le détail" % code)
		s._close_bonus_details()
		# Bonus acquis : mêmes bénéficiaires, sauf les promotions, déjà faites.
		s.model.bonuses.assign([code])
		var owned: Array[int] = s.model.bonus_beneficiaries(code)
		if s._bonus_concerns_units(code) and code not in [Model.B_PROMOTION,Model.B_ASCENSION]: check(owned == expected,"Bonus %d acquis : mêmes bénéficiaires (%s, %s)" % [code,owned,expected])
		if code in [Model.B_PROMOTION,Model.B_ASCENSION]: check(owned.is_empty() and s._bonus_audience_text(code) == "Effet immédiat, déjà appliqué.","Promotion acquise : effet déjà appliqué")
		check(s.model.bonuses == [code],"Bonus %d acquis : lecture seule" % code)
		s.model.bonuses.clear()
	check(shown > 100,"Faction %d : portraits montrés (%d)" % [faction,shown])
	# Liste des bonus acquis : trois, quatre et sept cartes.
	s.model.phase = "finished"
	for list in [[0,6,16],[0,3,6,9],[0,3,6,9,16,40,21]]:
		s.model.bonuses.assign(list);s._show_bonuses();await breathe()
		for index in range(list.size()):
			var slots: Array[int] = []
			if s._bonus_concerns_units(list[index]): slots = s.model.bonus_beneficiaries(list[index])
			for rank in range(6):
				var portrait = s.bonus_audiences[index][rank]
				check(portrait.visible == (rank < slots.size()),"Liste de %d, carte %d : un portrait par bénéficiaire" % [list.size(),index])
				if not portrait.visible: continue
				check(s.bonus_cards[index].get_rect().encloses(portrait.get_rect()) and not portrait.get_rect().intersects(s.bonus_detail_buttons[index].get_rect()),"Liste de %d, carte %d : portraits au-dessus du bouton" % [list.size(),index])
				check(portrait.position.y >= s.bonus_scopes[index].position.y+s.bonus_scopes[index].get_line_count()*s.bonus_scopes[index].get_line_height()-4.0,"Liste de %d, carte %d : portraits sous les bénéficiaires écrits" % [list.size(),index])
			check(Rect2(Vector2.ZERO,s.bonus_body.size).encloses(s.bonus_cards[index].get_rect()),"Liste de %d : cartes dans le panneau" % list.size())
			check(s.bonus_names[index].position.y+s.bonus_names[index].get_line_count()*s.bonus_names[index].get_line_height() <= s.bonus_effects[index].position.y+2.0,"Liste de %d, carte %d : nom au-dessus de l'effet" % [list.size(),index])
			check(s.bonus_effects[index].position.y+s.bonus_effects[index].get_line_count()*s.bonus_effects[index].get_line_height() <= s.bonus_scopes[index].position.y,"Liste de %d, carte %d : effet au-dessus des bénéficiaires" % [list.size(),index])
		check(s.bonus_close.visible and (list.size() > 4 or s.bonus_close.position.y >= s.bonus_cards[0].get_rect().end.y) and s.bonus_close.get_rect().end.y <= s.bonus_body.size.y,"Liste de %d : fermeture accessible" % list.size())
		s._open_bonus_details(0)
		check(s.bonus_audiences[0][0].visible and s.bonus_audiences[0][0].get_rect().end.y <= s.bonus_impact_scrollers[0].position.y,"Liste de %d, détail : portraits au-dessus du texte" % list.size())
		s._close_bonuses()
	s.free()

# ---------------------------------------------------------------- bilan
func verify_summary(faction: int) -> void:
	var s = game(28,faction,-1,false)
	for slot in range(6):
		s.model.buy(slot,faction*3+slot%3)
		for level in range([1,2,3,4,4,2][slot]-1): s.model.upgrade(slot,slot%2 if s.model.defenders[slot].level == 3 else -1)
	for slot in [2,3,4]: s.model.sell(slot)
	s.model.max_hp = 80;s.model.fortress_hp = 80
	for wave in range(1,11):
		s.model.start();s.model.advance(10000.0)
		if s.model.phase == "bonus": s.model.choose_bonus(s.model.bonus_offer[0])
		if wave == 2: s.model.sell(0)
		if not s.model.prepare_next_wave(): break
	s._update_interface();s._show_run_summary();s._set_summary_tab(0);await breathe()
	var lossy: int = 0
	# Depuis la v0.298 (maquette d19edcc8), la barre de perte devient la colonne « PV forteresse » : pertes et soins
	# sur l'échelle commune du bilan (détail vérifié par test_summary_marks_v298.gd).
	for index in range(10):
		var bar = s.summary_fortress_marks[index]
		var record: Dictionary = {}
		for item in s.model.wave_history: if item.wave == index+1: record = item
		var lost: int = Report.wave_losses(record)
		check(bar.visible == not record.is_empty(),"Faction %d, vague %d : traits des PV pour une vague relevée" % [faction,index+1])
		if bar.visible and lost > 0:
			lossy += 1
			check(bar.lost == lost and bar.bar_width(lost) > 0.0,"Faction %d, vague %d : perte tracée" % [faction,index+1])
			check(bar.position.x == s.summary_cells[index][3].position.x and bar.get_rect().end.x <= s.summary_cells[index][4].position.x,"Faction %d, vague %d : traits dans leur colonne" % [faction,index+1])
	check(lossy > 0,"Faction %d : des pertes à montrer" % faction)
	check(s.summary_boss_mark.get_parent() == s.summary_rows[9] and s.summary_boss_mark.texture == Main.WAVE_ICONS["finale"],"Vague du boss marquée")
	for number in [0,1,s.model.wave_history.size()]:
		if number > 0: s._select_summary_wave(number)
		var army: Array = []
		if number == 0:
			for slot in range(6):
				if not s.model.defenders[slot].is_empty(): army.append(s.model.defenders[slot])
		else: army = s.model.wave_history[number-1].army
		for index in range(6):
			var portrait = s.summary_army_portraits[index]
			check(portrait.visible == (index < army.size()),"Faction %d, défense %d : un portrait par défenseur" % [faction,number])
			if not portrait.visible: continue
			var unit: Dictionary = army[index]
			check(portrait.texture == Portraits.unit(int(unit.type)) and portrait.badge == Portraits.badge_for(int(unit.level),int(unit.branch)),"Faction %d, défense %d : portrait et niveau" % [faction,number])
			check(portrait.tooltip_text.contains("Niveau %d" % unit.level) and not s.summary_army[index].text.contains("Niveau"),"Faction %d, défense %d : niveau sur la pastille, écrit au survol seulement" % [faction,number])
			check(s.summary_army[index].text.begins_with(str(Model.ROSTER[unit.type].get("short_name",Model.ROSTER[unit.type].name))),"Faction %d, défense %d : nom du défenseur (%s)" % [faction,number,s.summary_army[index].text])
			var font: Font = s.summary_army[index].get_theme_font("font")
			for line in s.summary_army[index].text.split("\n"): check(font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x <= s.summary_army[index].size.x,"Faction %d, défense %d : « %s » tient" % [faction,number,line])
			check(s.summary_army[index].position.x >= portrait.get_rect().end.x and portrait.get_rect().end.y <= s.summary_wave_arrivals.position.y,"Faction %d : nom à droite du portrait, au-dessus des arrivées" % faction)
	# Tous les noms et spécialisations possibles tiennent à côté de leur portrait.
	for type in range(Model.ROSTER.size()):
		for branch in range(2):
			s._fill_summary_army([{"slot":0,"type":type,"level":4,"branch":branch}])
			var label: Label = s.summary_army[0]
			for line in label.text.split("\n"): check(label.get_theme_font("font").get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x <= label.size.x,"Défenseur %d : « %s » tient dans le bilan" % [type,line])
			check(label.position.y >= s.summary_final_button.get_rect().end.y+3.0 and label.get_line_count()*label.get_line_height()+(label.get_line_count()-1)*label.get_theme_constant("line_spacing") <= 34.0,"Défenseur %d : deux lignes à hauteur du portrait" % type)
	s._fill_summary_army([]);check(s.summary_army[0].text == "Aucun défenseur" and not s.summary_army_portraits[0].visible,"Défense vide : le texte, sans portrait")
	s._set_summary_tab(1)
	var highest: float = 0.0
	for row in s.performance_rows: highest = maxf(highest,row.direct_hp+row.secondary_hp+row.curse_hp)
	check(s.performance_portraits.size() == s.performance_rows.size() and s.performance_bars.size() == s.performance_rows.size() and highest > 0.0,"Faction %d : un portrait et une barre par défenseur" % faction)
	for index in range(s.performance_rows.size()):
		var row: Dictionary = s.performance_rows[index]
		var portrait = s.performance_portraits[index]
		check(portrait.texture == Portraits.unit(int(row.type)) and portrait.badge == Portraits.badge_for(int(row.level),int(row.branch)) and portrait.faded == (not row.present_at_end),"Faction %d, défenseur %d : portrait, niveau, estompé s'il est vendu" % [faction,index])
		check(is_equal_approx(s.performance_bars[index].share,(row.direct_hp+row.secondary_hp+row.curse_hp)/highest),"Faction %d, défenseur %d : barre relative au meilleur" % [faction,index])
		check(portrait.get_parent().tooltip_text.contains("Niveau %d" % row.level),"Faction %d, défenseur %d : niveau au survol" % [faction,index])
	check(s.performance_rows.any(func(row: Dictionary) -> bool: return not row.present_at_end),"Faction %d : un défenseur vendu" % faction)
	s.free()

# ---------------------------------------------------------------- menus
func verify_menus(faction: int) -> void:
	var s = Main.new();root.add_child(s);s.set_process(false);s.meta_profile = Profile.new("");s._update_interface()
	check(s.home_portraits.size() == 6,"Accueil : trois portraits par camp")
	for index in range(6): check(s.home_portraits[index].texture == Portraits.unit(index) and s.home_portraits[index].tooltip_text == Model.ROSTER[index].name and s.home_portraits[index].position.y >= s.faction_buttons[0].get_rect().end.y,"Accueil : défenseur de départ %d" % index)
	var menu = s.campaign_menu
	for number in range(1,121):
		var id: int = s.meta_profile.begin_mission(faction,Catalogue.id_for(number),Catalogue.reward_po_for(number,0),10,0)
		s.meta_profile.credit_mission(id,faction,10,true)
	s._open_campaign(faction,1)
	for difficulty in range(2):
		menu._difficulty(difficulty)
		for chapter in range(1,21):
			menu._chapter(chapter);await breathe()
			for index in range(10):
				menu._select(index)
				var number: int = (chapter-1)*10+index+1
				var tag: String = "Campagne, mission %d, difficulté %d" % [number,difficulty]
				var definition: Dictionary = Catalogue.definition(number)
				var affix: String = str(definition.get("combat_affix",{}).get("id",""))
				var type: int = menu.attacker_of(str(definition.get("wave_set_id","")))
				check(menu.mission_affix.visible == (not affix.is_empty()) and (affix.is_empty() or (menu.mission_affix.texture == Portraits.affix(affix) and menu.mission_affix.tooltip_text == Catalogue.AFFIX_NAMES[affix])),"%s : pictogramme de l'affixe" % tag)
				check(menu.mission_attacker.visible == definition.has("wave_set_id") and (type < 0 or (menu.mission_attacker.texture == Portraits.enemy(type,faction) and not menu.mission_attacker.tooltip_text.is_empty())),"%s : portrait du nouvel attaquant" % tag)
				check(not definition.has("wave_set_id") or type >= 8,"%s : le jeu de rencontres a son attaquant" % tag)
				for control in [menu.mission_affix,menu.mission_attacker]:
					if control.visible: check(menu.terrain_preview.get_rect().encloses(control.get_rect()),"%s : image dans la miniature" % tag)
				if menu.mission_affix.visible and menu.mission_attacker.visible: check(not menu.mission_affix.get_rect().intersects(menu.mission_attacker.get_rect()),"%s : images côte à côte" % tag)
				# Aucune image sur un emplacement, un chemin ou la forteresse de la miniature.
				var layout: Dictionary = menu.terrain_preview.geometry()
				for point in layout.slots:
					for control in [menu.mission_affix,menu.mission_attacker]: check(not control.visible or not control.get_rect().grow(5.0).has_point(menu.terrain_preview.position+point),"%s : image hors des emplacements" % tag)
				var recall: Dictionary = Catalogue.Recalls.plan(number)
				# Rappels en lignes depuis la v0.299 (maquette de Codex 836e4f72) : attaquant puis affixe, image dans sa ligne, sous le bouton des talents.
				var expected: Array[Texture2D] = []
				if difficulty == 1 and int(recall.attacker) > 0: expected.append(Portraits.enemy(int(Catalogue.Recalls.ATTACKERS[int(recall.attacker)].type),faction))
				if difficulty == 1 and int(recall.affix) > 0: expected.append(Portraits.affix(str(Catalogue.biome_affix(int(recall.affix)).id)))
				var shown: Array = menu.recall_rows.filter(func(row): return row.visible)
				check(shown.size() == expected.size() and range(shown.size()).all(func(index): return shown[index].get_node("Picture").texture == expected[index]),"%s : images des rappels" % tag)
				for row in shown: check(not row.get_rect().intersects(menu.talents_button.get_rect()) and Rect2(Vector2.ZERO,row.size).encloses(row.get_node("Picture").get_rect()),"%s : rappel sous le bouton, image dans sa ligne" % tag)
				# Fins de ligne : la fiche tient sur ses deux lignes (v0.291 en avait trois aux chapitres 13 et 17).
				for label in [menu.mission_detail,menu.rewards,menu.infinite_label]: check(not label.text.contains("\r") and label.get_line_count() <= 2 and label.get_minimum_size().y <= label.size.y,"%s : « %s » sur deux lignes" % [tag,label.text])
				check(not menu.mission_detail.tooltip_text.contains("\r"),"%s : infobulle sans retour chariot" % tag)
		var base: Array[int] = [faction*3,faction*3+1,faction*3+2]
		for index in range(5):
			check(menu.army_portraits[index].visible == (index < 4),"Types recrutables : trois de la faction et l'option")
			if index < 3: check(menu.army_portraits[index].texture == Portraits.unit(base[index]),"Types recrutables : %s" % Model.ROSTER[base[index]].name)
		check(menu.army_portraits[3].hollow and menu.shop_note.text.begins_with("Aucune option de boutique"),"Sans option : case vide et phrase courte")
		for portrait in menu.army_portraits:
			if portrait.visible: check(not portrait.get_rect().intersects(menu.back_button.get_rect()) and not portrait.get_rect().intersects(menu.shop_button.get_rect()) and portrait.get_rect().end.x <= menu.shop_note.position.x,"Types recrutables au-dessus des boutons, avant la phrase")
	s.meta_profile.data.banks[faction].resource = 90000
	s._open_shop(faction)
	var shop = s.shop_menu
	for page in range(ceili(Shop.for_faction(faction).size()/2.0)):
		shop.page = page;shop.refresh()
		for index in range(shop.cards.size()):
			shop._compare(index);await breathe()
			var card: Dictionary = shop.cards[index];var base_unit: Dictionary = Model.ROSTER[card.family];var other: Dictionary = Model.ROSTER[card.type]
			var expected: Array = [signf(other.price-base_unit.price),signf(other.damage-base_unit.damage),signf(other.interval-base_unit.interval),signf(other.range-base_unit.range)]
			for row in range(4):
				var trend = shop.comparison_trends[row]
				check(trend.direction == int(expected[row]),"%s, ligne %d : sens de l'écart" % [card.name,row])
				check(trend.direction == 0 or trend.good == ((trend.direction > 0) == (row in [1,3])),"%s, ligne %d : vert si l'unité y gagne" % [card.name,row])
			for row in range(4,8):
				var both: bool = base_unit.has("secondary_damage") and other.has("secondary_damage") and row < 7 and float(other.secondary_damage) > 0.0 and float(base_unit.secondary_damage) > 0.0
				if not both: check(shop.comparison_trends[row].direction == 0 or (row < 7 and base_unit.has("secondary_damage") and other.has("secondary_damage")),"%s, ligne %d : pas de flèche sans deux valeurs" % [card.name,row])
				else:
					var field: String = ["secondary_damage","secondary_cap","radius"][row-4]
					check(shop.comparison_trends[row].direction == int(signf(float(other[field])-float(base_unit[field]))),"%s, ligne %d : écart de %s" % [card.name,row,field])
			check(shop.comparison_portraits[0].texture == Portraits.unit(card.family) and shop.comparison_portraits[1].texture == Portraits.unit(card.type),"%s : les deux portraits" % card.name)
			for column in range(2): check(shop.comparison_portraits[column].get_rect().end.y <= shop.comparison_headers[column+1].position.y,"%s : portrait au-dessus de son nom" % card.name)
			shop._close_comparison()
	shop.page = 0;shop.refresh()
	var chosen: Dictionary = Shop.for_faction(faction)[0]
	s.meta_profile.buy_shop_unit(faction,chosen.id);s.meta_profile.select_shop_unit(faction,chosen.id);shop.close()
	menu._difficulty(0)
	check(menu.army_portraits[3].texture == Portraits.unit(int(chosen.type)) and menu.army_portraits[3].tooltip_text == str(chosen.name) and menu.shop_note.text.begins_with(str(chosen.name)),"Option choisie : son portrait et son nom")
	menu.close()
	s._open_meta(faction)
	var talents = s.meta_menu
	for index in range(talents.Expanded.NODE_COUNT):
		talents._inspect(index)
		if index%10 == 0: await breathe()
		var effect: Dictionary = talents.Expanded.node_effect(faction,index)
		var expected: Array = []
		if effect.has("hp"): expected.append(Portraits.fortress(faction))
		for type in effect.get("types",[]): expected.append(Portraits.unit(int(type)))
		check(expected.size() in [1,2,3,4],"Talent %d : au moins une image" % index)
		for rank in range(4):
			var portrait = talents.detail_portraits[rank]
			check(portrait.visible == (rank < expected.size()) and (rank >= expected.size() or portrait.texture == expected[rank]),"Talent %d : familles concernées" % index)
			if portrait.visible: check(Rect2(0,0,1216,110).encloses(portrait.get_rect()) and portrait.position.x >= talents.detail_text.get_rect().end.x-4.0,"Talent %d : images à droite du texte" % index)
		check(talents.detail_text.get_line_count()*(talents.detail_text.get_line_height()+talents.detail_text.get_theme_constant("line_spacing")) <= 75.0,"Talent %d : le texte tient à côté des images (%s)" % [index,talents.detail_text.text])
	check(talents.confirm.get_theme_stylebox("panel") is StyleBoxFlat and talents.confirm.get_theme_stylebox("panel").bg_color == Color("122a21") and talents.confirm.get_theme_stylebox("embedded_border").bg_color == Color("1b3b30"),"Réinitialisation : fenêtre aux couleurs du jeu")
	talents.close()
	# Choix de l'unité en mission : un portrait par unité possédée.
	s.meta_profile.data.banks[faction].shop_owned = {}
	for card in Shop.for_faction(faction).slice(0,5): s.meta_profile.data.banks[faction].shop_owned[card.id] = true
	s.model.faction = faction;s._refresh_shop_pick()
	var pictures: Array = []
	for button in s.shop_pick_list.get_children():
		if button.is_queued_for_deletion(): continue
		for child in button.get_children(): if child is Portraits.Portrait: pictures.append(child.texture)
	var owned: Array = s._owned_shop_cards().map(func(card: Dictionary) -> Texture2D: return Portraits.unit(int(card.type)))
	check(pictures == owned and owned.size() == 5,"Choix de l'unité : portraits des unités possédées (%d)" % pictures.size())
	s.free()

# ---------------------------------------------------------------- fins de ligne
## Une chaîne ordinaire écrite sur plusieurs lignes garde les fins de ligne du fichier : un retour chariot décale l'affichage (v0.291). Elles s'écrivent avec « \n ».
func verify_sources() -> void:
	for name in DirAccess.get_files_at("res://scripts"):
		if not name.ends_with(".gd"): continue
		var source: String = FileAccess.get_file_as_string("res://scripts/"+name).replace("\r\n","\n")
		var broken: int = -1;var line: int = 1;var index: int = 0
		while index < source.length():
			var c: String = source[index]
			if c == "#":
				index = source.find("\n",index)
				if index < 0: break
				continue
			if c == "\n": line += 1
			elif source.substr(index,3) == "\"\"\"":
				var close: int = source.find("\"\"\"",index+3)
				line += source.substr(index,close-index).count("\n")
				index = close+2
			elif c == "\"" or c == "'":
				var start: int = line
				index += 1
				while index < source.length() and source[index] != c:
					if source[index] == "\\": index += 1
					elif source[index] == "\n":
						line += 1
						if broken < 0: broken = start
					index += 1
			index += 1
		check(broken < 0,"%s, ligne %d : chaîne sur plusieurs lignes" % [name,broken])
