extends RefCounted
## Structure cible du parcours. Seul le contenu marqué disponible est jouable.
const TOTAL_MISSIONS: int = 200
const CHAPTER_SIZE: int = 10
const CHAPTER_COUNT: int = TOTAL_MISSIONS/CHAPTER_SIZE
const INFINITE_REQUIREMENT: int = 100

## Difficultés de campagne (CAMP-020 ; cadrage du 25 novembre 2026, `design/Cadrage_Heroique_Mythique_2026-11-25.md`). Chaque difficulté a ses propres
## identifiants de mission, donc ses propres réussites et récompenses dans le profil ; les identifiants « campaign.NNN » restent ceux du Normal.
const NORMAL := 0
const HEROIC := 1
const MYTHIC := 2
const DIFFICULTY_NAMES: Array[String] = ["Normal","Héroïque","Mythique"]
const DIFFICULTY_PREFIXES: Array[String] = ["campaign","heroic","mythic"]
## Héroïque, lot 1 (v0.257) : PV ennemis du Normal × 1,3 (réglage provisoire, recalibré au lot 5) ; PO de première victoire majorées de moitié, sans XP
## (proposition de Claude Code à confirmer par le porteur). Le Mythique (course par chapitre) n'est pas encore jouable.
const HEROIC_HP_PERCENT := 130 # PV héroïques uniformes de la v0.257 à la v0.261 (× 1,3), remplacés en v0.262 par `HEROIC_HP_COEFFICIENTS`.
## Calibrage de l'Héroïque (v0.262, lot 5 du cadrage ; cible validée par le porteur le 27 novembre 2026) : coefficient (en %) des PV du Normal de la faction,
## mission par mission (Alliance, Horde), tel que la meilleure des 30 compositions d'un joueur avisé (bonus choisis d'après leur note, relance) finisse entre
## 40 et 70 % de ses PV de forteresse, en moyenne sur les tirages 7, 8 et 9, avec champions, rappels et bonus héroïques. Réglages de prototype à confirmer.
## Mesure : `design/essais/equilibre_bonus/v262/`. Missions 101 à 200 recalibrées en v0.264 (décision du porteur du 28 novembre 2026), avec le renfort des bonus
## (choix héroïques aux vagues 2, 4 et 8), sur la moyenne des tirages 4 à 9, sans descendre sous le plancher : `design/essais/equilibre_bonus/v264/`.
## Missions 1 à 100 affinées de même en v0.266 (demande du porteur du 28 novembre 2026) : `design/essais/equilibre_bonus/v266/`.
const HEROIC_HP_COEFFICIENTS := [
	[199,189,190,184,183,158,167,165,172,149,155,145,156,150,164,156,154,162,166,154,145,150,150,159,159,144,147,142,146,145,145,139,133,142,142,133,144,133,128,137,139,125,142,145,133,130,147,133,137,124,131,134,136,121,132,134,129,113,137,127,137,114,130,120,135,124,135,118,135,113,116,116,122,114,114,129,122,135,111,107,126,115,129,115,116,106,118,121,116,108,115,115,120,105,120,123,123,116,119,117,105,119,105,105,105,105,114,105,105,125,107,111,105,105,120,105,108,117,128,110,107,107,105,105,117,117,113,118,105,105,114,105,111,105,105,105,112,110,105,105,105,116,106,105,112,116,127,105,114,105,105,119,118,122,114,115,114,114,113,117,105,109,107,109,105,113,120,105,105,114,105,105,110,115,110,124,106,110,105,105,105,116,105,108,113,110,118,113,105,115,105,108,105,115,117,118,114,124,113,109],
	[224,217,224,196,190,210,188,186,192,186,179,176,186,194,184,178,175,190,182,187,168,163,170,166,173,164,160,161,170,157,153,162,152,155,147,150,153,144,145,155,151,135,154,145,152,127,145,147,143,145,143,134,152,138,160,138,151,130,157,154,142,121,134,127,139,145,139,121,139,125,114,123,120,112,115,120,131,119,119,116,116,108,127,119,117,108,125,122,115,114,122,108,109,105,112,130,130,105,106,106,105,111,118,105,110,105,129,105,105,128,112,116,111,120,124,116,122,120,132,116,113,114,117,105,116,132,120,121,105,110,105,105,105,105,105,105,110,109,108,105,105,113,118,108,110,118,121,105,117,105,105,113,122,112,113,112,109,113,120,121,105,109,105,105,118,111,119,114,107,110,107,105,109,122,109,126,105,107,105,114,107,110,105,106,115,113,115,116,105,105,109,107,105,114,139,108,109,125,109,105]
]

## Plancher (v0.263, décision du porteur du 28 novembre 2026) : l'Héroïque a toujours plus de PV que le Normal, et le Mythique en aura plus que l'Héroïque ;
## ce sont les bonus qui portent le joueur. Coefficient au moins égal à `HEROIC_MIN_COEFFICIENT` (PV du Normal + 5 %, choisi par le porteur, à confirmer en jeu).
## Coefficients calibrés dans `HEROIC_HP_COEFFICIENTS` (v0.262 ; missions 101 à 200 recalibrées en v0.264, 1 à 100 affinées en v0.266) ; 0 réglage sur 400 sous le plancher (149 en v0.263, 1 en v0.264).
## v0.273 (décision du porteur, 29 novembre 2026 : « Horde Héroïque seule ») : 35 missions de la Horde baissées sur 30 tirages au lieu de trois, aucune hausse, Alliance inchangée. Fiche `design/Recalage_Horde_Heroique_v0273.md`.
## v0.344 : après le renfort de l'arbre du chaman, Horde 27, 34, 37, 92 et 191 relevées ; 56, 95 et 142 baissées, car elles reçoivent aussi les sprinters du Normal ;
## coefficients des missions dont le Normal monte recalculés pour garder les mêmes PV héroïques (sauf 109 et 161, au plancher).
## v0.352 (décision du porteur, 27 décembre 2026 : « Fureur et chaman ») : 83 coefficients de la Horde changés, sur 30 tirages. Les uns gardent les mêmes PV héroïques quand le Normal monte ;
## les autres ramènent vers 70 % les missions que les talents renforcés rendaient trop faciles, tant qu'un deuxième arbre reste jouable (21 restent au-dessus). Fiche `design/Arbres_Horde_fin_campagne_v0347.md`.
const HEROIC_MIN_COEFFICIENT := 105

static func heroic_hp_coefficient(number: int, faction: int) -> int:
	if faction not in [0,1] or number < 1 or number > TOTAL_MISSIONS: return 100
	return maxi(int(HEROIC_HP_COEFFICIENTS[faction][number-1]),HEROIC_MIN_COEFFICIENT)
