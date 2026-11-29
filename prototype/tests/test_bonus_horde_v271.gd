extends SceneTree
## Versions Horde des bonus faibles (v0.271, O-014, choix du porteur du 28 novembre 2026 : « Revoir les bonus Horde » ; réglages de prototype à confirmer) :
## nouvelles valeurs pour la Horde, Alliance inchangée, anciennes valeurs pour le rejeu des rapports d'avant la v0.271.
const Model = preload("res://scripts/valley_model.gd")
const Replay = preload("res://tests/report_replay.gd")
const Main = preload("res://scripts/main.gd")
var checks: int = 0
var failures: int = 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void: call_deferred("run_checks")

func fresh(faction: int, v271: bool = true) -> Model:
	var m = Model.new(true,Model.Maps.for_id("valley_ford"))
	m.select_faction(faction);m.gold = 50000;m.rules_v271 = v271
	return m

func stats(faction: int, type: int, codes: Array, v271: bool = true, level: int = 1) -> Dictionary:
	var m = fresh(faction,v271)
	m.buy(3,type)
	for _i in range(level-1): m.upgrade(3,0 if m.defenders[3].level == 3 else -1)
	m.bonuses.assign(codes)
	return m.get_stats(3)

func ratio(faction: int, type: int, codes: Array, key: String, v271: bool = true, level: int = 1) -> float:
	return float(stats(faction,type,codes,v271,level)[key])/float(stats(faction,type,[],v271,level)[key])

func repairs(faction: int, codes: Array, v271: bool = true) -> int:
	var m = fresh(faction,v271)
	m.bonuses.assign(codes)
	m.fortress_hp = 10
	m._wave_cleared_bonuses()
	return m.fortress_hp-10

