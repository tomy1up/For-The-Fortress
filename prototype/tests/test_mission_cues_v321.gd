extends SceneTree
## Repères de la v0.321 : quatre maquettes de Codex (v0.295) acceptées pour le prototype par le porteur le 4 décembre 2026.
## - Bandeau du boss (d56b1ee3) : cœur devant les PV alignés à droite, tour devant la perte de la forteresse, badge « Défaite » si l'arrivée est fatale.
## - Compte à rebours de l'annonce de vague (8e5290e7) : « VAGUE N / 10 » ou « VAGUE FINALE », secondes dans un cartouche à droite, retiré au départ.
## - Décompte suspendu (18f6bda1) : repère dans la spécialisation et dans les bonus tant que le délai avant la vague suivante est en pause.
## - Portraits des partenaires de synergie (23b43e68) : sous le plateau, un portrait par partenaire réellement lié au défenseur sélectionné.
## Valeurs écrites telles quelles d'après les ateliers de Codex ; les rejeux des ateliers donnent des images identiques au pixel (fiche design/Reperes_v0321.md).
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const View = preload("res://scripts/valley_view.gd")
const Marks = preload("res://scripts/mission_marks.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const Report = preload("res://scripts/run_report.gd")
const BOSS_MISSIONS: Array[int] = [1,26,71,145,197]
const SYNERGY_MISSIONS: Array[int] = [1,26,71,101,145,197]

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
	verify_constants()
	verify_boss_sweep()
	for side in range(2):
		verify_boss(side)
		verify_countdown(side)
		verify_pause(side)
		verify_synergy_cases(side)
		verify_synergy_sweep(side)
	for key in ["boss fatal","boss survie","boss réduit","boss 200 missions","décompte","annonce","pause spécialisation","pause bonus","pause en-tête","pause détail","pause singulier","synergie proximité","synergie spécialisation","synergie double","synergie à recruter","synergie sans lien"]:
		check(tally.get(key,0) > 0,"Cas couvert : %s (%d)" % [key,tally.get(key,0)])
	print("MISSION_CUES_V321 ",JSON.stringify(tally))
	print("MISSION_CUES_V321_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

func width(font: Font, text: String, size: int) -> float:
	return font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

func whole(value: float) -> String:
	return str(maxi(1,roundi(value))) if value > 0.0 else "0"

## Libellé témoin construit comme dans les maquettes (`_label` de main.gd : taille posée avant la police, donc au moins 23 px de haut, élargie si le texte
## à 16 px dépasse) : même place ; même hauteur si le texte est centré verticalement, même largeur s'il est centré ou aligné à droite. Ce sont les seules
## dimensions qui changent l'image : un texte calé en haut à gauche s'affiche au même endroit quelle que soit la taille de son libellé.
func like_maquette(s: Main, parent: Control, game: Label, area: Rect2) -> bool:
	var probe: Label = s._label(parent,game.text,area.position,area.size,game.get_theme_font_size("font_size"),Color.WHITE)
	var same: bool = probe.position == game.position
	if game.vertical_alignment != VERTICAL_ALIGNMENT_TOP: same = same and probe.size.y == game.size.y
	if game.horizontal_alignment != HORIZONTAL_ALIGNMENT_LEFT: same = same and probe.size.x == game.size.x
	parent.remove_child(probe)
	probe.free()
	return same

func ignores_mouse(node: Node) -> bool:
	if node is Control and (node as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE: return false
	for child in node.get_children():
		if not ignores_mouse(child): return false
	return true

# ---------------------------------------------------------------- valeurs des maquettes
func verify_constants() -> void:
	check(Marks.BOSS_VALUE_RIGHT == 448.0 and Marks.BOSS_VALUE_MAX == 126.0 and Marks.BOSS_VALUE_SIZES == [14,13,12,11] and Marks.BOSS_HEART_GAP == 21.0 and Marks.BOSS_HEART_Y == 11.0,"Boss : PV alignés à 448, 126 px au plus, de 14 à 11 px, cœur 21 px avant")
	check(Marks.BOSS_ICON == Vector2(16,16) and Marks.BOSS_TOWER == Vector2(51,49) and Marks.BOSS_THREAT_RECT == Rect2(73,47,274,20),"Boss : pictogrammes de 16 px, tour en (51, 49), perte en (73, 47) sur 274 × 20 px")
	check(Marks.BOSS_VALUE_SUFFIX == " PV" and Marks.BOSS_THREAT_TEXT == "Forteresse −%d PV si le boss passe" and Marks.BOSS_DEFEAT_TEXT == "Défaite","Boss : libellés de la maquette")
	check(Marks.BOSS_VALUE_INK == Color("e3ebdf") and Marks.BOSS_THREAT_INKS == [Color("e3dfc5"),Color("f3a899")] and Marks.BOSS_DEFEAT_INK == Color("ffd2c5"),"Boss : encres de la maquette")
	check(Marks.BOSS_DEFEAT_RECT == Rect2(371,46,77,20) and Marks.BOSS_DEFEAT_STYLE == ["503029","be7967"] and Marks.BOSS_DEFEAT_FONT == 12,"Boss : badge « Défaite » de 77 × 20 px en (371, 46)")
	check(Marks.NOTICE_TITLE_RECT == Rect2(60,9,446,24) and Marks.NOTICE_DETAIL_TOP == 13.0 and Marks.NOTICE_DETAIL_HEIGHT == 18.0 and Marks.NOTICE_DETAIL_MARGIN == 14.0 and Marks.NOTICE_DETAIL_GAP == 16.0,"Annonce au départ : places d'avant la v0.321")
	check(Marks.COUNTDOWN_TITLE_RECT == Rect2(60,8,152,26) and Marks.COUNTDOWN_DETAIL_TOP == 9.0 and Marks.COUNTDOWN_DETAIL_HEIGHT == 24.0 and Marks.COUNTDOWN_DETAIL_END == 430.0,"Compte à rebours : titre en (60, 8) sur 152 × 26 px, boss jusqu'à 430")
	check(Marks.COUNTDOWN_BADGE == Rect2(438,4,70,34) and Marks.COUNTDOWN_STYLE == ["3c3020","b4975c"] and Marks.COUNTDOWN_RADIUS == 5 and Marks.COUNTDOWN_FONT == 20 and Marks.COUNTDOWN_INK == Color("ffe2a3") and Marks.COUNTDOWN_TEXT == "%d s","Compte à rebours : cartouche de 70 × 34 px en (438, 4)")
	check(Marks.PAUSE_SPECIALISATION == Rect2(207,12,174,58) and Marks.PAUSE_BONUSES == Rect2(852,20,200,58) and Marks.PAUSE_CLOSE_GAP == 12.0 and Marks.PAUSE_HEADER_LIMIT == 60.0,"Pause : places dans la spécialisation et les bonus")
	check(Marks.PAUSE_STYLE == ["22382f","628378"] and Marks.PAUSE_RADIUS == 5 and Marks.PAUSE_BARS == [Rect2(10,11,3,12),Rect2(16,11,3,12)] and Marks.PAUSE_BAR_INK == Color("bed9ca"),"Pause : fond, bordure et deux traits")
	check(Marks.PAUSE_TITLE == "Vague %d en pause" and Marks.PAUSE_SECONDS == ["%d s restante","%d s restantes"] and Marks.PAUSE_HINTS == ["Reprise à la fermeture","Reprise en fermant les bonus"],"Pause : libellés (singulier pour 1 s)")
	check(Marks.PAUSE_LINES == [[27,4,35,23,14,"dfebd7"],[9,24,18,15,11,"e2debe"],[9,39,18,16,11,"bad0c4"]],"Pause : trois lignes de la maquette")
	check(Marks.SYNERGY_TITLE == "Synergies" and Marks.SYNERGY_TITLE_SIZE == Vector2(70,24) and Marks.SYNERGY_FONT == 13 and Marks.SYNERGY_TITLE_INK == Color("d9e8d9"),"Synergies : libellé de la maquette")
	check(Marks.SYNERGY_FIRST == 74.0 and Marks.SYNERGY_STEP == 36.0 and Marks.SYNERGY_FRAME == Rect2(0,-2,30,28) and Marks.SYNERGY_PICTURE == Rect2(2,1,26,26),"Synergies : 74 px avant le premier cadre, un cadre de 30 × 28 px tous les 36 px")
	check(Marks.SYNERGY_FILL == "192c28" and Marks.SYNERGY_EDGES == {1:"e1bb70",2:"8cbde0",3:"e1bb70"} and Marks.SYNERGY_BOTH == Rect2(3,25,24,2) and Marks.SYNERGY_BOTH_INK == Color("8cbde0"),"Synergies : filets doré et bleu")
	check(Marks.SYNERGY_DETAIL_GAP == 6.0 and Marks.SYNERGY_DETAIL_INK == Color("a3b8ad"),"Synergies : partenaire à recruter à la suite")

# ---------------------------------------------------------------- bandeau du boss
func boss_scene(side: int, number: int, difficulty: int) -> Main:
	var definition: Dictionary = Catalogue.definition(number)
	var m = Model.new(true,Model.Maps.for_id(definition.map_id))
	var s: Main = Main.new()
	s.model = m
	root.add_child(s)
	s.set_process(false)
	s._choose_faction(side)
	s.map_view.frozen_ambient = true
	s.map_view.set_process(false)
	s.inspection_pointer = Vector2(30,60)
	m.phase = "combat"
	m.wave = 10
	m.enemy_hp_percent = Catalogue.faction_hp_percent(number,side,difficulty)
	m.combat_affix = definition.get("combat_affix",{})
	m.recalled_affix = Catalogue.recalled_affix(number,difficulty)
	return s

## PV et perte de la forteresse du boss sur les 200 missions, dans les deux modes : la valeur tient en 126 px, le cœur reste après le nom, la perte avant le badge.
func verify_boss_sweep() -> void:
	var s: Main = boss_scene(0,1,0)
	var font: Font = s.boss_health.get_theme_font("font")
	var widest: float = 0.0
	for side in range(2):
		var name: String = "BOSS · "+Model.Enemies.for_profile(7,side).name
		for number in range(1,201):
			for difficulty in range(2):
				var boss: Dictionary = Model.make_enemy(17,7,0,side,Catalogue.faction_hp_percent(number,side,difficulty))
				var value: String = "%s / %s PV" % [whole(boss.max_hp),whole(boss.max_hp)]
				var size: int = Marks.boss_value_size(font,value)
				var heart: float = 448.0-ceilf(width(font,value,size))-21.0
				widest = maxf(widest,width(font,value,size))
				check(width(font,value,size) <= 126.0 and heart >= 51.0+width(font,name,18)+4.0 and heart >= 300.0,"Mission %d, faction %d, mode %d : PV « %s » en %d px après le nom" % [number,side,difficulty,value,size])
				check(width(font,Marks.BOSS_THREAT_TEXT % int(boss.fortress_damage),13) <= Marks.BOSS_THREAT_RECT.size.x,"Mission %d, faction %d : perte de la forteresse avant le badge" % [number,side])
				note("boss 200 missions")
				if size < 14: note("boss réduit")
	print("BOSS_WIDEST_VALUE=%.1f" % widest)
	s.free()

func verify_boss(side: int) -> void:
	for number in BOSS_MISSIONS:
		for difficulty in range(2):
			var s: Main = boss_scene(side,number,difficulty)
			var m = s.model
			var font: Font = s.boss_health.get_theme_font("font")
			var boss: Dictionary = Model.make_enemy(17,7,0,side,m.enemy_hp_percent)
			if not m.routes.is_empty(): boss.route_id = m.routes[0].id
			boss.distance = m.enemy_route_length(boss)*0.63
			var damage: int = int(boss.fortress_damage)
			for share in [1.0,0.4137,0.0123,-1.0]:
				boss.hp = 0.001 if share < 0.0 else boss.max_hp*share
				for remaining in [maxi(1,damage-1),damage,damage+1,60]:
					var tag: String = "Faction %d, mission %d, mode %d, %s PV, forteresse %d" % [side,number,difficulty,boss.hp,remaining]
					m.fortress_hp = remaining
					m.max_hp = maxi(20,remaining)
					m.enemies.assign([boss])
					var before: String = JSON.stringify([m.enemies,m.fortress_hp,m.gold,str(m.rng.state),m.elapsed])
					s._update_interface()
					s._update_interface()
					check(JSON.stringify([m.enemies,m.fortress_hp,m.gold,str(m.rng.state),m.elapsed]) == before,tag+" : affichage sans effet sur la partie")
					check(s.boss_panel.visible and not s.enemy_inspector.visible,tag+" : bandeau sans survol")
					var fatal: bool = damage >= remaining
					var value: String = "%s / %s PV" % [whole(boss.hp),whole(boss.max_hp)]
					var size: int = 14
					while width(font,value,size) > 126.0 and size > 11: size -= 1
					var health: Label = s.boss_health
					check(health.text == value and health.get_theme_font_size("font_size") == size and like_maquette(s,s.boss_panel,health,Rect2(302,8,146,22)),tag+" : PV « %s » en %d px (obtenu « %s », %d px)" % [value,size,health.text,health.get_theme_font_size("font_size")])
					check(health.position == Vector2(302,8) and health.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT and health.vertical_alignment == VERTICAL_ALIGNMENT_CENTER and health.get_theme_color("font_color") == Color("e3ebdf"),tag+" : PV alignés à droite en x = 448")
					var heart: TextureRect = s.boss_marks.heart
					check(heart.visible and heart.position == Vector2(448.0-ceilf(width(font,value,size))-21.0,11) and heart.size == Vector2(16,16) and heart.texture == Marks.Portraits.icon("pv_16"),tag+" : cœur juste avant les PV")
					check(s.boss_marks.tower.position == Vector2(51,49) and s.boss_marks.tower.texture == Marks.Portraits.icon("forteresse_16"),tag+" : tour devant la perte")
					var threat: Label = s.boss_threat
					check(threat.text == "Forteresse −%d PV si le boss passe" % damage and threat.position == Vector2(73,47) and like_maquette(s,s.boss_panel,threat,Rect2(73,47,274,20)) and threat.vertical_alignment == VERTICAL_ALIGNMENT_CENTER,tag+" : perte de la forteresse (« %s »)" % threat.text)
					check(threat.get_theme_color("font_color") == (Color("f3a899") if fatal else Color("e3dfc5")) and threat.get_theme_font_size("font_size") == 13,tag+" : couleur de la perte selon l'issue")
					var defeat: Panel = s.boss_marks.defeat
					check(defeat.visible == fatal and defeat.get_rect() == Rect2(371,46,77,20) and (defeat.get_child(0) as Label).text == "Défaite" and like_maquette(s,defeat,defeat.get_child(0),Rect2(0,0,77,20)) and (defeat.get_child(0) as Label).horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER and (defeat.get_child(0) as Label).vertical_alignment == VERTICAL_ALIGNMENT_CENTER,tag+" : badge « Défaite » seulement si l'arrivée est fatale, texte centré")
					check(s.boss_panel.get_theme_stylebox("panel") == s.boss_styles[int(fatal)],tag+" : fond d'alerte gardé pour l'arrivée fatale")
					check(s.boss_bar.value == boss.hp and s.boss_bar.max_value == boss.max_hp and s.boss_bar.position == Vector2(51,34),tag+" : jauge à sa place, valeurs brutes")
					check(ignores_mouse(s.boss_panel),tag+" : bandeau sans prise sur la souris")
					var cells: Array[Rect2] = [heart.get_rect(),Rect2(health.get_rect().end.x-width(font,value,size),8,width(font,value,size),22),s.boss_marks.tower.get_rect(),Rect2(73,47,width(font,threat.text,13),20)]
					if fatal: cells.append(defeat.get_rect())
					var apart: bool = true
					for a in range(cells.size()):
						for b in range(a+1,cells.size()): apart = apart and not cells[a].intersects(cells[b])
					check(apart,tag+" : cœur, PV, tour, perte et badge sans chevauchement")
					note("boss fatal" if fatal else "boss survie")
			# PV trop longs pour 14 px (aucune mission n'en a aujourd'hui) : la taille baisse d'un pixel à la fois jusqu'à tenir, le cœur suit.
			for giant in [123456.0,1234567.0,12345678.0]:
				boss.max_hp = giant
				boss.hp = giant*0.5
				m.fortress_hp = 60
				s._update_interface()
				var long_value: String = "%s / %s PV" % [whole(boss.hp),whole(boss.max_hp)]
				var reduced: int = 14
				while width(font,long_value,reduced) > 126.0 and reduced > 11: reduced -= 1
				check(s.boss_health.text == long_value and s.boss_health.get_theme_font_size("font_size") == reduced and width(font,long_value,reduced) <= 126.0,"Faction %d : « %s » réduit à %d px" % [side,long_value,reduced])
				check(s.boss_marks.heart.position.x == 448.0-ceilf(width(font,long_value,reduced))-21.0 and s.boss_marks.heart.position.x >= 300.0,"Faction %d : cœur avant les PV réduits" % side)
				if reduced < 14: note("boss réduit")
			boss.max_hp = 600.0
			boss.hp = 600.0
			s._update_interface()
			check(s.boss_health.get_theme_font_size("font_size") == 14 and s.boss_health.text == "600 / 600 PV","Faction %d : retour à 14 px" % side)
			boss.hp = 0.0
			s._update_interface()
			check(not s.boss_panel.visible,"Faction %d, mission %d : bandeau retiré à la mort du boss" % [side,number])
			s.free()

# ---------------------------------------------------------------- compte à rebours de l'annonce
func countdown_scene(side: int, number: int) -> Main:
	var definition: Dictionary = Catalogue.definition(number)
	var s: Main = Main.new()
	s.model = Model.new(true,Model.Maps.for_id(definition.map_id))
	root.add_child(s)
	s.set_process(false)
	s._choose_faction(side)
	s.map_view.frozen_ambient = true
	s.map_view.set_process(false)
	return s

func countdown(s: Main, wave: int, remaining: float) -> void:
	s.autoplay_started = true
	s.model.wave = wave
	s.model.phase = "finished"
	s.model.enemies.clear()
	s.countdown_wave = wave
	s.countdown_remaining = remaining
	s._update_interface()

func fingerprint(s: Main) -> String:
	return JSON.stringify([Report.build(s.model),str(s.model.rng.state),s.countdown_remaining,s.wave_notice_remaining])

func verify_countdown(side: int) -> void:
	for number in [1,197]:
		var s: Main = countdown_scene(side,number)
		var font: Font = s.wave_notice_title.get_theme_font("font")
		var boss: String = "Boss : "+Model.Enemies.for_profile(7,side).name
		for speed in [1.0,10.0]:
			s.speed = speed
			for wave in range(1,10):
				for remaining in [5.0,4.2,3.0,1.0,0.65,0.01]:
					var tag: String = "Faction %d, mission %d, vague %d, %.2f s, ×%d" % [side,number,wave,remaining,speed]
					countdown(s,wave,remaining)
					var before: String = fingerprint(s)
					s._update_interface()
					check(fingerprint(s) == before,tag+" : lecture sans effet")
					var title: String = "VAGUE FINALE" if wave == 9 else "VAGUE %d / 10" % (wave+1)
					var head: Label = s.wave_notice_title
					var detail: Label = s.wave_notice_detail
					check(s.wave_notice.visible and head.text == title and head.position == Vector2(60,8) and like_maquette(s,s.wave_notice,head,Rect2(60,8,152,26)) and head.vertical_alignment == VERTICAL_ALIGNMENT_CENTER,tag+" : « %s » à gauche (obtenu « %s »)" % [title,head.text])
					check(width(font,title,18) <= 152.0,tag+" : titre dans sa place")
					var detail_x: float = 60.0+width(font,title,18)+16.0
					check(detail.text == (boss if wave == 9 else "") and is_equal_approx(detail.position.x,detail_x) and detail.position.y == 9.0 and like_maquette(s,s.wave_notice,detail,Rect2(detail_x,9,430-detail_x,24)) and detail.vertical_alignment == VERTICAL_ALIGNMENT_CENTER,tag+" : boss à la suite, arrêté avant le cartouche")
					check(width(font,detail.text,13) <= detail.size.x,tag+" : nom du boss entier")
					var badge: Panel = s.countdown_badge
					check(badge.visible and badge.get_rect() == Rect2(438,4,70,34) and (badge.get_child(0) as Label).text == "%d s" % ceili(remaining) and like_maquette(s,badge,badge.get_child(0),Rect2(0,0,70,34)),tag+" : %d s dans le cartouche" % ceili(remaining))
					check(Rect2(Vector2.ZERO,s.wave_notice.size).encloses(badge.get_rect()) and badge.position.x > s.wave_notice_frame.get_rect().end.x and ignores_mouse(s.wave_notice),tag+" : cartouche dans le bandeau, sans prise sur la souris")
					var label: Label = badge.get_child(0)
					check(label.get_theme_font_size("font_size") == 20 and label.get_theme_color("font_color") == Color("ffe2a3") and label.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER and label.vertical_alignment == VERTICAL_ALIGNMENT_CENTER,tag+" : chiffres centrés à 20 px")
					note("décompte")
				countdown(s,wave,5.1)
				check(not s.wave_notice.visible and not s.countdown_badge.visible,"Faction %d, vague %d : rien avant les cinq dernières secondes" % [side,wave])
				countdown(s,wave,3.0)
				s._show_bonuses()
				check(not s.wave_notice.visible,"Faction %d, vague %d : annonce cachée pendant la lecture des bonus" % [side,wave])
				s._close_bonuses()
				check(s.wave_notice.visible and s.countdown_badge.visible,"Faction %d, vague %d : annonce rendue à la fermeture" % [side,wave])
				# Départ : l'annonce reprend ses places d'avant la v0.321, sans cartouche.
				s.model.wave = wave+1
				s.model.phase = "combat"
				if wave+1 == 10:
					var final_boss: Dictionary = Model.make_enemy(17,7,0,side)
					if not s.model.routes.is_empty(): final_boss.route_id = s.model.routes[0].id
					s.model.enemies.assign([final_boss])
				s._announce_wave()
				s.wave_notice_remaining -= 0.2
				s._update_interface()
				var head: Label = s.wave_notice_title
				var detail: Label = s.wave_notice_detail
				var announced: String = "VAGUE FINALE" if wave+1 == 10 else "VAGUE %d / 10" % (wave+1)
				check(s.wave_notice.visible and not s.countdown_badge.visible and head.text == announced and head.position == Vector2(60,9) and like_maquette(s,s.wave_notice,head,Rect2(60,9,446,24)) and head.vertical_alignment == VERTICAL_ALIGNMENT_TOP,"Faction %d, vague %d : annonce de départ à sa place" % [side,wave+1])
				var start_x: float = 60.0+width(font,announced,18)+16.0
				check(is_equal_approx(detail.position.x,start_x) and detail.position.y == 13.0 and like_maquette(s,s.wave_notice,detail,Rect2(start_x,13,520.0-14.0-start_x,18)) and detail.vertical_alignment == VERTICAL_ALIGNMENT_TOP,"Faction %d, vague %d : boss de l'annonce à sa place" % [side,wave+1])
				if wave+1 == 10: check(s.boss_panel.visible and not s.boss_panel.get_global_rect().intersects(s.wave_notice.get_global_rect()),"Faction %d : bandeau du boss sous l'annonce finale" % side)
				note("annonce")
		s.free()

# ---------------------------------------------------------------- décompte suspendu
func pause_scene(side: int) -> Main:
	var s: Main = Main.new()
	root.add_child(s)
	s.set_process(false)
	s._choose_faction(side)
	s.map_view.set_process(false)
	s.map_view.frozen_ambient = true
	s.model.gold = 1000
	s.selected = 0
	s._buy(0)
	s._upgrade()
	s._upgrade()
	return s

func verify_badge(s: Main, index: int, area: Rect2, wave: int, seconds: int, tag: String) -> void:
	var badge: Panel = s.pause_badges[index]
	var other: Panel = s.pause_badges[1-index]
	check(badge.visible and not other.visible and badge.get_rect() == area,tag+" : repère en %s (obtenu %s)" % [area,badge.get_rect()])
	check(badge.get_parent() == (s.bonus_body if index == 1 else s.specialisation_title.get_parent()) and badge.get_index() == badge.get_parent().get_child_count()-1,tag+" : repère au-dessus de la fenêtre")
	check((badge.get_child(2) as Label).text == "Vague %d en pause" % wave and (badge.get_child(3) as Label).text == ("%d s restante" if seconds == 1 else "%d s restantes") % seconds,tag+" : vague %d, %d s" % [wave,seconds])
	check((badge.get_child(4) as Label).text == ("Reprise en fermant les bonus" if index == 1 else "Reprise à la fermeture"),tag+" : condition de reprise")
	check(ignores_mouse(badge) and Rect2(Vector2.ZERO,badge.get_parent().size).encloses(badge.get_rect()),tag+" : repère dans la fenêtre, sans prise sur la souris")
	var style: StyleBoxFlat = badge.get_theme_stylebox("panel")
	check(style.bg_color == Color("22382f") and style.border_color == Color("628378") and style.corner_radius_top_left == 5 and (badge.get_child(0) as ColorRect).get_rect() == Rect2(10,11,3,12) and (badge.get_child(1) as ColorRect).get_rect() == Rect2(16,11,3,12),tag+" : habillage de la maquette")
	for line in range(3):
		var label: Label = badge.get_child(2+line)
		var shape: Array = Marks.PAUSE_LINES[line]
		check(label.position == Vector2(shape[0],shape[1]) and like_maquette(s,badge,label,Rect2(shape[0],shape[1],area.size.x-shape[2],shape[3])) and label.get_theme_font_size("font_size") == shape[4] and label.get_theme_color("font_color") == Color(shape[5]) and label.vertical_alignment == VERTICAL_ALIGNMENT_CENTER,tag+" : ligne %d de la maquette" % line)
		check(width(label.get_theme_font("font"),label.text,label.get_theme_font_size("font_size")) <= label.size.x,tag+" : ligne %d entière" % line)

func verify_pause(side: int) -> void:
	var s: Main = pause_scene(side)
	var tag: String = "Faction %d" % side
	var gold: int = s.model.gold
	s._upgrade()
	check(s.pending_slot == 0 and not s.pause_badges[0].visible and not s.pause_badges[1].visible,tag+" : spécialisation avant la première vague, aucun décompte")
	s._cancel_specialisation()
	countdown(s,2,15.0)
	check(not s.pause_badges[0].visible and not s.pause_badges[1].visible,tag+" : décompte en cours, aucun repère de pause")
	s._upgrade()
	s._process(2.0)
	check(s.countdown_remaining == 15.0,tag+" : délai suspendu dans la spécialisation")
	verify_badge(s,0,Rect2(207,12,174,58),3,15,tag+", spécialisation")
	var font: Font = s.specialisation_title.get_theme_font("font")
	check(s.specialisation_title.position.x+width(font,s.specialisation_title.text,22) < 207.0,tag+" : titre « Spécialisation » avant le repère")
	for line in s.specialisation_cost.text.split("\n"):
		if line.is_empty(): continue
		check(s.specialisation_cost.position.x+width(font,line,13) < 207.0 or s.specialisation_cost.position.y >= 70.0,tag+" : coût lisible à côté du repère (« %s »)" % line)
		break
	note("pause spécialisation")
	s._cancel_specialisation()
	check(not s.pause_badges[0].visible,tag+" : repère retiré à la fermeture")
	s._process(1.0)
	check(s.countdown_remaining == 14.0 and s.model.gold == gold,tag+" : délai repris")
	s._show_bonuses()
	s._process(2.0)
	check(s.countdown_remaining == 14.0,tag+" : délai suspendu dans les bonus")
	verify_badge(s,1,Rect2(852,20,200,58),3,14,tag+", bonus")
	check(not s.pause_badges[1].get_global_rect().intersects(s.bonus_close.get_global_rect()),tag+" : « Fermer » dégagé")
	var title_end: float = s.bonus_title.position.x+width(s.bonus_title.get_theme_font("font"),s.bonus_title.text,26)
	check(title_end < 852.0,tag+" : titre des bonus avant le repère")
	note("pause bonus")
	s._close_bonuses()
	check(not s.pause_badges[1].visible,tag+" : repère retiré en fermant les bonus")
	# Liste dense : « Fermer » dans l'en-tête, le repère passe à sa gauche ; détail d'un bonus : le repère reste.
	countdown(s,8,3.0)
	s.model.heroic_bonus_chapter = 20
	s.model.bonuses.assign([0,5,6,9,10,60])
	s._show_bonuses()
	check(s.bonus_close.visible and s.bonus_close.position.y < 60.0,tag+" : « Fermer » dans l'en-tête")
	var header: Rect2 = Rect2(s.bonus_close.position.x-200-12,20,200,58)
	verify_badge(s,1,header,9,3,tag+", bonus en deux rangées")
	check(not s.pause_badges[1].get_rect().intersects(s.bonus_close.get_rect()) and s.bonus_title.position.x+width(s.bonus_title.get_theme_font("font"),s.bonus_title.text,26) < header.position.x,tag+" : repère entre le titre et « Fermer »")
	note("pause en-tête")
	s._open_bonus_details(0)
	verify_badge(s,1,Rect2(852,20,200,58),9,3,tag+", détail d'un bonus")
	if s.bonus_detail_state.visible: check(s.bonus_detail_state.get_rect().end.x < 852.0,tag+" : état du bonus avant le repère")
	note("pause détail")
	s._close_bonus_details()
	check(s.overview_open and s.countdown_remaining == 3.0 and s.pause_badges[1].get_rect() == header,tag+" : retour à la liste, délai toujours suspendu")
	s._close_bonuses()
	countdown(s,8,0.65)
	s._show_bonuses()
	verify_badge(s,1,header,9,1,tag+", dernière seconde")
	note("pause singulier")
	s._close_bonuses()
	s._process(1.0)
	check(s.model.active and s.model.wave == 9 and not s.pause_badges[0].visible and not s.pause_badges[1].visible,tag+" : vague lancée, aucun repère")
	s.model.phase = "bonus"
	s.countdown_remaining = 4.0
	s._update_interface()
	check(not s.pause_badges[0].visible and not s.pause_badges[1].visible,tag+" : choix obligatoire hors du décompte")
	s.free()

# ---------------------------------------------------------------- partenaires de synergie
func expected_partners(m: RefCounted, slot: int) -> Dictionary:
	var partners: Dictionary = {}
	for rule in Model.Campaign.PROXIMITY+Model.Campaign.SPECIALISATIONS:
		for partner in m.synergy_partners(slot,rule):
			partners[partner] = int(partners.get(partner,0)) | (2 if rule.has("branches") else 1)
	return partners

## Ligne attendue pour le défenseur sélectionné, comparée à celle du jeu ; renvoie le nombre de portraits.
func verify_row(s: Main, tag: String) -> int:
	var slot: int = s.selected
	var m = s.model
	var shown: bool = slot >= 0 and not m.defenders[slot].is_empty() and s.pending_slot < 0 and not s.overview_open and s.map_view.upgrade_preview.is_empty() and m.phase not in ["victory","defeat"]
	var partners: Dictionary = expected_partners(m,slot) if shown else {}
	if partners.is_empty():
		check(s.synergy_row == null,tag+" : aucun portrait sans partenaire lié")
		if shown: note("synergie sans lien")
		return 0
	var row: Control = s.synergy_row
	if row == null:
		check(false,tag+" : ligne des partenaires attendue")
		return 0
	check(row.get_parent() == s.hint_label and s.hint_label.text.is_empty() and s.hint_label.mouse_filter == Control.MOUSE_FILTER_STOP and ignores_mouse(row),tag+" : portraits à la place du texte, survol de la ligne gardé")
	check(s.hint_label.tooltip_text.begins_with(s._synergy_tooltip(slot)),tag+" : infobulle des synergies inchangée")
	var title: Label = row.get_child(0)
	check(title.text == "Synergies" and title.position == Vector2.ZERO and like_maquette(s,row,title,Rect2(0,0,70,24)) and title.get_theme_font_size("font_size") == 13 and title.get_theme_color("font_color") == Color("d9e8d9"),tag+" : libellé « Synergies »")
	var x: float = 74.0
	var index: int = 1
	for partner in partners:
		var frame: Panel = row.get_child(index) as Panel
		var bond: int = int(partners[partner])
		if frame == null:
			check(false,tag+" : cadre %d attendu" % index)
			return 0
		var style: StyleBoxFlat = frame.get_theme_stylebox("panel")
		check(frame.get_rect() == Rect2(x,-2,30,28) and style.bg_color == Color("192c28") and style.border_color == (Color("8cbde0") if bond == 2 else Color("e1bb70")),tag+" : cadre du partenaire en E%d (lien %d)" % [partner+1,bond])
		var picture: TextureRect = frame.get_child(0)
		var expected = Marks.Portraits.unit(int(m.defenders[partner].type))
		check(picture.get_rect() == Rect2(2,1,26,26) and expected != null and picture.texture == expected and picture.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED,tag+" : portrait du défenseur en E%d" % (partner+1))
		check((frame.get_child_count() == 2) == (bond == 3),tag+" : filet bleu en bas seulement pour les deux liens")
		if bond == 3: check((frame.get_child(1) as ColorRect).get_rect() == Rect2(3,25,24,2) and (frame.get_child(1) as ColorRect).color == Color("8cbde0"),tag+" : filet de spécialisation")
		note("synergie proximité" if bond == 1 else "synergie spécialisation" if bond == 2 else "synergie double")
		x += 36.0
		index += 1
	var missing: Dictionary = View.missing_proximity(m,slot)
	if not missing.is_empty():
		var detail: Label = row.get_child(index) as Label
		var wanted: String = "Partenaire à recruter · "+" ou ".join(missing.families.map(func(family: int) -> String: return Model.ROSTER[family].name))
		check(detail != null and detail.text == wanted and detail.position == Vector2(x+6,0) and like_maquette(s,row,detail,Rect2(x+6,0,s.hint_label.size.x-x-6,24)) and detail.get_theme_color("font_color") == Color("a3b8ad"),tag+" : « %s » après les portraits" % wanted)
		if detail != null: check(width(detail.get_theme_font("font"),detail.text,13) <= detail.size.x,tag+" : partenaire à recruter entier")
		note("synergie à recruter")
		index += 1
	check(row.get_child_count() == index,tag+" : rien d'autre dans la ligne")
	var kept: Control = row
	s._update_interface()
	check(s.synergy_row == kept,tag+" : ligne gardée tant que rien ne change")
	return partners.size()

## Cas de la maquette : seul, un partenaire et un autre à recruter, trois défenseurs, spécialisations à distance, combat, défaite, fenêtres et aperçu.
func verify_synergy_cases(side: int) -> void:
	var s: Main = Main.new()
	root.add_child(s)
	s.set_process(false)
	s._choose_faction(side)
	s.map_view.set_process(false)
	s.map_view.frozen_ambient = true
	s.model.gold = 10000
	var tag: String = "Faction %d" % side
	s._select_slot(0)
	s._buy(0)
	check(verify_row(s,tag+", seul") == 0 and s.hint_label.text.begins_with("Partenaire à recruter"),tag+" : seul, texte d'avant")
	s._select_slot(1)
	s._buy(1)
	s._select_slot(0)
	check(verify_row(s,tag+", un partenaire") == 1,tag+" : un partenaire")
	s._select_slot(2)
	s._buy(2)
	s._select_slot(0)
	check(verify_row(s,tag+", trois défenseurs") == 2,tag+" : deux partenaires")
	s._select_slot(5)
	s._buy(1)
	for slot in [0,1,5]:
		s.model.upgrade(slot)
		s.model.upgrade(slot)
		s.model.upgrade(slot,0 if slot == 0 and side == 0 else 1)
	s._select_slot(0)
	check(verify_row(s,tag+", spécialisés") == 3,tag+" : proximité et spécialisation")
	s.focused_upgrade = true
	s._select_slot(2)
	check(not s.map_view.upgrade_preview.is_empty() and s.synergy_row == null and verify_row(s,tag+", aperçu d'amélioration") == 0,tag+" : aperçu d'amélioration, texte d'avant")
	s.focused_upgrade = false
	s._select_slot(0)
	s._show_bonuses()
	check(s.synergy_row == null,tag+" : bonus ouverts, pas de portraits")
	s._close_bonuses()
	check(s.synergy_row != null,tag+" : portraits rendus à la fermeture")
	s._select_slot(3)
	check(s.synergy_row == null and verify_row(s,tag+", emplacement libre") == 0,tag+" : emplacement libre")
	s._select_slot(0)
	check(s.model.start(),tag+" : vague lancée")
	s.model.advance(1.2)
	s._update_interface()
	check(verify_row(s,tag+", combat") == 3,tag+" : portraits pendant la vague")
	s.model.phase = "defeat"
	s._update_interface()
	check(s.synergy_row == null and s.mission_totals != null,tag+" : défaite, totaux de la mission à la place")
	s.free()

## Balayage : défenses tirées au hasard sur six cartes, chaque défenseur sélectionné tour à tour, en préparation puis en combat.
func verify_synergy_sweep(side: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 321+side
	for number in SYNERGY_MISSIONS:
		var definition: Dictionary = Catalogue.definition(number)
		for trial in range(12):
			var s: Main = Main.new()
			s.model = Model.new(true,Model.Maps.for_id(definition.map_id))
			root.add_child(s)
			s.set_process(false)
			s._choose_faction(side)
			s.map_view.set_process(false)
			s.map_view.frozen_ambient = true
			var m = s.model
			m.gold = 100000
			var types: Array = m.available_types()
			for slot in range(m.slots.size()):
				if rng.randf() < 0.25: continue
				if not m.buy(slot,types[rng.randi_range(0,mini(2,types.size()-1))]): continue
				var level: int = rng.randi_range(1,4)
				for step in range(level-1): m.upgrade(slot,rng.randi_range(0,1) if step == 2 else -1)
			for phase in ["preparation","combat"]:
				if phase == "combat" and not m.start(): continue
				for slot in range(m.slots.size()):
					if m.defenders[slot].is_empty(): continue
					s._select_slot(slot)
					verify_row(s,"Faction %d, mission %d, essai %d, E%d, %s" % [side,number,trial,slot+1,phase])
			s.free()