const HEROIC_PO_PERCENT := 150
const PLAYABLE_DIFFICULTIES: Array[int] = [NORMAL,HEROIC]

static func id_for(number: int, difficulty: int = NORMAL) -> String:
	if number < 1 or number > TOTAL_MISSIONS or difficulty < NORMAL or difficulty > MYTHIC: return ""
	return "%s.%03d" % [DIFFICULTY_PREFIXES[difficulty],number]

static func difficulty_for(id: Variant) -> int:
	if not id is String: return -1
	for difficulty in range(DIFFICULTY_PREFIXES.size()):
		var prefix: String = DIFFICULTY_PREFIXES[difficulty]+"."
		if id.begins_with(prefix):
			var suffix: String = id.trim_prefix(prefix)
			if suffix.is_valid_int() and id_for(int(suffix),difficulty) == id: return difficulty
	return -1

static func number_for(id: Variant) -> int:
	var difficulty: int = difficulty_for(id)
	return int(str(id).trim_prefix(DIFFICULTY_PREFIXES[difficulty]+".")) if difficulty >= 0 else 0

## Une difficulté est ouverte pour une faction quand les 100 premières missions de la précédente sont réussies (CAMP-020). `statuses[d]` : état de la difficulté d.
static func difficulty_open(difficulty: int, statuses: Array) -> bool:
	if difficulty == NORMAL: return true
	if difficulty < NORMAL or difficulty > MYTHIC or statuses.size() < difficulty: return false
	var previous: Dictionary = statuses[difficulty-1]
	return not previous.is_empty() and int(previous.get("first_hundred",0)) >= INFINITE_REQUIREMENT

static func difficulty_playable(difficulty: int) -> bool:
	return difficulty in PLAYABLE_DIFFICULTIES

## PO de première victoire d'une mission dans une difficulté ; l'XP n'existe qu'en Normal.
static func reward_po_for(number: int, difficulty: int = NORMAL) -> int:
	var po: int = int(definition(number).get("po",0))
	return int(round(po*HEROIC_PO_PERCENT/100.0)) if difficulty == HEROIC else po

static func reward_xp_for(number: int, difficulty: int = NORMAL) -> int:
	return int(definition(number).get("xp",0)) if difficulty == NORMAL else 0