func run_checks() -> void:
	# R-04 Éclats meurtriers : Horde +30 % aux secondaires et +10 % aux impacts des haches et du sapeur ; mage de l'Alliance +20 % aux explosions seulement.
	for type in [3,4]:
		check(is_equal_approx(ratio(1,type,[3],"secondary_damage"),1.30) and is_equal_approx(ratio(1,type,[3],"damage"),1.10),"R-04 Horde : secondaires +30 %%, impacts +10 %% (type %d)" % type)
		check(is_equal_approx(ratio(1,type,[3],"secondary_damage",false),1.20) and is_equal_approx(ratio(1,type,[3],"damage",false),1.0),"R-04 avant la v0.271 : secondaires +20 %% (type %d)" % type)
	check(is_equal_approx(ratio(0,2,[3],"secondary_damage"),1.20) and is_equal_approx(ratio(0,2,[3],"damage"),1.0),"R-04 Alliance inchangé")
	# R-08 Vétérans : Horde +20 % dès le niveau 2 ; Alliance +12 % aux niveaux 3 et 4.
	check(is_equal_approx(ratio(1,3,[7],"damage",true,1),1.0) and is_equal_approx(ratio(1,3,[7],"damage",true,2),1.20) and is_equal_approx(ratio(1,3,[7],"damage",true,3),1.20),"R-08 Horde : +20 % dès le niveau 2")
	check(is_equal_approx(ratio(1,3,[7],"damage",false,2),1.0) and is_equal_approx(ratio(1,3,[7],"damage",false,3),1.12),"R-08 avant la v0.271 : +12 % au niveau 3")
	check(is_equal_approx(ratio(0,0,[7],"damage",true,2),1.0) and is_equal_approx(ratio(0,0,[7],"damage",true,3),1.12),"R-08 Alliance inchangé")
	# R-09, R-24, R-57 : PV regagnés à la fin d'une vague gagnée (Horde : +1, +2, +3), cumulés avec Réparations.
	check(repairs(1,[8]) == 1 and repairs(1,[Model.B_FORTRESS]) == 2 and repairs(1,[Model.B_BASTION]) == 3,"R-09, R-24, R-57 Horde : +1, +2 et +3 PV par vague gagnée")
	check(repairs(1,[8,Model.B_FORTRESS,Model.B_BASTION,Model.B_REPAIRS]) == 8,"Horde : les réparations se cumulent avec Réparations (+8)")
	check(repairs(0,[8,Model.B_FORTRESS,Model.B_BASTION]) == 0 and repairs(1,[8,Model.B_FORTRESS,Model.B_BASTION],false) == 0,"Alliance et rapports d'avant la v0.271 : aucune réparation")
	var capped = fresh(1);capped.bonuses.assign([Model.B_BASTION]);capped.fortress_hp = capped.max_hp-1;capped._wave_cleared_bonuses()
	check(capped.fortress_hp == capped.max_hp,"Réparations Horde : jamais au-delà du maximum")
	check(fresh(1).bonus_fortress_change(Model.B_FORTRESS).max == 8 and fresh(1).bonus_fortress_change(8).max == 4,"R-24 et R-09 : PV immédiats inchangés (+8 et +4)")
	check(is_equal_approx(ratio(1,3,[Model.B_FORTRESS],"damage"),0.95),"R-24 Horde : malus de −5 % gardé")
	# R-10 Ateliers efficaces : Horde −30 % aux améliorations, Alliance −10 %.
	for faction in [0,1]:
		for v271 in [true,false]:
			var m = fresh(faction,v271)
			m.buy(3,3 if faction == 1 else 0)
			var full: int = m.upgrade_cost(3)
			m.bonuses.assign([9])
			var factor: float = 0.7 if faction == 1 and v271 else 0.9
			check(m.upgrade_cost(3) == int(ceil(full*factor-0.000000001)),"R-10 faction %d (v0.271 : %s) : améliorations ×%.1f" % [faction,str(v271),factor])
	# R-15 Tir de barrage : Horde +1 cible et +0,2 de rayon ou de distance de rebond ; Alliance +1 cible.
	var axe: Dictionary = stats(1,3,[]);var barrage: Dictionary = stats(1,3,[Model.B_BARRAGE])
	check(int(barrage.secondary_cap) == int(axe.secondary_cap)+1 and is_equal_approx(barrage.radius-axe.radius,0.2),"R-15 Horde : +1 cible et +0,2 de distance de rebond")
	var old_barrage: Dictionary = stats(1,3,[Model.B_BARRAGE],false)
	check(int(old_barrage.secondary_cap) == int(axe.secondary_cap)+1 and is_equal_approx(old_barrage.radius,axe.radius),"R-15 avant la v0.271 : +1 cible seulement")
	var mage: Dictionary = stats(0,2,[]);var mage_barrage: Dictionary = stats(0,2,[Model.B_BARRAGE])
	check(int(mage_barrage.secondary_cap) == int(mage.secondary_cap)+1 and is_equal_approx(mage_barrage.radius,mage.radius),"R-15 Alliance inchangé")
	# R-16 Sortilèges durables : Horde +35 % aux malédictions et +8 % à tous les dégâts de tous les défenseurs.
	check(is_equal_approx(ratio(1,5,[Model.B_CURSE],"curse_damage"),1.43) and is_equal_approx(ratio(1,5,[Model.B_CURSE],"damage"),1.08) and is_equal_approx(ratio(1,3,[Model.B_CURSE],"damage"),1.08),"R-16 Horde : malédictions +35 %, +8 % à tous")
	check(is_equal_approx(ratio(1,5,[Model.B_CURSE],"curse_damage",false),1.35) and is_equal_approx(ratio(1,3,[Model.B_CURSE],"damage",false),1.0),"R-16 avant la v0.271 : malédictions +35 % seulement")
	check(is_equal_approx(ratio(0,0,[Model.B_CURSE],"damage"),1.0),"R-16 Alliance inchangé")
	# R-17 Vue dégagée : Horde +20 % à longue portée, +10 % aux autres ; Alliance +20 % à longue portée seulement.
	check(is_equal_approx(ratio(1,5,[Model.B_FAR],"damage"),1.20) and is_equal_approx(ratio(1,3,[Model.B_FAR],"damage"),1.10) and is_equal_approx(ratio(1,4,[Model.B_FAR],"damage"),1.10),"R-17 Horde : longue portée +20 %, autres +10 %")
	check(is_equal_approx(ratio(1,3,[Model.B_FAR],"damage",false),1.0),"R-17 avant la v0.271 : courte portée inchangée")
	check(is_equal_approx(ratio(0,1,[Model.B_FAR],"damage"),1.20) and is_equal_approx(ratio(0,0,[Model.B_FAR],"damage"),1.0),"R-17 Alliance inchangé")
	# R-25 Élite sacrifiée : Horde +30 % dès le niveau 2, −5 % au niveau 1 ; Alliance +30 % aux niveaux 3 et 4, −5 % aux niveaux 1 et 2.
	check(is_equal_approx(ratio(1,3,[Model.B_ELITE],"damage",true,1),0.95) and is_equal_approx(ratio(1,3,[Model.B_ELITE],"damage",true,2),1.30),"R-25 Horde : +30 % dès le niveau 2")
	check(is_equal_approx(ratio(1,3,[Model.B_ELITE],"damage",false,2),0.95) and is_equal_approx(ratio(0,0,[Model.B_ELITE],"damage",true,2),0.95) and is_equal_approx(ratio(0,0,[Model.B_ELITE],"damage",true,3),1.30),"R-25 Alliance et avant la v0.271 : +30 % au niveau 3")
	# R-30 Embuscade et R-31 Premier sang : gains selon la cible.
	for faction in [0,1]:
		var m = fresh(faction)
		var length: float = m.enemy_route_length({}) if m.routes.is_empty() else m.path_length
		var middle: float = m._victim_bonus("direct",{"type":1,"distance":0.42*length},[Model.B_AMBUSH])
		var entrance: float = m._victim_bonus("direct",{"type":1,"distance":0.2*length},[Model.B_AMBUSH])
		check(is_equal_approx(entrance,0.25) and is_equal_approx(middle,0.25 if faction == 1 else 0.0),"R-30 faction %d : +25 %% avant 35 %% de la route%s" % [faction," et jusqu'à 50 %" if faction == 1 else ""])
		var intact: Dictionary = {"type":1,"hp":40.0,"max_hp":40.0}
		var hurt: Dictionary = {"type":1,"hp":39.0,"max_hp":40.0}
		var direct: float = m._victim_bonus("direct",intact,[Model.B_FIRST])
		var secondary: float = m._victim_bonus("secondary",intact,[Model.B_FIRST])
		check(is_equal_approx(direct,0.40 if faction == 1 else 0.25) and is_equal_approx(secondary,0.40 if faction == 1 else 0.0) and is_equal_approx(m._victim_bonus("direct",hurt,[Model.B_FIRST]),0.0),"R-31 faction %d : %s contre un ennemi intact" % [faction,"+40 % à tous les dégâts" if faction == 1 else "+25 % au tir direct"])
	var old_ambush = fresh(1,false)
	var old_length: float = old_ambush.enemy_route_length({}) if old_ambush.routes.is_empty() else old_ambush.path_length
	check(is_equal_approx(old_ambush._victim_bonus("direct",{"type":1,"distance":0.42*old_length},[Model.B_AMBUSH]),0.0) and is_equal_approx(old_ambush._victim_bonus("secondary",{"type":1,"hp":40.0,"max_hp":40.0},[Model.B_FIRST]),0.0),"R-30 et R-31 avant la v0.271 : anciennes règles")
	# R-38 Écho des ricochets : Horde secondaires +50 % et +0,2 de rayon (contrôlé avec les autres rares dans `test_bonus_rarity.gd`).
	check(is_equal_approx(ratio(1,4,[Model.B_ECHO],"secondary_damage"),1.50) and is_equal_approx(ratio(1,4,[Model.B_ECHO],"secondary_damage",false),1.25),"R-38 Horde : secondaires +50 % (+25 % avant)")
	# R-53 Dernier souffle : Horde soin complet et +6 PV maximum ; Alliance 1 + 10 PV.
	for faction in [0,1]:
		for v271 in [true,false]:
			var stand = fresh(faction,v271)
			stand.bonuses.assign([Model.B_LASTSTAND])
			stand.fortress_hp = 1;stand.rng.seed = 5;stand.start()
			var maximum: int = stand.max_hp
			var seen: int = -1
			for _step in range(4000):
				stand.advance(0.05)
				if stand.last_stand_used:
					seen = stand.fortress_hp
					break
			var horde: bool = faction == 1 and v271
			check(stand.last_stand_used and stand.max_hp == maximum+(6 if horde else 0) and seen <= stand.max_hp and seen >= (stand.max_hp-2 if horde else 1) and (horde or seen <= 11),"R-53 faction %d (v0.271 : %s) : %d/%d PV après le sursaut" % [faction,str(v271),seen,stand.max_hp])
	# Offres utiles : Sortilèges durables et Vue dégagée servent à toute armée de la Horde.
	var axes = fresh(1);axes.buy(3,3)
	var old_axes = fresh(1,false);old_axes.buy(3,3)
	var archers = fresh(0);archers.buy(3,0)
	check(axes.bonus_useful(Model.B_FAR) and axes.bonus_useful(Model.B_CURSE) and not old_axes.bonus_useful(Model.B_FAR) and not old_axes.bonus_useful(Model.B_CURSE),"Offres utiles Horde : R-16 et R-17 servent aux haches seules")
	check(not archers.bonus_useful(Model.B_FAR) and not archers.bonus_useful(Model.B_CURSE),"Offres utiles Alliance inchangées")
	check(not Replay.rules_v271_for("0.270") and Replay.rules_v271_for("0.271") and Replay.rules_v271_for("0.300"),"Versions Horde à partir de la v0.271 seulement")
	await verify_cards()
	print("BONUS_HORDE_V271_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)

## Cartes de la Horde (v0.271) : chaque texte court tient dans son cadre et la règle complète de la fiche est celle de la Horde.
func verify_cards() -> void:
	var scene = Main.new(); root.add_child(scene); scene.set_process(false); scene._choose_faction(1)
	scene.model.gold = 10000
	for slot in range(6): scene.model.buy(slot,3+slot%3)
	scene.model.phase = "bonus"; scene.model.wave = 3
	for code in [3,7,8,9,14,15,16,23,24,29,30,37,52,56]:
		scene.model.bonus_offer.assign([code]); scene._update_interface(); await process_frame
		var fits: bool = true
		for pair in [[scene.bonus_names[0],56],[scene.bonus_effects[0],78],[scene.bonus_scopes[0],60],[scene.bonus_notes[0],72]]:
			fits = fits and pair[0].get_line_count()*pair[0].get_line_height() <= pair[1]
		check(fits,"Carte Horde lisible sans débordement : bonus %d (%s)" % [code,scene.bonus_names[0].text])
		check(scene.Model.Campaign.bonus_description(code,1) != scene.Model.Campaign.bonus_description(code,0) and scene._bonus_card_content(code).effect != "","Texte de la Horde distinct : bonus %d" % code)
	scene.model.rules_v271 = false
	check(scene._bonus_card_content(37).effect.contains("+25 %"),"Avant la v0.271 : la carte garde l'ancien texte")
	scene.queue_free()
