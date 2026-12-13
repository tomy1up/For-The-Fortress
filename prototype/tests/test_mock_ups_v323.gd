extends SceneTree
## Six maquettes de Codex acceptées pour le prototype par le porteur les 11 et 12 décembre 2026, branchées en v0.323 :
## - Bouton Talents (da8826b0) : pictogramme talent_16, libellé et pastille ambrée des points à placer, centrés ensemble ; texte du bouton gardé (nom accessible).
## - Pictogrammes du Cor d'alarme (7098806a) : cor_warning_24 à l'annonce, cor_active_24 à l'impulsion, dans le bandeau de combat.
## - Arrivées rapprochées (aff6faf6) : pertes additionnées dans une bulle pendant 0,40 s de combat après la première arrivée du groupe.
## - XP dans le bilan (3bdc1463) : cadres de 22 px à la place de la note, une fois le résultat enregistré.
## - Repères de campagne (3e5f4d7a) : blason de la faction avant le titre, légende des marques visibles du chapitre.
## - Sceau des anciens (8128dd95) : degats_32 natif dans le cadre « Vos défenseurs ».
## Valeurs écrites telles quelles d'après les ateliers de Codex. Les groupes de pertes sont recalculés ici depuis le journal du moteur.
## Rendu seulement : la partie et le profil ne changent pas.
const Main = preload("res://scripts/main.gd")
const Model = preload("res://scripts/valley_model.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
const View = preload("res://scripts/valley_view.gd")
const Seal = preload("res://scripts/offer_seal.gd")
const Portraits = preload("res://scripts/portraits.gd")
const Profile = preload("res://scripts/meta_profile.gd")
const Camp = preload("res://scripts/campaign_screen.gd")
const Report = preload("res://scripts/run_report.gd")
const Sample = preload("res://tests/test_campaign_sample.gd")
const TALENT_16 := preload("res://assets/ui/icons/talent_16.png")
const XP_16 := preload("res://assets/ui/icons/xp_16.png")
const BADGES: Array[Texture2D] = [preload("res://assets/ui/icons/alliance_24.png"),preload("res://assets/ui/icons/horde_24.png")]
const COR: Array[Texture2D] = [preload("res://assets/ui/combat/affixes/cor_warning_24.png"),preload("res://assets/ui/combat/affixes/cor_active_24.png")]
const FONT_KEYS: Array[String] = ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_disabled_color","font_hover_pressed_color"]
const LEGEND: Dictionary = {"completed":"Réussie","locked":"Verrouillée","unavailable":"Progression indisponible","future":"À venir"}
const MERGE := 0.40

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
	verify_alarm_missions()
	for side in range(2):
		for item in [["zero",0],["un",1],["plusieurs",8],["plein",51],["bloque",8],["absent",0]]:
			await verify_talents(side,item[0],item[1])
		await verify_talents_update(side)
		for mode in ["new","mixed","done","hero","myth","absent"]:
			verify_legend(side,mode)
		verify_legend_switch(side)
		for item in [[91,0],[104,1]]:
			await verify_alarm_banner(item[0],item[1],side)
		for pace in [1.0,2.0]:
			verify_breach(194,10,side,pace,false)
			verify_breach(198,5,side,pace,false)
		verify_breach(194,10,side,1.0,true)
		verify_breach_next_wave(198,5,side)
		verify_first_arrival(side)
		for state in ["premiere","point","plafond","rejouee","defaite","attente"]:
			verify_xp(side,state)
		verify_xp_standalone(side)
	for key in ["talent_badge","talent_plain","talent_disabled","talent_keyboard","talent_update","legend_completed","legend_locked","legend_unavailable","badge_switch",
			"alarm_warning","alarm_active","alarm_recalled","merged","split","blocked_frame","protected_wave","next_wave","xp_gain","xp_zero","xp_replay","xp_next","xp_cap",
			"xp_no_next","xp_pending","xp_standalone","seal_32","talent_update_blocked","xp_hidden_again","first_arrival"]:
		check(tally.get(key,0) > 0,"Cas rencontré : "+key)
	print("Cas rencontrés : ",tally)
	print("MOCK_UPS_V323_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

# ---------------------------------------------------------------- constantes et Sceau
func verify_constants() -> void:
	check(Main.BREACH_MERGE_SECONDS == MERGE and Main.BREACH_NOTICE_SECONDS == 2.5,"Fenêtre de regroupement de 0,40 s, bulle gardée 2,5 s")
	check(Camp.TALENT_ICON_16 == TALENT_16 and Camp.TALENT_ICON_SIZE == 16.0 and Camp.TALENT_ICON_GAP == 8.0 and Camp.TALENT_BADGE_GAP == 10.0 and Camp.TALENT_BADGE_HEIGHT == 22.0
		and Camp.TALENT_BADGE_MIN == 24.0 and Camp.TALENT_BADGE_PAD == 12.0 and Camp.TALENT_BADGE_FONT == 13,"Bouton Talents : mesures de l'atelier")
	check(Camp.TALENT_BADGE_FILL == Color("453922") and Camp.TALENT_BADGE_EDGE == Color("aa8c54") and Camp.TALENT_BADGE_INK == Color("f7dea0") and Camp.TALENT_INK == Color("e4e6d9")
		and Camp.TALENT_INK_DISABLED == Color("a6afa4") and Camp.TALENT_CAPTION == "Talents","Bouton Talents : couleurs et libellé de l'atelier")
	check(Camp.FACTION_BADGES == BADGES and Camp.FACTION_BADGE_AT == Vector2(32,28) and Camp.HEADING_X == 66.0 and Camp.HEADING_WIDTH == 380.0,"Blason à (32, 28), titre à x = 66 sur 380 px")
	check(Camp.LEGEND_X == 292 and Camp.LEGEND_MARK_Y == 175 and Camp.LEGEND_TEXT == Rect2(21,170,215,22) and Camp.LEGEND_GAP == 40 and Camp.LEGEND_FONT == 13 and Camp.LEGEND_INK == Color("bdd0c2")
		and Camp.LEGEND_ORDER == ["completed","locked","unavailable","future"] and Camp.LEGEND_NAMES == LEGEND,"Légende du chapitre : mesures et ordre de l'atelier")
	check(Main.XP_TAG_ICON == XP_16 and Main.XP_TAG_HEIGHT == 22.0 and Main.XP_TAG_GAP == 8.0 and Main.XP_TAG_PAD == 8.0 and Main.XP_TAG_ICON_LEFT == 26.0 and Main.XP_TAG_FONT == 13
		and Main.XP_TAG_FILL == Color("182c26") and Main.XP_TAG_EDGE == Color("3d584b"),"Cadres de l'XP : mesures de l'atelier")
	check(Main.XP_TAG_INKS == {"gain":Color("afe0f1"),"none":Color("b8c5bd"),"replay":Color("c7d0c0"),"total":Color("c7d8d1"),"next":Color("c7d0c0")},"Cadres de l'XP : encres de l'atelier")
	check(Seal.DEFENDERS_ICON == "degats_32" and Portraits.icon(Seal.DEFENDERS_ICON) != null and Portraits.icon(Seal.DEFENDERS_ICON).get_size() == Vector2(32,32),"Sceau : degats_32 natif")
	note("seal_32")
	for texture in [TALENT_16,XP_16]: check(texture.get_size() == Vector2(16,16),"Pictogramme de 16 px")
	for texture in BADGES+COR: check(texture.get_size() == Vector2(24,24),"Pictogramme de 24 px")
	check(View.AFFIX_ICONS.get("alarm",[]) == COR,"Cor d'alarme : annonce puis impulsion")
	check(View.affix_icon({"id":"alarm","state":"warning"}) == COR[0] and View.affix_icon({"id":"alarm","state":"active"}) == COR[1],"Cor d'alarme : un pictogramme par phase")
	check(Portraits.affix("alarm") != COR[0] and Portraits.affix("alarm") != COR[1] and Portraits.affix("alarm") != null,"Hors du bandeau, le Cor garde son cor dessiné")

# ---------------------------------------------------------------- Cor d'alarme
func mission_model(number: int, difficulty: int, side: int) -> RefCounted:
	var runtime: Dictionary = Catalogue.runtime(Catalogue.id_for(number,difficulty))
	var m := Model.new(true,Model.Maps.for_id(runtime.map_id))
	var ok: bool = m.configure_wave_set(runtime.get("wave_set_id","ford")) and m.configure_enemy_hp(Catalogue.faction_hp_percent(number,side,difficulty)) and m.configure_difficulty(difficulty)
	ok = ok and m.configure_combat_affix(runtime.get("combat_affix",{})) and m.configure_recalled_affix(Catalogue.recalled_affix(number,difficulty))
	ok = ok and m.configure_recalled_attackers(Catalogue.recalled_attackers(number,difficulty)) and m.configure_wave_reinforcements(Catalogue.wave_reinforcements(number,side))
	check(ok,"Mission %d (%d) configurée" % [number,difficulty])
	return m

func scene(side: int, m: RefCounted) -> Node:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	return s

## Chaque mission où le Cor sonne, affixe du biome ou rappel de l'Héroïque, a ses deux pictogrammes dans le bandeau.
func verify_alarm_missions() -> void:
	var found: int = 0
	for number in range(1,201):
		for difficulty in [0,1]:
			var native: Dictionary = Catalogue.runtime(Catalogue.id_for(number,difficulty)).get("combat_affix",{})
			var recalled: Dictionary = Catalogue.recalled_affix(number,difficulty)
			if native.get("id","") != "alarm" and recalled.get("id","") != "alarm": continue
			found += 1
			for state in ["warning","active"]:
				check(View.affix_icon({"id":"alarm","state":state}) == COR[int(state == "active")],"Mission %d (%d) : pictogramme du Cor, %s" % [number,difficulty,state])
	check(found > 0,"Des missions avec le Cor d'alarme")

## Comme l'atelier : annonce 1,6 s avant l'impulsion, puis impulsion ; le bandeau prend le pictogramme de la phase, et la partie ne change pas.
func verify_alarm_banner(number: int, difficulty: int, side: int) -> void:
	if difficulty == 1:
		number = 0
		for candidate in range(101,201):
			if Catalogue.recalled_affix(candidate,1).get("id","") == "alarm":
				number = candidate
				break
	var m = mission_model(number,difficulty,side)
	var s = scene(side,m)
	check(m.start(),"Mission %d : vague lancée" % number)
	var pulse: float = float(m.affix_of("alarm").interval)+m.affix_shift("alarm")
	m.advance(pulse-1.6)
	for phase in ["warning","active"]:
		if phase == "active": m.advance(1.75)
		var banner: Dictionary = View.affix_banner(m)
		check(banner.get("id","") == "alarm" and banner.get("state","") == phase,"Mission %d (%d) : bandeau du Cor, %s" % [number,difficulty,phase])
		check(str(banner.get("text","")).begins_with("Rappel · ") == (difficulty == 1),"Mission %d : rappel ou affixe du biome" % number)
		var snapshot: String = JSON.stringify([m.event_log,m.enemies,m.defenders,m.elapsed,m.gold])
		s._update_interface();s.map_view.queue_redraw()
		await process_frame
		check(View.affix_icon(banner) == COR[int(phase == "active")] and s.map_view.affix_banner_shown(),"Mission %d (%d) : pictogramme %s dans le bandeau" % [number,difficulty,phase])
		check(snapshot == JSON.stringify([m.event_log,m.enemies,m.defenders,m.elapsed,m.gold]),"Mission %d : partie inchangée par le dessin" % number)
		note("alarm_"+phase)
		if difficulty == 1: note("alarm_recalled")
	s.free()

# ---------------------------------------------------------------- bouton Talents
func campaign(side: int, mode: String, free: int) -> Array:
	var p := Profile.new("")
	var bank: Dictionary = p.data.banks[side]
	bank.xp = Profile.Experience.xp_for_points(free)
	bank.points = free
	if mode == "bloque":
		p.blocked = true
		p.error = "Contrôle de la sauvegarde"
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	s.meta_profile = p
	s.campaign_menu.open(p if mode != "absent" else null,side)
	s.faction_panel.hide()
	return [s,p]

## Face attendue d'après l'atelier : pictogramme, libellé et pastille centrés ensemble.
func expect_face(menu, caption: String, count: int, tag: String) -> void:
	var button: Button = menu.talents_button
	var layer: Control = button.get_node_or_null("TalentsFace")
	check(layer != null and layer.mouse_filter == Control.MOUSE_FILTER_IGNORE and layer.get_parent() == button,tag+" : calque du bouton")
	if layer == null: return
	var font: Font = button.get_theme_font("font")
	var font_size: int = button.get_theme_font_size("font_size")
	var width: float = ceilf(font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x)
	var badge_width: float = maxf(24,12+ceilf(font.get_string_size(str(count),HORIZONTAL_ALIGNMENT_LEFT,-1,13).x)) if count > 0 else 0.0
	var left: float = floorf((button.size.x-(16+8+width+(10+badge_width if count > 0 else 0.0)))*0.5)
	var ink: Color = Color("a6afa4") if button.disabled else Color("e4e6d9")
	var icon: TextureRect = layer.get_node_or_null("Icon")
	var text: Label = layer.get_node_or_null("Caption")
	check(icon != null and icon.texture == TALENT_16 and icon.position == Vector2(left,floorf((button.size.y-16)*0.5)) and icon.size == Vector2(16,16) and icon.modulate == (ink if button.disabled else Color.WHITE),tag+" : pictogramme de 16 px")
	check(text != null and text.text == caption and text.position == Vector2(left+24,0) and text.size.y == button.size.y and text.get_theme_color("font_color") == ink and text.get_theme_font_size("font_size") == font_size
		and text.vertical_alignment == VERTICAL_ALIGNMENT_CENTER and text.get_rect().end.x < button.size.x,tag+" : libellé « %s »" % caption)
	var pill: Panel = layer.get_node_or_null("Badge")
	check((pill != null) == (count > 0),tag+" : pastille seulement avec des points à placer")
	if pill != null and text != null:
		var number: Label = pill.get_node_or_null("Number")
		var look: StyleBoxFlat = pill.get_theme_stylebox("panel")
		check(pill.position == Vector2(text.get_rect().end.x+10,floorf((button.size.y-22)*0.5)) and pill.size == Vector2(badge_width,22) and pill.get_rect().end.x <= button.size.x-8,tag+" : pastille de %d px" % badge_width)
		check(look.bg_color == Color("453922") and look.border_color == Color("aa8c54") and look.corner_radius_top_left == 5 and look.border_width_left == 1,tag+" : pastille ambrée")
		check(number != null and number.text == str(count) and number.get_theme_font_size("font_size") == 13 and number.get_theme_color("font_color") == Color("f7dea0") and number.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER and number.size == pill.size,tag+" : nombre centré")
	check(layer.get_child_count() == (3 if count > 0 else 2),tag+" : rien de plus sur le bouton")
	for key in FONT_KEYS: check(button.get_theme_color(key) == Color.TRANSPARENT,tag+" : texte du bouton transparent ("+key+")")

func verify_talents(side: int, mode: String, free: int) -> void:
	var made: Array = campaign(side,mode,free)
	var s = made[0];var p = made[1]
	var menu = s.campaign_menu
	var button: Button = menu.talents_button
	var tag: String = "Faction %d, %s" % [side,mode]
	var available: int = free if mode not in ["bloque","absent"] else 0
	var snapshot: String = JSON.stringify(p.data)
	var full: String = "Talents · %d point%s à placer" % [available,"s" if available > 1 else ""] if available > 0 else "Consulter les talents" if mode in ["bloque","absent"] else "Préparer les talents"
	check(button.text == full,tag+" : texte complet gardé pour le nom accessible (« %s »)" % button.text)
	expect_face(menu,"Talents" if available > 0 else full,available,tag)
	if available > 0: check(menu.points_label.text == "%d/51 points débloqués" % free,tag+" : en-tête sans le nombre à placer")
	elif mode == "zero": check(menu.points_label.text == "0/51 points débloqués · 0 à placer","Sans point à placer : en-tête d'avant")
	note("talent_badge" if available > 0 else "talent_plain")
	if mode == "absent": note("talent_disabled");check(button.disabled,"Sans profil : bouton inactif")
	if mode in ["un","bloque"]:
		button.grab_focus()
		check(root.gui_get_focus_owner() == button and button.focus_mode == Control.FOCUS_ALL,tag+" : focus clavier")
		for pressed in [true,false]:
			var event := InputEventAction.new();event.action = "ui_accept";event.pressed = pressed;Input.parse_input_event(event)
		await process_frame
		await process_frame
		check(s.meta_menu.visible and s.meta_menu.faction == side,tag+" : Entrée ouvre l'arbre de la faction")
		note("talent_keyboard")
	check(snapshot == JSON.stringify(p.data),tag+" : profil inchangé")
	s.free()

## Mise à jour sur le même écran : la pastille suit le nombre de points à placer, puis disparaît sans laisser de trace.
func verify_talents_update(side: int) -> void:
	var made: Array = campaign(side,"plusieurs",8)
	var s = made[0];var p = made[1]
	var menu = s.campaign_menu
	for left in [3,12,0,1]:
		p.data.banks[side].points = left
		menu.refresh()
		await process_frame
		expect_face(menu,"Talents" if left > 0 else "Préparer les talents",left,"Faction %d, %d point(s) à placer après mise à jour" % [side,left])
		note("talent_update")
	# Sauvegarde bloquée après coup : la pastille disparaît avec le texte « Consulter les talents ».
	p.data.banks[side].points = 5
	menu.refresh()
	await process_frame
	expect_face(menu,"Talents",5,"Faction %d, 5 points avant blocage" % side)
	p.blocked = true;p.error = "Contrôle de la sauvegarde"
	menu.refresh()
	await process_frame
	expect_face(menu,"Consulter les talents",0,"Faction %d, sauvegarde bloquée après coup" % side)
	note("talent_update_blocked")
	s.free()

# ---------------------------------------------------------------- légende et blason de la campagne
func verify_legend(side: int, mode: String) -> void:
	var p := Profile.new("")
	var done: int = 200 if mode == "done" else 3 if mode == "mixed" else 0
	p.data.serial = done
	for index in range(1,done+1): p.data.banks[side].mission_rewards[Catalogue.id_for(index)] = {"reward":0,"xp":0,"run_id":index}
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	s.meta_profile = p
	var menu = s.campaign_menu
	menu.open(null if mode == "absent" else p,side)
	s.faction_panel.hide()
	menu._difficulty(1 if mode == "hero" else 2 if mode == "myth" else 0)
	var snapshot: String = JSON.stringify(p.data)
	var tag: String = "Faction %d, %s" % [side,mode]
	check(menu.faction_badge.texture == BADGES[side] and menu.faction_badge.position == Vector2(32,28) and menu.faction_badge.size == Vector2(24,24),tag+" : blason de la faction")
	check(menu.heading.position == Vector2(66,20) and menu.heading.size.x == 380.0 and menu.heading.get_line_count() == 1,tag+" : titre sur une ligne après le blason")
	check(menu.faction_badge.get_rect().end.x < menu.heading.position.x,tag+" : le blason précède le titre")
	expect_legend(menu,tag)
	for child in menu.get_children(): check(not (child is Label and child.position == Vector2(292,170)),tag+" : ancienne légende retirée")
	check(snapshot == JSON.stringify(p.data),tag+" : profil inchangé")
	s.free()

func expect_legend(menu, tag: String) -> void:
	var present: Array = []
	for node in menu.nodes: present.append(node.state)
	var shown: Array = menu.legend.get_children()
	var x: int = 292
	var rank: int = 0
	for mark in ["completed","locked","unavailable","future"]:
		if mark not in present: continue
		check(rank+1 < shown.size(),tag+" : signe et libellé « %s »" % LEGEND[mark])
		if rank+1 >= shown.size(): return
		var sign: Control = shown[rank];var title: Label = shown[rank+1]
		check(sign.mark == mark and sign.position == Vector2(x-30,175) and sign.mouse_filter == Control.MOUSE_FILTER_IGNORE,tag+" : signe « %s » centré à (%d, 179)" % [LEGEND[mark],x+8])
		check(title.text == LEGEND[mark] and title.position == Vector2(x+21,170) and title.get_theme_font_size("font_size") == 13 and title.get_theme_color("font_color") == Color("bdd0c2")
			and title.mouse_filter == Control.MOUSE_FILTER_IGNORE,tag+" : libellé « %s »" % LEGEND[mark])
		x += int(title.get_theme_font("font").get_string_size(title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x)+40
		check(x < 800,tag+" : légende dans le panneau du chapitre")
		note("legend_"+mark)
		rank += 2
	check(shown.size() == rank and rank > 0,tag+" : seules les marques visibles")
	check(menu.legend.mouse_filter == Control.MOUSE_FILTER_IGNORE,tag+" : légende transparente à la souris")

## Changement de chapitre et de faction sur le même écran : légende et blason suivent.
func verify_legend_switch(side: int) -> void:
	var p := Profile.new("")
	for index in range(1,13): p.data.banks[side].mission_rewards[Catalogue.id_for(index)] = {"reward":0,"xp":0,"run_id":index}
	p.data.serial = 12
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	s.meta_profile = p
	var menu = s.campaign_menu
	menu.open(p,side,1)
	expect_legend(menu,"Faction %d, chapitre 1" % side)
	menu._chapter(2)
	expect_legend(menu,"Faction %d, chapitre 2" % side)
	menu.open(p,1-side,1)
	check(menu.faction_badge.texture == BADGES[1-side],"Blason de l'autre faction après le changement")
	expect_legend(menu,"Faction %d, chapitre 1" % (1-side))
	note("badge_switch")
	s.free()

# ---------------------------------------------------------------- arrivées rapprochées
func arrivals(m, start: int) -> Array[float]:
	var result: Array[float] = []
	for index in range(start,m.event_log.size()):
		var event: String = m.event_log[index]
		if " arrivee " in event: result.append(float(event.get_slice(" ",0)))
	return result

## Image par image, comme l'atelier : une perte effective ouvre un groupe ou s'ajoute au groupe ouvert depuis moins de 0,40 s de combat.
func verify_breach(number: int, wave: int, side: int, pace: float, protected: bool) -> void:
	var m = mission_model(number,1,side)
	check(m.configure_heroic_bonuses((number-1)/10+1),"Bonus héroïques")
	var s = scene(side,m)
	s.speed = pace
	m.wave = wave-1
	m.phase = "finished"
	if protected:
		m.bonuses.append(Model.B_GATE);m.bonuses.append(Model.H_WALL)
	check(m.prepare_next_wave() and m.start(),"Mission %d, vague %d lancée" % [number,wave])
	var tag: String = "Faction %d, mission %d, vague %d, ×%d%s" % [side,number,wave,int(pace)," avec Herse et Muraille" if protected else ""]
	var batch_at: float = -INF
	var batch: Array = [0,0]
	var groups: int = 0
	var shown_damage: int = 0
	var real_damage: int = 0
	var blocked: int = 0
	var events_ok: bool = true
	for frame in range(1,7200):
		var escaped: int = m.total_escaped
		var hp: int = m.fortress_hp
		var repaired: int = m.repaired_total
		var cut: int = m.pact_cut_total
		var log_size: int = m.event_log.size()
		var before: Dictionary = s.map_view.breach_feedback.duplicate()
		s._process(1.0/60)
		var count: int = m.total_escaped-escaped
		var lost: int = hp-m.fortress_hp+(m.repaired_total-repaired)-(m.pact_cut_total-cut)
		if count > 0:
			var times: Array[float] = arrivals(m,log_size)
			events_ok = events_ok and times.size() == count
			if lost > 0:
				if not batch[0] == 0 and times[0] >= batch_at and times[0]-batch_at <= MERGE+0.000001:
					batch[0] += count;batch[1] += lost
					note("merged")
				else:
					if batch[0] > 0: note("split")
					batch_at = times[0];batch = [count,lost];groups += 1
					shown_damage += 0
				real_damage += lost
				check(s.map_view.breach_feedback.get("count",-1) == batch[0] and s.map_view.breach_feedback.get("damage",-1) == batch[1],tag+", image %d : bulle −%d PV ×%d" % [frame,batch[1],batch[0]])
				check(s.breach_remaining == Main.BREACH_NOTICE_SECONDS,tag+" : bulle gardée 2,5 s après la dernière perte")
			else:
				blocked += count
				check(s.map_view.breach_feedback == before or s.map_view.breach_feedback.is_empty(),tag+", image %d : une arrivée sans perte ne s'ajoute pas" % frame)
				note("blocked_frame")
		if not m.active: break
	check(events_ok,tag+" : une arrivée journalisée par ennemi passé")
	check(groups > 0,tag+" : au moins une perte affichée")
	if protected:
		check(blocked >= 1+int(m.hv("wall")),tag+" : Herse et Muraille bloquent sans s'afficher (%d)" % blocked)
		note("protected_wave")
	s.free()

## Une nouvelle vague efface la bulle et ouvre un nouveau groupe, même si sa première perte suit la dernière de près.
## Le groupe se date au temps de combat de la première arrivée de l'image, pas à la fin de l'image.
func verify_first_arrival(side: int) -> void:
	var m = mission_model(194,1,side)
	var s = scene(side,m)
	m.elapsed = 12.5
	m.event_log.append("12.000000000 apparition 3")
	m.event_log.append("12.310000000 arrivee 3")
	m.event_log.append("12.420000000 arrivee 4")
	var from: int = m.event_log.size()-3
	check(is_equal_approx(s._first_arrival_time(from),12.31),"Faction %d : première arrivée lue dans le journal" % side)
	check(is_equal_approx(s._first_arrival_time(m.event_log.size()),12.5),"Faction %d : sans arrivée, temps de combat courant" % side)
	note("first_arrival")
	s.free()

func verify_breach_next_wave(number: int, wave: int, side: int) -> void:
	var m = mission_model(number,1,side)
	check(m.configure_heroic_bonuses((number-1)/10+1),"Bonus héroïques")
	var s = scene(side,m)
	m.wave = wave-1
	m.phase = "finished"
	check(m.prepare_next_wave() and m.start(),"Vague %d lancée" % wave)
	for frame in range(1,9000):
		s._process(1.0/60)
		if not m.active: break
	if m.phase != "finished":
		check(false,"Mission %d, vague %d : la forteresse tient" % [number,wave])
		s.free()
		return
	s._start()
	check(s.map_view.breach_feedback.is_empty() and s.breach_remaining == 0.0,"Nouvelle vague : bulle effacée")
	for frame in range(1,9000):
		var escaped: int = m.total_escaped
		var hp: int = m.fortress_hp
		s._process(1.0/60)
		if m.total_escaped > escaped and hp > m.fortress_hp:
			check(s.map_view.breach_feedback.count == m.total_escaped-escaped,"Faction %d : première perte de la vague suivante dans un nouveau groupe" % side)
			note("next_wave")
			break
		if not m.active: break
	s.free()

# ---------------------------------------------------------------- XP dans le bilan
func finished_mission(side: int, state: String) -> Node:
	var id: String = Catalogue.id_for(1)
	var p := Profile.new("")
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	s.meta_profile = p
	match state:
		"point": p.data.banks[side].xp = Profile.Experience.xp_for_points(1)-1
		"plafond":
			p.data.banks[side].xp = 10000
			p.data.banks[side].points = 51
		"rejouee":
			var proof: int = p.begin_mission(side,id,60,10,100)
			check(proof > 0 and p.credit_mission(proof,side,10,true),"Mission déjà réussie")
	s._open_campaign(side)
	s._launch_campaign_mission(id)
	s.map_view.frozen_ambient = true;s.map_view.set_process(false)
	if state == "defaite":
		s.model.fortress_hp = 1
		check(s.model.start(),"Vague lancée")
		s.model.advance(1000)
	else:
		Sample.play(s.model,Sample.POSITIONS[0])
	if state == "attente":
		p.blocked = true
		p.error = "Sauvegarde temporairement indisponible."
	s._show_run_summary()
	return s

func verify_xp(side: int, state: String) -> void:
	var s = finished_mission(side,state)
	var tag: String = "Faction %d, %s" % [side,state]
	var info: Dictionary = s._meta_reward_summary()
	var group: Control = s.summary_xp_tags
	var note_label: Label = s.summary_meta_note
	var store: String = JSON.stringify([s.meta_profile.data,Report.build(s.model)])
	check(s.summary_open and s.summary_essential_content.visible,tag+" : bilan ouvert")
	if state == "attente":
		check(not info.ready and not group.visible and note_label.visible and note_label.text.begins_with("Gains non enregistrés"),tag+" : la note d'attente garde sa place")
		note("xp_pending")
		s.free()
		return
	check(info.ready and info.finished and group.visible and not note_label.visible,tag+" : cadres à la place de la note")
	check(group.position == Vector2(24,246) and group.size == note_label.size and group.mouse_filter == Control.MOUSE_FILTER_STOP and group.tooltip_text == note_label.tooltip_text and not group.tooltip_text.is_empty(),tag+" : infobulle de la note gardée")
	var bank: Dictionary = s.meta_profile.data.banks[side]
	var free: int = maxi(0,int(bank.points)-Profile.Talents.spent(bank.ranks))
	var expected: Array = []
	if int(info.xp_earned) > 0:
		expected.append(["+%d XP" % int(info.xp_earned),Color("afe0f1"),true]);note("xp_gain")
	else:
		expected.append(["0 XP gagné",Color("b8c5bd"),true]);note("xp_zero")
		if not info.first: expected.append(["Mission déjà réussie",Color("c7d0c0"),false]);note("xp_replay")
	expected.append(["%d XP au total" % int(info.xp),Color("c7d8d1"),false])
	if info.at_cap: expected.append(["51/51 points débloqués",Color("c7d0c0"),false]);note("xp_cap")
	elif free == 0: expected.append(["%d XP avant le prochain point" % (Profile.Experience.xp_for_points(int(bank.points)+1)-int(bank.xp)),Color("c7d0c0"),false]);note("xp_next")
	else: note("xp_no_next");check(s.summary_talents_button.text.begins_with("Placer"),tag+" : le bouton invite à placer les points")
	check(int(info.xp_earned) == (0 if state in ["rejouee","defaite"] else 100),tag+" : gain de la mission")
	var tiles: Array = group.get_children()
	check(tiles.size() == expected.size(),tag+" : %d cadres" % expected.size())
	var x: float = 0.0
	for rank in range(mini(tiles.size(),expected.size())):
		var tile: Panel = tiles[rank]
		var words: Label = tile.get_node_or_null("Text")
		var icon: TextureRect = tile.get_node_or_null("Icon")
		var width: float = ceilf(words.get_theme_font("font").get_string_size(expected[rank][0],HORIZONTAL_ALIGNMENT_LEFT,-1,13).x)
		var left: float = 26.0 if expected[rank][2] else 8.0
		var look: StyleBoxFlat = tile.get_theme_stylebox("panel")
		check(words.text == expected[rank][0] and words.get_theme_color("font_color") == expected[rank][1] and words.get_theme_font_size("font_size") == 13 and words.position == Vector2(left,0) and words.size == Vector2(width,22)
			and words.vertical_alignment == VERTICAL_ALIGNMENT_CENTER,tag+" : cadre « %s »" % expected[rank][0])
		check(tile.position == Vector2(x,0) and tile.size == Vector2(left+width+8,22) and look.bg_color == Color("182c26") and look.border_color == Color("3d584b") and look.corner_radius_top_left == 4 and tile.get_rect().end.x <= 924,tag+" : place du cadre %d" % rank)
		check((icon != null) == expected[rank][2] and (icon == null or (icon.texture == XP_16 and icon.position == Vector2(5,3) and icon.size == Vector2(16,16))),tag+" : pictogramme de l'XP sur le gain seulement")
		x = tile.get_rect().end.x+8
	# Une mise à jour sans changement garde les mêmes cadres.
	var first_tile: Node = tiles[0] if not tiles.is_empty() else null
	s._update_meta_summary()
	check(group.get_child_count() == expected.size() and (first_tile == null or group.get_child(0) == first_tile),tag+" : cadres gardés à la mise à jour")
	check(store == JSON.stringify([s.meta_profile.data,Report.build(s.model)]),tag+" : profil et rapport inchangés")
	# Même bilan relu hors campagne : les cadres se cachent et la note revient.
	s.mission_definition = {}
	s._update_meta_summary_text()
	check(not group.visible and note_label.visible,tag+" : cadres cachés quand la note revient")
	note("xp_hidden_again")
	s.free()

## Partie hors campagne : la note d'avant, sans cadres.
func verify_xp_standalone(side: int) -> void:
	var s = Main.new()
	root.add_child(s);s.set_process(false)
	s.meta_profile = Profile.new("")
	var m := Model.new()
	s.mission_definition = {} # parcours hors campagne actuelle, comme les tests du bilan
	s._choose_faction(side,m)
	s.map_view.set_process(false);s.map_view.frozen_ambient = true
	Sample.play(s.model,Sample.POSITIONS[0])
	s._show_run_summary()
	check(s.summary_open and not s.summary_xp_tags.visible and s.summary_meta_note.visible and not s.summary_meta_note.text.is_empty(),"Faction %d, partie hors campagne : note d'avant" % side)
	note("xp_standalone")
	s.free()
