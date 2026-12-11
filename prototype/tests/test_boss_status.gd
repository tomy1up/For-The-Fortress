extends SceneTree
const Main = preload("res://scripts/main.gd")
const MissionMarks = preload("res://scripts/mission_marks.gd")
const Model = preload("res://scripts/valley_model.gd")
const Catalogue = preload("res://scripts/campaign_catalogue.gd")
# Les nettoyages de nouvelle partie sont testés après une défaite simulée ; les verrous de parcours sont couverts séparément.
var checks: int = 0
var failures: int = 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void: call_deferred("run_checks")
func run_checks() -> void:
	for faction in range(2):
		var scene = Main.new(); root.add_child(scene); scene.set_process(false)
		check(not scene.boss_panel.visible,"Aucune jauge avant le choix de faction")
		scene._choose_faction(faction)
		var m = scene.model
		m.phase = "combat"
		for type in range(7):
			m.enemies.assign([Model.make_enemy(type,type,0)])
			scene._update_interface()
			check(not scene.boss_panel.visible,"Aucun ennemi ordinaire annoncé comme boss")
		var boss: Dictionary = Model.make_enemy(17,7,0)
		boss.hp = 123.125; boss.distance = 12
		m.enemies.assign([boss]); scene.inspection_pointer = Vector2(30,60)
		var before: String = JSON.stringify([m.enemies,m.gold,m.fortress_hp,m.action_history,str(m.rng.state),m.elapsed])
		scene._update_interface()
		check(scene.boss_panel.visible and not scene.enemy_inspector.visible,"Jauge visible sans survol de l’ennemi")
		check(scene.boss_name.text == "BOSS · " + Model.Enemies.for_profile(7,m.faction).name and scene.boss_health.text == "123 / 600 PV","Nom et PV vivants lus dans le modèle, arrondis au plus proche (v0.303, PV entiers ; cœur devant depuis la v0.321)")
		check(scene.boss_bar.value == 123.125 and scene.boss_bar.max_value == 600 and scene.boss_bar.step == 0,"Jauge conservant la précision de la simulation")
		check(scene.boss_threat.text == "Forteresse −20 PV si le boss passe" and scene.boss_marks.defeat.visible,"Conséquence fatale explicite contre 20 PV (badge « Défaite » depuis la v0.321)")
		check(JSON.stringify([m.enemies,m.gold,m.fortress_hp,m.action_history,str(m.rng.state),m.elapsed]) == before,"Affichage sans mutation, délai, attaque ou tirage")
		m.fortress_hp = 24; scene._update_interface()
		check(scene.boss_threat.text == "Forteresse −20 PV si le boss passe" and not scene.boss_marks.defeat.visible,"Pas de fausse défaite annoncée contre 24 PV")
		boss.hp = 0.001; scene._update_interface()
		check(scene.boss_health.text == "1 / 600 PV" and scene.boss_bar.value == 0.001,"Pas d’affichage zéro pour un boss vivant")
		boss.hp = 0; scene._update_interface()
		check(not scene.boss_panel.visible,"Mort : jauge retirée immédiatement")
		boss.hp = 600; m.enemies.assign([boss]); scene._update_interface()
		scene._show_bonuses()
		check(not scene.boss_panel.visible,"Jauge masquée pendant le récapitulatif")
		scene._close_bonuses()
		check(scene.boss_panel.visible,"Jauge restaurée à la fermeture du récapitulatif")
		m.enemies.clear(); scene._update_interface()
		check(not scene.boss_panel.visible,"Arrivée ou disparition : aucune jauge périmée")
		for phase in ["finished","bonus","victory","defeat"]:
			m.phase = phase; m.enemies.assign([boss]); scene._update_interface()
			check(not scene.boss_panel.visible,"Hors combat : jauge masquée même en état de contrôle injecté")
		m.phase = "defeat"; scene._reset()
		check(not scene.boss_panel.visible and m.enemies.is_empty(),"Nouvel essai efface le boss affiché")
		check(scene.boss_panel.get_rect().end.x < scene.forecast_panel.position.x and scene.boss_panel.get_rect().end.y <= 154,"Jauge séparée de la fiche ennemie et des ennemis à l’entrée")
		check(scene.boss_bar.mouse_filter == Control.MOUSE_FILTER_IGNORE and scene.boss_panel.mouse_filter == Control.MOUSE_FILTER_IGNORE,"Lecture sans capturer les commandes de la carte")
		var font: Font = scene.boss_name.get_theme_font("font")
		var width := func(text: String, size: int) -> float: return font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		check(width.call("BOSS · "+Model.Enemies.for_profile(7,faction).name,18) <= scene.boss_health.position.x-scene.boss_name.position.x,"Nom du boss séparé de ses PV")
		check(width.call("9999 / 9999 PV",MissionMarks.boss_value_size(font,"9999 / 9999 PV")) <= MissionMarks.BOSS_VALUE_MAX and scene.boss_health.position.x+scene.boss_health.size.x <= scene.boss_panel.size.x,"PV du boss dans le panneau")
		check(scene.boss_bar.position.x+scene.boss_bar.size.x <= scene.boss_panel.size.x and width.call("Forteresse −999 PV si le boss passe",13) <= scene.boss_threat.size.x and scene.boss_threat.get_rect().end.x < scene.boss_marks.defeat.position.x,"Jauge, menace et badge dans le panneau")
		# v0.273 : la ligne d'affixe reste entière pendant la vague du boss, sur les 200 missions et pour tous les rappels de l'Héroïque.
		var room: float = scene.boss_panel.position.x-scene.affix_label.position.x-8
		var seen: Dictionary = {}
		for number in range(1,Catalogue.TOTAL_MISSIONS+1):
			for difficulty in [Catalogue.NORMAL,Catalogue.HEROIC]:
				var affix: Dictionary = Catalogue.definition(number).get("combat_affix",{})
				var recalled: Dictionary = Catalogue.recalled_affix(number,difficulty)
				var key: String = "%s/%s" % [m.describe_affix(affix),recalled.get("id","")]
				if seen.has(key): continue
				seen[key] = true
				m.combat_affix = affix.duplicate(true);m.recalled_affix = recalled
				m.bonuses.assign([Model.H_SEAL] if not recalled.is_empty() else [])
				scene._update_interface()
				if scene.affix_cards != null: check(scene.affix_cards.get_children().all(func(card: Control) -> bool: return card.get_global_rect().end.x <= scene.boss_panel.position.x-8),"Cadres d'affixe cachés par le panneau du boss, mission %d : %s" % [number,scene.affix_label.text]) # v0.312
				else: check(width.call(scene.affix_label.text,13) <= room,"Ligne d'affixe cachée par le panneau du boss, mission %d : %s" % [number,scene.affix_label.text])
		check(seen.size() > 11,"Affixes et rappels parcourus : %d" % seen.size())
		scene.free()
	print("BOSS_STATUS_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)
