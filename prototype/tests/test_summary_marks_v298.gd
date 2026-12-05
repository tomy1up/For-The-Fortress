extends SceneTree
## Bilan de partie (v0.298, lot 3 de la revue de lisibilité, branchement demandé par le porteur : « Oui, lot 3 ») : maquettes de Codex
## acceptées pour le prototype par le porteur, chiffres clés de l'onglet Essentiel (72d04170), composition des dégâts des défenseurs
## (c4d3ae91) et PV de la forteresse par vague (d19edcc8) le 3 décembre 2026 ; vagues jouées par chaque défenseur (d2ce8f95),
## frise des pertes (2b0f26cb), sort du boss final (47de8103) et arrivées par entrée (c9b280ff) le 5 décembre 2026.
## Rendu seulement : aucune règle ni valeur ne change. Rejoue les scénarios de Codex et compare aux valeurs de ses mesures.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const Sample = preload("res://tests/test_campaign_sample.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Report = preload("res://scripts/run_report.gd")
const Metrics = preload("res://scripts/combat_metrics.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Marks = preload("res://scripts/summary_marks.gd")
## Valeurs écrites dans les maquettes de Codex (et non relues dans le jeu, pour qu'une constante modifiée par erreur soit vue).
const TILE_ICONS: Array[String] = ["forteresse_24","ennemis_24","or_24"]
const TILE_TINTS: Array[Color] = [Color("708e7d"),Color("738d83"),Color("9e845c")]
const PO_TINT := Color("a4a171")
const PO_GAIN := Color("c5dcab")
const PO_NONE := Color("b6c8bc")
const LOSS := Color("f0aa95")
const HEAL := Color("a6d9ac")
const NONE := Color("adbbb0")
const DAMAGE_TINTS: Array[Color] = [Color("e6c987"),Color("82c9ca"),Color("c5a4ec")]
const DAMAGE_NAMES: Array[String] = ["Dégâts directs","Explosions et rebonds","Dégâts sur la durée"]
const BOSS_LABELS: Dictionary = {"not_reached":"Vague 10 non atteinte","not_spawned":"Pas encore apparu","killed":"Éliminé","escaped":"Forteresse atteinte","present":"Encore en chemin","unknown":"Issue inconnue"}
## Largeurs des trois parts de chaque barre, par recrue, relevées par Codex (`design/essais/bilan_defenseurs_v0294/Mesures.json`, branche art/codex).
const CODEX_DAMAGE: Dictionary = {"0_combat":[[0,[150,0,0]],[1,[126,0,0]],[2,[26,10,0]]],"0_empty":[],"0_scroll":[[10,[0,0,0]],[11,[3,0,0]],[12,[5,2,0]],[13,[8,0,0]],[14,[11,0,0]],[15,[14,1,0]],[20,[0,0,0]],[21,[5,0,0]],[22,[11,3,0]],[23,[16,0,0]],[24,[22,0,0]],[25,[27,3,0]],[30,[0,0,0]],[31,[8,0,0]],[32,[16,4,0]],[33,[25,0,0]],[34,[33,0,0]],[35,[41,4,0]],[40,[0,0,0]],[41,[11,0,0]],[42,[22,5,0]],[43,[33,0,0]],[44,[44,0,0]],[45,[55,5,0]],[50,[0,0,0]],[51,[14,0,0]],[52,[27,7,0]],[53,[41,0,0]],[54,[55,0,0]],[55,[68,7,0]],[60,[0,0,0]],[61,[16,0,0]],[62,[33,8,0]],[63,[49,0,0]],[64,[65,0,0]],[65,[82,8,0]],[70,[0,0,0]],[71,[19,0,0]],[72,[38,10,0]],[73,[57,0,0]],[74,[76,0,0]],[75,[95,10,0]],[80,[0,0,0]],[81,[22,0,0]],[82,[44,11,0]],[83,[65,0,0]],[84,[87,0,0]],[85,[109,11,0]],[90,[0,0,0]],[91,[25,0,0]],[92,[49,12,0]],[93,[74,0,0]],[94,[98,0,0]],[95,[123,12,0]],[100,[0,0,0]],[101,[27,0,0]],[102,[55,13,0]],[103,[82,0,0]],[104,[109,0,0]],[105,[136,14,0]]],"1_combat":[[0,[121,29,0]],[1,[69,25,0]],[2,[10,0,5]]],"1_empty":[],"1_scroll":[[10,[0,0,0]],[11,[3,1,0]],[12,[5,0,2]],[13,[8,2,0]],[14,[11,1,0]],[15,[14,0,1]],[20,[0,0,0]],[21,[5,3,0]],[22,[11,0,3]],[23,[16,3,0]],[24,[22,3,0]],[25,[27,0,3]],[30,[0,0,0]],[31,[8,4,0]],[32,[16,0,4]],[33,[25,4,0]],[34,[33,4,0]],[35,[41,0,4]],[40,[0,0,0]],[41,[11,5,0]],[42,[22,0,5]],[43,[33,5,0]],[44,[44,5,0]],[45,[55,0,5]],[50,[0,0,0]],[51,[14,6,0]],[52,[27,0,7]],[53,[41,7,0]],[54,[55,6,0]],[55,[68,0,7]],[60,[0,0,0]],[61,[16,9,0]],[62,[33,0,8]],[63,[49,8,0]],[64,[65,9,0]],[65,[82,0,8]],[70,[0,0,0]],[71,[19,10,0]],[72,[38,0,10]],[73,[57,10,0]],[74,[76,10,0]],[75,[95,0,10]],[80,[0,0,0]],[81,[22,11,0]],[82,[44,0,11]],[83,[65,11,0]],[84,[87,11,0]],[85,[109,0,11]],[90,[0,0,0]],[91,[25,12,0]],[92,[49,0,12]],[93,[74,12,0]],[94,[98,12,0]],[95,[123,0,12]],[100,[0,0,0]],[101,[27,14,0]],[102,[55,0,13]],[103,[82,13,0]],[104,[109,14,0]],[105,[136,0,14]]]}
## Pertes et soins par vague et échelle du bilan, relevés par Codex (`design/essais/bilan_pv_v0294/Mesures.json`).
const CODEX_FORTRESS: Dictionary = {"0_defeat":{"scale":10,"rows":{"1":[10,0],"2":[10,0]}},"0_healing":{"scale":7,"rows":{"1":[0,0],"2":[2,0],"3":[0,2],"4":[4,2],"5":[0,0],"6":[2,2],"7":[5,0],"8":[0,4],"9":[3,1],"10":[7,1]}},"0_untouched":{"scale":1,"rows":{"1":[0,0],"2":[0,0],"3":[0,0],"4":[0,0],"5":[0,0],"6":[0,0],"7":[0,0],"8":[0,0],"9":[0,0],"10":[0,0]}},"0_victory":{"scale":1,"rows":{"1":[0,0],"2":[0,0],"3":[0,0],"4":[0,0],"5":[0,0],"6":[0,0],"7":[0,0],"8":[0,0],"9":[0,0],"10":[0,0]}},"1_defeat":{"scale":10,"rows":{"1":[10,0],"2":[10,0]}},"1_healing":{"scale":7,"rows":{"1":[0,0],"2":[2,0],"3":[0,2],"4":[4,2],"5":[0,0],"6":[2,2],"7":[5,0],"8":[0,4],"9":[3,1],"10":[7,1]}},"1_untouched":{"scale":1,"rows":{"1":[0,0],"2":[0,0],"3":[0,0],"4":[0,0],"5":[0,0],"6":[0,0],"7":[0,0],"8":[0,0],"9":[0,0],"10":[0,0]}},"1_victory":{"scale":4,"rows":{"1":[0,0],"2":[0,0],"3":[0,0],"4":[4,0],"5":[0,0],"6":[0,0],"7":[0,1],"8":[0,1],"9":[0,1],"10":[0,1]}}}
## Tuiles du bilan essentiel relevées par Codex (`design/essais/bilan_essentiel_v0294/Mesures.json`) : PV, or et cadres à l'écran.
const CODEX_TILES: Dictionary = {"0_first":{"hp":24,"max_hp":24,"or":770,"cards":[[178.0,200.0,400.0,308.0],[412.0,200.0,634.0,308.0],[646.0,200.0,868.0,308.0],[880.0,200.0,1102.0,308.0]]},"0_pending":{"hp":24,"max_hp":24,"or":770,"cards":[[178.0,200.0,400.0,308.0],[412.0,200.0,634.0,308.0],[646.0,200.0,868.0,308.0],[880.0,200.0,1102.0,308.0]]},"0_replay":{"hp":24,"max_hp":24,"or":770,"cards":[[178.0,200.0,400.0,308.0],[412.0,200.0,634.0,308.0],[646.0,200.0,868.0,308.0],[880.0,200.0,1102.0,308.0]]},"0_standalone":{"hp":14,"max_hp":20,"or":752,"cards":[[178.0,200.0,474.0,308.0],[492.0,200.0,788.0,308.0],[806.0,200.0,1102.0,308.0]]},"0_three_entries":{"hp":0,"max_hp":20,"or":0,"cards":[[178.0,200.0,400.0,308.0],[412.0,200.0,634.0,308.0],[646.0,200.0,868.0,308.0],[880.0,200.0,1102.0,308.0]]},"1_first":{"hp":24,"max_hp":24,"or":761,"cards":[[178.0,200.0,400.0,308.0],[412.0,200.0,634.0,308.0],[646.0,200.0,868.0,308.0],[880.0,200.0,1102.0,308.0]]},"1_pending":{"hp":24,"max_hp":24,"or":761,"cards":[[178.0,200.0,400.0,308.0],[412.0,200.0,634.0,308.0],[646.0,200.0,868.0,308.0],[880.0,200.0,1102.0,308.0]]},"1_replay":{"hp":24,"max_hp":24,"or":761,"cards":[[178.0,200.0,400.0,308.0],[412.0,200.0,634.0,308.0],[646.0,200.0,868.0,308.0],[880.0,200.0,1102.0,308.0]]},"1_standalone":{"hp":7,"max_hp":20,"or":742,"cards":[[178.0,200.0,474.0,308.0],[492.0,200.0,788.0,308.0],[806.0,200.0,1102.0,308.0]]},"1_three_entries":{"hp":0,"max_hp":20,"or":0,"cards":[[178.0,200.0,400.0,308.0],[412.0,200.0,634.0,308.0],[646.0,200.0,868.0,308.0],[880.0,200.0,1102.0,308.0]]}}
var checks: int = 0
var failures: int = 0
var seen: Dictionary = {}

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
	verify_helpers()
	for side in range(2):
		for state in ["standalone","first","replay","pending","three_entries"]: await verify_tiles(side,state)
		for mode in ["combat","empty","scroll"]: await verify_damage(side,mode)
		for mode in ["victory","defeat","untouched","healing"]: await verify_fortress(side,mode)
		await verify_heal_scale(side)
		for mode in ["tie","defeat","untouched","empty","victory"]: await verify_loss_chart(side,mode)
		for mode in ["full","short","empty"]: await verify_presence(side,mode)
		for mode in ["not_reached","not_spawned","killed","escaped","present","unknown"]: await verify_boss(side,mode)
		for pair in [["valley_ford",0],["mine_gallery",2],["slate_crossing",3]]: await verify_routes(side,pair[0],pair[1])
	await verify_boss_rounding()
	await verify_refresh()
	verify_export_lists()
	print("Cas rencontrés : ",seen)
	print("TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- outils
func scene(side: int, model: RefCounted = null) -> Node:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	if model == null: s._choose_faction(side)
	else: s._choose_faction(side,model)
	s.map_view.frozen_ambient = true;s.map_view.set_process(false)
	s.model.rng.seed = 298 # tirages fixes : les offres de bonus ne décident pas de l'issue des scénarios
	return s

func snapshot(s: Node) -> String:
	return JSON.stringify([Report.build(s.model),s.model.wave_history,str(s.model.rng.state),s.meta_profile.data if s.meta_profile != null else null])

## La police d'un libellé de tuile : le texte tient, au plus la taille nominale, au moins 12 px, et la taille au-dessus ne tiendrait pas.
func fitted(label: Label, nominal: int) -> bool:
	var font: Font = label.get_theme_font("font")
	var px: int = label.get_theme_font_size("font_size")
	var fits: bool = font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x <= label.size.x+0.001
	var larger: bool = px == nominal or font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px+1).x > label.size.x+0.001
	note("police %d → %d" % [nominal,px])
	return fits and larger and px >= 12 and px <= nominal and label.clip_text

func child_of(parent: Node, wanted: Node) -> bool:
	return wanted != null and wanted.get_parent() == parent

# ---------------------------------------------------------------- règles
## Les décisions de dessin, sans rendu : couleurs de la jauge, traits des PV, cases de présence, barres de la frise, parts des barres.
func verify_helpers() -> void:
	var gauge = Marks.HealthTrack.new();gauge.size = Vector2(264,8)
	for case in [[1.0,"9ecea7","567064",262.0],[0.5,"b1ba77","567064",131.0],[0.25,"e2ad76","bd8274",66.0],[0.01,"e2ad76","bd8274",3.0],[0.001,"e2ad76","bd8274",2.0],[0.0,"00000000","bd8274",0.0]]:
		gauge.show_ratio(case[0])
		check((gauge.fill().a == 0.0 if case[0] <= 0.0 else gauge.fill() == Color(case[1])) and gauge.border() == Color(case[2]) and gauge.fill_width() == case[3],"Jauge à %s : remplissage %s, contour %s, largeur %s (obtenu %s, %s, %s)" % [case[0],case[1],case[2],case[3],gauge.fill().to_html(),gauge.border().to_html(),gauge.fill_width()])
	gauge.show_ratio(1.7);check(gauge.ratio == 1.0,"Jauge bornée à 100 %")
	gauge.free()
	var marks = Marks.FortressMarks.new()
	marks.show_wave(7,0,7);check(marks.lines() == [["−7",7,17,LOSS,12]] and marks.bar_width(7) == 76.0,"Perte seule : « −7 » en 12 px, trait complet")
	marks.show_wave(0,0,7);check(marks.lines() == [["0",0,17,NONE,12]] and marks.bar_width(0) == 0.0,"Vague sans mouvement : « 0 » neutre, sans trait")
	marks.show_wave(2,4,7);check(marks.lines() == [["−2",2,11,LOSS,10],["+4",4,22,HEAL,10]],"Perte et soin : deux lignes de 10 px, le soin dessous")
	check(marks.bar_width(2) == 22.0 and marks.bar_width(4) == 43.0,"Traits à l'échelle commune (2 → 22 px, 4 → 43 px)")
	marks.show_wave(0,3,7);check(marks.lines()[0][0] == "0" and marks.lines()[0][3] == NONE and marks.lines()[1][0] == "+3","Soin sans perte : zéro neutre puis « +3 »")
	marks.show_wave(1,0,500);check(marks.bar_width(1) == 2.0,"Petite perte : trait d'au moins 2 px")
	marks.free()
	var timeline = Marks.Timeline.new();timeline.recorded.assign([1,2,3,4]);timeline.present.assign([2,3])
	check([1,2,3,4,5].map(func(w): return timeline.cell(w)) == ["absent","présent","présent","absent","sans relevé"],"Présence : case vide, pleine, tiret")
	timeline.sold = true;check(timeline.cell(2) == "vendu" and timeline.cell(1) == "absent","Recrue vendue : cases atténuées")
	check(is_equal_approx(timeline.size.x,84.4) and timeline.size.y == 10.0,"Frise de présence : dix cases de 7 px au pas de 8,6 px")
	timeline.free()
	var bar = Marks.WaveBar.new()
	bar.show_wave(7,7,true,false);check(bar.bar_height() == 33.0 and bar.tint() == Color("f0a08d"),"Plus forte perte : barre pleine et claire")
	bar.show_wave(2,7,true,true);check(bar.bar_height() == 9.0 and bar.tint() == Color("bc7768") and bar.first,"Perte moindre : barre proportionnelle et sombre, point de première perte")
	bar.show_wave(1,200,true,false);check(bar.bar_height() == 2.0,"Petite perte : au moins 2 px")
	bar.show_wave(0,0,false,false);check(bar.bar_height() == 0.0 and bar.peak == 1 and not bar.played,"Vague sans relevé : pas de barre")
	bar.free()
	check(Marks.damage_widths({"direct_hp":1.0,"secondary_hp":1.0,"curse_hp":1.0},3.0) == [50,50,50],"Trois parts égales")
	check(Marks.damage_widths({"direct_hp":0.2,"secondary_hp":0.2,"curse_hp":0.2},100.0) == [0,1,0],"Parts trop petites : limites sur les cumuls arrondis")
	check(Marks.damage_widths({"direct_hp":0.0,"secondary_hp":0.0,"curse_hp":0.0},1.0) == [0,0,0],"Défenseur sans dégâts : jauge vide")
	var badges = Marks.RouteBadges.new(true);badges.show_values([0,2,4])
	check(badges.size == Vector2(107+66*3-6,19),"Pastilles de vague : intitulé de 107 px puis trois pastilles au pas de 66 px")
	badges.free()

# ---------------------------------------------------------------- Essentiel : tuiles (maquette 72d04170)
func essential_scene(side: int, state: String) -> Node:
	var s = Main.new();root.add_child(s);s.set_process(false)
	var number: int = 26 if state == "three_entries" else 1
	var id: String = Catalogue.id_for(number)
	if state != "standalone":
		var profile := Profile.new("")
		s.meta_profile = profile
		if state == "three_entries":
			for i in range(1,number):
				var proof: int = profile.begin_mission(side,Catalogue.id_for(i),60,10,100)
				profile.credit_mission(proof,side,10,true)
		if state == "replay":
			var proof: int = profile.begin_mission(side,id,60,10,100)
			profile.credit_mission(proof,side,10,true)
		s._open_campaign(side)
		s._launch_campaign_mission(id)
	else:
		s._choose_faction(side)
	s.map_view.frozen_ambient = true;s.map_view.set_process(false)
	if state == "three_entries":
		for i in range(5):
			s.model.start();s.model.advance(1000)
			if s.model.phase == "defeat": break
			s.model.prepare_next_wave()
	else:
		if state == "standalone":
			s.model.rules_v232 = false
			s.model.rules_v271 = false
		Sample.play(s.model,[0,1,2] if state == "standalone" else Sample.POSITIONS[0])
	if state == "pending":
		s.meta_profile.blocked = true
		s.meta_profile.error = "Sauvegarde temporairement indisponible."
	s._show_run_summary()
	return s

func verify_tiles(side: int, state: String) -> void:
	var s = essential_scene(side,state)
	await process_frame
	var key: String = "%d_%s" % [side,state]
	var codex: Dictionary = CODEX_TILES[key]
	var before: String = snapshot(s)
	check(s.summary_open and s.summary_essential_content.visible,"%s : bilan ouvert sur Essentiel" % key)
	check(s.model.fortress_hp == int(codex.hp) and s.model.max_hp == int(codex.max_hp) and s.model.total_income == int(codex.or),"%s : mêmes PV et même or que la maquette (%d/%d PV, %d or)" % [key,s.model.fortress_hp,s.model.max_hp,s.model.total_income])
	var cards: Array = s.summary_core_cards.duplicate()
	if s.summary_meta_card.visible: cards.append(s.summary_meta_card)
	check(cards.size() == codex.cards.size(),"%s : %d tuiles comme la maquette" % [key,codex.cards.size()])
	for index in range(mini(cards.size(),codex.cards.size())):
		var area: Rect2 = cards[index].get_global_rect();var expected: Array = codex.cards[index]
		check(area == Rect2(expected[0],expected[1],expected[2]-expected[0],expected[3]-expected[1]),"%s : tuile %d au même endroit que la maquette (%s)" % [key,index,area])
	var titles: Array[String] = ["Forteresse","Ennemis passés","Or gagné au combat"]
	var values: Array[String] = ["%d / %d PV" % [s.model.fortress_hp,s.model.max_hp],str(s.model.total_escaped),"%d or" % s.model.total_income]
	for index in range(3):
		var card: Panel = s.summary_core_cards[index]
		var mark = s.summary_tile_marks[index]
		check(child_of(card,mark) and mark.position == Vector2(16,35) and mark.size == Vector2(36,36) and mark.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s, tuile %d : cadre de 36 px en (16, 35)" % [key,index])
		check(mark.motif != null and mark.motif == Portraits.icon(TILE_ICONS[index]) and mark.tint == TILE_TINTS[index],"%s, tuile %d : pictogramme %s" % [key,index,TILE_ICONS[index]])
		for pair in [[s.summary_core_titles[index],16,titles[index]],[s.summary_key_values[index],30,values[index]]]:
			var label: Label = pair[0]
			check(label.text == pair[2],"%s, tuile %d : texte inchangé « %s »" % [key,index,label.text])
			check(label.position.x == 64.0 and label.size.x == card.size.x-80.0,"%s, tuile %d : texte de x = 64 à 16 px du bord" % [key,index])
			check(fitted(label,pair[1]),"%s, tuile %d : « %s » tient en %d px" % [key,index,label.text,label.get_theme_font_size("font_size")])
	var track = s.summary_health_track
	check(child_of(s.summary_core_cards[0],track) and track.position == Vector2(16,88) and track.size == Vector2(s.summary_core_cards[0].size.x-32,8),"%s : jauge de 8 px sous les PV, 16 px de marge" % key)
	check(is_equal_approx(track.ratio,clampf(float(s.model.fortress_hp)/s.model.max_hp,0.0,1.0)),"%s : jauge des PV restants (%s)" % [key,track.ratio])
	var po = s.summary_tile_marks[3]
	check(child_of(s.summary_meta_card,po) and po.motif != null and po.motif == Portraits.icon("po_24") and po.tint == PO_TINT and po.position == Vector2(16,35),"%s : bourse des PO dans sa tuile" % key)
	if s.summary_meta_card.visible:
		note("tuile des PO")
		for pair in [[s.summary_po_heading,16],[s.summary_meta_value,30]]:
			check(pair[0].position.x == 64.0 and pair[0].size.x == 142.0 and fitted(pair[0],pair[1]),"%s : « %s » de x = 64 à 16 px du bord" % [key,pair[0].text])
		var info: Dictionary = s._meta_reward_summary()
		var tone: Color = s.summary_meta_value.get_theme_color("font_color")
		var expected_tone: Color = {"first":PO_GAIN,"three_entries":PO_NONE,"replay":PO_NONE,"pending":Color("e6c987")}[state]
		check(tone == expected_tone,"%s : teinte du versement %s (obtenu %s, prêt %s, versé %s)" % [key,expected_tone.to_html(),tone.to_html(),info.ready,info.saved])
		check(s.summary_meta_value.text == ("+60" if state == "first" else "+0" if state in ["replay","three_entries"] else "0 / 60"),"%s : montant inchangé « %s »" % [key,s.summary_meta_value.text])
	else:
		check(state == "standalone","%s : tuile des PO cachée hors campagne seulement" % key)
	# Arrivées par entrée (maquette c9b280ff).
	var line: Label = s.summary_arrivals_by_entry
	var badges = s.summary_route_badges
	check(child_of(s.summary_core_cards[1],badges) and badges.position == line.position,"%s : pastilles à la place de la ligne des entrées" % key)
	if s.model.routes.size() > 1:
		note("tuile à plusieurs entrées")
		var counts: Array[int] = []
		for route in s.model.routes: counts.append(int(s.model.arrivals_by_route.get(route.id,0)))
		check(badges.visible and badges.values == counts and not badges.heading,"%s : une pastille par entrée, dans l'ordre des routes (%s)" % [key,badges.values])
		check(line.visible and line.modulate.a == 0.0 and line.mouse_filter == Control.MOUSE_FILTER_STOP and line.tooltip_text == line.text and line.text.contains("Entrée 1 : "),"%s : libellés complets au survol de la ligne transparente" % key)
		check(badges.position.x+badges.size.x <= s.summary_core_cards[1].size.x-8.0,"%s : pastilles dans la tuile (%s)" % [key,badges.position.x+badges.size.x])
		var total: int = 0
		for value in counts: total += value
		check(total == s.model.total_escaped,"%s : pastilles cohérentes avec le total de la tuile" % key)
	else:
		check(not line.visible and not badges.visible,"%s : une seule entrée, le total de la tuile suffit" % key)
	check(snapshot(s) == before,"%s : le bilan ne change ni le rapport ni le profil" % key)
	s.free()

# ---------------------------------------------------------------- Défenseurs : composition des dégâts (maquette c4d3ae91)
func defenders_history(model: RefCounted, mode: String) -> void:
	if mode == "empty":
		for i in range(2):
			model.start();model.advance(1000)
			if i == 0: model.prepare_next_wave()
		return
	if mode == "combat":
		Sample.play(model,Sample.POSITIONS[0]);return
	for wave in range(1,11):
		var army: Array = []
		for slot in range(6):
			army.append({"slot":slot,"type":model.faction*3+slot%3,"level":1,"branch":-1,"paid":50,"instance_id":wave*10+slot})
		var rows := Metrics.create(army)
		for slot in range(rows.size()):
			if slot == 0: continue
			rows[slot].direct_hp = float(slot*wave)
			if model.faction == 1 and slot%3 == 2: rows[slot].curse_hp = float(wave)/2.0
			elif (model.faction == 0 and slot%3 == 2) or (model.faction == 1 and slot%3 != 2): rows[slot].secondary_hp = float(wave)/2.0
			rows[slot].attacks = slot
		model.wave_history.append({"wave":wave,"performance":rows,"result":"cleared","killed":0,"escaped":0,"hp_lost":0,"income":0,"seconds":1.0,"planned":0,"spawned":0,"remaining":0,"hp_before":20,"hp_after":20,"army":army,"bonuses":[]})
	model.phase = "victory";model.wave = 10

func verify_damage(side: int, mode: String) -> void:
	var s = scene(side);defenders_history(s.model,mode)
	var before: String = snapshot(s)
	s._show_run_summary();s._set_summary_tab(1)
	await process_frame
	var key: String = "%d_%s" % [side,mode]
	var codex: Array = CODEX_DAMAGE[key]
	var rows: Array[Dictionary] = s.performance_rows
	check(rows.size() == codex.size() and s.performance_bars.size() == rows.size(),"%s : %d barres comme la maquette" % [key,codex.size()])
	var highest: float = 1.0
	for data in rows: highest = maxf(highest,data.direct_hp+data.secondary_hp+data.curse_hp)
	for index in range(mini(rows.size(),codex.size())):
		var data: Dictionary = rows[index];var bar = s.performance_bars[index]
		var total: float = data.direct_hp+data.secondary_hp+data.curse_hp
		check(bar is Marks.Composition and child_of(s.performance_list.get_child(index),bar) and bar.position == Vector2(550,33) and bar.size == Vector2(150,9),"%s, ligne %d : barre de 150 × 9 px en (550, 33)" % [key,index])
		check(int(data.instance_id) == int(codex[index][0]) and bar.widths == Array(codex[index][1]).map(func(v): return int(v)),"%s, recrue %d : mêmes parts que la maquette %s (obtenu %s)" % [key,int(data.instance_id),codex[index][1],bar.widths])
		var length: int = 0
		for width in bar.widths: length += width
		check(length == roundi(150.0*total/highest) and bar.widths.all(func(w): return w >= 0),"%s, ligne %d : longueur totale exacte" % [key,index])
		check(is_equal_approx(bar.share,total/highest),"%s, ligne %d : longueur relative au meilleur" % [key,index])
		check(not s.performance_list.get_child(index).get_children().any(func(c): return c is Portraits.Gauge),"%s, ligne %d : l'ancienne jauge uniforme a disparu" % [key,index])
		if bar.widths[1] > 0 or bar.widths[2] > 0: note("barre à plusieurs parts")
	var shown: bool = not rows.is_empty()
	check(s.performance_legend.size() == 6 and s.performance_legend.all(func(item): return item.visible == shown),"%s : légende %s" % [key,"affichée" if shown else "cachée sans défenseur"])
	for part in range(3):
		var swatch: ColorRect = s.performance_legend[part*2];var label: Label = s.performance_legend[part*2+1]
		check(swatch.color == DAMAGE_TINTS[part] and swatch.position == Vector2(24+185*part,592) and swatch.size == Vector2(12,7),"%s : pastille de légende %d" % [key,part])
		check(label.text == DAMAGE_NAMES[part] and label.position == Vector2(42+185*part,585),"%s : « %s » sous les explications" % [key,label.text])
	if mode == "scroll":
		var scroll: ScrollContainer = s.performance_list.get_parent()
		scroll.ensure_control_visible(s.performance_list.get_child(-1))
		await process_frame
		check(scroll.get_global_rect().encloses(s.performance_list.get_child(-1).get_global_rect()),"%s : dernière ligne atteinte au défilement" % key)
	s._set_summary_tab(0);s._set_summary_tab(1)
	check(snapshot(s) == before,"%s : le rapport ne change pas" % key)
	s.free()

# ---------------------------------------------------------------- Vagues : PV de la forteresse (maquette d19edcc8)
func fortress_history(model: RefCounted, mode: String) -> void:
	if mode == "defeat":
		for i in range(2):
			model.start();model.advance(1000)
			if i == 0: model.prepare_next_wave()
		return
	Sample.play(model,Sample.POSITIONS[0])
	if mode == "victory": return
	if mode == "untouched":
		for record in model.wave_history:
			record.hp_before = 20;record.hp_after = 20;record.hp_lost = 0;record.damage_taken = 0;record.max_hp = 20
		model.fortress_hp = 20;model.max_hp = 20
		return
	var losses: Array[int] = [0,2,0,4,0,2,5,0,3,7]
	var heals: Array[int] = [0,0,2,2,0,2,0,4,1,1]
	var hp: int = 20
	for i in range(10):
		var record: Dictionary = model.wave_history[i]
		if i == 3: hp += 4 # achat hors du combat, déjà compté au début de la vague
		record.max_hp = 20 if i < 3 else 24;record.hp_before = hp;record.damage_taken = losses[i]
		hp += heals[i]-losses[i]
		record.hp_after = hp;record.hp_lost = losses[i]-heals[i]
	model.fortress_hp = hp;model.max_hp = 24

func verify_fortress(side: int, mode: String) -> void:
	var s = scene(side);fortress_history(s.model,mode)
	var before: String = snapshot(s)
	s._show_run_summary();s._set_summary_tab(0)
	await process_frame
	var key: String = "%d_%s" % [side,mode]
	var codex: Dictionary = CODEX_FORTRESS[key]
	var heading: Label = s.summary_fortress_heading
	check(heading.text == "PV forteresse" and heading.position == Vector2(365,124) and heading.size.x == 95.0 and heading.mouse_filter == Control.MOUSE_FILTER_STOP,"%s : intitulé « PV forteresse » décalé de 21 px" % key)
	check(s.summary_fortress_icon.texture != null and s.summary_fortress_icon.texture == Portraits.icon("pv_16") and s.summary_fortress_icon.position == Vector2(344,126) and s.summary_fortress_icon.size == Vector2(16,16),"%s : cœur des PV devant l'intitulé" % key)
	check(heading.tooltip_text == "− PV perdus au combat · + PV rendus pendant la vague.\nMême échelle pour toutes les vagues · trait complet : %d PV." % int(codex.scale),"%s : légende et échelle (%d PV) au survol" % [key,int(codex.scale)])
	for index in range(10):
		var wave: int = index+1
		var marks = s.summary_fortress_marks[index]
		var cell: Label = s.summary_cells[index][3]
		check(child_of(s.summary_rows[index],marks) and marks.position == Vector2(320,0) and marks.size == Vector2(116,25) and marks.mouse_filter == Control.MOUSE_FILTER_IGNORE,"%s, vague %d : traits dans la colonne, sans capter la souris" % [key,wave])
		if codex.rows.has(str(wave)):
			var pair: Array = codex.rows[str(wave)]
			check(marks.visible and not cell.visible,"%s, vague %d : traits à la place du nombre" % [key,wave])
			check(marks.lost == int(pair[0]) and marks.healed == int(pair[1]) and marks.scale_max == int(codex.scale),"%s, vague %d : −%d / +%d sur %d PV comme la maquette (obtenu −%d / +%d sur %d)" % [key,wave,pair[0],pair[1],codex.scale,marks.lost,marks.healed,marks.scale_max])
			check(cell.text == str(int(pair[0])),"%s, vague %d : nombre des PV perdus gardé pour le rapport" % [key,wave])
			if int(pair[1]) > 0:
				note("vague avec soin")
				check(s.summary_rows[index].tooltip_text.contains("PV rendus à la forteresse : +%d" % int(pair[1])),"%s, vague %d : soin aussi dans l'infobulle" % [key,wave])
		else:
			check(not marks.visible and cell.visible and cell.text == "—","%s, vague %d : sans relevé, le tiret reste" % [key,wave])
	var last: int = s.model.wave_history.size()
	s.summary_rows[last-1].grab_focus()
	check(s.summary_selected_wave == last and s.summary_rows[last-1].button_pressed,"%s : dernière vague sélectionnable" % key)
	s.summary_final_button.pressed.emit()
	check(s.summary_selected_wave == 0 and snapshot(s) == before,"%s : retour à la défense finale, rapport inchangé" % key)
	s.free()

## Un soin plus grand que toutes les pertes donne l'échelle : la borne est le plus grand mouvement, perte ou soin.
func verify_heal_scale(side: int) -> void:
	var s = scene(side);fortress_history(s.model,"healing")
	s.model.wave_history[7].hp_after = int(s.model.wave_history[7].hp_after)+5 # soin de 4 → 9 PV en vague 8
	s._show_run_summary();s._set_summary_tab(0)
	await process_frame
	check(s.summary_fortress_marks[7].healed == 9 and s.summary_fortress_marks.all(func(m): return m.scale_max == 9) and s.summary_fortress_heading.tooltip_text.ends_with("trait complet : 9 PV."),"Faction %d : le plus grand soin fixe l'échelle (9 PV)" % side)
	s.free()

# ---------------------------------------------------------------- Essentiel : frise des pertes (maquette 2b0f26cb)
func verify_loss_chart(side: int, mode: String) -> void:
	var s = scene(side);fortress_history(s.model,"healing" if mode == "tie" else "defeat" if mode == "empty" else mode)
	if mode == "tie": s.model.wave_history[5].damage_taken = 7
	if mode == "empty": s.model.wave_history.clear()
	var before: String = snapshot(s)
	s._show_run_summary();s._set_summary_tab(2)
	await process_frame
	var key: String = "%d_%s" % [side,mode]
	var losses: Dictionary = {};var maximum: int = 0;var total: int = 0;var first: int = -1
	for record in s.model.wave_history:
		var loss: int = Report.wave_losses(record);losses[int(record.wave)] = loss
		if loss > 0 and first < 0: first = int(record.wave)
		maximum = maxi(maximum,loss);total += loss
	if mode == "tie": check(losses[6] == maximum and losses[10] == maximum and first == 2,"%s : deux plus fortes pertes à égalité, première perte en vague 2" % key)
	var chart: Control = s.summary_loss_chart
	check(chart.position == Vector2(24,310) and child_of(s.summary_essential_content,chart),"%s : frise sous le titre des pertes" % key)
	if losses.is_empty():
		check(not chart.visible and s.summary_loss_note.visible and s.summary_loss_button.visible and s.summary_loss_note.text == "Aucun relevé de vague disponible.","%s : sans relevé, le message courant reste" % key)
		s.free();return
	check(chart.visible and not s.summary_loss_note.visible and not s.summary_loss_button.visible,"%s : la frise remplace le texte et le bouton des pertes" % key)
	check(s.summary_loss_total.text == ("%d PV perdus" % total if total > 0 else "Aucun PV perdu") and s.summary_loss_total.get_theme_color("font_color") == (Color("f0b09e") if total > 0 else Color("bedac0")),"%s : total des pertes brutes « %s »" % [key,s.summary_loss_total.text])
	check(s.summary_loss_total.position == Vector2.ZERO and s.summary_loss_total.size == Vector2(348,24) and s.summary_loss_total.get_theme_font_size("font_size") == 17,"%s : total en 17 px" % key)
	for index in range(10):
		var wave: int = index+1;var cell: Button = s.summary_loss_waves[index];var bar = s.summary_loss_wave_bars[index]
		var amount: int = losses.get(wave,0)
		check(cell.position == Vector2(61*index,31) and cell.size == Vector2(55,72) and cell.text == str(wave) and cell.get_theme_font_size("font_size") == 13,"%s, vague %d : case de 55 × 72 px au pas de 61 px" % [key,wave])
		check(cell.disabled == not losses.has(wave),"%s, vague %d : %s" % [key,wave,"inactive sans relevé" if not losses.has(wave) else "ouvrable"])
		var tip: String = "Vague %d · %d PV perdus" % [wave,amount] if losses.has(wave) else "Vague %d non relevée" % wave
		if wave == first: tip += " · Première perte"
		if amount > 0 and amount == maximum: tip += " · Plus forte perte"
		check(cell.tooltip_text == tip,"%s, vague %d : infobulle « %s » (obtenu « %s »)" % [key,wave,tip,cell.tooltip_text])
		check(child_of(cell,bar) and bar.loss == amount and bar.peak == maxi(1,maximum) and bar.played == losses.has(wave) and bar.first == (wave == first),"%s, vague %d : barre de la vague" % [key,wave])
		var style: StyleBoxFlat = cell.get_theme_stylebox("normal")
		check(style.bg_color == (Color("1b322a") if losses.has(wave) else Color("12241f")) and style.content_margin_top == 43.0,"%s, vague %d : fond %s" % [key,wave,"de vague jouée" if losses.has(wave) else "grisé"])
		if amount > 0 and amount == maximum: note("plus forte perte")
	# Chaque case jouée ouvre sa vague dans l'onglet Vagues, focus sur la ligne ; le rapport ne bouge pas.
	for wave in losses.keys():
		s._set_summary_tab(2)
		s.summary_loss_waves[wave-1].pressed.emit()
		check(s.summary_tab == 0 and s.summary_selected_wave == wave and s.summary_rows[wave-1].has_focus(),"%s : la case %d ouvre sa vague, focus sur la ligne" % [key,wave])
	check(snapshot(s) == before,"%s : rapport inchangé après les ouvertures" % key)
	s.free()

# ---------------------------------------------------------------- Défenseurs : vagues jouées (maquette d2ce8f95)
func verify_presence(side: int, mode: String) -> void:
	var s = scene(side);var m = s.model
	m.gold = 2000
	var before_id: int = -1;var after_id: int = -1
	if mode == "empty":
		m.start();m.advance(1000);m.prepare_next_wave();m.start();m.advance(1000)
	else:
		m.buy(0,side*3);before_id = m.defenders[0].instance_id;m.buy(1,side*3+1)
		for wave in range(1,11):
			if wave == 4:
				m.sell(0);m.buy(0,side*3);after_id = m.defenders[0].instance_id
			if wave == 8: m.buy(2,side*3+2)
			m.spawn_schedule.clear();m.spawn_schedule.append({"type":1,"time":0.0})
			m.start();m.advance(1000)
			if m.phase == "defeat" or wave == 10: break
			if m.phase == "bonus": m.choose_bonus(Main.Model.reference_bonus(m.bonus_offer))
			m.prepare_next_wave()
			if mode == "short" and wave == 4:
				m.fortress_hp = 1
				m.spawn_schedule.clear();m.spawn_schedule.append({"type":7,"time":0.0})
				m.start();m.advance(1000)
				break
	var key: String = "%d_%s" % [side,mode]
	check(m.phase == ("victory" if mode == "full" else "defeat"),"%s : partie terminée (%s)" % [key,m.phase])
	var before: String = snapshot(s)
	s._show_run_summary();s._set_summary_tab(1)
	await process_frame
	var recorded: Array[int] = []
	for record in m.wave_history: recorded.append(int(record.wave))
	var header = s.performance_presence_header
	check(header.header and header.position == Vector2(384,143) and header.visible == not s.performance_rows.is_empty(),"%s : numéros des vagues %s" % [key,"sous l'intitulé" if not s.performance_rows.is_empty() else "cachés sans défenseur"])
	for index in range(s.performance_rows.size()):
		var data: Dictionary = s.performance_rows[index];var row: Control = s.performance_list.get_child(index)
		var timelines: Array = row.get_children().filter(func(c): return c is Marks.Timeline)
		check(timelines.size() == 1,"%s, ligne %d : une frise de présence" % [key,index])
		if timelines.is_empty(): continue
		var line = timelines[0]
		check(line.position == Vector2(360,14) and line.recorded == recorded and line.present == Array(data.waves) and line.sold == not data.present_at_end and not line.header,"%s, recrue %d : cases des vagues %s sur %s" % [key,int(data.instance_id),data.waves,recorded])
		var count: Label = row.get_child(1)
		check(count.text == str(data.waves.size()) and count.position.x == 360.0 and not count.visible,"%s, ligne %d : le nombre de vagues laisse place aux cases" % [key,index])
		check(row.tooltip_text.contains("Vagues jouées : " + str(data.waves)),"%s, ligne %d : détail exact au survol" % [key,index])
		if line.sold: note("recrue vendue")
	if mode != "empty":
		var former: Array = s.performance_rows.filter(func(row): return int(row.instance_id) == before_id)
		var latter: Array = s.performance_rows.filter(func(row): return int(row.instance_id) == after_id)
		check(former.size() == 1 and latter.size() == 1 and Array(former[0].waves) == [1,2,3] and not former[0].present_at_end and int(latter[0].waves[0]) == 4 and latter[0].present_at_end,"%s : recrue vendue après la vague 3 distincte de sa remplaçante" % key)
	check(snapshot(s) == before,"%s : rapport inchangé" % key)
	s.free()

# ---------------------------------------------------------------- Essentiel : sort du boss (maquette 47de8103)
func verify_boss(side: int, mode: String) -> void:
	var s = scene(side);var m = s.model
	if mode == "killed": s._prepare_campaign_capture("summary")
	elif mode == "not_reached":
		m.start();m.advance(1000);m.prepare_next_wave();m.start();m.advance(1000)
	else:
		m.wave = 10
		if mode == "escaped": m.spawn_schedule.assign([{"time":0.0,"type":7}])
		elif mode == "not_spawned":
			m.fortress_hp = 1;m.spawn_schedule.assign([{"time":0.0,"type":0},{"time":1000.0,"type":7}])
		else:
			m.fortress_hp = 1;m.spawn_schedule = Model.Campaign.schedule(10)
		m.start();m.advance(1000)
		if mode == "unknown": m.event_log.clear();m.enemies.clear()
	var result: Dictionary = Report.boss_encounter(s.model)
	var key: String = "%d_%s" % [side,mode]
	check(result.status == mode,"%s : relevé du boss « %s »" % [key,result.status])
	var before: String = snapshot(s)
	s._show_run_summary();s._set_summary_tab(2)
	await process_frame
	check(not s.summary_boss_heading.visible and not s.summary_boss_note.visible and s.summary_boss_card.position == Vector2(24,480),"%s : la carte du boss remplace le titre et la phrase" % key)
	var pending: bool = mode in ["not_reached","not_spawned","unknown"]
	check(s.summary_boss_portrait.texture != null and s.summary_boss_portrait.texture == Portraits.enemy(7,side) and s.summary_boss_portrait.position == Vector2.ZERO and s.summary_boss_portrait.size == Vector2(50,53),"%s : portrait du profil 7 dans 50 × 53 px" % key)
	check(is_equal_approx(s.summary_boss_portrait.modulate.a,0.48 if pending else 1.0),"%s : portrait %s" % [key,"atténué" if pending else "plein"])
	check(s.summary_boss_name.text == str(result.name) and not s.summary_boss_name.text.is_empty() and s.summary_boss_name.get_theme_font_size("font_size") == 19 and s.summary_boss_name.position == Vector2(63,-1),"%s : nom du boss en 19 px" % key)
	var text: String = BOSS_LABELS[mode]
	var width: float = ceilf(s.summary_boss_status.get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x)+20
	check(s.summary_boss_status.text == text and s.summary_boss_badge.position == Vector2(63,29) and s.summary_boss_badge.size == Vector2(width,22),"%s : pastille « %s »" % [key,text])
	var accent: Color = Color("bdc9bc") if pending else Color("bde1a4") if mode == "killed" else Color("f1ac99") if mode == "escaped" else Color("e6cd91")
	var style: StyleBoxFlat = s.summary_boss_badge.get_theme_stylebox("panel")
	check(s.summary_boss_status.get_theme_color("font_color") == accent and style.border_color == Color(accent,0.65),"%s : couleur de l'état" % key)
	var hp_shown: bool = mode in ["escaped","present"]
	check(s.summary_boss_hp.visible == hp_shown and s.summary_boss_hp_icon.visible == hp_shown,"%s : PV restants %s" % [key,"affichés" if hp_shown else "absents"])
	if hp_shown:
		var hp: float = float(result.remaining_hp)
		check(s.summary_boss_hp.text == "%d / %d PV" % [maxi(1,roundi(hp)) if hp > 0 else 0,roundi(float(result.max_hp))],"%s : PV entiers « %s »" % [key,s.summary_boss_hp.text])
		check(s.summary_boss_hp_icon.position == Vector2(63+width+16,32) and s.summary_boss_hp.position == Vector2(63+width+37,28),"%s : cœur et PV à droite de la pastille" % key)
	check(snapshot(s) == before,"%s : rapport inchangé" % key)
	note("boss "+mode)
	s.free()

## PV affichés en entiers, au moins 1 pour un boss vivant ; un état inconnu du relevé se lit « Issue inconnue ».
func verify_boss_rounding() -> void:
	var s = scene(0)
	s._fill_summary_boss({"status":"present","name":"Essai","remaining_hp":0.4,"max_hp":100.6})
	check(s.summary_boss_hp.text == "1 / 101 PV","PV restants arrondis, au moins 1 (obtenu « %s »)" % s.summary_boss_hp.text)
	s._fill_summary_boss({"status":"escaped","name":"Essai","remaining_hp":37.5,"max_hp":120.0})
	check(s.summary_boss_hp.text == "38 / 120 PV" and s.summary_boss_hp.visible,"PV arrondis à l'entier le plus proche")
	s._fill_summary_boss({"status":"killed","name":"Essai","remaining_hp":0.0,"max_hp":120.0})
	check(not s.summary_boss_hp.visible and s.summary_boss_status.text == "Éliminé","Boss éliminé : ni cœur ni PV")
	s._fill_summary_boss({"status":"autre","name":"Essai"})
	check(s.summary_boss_status.text == "Issue inconnue" and is_equal_approx(s.summary_boss_portrait.modulate.a,0.48),"État hors relevé : issue inconnue, portrait atténué")
	s.free()
	await process_frame

# ---------------------------------------------------------------- arrivées par entrée (maquette c9b280ff)
func verify_routes(side: int, map: String, count: int) -> void:
	var m := Model.new(true,Model.Maps.for_id(map))
	var s = scene(side,m)
	check(m.routes.size() == count,"%s : %d entrées" % [map,count])
	var expected: Array = [0,2,4] if count == 3 else [3,0] if count == 2 else []
	if count > 1:
		m.spawn_schedule.clear()
		for i in range(expected.size()):
			for n in range(expected[i]): m.spawn_schedule.append({"type":1,"time":float(m.spawn_schedule.size())*0.1,"route_id":m.routes[i].id})
	m.start();m.advance(1000)
	var record: Dictionary = m.wave_history[0]
	m.prepare_next_wave();m.start();m.advance(1000)
	if m.phase != "defeat":
		if m.phase == "bonus": m.choose_bonus(m.bonus_offer[0])
		m.prepare_next_wave();m.start();m.advance(1000)
	var key: String = "%d_%d" % [side,count]
	var before: String = snapshot(s)
	s._show_run_summary();s._set_summary_tab(2)
	await process_frame
	var badges = s.summary_route_badges
	if count > 1:
		var totals: Array[int] = []
		for route in m.routes: totals.append(int(m.arrivals_by_route.get(route.id,0)))
		check(badges.visible and badges.values == totals,"%s, Essentiel : totaux de la partie par entrée %s" % [key,totals])
	else:
		check(not badges.visible and not s.summary_arrivals_by_entry.visible,"%s, Essentiel : pas de pastille sur une carte à une entrée" % key)
	s._set_summary_tab(0);s._select_summary_wave(1)
	var wave_badges = s.summary_wave_route_badges
	var line: Label = s.summary_wave_arrivals
	check(child_of(s.summary_wave_content,wave_badges) and wave_badges.position == line.position and wave_badges.heading,"%s, Vagues : pastilles sur la ligne des arrivées, après « À la forteresse »" % key)
	if count > 1:
		check(wave_badges.visible and wave_badges.values == Array(expected).map(func(v): return int(v)) and line.modulate.a == 0.0,"%s, vague 1 : %s ennemis par entrée, zéros compris (obtenu %s)" % [key,expected,wave_badges.values])
		check(wave_badges.size.x <= line.size.x and not wave_badges.get_global_rect().intersects(s.report_status.get_global_rect()),"%s, vague 1 : pastilles dans la ligne, au-dessus du message d'export" % key)
		check(not wave_badges.get_global_rect().intersects(s.summary_army[-1].get_global_rect()),"%s, vague 1 : pastilles sous la défense" % key)
		note("pastilles de vague")
	else:
		check(not wave_badges.visible and line.modulate.a == 1.0,"%s, vague 1 : rien à montrer sur une carte à une entrée" % key)
	s._select_summary_wave(0)
	check(not wave_badges.visible and line.text.is_empty() and line.modulate.a == 1.0,"%s, défense finale : ligne vide" % key)
	check(snapshot(s) == before,"%s : rapport inchangé" % key)
	s.free()

# ---------------------------------------------------------------- mise à jour
## L'écran est rafraîchi à chaque image : les tuiles ne sont recalées que si quelque chose change, et suivent alors les PV.
func verify_refresh() -> void:
	var s = scene(1);Sample.play(s.model,Sample.POSITIONS[0])
	s._show_run_summary()
	var key: String = s.summary_tiles_key
	var sizes: Array = s.summary_key_values.map(func(label): return label.get_theme_font_size("font_size"))
	s._update_interface();s._update_interface()
	check(s.summary_tiles_key == key and s.summary_key_values.map(func(label): return label.get_theme_font_size("font_size")) == sizes,"Rafraîchissement sans changement : tuiles intactes")
	s.model.fortress_hp = 0
	s._populate_essential_summary()
	check(s.summary_key_values[0].text == "0 / %d PV" % s.model.max_hp and s.summary_health_track.ratio == 0.0 and s.summary_health_track.border() == Color("bd8274"),"Forteresse à zéro : jauge vide, contour corail")
	s.free()
	await process_frame

# ---------------------------------------------------------------- export
## Le script et la bourse des PO figurent dans les trois listes d'export (un oubli empêche le jeu exporté de démarrer).
func verify_export_lists() -> void:
	var root_path: String = ProjectSettings.globalize_path("res://")
	var presets: String = FileAccess.get_file_as_string(root_path.path_join("export_presets.cfg"))
	var script: String = FileAccess.get_file_as_string(root_path.path_join("Exporter_Windows.ps1"))
	var sources: String = FileAccess.get_file_as_string(root_path.path_join("tests/export_sources.py"))
	for item in ["scripts/summary_marks.gd","assets/ui/icons/po_24.png","assets/ui/icons/po_24.png.import"]:
		if not item.ends_with(".import"): check(presets.contains("\"res://"+item+"\""),"export_presets.cfg déclare "+item)
		check(script.contains("'"+item.replace("/","\\")+"'"),"Exporter_Windows.ps1 déclare "+item)
		check(sources.contains("'"+item+"'"),"export_sources.py déclare "+item)
	for name in TILE_ICONS+["po_24","pv_16"]: check(Portraits.icon(name) != null,"Image %s présente" % name)