static func definition(number: int) -> Dictionary:
	if number < 1 or number > TOTAL_MISSIONS: return {}
	var chapter: int = (number-1)/CHAPTER_SIZE+1
	var result: Dictionary = {"id":id_for(number),"number":number,"chapter":chapter,"theme_pair":(chapter-1)/2+1,"introduces_rule":chapter%2 == 0,"title":"Mission %d" % number,"available":false}
	if number <= 20:
		var maps: Array[String] = ["valley_ford","ford_woods","ford_heights","ford_turns","ford_glade","ford_pass","ford_switchbacks","ford_trail","ford_approach","ford_ramparts"]
		var titles: Array[String] = ["La Vallée du Gué","Le Bois du Gué","Les Hauts du Gué","Les Détours du Gué","La Clairière du Gué","Le Défilé du Gué","Les Lacets du Gué","Le Sentier du Gué","Les Abords du Gué","Les Remparts du Gué"]
		result.merge({"title":titles[(number-1)%10],"available":true,"map_id":maps[(number-1)%10],"hp_percent":99+number,"po":60,"xp":100,"waves":10},true)
		if number > 10: result.wave_set_id = "ford_banks"
	elif number <= 40:
		var maps: Array[String] = ["slate_pass","slate_ridges","slate_scree","slate_ravine","slate_gates","slate_crossing","slate_laces","slate_cirque","slate_high_passages","slate_bastion"]
		var titles: Array[String] = ["Le Col des Ardoises","Les Crêtes des Ardoises","Les Éboulis des Ardoises","Le Ravin des Ardoises","Les Portes des Ardoises","Les Trois Passages des Ardoises","Les Lacets des Ardoises","Le Cirque des Ardoises","Les Hauts Passages des Ardoises","Le Bastion des Ardoises"]
		result.merge({"title":titles[(number-21)%10],"available":true,"map_id":maps[(number-21)%10],"hp_percent":99+number,"po":60,"xp":100,"waves":10},true)
		if number > 30: result.combat_affix = {"id":"headwinds","cadence_percent":90}
		if number == 40: result.merge({"map_id":"slate_bastion_winds","title":"Le Bastion Sous le Vent"},true) # Finale du chapitre 4 : carte propre (v0.178).
	elif number <= 50:
		var maps: Array[String] = ["marsh_threshold","marsh_basins","marsh_court","marsh_channels","marsh_cloister","marsh_causeway","marsh_fords","marsh_islets","marsh_nave","marsh_sanctuary"]
		var titles: Array[String] = ["Le Seuil des Marais","Les Bassins Engloutis","La Cour des Noyés","Les Chenaux Oubliés","Le Cloître Submergé","La Chaussée des Roseaux","Les Trois Gués Noyés","Les Îlots du Chœur","La Nef Effondrée","Le Sanctuaire Englouti"]
		result.merge({"title":titles[number-41],"available":true,"map_id":maps[number-41],"hp_percent":99+number,"po":60,"xp":100,"waves":10},true)
	elif number <= 60:
		var maps: Array[String] = ["marsh_stagnant","marsh_banks","marsh_currents","marsh_abyss","marsh_delta","marsh_overflow","marsh_pillars","marsh_crossroads","marsh_cathedral","marsh_heart"]
		var titles: Array[String] = ["Les Eaux Mortes","Les Berges Noyées","Les Gués du Double Courant","La Mare Sans Fond","Le Delta des Noyés","La Crue","Les Piliers Engloutis","Le Carrefour des Eaux","La Cathédrale Noyée","Le Cœur du Marais"]
		result.merge({"title":titles[number-51],"available":true,"map_id":maps[number-51],"hp_percent":99+number,"po":60,"xp":100,"waves":10,"wave_set_id":"marsh_drowned"},true)
	elif number <= 70:
		var maps: Array[String] = ["volcano_threshold","volcano_flows","volcano_caldera","volcano_vents","volcano_forges","volcano_bridge","volcano_organs","volcano_twin","volcano_road","volcano_core"]
		var titles: Array[String] = ["Le Seuil des Cendres","Les Coulées Figées","La Caldeira","Les Fumerolles","Les Forges Noires","Le Pont d'Obsidienne","Les Orgues de Basalte","Le Cratère Jumeau","La Route des Cendres","Le Cœur du Volcan"]
		result.merge({"title":titles[number-61],"available":true,"map_id":maps[number-61],"hp_percent":99+number,"po":60,"xp":100,"waves":10},true)
	elif number <= 80:
		# Chapitre 8 : nouveauté du biome volcanique, l'affixe Éruptions (décision du porteur, 10 novembre 2026). Valeurs d'essai.
		var maps: Array[String] = ["ash_crater","ash_chimneys","ash_cone","ash_rift","ash_geysers","ash_flow","ash_embers","ash_dome","ash_gorge","ash_heart"]
		var titles: Array[String] = ["Le Cratère Fumant","Les Cheminées","Le Cône Ardent","La Faille Rougeoyante","Les Geysers de Cendres","La Coulée Noire","Les Braises Dormantes","Le Dôme d'Obsidienne","La Gorge de Feu","Le Cœur en Éruption"]
		result.merge({"title":titles[number-71],"available":true,"map_id":maps[number-71],"hp_percent":99+number,"po":60,"xp":100,"waves":10,"combat_affix":{"id":"eruptions","interval":12,"warning":3,"duration":4}},true)
	elif number <= 90:
		# Chapitre 9 : citadelle de la faction adverse (décision du porteur, 11 novembre 2026), sans règle propre. Noms et tracés d'essai.
		var maps: Array[String] = ["citadel_glacis","citadel_drawbridge","citadel_barbican","citadel_ramparts","citadel_court","citadel_towers","citadel_gates","citadel_wall","citadel_dungeons","citadel_keep"]
		var titles: Array[String] = ["Les Glacis","Le Pont-levis","La Barbacane","Les Remparts","La Cour d'Armes","Les Deux Tours","Les Portes Jumelles","Le Chemin de Ronde","Les Oubliettes","Le Donjon"]
		result.merge({"title":titles[number-81],"available":true,"map_id":maps[number-81],"hp_percent":99+number,"po":60,"xp":100,"waves":10},true)
	elif number <= 100:
		# Chapitre 10 : nouveauté du biome de la citadelle, la Garnison (décision du porteur, 11 novembre 2026). Valeurs d'essai.
		var maps: Array[String] = ["garrison_breach","garrison_siege","garrison_machicolations","garrison_hall","garrison_barracks","garrison_watchtower","garrison_armoury","garrison_stairs","garrison_throne","garrison_heart"]
		var titles: Array[String] = ["La Brèche","Le Siège","Les Mâchicoulis","La Grande Salle","Les Casernes","La Tour de Guet","L'Armurerie","Les Escaliers","La Salle du Trône","Le Cœur de la Citadelle"]
		result.merge({"title":titles[number-91],"available":true,"map_id":maps[number-91],"hp_percent":99+number,"po":60,"xp":100,"waves":10,"wave_set_id":"citadel_garrison"},true)
	elif number <= 110:
		# Chapitre 11 : désert et ruines, premier chapitre du sixième biome, sans règle propre (décision du porteur, 11 novembre 2026).
		# Au-delà de la mission 100, plus d'XP (CAMP-011) ; PO de 60 + 5 par chapitre au-delà du dixième (valeurs d'essai).
		var maps: Array[String] = ["dune_first","dune_oasis","dune_canyon","dune_columns","dune_caravans","dune_temple","dune_well","dune_obelisks","dune_sea","dune_necropolis"]
		var titles: Array[String] = ["Les Premières Dunes","L'Oasis Asséchée","Le Canyon Rouge","Les Colonnes Brisées","La Route des Caravanes","Le Temple Ensablé","Le Puits Perdu","Les Obélisques","La Mer de Sable","La Nécropole Ancienne"]
		result.merge({"title":titles[number-101],"available":true,"map_id":maps[number-101],"hp_percent":99+number,"po":reward_po(chapter),"xp":0,"waves":10},true)
	elif number <= 120:
		# Chapitre 12 : nouveauté du biome du désert, la tempête de sable (décision du porteur, 11 novembre 2026). Valeurs d'essai.
		var maps: Array[String] = ["dune_mirage","dune_scorpion","dune_ruins","dune_arches","dune_cistern","dune_sphinx","dune_wind","dune_sarcophagus","dune_crater","dune_pyramid"]
		var titles: Array[String] = ["Le Mirage","La Vallée des Scorpions","Les Ruines Englouties","Les Arches de Grès","La Citerne Perdue","Le Sphinx Brisé","Le Col des Vents de Sable","La Salle du Sarcophage","Le Cratère de Verre","La Pyramide Ensablée"]
		result.merge({"title":titles[number-111],"available":true,"map_id":maps[number-111],"hp_percent":99+number,"po":reward_po(chapter),"xp":0,"waves":10,"combat_affix":{"id":"sandstorm","interval":12,"warning":3,"duration":4,"range_percent":25}},true)
	elif number <= 130:
		# Chapitre 13 : souterrains et mines, premier chapitre du septième biome, sans règle propre (recommandation de Claude Code, biome à confirmer par le porteur).
		var maps: Array[String] = ["mine_entrance","mine_shaft","mine_gallery","mine_crystals","mine_cart","mine_forge","mine_lake","mine_vault","mine_collapse","mine_heart"]
		var titles: Array[String] = ["L'Entrée de la Mine","Le Puits Principal","La Galerie des Échos","La Grotte aux Cristaux","Les Rails Abandonnés","La Forge Souterraine","Le Lac Noir","La Chambre Forte","L'Éboulis","Le Cœur de la Montagne"]
		result.merge({"title":titles[number-121],"available":true,"map_id":maps[number-121],"hp_percent":99+number,"po":reward_po(chapter),"xp":0,"waves":10},true)
	elif number <= 140:
		# Chapitre 14 : nouveauté du biome des souterrains, l'éboulement (décision du porteur, 12 novembre 2026). Valeurs d'essai.
		var maps: Array[String] = ["mine_pillars","mine_vein","mine_tunnel","mine_arch","mine_twins","mine_abyss","mine_sluice","mine_crossing","mine_crypt","mine_core"]
		var titles: Array[String] = ["Les Piliers Fissurés","La Veine Oubliée","Le Tunnel Éventré","La Voûte Instable","Les Galeries Jumelles","Le Gouffre Noir","L'Écluse Souterraine","Le Carrefour des Éboulis","La Crypte des Mineurs","Le Cœur Effondré"]
		result.merge({"title":titles[number-131],"available":true,"map_id":maps[number-131],"hp_percent":99+number,"po":reward_po(chapter),"xp":0,"waves":10,"combat_affix":{"id":"rockfall","interval":12,"warning":3,"duration":5}},true)
	elif number <= 150:
		# Chapitre 15 : huitième biome, îles flottantes et cité céleste, sans règle propre (recommandation de Claude Code sur délégation du porteur, 12 novembre 2026 ; biome à confirmer).
		var maps: Array[String] = ["sky_pontoon","sky_mistbridge","sky_cloudgate","sky_spires","sky_gardens","sky_belvedere","sky_updrafts","sky_dome","sky_fallen","sky_summit"]
		var titles: Array[String] = ["Le Ponton des Nuées","Le Pont de Brume","La Porte des Nuages","Les Flèches d'Azur","Les Jardins Suspendus","Le Belvédère","Les Courants Ascendants","Le Dôme Céleste","L'Île Effondrée","La Citadelle des Cimes"]
		result.merge({"title":titles[number-141],"available":true,"map_id":maps[number-141],"hp_percent":hp_percent_for(number),"po":reward_po(chapter),"xp":0,"waves":10},true)
	elif number <= 160:
		# Chapitre 16 : nouveauté du biome des îles flottantes, l'aigle des cimes (décision du porteur, 12 novembre 2026). Valeurs d'essai.
		var maps: Array[String] = ["sky_aerie","sky_nest","sky_twinpeaks","sky_triplenest","sky_ledge","sky_col","sky_raptors","sky_roost","sky_azurefall","sky_throne"]
		var titles: Array[String] = ["L'Aire des Aigles","Le Nid de Brume","Les Pitons Jumeaux","Les Trois Aires","La Corniche Ventée","Le Col du Ciel","Les Rapaces","Le Perchoir","La Chute d'Azur","Le Trône des Nuées"]
		result.merge({"title":titles[number-151],"available":true,"map_id":maps[number-151],"hp_percent":hp_percent_for(number),"po":reward_po(chapter),"xp":0,"waves":10,"wave_set_id":"sky_eagles"},true)
	elif number <= 170:
		# Chapitre 17 : neuvième biome, côtes et récifs, sans règle propre (choix du porteur, 12 novembre 2026).
		var maps: Array[String] = ["coast_jetty","coast_lighthouse","coast_reefs","coast_wrecks","coast_quay","coast_cliff","coast_coves","coast_harbor","coast_skerry","coast_cape"]
		var titles: Array[String] = ["La Jetée Abandonnée","Le Phare Éteint","Les Récifs Blancs","La Baie des Épaves","Le Quai des Brumes","La Falaise du Guet","Les Criques Jumelles","Le Port Englouti","L'Écueil Noir","La Forteresse du Cap"]
		result.merge({"title":titles[number-161],"available":true,"map_id":maps[number-161],"hp_percent":hp_percent_for(number),"po":reward_po(chapter),"xp":0,"waves":10},true)
	elif number <= 180:
		# Chapitre 18 : nouveauté du biome des côtes, l'affixe Brume marine (décision du porteur, 12 novembre 2026). Valeurs d'essai.
		var maps: Array[String] = ["coast_beacon","coast_causeway","coast_chalk","coast_graveyard","coast_shoal","coast_phantom","coast_twinrocks","coast_arsenal","coast_storm","coast_citadel"]
		var titles: Array[String] = ["Le Phare des Brumes","La Digue Noyée","Les Falaises Blanches","Le Cimetière des Navires","Le Banc de Sable","La Baie Fantôme","Les Écueils Jumeaux","L'Arsenal Englouti","Le Cap des Tempêtes","La Citadelle des Embruns"]
		result.merge({"title":titles[number-171],"available":true,"map_id":maps[number-171],"hp_percent":hp_percent_for(number),"po":reward_po(chapter),"xp":0,"waves":10,"combat_affix":{"id":"seamist","interval":12,"warning":3,"duration":4,"gold_percent":30}},true)
	elif number <= 190:
		# Chapitre 19 : dixième biome, nécropole et terres maudites, sans règle propre (choix du porteur, 13 novembre 2026).
		var maps: Array[String] = ["necro_gate","necro_road","necro_graveyard","necro_crypts","necro_fen","necro_hill","necro_mausoleums","necro_ossuary","necro_stelae","necro_royal"]
		var titles: Array[String] = ["Le Portail des Ossements","La Route des Tombes","Le Cimetière Oublié","Les Cryptes Basses","Le Marais des Défunts","La Colline des Pendus","Les Mausolées Jumeaux","L'Ossuaire","Le Champ des Stèles","La Nécropole Royale"]
		result.merge({"title":titles[number-181],"available":true,"map_id":maps[number-181],"hp_percent":hp_percent_for(number),"po":reward_po(chapter),"xp":0,"waves":10},true)
	elif number <= 200:
		# Chapitre 20 : nouveauté du biome de la nécropole, le revenant (décision du porteur, 13 novembre 2026). Valeurs d'essai.
		var maps: Array[String] = ["necro_tombgate","necro_wake","necro_catacombs","necro_bonefield","necro_mire","necro_gallows","necro_twintombs","necro_charnel","necro_obelisks","necro_throne"]
		var titles: Array[String] = ["La Porte des Tombeaux","La Veillée Funèbre","Les Catacombes","Le Champ d'Ossements","Le Bourbier des Âmes","Le Gibet Oublié","Les Tombes Jumelles","Le Charnier","Les Obélisques Noirs","Le Trône du Roi Mort"]
		result.merge({"title":titles[number-191],"available":true,"map_id":maps[number-191],"hp_percent":hp_percent_for(number),"po":reward_po(chapter),"xp":0,"waves":10,"wave_set_id":"necro_revenants"},true)
	if BIOME_FIRST_CHAPTER_AFFIXES.has(chapter): result.combat_affix = BIOME_FIRST_CHAPTER_AFFIXES[chapter].duplicate(true)
	if NEW_BIOME_AFFIXES.has(chapter) and number > 1: result.combat_affix = NEW_BIOME_AFFIXES[chapter].duplicate(true) # La mission 1 reste sans affixe pour apprendre le jeu.
	if BIOME_ATTACKER_SETS.has(chapter): result.wave_set_id = BIOME_ATTACKER_SETS[chapter]
	return result

## Un affixe par biome, actif sur ses deux chapitres (décision du porteur, 23 novembre 2026, `design/Biomes_cumul_2026-10-31.md`) : les cinq affixes existants
## s'appliquent aussi au premier chapitre de leur biome, avec les mêmes valeurs (réglages de prototype à confirmer). Les cinq autres biomes recevront le leur à l'étape suivante.
## Nouvel attaquant du chapitre pair (décision du porteur, 23 novembre 2026) : ces cinq biomes n'en avaient pas encore. Valeurs d'essai.
const BIOME_ATTACKER_SETS := {4:"slate_ibex",8:"ash_golems",12:"dune_scorpions",14:"mine_moles",18:"coast_crabs"}
const BIOME_FIRST_CHAPTER_AFFIXES := {
	3:{"id":"headwinds","cadence_percent":90},
	7:{"id":"eruptions","interval":12,"warning":3,"duration":4},
	11:{"id":"sandstorm","interval":12,"warning":3,"duration":4,"range_percent":25},
	13:{"id":"rockfall","interval":12,"warning":3,"duration":5},
	17:{"id":"seamist","interval":12,"warning":3,"duration":4,"gold_percent":30}}

## Les cinq affixes créés en v0.245 pour les biomes qui n'en avaient pas (décision du porteur, 23 novembre 2026 ; valeurs : réglages de prototype à confirmer).
## Rythme revu en v0.245 après mesure de 3 816 vagues (décision du porteur, 23 novembre 2026) : effets de 4 s toutes les 12 s (Éboulement 5 s), impulsions toutes les 15 s.
const FLOOD_AFFIX := {"id":"flood","interval":12,"warning":3,"duration":4,"speed_percent":10}
const MIASMA_AFFIX := {"id":"miasma","interval":12,"warning":3,"duration":4,"damage_percent":20}
const ALARM_AFFIX := {"id":"alarm","interval":15,"warning":3,"shield_percent":10}
const UPDRAFT_AFFIX := {"id":"updraft","interval":15,"warning":3,"tiles":1}
const SOULDRAIN_AFFIX := {"id":"souldrain","interval":12,"warning":3,"duration":4,"heal_percent":10}
const NEW_BIOME_AFFIXES := {1:FLOOD_AFFIX,2:FLOOD_AFFIX,5:MIASMA_AFFIX,6:MIASMA_AFFIX,9:ALARM_AFFIX,10:ALARM_AFFIX,15:UPDRAFT_AFFIX,16:UPDRAFT_AFFIX,19:SOULDRAIN_AFFIX,20:SOULDRAIN_AFFIX}

## Révision de la courbe de la Horde (décision du porteur, 15 novembre 2026, mesure dans `design/Mesure_boutique_finales_O016.md`) : à partir de la mission 150, les ennemis affrontés par la Horde ont 10 % de PV en moins (réglage de prototype à confirmer).
const HORDE_HP_FROM := 150
const HORDE_HP_FACTOR := 0.9
## Finale de la campagne (mission 200) : la Horde y gagnait 2 parties sur 12 contre 9 pour l'Alliance ; PV d'ennemis à 85 % de la courbe de base pour elle seule (décision du porteur, 15 novembre 2026, réglage de prototype à confirmer).
const HORDE_FINALE_MISSION := 200
const HORDE_FINALE_FACTOR := 0.85

## Rééquilibrage v0.232 (décision du porteur, 20 novembre 2026 : viser 40 à 70 % de marge de PV de forteresse pour la meilleure composition, parce que les bonus élargis ajoutent de la puissance ; réglage de prototype à confirmer).
## Coefficient de PV ennemis (en %) de chaque mission, par faction (Alliance, Horde), appliqué à la courbe de base ci-dessous. Mesuré mission par mission pour ramener à environ 55 % la marge de la meilleure des 30 compositions de l'étude, sans que la composition de référence des tests de chapitre (`tests/reference_army.gd`, bonus de référence) descende sous 25 % de marge (jamais en dessous de 100 % : une mission déjà dure n'est pas durcie). Méthode et résultats : `design/Rebalancage_bonus_v0232.md` ; outils : `tools/faction_study.gd` (HPMUL).
## Recalibrage v0.234 (suite demandée par le porteur le 21 novembre 2026 : même cible avec les 60 bonus, la rareté et la relance de la v0.233) : même méthode, meilleure marge moyennée sur trois tirages de bonus (7, 8, 9), grille de PV affinée par pas de 5 %. Fiche : `design/Rebalancage_v0234.md`. Les rapports antérieurs gardent leurs PV enregistrés.
## Horde v0.235 (décision du porteur, 21 novembre 2026, O-028 : changer la référence) : référence des tests deux sapeurs et un chaman (arbre Démolition) à partir de la mission 71, suites des chapitres 4, 7 et 13 jouées avec les règles de bonus actuelles ; coefficients de la Horde des missions 31-40 et 61-200 recalculés. Fiche : `design/Rebalancage_v0235.md`.
## Sous la courbe de base (décision du porteur, 23 novembre 2026) : avec les Éruptions au chapitre 7, huit cas restaient trop durs à 100 % ; Alliance 63, 64, 65, 66, 68, 69 et Horde 66, 68 passent de 92 à 98 %.
## Offres utiles v0.253 (décision du porteur, 24 novembre 2026 : garder le filtre et recaler l'Alliance) : 57 coefficients de l'Alliance relevés de 1 à 7 points pour revenir sous 70 % ;
## l'Alliance 64 repasse au-dessus de la courbe (101). Mesures : `design/essais/equilibre_bonus/v253/`, fiche `design/Offres_utiles_v0253.md`.
## Bonus rééquilibrés v0.254 (décision du porteur, 24 novembre 2026) : 62 coefficients recalés (12 hausses, 50 baisses), dont 23 baissés pour que l'armée de référence regagne ;
## sous la courbe : Alliance 84, Horde 22, 23, 25, 60, 84 et 91 ajoutées. Mesures : `design/essais/equilibre_bonus/v254/`, fiche `design/Bonus_reequilibres_v0254.md`.
## Armée de référence en joueur avisé v0.255 (décision du porteur, 25 novembre 2026) : 21 coefficients de la Horde remontés vers leur valeur d'avant la garde de la v0.254
## (Horde 22, 23, 25, 84 et 91 repassent à 100 ou plus). Mesures : `design/essais/equilibre_bonus/v255/`, fiche `design/Reference_avisee_v0255.md`.
## Arbre du chaman renforcé v0.344 (décision du porteur, 25 décembre 2026) : 19 coefficients de la Horde relevés de 1 à 7 points pour revenir vers 70 %, au plus petit palier
## qui laisse un deuxième arbre à 35 % ou plus et la victoire à l'armée de référence (36 et 37 gardent leur valeur, 62 s'arrête à 118). Mesures : `design/essais/equilibre_bonus/v344/`, fiche `design/Arbres_Horde_campagne_v0343.md`.
## Fin de campagne v0.352 (décision du porteur, 27 décembre 2026 : « Fureur et chaman ») : les talents du sommet renforcés rendaient trop faciles les deux tiers des missions 64 à 200 de la Horde.
## Coefficients relevés sur 30 tirages pour ramener la meilleure armée vers 70 %, quand au moins deux arbres suivent ; sinon, renforts de vague ci-dessous. Fiche `design/Arbres_Horde_fin_campagne_v0347.md`.
const BELOW_CURVE_MISSIONS := {0:[23,41,46,60,63,65,66,68,69,75,84,90,93,96,97,113,118,127,143,147,148,170,180,191],1:[60,66,68]}
const REBALANCE_PERCENT := [
	[100,110,118,115,113,143,135,135,120,146,104,125,126,113,104,124,123,122,112,124,108,100,98,107,100,109,106,111,100,106,122,109,109,127,121,122,121,130,111,109,98,109,106,107,116,96,106,117,111,106,100,100,104,100,100,113,114,105,111,98,110,123,98,101,98,96,106,94,92,100,112,120,115,102,97,102,107,101,124,122,100,105,100,95,120,100,106,101,111,96,104,107,96,107,110,96,96,102,106,100,122,115,111,109,157,100,103,112,109,100,136,122,96,107,124,106,105,92,108,106,138,111,111,109,127,104,98,115,108,106,125,111,112,123,111,105,109,123,109,107,128,107,98,101,116,103,94,98,105,100,102,124,100,106,101,105,102,104,104,100,118,111,100,102,115,103,103,113,111,97,109,109,113,109,112,104,108,112,107,94,120,109,114,104,110,109,104,111,112,106,99,105,114,100,118,105,101,109,100,100],
	[100,112,111,119,107,121,134,124,119,122,104,123,120,111,107,106,125,121,104,111,111,100,100,118,104,110,118,115,103,100,117,105,111,122,115,119,118,116,115,104,103,120,101,102,112,111,111,112,121,106,100,111,100,106,100,100,109,108,103,98,111,118,103,104,104,93,108,98,102,111,114,118,114,117,110,113,111,114,117,120,108,118,111,100,124,103,111,112,113,102,100,106,111,131,105,106,107,115,129,129,124,135,127,135,167,113,121,121,117,138,156,125,110,113,143,126,120,104,112,128,163,135,126,146,165,131,120,122,128,126,146,146,139,133,135,116,130,144,130,127,141,107,113,113,142,113,116,108,106,126,132,166,140,136,133,133,130,136,127,132,149,148,147,140,148,128,135,142,144,122,129,142,143,148,150,146,146,147,143,106,154,137,141,138,144,135,135,134,148,139,123,134,135,124,152,134,135,127,134,136]
]

## Renforts de vague v0.252 (demande du porteur, 24 novembre 2026 : réglages encore au-dessus de la cible malgré les PV) : par faction (Alliance, Horde),
## numéro de mission -> groupes `[vague, type, quantité, intervalle]` ajoutés après ceux du jeu de vagues (`Campaign.groups_for`). Réglages de prototype à confirmer.
## Sprinters (type 2) aux vagues 3, 5 et 7, maraudeurs (type 4) aux vagues 4, 6 et 8 ou élites (type 6) aux vagues 5, 7 et 9 ; jamais à la vague 10 du boss.
## Mesurés pour ramener la meilleure marge entre 40 et 70 % (30 compositions, tirages 7, 8 et 9) sans faire perdre l'armée de référence des suites.
## v0.256 (demande du porteur, 25 novembre 2026 : « Derniers réglages ») : cinq de plus, Alliance 13, 40 et 132, Horde 34 et 43, avec l'armée de référence avisée.
## Restent sans renfort au-dessus de la cible : missions 2 et 3 des deux factions (la stratégie simple de premier joueur perdrait).
## v0.344 (décision du porteur, 26 décembre 2026 : « Oui, ajoute-les ») : Horde 56, 95, 101, 128 et 142, que l'arbre du chaman renforcé rendait trop faciles. Fiche `design/Arbres_Horde_campagne_v0343.md`.
## Horde 8, 9, 10, 16, 19, 30, 36, 37, 62, 72, 85, 91, 92, 151, 155 et 192 (demande du porteur, 26 décembre 2026 : « corrige les missions trop faciles de la Horde ») :
## sprinters, maraudeurs ou les deux ; les missions 16, 19, 37 et 91 baissent un peu de PV pour que l'armée de référence gagne encore. Fiche `design/Missions_faciles_Horde.md`.
## Horde 5, 6, 20, 31, 64, 79, 117, 136, 158, 172, 176 et 194 : même méthode, même fiche (porteur, 27 décembre 2026 : « Oui, corrige-les »). Les missions 1 à 3 restent faciles pour la prise en main.
## v0.352 (décision du porteur, 27 décembre 2026) : 48 missions de la Horde, de la 69 à la 199, reçoivent ou augmentent des renforts après le renfort des talents de la Fureur et du chaman.
## Réglages de prototype à confirmer ; quantités par vague dans `design/essais/equilibre_bonus/v352/reglages.py`, fiche `design/Arbres_Horde_fin_campagne_v0347.md`.
## Fiches : `design/Missions_renforts_v0252.md`, `design/Missions_renforts_v0256.md`.
const WAVE_REINFORCEMENTS := [
	{13:[[3,2,5,0.6],[5,2,5,0.6],[7,2,5,0.6]],16:[[3,2,5,0.6],[5,2,5,0.6],[7,2,5,0.6]],23:[[3,2,8,0.6],[5,2,8,0.6],[7,2,8,0.6]],33:[[3,2,1,0.6],[5,2,1,0.6],[7,2,1,0.6]],39:[[3,2,4,0.6],[5,2,4,0.6],[7,2,4,0.6]],40:[[7,6,1,3.0],[9,6,1,3.0]],72:[[3,2,5,0.6],[5,2,5,0.6],[7,2,5,0.6]],79:[[3,2,7,0.6],[5,2,7,0.6],[7,2,7,0.6]],105:[[3,2,3,0.6],[5,2,3,0.6],[7,2,3,0.6]],132:[[3,2,6,0.6],[5,2,6,0.6],[7,2,6,0.6]],173:[[3,2,5,0.6],[5,2,5,0.6],[7,2,5,0.6]],178:[[3,2,3,0.6],[5,2,3,0.6],[7,2,3,0.6]],180:[[3,2,8,0.6],[5,2,8,0.6],[7,2,8,0.6]]},
	{5:[[4,4,2,1.5],[6,4,2,1.5],[8,4,2,1.5]],6:[[4,4,2,1.5],[6,4,2,1.5],[8,4,2,1.5]],8:[[4,4,2,1.5],[6,4,2,1.5],[8,4,2,1.5]],9:[[4,4,2,1.5],[6,4,2,1.5],[8,4,2,1.5]],10:[[4,4,2,1.5],[6,4,2,1.5],[8,4,2,1.5]],11:[[5,6,2,3.0],[7,6,2,3.0],[9,6,2,3.0]],16:[[3,2,14,0.6],[5,2,14,0.6],[7,2,14,0.6],[4,4,3,1.5],[6,4,3,1.5],[8,4,3,1.5]],19:[[3,2,10,0.6],[5,2,10,0.6],[7,2,10,0.6],[4,4,4,1.5],[6,4,4,1.5],[8,4,4,1.5]],20:[[4,4,3,1.5],[6,4,3,1.5],[8,4,3,1.5]],22:[[3,2,3,0.6],[5,2,3,0.6],[7,2,3,0.6]],30:[[4,4,2,1.5],[6,4,2,1.5],[8,4,2,1.5]],31:[[4,4,2,1.5],[6,4,2,1.5],[8,4,2,1.5]],34:[[3,2,2,0.6],[5,2,2,0.6],[7,2,2,0.6]],36:[[4,4,1,1.5],[6,4,1,1.5],[8,4,1,1.5]],37:[[4,4,2,1.5],[6,4,2,1.5],[8,4,2,1.5]],38:[[3,2,7,0.6],[5,2,7,0.6],[7,2,7,0.6]],41:[[4,4,1,1.5],[6,4,1,1.5],[8,4,1,1.5]],43:[[4,4,1,1.5],[6,4,1,1.5],[8,4,1,1.5]],44:[[3,2,10,0.6],[5,2,10,0.6],[7,2,10,0.6]],56:[[3,2,11,0.6],[5,2,11,0.6],[7,2,11,0.6]],62:[[3,2,8,0.6],[5,2,8,0.6],[7,2,8,0.6]],64:[[4,4,2,1.5],[6,4,2,1.5],[8,4,2,1.5]],69:[[4,4,1,1.5],[6,4,1,1.5],[8,4,1,1.5]],70:[[3,2,5,0.6],[5,2,5,0.6],[7,2,5,0.6]],72:[[3,2,8,0.6],[5,2,8,0.6],[7,2,8,0.6]],79:[[3,2,8,0.6],[5,2,8,0.6],[7,2,8,0.6],[4,4,2,1.5],[6,4,2,1.5],[8,4,2,1.5]],80:[[3,2,4,0.6],[5,2,4,0.6],[7,2,4,0.6]],81:[[3,2,10,0.6],[5,2,10,0.6],[7,2,10,0.6]],82:[[3,2,7,0.6],[5,2,7,0.6],[7,2,7,0.6]],84:[[3,2,10,0.6],[5,2,10,0.6],[7,2,10,0.6]],85:[[4,4,2,1.5],[6,4,2,1.5],[8,4,2,1.5]],86:[[3,2,8,0.6],[5,2,8,0.6],[7,2,8,0.6]],87:[[4,4,1,1.5],[6,4,1,1.5],[8,4,1,1.5]],89:[[3,2,11,0.6],[5,2,11,0.6],[7,2,11,0.6]],90:[[3,2,5,0.6],[5,2,5,0.6],[7,2,5,0.6]],91:[[3,2,14,0.6],[5,2,14,0.6],[7,2,14,0.6],[4,4,3,1.5],[6,4,3,1.5],[8,4,3,1.5]],92:[[3,2,25,0.6],[5,2,25,0.6],[7,2,25,0.6]],95:[[3,2,17,0.6],[5,2,17,0.6],[7,2,17,0.6]],96:[[3,2,6,0.6],[5,2,6,0.6],[7,2,6,0.6]],97:[[3,2,6,0.6],[5,2,6,0.6],[7,2,6,0.6]],99:[[3,2,11,0.6],[5,2,11,0.6],[7,2,11,0.6]],101:[[3,2,17,0.6],[5,2,17,0.6],[7,2,17,0.6]],102:[[3,2,5,0.6],[5,2,5,0.6],[7,2,5,0.6]],105:[[3,2,7,0.6],[5,2,7,0.6],[7,2,7,0.6]],107:[[4,4,1,1.5],[6,4,1,1.5],[8,4,1,1.5]],108:[[3,2,5,0.6],[5,2,5,0.6],[7,2,5,0.6]],109:[[3,2,12,0.6],[5,2,12,0.6],[7,2,12,0.6]],112:[[3,2,12,0.6],[5,2,12,0.6],[7,2,12,0.6]],115:[[3,2,9,0.6],[5,2,9,0.6],[7,2,9,0.6]],117:[[3,2,10,0.6],[5,2,10,0.6],[7,2,10,0.6]],118:[[3,2,10,0.6],[5,2,10,0.6],[7,2,10,0.6]],119:[[3,2,11,0.6],[5,2,11,0.6],[7,2,11,0.6]],121:[[3,2,3,0.6],[5,2,3,0.6],[7,2,3,0.6]],128:[[3,2,11,0.6],[5,2,11,0.6],[7,2,11,0.6]],131:[[3,2,6,0.6],[5,2,6,0.6],[7,2,6,0.6]],134:[[3,2,6,0.6],[5,2,6,0.6],[7,2,6,0.6]],136:[[3,2,8,0.6],[5,2,8,0.6],[7,2,8,0.6]],141:[[3,2,7,0.6],[5,2,7,0.6],[7,2,7,0.6]],142:[[3,2,17,0.6],[5,2,17,0.6],[7,2,17,0.6]],146:[[4,4,1,1.5],[6,4,1,1.5],[8,4,1,1.5]],149:[[3,2,16,0.6],[5,2,16,0.6],[7,2,16,0.6]],151:[[3,2,11,0.6],[5,2,11,0.6],[7,2,11,0.6]],152:[[3,2,7,0.6],[5,2,7,0.6],[7,2,7,0.6]],155:[[3,2,11,0.6],[5,2,11,0.6],[7,2,11,0.6]],158:[[4,4,1,1.5],[6,4,1,1.5],[8,4,1,1.5]],159:[[3,2,10,0.6],[5,2,10,0.6],[7,2,10,0.6]],161:[[3,2,7,0.6],[5,2,7,0.6],[7,2,7,0.6]],165:[[4,4,2,1.5],[6,4,2,1.5],[8,4,2,1.5]],166:[[3,2,6,0.6],[5,2,6,0.6],[7,2,6,0.6]],171:[[3,2,11,0.6],[5,2,11,0.6],[7,2,11,0.6]],172:[[3,2,10,0.6],[5,2,10,0.6],[7,2,10,0.6]],173:[[3,2,2,0.6],[5,2,2,0.6],[7,2,2,0.6]],175:[[3,2,5,0.6],[5,2,5,0.6],[7,2,5,0.6]],176:[[3,2,5,0.6],[5,2,5,0.6],[7,2,5,0.6]],179:[[3,2,3,0.6],[5,2,3,0.6],[7,2,3,0.6]],180:[[3,2,11,0.6],[5,2,11,0.6],[7,2,11,0.6]],182:[[3,2,7,0.6],[5,2,7,0.6],[7,2,7,0.6]],191:[[3,2,12,0.6],[5,2,12,0.6],[7,2,12,0.6]],192:[[3,2,5,0.6],[5,2,5,0.6],[7,2,5,0.6]],194:[[3,2,5,0.6],[5,2,5,0.6],[7,2,5,0.6]],199:[[3,2,6,0.6],[5,2,6,0.6],[7,2,6,0.6]]}
]

static func wave_reinforcements(number: int, faction: int) -> Array:
	if faction not in [0,1]: return []
	return WAVE_REINFORCEMENTS[faction].get(number,[]).duplicate(true)

## Cumul des nouveautés de l'Héroïque (v0.259, validé par le porteur le 26 novembre 2026) : à partir du chapitre 3, ancien attaquant ou ancien affixe d'un biome
## déjà traversé ; deux rappels à partir du chapitre 11 (`scripts/heroic_recalls.gd`). Rien en Normal.
const Recalls = preload("res://scripts/heroic_recalls.gd")
const AFFIX_NAMES: Dictionary = {"headwinds":"Vents contraires","eruptions":"Éruptions","sandstorm":"Tempête de sable","rockfall":"Éboulement","seamist":"Brume marine","flood":"Crue","miasma":"Vapeurs toxiques","alarm":"Cor d'alarme","updraft":"Courants ascendants","souldrain":"Drain d'âmes"}

## Affixe d'un biome (1 à 10), avec les valeurs de son premier chapitre.
static func biome_affix(biome: int) -> Dictionary:
	var chapter: int = 2*biome-1
	if NEW_BIOME_AFFIXES.has(chapter): return NEW_BIOME_AFFIXES[chapter].duplicate(true)
	return BIOME_FIRST_CHAPTER_AFFIXES.get(chapter,{}).duplicate(true)

static func recalled_affix(number: int, difficulty: int) -> Dictionary:
	if difficulty == NORMAL: return {}
	var biome: int = int(Recalls.plan(number).affix)
	return biome_affix(biome) if biome > 0 else {}

static func recalled_attackers(number: int, difficulty: int) -> Array:
	if difficulty == NORMAL: return []
	return Recalls.attacker_groups(int(Recalls.plan(number).attacker))

## « Rappel : Golem de magma (Terres volcaniques) · Crue (Gué) », vide en Normal ou sans rappel.
static func recall_text(number: int, difficulty: int) -> String:
	if difficulty == NORMAL: return ""
	var ids: Dictionary = {}
	for biome in range(1,11): ids[biome] = str(biome_affix(biome).get("id",""))
	return Recalls.describe(number,AFFIX_NAMES,ids)

static func rebalance_percent(number: int, faction: int) -> float:
	return float(REBALANCE_PERCENT[faction][clampi(number,1,REBALANCE_PERCENT[faction].size())-1])

## PV ennemis effectivement joués par une faction : `hp_percent` de la mission, réduit de 10 % pour la Horde à partir de la mission 150, puis multiplié par le coefficient de rééquilibrage.
static func faction_hp_percent(number: int, faction: int, difficulty: int = NORMAL) -> int:
	if difficulty == HEROIC: return clampi(int(round(faction_hp_percent(number,faction)*heroic_hp_coefficient(number,faction)/100.0)),100,800) # calibrage mission par mission (v0.262)
	var base: float = float(definition(number).get("hp_percent",hp_percent_for(number)))
	if faction == 1 and number == HORDE_FINALE_MISSION: base = float(int(round(base*HORDE_FINALE_FACTOR)))
	elif faction == 1 and number >= HORDE_HP_FROM: base = float(int(round(base*HORDE_HP_FACTOR)))
	return int(round(base*rebalance_percent(number,faction)/100.0))

## PV ennemis (en % de la référence) d'une mission : `99 + numéro` jusqu'à la mission 140, puis +1 % toutes les deux missions jusqu'à la mission 180 (décision du porteur, 12 novembre 2026), puis +1 % toutes les quatre missions (+0,25 % par mission, décision du porteur, 13 novembre 2026).
static func hp_percent_for(number: int) -> int:
	if number <= 140: return 99+number
	if number <= 180: return 239+((number-139)>>1)
	return 259+((number-177)>>2)

## PO de la première victoire : 60 jusqu'au chapitre 10, puis +5 par chapitre (valeurs d'essai à confirmer).
static func reward_po(chapter: int) -> int:
	return 60+5*maxi(0,chapter-10)

## Texte des gains d'une mission : l'XP n'est affichée que si elle existe (aucune après la mission 100).
static func reward_text(po: int, xp: int, signed: bool = true) -> String:
	var plus: String = "+" if signed else ""
	return "%s%d PO · %s%d XP" % [plus,po,plus,xp] if xp > 0 else "%s%d PO" % [plus,po]

static func runtime(id: String) -> Dictionary:
	var difficulty: int = difficulty_for(id)
	var data: Dictionary = definition(number_for(id))
	if data.is_empty() or not data.available or not difficulty_playable(difficulty): return {}
	var number: int = number_for(id)
	var result: Dictionary = {"id":id,"po":reward_po_for(number,difficulty),"xp":reward_xp_for(number,difficulty),"waves":data.waves,"map_id":data.map_id,"hp_percent":data.hp_percent}
	if difficulty != NORMAL: result.difficulty = difficulty
	if data.has("wave_set_id"): result.wave_set_id = data.wave_set_id
	if data.has("combat_affix"): result.combat_affix = data.combat_affix.duplicate(true)
	return result

static func unlocked(number: int, status: Dictionary) -> bool:
	var entry: Dictionary = definition(number)
	if entry.is_empty() or not entry.available or status.is_empty(): return false
	return number == 1 or status.missions[number-1] or status.missions[number-2]

static func suggested_mission(status: Dictionary) -> int:
	if status.is_empty(): return 1
	var last_available: int = 1
	for number in range(1,TOTAL_MISSIONS+1):
		if not unlocked(number,status): continue
		last_available = number
		if not status.missions[number-1]: return number
	return last_available

static func available_count() -> int:
	var total: int = 0
	for number in range(1,TOTAL_MISSIONS+1):
		if definition(number).available: total += 1
	return total
