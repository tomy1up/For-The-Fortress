extends RefCounted

const Campaign = preload("res://scripts/campaign_data.gd")
const Metrics = preload("res://scripts/combat_metrics.gd")
const Progression = preload("res://scripts/progression_data.gd")
const Enemies = preload("res://scripts/enemy_catalogue.gd")
const MetaTalents = preload("res://scripts/meta_talents.gd")
## Distances dans le plan logique du GDD, avant projection isométrique.

const Shop = preload("res://scripts/shop_catalogue.gd")
var auxiliary_type: int = -1
var auxiliary_base_cost: int = -1 # Coût historique de diagnostic ; jamais chargé depuis une sauvegarde joueur.
const Maps = preload("res://scripts/map_definition.gd")
const Routes = preload("res://scripts/route_geometry.gd")
# Alias conservés pour les outils et références historiques du Gué.
const PATH_POINTS: Array[Vector2] = Maps.VALLEY_PATH
const SLOTS: Array[Vector2] = Maps.VALLEY_SLOTS
const PATH_LENGTH: float = Maps.VALLEY_LENGTH
var map_definition: Dictionary
var map_error: String = ""
const Banks = preload("res://scripts/bank_encounters.gd")
const Drowned = preload("res://scripts/drowned_encounters.gd")
const Garrison = preload("res://scripts/garrison_encounters.gd")
const Eagle = preload("res://scripts/eagle_encounters.gd")
const Revenant = preload("res://scripts/revenant_encounters.gd")
const Attackers = preload("res://scripts/biome_attackers.gd")
const Champions = preload("res://scripts/champions.gd")
const Recalls = preload("res://scripts/heroic_recalls.gd")
var wave_set_id: String = "ford"
## Renforts de la mission pour la faction jouée (v0.252), voir `Campaign.groups_for`.
var wave_reinforcements: Array = []
## Difficulté de campagne de la partie (v0.257) : 0 Normal, 1 Héroïque, 2 Mythique (`CampaignCatalogue.DIFFICULTY_NAMES`).
var difficulty: int = 0
## Amélioration héroïque des unités de boutique (v0.268, décisions du porteur du 28 novembre 2026) : types améliorés par le joueur, +30 % à tous leurs dégâts
## en Héroïque et en Mythique seulement. Réglage de prototype à confirmer en jeu.
const HEROIC_UPGRADE_BONUS := 0.30
const MAX_COPIES := 2 # exemplaires d'un même type par mission, hors unités héroïques (une seule)
var heroic_upgrades: Array[int] = []
## Unité héroïque de la faction (v0.269) : achetable dans la mission, un seul exemplaire, niveau 3 au plus ; Héroïque et Mythique seulement.
var heroic_unit_enabled: bool = false
## Champions mutants (v0.258) : chapitre de la mission en Héroïque, 0 sans champion ; prochaine impulsion (régénération, soins, élan) et champions tirés par vague.
var champion_chapter: int = 0
var champion_pulse_next: float = Champions.PULSE
var _champion_plans: Dictionary = {}
var route_target_policy: String = "arrival_time"
var protection_events: Array[Dictionary] = [] # Observation visuelle, aucun effet de jeu.
var explosion_events: Array[Dictionary] = [] # Explosions de réaction en chaîne (instant, position, rayon) : observation visuelle, aucun effet de jeu.
var enemy_hp_percent: int = 100
var combat_affix: Dictionary = {}
## Cumul de l'Héroïque (v0.259) : affixe d'un biome déjà traversé, décalé de `Recalls.AFFIX_OFFSET` s (jamais celui du biome), et attaquants rappelés,
## ajoutés aux vagues comme des renforts. Vides en Normal.
var recalled_affix: Dictionary = {}
var recalled_attackers: Array = []
var recall_next: int = 0 # Crues ou impulsions de l'affixe rappelé déjà passées dans la vague (pendant de `affix_next`).
var eruption_next: int = 1 # Numéro de la prochaine éruption de la vague (affixe Éruptions).
var storm_next: int = 0 # Indice de la prochaine frontière de tempête de sable (début puis fin de chaque rafale).
var affix_next: int = 0 # Affixes de biome de la v0.245 : crues ou impulsions déjà passées dans la vague.
var flood_start: float = -1.0 # Début de la crue en cours (-1 hors crue).
var affix_events: Array[Dictionary] = [] # Observation visuelle des impulsions (cor, bonds, soins, attaquants de biome), sans effet sur le combat.
var extra_enemies: int = 0 # Ennemis créés pendant la vague, hors calendrier (Braises du golem de magma).
var path_points: Array[Vector2] = []
var slots: Array[Vector2] = []
var path_length: float
var routes: Array[Dictionary] = []
const INITIAL_GOLD: int = 150
const INITIAL_HP: int = 20

const EPS: float = 0.000000001
const ROSTER: Array[Dictionary] = [
	{"name": "Archer elfe", "price": 50, "damage": 8.0, "interval": 1.0, "range": 4.0},
	{"name": "Arbalétrier nain", "price": 75, "damage": 24.0, "interval": 2.5, "range": 5.0},
	{"name": "Mage humain", "price": 100, "damage": 27.0, "interval": 2.5, "range": 3.5, "secondary_damage": 10.8, "secondary_cap": 2, "radius": 1.0},
	{"name": "Lanceur de haches troll", "short_name": "Lanceur de haches", "price": 50, "damage": 16.0, "interval": 2.0, "range": 3.5, "secondary_damage": 8.0, "secondary_cap": 1, "radius": 1.0},
	{"name": "Sapeur gobelin", "price": 75, "damage": 24.0, "interval": 2.5, "range": 3.0, "secondary_damage": 9.6, "secondary_cap": 3, "radius": 1.0},
	{"name": "Chaman orc", "price": 100, "damage": 12.0, "interval": 2.0, "range": 4.5, "curse_damage": 4.8},
	{"name":"Rôdeur elfe","price":60,"damage":6.0,"interval":0.7,"range":3.5},
	{"name":"Mousquetaire nain","price":90,"damage":38.0,"interval":4.0,"range":6.0},
	{"name":"Traqueur troll","price":65,"damage":7.0,"interval":1.25,"range":4.0,"secondary_damage":2.8,"secondary_cap":1,"radius":1.0},
	{"name":"Grenadier gobelin","price":75,"damage":18.0,"interval":2.0,"range":2.7,"secondary_damage":6.0,"secondary_cap":4,"radius":1.15},
	{"name":"Sentinelle elfe","price":60,"damage":10.0,"interval":1.6,"range":7.0},
	{"name":"Tireur d’élite elfe","price":95,"damage":64.0,"interval":5.0,"range":6.0},
	{"name":"Arquebusière naine","price":85,"damage":3.2,"interval":0.3,"range":3.0},
	{"name":"Bombardier nain","price":100,"damage":37.0,"interval":4.0,"range":4.0,"secondary_damage":25.5,"secondary_cap":5,"radius":1.6},
	{"name":"Piquier humain","price":55,"damage":14.0,"interval":1.2,"range":2.2},
	{"name":"Pyromancien humain","price":85,"damage":9.0,"interval":2.0,"range":4.0,"curse_damage":8.0},
	{"name":"Veilleur des cendres","price":70,"damage":7.9,"interval":1.6,"range":7.0},
	{"name":"Lanceur de javeline troll","price":105,"damage":56.0,"interval":4.5,"range":5.0},
	{"name":"Lance-éclats gobelin","price":85,"damage":2.7,"interval":0.35,"range":3.2},
	{"name":"Catapulte gobeline","price":100,"damage":23.0,"interval":4.2,"range":4.2,"secondary_damage":16.0,"secondary_cap":5,"radius":1.7},
	{"name":"Lance-épieu orc","price":55,"damage":8.2,"interval":1.3,"range":2.2},
	{"name":"Brûleur de cendres","price":105,"damage":7.6,"interval":2.0,"range":4.2,"curse_damage":11.0},
	{"name":"Mage de la foudre humain","price":85,"damage":17.0,"interval":1.8,"range":3.8,"secondary_damage":9.2,"secondary_cap":3,"radius":1.3},
	{"name":"Archer double","price":80,"damage":6.5,"interval":1.1,"range":4.0,"wounded_bonus":0.9},
	{"name":"Arbalète lourde","price":90,"damage":32.0,"interval":3.0,"range":4.5,"heavy_mult":1.8,"small_mult":0.5},
	{"name":"Fronde elfe","price":75,"damage":9.0,"interval":0.9,"range":4.5,"fast_mult":1.8,"heavy_mult":0.5},
	{"name":"Hache en chaîne","price":90,"damage":9.3,"interval":1.8,"range":3.5,"secondary_damage":5.8,"secondary_cap":3,"radius":1.3},
	{"name":"Lanceur double troll","price":80,"damage":4.0,"interval":1.1,"range":4.0,"wounded_bonus":0.85},
	{"name":"Lanceur de masse orc","price":100,"damage":32.0,"interval":3.2,"range":3.8,"heavy_mult":1.8,"small_mult":0.5},
	{"name":"Sarbacane gobeline","price":75,"damage":5.0,"interval":0.9,"range":4.5,"heavy_mult":0.5,"fast_mult":1.8},
	{"name":"Mage de givre","price":85,"damage":19.5,"interval":1.6,"range":4.2,"slow_seconds":3.0},
	{"name":"Éclaireur-observateur","price":60,"damage":6.2,"interval":1.5,"range":5.0,"mark_seconds":4.0,"mark_bonus":0.55},
	{"name":"Prêtre guerrier","price":80,"damage":26.0,"interval":2.0,"range":3.5,"aura_radius":4.2,"aura_bonus":0.4},
	{"name":"Chaman des marais","price":90,"damage":5.0,"interval":1.8,"range":4.2,"curse_damage":4.0,"slow_seconds":3.0},
	{"name":"Totem de guerre","price":60,"damage":3.0,"interval":1.5,"range":5.0,"mark_seconds":4.0,"mark_bonus":0.2},
	{"name":"Ancien des tribus","price":80,"damage":9.4,"interval":2.0,"range":3.5,"aura_radius":4.2,"aura_bonus":0.4},
	{"name":"Marchand mercenaire","price":70,"damage":11.0,"interval":1.8,"range":3.5,"loot_seconds":4.0,"loot_bonus":1.2},
	{"name":"Piégeur nain","price":80,"damage":22.0,"interval":2.4,"range":3.8,"entrance_mult":1.8,"exit_mult":0.4},
	{"name":"Balliste royale","price":95,"damage":36.0,"interval":3.5,"range":5.5,"entrance_mult":0.4,"exit_mult":1.8},
	{"name":"Alchimiste","price":90,"damage":17.5,"interval":2.0,"range":4.0,"volatile_seconds":4.0,"volatile_damage":80.0,"volatile_radius":1.4},
	{"name":"Vétéran royal","price":60,"damage":13.5,"interval":2.0,"range":4.0,"pivot_bonus":0.16},
	{"name":"Pillard gobelin","price":70,"damage":6.3,"interval":1.8,"range":3.5,"loot_seconds":4.0,"loot_bonus":1.2},
	{"name":"Poseur de mines","price":90,"damage":22.0,"interval":2.4,"range":3.8,"entrance_mult":1.8,"exit_mult":0.4},
	{"name":"Baliste de guerre","price":105,"damage":25.0,"interval":3.5,"range":5.5,"entrance_mult":0.4,"exit_mult":1.8},
	{"name":"Gobelin des braises","price":90,"damage":6.0,"interval":2.0,"range":4.0,"volatile_seconds":4.0,"volatile_damage":80.0,"volatile_radius":1.4},
	{"name":"Chef de guerre vétéran","price":60,"damage":8.1,"interval":2.0,"range":4.0,"pivot_bonus":0.16},
	{"name":"Fantassin squelette","price":40,"damage":6.0,"interval":0.6,"range":2.0},
	{"name":"Tirailleur gnome","price":45,"damage":6.0,"interval":0.65,"range":2.6},
	{"name":"Paladin du Rempart","heroic_unit":true,"price":150,"damage":40.0,"interval":2.0,"range":2.5,"slow_seconds":1.5,"aura_radius":4.2,"aura_bonus":0.2},
	{"name":"Seigneur de guerre","heroic_unit":true,"price":150,"damage":40.0,"interval":2.0,"range":3.0,"aura_radius":4.2,"aura_bonus":0.2,"aura_rate":0.2}
]

const ENEMY_TYPES: Array[Dictionary] = [
	{"name": "Grouillant", "hp": 12.0, "speed": 1.15, "fortress_damage": 1, "reward": 1},
	{"name": "Pillard", "hp": 40.0, "speed": 1.0, "fortress_damage": 1, "reward": 3},
	{"name": "Sprinter", "hp": 24.0, "speed": 1.65, "fortress_damage": 1, "reward": 3},
	{"name": "Brute", "hp": 120.0, "speed": 0.7, "fortress_damage": 2, "reward": 7},
	{"name": "Maraudeur", "hp": 80.0, "speed": 1.2, "fortress_damage": 2, "reward": 6},
	{"name": "Colosse", "hp": 240.0, "speed": 0.5, "fortress_damage": 3, "reward": 14},
	{"name": "Élite", "hp": 360.0, "speed": 0.75, "fortress_damage": 4, "reward": 20},
	{"name": "Seigneur de siège", "hp": 600.0, "speed": 0.45, "fortress_damage": 20, "reward": 40},
]

var wave: int = 1
var max_hp: int = INITIAL_HP
var total_killed: int = 0
var total_escaped: int = 0
var arrivals_by_route: Dictionary = {}
var wave_arrivals_by_route: Dictionary = {}
var total_income: int = 0
var repaired_total: int = 0 # PV rendus par les réparations de fin de vague, cumulés (v0.307) : lus par le signal de réparation, jamais par le combat
var pact_cut_total: int = 0 # PV actuels retirés avec le maximum par le Pacte de sang, cumulés (v0.307) : lus par le cartouche des dégâts, jamais par le combat
var completed_time: float = 0.0
var bonuses: Array[int] = [] # indices 0..11 du catalogue R
var bonus_offer: Array[int] = []
var rng := RandomNumberGenerator.new()
var synergies_enabled: bool = true # Désactivé uniquement dans les références historiques de test.
var faction: int = 0
var meta_ranks: Array = MetaTalents.empty_ranks()
## Règles de la v0.222 (décisions du porteur, 16 novembre 2026), fausses pour rejouer un rapport plus ancien : les talents de l'arbre du Mage s'appliquent aussi aux dégâts sur la durée
## (dots) du Pyromancien humain ; le bonus « Exercice de tir » (R-02) profite aussi aux alternatives de boutique du chaman ; l'aura des gardiens porte à AURA_RADIUS.
var rules_v222: bool = true
## Règles de la v0.232 (extension du catalogue à 36 bonus, décision du porteur, 17 novembre 2026) : faux pour rejouer un rapport plus ancien, dont le tirage ne puise que dans les douze premiers bonus.
var rules_v232: bool = true
## Indices (code − 1) des bonus R-13 à R-36, valeurs et noms de prototype à confirmer.
const B_RAPID := 12
const B_SLOW := 13
const B_BARRAGE := 14
const B_CURSE := 15
const B_FAR := 16
const B_CLOSE := 17
const B_SUPPORT := 18
const B_GAMBLE := 19
const B_FRENZY := 20
const B_LONG := 21
const B_MARKET := 22
const B_FORTRESS := 23
const B_ELITE := 24
const B_TIGHT := 25
const B_LONE := 26
const B_MIXED := 27
const B_LAST := 28
const B_AMBUSH := 29
const B_FIRST := 30
const B_FINISH := 31
const B_MORALE := 32
const B_FASTHUNT := 33
const B_SMALLHUNT := 34
const B_LOOT := 35
## Règles de la v0.233 (second lot, décision du porteur, 21 novembre 2026) : rareté des offres (commun, rare, épique, plus de rares en fin de partie), une relance gratuite par partie,
## et 24 bonus rares et épiques (R-37 à R-60). Faux pour rejouer un rapport plus ancien (tirage uniforme parmi les 36 premiers bonus, sans relance).
var rules_v233: bool = true
## Offres utiles (v0.253, décision du porteur, 24 novembre 2026) : une carte tirée qui ne sert à aucun défenseur déployé est remplacée par le bonus utile suivant
## (critère : `bonus_useful`, remplacement : `_useful_substitute`). Faux pour rejouer un rapport plus ancien, dont les offres gardaient toute carte tirée.
var rules_v253: bool = true
## Bonus rééquilibrés (v0.254, décision du porteur, 24 novembre 2026 : « Tout valider ») : Exercice de tir +8 % de cadence, Pari risqué +20 %, Cadence effrénée +15 %,
## Lames runiques +12 % et +6 %, Marché noir +5 % aux améliorations, Forteresse blindée −5 %, Élite sacrifiée −5 % aux niveaux 1-2, Malédiction tenace +100 % aux dégâts
## sur la durée, Chausse-trappes et Temps suspendu ralentissent au premier tir direct reçu (3 s et 8 s) au lieu de l'apparition. Faux pour rejouer un rapport plus ancien.
var rules_v254: bool = true
const CALTROPS_HIT_SECONDS := 3.0
const STASIS_HIT_SECONDS := 8.0
const STASIS_SLOW := 1.5 # Temps suspendu (R-60) : durée des ralentissements des défenseurs ×1,5 ; valeur nommée pour le détail des offres (v0.319), règle inchangée
const B_RUNIC := 36
const B_ECHO := 37
const B_TENACIOUS := 38
const B_CALTROPS := 39
const B_REPAIRS := 40
const B_TREASURE := 41
const B_INTEREST := 42
const B_PROMOTION := 43
const B_EXECUTE := 44
const B_GIANTS := 45
const B_GATE := 46
const B_COVER := 47
const B_DESPAIR := 48
const B_LEVY := 49
const B_HUNTMARK := 50
const B_BOUNTY := 51
## Bonus héroïques (v0.260, validés par le porteur le 27 novembre 2026) : codes 60 à 74, proposés seulement en Héroïque.
const H_HUNTER := 60
const H_CHAMPION_GOLD := 61
const H_FORGE := 62
const H_SEAL := 63
const H_WINTER := 64
const H_CHAIN := 65
const H_HERO := 66
const H_DOCTRINE := 67
const H_NUMBERS := 68
const H_PIERCE := 69
const H_WALL := 70
const H_PACT := 71
const H_ARSENAL := 72
const H_PLAGUE := 73
const H_LAST_SQUARE := 74
const HERO_BONUS := 0.60
const HERO_RANGE := 1.0
## Valeurs des bonus héroïques : renforcées en v0.261 (validation du porteur, 27 novembre 2026 : « Tout valider ») ; celles de la v0.260 restent pour le rejeu.
const HEROIC_VALUES := {"hunter":1.00,"champion_gold":50,"seal_hp":0.40,"seal_damage":0.15,"winter":0.70,"chain_fraction":0.40,"chain_radius":1.5,"doctrine":0.80,
	"numbers":0.15,"pierce_heavy":0.50,"wall":5,"pact":1.00,"arsenal":0.40,"plague":1.00,"last_from":0.75,"last_bonus":1.50}
const HEROIC_VALUES_V260 := {"hunter":0.60,"champion_gold":30,"seal_hp":0.60,"seal_damage":0.0,"winter":0.80,"chain_fraction":0.25,"chain_radius":1.2,"doctrine":0.50,
	"numbers":0.10,"pierce_heavy":0.25,"wall":3,"pact":0.60,"arsenal":0.60,"plague":0.50,"last_from":0.80,"last_bonus":1.00}
const PLAGUE_RADIUS := 2.0
const B_LASTSTAND := 52
const B_ELITEARMY := 53
const B_ASCENSION := 54
const B_BLOODLUST := 55
const B_BASTION := 56
const B_FIRESTORM := 57
const B_ROYAL := 58
const B_STASIS := 59
## Relances gratuites des offres de bonus par partie (règles v0.233).
const REROLLS_PER_RUN := 1
var rerolls_left: int = 0
var last_stand_used: bool = false # Dernier souffle (R-53) : une fois par partie.
var gate_wave: int = -1 # Herse (R-47) : vague où le premier passage a déjà été bloqué.
var wall_wave: int = -1 # Muraille vivante (v0.260) : vague des passages déjà bloqués…
var wall_blocked: int = 0 # … et leur nombre (trois au plus par vague).
## Bonus héroïques (v0.260) : chapitre de la mission en Héroïque (0 : aucune carte héroïque).
var heroic_bonus_chapter: int = 0
## v0.261 : second choix héroïque après le choix ordinaire des vagues 4 et 8, et valeurs renforcées. Faux pour rejouer un rapport de la v0.260.
var rules_v261: bool = true
var heroic_choice: bool = false # vrai pendant le second choix (cartes héroïques seulement)
## v0.264 : choix héroïque de plus après la vague 2 à partir du chapitre 11 (`Campaign.heroic_offer_waves`). Faux pour rejouer un rapport des v0.261 à v0.263.
var rules_v264: bool = true
## v0.271 : versions Horde des bonus ordinaires faibles pour ses unités (O-014, choix du porteur du 28 novembre 2026 : « Revoir les bonus Horde ») ; l'Alliance garde les siennes.
## Réglages de prototype à confirmer. Faux pour rejouer un rapport plus ancien. Effets : `_horde_v271` et ses appels.
var rules_v271: bool = true
## v0.275 : le bonus de l'unité-pivot (Vétéran royal, Chef de guerre vétéran : +16 % par vague survivée, MAJ-42) garde sa mémoire d'une vague à l'autre (O-030, décision du porteur
## du 29 novembre 2026 : « Oui, corrige-le »). Avant, `prepare_next_wave` l'effaçait et le bonus valait toujours 0. Faux pour rejouer un rapport plus ancien.
var rules_v275: bool = true
## v0.276 : dégâts de boutique rééquilibrés (O-031, décision du porteur du 30 novembre 2026 : « Option 2 »). Réglages de prototype à confirmer.
## Faux pour rejouer un rapport plus ancien : les unités changées reprennent leurs dégâts de `Shop.VALUES_V275`.
var rules_v276: bool = true
## v0.277 : seconde passe sur quatre unités de boutique (O-031, décision du porteur du 30 novembre 2026 : « Oui, seconde passe »). Réglages de prototype à confirmer.
## Faux pour rejouer un rapport de la v0.276 : ces unités reprennent leurs dégâts de `Shop.VALUES_V276`. Sans effet si `rules_v276` est faux.
var rules_v277: bool = true
## v0.356 : onze unités de boutique de la Fureur baissées (décision du porteur du 1er janvier 2027 : « Oui, applique »). Réglages de prototype à confirmer.
## Faux pour rejouer un rapport plus ancien : ces unités reprennent leurs valeurs de `Shop.VALUES_V355`, sauf celles que `rules_v276` ou `rules_v277` ramènent plus loin.
var rules_v356: bool = true
## Vagues imposées aux choix héroïques, pour les études de renfort des bonus (`HEROIC_WAVES` dans `tools/faction_study.gd`) ; vide en jeu : règle du chapitre.
var heroic_offer_waves: Array[int] = []

## Vagues dont le choix ordinaire est suivi d'un choix héroïque (règles v0.261 et suivantes).
func heroic_waves() -> Array[int]:
	if not heroic_offer_waves.is_empty(): return heroic_offer_waves
	return Campaign.heroic_offer_waves(heroic_bonus_chapter,rules_v264)

## Choix de bonus en deux temps (v0.306, repère de la maquette f2877db1) : vrai pendant le second choix, et pendant le choix ordinaire d'une vague
## qui ouvre un choix héroïque s'il reste au moins une carte héroïque à tirer. Lecture seule : aucun tirage.
func paired_bonus_choice() -> bool:
	if phase != "bonus": return false
	if heroic_choice: return true
	return rules_v261 and heroic_bonus_chapter > 0 and wave in heroic_waves() and not _heroic_candidates([],[]).is_empty()

func hv(key: String) -> Variant:
	return (HEROIC_VALUES if rules_v261 else HEROIC_VALUES_V260)[key]

## Nombre de bonus qu'une partie peut prendre : quatre choix ordinaires, plus deux choix héroïques en Héroïque depuis la v0.261 (trois à partir du chapitre 11 depuis la v0.264).
func max_bonuses() -> int:
	return bonus_waves().size()+(heroic_waves().size() if heroic_bonus_chapter > 0 and rules_v261 else 0)
const AURA_RADIUS := 4.2 # plus petit rayon qui garantit un voisin sur chacune des 181 cartes de la campagne (distance maximale entre deux emplacements voisins : 4,12)
const LEGACY_AURA_RADIUS := 3.6
## Formation serrée, Francs-tireurs et Armée variée : valeurs nommées pour le détail des offres (v0.318), règles inchangées.
const TIGHT_REACH := 3.0 # Formation serrée : un autre défenseur à cette distance ou moins
const TIGHT_BONUS := 0.15
const LONE_REACH := 4.2 # Francs-tireurs : aucun autre défenseur à cette distance ou moins
const LONE_BONUS := 0.25
const LONE_RANGE := 0.5
const MIXED_STEP := 0.05 # Armée variée : par type de défenseur déployé
const MIXED_TYPES := 4 # types comptés au plus
## Brûlure des unités à `curse_damage` hors famille du chaman (Pyromancien humain), appliquée depuis la v0.221 (décision du porteur, 16 novembre 2026) ; faux pour rejouer un ancien rapport.
var burn_for_all_curse_units: bool = true
var talent_rules: int = MetaTalents.Expanded.RULES_CURRENT # Jeu de règles des arbres de talents ; un autre jeu sert à rejouer un ancien rapport.
var next_instance_id: int = 0
var curses: Array[Dictionary] = []
var spawn_schedule: Array[Dictionary] = []
var gold: int = INITIAL_GOLD
var fortress_hp: int = INITIAL_HP
var elapsed: float = 0.0
var phase: String = "preparation"
var active: bool:
	get:
		return phase == "combat"
var spawned: int = 0
var killed: int = 0
var escaped: int = 0
var enemies: Array[Dictionary] = []
var defenders: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var damage_events: Array[Dictionary] = [] # Observation des pertes réelles, réservée au rendu.
const WARLORD_TYPE := 49
var elimination_events: Array[Dictionary] = [] # Observation visuelle, sans effet de jeu.
var bought_waves: Dictionary = {} # Vague d'achat de chaque défenseur (instance_id), pour l'unité-pivot ; hors de l'état comparé des rapports.
var event_log: Array[String] = []
var wave_history: Array[Dictionary] = []
var _wave_record: Dictionary = {}
var action_history: Array[Dictionary] = []
var initial_rng_seed: String = ""
var initial_rng_state: String = ""

func _init(enable_synergies: bool = true, definition: Dictionary = {}) -> void:
	var source: Dictionary = Maps.valley() if definition.is_empty() else definition
	map_error = Maps.validation_error(source)
	map_definition = (source if map_error.is_empty() else Maps.valley()).duplicate(true)
	path_points.assign(map_definition.path_points)
	slots.assign(map_definition.slots)
	path_length = map_definition.path_length
	if map_definition.has("routes"): routes = Routes.network_copy(map_definition.routes)
	synergies_enabled = enable_synergies
	rng.randomize()
	reset()

func reset() -> void:
	auxiliary_base_cost = -1
	meta_ranks = MetaTalents.empty_ranks()
	action_history.clear()
	initial_rng_seed = ""
	initial_rng_state = ""
	wave_history.clear()
	_wave_record.clear()
	gold = INITIAL_GOLD
	faction = 0
	next_instance_id = 0
	curses.clear()
	wave = 1
	max_hp = INITIAL_HP
	total_killed = 0
	total_escaped = 0
	arrivals_by_route.clear()
	total_income = 0
	repaired_total = 0
	pact_cut_total = 0
	completed_time = 0.0
	bonuses.clear()
	bonus_offer.clear()
	rerolls_left = REROLLS_PER_RUN
	last_stand_used = false
	gate_wave = -1
	wall_wave = -1
	wall_blocked = 0
	heroic_choice = false
	champion_pulse_next = Champions.PULSE
	_champion_plans.clear()
	spawn_schedule = Campaign.schedule(wave,wave_set_id,extra_groups())
	fortress_hp = INITIAL_HP
	elapsed = 0.0
	phase = "preparation"
	spawned = 0
	killed = 0
	escaped = 0
	wave_arrivals_by_route.clear()
	enemies.clear()
	shots.clear()
	damage_events.clear()
	protection_events.clear()
	explosion_events.clear()
	elimination_events.clear()
	affix_events.clear()
	extra_enemies = 0
	bought_waves.clear()
	event_log.clear()
	defenders.clear()
	for index in range(slots.size()):
		defenders.append({})
	if not map_error.is_empty(): phase = "invalid_map"

func available_types() -> Array[int]:
	var result: Array[int] = []
	result.assign([0,1,2] if faction == 0 else [3,4,5])
	var extra: Dictionary = Shop.for_type(auxiliary_type)
	if not extra.is_empty() and extra.faction == faction: result.append(auxiliary_type)
	if heroic_unit_enabled and difficulty >= 1: result.append(int(Shop.heroic_unit_for(faction).type))
	return result

static func family(type: int) -> int:
	return Shop.family(type)

func configure_auxiliary(value: Variant) -> bool:
	if not (value is int or value is float) or not is_finite(float(value)) or value != floorf(float(value)): return false
	if int(value) != -1 and (Shop.for_type(int(value)).is_empty() or Shop.is_heroic_unit(int(value))): return false
	if not action_history.is_empty() or phase != "preparation" or wave != 1 or gold != INITIAL_GOLD: return false
	auxiliary_type = int(value);auxiliary_base_cost = -1;return true

## Change l'unité de boutique de la mission après le choix de faction, tant que rien n'est acheté ni lancé (décision du porteur, 16 novembre 2026).
## Le rapport enregistre la configuration finale : le rejeu retrouve la même unité dès le départ.
func change_auxiliary(value: Variant) -> bool:
	if not (value is int or value is float) or not is_finite(float(value)) or value != floorf(float(value)): return false
	var type: int = int(value)
	if type != -1 and (Shop.for_type(type).is_empty() or Shop.is_heroic_unit(type) or Shop.for_type(type).faction != faction): return false
	if phase != "preparation" or wave != 1 or spawned != 0 or gold != INITIAL_GOLD or not bonuses.is_empty(): return false
	for kind in action_history:
		if kind.kind != "faction": return false
	for defender in defenders:
		if not defender.is_empty(): return false
	auxiliary_type = type;auxiliary_base_cost = -1;return true

func configure_auxiliary_cost(value: Variant) -> bool:
	if not (value is int or value is float) or not is_finite(float(value)) or value != floorf(float(value)) or value < 1 or value > 1000000: return false
	if auxiliary_type < 0 or not action_history.is_empty() or phase != "preparation" or wave != 1 or gold != INITIAL_GOLD: return false
	auxiliary_base_cost = int(value);return true

func base_recruit_cost(type: int) -> int:
	return auxiliary_base_cost if type == auxiliary_type and auxiliary_base_cost > 0 else int(ROSTER[type].price)

func select_faction(choice: int) -> bool:
	if choice not in [0, 1] or wave != 1 or not bonuses.is_empty() or phase != "preparation" or spawned != 0 or gold != INITIAL_GOLD:
		return false
	if auxiliary_type >= 0 and Shop.for_type(auxiliary_type).get("faction",-1) != choice: return false
	for defender in defenders:
		if not defender.is_empty():
			return false
	faction = choice
	max_hp = INITIAL_HP+MetaTalents.extra_hp(faction,meta_ranks)
	fortress_hp = max_hp
	_record_action("faction",{"faction":choice})
	return true

func _record_action(kind: String, details: Dictionary = {}) -> void:
	var entry: Dictionary = {"sequence":action_history.size()+1,"kind":kind,"wave":wave,"phase":phase,
		"combat_seconds":snappedf(completed_time+elapsed,0.000001),"gold":gold,"fortress_hp":fortress_hp}
	entry.merge(details.duplicate(true))
	action_history.append(entry)

## Limite des PV ennemis : 264 % jusqu'à la v0.231, 400 % depuis le rééquilibrage de la v0.232 (les anciens rapports restent valides).
const MAX_ENEMY_HP_PERCENT := 800 # 400 avant la v0.257 : les PV de l'Héroïque dépassent les 370 % du Normal

static func valid_enemy_hp_percent(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value == floorf(float(value)) and value >= 100 and value <= MAX_ENEMY_HP_PERCENT

## Affixe de combat valide (dictionnaire non vide) : mêmes règles pour l'affixe du biome et pour l'affixe rappelé.
static func valid_affix(value: Variant) -> bool:
	if not value is Dictionary or value.is_empty(): return false
	match value.get("id"):
		"headwinds":
			if value.size() != 2: return false
			var percent: Variant = value.get("cadence_percent")
			if not _whole_number(percent) or percent < 1 or percent > 100: return false
		"eruptions":
			# Intervalle entre deux éruptions, délai d'annonce et durée de désactivation, en secondes de combat.
			if value.size() != 4: return false
			var interval: Variant = value.get("interval");var warning: Variant = value.get("warning");var duration: Variant = value.get("duration")
			if not _whole_number(interval) or not _whole_number(warning) or not _whole_number(duration): return false
			if interval < 8 or interval > 40 or warning < 1 or warning > 4 or duration < 2 or duration > 12 or duration+warning+1 > interval: return false
		"sandstorm":
			# Tempête de sable : portée de tous les défenseurs réduite de `range_percent` % pendant `duration` s, toutes les `interval` s, annoncée `warning` s avant.
			if value.size() != 5: return false
			var s_interval: Variant = value.get("interval");var s_warning: Variant = value.get("warning");var s_duration: Variant = value.get("duration");var s_percent: Variant = value.get("range_percent")
			if not _whole_number(s_interval) or not _whole_number(s_warning) or not _whole_number(s_duration) or not _whole_number(s_percent): return false
			if s_interval < 10 or s_interval > 40 or s_warning < 1 or s_warning > 4 or s_duration < 2 or s_duration > 12 or s_percent < 5 or s_percent > 60 or s_duration+s_warning+1 > s_interval: return false
		"seamist":
			# Brume marine : l'or d'élimination est réduit de `gold_percent` % pendant `duration` s, toutes les `interval` s, annoncée `warning` s avant.
			if value.size() != 5: return false
			var m_interval: Variant = value.get("interval");var m_warning: Variant = value.get("warning");var m_duration: Variant = value.get("duration");var m_percent: Variant = value.get("gold_percent")
			if not _whole_number(m_interval) or not _whole_number(m_warning) or not _whole_number(m_duration) or not _whole_number(m_percent): return false
			if m_interval < 10 or m_interval > 40 or m_warning < 1 or m_warning > 4 or m_duration < 2 or m_duration > 12 or m_percent < 10 or m_percent > 60 or m_duration+m_warning+1 > m_interval: return false
		"rockfall":
			# Éboulement : une entrée est bloquée `duration` s toutes les `interval` s, annoncée `warning` s avant ; les apparitions prévues pendant ce temps passent par l'entrée suivante. Sur une carte à une seule entrée, elles attendent la fin du blocage (décision du porteur, 23 novembre 2026). Auparavant : au moins deux entrées.
			if value.size() != 4: return false
			var r_interval: Variant = value.get("interval");var r_warning: Variant = value.get("warning");var r_duration: Variant = value.get("duration")
			if not _whole_number(r_interval) or not _whole_number(r_warning) or not _whole_number(r_duration): return false
			if r_interval < 10 or r_interval > 40 or r_warning < 1 or r_warning > 4 or r_duration < 2 or r_duration > 12 or r_duration+r_warning+1 > r_interval: return false
		"flood","miasma","alarm","updraft","souldrain":
			if not Campaign.valid_biome_affix(value): return false
		_: return false
	return true

func configure_combat_affix(value: Variant) -> bool:
	if not value is Dictionary or not action_history.is_empty() or phase != "preparation" or wave != 1 or gold != INITIAL_GOLD: return false
	if not value.is_empty() and (not valid_affix(value) or str(value.get("id")) == str(recalled_affix.get("id",""))): return false
	combat_affix = value.duplicate(true)
	return true

## Affixe rappelé (v0.259) : vide, ou un affixe valide différent de celui du biome.
func configure_recalled_affix(value: Variant) -> bool:
	if not value is Dictionary or not action_history.is_empty() or phase != "preparation" or wave != 1 or gold != INITIAL_GOLD: return false
	if not value.is_empty() and (not valid_affix(value) or str(value.get("id")) == str(combat_affix.get("id",""))): return false
	recalled_affix = value.duplicate(true)
	return true

## Attaquants rappelés (v0.259) : groupes `[vague, type, nombre, espacement]` ajoutés après les renforts de la mission.
func configure_recalled_attackers(value: Variant) -> bool:
	if not Recalls.valid_attackers(value) or not action_history.is_empty() or phase != "preparation" or wave != 1 or gold != INITIAL_GOLD: return false
	recalled_attackers = Recalls.normalized_attackers(value);spawn_schedule = Campaign.schedule(wave,wave_set_id,extra_groups());return true

## Groupes ajoutés aux jeux de vagues : renforts de la mission, puis attaquants rappelés.
func extra_groups() -> Array:
	return wave_reinforcements+recalled_attackers

## Affixe actif d'identifiant `id` (celui du biome ou le rappelé), {} sinon. Les deux ne portent jamais le même identifiant.
func affix_of(id: String) -> Dictionary:
	if str(combat_affix.get("id","")) == id: return combat_affix
	if str(recalled_affix.get("id","")) == id and H_SEAL not in bonuses: return recalled_affix # Sceau des anciens (v0.260) : affixe rappelé sans effet
	return {}

## Affixe rappelé encore actif ({} sans rappel ou sous le Sceau des anciens).
func active_recalled_affix() -> Dictionary:
	return {} if H_SEAL in bonuses else recalled_affix

## Décalage de l'affixe `id` en secondes de combat : 0 pour l'affixe du biome, −6 s pour l'affixe rappelé (déclenchements à 6, 18, 30 s pour 12 s).
func affix_shift(id: String) -> float:
	return -Recalls.AFFIX_OFFSET if str(combat_affix.get("id","")) != id and str(recalled_affix.get("id","")) == id else 0.0

## Numéro du déclenchement en cours ou passé de l'affixe `id` à l'instant `time` (0 avant le premier).
func _affix_number(id: String, time: float) -> int:
	return int(floor((time-affix_shift(id)+EPS)/float(affix_of(id).interval)))

func _pulse_count(id: String) -> int:
	return affix_next if str(combat_affix.get("id","")) == id else recall_next

func _advance_pulse(id: String) -> void:
	if str(combat_affix.get("id","")) == id: affix_next += 1
	else: recall_next += 1

## Identifiants des affixes de biome de la v0.245 actifs (affixe du biome puis rappelé).
func biome_affix_ids() -> Array[String]:
	var result: Array[String] = []
	for affix in [combat_affix,active_recalled_affix()]:
		if Campaign.BIOME_AFFIX_IDS.has(str(affix.get("id",""))): result.append(str(affix.id))
	return result

static func _whole_number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value == floorf(float(value))

func affix_description() -> String:
	return describe_affix(combat_affix)

func describe_affix(affix: Dictionary) -> String:
	if Campaign.BIOME_AFFIX_IDS.has(str(affix.get("id",""))): return Campaign.biome_affix_description(affix)
	match affix.get("id",""):
		"headwinds": return "Vents contraires · −%d %% de cadence" % (100-int(affix.cadence_percent))
		"eruptions": return "Éruptions · un défenseur désactivé %d s toutes les %d s" % [int(affix.duration),int(affix.interval)]
		"seamist": return "Brume marine · or d'élimination −%d %% pendant %d s toutes les %d s" % [int(affix.gold_percent),int(affix.duration),int(affix.interval)]
		"rockfall": return "Éboulement · une entrée bloquée %d s toutes les %d s" % [int(affix.duration),int(affix.interval)]
		"sandstorm": return "Tempête de sable · portée −%d %% pendant %d s toutes les %d s" % [int(affix.range_percent),int(affix.duration),int(affix.interval)]
	return ""

func affix_tooltip() -> String:
	return affix_rule(combat_affix)

func affix_rule(affix: Dictionary) -> String:
	if Campaign.BIOME_AFFIX_IDS.has(str(affix.get("id",""))): return Campaign.biome_affix_rule(affix)
	match affix.get("id",""):
		"headwinds": return "Tous les défenseurs attaquent 10 % moins souvent. Les dégâts périodiques déjà appliqués gardent leur rythme."
		"seamist": return "Toutes les %d s de combat, une brume marine réduit de %d %% l'or gagné par élimination pendant %d s (arrondi à l'entier le plus proche, au moins 1 or). Elle est annoncée %d s avant." % [int(affix.interval),int(affix.gold_percent),int(affix.duration),int(affix.warning)]
		"rockfall": return ("Toutes les %d s de combat, un éboulement bloque l'entrée pendant %d s : les ennemis attendent, puis sortent groupés. Il est signalé %d s avant." if routes.size() < 2 else "Toutes les %d s de combat, un éboulement bloque une entrée pendant %d s : les ennemis qui devaient y apparaître passent par l'entrée suivante. L'entrée touchée est signalée %d s avant.") % [int(affix.interval),int(affix.duration),int(affix.warning)]
		"sandstorm": return "Toutes les %d s de combat, une rafale de sable réduit de %d %% la portée de tous les défenseurs pendant %d s. Elle est annoncée %d s avant." % [int(affix.interval),int(affix.range_percent),int(affix.duration),int(affix.warning)]
		"eruptions": return "Toutes les %d s de combat, un défenseur choisi au hasard parmi ceux en place est désactivé pendant %d s : il ne tire plus. Son emplacement est signalé %d s avant. Les dégâts périodiques déjà appliqués continuent." % [int(affix.interval),int(affix.duration),int(affix.warning)]
	return ""

## Affixes de biome de la v0.245 : Crue, Vapeurs toxiques, Cor d'alarme, Courants ascendants, Drain d'âmes. Fonctions du seul temps de combat,
## résolues à leur instant exact : le résultat ne dépend pas du pas de simulation et les rapports se rejouent à l'identique.
const BIOME_PULSE_DISPLAY := 2.0 # Durée du bandeau après une impulsion (Cor d'alarme, Courants ascendants).
const UPDRAFT_MARGIN := 0.1 # Un bond ne dépose jamais un ennemi sur la forteresse.
const SOULDRAIN_RADIUS := 1.5
const MAX_AFFIX_EVENTS := 48

func biome_affix_enabled() -> bool:
	return Campaign.BIOME_AFFIX_IDS.has(str(combat_affix.get("id","")))

func flood_enabled() -> bool:
	return not affix_of("flood").is_empty()

func _biome_window_now(id: String) -> bool:
	var affix: Dictionary = affix_of(id)
	if affix.is_empty(): return false
	var number: int = _affix_number(id,elapsed)
	return number >= 1 and elapsed < affix_shift(id)+float(affix.interval)*number+float(affix.duration)-EPS

func miasma_factor_now() -> float:
	return 1.0-float(affix_of("miasma").damage_percent)/100.0 if _biome_window_now("miasma") else 1.0

func souldrain_active_now() -> bool:
	return _biome_window_now("souldrain")

## État observé par l'interface : {} hors combat, sinon l'avertissement ("warning") ou l'effet en cours ("active").
## `id` vide : l'affixe de biome du biome (v0.245) ; sinon l'affixe de biome `id`, rappelé compris (v0.259).
func biome_affix_status(id: String = "") -> Dictionary:
	if id.is_empty(): id = str(combat_affix.get("id",""))
	var affix: Dictionary = affix_of(id)
	if not Campaign.BIOME_AFFIX_IDS.has(id) or affix.is_empty() or not active: return {}
	var shift: float = affix_shift(id)
	var interval: float = float(affix.interval)
	var length: float = float(affix.get("duration",BIOME_PULSE_DISPLAY))
	var number: int = _affix_number(id,elapsed)
	if number >= 1 and elapsed < shift+interval*number+length-EPS:
		return {"state":"active","number":number,"remaining":shift+interval*number+length-elapsed}
	var upcoming: int = number+1
	if elapsed >= shift+interval*upcoming-float(affix.warning)-EPS:
		return {"state":"warning","number":upcoming,"remaining":shift+interval*upcoming-elapsed}
	return {}

func _affix_event(event: Dictionary) -> void:
	event.time = elapsed
	affix_events.append(event)
	while affix_events.size() > MAX_AFFIX_EVENTS: affix_events.pop_front()

func _flood_rate() -> float:
	return float(affix_of("flood").speed_percent)/100.0

func _flood_end() -> float:
	return flood_start+float(affix_of("flood").duration)

## Fin de crue : l'avance gagnée est reportée dans le retard de chaque ennemi, comme la fin d'un ralentissement.
func _end_flood() -> void:
	if flood_start < 0.0 or _flood_end() > elapsed+EPS: return
	var end: float = _flood_end()
	for enemy in enemies:
		var from: float = maxf(flood_start,float(enemy.spawn_time))
		if end > from: enemy.delay = float(enemy.get("delay",0.0))-_flood_rate()*(end-from)
	event_log.append("%.9f crue %d fin" % [elapsed,_pulse_count("flood")+1])
	flood_start = -1.0
	_advance_pulse("flood")

## Instant où l'ennemi atteint la distance `d` avec une crue, un ralentissement ou une poussée en cours : courbe affine par morceaux.
func _time_piecewise(enemy: Dictionary, d: float) -> float:
	var target: float = d/float(enemy.get("speed",1.0))+float(enemy.spawn_time)+float(enemy.get("delay",0.0))
	var flooded: bool = flood_start >= 0.0
	var flood_from: float = maxf(flood_start,float(enemy.spawn_time)) if flooded else INF
	var flood_to: float = _flood_end() if flooded else INF
	var flood_rate: float = _flood_rate() if flooded else 0.0
	var slow_from: float = float(enemy.get("slow_start",INF))
	var slow_to: float = float(enemy.get("slow_until",INF))
	var boost_from: float = float(enemy.get("boost_start",INF))
	var boost_to: float = float(enemy.get("boost_until",INF))
	var boost_rate: float = float(enemy.get("boost_rate",0.0))
	var points: Array[float] = []
	if flooded: points.append_array([flood_from,flood_to])
	if enemy.has("slow_until"): points.append_array([slow_from,slow_to])
	if enemy.has("boost_until"): points.append_array([boost_from,boost_to])
	if points.is_empty(): return target
	points.sort()
	var previous: float = points[0]
	if target <= previous: return target
	var value: float = previous
	for index in range(1,points.size()):
		var point: float = points[index]
		var middle: float = (previous+point)*0.5
		var slope: float = 1.0-((1.0-SLOW_FACTOR) if middle >= slow_from and middle < slow_to else 0.0)+(flood_rate if middle >= flood_from and middle < flood_to else 0.0)+(boost_rate if middle >= boost_from and middle < boost_to else 0.0)
		var reached: float = value+slope*(point-previous)
		if target <= reached and slope > 0.0: return previous+(target-value)/slope
		value = reached
		previous = point
	return previous+target-value

## Fin d'une poussée (charge du bouquetin, scorpion dans la tempête) : l'avance gagnée est reportée dans le retard, comme à la fin d'une crue.
func _end_boosts() -> void:
	for enemy in enemies:
		if enemy.has("boost_until") and float(enemy.boost_until) <= elapsed+EPS:
			enemy.delay = float(enemy.get("delay",0.0))-float(enemy.boost_rate)*(float(enemy.boost_until)-float(enemy.boost_start))
			enemy.erase("boost_start");enemy.erase("boost_until");enemy.erase("boost_rate")

## Scorpion des dunes : deux fois plus rapide pendant une rafale de la Tempête de sable, y compris s'il apparaît pendant celle-ci.
func _boost_scorpions_in_storm() -> void:
	if not storm_active_now(): return
	var number: int = _affix_number("sandstorm",elapsed)
	for enemy in enemies:
		if int(enemy.get("type",1)) != Attackers.SCORPION or enemy.has("boost_until"): continue
		enemy.boost_start = maxf(storm_start_time(number),float(enemy.spawn_time))
		enemy.boost_until = storm_start_time(number)+float(affix_of("sandstorm").duration)
		enemy.boost_rate = Attackers.STORM_RATE

## Début de crue et impulsions (bouclier du cor, bond des courants ascendants).
func _biome_affix_pulses() -> void:
	for id in biome_affix_ids(): _biome_pulses_for(id)

func _biome_pulses_for(id: String) -> void:
	var affix: Dictionary = affix_of(id)
	var interval: float = float(affix.interval)
	var shift: float = affix_shift(id)
	if id == "flood":
		if flood_start < 0.0 and shift+interval*(_pulse_count(id)+1) <= elapsed+EPS:
			flood_start = shift+interval*(_pulse_count(id)+1)
			event_log.append("%.9f crue %d début" % [elapsed,_pulse_count(id)+1])
		return
	if id != "alarm" and id != "updraft": return
	while shift+interval*(_pulse_count(id)+1) <= elapsed+EPS:
		for enemy in enemies:
			if id == "alarm":
				enemy.shield = maxf(float(enemy.get("shield",0.0)),float(enemy.max_hp)*float(affix.shield_percent)/100.0)
				_affix_event({"kind":"alarm","at":enemy_position(enemy),"enemy_id":enemy.id})
			else:
				var hop: float = minf(float(affix.tiles),maxf(0.0,enemy_route_length(enemy)-float(enemy.distance)-UPDRAFT_MARGIN))
				if hop <= 0.0: continue
				var from: Vector2 = enemy_position(enemy)
				var from_distance: float = float(enemy.distance)
				enemy.delay = float(enemy.get("delay",0.0))-hop/float(enemy.speed)
				enemy.distance = distance_at(enemy,elapsed)
				_affix_event({"kind":"updraft","from":from,"to":enemy_position(enemy),"enemy_id":enemy.id,"from_distance":from_distance,"hop":hop}) # v0.282 : de quoi dessiner le bond, rien de plus
		event_log.append("%.9f %s %d" % [elapsed,"cor" if id == "alarm" else "courant",_pulse_count(id)+1])
		_advance_pulse(id)

## Bouclier du cor d'alarme : absorbe les dégâts avant les PV ; les crédits de dégâts ne comptent que ce qui a touché les PV.
func _absorb_shields(damage: Dictionary, hits: Array) -> Dictionary:
	var ratios: Dictionary = {}
	var result: Dictionary = damage.duplicate()
	for enemy in enemies:
		var incoming: float = float(damage.get(enemy.id,0.0))
		var shield: float = float(enemy.get("shield",0.0))
		if incoming <= 0.0 or shield <= 0.0: continue
		var absorbed: float = minf(shield,incoming)
		enemy.shield = shield-absorbed
		if float(enemy.shield) <= EPS: _break_shield(enemy)
		result[enemy.id] = incoming-absorbed
		ratios[enemy.id] = (incoming-absorbed)/incoming
	if ratios.is_empty(): return {"damage":damage,"hits":hits}
	var kept: Array = []
	for hit in hits:
		var copy: Dictionary = hit.duplicate()
		if ratios.has(hit.enemy_id): copy.amount = float(hit.amount)*float(ratios[hit.enemy_id])
		kept.append(copy)
	return {"damage":result,"hits":kept}

## Bouclier épuisé (cor d'alarme ou champion Bouclier) : retiré, et signalé à la vue pour l'éclat de rupture (v0.265, rendu seulement).
func _break_shield(enemy: Dictionary) -> void:
	enemy.erase("shield")
	_affix_event({"kind":"shield_break","at":enemy_position(enemy),"enemy_id":enemy.id})

## Dégâts d'une explosion en chaîne après Vapeurs toxiques et bouclier.
func _mitigated(enemy: Dictionary, amount: float) -> float:
	var result: float = amount*miasma_factor_now()
	var shield: float = float(enemy.get("shield",0.0))
	if shield > 0.0 and H_PIERCE not in bonuses:
		var absorbed: float = minf(shield,result)
		enemy.shield = shield-absorbed
		if float(enemy.shield) <= EPS: _break_shield(enemy)
		result -= absorbed
	return result

## Drain d'âmes : pendant la fenêtre, chaque ennemi éliminé soigne ses voisins proches (boss exclus).
func _drain_souls(before: Array, after: Array) -> void:
	if not souldrain_active_now(): return
	var alive: Dictionary = {}
	for enemy in after: alive[enemy.id] = true
	for dead in before:
		if alive.has(dead.id): continue
		for enemy in after:
			if int(enemy.get("type",1)) == 7 or float(enemy.hp) >= float(enemy.max_hp): continue
			if enemy_separation_squared(dead,enemy) > SOULDRAIN_RADIUS*SOULDRAIN_RADIUS: continue
			enemy.hp = minf(float(enemy.max_hp),float(enemy.hp)+float(enemy.max_hp)*float(affix_of("souldrain").heal_percent)/100.0)
			_affix_event({"kind":"soul","from":enemy_position(dead),"to":enemy_position(enemy),"source_id":dead.id,"target_id":enemy.id})

func mist_enabled() -> bool:
	return not affix_of("seamist").is_empty()

## Instant de la vague (secondes de combat) où la brume numéro `number` (à partir de 1) se lève.
func mist_start_time(number: int) -> float:
	return affix_shift("seamist")+float(affix_of("seamist").interval)*number

func mist_active_now() -> bool:
	if not mist_enabled(): return false
	var number: int = _affix_number("seamist",elapsed)
	return number >= 1 and elapsed < mist_start_time(number)+float(affix_of("seamist").duration)-EPS

## Or d'une élimination à l'instant courant : réduit pendant la brume, arrondi à l'entier le plus proche, au moins 1 or.
func kill_reward(base: int) -> int:
	if not mist_active_now(): return base
	return maxi(1,roundi(float(base)*(100.0-float(affix_of("seamist").gold_percent))/100.0))

## État observé par l'interface : {} hors combat, sinon l'avertissement ("warning") ou la brume en cours ("active").
func mist_status() -> Dictionary:
	if not mist_enabled() or not active: return {}
	var affix: Dictionary = affix_of("seamist")
	var number: int = _affix_number("seamist",elapsed)
	if number >= 1 and elapsed < mist_start_time(number)+float(affix.duration)-EPS:
		return {"state":"active","number":number,"remaining":mist_start_time(number)+float(affix.duration)-elapsed}
	var upcoming: int = number+1
	if elapsed >= mist_start_time(upcoming)-float(affix.warning)-EPS:
		return {"state":"warning","number":upcoming,"remaining":mist_start_time(upcoming)-elapsed}
	return {}

func rockfall_enabled() -> bool:
	return not affix_of("rockfall").is_empty()

## Instant de la vague (secondes de combat) où l'éboulement numéro `number` (à partir de 1) bloque son entrée.
func rockfall_time(number: int) -> float:
	return affix_shift("rockfall")+float(affix_of("rockfall").interval)*number

## Entrée bloquée à l'instant `time` de la vague `wave_number` ("" si aucune) : l'éboulement n tombe sur l'entrée (n + vague) modulo le nombre d'entrées.
func rockfall_blocked_route(time: float, wave_number: int) -> String:
	if not rockfall_enabled() or routes.size() < 2: return ""
	var number: int = _affix_number("rockfall",time)
	if number < 1 or time >= rockfall_time(number)+float(affix_of("rockfall").duration)-EPS: return ""
	return str(routes[(number+wave_number)%routes.size()].id)

func _rockfall_route_id(number: int) -> String:
	return "" if routes.is_empty() else str(routes[(number+wave)%routes.size()].id)

## Éboulement sur une carte à une seule entrée (décision du porteur, 23 novembre 2026) : les apparitions prévues pendant un blocage attendent sa fin, puis
## sortent groupées, espacées de `rockfall_hold_gap` secondes (réglage de prototype à confirmer). L'ordre des ennemis ne change pas.
## Écart porté de 0,3 à 0,6 s en v0.251 (décision du porteur du 24 novembre 2026) : deux ours retenus se lisaient comme un seul. Les rapports plus anciens se rejouent à 0,3 s.
const ROCKFALL_HOLD_GAP := 0.6
const ROCKFALL_HOLD_GAP_V244 := 0.3
var rockfall_hold_gap: float = ROCKFALL_HOLD_GAP

static func rockfall_held_times(times: Array, interval: float, duration: float, gap: float = ROCKFALL_HOLD_GAP, shift: float = 0.0) -> Array[float]:
	var result: Array[float] = []
	var last: float = -INF
	var holding: bool = false
	for value in times:
		var time: float = float(value)
		var pushed: bool = holding and time < last+gap
		if pushed: time = last+gap
		var number: int = int(floor((time-shift+EPS)/interval))
		var blocked: bool = number >= 1 and time < shift+interval*number+duration-EPS
		if blocked: time = shift+interval*number+duration
		holding = blocked or pushed
		result.append(time)
		last = time
	return result

func _hold_spawns_for_rockfall() -> void:
	if not rockfall_enabled() or routes.size() >= 2: return
	var held: Array[float] = rockfall_held_times(spawn_schedule.map(func(entry: Dictionary) -> float: return float(entry.time)),float(affix_of("rockfall").interval),float(affix_of("rockfall").duration),rockfall_hold_gap,affix_shift("rockfall"))
	for index in range(spawn_schedule.size()): spawn_schedule[index].time = held[index]

## État observé par l'interface : {} hors combat, sinon l'avertissement ("warning") ou le blocage en cours ("active") avec l'entrée touchée.
func rockfall_status() -> Dictionary:
	if not rockfall_enabled() or not active: return {}
	var affix: Dictionary = affix_of("rockfall")
	var number: int = _affix_number("rockfall",elapsed)
	if number >= 1 and elapsed < rockfall_time(number)+float(affix.duration)-EPS:
		return {"state":"active","number":number,"route_id":_rockfall_route_id(number),"remaining":rockfall_time(number)+float(affix.duration)-elapsed}
	var upcoming: int = number+1
	if elapsed >= rockfall_time(upcoming)-float(affix.warning)-EPS:
		return {"state":"warning","number":upcoming,"route_id":_rockfall_route_id(upcoming),"remaining":rockfall_time(upcoming)-elapsed}
	return {}

func eruption_enabled() -> bool:
	return not affix_of("eruptions").is_empty()

## Tempête de sable (affixe) : rafales régulières qui réduisent la portée de tous les défenseurs.
func storm_enabled() -> bool:
	return not affix_of("sandstorm").is_empty()

func storm_start_time(number: int) -> float:
	return affix_shift("sandstorm")+float(affix_of("sandstorm").interval)*number

## Frontières de rafale : indice 2k = début de la rafale k+1, 2k+1 = sa fin.
func storm_boundary_time(index: int) -> float:
	var number: int = index/2+1
	return storm_start_time(number)+(float(affix_of("sandstorm").duration) if index%2 == 1 else 0.0)

## Vrai pendant une rafale (instant de combat courant) ; la portée est alors réduite.
func storm_active_now() -> bool:
	if not storm_enabled(): return false
	var number: int = _affix_number("sandstorm",elapsed)
	return number >= 1 and elapsed < storm_start_time(number)+float(affix_of("sandstorm").duration)-EPS

## Coefficient de portée en vigueur : 1 hors rafale, 1 − pourcentage pendant la rafale.
func range_factor_now() -> float:
	return 1.0-float(affix_of("sandstorm").range_percent)/100.0 if storm_active_now() else 1.0

## État observé par l'interface : {} hors combat, sinon l'avertissement ("warning") ou la rafale en cours ("active").
func storm_status() -> Dictionary:
	if not storm_enabled() or not active: return {}
	var affix: Dictionary = affix_of("sandstorm")
	var number: int = _affix_number("sandstorm",elapsed)
	if number >= 1 and elapsed < storm_start_time(number)+float(affix.duration)-EPS:
		return {"state":"active","number":number,"remaining":storm_start_time(number)+float(affix.duration)-elapsed}
	var upcoming: int = number+1
	if elapsed >= storm_start_time(upcoming)-float(affix.warning)-EPS:
		return {"state":"warning","number":upcoming,"remaining":storm_start_time(upcoming)-elapsed}
	return {}

## Instant de la vague (secondes de combat) où l'éruption numéro `number` désactive son défenseur.
func eruption_time(number: int) -> float:
	return affix_shift("eruptions")+float(affix_of("eruptions").interval)*number

# Tirage déterministe, sans toucher au générateur du combat : mêmes éruptions quel que soit le pas de temps et au rejeu.
func _eruption_roll(number: int) -> int:
	var value: int = posmod(int(initial_rng_seed),2147483629)+wave*7919+number*104729
	for round in range(3):
		value = ((value >> 16) ^ value)*73244475 & 0xFFFFFFFF
	return (value >> 16) ^ value

## Emplacement frappé par l'éruption `number` : un défenseur en place, tiré au sort ; -1 sans défenseur.
func eruption_slot(number: int) -> int:
	var occupied: Array[int] = []
	for slot in range(defenders.size()):
		if not defenders[slot].is_empty(): occupied.append(slot)
	return -1 if occupied.is_empty() else occupied[_eruption_roll(number)%occupied.size()]

## État observé par l'interface : {} hors combat, sinon l'éruption annoncée ("warning") ou en cours ("active").
func eruption_status() -> Dictionary:
	if not eruption_enabled() or not active: return {}
	var affix: Dictionary = affix_of("eruptions")
	var interval: float = float(affix.interval)
	var number: int = int(floor((elapsed-affix_shift("eruptions"))/interval+EPS))
	if number >= 1 and elapsed < eruption_time(number)+float(affix.duration)-EPS:
		var struck: int = eruption_slot(number)
		if struck >= 0: return {"slot":struck,"state":"active","number":number,"remaining":eruption_time(number)+float(affix.duration)-elapsed}
	var upcoming: int = number+1
	if elapsed >= eruption_time(upcoming)-float(affix.warning)-EPS:
		var announced: int = eruption_slot(upcoming)
		if announced >= 0: return {"slot":announced,"state":"warning","number":upcoming,"remaining":eruption_time(upcoming)-elapsed}
	return {}

func configure_enemy_hp(value: Variant) -> bool:
	if not valid_enemy_hp_percent(value) or not action_history.is_empty() or phase != "preparation" or gold != INITIAL_GOLD: return false
	enemy_hp_percent = int(value);return true

func configure_wave_set(value: Variant) -> bool:
	if not Banks.valid_set(value) or not action_history.is_empty() or phase != "preparation" or wave != 1 or gold != INITIAL_GOLD: return false
	wave_set_id = value;spawn_schedule = Campaign.schedule(wave,wave_set_id,extra_groups());return true

func configure_heroic_upgrades(value: Variant) -> bool:
	if not value is Array or difficulty < 1 or not action_history.is_empty() or phase != "preparation" or wave != 1 or gold != INITIAL_GOLD: return false
	var types: Array[int] = []
	for item in value:
		if not (item is int or item is float) or float(item) != floorf(float(item)) or Shop.for_type(int(item)).is_empty() or Shop.is_heroic_unit(int(item)) or int(item) in types: return false
		types.append(int(item))
	types.sort();heroic_upgrades = types;return true

func configure_heroic_unit(value: Variant) -> bool:
	if not value is bool or (value and difficulty < 1) or not action_history.is_empty() or phase != "preparation" or wave != 1 or gold != INITIAL_GOLD: return false
	heroic_unit_enabled = value;return true

func heroic_upgrade_bonus(type: int) -> float:
	return HEROIC_UPGRADE_BONUS if difficulty >= 1 and type in heroic_upgrades else 0.0

func configure_difficulty(value: Variant) -> bool:
	if not (value is int or value is float) or float(value) != floorf(float(value)) or int(value) < 0 or int(value) > 2 or not action_history.is_empty() or phase != "preparation" or wave != 1 or gold != INITIAL_GOLD: return false
	difficulty = int(value);return true

## Bonus héroïques (v0.260) : 0 hors Héroïque, sinon le chapitre de la mission (1 à 20), qui fixe les bonus héroïques proposables.
func configure_heroic_bonuses(chapter: Variant) -> bool:
	if not (chapter is int or chapter is float) or float(chapter) != floorf(float(chapter)) or int(chapter) < 0 or int(chapter) > 20: return false
	if not action_history.is_empty() or phase != "preparation" or wave != 1 or gold != INITIAL_GOLD: return false
	heroic_bonus_chapter = int(chapter);return true

func configure_champions(chapter: Variant) -> bool:
	if not (chapter is int or chapter is float) or float(chapter) != floorf(float(chapter)) or int(chapter) < 0 or int(chapter) > 20 or not action_history.is_empty() or phase != "preparation" or wave != 1 or gold != INITIAL_GOLD: return false
	champion_chapter = int(chapter);return true

func configure_wave_reinforcements(value: Variant) -> bool:
	if not Campaign.valid_reinforcements(value) or not action_history.is_empty() or phase != "preparation" or wave != 1 or gold != INITIAL_GOLD: return false
	wave_reinforcements = Campaign.normalized_reinforcements(value);spawn_schedule = Campaign.schedule(wave,wave_set_id,extra_groups());return true

static func enemy_definition(type: int) -> Dictionary:
	return Banks.GUARD if type == Banks.GUARD_TYPE else Drowned.DEFINITION if type == Drowned.TYPE else Garrison.DEFINITION if type == Garrison.TYPE else Eagle.DEFINITION if type == Eagle.TYPE else Revenant.DEFINITION if type == Revenant.TYPE else Attackers.DEFINITIONS[type] if Attackers.DEFINITIONS.has(type) else ENEMY_TYPES[type]

static func scaled_enemy_hp(type: int, percent: int = 100) -> float:
	return float(enemy_definition(type).hp) if percent == 100 else float(enemy_definition(type).hp)*(float(percent)/100.0)

static func make_enemy(id: int, type: int, spawn_time: float, defending_faction: int = -1, hp_percent: int = 100) -> Dictionary:
	var definition: Dictionary = enemy_definition(type)
	var enemy: Dictionary = {"id": id, "type": type, "spawn_time": spawn_time, "distance": 0.0,
		"hp": scaled_enemy_hp(type,hp_percent), "max_hp": scaled_enemy_hp(type,hp_percent), "speed": definition.speed,
		"fortress_damage": definition.fortress_damage, "reward": definition.reward}
	if defending_faction != -1:
		var identity: Dictionary = Enemies.for_profile(type,defending_faction)
		if identity.is_empty(): return {}
		enemy.merge({"identity_id":identity.id,"name":identity.name,"origin":identity.origin})
	return enemy

static func wave_forecast(number: int, defending_faction: int = -1, hp_percent: int = 100, set_id: String = "ford", reinforcements: Array = [], recalled: Array = []) -> Dictionary:
	if not Banks.valid_set(set_id) or not Campaign.valid_reinforcements(reinforcements) or not Recalls.valid_attackers(recalled): return {}
	reinforcements = reinforcements+recalled
	if number < 1 or number > Campaign.WAVES.size() or not valid_enemy_hp_percent(hp_percent): return {}
	if defending_faction != -1 and defending_faction not in [0,1]: return {}
	var schedule: Array[Dictionary] = Campaign.schedule(number,set_id,reinforcements)
	var groups: Array[Dictionary] = []
	var offset: int = 0
	var income: int = 0
	for source in Campaign.groups_for(number,set_id,reinforcements):
		var type: int = source[0]
		var count: int = source[1]
		var enemy: Dictionary = enemy_definition(type)
		groups.append({"type":type,"count":count,"name":enemy.name,"hp":scaled_enemy_hp(type,hp_percent),"fortress_damage":enemy.fortress_damage,"reward":enemy.reward,"interval":source[2],"first_at":schedule[offset].time,"last_at":schedule[offset+count-1].time})
		if defending_faction != -1:
			var identity: Dictionary = Enemies.for_profile(type,defending_faction)
			groups[-1].merge({"name":identity.name,"identity_id":identity.id,"origin":identity.origin},true)
		income += count*enemy.reward
		offset += count
	return {"wave":number,"groups":groups,"total":schedule.size(),"income":income}

func spawn_route_id(index: int, entry: Dictionary, forecast_wave: int = -1) -> String:
	if routes.is_empty(): return ""
	if entry.has("route_id"): return str(entry.route_id)
	var number := wave if forecast_wave < 0 else forecast_wave
	var route_index := index%routes.size()
	if number > 1 and map_definition.get("route_pattern") == "alternating_pressure":
		var preferred := number%2
		route_index = 1-preferred if index%3 == 2 else preferred
	if rockfall_enabled() and entry.has("time") and routes[route_index].id == rockfall_blocked_route(float(entry.time),number): route_index = (route_index+1)%routes.size()
	return routes[route_index].id

func forecast_for_routes(number: int) -> Dictionary:
	var data: Dictionary = wave_forecast(number,faction,enemy_hp_percent,wave_set_id,wave_reinforcements,recalled_attackers)
	if not data.is_empty() and rockfall_enabled() and routes.size() < 2: # Une seule entrée : la prévision annonce les sorties retardées par l'éboulement.
		var held: Array[float] = rockfall_held_times(Campaign.schedule(number,wave_set_id,extra_groups()).map(func(entry: Dictionary) -> float: return float(entry.time)),float(affix_of("rockfall").interval),float(affix_of("rockfall").duration),rockfall_hold_gap,affix_shift("rockfall"))
		var first: int = 0
		for group in data.groups:
			group.first_at = held[first];group.last_at = held[first+int(group.count)-1]
			first += int(group.count)
	if data.is_empty() or routes.is_empty(): return data
	var indices: Dictionary = {}
	data.entries = []
	for index in range(routes.size()):
		indices[routes[index].id] = index
		data.entries.append({"route_id":routes[index].id,"number":index+1,"count":0,"first_at":-1.0,"last_at":-1.0})
	var schedule: Array[Dictionary] = Campaign.schedule(number,wave_set_id,extra_groups())
	var offset: int = 0
	for group in data.groups:
		var allocations: Array[Dictionary] = []
		for entry in data.entries:
			allocations.append({"route_id":entry.route_id,"number":entry.number,"count":0,"first_at":-1.0,"last_at":-1.0})
		for index in range(offset,offset+group.count):
			var route_id: String = spawn_route_id(index,schedule[index],number)
			if not indices.has(route_id): return {}
			for allocation in [data.entries[indices[route_id]],allocations[indices[route_id]]]:
				if allocation.count==0: allocation.first_at=schedule[index].time
				allocation.count+=1
				allocation.last_at=schedule[index].time
		group.entries=allocations.filter(func(entry: Dictionary)->bool:return entry.count>0)
		offset+=group.count
	return data

func can_build() -> bool:
	return phase == "preparation" or phase == "finished"

func count_type(type: int) -> int:
	var count: int = 0
	for defender in defenders:
		if not defender.is_empty() and defender.type == type:
			count += 1
	return count

func purchase_error(slot: int, type: int) -> String:
	if not can_build():
		return "Achats possibles uniquement entre les vagues."
	if slot < 0 or slot >= slots.size():
		return "Sélectionnez un emplacement."
	if type < 0 or type >= ROSTER.size():
		return "Défenseur inconnu."
	if type not in available_types():
		if Shop.for_type(type).get("faction",-1) == faction: return "Cette alternative n’a pas été choisie pour la mission."
		return "Ce défenseur appartient à l’autre faction."
	if not defenders[slot].is_empty():
		return "Cet emplacement est occupé."
	if Shop.is_heroic_unit(type) and count_type(type) >= 1:
		return "Une seule unité héroïque par mission."
	if count_type(type) >= MAX_COPIES:
		return "Deux exemplaires de ce type sont déjà déployés."
	if gold < purchase_cost(type):
		return "Or insuffisant."
	return ""

func buy(slot: int, type: int) -> bool:
	if not purchase_error(slot, type).is_empty():
		return false
	var stats: Dictionary = ROSTER[type]
	defenders[slot] = {"instance_id": next_instance_id, "type": type, "level": 1, "branch": -1, "paid": purchase_cost(type), "ready_at": 0.0,
		"windows": coverage_windows(slots[slot], stats.range, path_points)}
	bought_waves[defenders[slot].instance_id] = wave
	next_instance_id += 1
	gold -= purchase_cost(type)
	_refresh_windows()
	_record_action("buy",{"slot":slot,"type":type,"instance_id":defenders[slot].instance_id,"cost":defenders[slot].paid})
	return true

## `before` : 276, 277 ou 356 pour les valeurs de boutique d'avant cette version, 0 pour celles du jour (voir `rules_v276`, `rules_v277`, `rules_v356` et `Shop.values_before`).
static func stats_for(type: int, level: int = 1, branch: int = -1, before: int = 0) -> Dictionary:
	var stats: Dictionary = ROSTER[type].duplicate(true)
	var old: Dictionary = Shop.values_before(type,before)
	if not old.is_empty(): stats.merge(old.stats,true)
	var multiplier: float = Progression.DAMAGE_MULTIPLIERS[level - 1]
	stats.damage *= multiplier
	stats.secondary_damage = stats.get("secondary_damage", 0.0) * multiplier
	stats.curse_damage = stats.get("curse_damage", 0.0) * multiplier
	stats.secondary_cap = stats.get("secondary_cap", 0)
	stats.radius = stats.get("radius", 1.0)
	stats.branch_name = ""
	if level == 4 and branch in [0, 1] and (type < 6 or Shop.BRANCHES.has(type)): # unités héroïques (v0.269) : sans spécialisation
		var specialization: Dictionary = Progression.BRANCHES[type * 2 + branch] if type < 6 else Shop.BRANCHES[type][branch]
		for key in specialization:
			if key == "name":
				stats.branch_name = specialization.name
			else:
				stats[key] = specialization[key]
		if not old.is_empty(): stats.merge(old.branches[branch],true)
	return stats

func synergy_partners(slot: int, rule: Dictionary, branch_override: int = -1, candidate: Dictionary = {}) -> Array[int]:
	var partners: Array[int] = []
	if not synergies_enabled or slot < 0 or slot >= defenders.size(): return partners
	var unit: Dictionary = defenders[slot] if candidate.is_empty() else candidate
	if unit.is_empty(): return partners
	var side: int = rule.types.find(family(unit.type))
	if side < 0: return partners
	var specialised: bool = rule.has("branches")
	var level: int = 4 if branch_override >= 0 else unit.level
	var branch: int = branch_override if branch_override >= 0 else unit.branch
	if specialised and (level != 4 or branch != rule.branches[side]): return partners
	for other_slot in range(defenders.size()):
		var partner: Dictionary = defenders[other_slot]
		if other_slot == slot or partner.is_empty() or family(partner.type) != rule.types[1-side]: continue
		if specialised:
			if partner.level != 4 or partner.branch != rule.branches[1-side]: continue
		elif slots[slot].distance_squared_to(slots[other_slot]) > 25.0: continue
		partners.append(other_slot)
	return partners

func synergy_effects(slot: int, branch_override: int = -1, candidate: Dictionary = {}) -> Dictionary:
	var result: Dictionary = {"direct":0.0,"secondary":0.0,"curse":0.0,"range":0.0,"codes":[]}
	for rule in Campaign.PROXIMITY + Campaign.SPECIALISATIONS:
		if synergy_partners(slot, rule, branch_override, candidate).is_empty(): continue
		var side: int = rule.types.find(family((defenders[slot] if candidate.is_empty() else candidate).type))
		for i in range(4):
			result[["direct","secondary","curse","range"][i]] += rule.effects[side][i]
		result.codes.append(rule.code) # Un même code une seule fois, même avec plusieurs partenaires.
	return result

func purchase_preview_stats(slot: int, type: int) -> Dictionary:
	# Requête seule : ni recrutement, ni paiement, ni changement des unités ou du générateur.
	if slot < 0 or slot >= defenders.size() or not defenders[slot].is_empty() or type not in available_types(): return {}
	return get_stats(slot, -1, {"type":type,"level":1,"branch":-1})

func upgrade_preview_stats(slot: int, branch: int = -1) -> Dictionary:
	if slot < 0 or slot >= defenders.size() or defenders[slot].is_empty(): return {}
	if defenders[slot].type not in available_types(): return {}
	var candidate: Dictionary = defenders[slot].duplicate(true)
	if candidate.level >= 4 or (candidate.level == 3 and branch not in [0,1]) or (candidate.level < 3 and branch != -1): return {}
	candidate.level += 1
	if candidate.level == 4: candidate.branch = branch
	return get_stats(slot, -1, candidate)

func get_stats(slot: int, branch_override: int = -1, candidate: Dictionary = {}) -> Dictionary:
	return _stats_with_bonuses(slot,branch_override,candidate,bonuses)

func _stats_with_bonuses(slot: int, branch_override: int, candidate: Dictionary, active_bonuses: Array) -> Dictionary:
	if slot < 0 or slot >= defenders.size(): return {}
	var defender: Dictionary = defenders[slot] if candidate.is_empty() else candidate
	if defender.is_empty(): return {}
	var level: int = 4 if branch_override >= 0 else defender.get("level",1)
	var stats: Dictionary = stats_for(defender.type,level,branch_override if branch_override >= 0 else defender.get("branch",-1),276 if not rules_v276 else 277 if not rules_v277 else 0 if rules_v356 else 356)
	stats.price = base_recruit_cost(defender.type)
	var synergy: Dictionary = synergy_effects(slot,branch_override,candidate)
	var meta: Dictionary = MetaTalents.effects(faction,meta_ranks,defender.type,talent_rules)
	# Dégâts sur la durée du Pyromancien : ils progressent avec les talents d'explosion du Mage (v0.222).
	if rules_v222 and float(meta.curse) == 0.0 and family(defender.type) == 2 and float(ROSTER[defender.type].get("curse_damage",0.0)) > 0.0: meta.curse = float(meta.secondary)
	var extra_bonus: Dictionary = _extra_bonus_effects(slot,defender,level,active_bonuses)
	var common: float = (0.10 if 0 in active_bonuses else 0.0) + (0.15 if 6 in active_bonuses and level <= 2 else 0.0) + _veterans_bonus(level,active_bonuses) + guardian_aura(slot,active_bonuses) + pivot_bonus(defender) + float(extra_bonus.common) + heroic_upgrade_bonus(int(defender.type))
	stats.reference_damage = stats.damage
	stats.reference_secondary = stats.secondary_damage
	stats.reference_curse = stats.curse_damage
	# Éclats meurtriers (R-04) : +20 % aux dégâts secondaires du mage, des haches et du sapeur ; version Horde v0.271 : +30 % aux secondaires et +10 % aux impacts des haches et du sapeur.
	var shards: bool = 3 in active_bonuses and family(defender.type) in [2,3,4]
	stats.direct_bonus = common + synergy.direct + meta.direct + (0.15 if 5 in active_bonuses else 0.0) + (HORDE_SHARDS_DIRECT if shards and _horde_v271() else 0.0)
	stats.secondary_bonus = common + synergy.secondary + meta.secondary + ((HORDE_SHARDS_SECONDARY if _horde_v271() else 0.20) if shards else 0.0) + float(extra_bonus.secondary)
	stats.curse_bonus = common + synergy.curse + meta.curse + float(extra_bonus.curse)
	stats.damage = stats.reference_damage * (1.0+stats.direct_bonus)
	stats.secondary_damage = stats.reference_secondary * (1.0+stats.secondary_bonus)
	stats.curse_damage = stats.reference_curse * (1.0+stats.curse_bonus)
	stats.range += synergy.range + meta.range + (0.5 if 2 in active_bonuses else 0.0)
	if 1 in active_bonuses and (family(defender.type) != 5 or (rules_v222 and defender.type >= 6)): stats.interval /= 1.08 if rules_v254 else 1.12 # v0.254 : +8 % (+12 % avant) ; v0.222 : les alternatives de boutique du chaman en profitent
	if not affix_of("headwinds").is_empty(): stats.interval /= float(affix_of("headwinds").cadence_percent)/100.0
	if 4 in active_bonuses and family(defender.type) in [2,3,4]: stats.radius += 0.2
	if float(extra_bonus.range) != 0.0: stats.range = maxf(1.0,stats.range+float(extra_bonus.range))
	if float(extra_bonus.rate) != 1.0: stats.interval /= float(extra_bonus.rate)
	var war_cry: float = guardian_rate(slot,active_bonuses)
	if war_cry > 0.0: stats.interval /= 1.0+war_cry
	if int(extra_bonus.cap) > 0 and int(stats.secondary_cap) > 0:
		stats.secondary_cap += int(extra_bonus.cap)
		stats.radius += float(extra_bonus.radius) # Pluie de feu (R-58) : rayon et distance de rebond des unités à effet de zone
	if float(extra_bonus.support) != 1.0:
		for key in ["mark_bonus","loot_bonus","volatile_damage","slow_seconds"]:
			if stats.has(key): stats[key] = float(stats[key])*float(extra_bonus.support)
	if float(extra_bonus.slow) != 1.0 and stats.has("slow_seconds"): stats.slow_seconds = float(stats.slow_seconds)*float(extra_bonus.slow) # Temps suspendu (R-60)
	stats.synergies = synergy.codes
	return stats

## Versions Horde des bonus faibles (v0.271, O-014 ; réglages de prototype à confirmer) : vrai si la partie suit ces règles et que le joueur joue la Horde.
func _horde_v271() -> bool:
	return rules_v271 and faction == 1
const HORDE_SHARDS_SECONDARY := 0.30 # Éclats meurtriers (R-04) : rebonds et explosions (+20 % avant, et pour l'Alliance)
const HORDE_SHARDS_DIRECT := 0.10 # … et impacts des haches et du sapeur
const HORDE_VETERANS_LEVEL := 2 # Vétérans (R-08) : dès le niveau 2 (niveau 3 avant, et pour l'Alliance)…
const HORDE_VETERANS_BONUS := 0.20 # … +20 % (+12 % avant)
const HORDE_MASONRY_REPAIRS := 1 # Maçonnerie renforcée (R-09) : +1 PV à la fin de chaque vague gagnée, en plus des +4 PV
const HORDE_WORKSHOP_FACTOR := 0.7 # Ateliers efficaces (R-10) : −30 % aux améliorations (−10 % avant)
const HORDE_BARRAGE_RADIUS := 0.2 # Tir de barrage (R-15) : +0,2 au rayon et à la distance de rebond, en plus de la victime secondaire
const HORDE_CURSE_COMMON := 0.08 # Sortilèges durables (R-16) : +8 % à tous les dégâts de tous les défenseurs, en plus des malédictions
const HORDE_FAR_OTHERS := 0.10 # Vue dégagée (R-17) : +10 % aux défenseurs qui ne sont pas à longue portée
const HORDE_FORTRESS_REPAIRS := 2 # Forteresse blindée (R-24) : +2 PV à la fin de chaque vague gagnée, en plus des +8 PV (malus de −5 % gardé)
const HORDE_ELITE_BONUS := 0.30 # Élite sacrifiée (R-25) : +30 % dès le niveau 2, −5 % au niveau 1
const HORDE_AMBUSH_FRACTION := 0.5 # Embuscade (R-30) : moins de 50 % de la route (35 % avant)
const HORDE_ECHO_SECONDARY := 0.50 # Écho des ricochets (R-38) : secondaires +50 % (+25 % avant) …
const HORDE_ECHO_RADIUS := 0.2 # … et +0,2 au rayon et à la distance de rebond
const HORDE_BASTION_REPAIRS := 3 # Forteresse imprenable (R-57) : +3 PV à la fin de chaque vague gagnée
const HORDE_FIRST_BONUS := 0.40 # Premier sang (R-31) : +40 % à tous les dégâts contre un ennemi intact (+25 % aux tirs directs avant)
const HORDE_LASTSTAND_MAX := 6 # Dernier souffle (R-53) : soin complet et +6 PV maximum

## Vétérans (R-08) : +12 % aux défenseurs de niveau 3 ou 4 ; version Horde (v0.271) : +15 % dès le niveau 2.
func _veterans_bonus(level: int, active_bonuses: Array) -> float:
	if 7 not in active_bonuses: return 0.0
	if _horde_v271(): return HORDE_VETERANS_BONUS if level >= HORDE_VETERANS_LEVEL else 0.0
	return 0.12 if level >= 3 else 0.0

## Remise propre d'un bonus d'économie : Ateliers efficaces (R-10, code 9, améliorations) et Recrutement organisé (R-11, code 10, achats), −10 % ; Ateliers −20 % pour la Horde (v0.271).
func _discount_factor(discount_code: int, active_bonuses: Array) -> float:
	if discount_code not in active_bonuses: return 1.0
	return HORDE_WORKSHOP_FACTOR if discount_code == 9 and _horde_v271() else 0.9

## PV regagnés à la fin d'une vague gagnée par les versions Horde (v0.271) de Maçonnerie renforcée et de Forteresse imprenable (en plus de Réparations), avec les bonus `owned`.
func _horde_repairs(owned: Array) -> int:
	if not _horde_v271(): return 0
	return (HORDE_MASONRY_REPAIRS if 8 in owned else 0)+(HORDE_FORTRESS_REPAIRS if B_FORTRESS in owned else 0)+(HORDE_BASTION_REPAIRS if B_BASTION in owned else 0)

const REPAIRS_PER_WAVE := 2 # Réparations (R-41) : +2 PV à la fin de chaque vague gagnée, sans dépasser le maximum
const INTEREST_RATE := 0.10 # Intérêts (R-43) : +10 % de l'or possédé à la fin de chaque vague gagnée…
const INTEREST_CAP := 25 # … 25 or au plus, arrondi inférieur
const LASTSTAND_HP := 11 # Dernier souffle (R-53) : la forteresse reste debout à 1 PV et regagne 10 PV, sans dépasser son maximum

## PV regagnés à la fin de chaque vague gagnée avec les bonus `owned` : Réparations (R-41) et versions Horde (v0.271). Lecture seule.
func repairs_per_wave(owned: Array) -> int:
	return (REPAIRS_PER_WAVE if B_REPAIRS in owned else 0)+_horde_repairs(owned)

## Or rapporté par Intérêts (R-43) à la fin d'une vague gagnée, pour ce solde.
static func interest_gain(balance: int) -> int:
	return mini(INTEREST_CAP,int(floor(float(balance)*INTEREST_RATE)))

## Forteresse à la fin de la prochaine vague gagnée avec les bonus `owned`, à partir des PV actuels (v0.314, détail des offres) : PV après les réparations
## (« repaired »), puis PV et maximum après le Pacte de sang (« hp », « max »). Lecture seule ; `_wave_cleared_bonuses` applique ce même calcul.
func wave_end_fortress(owned: Array) -> Dictionary:
	var repairs: int = repairs_per_wave(owned)
	var hp: int = fortress_hp
	if repairs > 0 and hp < max_hp: hp = mini(max_hp,hp+repairs)
	var repaired: int = hp
	var cap: int = max_hp
	if H_PACT in owned and cap > 1: # Pacte de sang (v0.260) : −1 PV maximum par vague gagnée, jamais sous 1 ; les PV actuels suivent.
		cap -= 1
		hp = mini(hp,cap)
	return {"repaired":repaired,"hp":hp,"max":cap}

## Passages sans dégâts au début de chaque vague avec les bonus `owned` (v0.314) : Herse (R-47) puis Muraille vivante (H-11, `hv("wall")`). Lecture seule.
func wave_protections(owned: Array) -> Dictionary:
	return {"gate":1 if B_GATE in owned else 0,"wall":int(hv("wall")) if H_WALL in owned else 0}

## Forteresse relevée par Dernier souffle (R-53) si elle tombait maintenant (v0.314) : {"hp", "max"}. Lecture seule ; l'arrivée des ennemis applique ce même calcul.
func last_stand_outcome() -> Dictionary:
	if _horde_v271(): return {"hp":max_hp+HORDE_LASTSTAND_MAX,"max":max_hp+HORDE_LASTSTAND_MAX} # version Horde (v0.271) : +6 PV maximum et soin complet
	return {"hp":mini(max_hp,LASTSTAND_HP),"max":max_hp}

## Défenseur que la Forge ardente (H-03) ferait monter d'un niveau à la fin de la prochaine vague gagnée, déploiement inchangé (v0.315, détail des offres) :
## le plus bas niveau sous 3, premier emplacement à égalité ; −1 sans défenseur éligible. Lecture seule ; `_wave_cleared_bonuses` applique ce même choix.
func forge_target() -> int:
	var lowest: int = -1
	for slot in range(defenders.size()):
		if defenders[slot].is_empty() or int(defenders[slot].level) >= 3: continue
		if lowest < 0 or int(defenders[slot].level) < int(defenders[lowest].level): lowest = slot
	return lowest

const RAMPART_FROM := 0.65 # Dernier rempart (R-29) : au-delà de 65 % de la route
const AMBUSH_BEFORE := 0.35 # Embuscade (R-30) : en deçà de 35 % de la route (Horde v0.271 : `HORDE_AMBUSH_FRACTION`)
const ZONE_BONUS := 0.25 # Dernier rempart et Embuscade : +25 % de dégâts dans leur zone
func ambush_fraction() -> float:
	return HORDE_AMBUSH_FRACTION if _horde_v271() else AMBUSH_BEFORE

## Zone d'effet d'un bonus de dégâts sur la route (v0.315, détail des offres) : {"near_entry" (début de la route), "threshold" (part de la route), "bonus"} ;
## {} pour les autres offres. Lecture seule ; `_victim_bonus` applique ces mêmes valeurs.
func zone_rule(code: int) -> Dictionary:
	if code == B_LAST: return {"near_entry":false,"threshold":RAMPART_FROM,"bonus":ZONE_BONUS}
	if code == B_AMBUSH: return {"near_entry":true,"threshold":ambush_fraction(),"bonus":ZONE_BONUS}
	if code == H_LAST_SQUARE: return {"near_entry":false,"threshold":float(hv("last_from")),"bonus":float(hv("last_bonus"))} # Dernier carré (v0.260)
	return {}

## Effets des bonus R-13 à R-36 sur un défenseur (règles v0.232) : gain commun à tous les dégâts, gain de malédiction, portée, cadence (facteur), cibles secondaires et force des soutiens.
## Les rôles se lisent sur les valeurs de base du roster, jamais sur les valeurs déjà modifiées.
func _extra_bonus_effects(slot: int, defender: Dictionary, level: int, active_bonuses: Array) -> Dictionary:
	var result: Dictionary = {"common":0.0,"curse":0.0,"range":0.0,"rate":1.0,"cap":0,"support":1.0,"secondary":0.0,"radius":0.0,"slow":1.0}
	var any: bool = false
	for code in active_bonuses:
		if code >= Campaign.LEGACY_BONUS_COUNT:
			any = true
			break
	if not any: return result
	var reference: Dictionary = ROSTER[defender.type]
	var base_interval: float = float(reference.interval)
	var base_range: float = float(reference.range)
	var common: float = 0.0
	if B_RAPID in active_bonuses and base_interval <= 1.3+EPS: common += 0.25
	if B_SLOW in active_bonuses and base_interval >= 2.4-EPS: common += 0.25
	if B_BARRAGE in active_bonuses:
		result.cap += 1
		if _horde_v271(): result.radius += HORDE_BARRAGE_RADIUS # Tir de barrage, version Horde (v0.271) : rayon et distance de rebond
	if B_CURSE in active_bonuses and float(reference.get("curse_damage",0.0)) > 0.0: result.curse = 0.35
	if B_CURSE in active_bonuses and _horde_v271(): common += HORDE_CURSE_COMMON # Sortilèges durables, version Horde (v0.271) : tous les défenseurs
	if B_FAR in active_bonuses: common += 0.20 if base_range >= 4.5-EPS else (HORDE_FAR_OTHERS if _horde_v271() else 0.0) # Vue dégagée, version Horde (v0.271) : les autres défenseurs aussi
	if B_CLOSE in active_bonuses and base_range <= 3.6+EPS: common += 0.25
	if B_SUPPORT in active_bonuses and (reference.has("aura_bonus") or reference.has("mark_bonus") or reference.has("slow_seconds") or reference.has("loot_bonus") or reference.has("volatile_damage")): result.support = 1.3
	if B_GAMBLE in active_bonuses: common += 0.20 if rules_v254 else 0.30
	if B_FRENZY in active_bonuses:
		result.rate *= 1.15 if rules_v254 else 1.25
		result.range -= 0.5
	if B_LONG in active_bonuses:
		result.range += 1.0
		common -= 0.10
	if B_FORTRESS in active_bonuses: common -= 0.05 if rules_v254 else 0.10
	if B_ELITE in active_bonuses:
		if _horde_v271(): common += HORDE_ELITE_BONUS if level >= 2 else -0.05 # Élite sacrifiée, version Horde (v0.271) : dès le niveau 2
		else: common += 0.30 if level >= 3 else (-0.05 if rules_v254 else -0.10)
	if B_MORALE in active_bonuses: common += 0.02*float(maxi(0,wave-1))
	if B_TIGHT in active_bonuses or B_LONE in active_bonuses or B_MIXED in active_bonuses:
		var nearest: float = INF
		var types: Array[int] = [int(defender.type)]
		for other in range(defenders.size()):
			if other == slot or defenders[other].is_empty(): continue
			nearest = minf(nearest,slots[slot].distance_to(slots[other]))
			if int(defenders[other].type) not in types: types.append(int(defenders[other].type))
		if B_TIGHT in active_bonuses and nearest <= TIGHT_REACH+EPS: common += TIGHT_BONUS
		if B_LONE in active_bonuses and nearest > LONE_REACH+EPS:
			common += LONE_BONUS
			result.range += LONE_RANGE
		if B_MIXED in active_bonuses: common += MIXED_STEP*float(mini(MIXED_TYPES,types.size()))
	# Rares et épiques (règles v0.233).
	var group: bool = int(reference.get("secondary_cap",0)) > 0
	if B_RUNIC in active_bonuses:
		common += 0.12 if rules_v254 else 0.20
		result.rate *= 1.06 if rules_v254 else 1.10
	if B_TENACIOUS in active_bonuses and rules_v254 and float(reference.get("curse_damage",0.0)) > 0.0: result.curse += 1.0 # Malédiction tenace (v0.254) : +100 % aux dégâts sur la durée
	if B_ECHO in active_bonuses:
		result.cap += 2
		if group: result.secondary += HORDE_ECHO_SECONDARY if _horde_v271() else 0.25
		if _horde_v271(): result.radius += HORDE_ECHO_RADIUS # Écho des ricochets, version Horde (v0.271)
	if B_COVER in active_bonuses and base_range >= 4.5-EPS:
		common += 0.15
		result.range += 1.0
	if B_DESPAIR in active_bonuses: common += minf(0.45,0.03*float(maxi(0,max_hp-fortress_hp)))
	if B_ELITEARMY in active_bonuses:
		common += 0.35
		result.rate *= 1.20
	if B_BLOODLUST in active_bonuses: common += minf(0.50,0.01*float(total_killed))
	if B_FIRESTORM in active_bonuses:
		result.cap += 2
		result.radius += 0.5
		if group: result.secondary += 0.40
	if B_STASIS in active_bonuses: result.slow = STASIS_SLOW
	# Bonus héroïques (v0.260).
	if H_HERO in active_bonuses and slot >= 0 and slot == hero_slot():
		common += HERO_BONUS
		result.range += HERO_RANGE
	if H_DOCTRINE in active_bonuses and deployed_families().size() == 1: common += float(hv("doctrine"))
	if H_NUMBERS in active_bonuses: common += float(hv("numbers"))*float(deployed_count())
	if H_PACT in active_bonuses: common += float(hv("pact"))
	if H_SEAL in active_bonuses: common += float(hv("seal_damage")) # Sceau des anciens (v0.261) : +15 % à tous les dégâts
	if H_PLAGUE in active_bonuses and float(reference.get("curse_damage",0.0)) > 0.0: result.curse += float(hv("plague"))
	result.common = common
	return result

## Héros du rempart (v0.260) : le défenseur déployé de plus haut niveau, puis qui a coûté le plus d'or, puis le premier emplacement ; -1 sans défenseur.
func hero_slot() -> int:
	var best: int = -1
	for slot in range(defenders.size()):
		if defenders[slot].is_empty(): continue
		if best < 0: best = slot;continue
		var level: int = int(defenders[slot].level);var best_level: int = int(defenders[best].level)
		if level > best_level or (level == best_level and int(defenders[slot].get("paid",0)) > int(defenders[best].get("paid",0))): best = slot
	return best

func deployed_count() -> int:
	var count: int = 0
	for defender in defenders:
		if not defender.is_empty(): count += 1
	return count

func deployed_families() -> Array[int]:
	var result: Array[int] = []
	for defender in defenders:
		if not defender.is_empty() and family(int(defender.type)) not in result: result.append(family(int(defender.type)))
	return result

## Unité-pivot : +`pivot_bonus` par vague survivée depuis son achat, plafonné à +90 %.
func pivot_bonus(defender: Dictionary) -> float:
	var per: float = float(ROSTER[defender.type].get("pivot_bonus",0.0))
	if per <= 0.0 or not bought_waves.has(defender.get("instance_id",-1)): return 0.0
	return minf(0.9,per*float(maxi(0,wave-int(bought_waves[defender.instance_id]))))

## Bonus de dégâts reçu des gardiens voisins (unités à `aura_bonus`) : ceux qui se trouvent à `aura_radius` de l'emplacement, sans compter l'unité elle-même.
func guardian_aura(slot: int, active_bonuses: Variant = null) -> float:
	var bonus := 0.0
	var strength: float = 1.3 if B_SUPPORT in (bonuses if active_bonuses == null else active_bonuses) else 1.0
	for other in range(defenders.size()):
		if other == slot or defenders[other].is_empty(): continue
		var guard: Dictionary = ROSTER[defenders[other].type]
		if float(guard.get("aura_bonus",0.0)) > 0.0 and slots[slot].distance_to(slots[other]) <= (float(guard.get("aura_radius",0.0)) if rules_v222 else LEGACY_AURA_RADIUS)+EPS: bonus += float(guard.aura_bonus)*strength
	return bonus

## Cri de guerre du Seigneur de guerre (v0.269) : cadence accrue des défenseurs voisins, comme l'aura de dégâts (renforcée par Soutien).
func guardian_rate(slot: int, active_bonuses: Variant = null) -> float:
	var bonus := 0.0
	var strength: float = 1.3 if B_SUPPORT in (bonuses if active_bonuses == null else active_bonuses) else 1.0
	for other in range(defenders.size()):
		if other == slot or defenders[other].is_empty(): continue
		var guard: Dictionary = ROSTER[defenders[other].type]
		if float(guard.get("aura_rate",0.0)) > 0.0 and slots[slot].distance_to(slots[other]) <= float(guard.get("aura_radius",0.0))+EPS: bonus += float(guard.aura_rate)*strength
	return bonus

func damage_for(stats: Dictionary, component: String, victim: Dictionary) -> float:
	var amount: float = _damage_with_bonuses(stats,component,victim,bonuses)
	if component == "direct" and Champions.has_trait(victim,"armored") and H_PIERCE not in bonuses: amount *= Champions.ARMOR_FACTOR # Champion Blindé (v0.258), ignoré par Perce-armures (v0.260)
	return amount

## Types d'ennemis lourds, petits et rapides pour les règles des unités de boutique (valeurs de prototype à confirmer).
const HEAVY_ENEMY_TYPES: Array[int] = [3,5,6,7,10,14]
const SMALL_ENEMY_TYPES: Array[int] = [0,1,2,4,11,15,17]
const FAST_ENEMY_TYPES: Array[int] = [0,2,4,11,15]
## Chasse aux colosses (R-12), Chasseurs de rapides (R-34), Briseurs de hordes (R-35) et Tueur de géants (R-46) : cibles et gains nommés pour le détail des offres (v0.319), règles inchangées.
const B_COLOSSUS := 11
const COLOSSUS_TYPES := [3,5,6,7] # ours, unités lourdes, gardes d'élite et boss
const COLOSSUS_BONUS := 0.20
const FASTHUNT_BONUS := 0.30
const SMALLHUNT_BONUS := 0.25
const GIANTS_BONUS := 0.40

## Multiplicateur propre à l'unité selon la cible, sur le tir direct : ennemi déjà blessé, lourd, petit ou rapide.
static func target_multiplier(stats: Dictionary, victim: Dictionary) -> float:
	var multiplier := 1.0
	var kind: int = int(victim.get("type",1))
	if kind in HEAVY_ENEMY_TYPES: multiplier *= float(stats.get("heavy_mult",1.0))
	if kind in SMALL_ENEMY_TYPES: multiplier *= float(stats.get("small_mult",1.0))
	if kind in FAST_ENEMY_TYPES: multiplier *= float(stats.get("fast_mult",1.0))
	if float(victim.get("hp",0.0)) < float(victim.get("max_hp",0.0))-EPS: multiplier *= 1.0+float(stats.get("wounded_bonus",0.0))
	return multiplier

## Multiplicateur selon l'avancée de la cible sur sa route (sapeur d'entrée, tourelle de forteresse) : près de l'entrée (moins de 35 % du trajet) ou près de la forteresse (plus de 65 %).
func progress_multiplier(stats: Dictionary, victim: Dictionary) -> float:
	if not stats.has("entrance_mult") and not stats.has("exit_mult"): return 1.0
	if not victim.has("distance"): return 1.0
	var length: float = enemy_route_length(victim) if victim.has("route_id") or routes.is_empty() else path_length
	if length <= 0.0: return 1.0
	var fraction: float = float(victim.distance)/length
	if fraction < 0.35: return float(stats.get("entrance_mult",1.0))
	if fraction > 0.65: return float(stats.get("exit_mult",1.0))
	return 1.0

func _damage_with_bonuses(stats: Dictionary, component: String, victim: Dictionary, active_bonuses: Array) -> float:
	var reference: float = stats[{"direct":"reference_damage","secondary":"reference_secondary","curse":"reference_curse"}[component]]
	var extra: float = COLOSSUS_BONUS if B_COLOSSUS in active_bonuses and victim.type in COLOSSUS_TYPES else 0.0
	extra += _victim_bonus(component,victim,active_bonuses)
	var marked: float = 1.0+float(victim.get("mark_bonus",0.0)) if float(victim.get("marked_until",-1.0)) > elapsed+EPS and float(stats.get("mark_seconds",0.0)) <= 0.0 else 1.0
	return reference * (1.0+stats[component+"_bonus"]+extra) * ((target_multiplier(stats,victim)*progress_multiplier(stats,victim)) if component == "direct" else 1.0) * marked

## Gains des bonus R-29 à R-35 qui dépendent de la cible (règles v0.232) : position sur la route, PV restants, rapidité et taille. Sans effet sur une cible factice (aperçu), qui n'a ni position ni PV.
func _victim_bonus(component: String, victim: Dictionary, active_bonuses: Array) -> float:
	var extra: float = 0.0
	var any: bool = false
	for code in active_bonuses:
		if code >= B_LAST:
			any = true
			break
	if not any: return extra
	if (B_LAST in active_bonuses or B_AMBUSH in active_bonuses or H_LAST_SQUARE in active_bonuses) and victim.has("distance"):
		var length: float = enemy_route_length(victim) if victim.has("route_id") or routes.is_empty() else path_length
		if length > 0.0:
			var fraction: float = float(victim.distance)/length
			# Zones d'effet : mêmes valeurs que `zone_rule`, lue par le détail des offres (v0.315).
			if B_LAST in active_bonuses and fraction > RAMPART_FROM: extra += ZONE_BONUS
			if B_AMBUSH in active_bonuses and fraction < ambush_fraction(): extra += ZONE_BONUS # Embuscade, version Horde (v0.271) : première moitié de la route
			if H_LAST_SQUARE in active_bonuses and fraction > float(hv("last_from")): extra += float(hv("last_bonus")) # Dernier carré (v0.260)
	if H_HUNTER in active_bonuses and (victim.get("champion",false) or int(victim.get("type",-1)) == 7): extra += float(hv("hunter")) # Chasseur de champions (v0.260)
	if H_PIERCE in active_bonuses and int(victim.get("type",-1)) in HEAVY_ENEMY_TYPES: extra += float(hv("pierce_heavy")) # Perce-armures (v0.260)
	if victim.has("hp") and victim.has("max_hp"):
		if B_FIRST in active_bonuses and (component == "direct" or _horde_v271()) and float(victim.hp) >= float(victim.max_hp)-EPS: extra += HORDE_FIRST_BONUS if _horde_v271() else 0.25 # Premier sang, version Horde (v0.271) : rebonds, explosions et malédictions aussi
		if B_FINISH in active_bonuses and float(victim.hp) < 0.5*float(victim.max_hp)-EPS: extra += 0.30
	if B_FASTHUNT in active_bonuses and int(victim.get("type",-1)) in FAST_ENEMY_TYPES: extra += FASTHUNT_BONUS
	if B_SMALLHUNT in active_bonuses and int(victim.get("type",-1)) in SMALL_ENEMY_TYPES: extra += SMALLHUNT_BONUS
	if B_GIANTS in active_bonuses and int(victim.get("type",-1)) in HEAVY_ENEMY_TYPES: extra += GIANTS_BONUS # Tueur de géants (R-46), boss compris
	return extra

func _refresh_windows() -> void:
	for slot in range(defenders.size()):
		if not defenders[slot].is_empty():
			defenders[slot].windows = coverage_windows(slots[slot], get_stats(slot).range, path_points)
			if not routes.is_empty(): defenders[slot].route_windows = Routes.network_coverage(slots[slot],get_stats(slot).range,routes)
			if storm_enabled():
				var reduced: float = get_stats(slot).range*(1.0-float(affix_of("sandstorm").range_percent)/100.0)
				defenders[slot].storm_windows = coverage_windows(slots[slot], reduced, path_points)
				if not routes.is_empty(): defenders[slot].storm_route_windows = Routes.network_coverage(slots[slot],reduced,routes)

func purchase_cost(type: int) -> int:
	return _discounted_cost(base_recruit_cost(type),10,bonuses)

## Marché noir (R-23) : améliorations +5 % depuis la v0.254, +15 % avant.
func _market_upgrade_factor() -> float:
	return 1.05 if rules_v254 else 1.15

func _discounted_cost(base: float, discount_code: int, active_bonuses: Array) -> int:
	if discount_code == 9 and H_ARSENAL in active_bonuses: base *= float(hv("arsenal")) # Arsenal royal (v0.260) : améliorations et spécialisations −40 %
	if B_LEVY in active_bonuses or B_ROYAL in active_bonuses:
		# Levée en masse (R-50, −30 %) et Fortune royale (R-59, −20 %) : achats et améliorations ; multipliés avec R-10, R-11 et R-23. Arrondi supérieur.
		var reduced: float = _discount_factor(discount_code,active_bonuses)*(0.7 if B_LEVY in active_bonuses else 1.0)*(0.8 if B_ROYAL in active_bonuses else 1.0)
		if B_MARKET in active_bonuses: reduced *= 0.75 if discount_code == 10 else _market_upgrade_factor()
		return maxi(1,int(ceil(base*reduced-0.000000001)))
	if B_MARKET in active_bonuses:
		# Marché noir (R-23) : achats −25 %, améliorations +15 % ; marge d'un milliardième contre les erreurs d'arrondi des flottants.
		var factor: float = _discount_factor(discount_code,active_bonuses)*(0.75 if discount_code == 10 else _market_upgrade_factor())
		return maxi(1,int(ceil(base*factor-0.000000001)))
	return maxi(1,int(ceil(base * _discount_factor(discount_code,active_bonuses))))

func bonus_preview(code: int) -> Dictionary:
	# Lecture seule : aucun choix, soin, paiement, recalcul de fenêtres ou tirage.
	if code < 0 or code >= Campaign.BONUSES.size() or code in bonuses: return {}
	var projected: Array = bonuses.duplicate()
	projected.append(code)
	var units: Array[Dictionary] = []
	for slot in range(defenders.size()):
		if defenders[slot].is_empty(): continue
		var before: Dictionary = get_stats(slot)
		var promoted: int = promoted_level(code,defenders[slot])
		var candidate: Dictionary = {}
		if promoted > 0:
			candidate = defenders[slot].duplicate(true)
			candidate.level = promoted
		# Les statistiques « après » se lisent avec la forteresse telle qu'elle sera après le choix (Rage du désespoir dépend des PV perdus) ; état rétabli aussitôt.
		var saved_hp: Array[int] = [max_hp,fortress_hp]
		var fortress: Dictionary = bonus_fortress_change(code)
		max_hp += int(fortress.max)
		fortress_hp = clampi(fortress_hp+int(fortress.current),1,max_hp)
		var after: Dictionary = _stats_with_bonuses(slot,-1,candidate,projected)
		max_hp = saved_hp[0]
		fortress_hp = saved_hp[1]
		var large_before: Dictionary = {}
		var large_after: Dictionary = {}
		for component in ["direct","secondary","curse"]:
			large_before[component] = damage_for(before,component,{"type":7})
			large_after[component] = _damage_with_bonuses(after,component,{"type":7},projected)
		var level: int = defenders[slot].level
		units.append({"slot":slot,"type":defenders[slot].type,"before":before,"after":after,"level_after":promoted if promoted > 0 else level,
			"large_before":large_before,"large_after":large_after,
			"upgrade_before":upgrade_cost(slot),"upgrade_after":_discounted_cost(Progression.UPGRADE_COSTS[(promoted if promoted > 0 else level)-1],9,projected) if (promoted if promoted > 0 else level) < 4 else 0})
	var purchases: Array[Dictionary] = []
	for type in available_types():
		purchases.append({"type":type,"before":purchase_cost(type),"after":_discounted_cost(base_recruit_cost(type),10,projected)})
	var upgrades: Array[Dictionary] = []
	for cost in Progression.UPGRADE_COSTS:
		upgrades.append({"before":_discounted_cost(cost,9,bonuses),"after":_discounted_cost(cost,9,projected)})
	return {"units":units,"purchases":purchases,"upgrades":upgrades,
		"hp_before":fortress_hp,"hp_after":clampi(fortress_hp+int(bonus_fortress_change(code).current),1,max_hp+int(bonus_fortress_change(code).max)),
		"max_before":max_hp,"max_after":max_hp+int(bonus_fortress_change(code).max),
		"gold_before":gold,"gold_after":gold+bonus_gold_change(code)}

## Emplacements des défenseurs dont un bonus, proposé ou déjà acquis, change les statistiques maintenant (v0.292, portraits des cartes). Lecture seule.
func bonus_beneficiaries(code: int) -> Array[int]:
	var slots: Array[int] = []
	if code < 0 or code >= Campaign.BONUSES.size(): return slots
	var owned: bool = code in bonuses
	var without: Array = bonuses.filter(func(other: int) -> bool: return other != code)
	var active: Array = without.duplicate();active.append(code)
	for slot in range(defenders.size()):
		if defenders[slot].is_empty(): continue
		if not owned and promoted_level(code,defenders[slot]) > 0:
			slots.append(slot);continue
		var before: Dictionary = _stats_with_bonuses(slot,-1,{},without)
		var after: Dictionary = _stats_with_bonuses(slot,-1,{},active)
		var changed: bool = code == 11 # Chasse aux colosses : toutes les unités, contre les grandes cibles
		for field in after:
			if (after[field] is float or after[field] is int) and not is_equal_approx(float(before.get(field,0.0)),float(after[field])): changed = true
		if changed: slots.append(slot)
	return slots

func prepare_next_wave() -> bool:
	if phase != "finished" or wave >= 10: return false
	completed_time += elapsed
	wave += 1
	elapsed = 0.0
	spawned = 0
	killed = 0
	escaped = 0
	wave_arrivals_by_route.clear()
	shots.clear()
	damage_events.clear()
	protection_events.clear()
	explosion_events.clear()
	elimination_events.clear()
	affix_events.clear()
	extra_enemies = 0
	if not rules_v275: bought_waves.clear()
	curses.clear()
	event_log.clear()
	champion_pulse_next = Champions.PULSE
	spawn_schedule = Campaign.schedule(wave,wave_set_id,extra_groups())
	phase = "preparation"
	_record_action("wave_prepare")
	return true

func choose_bonus(code: int) -> bool:
	if phase != "bonus" or code not in bonus_offer or code in bonuses: return false
	var offered: Array[int] = bonus_offer.duplicate()
	bonuses.append(code)
	bonus_offer.clear()
	var change: Dictionary = bonus_fortress_change(code)
	max_hp += int(change.max)
	fortress_hp = clampi(fortress_hp+int(change.current),1,max_hp)
	gold += bonus_gold_change(code)
	for slot in range(defenders.size()):
		var promoted: int = promoted_level(code,defenders[slot])
		if promoted > 0: defenders[slot].level = promoted # Promotion (R-44) et Ascension (R-55) : gratuites, l'or payé (et donc la revente) ne change pas.
	_refresh_windows()
	phase = "finished"
	_record_action("bonus_choice",{"offered":offered,"chosen":code})
	if heroic_choice:
		heroic_choice = false
	elif rules_v261 and heroic_bonus_chapter > 0 and wave in heroic_waves():
		# Héroïque (v0.261) : après le choix ordinaire des vagues 4 et 8 (et 2 à partir du chapitre 11 depuis la v0.264), un second choix entre deux bonus héroïques.
		var state_before: String = str(rng.state)
		var heroic: Array[int] = _draw_heroic_offer([])
		if not heroic.is_empty():
			bonus_offer.assign(heroic)
			heroic_choice = true
			phase = "bonus"
			_record_action("bonus_offer",{"offered":bonus_offer.duplicate(),"heroic":true,"rng_state_before":state_before,"rng_state_after":str(rng.state)})
	return true

## Vagues après lesquelles le joueur choisit un bonus : 3, 6 et 9 avant la v0.232 ; 2, 4, 6 et 8 depuis (quatre choix, réglage de prototype à confirmer).
const BONUS_WAVES_LEGACY: Array[int] = [3,6,9]
const BONUS_WAVES: Array[int] = [2,4,6,8]
func bonus_waves() -> Array[int]:
	return BONUS_WAVES if rules_v232 else BONUS_WAVES_LEGACY

## Effet immédiat d'un bonus sur la forteresse : variation du maximum et des PV actuels (Maçonnerie renforcée +4, Pari risqué −4, Forteresse blindée +8).
func bonus_fortress_change(code: int) -> Dictionary:
	if code == 8: return {"max":4,"current":4}
	if code == B_GAMBLE: return {"max":-4,"current":-4}
	if code == B_FORTRESS: return {"max":8,"current":8}
	if code == B_BASTION: return {"max":12,"current":max_hp+12-fortress_hp} # Forteresse imprenable (R-57) : soin complet
	return {"max":0,"current":0}

## Or reçu immédiatement au choix d'un bonus : Trésor de guerre (R-42) +100, Fortune royale (R-59) +150.
static func bonus_gold_change(code: int) -> int:
	if code == B_TREASURE: return 100
	if code == B_ROYAL: return 150
	return 0

## Niveau gratuit donné par un bonus à un défenseur actuel (0 : aucun) : Promotion (R-44) niveau 1 → 2, Ascension (R-55) niveaux 1-2 → 3.
static func promoted_level(code: int, defender: Dictionary) -> int:
	if defender.is_empty(): return 0
	var level: int = int(defender.get("level",1))
	if code == B_PROMOTION and level == 1: return 2
	if code == B_ASCENSION and level <= 2: return 3
	return 0

## Politique de choix de référence des essais automatiques (non jouée) : le premier bonus proposé qui ne comporte aucune contrepartie ; sinon le premier proposé.
static func reference_bonus(offer: Array) -> int:
	for code in offer:
		if int(code) not in [B_GAMBLE,B_FRENZY,B_LONG,B_MARKET,B_FORTRESS,B_ELITE,H_PACT]: return int(code)
	return int(offer[0])

func _offer_bonus() -> void:
	var state_before: String = str(rng.state)
	bonus_offer.assign(_draw_offers([]))
	phase = "bonus"
	_record_action("bonus_offer",{"offered":bonus_offer.duplicate(),"rng_state_before":state_before,"rng_state_after":str(rng.state)})

## Trois offres distinctes, jamais un bonus déjà pris. Avant la v0.233 : tirage uniforme (12 bonus avant la v0.232, 36 ensuite), inchangé pour rejouer les anciens rapports.
## Depuis la v0.233 : chaque carte tire d'abord sa rareté (`Campaign.RARITY_WEIGHTS` selon le rang du choix), puis un bonus de cette rareté ; à défaut, une rareté voisine.
## `excluded` (relance) : bonus à éviter si possible, ici les trois offres remplacées.
func _draw_offers(excluded: Array) -> Array[int]:
	var offer: Array[int] = []
	if not rules_v232 or not rules_v233:
		var pool: Array[int] = []
		for code in range(Campaign.V232_BONUS_COUNT if rules_v232 else Campaign.LEGACY_BONUS_COUNT):
			if code not in bonuses: pool.append(code)
		for index in range(3):
			var selected_index: int = rng.randi_range(0,pool.size()-1)
			offer.append(pool[selected_index])
			pool.remove_at(selected_index)
		return offer
	var rank: int = clampi(bonus_waves().find(wave),0,Campaign.RARITY_WEIGHTS.size()-1)
	var weights: Array = Campaign.RARITY_WEIGHTS[rank]
	var drawn_codes: Array[int] = [] # cartes tirées avant remplacement : elles seules sont exclues des tirages suivants, comme avant la v0.253
	for index in range(3):
		var roll: int = rng.randi_range(0,99)
		var tier: int = 0 if roll < int(weights[0]) else 1 if roll < int(weights[0])+int(weights[1]) else 2
		var candidates: Array[int] = []
		for attempt in [tier,tier-1,tier-2,tier+1,tier+2]:
			if attempt < 0 or attempt > 2: continue
			candidates = _offer_candidates(Campaign.RARITIES[attempt],drawn_codes,excluded)
			if not candidates.is_empty(): break
		if candidates.is_empty(): candidates = _offer_candidates("",drawn_codes,[])
		var drawn: int = rng.randi_range(0,candidates.size()-1)
		drawn_codes.append(candidates[drawn])
		offer.append(_useful_substitute(candidates,drawn,offer,excluded) if rules_v253 else candidates[drawn])
	if heroic_bonus_chapter > 0 and wave in Campaign.HEROIC_OFFER_WAVES and not rules_v261:
		# Héroïque, règle de la v0.260 (rejeu) : la troisième carte devient un bonus héroïque débloqué, pas encore pris et utile ; à la relance, un autre si possible.
		var heroic: Array[int] = _heroic_candidates(offer,excluded)
		if not heroic.is_empty(): offer[2] = heroic[rng.randi_range(0,heroic.size()-1)]
	return offer

## Bonus héroïques proposables : débloqués par le chapitre, pas encore pris, hors de l'offre et utiles ; ceux qui ne sont pas dans `excluded` d'abord (relance).
func _heroic_candidates(offer: Array, excluded: Array) -> Array[int]:
	var heroic: Array[int] = []
	for code in Campaign.heroic_bonuses_for(heroic_bonus_chapter):
		if code not in bonuses and code not in offer and bonus_useful(code): heroic.append(code)
	var fresh: Array[int] = heroic.filter(func(code): return code not in excluded)
	return fresh if not fresh.is_empty() else heroic

## Second choix héroïque (v0.261) : deux cartes héroïques distinctes (une seule s'il n'en reste qu'une).
func _draw_heroic_offer(excluded: Array) -> Array[int]:
	var offer: Array[int] = []
	for index in range(2):
		var candidates: Array[int] = _heroic_candidates(offer,excluded)
		if candidates.is_empty(): break
		offer.append(candidates[rng.randi_range(0,candidates.size()-1)])
	return offer

## Offres utiles (v0.253) : la carte tirée est gardée si elle sert à un défenseur déployé ; sinon elle est remplacée par le premier bonus utile qui la suit dans la même liste
## (même rareté, ordre des codes, en boucle), sans nouveau tirage aléatoire : les offres déjà utiles et toute la suite de la partie restent celles d'avant la v0.253.
## Si aucun bonus de cette rareté n'est utile, le premier bonus utile de tout le catalogue, à défaut la carte tirée.
func _useful_substitute(candidates: Array[int], drawn: int, offer: Array, excluded: Array) -> int:
	for step in range(candidates.size()):
		var code: int = candidates[(drawn+step)%candidates.size()]
		if code not in offer and bonus_useful(code): return code
	for code in _offer_candidates("",offer,excluded):
		if bonus_useful(code): return code
	return candidates[drawn] if candidates[drawn] not in offer else _offer_candidates("",offer,[])[0]

func _offer_candidates(rarity: String, offer: Array, excluded: Array) -> Array[int]:
	var result: Array[int] = []
	for code in range(Campaign.HEROIC_FIRST): # bonus héroïques (v0.260) : jamais dans les tirages ordinaires
		if code in bonuses or code in offer or code in excluded: continue
		if rarity.is_empty() or Campaign.bonus_rarity(code) == rarity: result.append(code)
	return result

## Offres utiles (v0.253) : vrai si au moins un défenseur déployé profite du bonus, avec les mêmes critères que le combat (`_stats_with_bonuses`, `_extra_bonus_effects`,
## `promoted_level`, malédictions). Les bonus généraux (dégâts de tous, portée, forteresse, or, prix, ennemis visés, ralentissement à l'apparition) et ceux qui suivent
## le niveau des défenseurs au fil de la partie (Recrues aguerries, Vétérans, Élite sacrifiée) sont toujours utiles. Sans défenseur déployé, tout bonus est utile.
func bonus_useful(code: int) -> bool:
	var deployed: Array[int] = []
	for slot in range(defenders.size()):
		if not defenders[slot].is_empty(): deployed.append(slot)
	if deployed.is_empty(): return true
	if code == H_SEAL: return not recalled_affix.is_empty() or not recalled_attackers.is_empty() # Sceau des anciens : seulement avec des rappels
	if code == H_DOCTRINE: # Doctrine unique : seulement si l'armée déployée n'a qu'une famille
		var families: Array[int] = []
		for slot in deployed:
			if family(int(defenders[slot].type)) not in families: families.append(family(int(defenders[slot].type)))
		return families.size() == 1
	if code not in [1,3,4,B_RAPID,B_SLOW,B_BARRAGE,B_ECHO,B_FIRESTORM,B_CURSE,B_TENACIOUS,B_FAR,B_COVER,B_CLOSE,B_SUPPORT,B_TIGHT,B_LONE,B_PROMOTION,B_ASCENSION,H_PLAGUE]: return true
	for slot in deployed:
		var defender: Dictionary = defenders[slot]
		var type: int = int(defender.type)
		var reference: Dictionary = ROSTER[type]
		var useful: bool = false
		if code == 1: useful = family(type) != 5 or (rules_v222 and type >= 6) # Exercice de tir : pas le chaman orc de base ni ses spécialisations
		elif code in [3,4,B_BARRAGE,B_ECHO,B_FIRESTORM]:
			# Cibles secondaires (explosions, rebonds) : Éclats meurtriers et Propagation seulement pour le mage, les haches et le sapeur ; un rayon plus grand ne sert à rien sans elles.
			var own: Dictionary = stats_for(type,int(defender.get("level",1)),int(defender.get("branch",-1)))
			useful = int(own.get("secondary_cap",0)) > 0 and (code not in [3,4] or family(type) in [2,3,4]) and (code != 3 or float(own.get("secondary_damage",0.0)) > 0.0)
			if code == 3 and _horde_v271() and family(type) in [3,4]: useful = true # Éclats meurtriers, version Horde (v0.271) : +10 % aux impacts, même sans rebond ni explosion
		elif code == B_RAPID: useful = float(reference.interval) <= 1.3+EPS
		elif code == B_SLOW: useful = float(reference.interval) >= 2.4-EPS
		elif code in [B_CURSE,B_TENACIOUS,H_PLAGUE]: useful = float(reference.get("curse_damage",0.0)) > 0.0 or (code == B_CURSE and _horde_v271())
		elif code in [B_FAR,B_COVER]: useful = float(reference.range) >= 4.5-EPS or (code == B_FAR and _horde_v271())
		elif code == B_CLOSE: useful = float(reference.range) <= 3.6+EPS
		elif code == B_SUPPORT: useful = reference.has("aura_bonus") or reference.has("mark_bonus") or reference.has("slow_seconds") or reference.has("loot_bonus") or reference.has("volatile_damage")
		elif code in [B_TIGHT,B_LONE]:
			var nearest: float = INF
			for other in deployed:
				if other != slot: nearest = minf(nearest,slots[slot].distance_to(slots[other]))
			useful = nearest <= TIGHT_REACH+EPS if code == B_TIGHT else nearest > LONE_REACH+EPS
		elif code in [B_PROMOTION,B_ASCENSION]: useful = promoted_level(code,defender) > 0
		if useful: return true
	return false

## Relance (règles v0.233) : remplace les trois offres par trois autres, une fois par partie, sans coût. Le tirage suit les mêmes raretés que l'offre remplacée.
func reroll_bonus() -> bool:
	if phase != "bonus" or not rules_v232 or not rules_v233 or rerolls_left <= 0: return false
	var previous: Array[int] = bonus_offer.duplicate()
	var state_before: String = str(rng.state)
	bonus_offer.assign(_draw_heroic_offer(previous) if heroic_choice else _draw_offers(previous))
	rerolls_left -= 1
	_record_action("bonus_reroll",{"previous":previous,"offered":bonus_offer.duplicate(),"rng_state_before":state_before,"rng_state_after":str(rng.state)})
	return true

## Relances encore disponibles dans cette partie (0 sous les anciennes règles).
func rerolls_available() -> int:
	return rerolls_left if rules_v232 and rules_v233 else 0

func upgrade_cost(slot: int) -> int:
	if slot < 0 or slot >= defenders.size() or defenders[slot].is_empty():
		return 0
	var level: int = defenders[slot].get("level", 1)
	return _discounted_cost(Progression.UPGRADE_COSTS[level-1],9,bonuses) if level < 4 else 0

func upgrade_error(slot: int, branch: int = -1) -> String:
	if not can_build():
		return "Améliorations possibles uniquement entre les vagues."
	if slot < 0 or slot >= defenders.size() or defenders[slot].is_empty():
		return "Sélectionnez un défenseur."
	if defenders[slot].type not in available_types():
		return "Ce défenseur appartient à l’autre faction."
	var level: int = defenders[slot].get("level", 1)
	if Shop.is_heroic_unit(int(defenders[slot].type)) and level >= 3:
		return "Unité héroïque : niveau 3 au plus."
	if level >= 4:
		return "Niveau maximum atteint."
	if gold < upgrade_cost(slot):
		return "Or insuffisant."
	if level == 3 and branch not in [0, 1]:
		return "Choisissez une spécialisation pour atteindre le niveau 4."
	if level < 3 and branch != -1:
		return "La spécialisation se choisit au passage au niveau 4."
	return ""

func upgrade(slot: int, branch: int = -1) -> bool:
	if not upgrade_error(slot, branch).is_empty():
		return false
	var paid: int = upgrade_cost(slot)
	var defender: Dictionary = defenders[slot]
	defender.level += 1
	if defender.level == 4:
		defender.branch = branch
	defender.paid += paid
	gold -= paid
	_refresh_windows()
	_record_action("upgrade",{"slot":slot,"type":defender.type,"instance_id":defender.instance_id,"level":defender.level,"branch":defender.branch,"cost":paid})
	return true

func refund(slot: int) -> int:
	if slot < 0 or slot >= defenders.size() or defenders[slot].is_empty():
		return 0
	return int(floor(defenders[slot].paid * 70.0 / 100.0))

func sell(slot: int) -> bool:
	if not can_build() or refund(slot) <= 0:
		return false
	var unit: Dictionary = defenders[slot].duplicate(true)
	var received: int = refund(slot)
	gold += received
	defenders[slot] = {}
	_refresh_windows()
	_record_action("sell",{"slot":slot,"type":unit.type,"instance_id":unit.instance_id,"received":received,"invested":unit.paid})
	return true

func start() -> bool:
	if phase != "preparation":
		return false
	for entry in spawn_schedule:
		if entry.has("route_id") and route_by_id(entry.route_id).is_empty(): return false
	if initial_rng_state.is_empty():
		initial_rng_seed = str(rng.seed)
		initial_rng_state = str(rng.state)
	var army: Array[Dictionary] = []
	for slot in range(defenders.size()):
		var unit: Dictionary = defenders[slot]
		if not unit.is_empty(): army.append({"slot":slot,"type":unit.type,"level":unit.level,"branch":unit.branch,"paid":unit.paid,"instance_id":unit.instance_id})
	_wave_record = {"wave":wave,"hp_before":fortress_hp,"max_hp":max_hp,"income_before":total_income,"army":army,"bonuses":bonuses.duplicate(),"planned":spawn_schedule.size(),"damage_taken":0}
	_wave_record["performance"] = Metrics.create(army)
	_hold_spawns_for_rockfall()
	phase = "combat"
	for defender in defenders:
		if not defender.is_empty():
			defender.ready_at = 0.0
	_record_action("wave_start",{"army":army.duplicate(true),"bonuses":bonuses.duplicate()})
	eruption_next = 1
	storm_next = 0
	affix_next = 0
	recall_next = 0
	flood_start = -1.0
	_resolve_instant()
	return true

func advance(seconds: float) -> void:
	if not active or seconds <= 0.0 or not is_finite(seconds):
		return
	var target_time: float = elapsed + seconds
	# Résoudre les événements à leur instant exact, même si un écran saute une image.
	while active:
		var next_time: float = _next_event_time()
		if next_time > target_time + EPS:
			elapsed = target_time
			_update_positions()
			return
		elapsed = maxf(elapsed, next_time)
		_resolve_instant()

## Ralentissement (unités entravantes de la boutique) : la vitesse est multipliée par SLOW_FACTOR tant que `slow_until` n'est pas atteint.
## La position reste une forme fermée du temps : distance = vitesse × (t − apparition − retard cumulé − (1 − facteur) × durée ralentie).
## La fin d'un ralentissement est un événement du moteur, donc le résultat ne dépend pas du pas de simulation.
const SLOW_FACTOR := 0.6

func _end_slows() -> void:
	for enemy in enemies:
		if enemy.has("slow_until") and float(enemy.slow_until) <= elapsed+EPS:
			enemy.delay = float(enemy.get("delay",0.0))+(1.0-SLOW_FACTOR)*(float(enemy.slow_until)-float(enemy.slow_start))
			enemy.erase("slow_until");enemy.erase("slow_start")

## Chausse-trappes (R-40, 3 s) et Temps suspendu (R-60, 8 s), depuis la v0.254 : ralenti au premier tir direct reçu, une seule fois par ennemi.
func _trap_on_first_hit(enemy: Dictionary) -> void:
	if not rules_v254 or enemy.has("trap_hit") or not (B_CALTROPS in bonuses or B_STASIS in bonuses): return
	enemy.trap_hit = true
	_slow_enemy(enemy,STASIS_HIT_SECONDS if B_STASIS in bonuses else CALTROPS_HIT_SECONDS)

func _slow_enemy(enemy: Dictionary, seconds: float) -> void:
	if Champions.has_trait(enemy,"immune"): return # Champion Insensible (v0.258)
	var until: float = elapsed+seconds
	if enemy.has("slow_until"): enemy.slow_until = maxf(float(enemy.slow_until),until)
	else:
		enemy.slow_start = elapsed
		enemy.slow_until = until

static func enemy_is_slowed(enemy: Dictionary) -> bool:
	return enemy.has("slow_until")

## Instant où l'ennemi atteint la distance `d` sur sa route, compte tenu du ralentissement en cours (les ralentissements futurs recalculent à leur événement).
func time_at_distance(enemy: Dictionary, d: float) -> float:
	if flood_start >= 0.0 or enemy.has("boost_until"): return _time_piecewise(enemy,d)
	var speed: float = float(enemy.get("speed",1.0))
	var delay: float = float(enemy.get("delay",0.0))
	if enemy.has("slow_until"):
		var start: float = float(enemy.slow_start)
		var slowed: float = (d/speed+float(enemy.spawn_time)+delay-(1.0-SLOW_FACTOR)*start)/SLOW_FACTOR
		if slowed <= float(enemy.slow_until): return slowed
		return float(enemy.spawn_time)+delay+(1.0-SLOW_FACTOR)*(float(enemy.slow_until)-start)+d/speed
	return float(enemy.spawn_time)+delay+d/speed

func distance_at(enemy: Dictionary, t: float) -> float:
	var speed: float = float(enemy.get("speed",1.0))
	var base: float = t-float(enemy.spawn_time)
	if enemy.has("delay"): base -= float(enemy.delay)
	if enemy.has("slow_until") and t > float(enemy.slow_start): base -= (1.0-SLOW_FACTOR)*(minf(t,float(enemy.slow_until))-float(enemy.slow_start))
	if flood_start >= 0.0: base += _flood_rate()*maxf(0.0,minf(t,_flood_end())-maxf(flood_start,float(enemy.spawn_time)))
	if enemy.has("boost_until") and t > float(enemy.boost_start): base += float(enemy.boost_rate)*(minf(t,float(enemy.boost_until))-float(enemy.boost_start))
	return clampf(base*speed,0.0,enemy_route_length(enemy))

func _next_event_time() -> float:
	var next_time: float = INF
	if spawned < spawn_schedule.size():
		next_time = spawn_schedule[spawned].time
	for curse in curses:
		next_time = minf(next_time, curse.next_at)
	if eruption_enabled(): next_time = minf(next_time,eruption_time(eruption_next))
	if storm_enabled(): next_time = minf(next_time,storm_boundary_time(storm_next))
	if flood_enabled(): next_time = minf(next_time,_flood_end() if flood_start >= 0.0 else affix_shift("flood")+float(affix_of("flood").interval)*(_pulse_count("flood")+1))
	for id in ["alarm","updraft"]:
		if not affix_of(id).is_empty(): next_time = minf(next_time,affix_shift(id)+float(affix_of(id).interval)*(_pulse_count(id)+1))
	for enemy in enemies:
		next_time = minf(next_time, time_at_distance(enemy,enemy_route_length(enemy)))
		if enemy.has("slow_until") and float(enemy.slow_until) > elapsed+EPS: next_time = minf(next_time,float(enemy.slow_until))
		if enemy.has("boost_until") and float(enemy.boost_until) > elapsed+EPS: next_time = minf(next_time,float(enemy.boost_until))
		if _pulsing_champion(enemy): next_time = minf(next_time,champion_pulse_next)
	for defender in defenders:
		if defender.is_empty():
			continue
		for enemy in enemies:
			for window in _reachable_windows(defender,enemy):
				var first: float = maxf(defender.ready_at, time_at_distance(enemy,window.first))
				var last: float = time_at_distance(enemy,window.last)
				if first > elapsed + EPS and first <= last + EPS:
					next_time = minf(next_time, first)
	return next_time

func _update_positions() -> void:
	for enemy in enemies:
		var previous: float = enemy.distance
		enemy.distance = distance_at(enemy,elapsed)
		if enemy.get("type",1) == Drowned.TYPE and enemy.hp < enemy.max_hp:
			# Régénération exacte par tronçon inondé : même résultat quel que soit le pas de temps.
			enemy.hp = minf(enemy.max_hp,enemy.hp+Drowned.regenerated(map_definition.get("flooded",[]),str(enemy.get("route_id","")),enemy.max_hp,enemy.speed,previous,enemy.distance))

func enemy_in_water(enemy: Dictionary) -> bool:
	return enemy.get("type",1) == Drowned.TYPE and Drowned.in_water(map_definition.get("flooded",[]),str(enemy.get("route_id","")),enemy.distance)

func _resolve_instant() -> void:
	_end_slows()
	_end_flood()
	_end_boosts()
	# 1. Apparitions et positions ; les arrivants restent ciblables jusqu'à la phase 4.
	while spawned < spawn_schedule.size() and spawn_schedule[spawned].time <= elapsed + EPS:
		var entry: Dictionary = spawn_schedule[spawned]
		var enemy: Dictionary = make_enemy(spawned, entry.type, entry.time,faction,enemy_hp_percent)
		if not routes.is_empty(): enemy.route_id = spawn_route_id(spawned,entry)
		_heroic_spawn(enemy,true)
		# Chausse-trappes (R-40, 2 s) et Temps suspendu (R-60, 4 s) : ralenti dès l'apparition avant la v0.254 ; depuis, au premier tir direct reçu (`_trap_on_first_hit`).
		var entry_slow: float = 0.0 if rules_v254 else 4.0 if B_STASIS in bonuses else 2.0 if B_CALTROPS in bonuses else 0.0
		if entry_slow > 0.0: _slow_enemy(enemy,entry_slow)
		if champion_chapter > 0:
			var champion_plan: Dictionary = champion_plan_for_wave()
			if not champion_plan.is_empty() and int(champion_plan.index) == spawned: _make_champion(enemy,champion_plan.traits)
		enemies.append(enemy)
		spawned += 1
	_boost_scorpions_in_storm()
	_update_positions()
	_biome_affix_pulses()
	_champion_pulses()
	# 1 bis. Éruptions (affixe) : le défenseur frappé ne tire plus avant la fin de sa désactivation.
	while eruption_enabled() and eruption_time(eruption_next) <= elapsed + EPS:
		var struck: int = eruption_slot(eruption_next)
		if struck >= 0:
			defenders[struck].ready_at = maxf(float(defenders[struck].ready_at),eruption_time(eruption_next)+float(affix_of("eruptions").duration))
			event_log.append("%.9f éruption %d emplacement %d" % [elapsed,eruption_next,struck])
		eruption_next += 1
	# 1 ter. Tempête de sable (affixe) : les frontières de rafale sont des événements ; les fenêtres de portée suivent l'instant courant.
	while storm_enabled() and storm_boundary_time(storm_next) <= elapsed + EPS:
		event_log.append("%.9f tempête %d %s" % [elapsed,storm_next/2+1,"fin" if storm_next%2 == 1 else "début"])
		storm_next += 1
	# 2. Anciens ticks additionnés, puis morts retirés avant le choix des nouveaux tirs.
	var damage: Dictionary = {}
	var hits: Array[Dictionary] = []
	var pending: Array[Dictionary] = []
	for curse in curses:
		if curse.next_at <= elapsed + EPS:
			_add_damage(damage, curse.enemy_id, curse.damage)
			hits.append({"source_id":curse.source_id,"enemy_id":curse.enemy_id,"component":"curse","amount":curse.damage})
			event_log.append("%.9f tick source %d cible %d" % [elapsed, curse.source_id, curse.enemy_id])
			curse.ticks_left -= 1
			curse.next_at += 1.0
		if curse.ticks_left > 0:
			pending.append(curse)
	curses = pending
	_apply_damage(damage,hits)
	# 3. Tous les défenseurs visent le même état des survivants, sans ordre privilégié.
	damage = {}
	hits = []
	var applications: Array[Dictionary] = []
	for slot in range(defenders.size()):
		var defender: Dictionary = defenders[slot]
		if defender.is_empty() or defender.ready_at > elapsed + EPS:
			continue
		var stats: Dictionary = get_stats(slot)
		var targets: Array[Dictionary] = []
		for enemy in enemies:
			for window in _reachable_windows(defender,enemy):
				if enemy.distance >= window.first - EPS and enemy.distance <= window.last + EPS:
					targets.append(enemy)
					break
		if targets.is_empty():
			continue
		targets.sort_custom(_target_priority)
		var primary: Dictionary = targets[0]
		var impact: Vector2 = enemy_position(primary)
		defender.last_target_position = impact
		var direct_damage: float = damage_for(stats,"direct",primary)
		_add_damage(damage, primary.id, direct_damage)
		hits.append({"source_id":defender.instance_id,"enemy_id":primary.id,"component":"direct","amount":direct_damage})
		if float(stats.get("slow_seconds",0.0)) > 0.0: _slow_enemy(primary,float(stats.slow_seconds))
		_trap_on_first_hit(primary)
		# Pillage posé par ce tir : « new » si la cible n'était pas pillée, « renewed » sinon (lu par la vue pour le badge du Pillard gobelin, sans effet sur le combat).
		var loot_state: String = "renewed" if float(primary.get("loot_until",-1.0)) >= elapsed else "new"
		if float(stats.get("loot_seconds",0.0)) > 0.0:
			primary.loot_until = elapsed+float(stats.loot_seconds)
			primary.loot_bonus = maxf(float(primary.get("loot_bonus",0.0)),float(stats.get("loot_bonus",0.0)))
		# Volatilité posée par ce tir : « new » si la cible n'était pas volatile, « renewed » sinon (lu par la vue pour le badge du Gobelin des braises, sans effet sur le combat).
		var volatile_state: String = "renewed" if float(primary.get("volatile_until",-1.0)) >= elapsed else "new"
		if float(stats.get("volatile_seconds",0.0)) > 0.0:
			primary.volatile_until = elapsed+float(stats.volatile_seconds)
			primary.volatile_damage = maxf(float(primary.get("volatile_damage",0.0)),float(stats.get("volatile_damage",0.0)))
			primary.volatile_radius = maxf(float(primary.get("volatile_radius",0.0)),float(stats.get("volatile_radius",1.0)))
		# Marque posée par ce tir : « new » si la cible n'était pas marquée, « renewed » sinon (lu par la vue pour le losange de l'Éclaireur-observateur, sans effet sur le combat).
		var mark_state: String = "renewed" if float(primary.get("marked_until",-1.0)) > elapsed else "new"
		var placed_mark: bool = float(stats.get("mark_seconds",0.0)) > 0.0 or B_HUNTMARK in bonuses
		if float(stats.get("mark_seconds",0.0)) > 0.0:
			if not Champions.has_trait(primary,"immune"): primary.marked_until = elapsed+float(stats.mark_seconds)
			primary.mark_bonus = maxf(float(primary.get("mark_bonus",0.0)),float(stats.get("mark_bonus",0.0)))
		elif B_HUNTMARK in bonuses:
			# Marque du chasseur (R-51) : tout tir direct marque sa cible 3 s, +10 % de dégâts des autres défenseurs ; une marque plus forte ou plus longue est conservée.
			if not Champions.has_trait(primary,"immune"): primary.marked_until = maxf(float(primary.get("marked_until",-1.0)),elapsed+3.0)
			primary.mark_bonus = maxf(float(primary.get("mark_bonus",0.0)),0.10)
		var shot: Dictionary = {"time": elapsed, "slot": slot, "type": defender.type,
			"target_id": primary.id, "from": slots[slot], "to": impact, "secondary": [], "radius": stats.radius}
		if placed_mark: shot.mark = mark_state
		if float(stats.get("loot_seconds",0.0)) > 0.0: shot.loot = loot_state
		if float(stats.get("volatile_seconds",0.0)) > 0.0: shot.volatile = volatile_state
		event_log.append("%.9f tir E%d cible %d" % [elapsed, slot + 1, primary.id])
		if family(defender.type) in [2, 3, 4]:
			var hit_ids: Array[int] = [primary.id]
			var origin: Dictionary = primary
			for hit in range(stats.secondary_cap):
				var candidates: Array[Dictionary] = []
				for enemy in enemies:
					var squared: float = enemy_separation_squared(origin,enemy)
					if enemy.id not in hit_ids and squared < stats.radius * stats.radius and not enemy_underground(enemy):
						candidates.append({"enemy": enemy, "squared": squared})
				if candidates.is_empty():
					break
				candidates.sort_custom(_nearby_priority)
				var victim: Dictionary = candidates[0].enemy
				var secondary_damage: float = damage_for(stats,"secondary",victim)
				_add_damage(damage, victim.id, secondary_damage)
				hits.append({"source_id":defender.instance_id,"enemy_id":victim.id,"component":"secondary","amount":secondary_damage})
				hit_ids.append(victim.id)
				shot.secondary.append(enemy_position(victim))
				# Les explosions restent centrées sur l'impact ; les ricochets avancent.
				if family(defender.type) == 3:
					origin = victim
		if family(defender.type) == 5 or (burn_for_all_curse_units and family(defender.type) == 2 and float(stats.get("curse_damage",0.0)) > 0.0):
			applications.append({"source_id": defender.instance_id, "enemy_id": primary.id, "damage": damage_for(stats,"curse",primary)})
		shots.append(shot)
		defender.ready_at = elapsed + stats.interval
	_apply_damage(damage,hits)
	for application in applications:
		if _has_enemy(application.enemy_id):
			_apply_curse(application.source_id, application.enemy_id, application.damage)
	# 4. Les survivants arrivés infligent leurs dégâts sans récompense.
	var survivors: Array[Dictionary] = []
	var arrival_damage: int = 0
	for enemy in enemies:
		if enemy.distance >= enemy_route_length(enemy) - EPS:
			escaped += 1
			total_escaped += 1
			if not routes.is_empty():
				var route_id: String = enemy.route_id
				arrivals_by_route[route_id] = arrivals_by_route.get(route_id, 0)+1
				wave_arrivals_by_route[route_id] = wave_arrivals_by_route.get(route_id, 0)+1
			if wall_wave != wave: wall_wave = wave;wall_blocked = 0
			if B_GATE in bonuses and gate_wave != wave:
				# Herse (R-47) : le premier ennemi qui atteint la forteresse dans la vague ne lui inflige aucun dégât.
				gate_wave = wave
				event_log.append("%.9f herse %d" % [elapsed, enemy.id])
			elif H_WALL in bonuses and wall_blocked < int(hv("wall")):
				# Muraille vivante (v0.260) : les trois premiers passages de la vague (après la Herse) sont sans dégâts.
				wall_blocked += 1
				event_log.append("%.9f muraille %d" % [elapsed, enemy.id])
			else:
				arrival_damage += enemy.get("fortress_damage", 1)
				if int(enemy.get("type",1)) == Attackers.CRAB: _steal_gold(enemy)
			event_log.append("%.9f arrivee %d" % [elapsed, enemy.id])
		else:
			survivors.append(enemy)
	enemies = survivors
	_purge_curses()
	# PV perdus au combat (v0.291) : relevé pour le bilan, sans les soins de la vague que compte l'écart `hp_lost`.
	if not _wave_record.is_empty(): _wave_record.damage_taken = int(_wave_record.get("damage_taken",0))+mini(fortress_hp,arrival_damage)
	fortress_hp = maxi(0, fortress_hp - arrival_damage)
	if fortress_hp == 0 and B_LASTSTAND in bonuses and not last_stand_used:
		# Dernier souffle (R-53) : une fois par partie, la forteresse reste debout à 1 PV et regagne 10 PV.
		last_stand_used = true
		var saved: Dictionary = last_stand_outcome() # version Horde (v0.271) : +6 PV maximum et soin complet
		max_hp = int(saved.max)
		fortress_hp = int(saved.hp)
		event_log.append("%.9f dernier souffle" % elapsed)
	# 5. Défaite prioritaire sur le choix, la fin et la victoire.
	if fortress_hp == 0:
		phase = "defeat"
	elif spawned == spawn_schedule.size() and enemies.is_empty():
		_wave_cleared_bonuses()
		if wave == 10:
			phase = "victory"
		elif wave in bonus_waves():
			_offer_bonus()
		else:
			phase = "finished"
	if not active: _finish_wave_record()

## Effets de fin de vague gagnée : Réparations (R-41, +2 PV sans dépasser le maximum) et Intérêts (R-43, +10 % de l'or possédé, 25 au plus, arrondi inférieur, compté dans les gains).
func _wave_cleared_bonuses() -> void:
	# Réparations et Pacte de sang : même calcul que l'aperçu des offres (`wave_end_fortress`, v0.314) ; la Forge ne touche pas la forteresse.
	var outcome: Dictionary = wave_end_fortress(bonuses)
	if int(outcome.repaired) != fortress_hp:
		repaired_total += int(outcome.repaired)-fortress_hp # gain effectif, mesuré avant le Pacte (v0.307)
		fortress_hp = int(outcome.repaired)
		event_log.append("%.9f réparations" % elapsed)
	if B_INTEREST in bonuses:
		var interest: int = interest_gain(gold)
		if interest > 0:
			gold += interest
			total_income += interest
			event_log.append("%.9f intérêts +%d" % [elapsed, interest])
	if H_FORGE in bonuses: # Forge ardente (v0.260) : le défenseur de plus bas niveau (premier emplacement à égalité) gagne un niveau, jusqu'au niveau 3.
		var lowest: int = forge_target() # même choix que l'aperçu de l'offre (v0.315)
		if lowest >= 0:
			defenders[lowest].level = int(defenders[lowest].level)+1
			event_log.append("%.9f forge %d niveau %d" % [elapsed, lowest, int(defenders[lowest].level)])
			_refresh_windows()
	if int(outcome.max) != max_hp: # Pacte de sang (v0.260) : −1 PV maximum par vague gagnée, jamais sous 1.
		max_hp = int(outcome.max)
		pact_cut_total += maxi(0,fortress_hp-max_hp) # PV actuels qui suivent le nouveau plafond (v0.307)
		fortress_hp = mini(fortress_hp,max_hp)
		event_log.append("%.9f pacte %d" % [elapsed, max_hp])

func _finish_wave_record() -> void:
	if _wave_record.is_empty() or _wave_record.wave != wave: return
	var record: Dictionary = _wave_record.duplicate(true)
	record.planned = planned_enemies()
	if not routes.is_empty():
		record["arrivals_by_route"] = wave_arrivals_by_route.duplicate()
	record.merge({"hp_after":fortress_hp,"hp_lost":record.hp_before-fortress_hp,"income":total_income-record.income_before,"killed":killed,"escaped":escaped,"spawned":spawned+extra_enemies,"remaining":enemies.size(),"seconds":elapsed,"result":"defeat" if phase == "defeat" else "cleared"})
	wave_history.append(record)
	_record_action("wave_end",{"result":record.result,"killed":killed,"escaped":escaped,"income":record.income,"seconds":elapsed})
	_wave_record.clear()

func _has_enemy(id: int) -> bool:
	for enemy in enemies:
		if enemy.id == id:
			return true
	return false

func _purge_curses() -> void:
	var surviving: Array[Dictionary] = []
	for curse in curses:
		if _has_enemy(curse.enemy_id):
			surviving.append(curse)
	curses = surviving

## Origine visuelle des dégâts de chaque ennemi (type du défenseur et composante) : observation pour le rendu, qui recale l'affichage sur l'arrivée du projectile. Sans effet de jeu.
var _damage_sources: Dictionary = {}

func _record_damage_sources(hits: Array) -> void:
	_damage_sources.clear()
	for hit in hits:
		var composante: String = str(hit.get("component",""))
		if _damage_sources.has(hit.enemy_id) and (composante == "curse" or _damage_sources[hit.enemy_id].component != "curse"): continue
		var type: int = -1
		for defender in defenders:
			if not defender.is_empty() and int(defender.get("instance_id",-2)) == int(hit.get("source_id",-1)): type = int(defender.type);break
		_damage_sources[hit.enemy_id] = {"source_type":type,"component":composante}

func _apply_damage(damage: Dictionary, hits: Array = []) -> void:
	_record_damage_sources(hits)
	var miasma: float = miasma_factor_now()
	if miasma < 1.0: # Vapeurs toxiques : tous les dégâts infligés pendant la fenêtre sont réduits.
		var weakened: Dictionary = {}
		for id in damage: weakened[id] = float(damage[id])*miasma
		var reduced: Array = []
		for hit in hits:
			var copy: Dictionary = hit.duplicate()
			copy.amount = float(hit.amount)*miasma
			reduced.append(copy)
		damage = weakened;hits = reduced
	if enemies.any(func(enemy): return enemy.get("type",1) == Banks.GUARD_TYPE):
		var positions: Dictionary = {}
		for enemy in enemies: positions[enemy.id] = enemy_position(enemy)
		var redirected: Dictionary = Banks.redirect(enemies,damage,hits,positions)
		damage = redirected.damage;hits = redirected.hits
		for transfer in redirected.transfers:
			if transfer.amount <= 0.0: continue
			protection_events.append({"time":elapsed,"from":positions[transfer.protected_id],"to":positions[transfer.guardian_id],
				"amount":transfer.amount,"guardian_id":transfer.guardian_id,"protected_id":transfer.protected_id})
		while protection_events.size() > 24: protection_events.pop_front()
	if (not affix_of("alarm").is_empty() or champion_chapter > 0) and H_PIERCE not in bonuses: # Perce-armures (v0.260) : boucliers ignorés
		var shielded: Dictionary = _absorb_shields(damage,hits)
		damage = shielded.damage;hits = shielded.hits
	Metrics.credit(_wave_record.get("performance",[]),enemies,damage,hits)
	var survivors: Array[Dictionary] = []
	var blasts: Array[Dictionary] = []
	for enemy in enemies:
		var hp_before: float = enemy.hp
		enemy.hp -= damage.get(enemy.id, 0.0)
		# Exécution (R-45) : un ennemi touché qui tombe sous 10 % de ses PV maximum est achevé, sauf le boss.
		if B_EXECUTE in bonuses and enemy.hp < hp_before and enemy.hp > 0.0 and enemy.hp < 0.10*float(enemy.max_hp)-EPS and int(enemy.get("type",1)) != 7:
			enemy.hp = 0.0
			event_log.append("%.9f exécution %d" % [elapsed, enemy.id])
		if enemy.hp < hp_before:
			if enemy.get("champion",false): enemy.last_hit_at = elapsed # Régénération du champion : seulement après 2 s sans être touché.
			var origin: Dictionary = _damage_sources.get(enemy.id,{})
			damage_events.append({"time":elapsed,"enemy_id":enemy.id,"hp_before":hp_before,"hp_after":maxf(0.0,enemy.hp),"source_type":int(origin.get("source_type",-1)),"component":str(origin.get("component",""))})
		_settle_enemy(enemy,survivors,blasts)
	# Réaction en chaîne : un ennemi marqué « volatile » qui meurt explose et blesse ses voisins ; les explosions peuvent en provoquer d'autres, chaque ennemi n'explose qu'une fois.
	while not blasts.is_empty():
		var next_blasts: Array[Dictionary] = []
		var remaining: Array[Dictionary] = []
		for enemy in survivors:
			var splash := 0.0
			for blast in blasts:
				if blast.source.id != enemy.id and not enemy_underground(enemy) and enemy_separation_squared(blast.source,enemy) <= blast.radius*blast.radius: splash += blast.damage
			if splash > 0.0:
				splash = _mitigated(enemy,splash)
				var before: float = enemy.hp
				enemy.hp -= splash
				damage_events.append({"time":elapsed,"enemy_id":enemy.id,"hp_before":before,"hp_after":maxf(0.0,enemy.hp)})
			_settle_enemy(enemy,remaining,next_blasts)
		survivors = remaining
		blasts = next_blasts
	_drain_souls(enemies,survivors)
	if H_PLAGUE in bonuses: _spread_plague(enemies,survivors)
	enemies = survivors
	_purge_curses()

## Fléau (v0.260) : la malédiction d'un ennemi mort passe, entière, à l'ennemi survivant le plus proche à 2 cases ou moins, s'il n'a pas déjà celle de cette source.
func _spread_plague(before: Array, after: Array) -> void:
	var alive: Dictionary = {}
	for enemy in after: alive[enemy.id] = enemy
	var by_id: Dictionary = {}
	for enemy in before: by_id[enemy.id] = enemy
	for curse in curses:
		if alive.has(curse.enemy_id) or not by_id.has(curse.enemy_id): continue
		var dead: Dictionary = by_id[curse.enemy_id]
		var best: Dictionary = {}
		var best_distance: float = PLAGUE_RADIUS*PLAGUE_RADIUS+EPS
		for enemy in after:
			if curses.any(func(other): return other.source_id == curse.source_id and other.enemy_id == enemy.id): continue
			var separation: float = enemy_separation_squared(dead,enemy)
			if separation <= best_distance and (best.is_empty() or separation < best_distance or int(enemy.id) < int(best.id)):
				best = enemy;best_distance = separation
		if not best.is_empty():
			event_log.append("%.9f fléau %d vers %d" % [elapsed,dead.id,best.id])
			curse.enemy_id = best.id

## Règle d'un ennemi après dégâts : relève du revenant (une seule fois), élimination avec or (pillage et brume marine compris) et explosion éventuelle, sinon survie.
func _settle_enemy(enemy: Dictionary, survivors: Array[Dictionary], blasts: Array[Dictionary]) -> void:
	if enemy.hp <= 0.0 and enemy.get("type",1) == Revenant.TYPE and not enemy.get("risen",false):
		# Le revenant se relève une seule fois avec la moitié de ses PV maximum ; aucune récompense ni élimination comptée à cet instant.
		enemy.risen = true
		enemy.risen_at = elapsed # Observation visuelle : lance l'animation de relève.
		enemy.risen_distance = enemy.distance # Observation visuelle : point de chute, où l'affichage appuie la relève.
		enemy.hp = enemy.max_hp*Revenant.RISE_FRACTION
		event_log.append("%.9f relève %d" % [elapsed, enemy.id])
		survivors.append(enemy)
		return
	if enemy.hp <= 0.0 and Champions.has_trait(enemy,"revenant") and not enemy.get("risen",false):
		# Champion Revenant : se relève une seule fois avec 40 % de ses PV maximum, comme le revenant de la Nécropole.
		enemy.risen = true
		enemy.risen_at = elapsed
		enemy.risen_distance = enemy.distance
		enemy.hp = enemy.max_hp*Champions.REVENANT_FRACTION
		event_log.append("%.9f relève champion %d" % [elapsed, enemy.id])
		survivors.append(enemy)
		return
	if enemy.hp <= 0.0:
		var origin_of_death: Dictionary = _damage_sources.get(enemy.id,{})
		elimination_events.append({"time":elapsed,"enemy_id":enemy.id,"type":enemy.get("type",1),"point":enemy_position(enemy),"distance":enemy.distance,"route_id":str(enemy.get("route_id","")),"source_type":int(origin_of_death.get("source_type",-1)),"component":str(origin_of_death.get("component",""))})
		if int(origin_of_death.get("source_type",-1)) == WARLORD_TYPE: elimination_events[-1].walk = enemy.duplicate() # marche affichée jusqu'à l'arrivée de l'étincelle (v0.274, rendu seulement)
		if int(enemy.get("type",1)) == Attackers.IBEX and enemy.get("charged",false) and enemy.has("boost_until"): # posture de charge figée à l'élimination (v0.265, rendu seulement)
			for key in ["charged","boost_start","boost_until","boost_rate"]: elimination_events[-1][key] = enemy[key]
		killed += 1
		total_killed += 1
		var base: int = enemy.get("reward", 3)
		if B_BOUNTY in bonuses: base += 2 # Prime de guerre (R-52), avant les autres modificateurs d'or
		if float(enemy.get("loot_until",-1.0)) >= elapsed-EPS: base = roundi(float(base)*(1.0+float(enemy.get("loot_bonus",0.0))))
		if B_LOOT in bonuses: base = roundi(float(base)*1.25) # Prime de butin (R-36)
		var reward: int = kill_reward(base)
		if enemy.get("champion",false) and H_CHAMPION_GOLD in bonuses: reward += int(hv("champion_gold")) # Prime des champions (v0.260)
		gold += reward
		total_income += reward
		event_log.append("%.9f mort %d +%d" % [elapsed, enemy.id, reward])
		if float(enemy.get("volatile_until",-1.0)) >= elapsed-EPS and not enemy.get("exploded",false):
			enemy.exploded = true
			event_log.append("%.9f explosion %d" % [elapsed, enemy.id])
			explosion_events.append({"time":elapsed,"position":enemy_position(enemy),"radius":float(enemy.get("volatile_radius",1.0))})
			while explosion_events.size() > 24: explosion_events.pop_front()
			blasts.append({"source":enemy,"damage":float(enemy.get("volatile_damage",0.0)),"radius":float(enemy.get("volatile_radius",1.0))})
		if H_CHAIN in bonuses and not enemy.get("chained",false):
			# Charges en chaîne (v0.260) : chaque mort explose, 25 % des PV maximum de la victime à 1,2 case ; une seule fois par ennemi.
			enemy.chained = true
			event_log.append("%.9f chaîne %d" % [elapsed, enemy.id])
			explosion_events.append({"time":elapsed,"position":enemy_position(enemy),"radius":float(hv("chain_radius"))})
			while explosion_events.size() > 24: explosion_events.pop_front()
			blasts.append({"source":enemy,"damage":float(enemy.max_hp)*float(hv("chain_fraction")),"radius":float(hv("chain_radius"))})
		if int(enemy.get("type",1)) == Attackers.GOLEM: _burst_golem(enemy,survivors)
		if enemy.get("champion",false): _champion_death(enemy,survivors)
	else:
		if int(enemy.get("type",1)) == Attackers.IBEX and not enemy.get("charged",false) and float(enemy.hp) < float(enemy.max_hp)*Attackers.CHARGE_THRESHOLD: _start_charge(enemy)
		survivors.append(enemy)

## Bouquetin des crêtes : une seule charge, dès qu'il passe sous la moitié de ses PV.
func _start_charge(enemy: Dictionary) -> void:
	enemy.charged = true
	enemy.boost_start = elapsed
	enemy.boost_until = elapsed+Attackers.CHARGE_SECONDS
	enemy.boost_rate = Attackers.CHARGE_RATE
	event_log.append("%.9f charge %d" % [elapsed, enemy.id])
	_affix_event({"kind":"charge","at":enemy_position(enemy)})

## Golem de magma : à sa mort, deux Braises repartent de sa position, sur sa route. Elles comptent comme des ennemis de la vague.
func _burst_golem(golem: Dictionary, survivors: Array[Dictionary]) -> void:
	event_log.append("%.9f éclatement %d" % [elapsed, golem.id])
	_affix_event({"kind":"burst","at":enemy_position(golem)})
	for index in range(Attackers.EMBERS):
		var ember: Dictionary = make_enemy(Attackers.FIRST_EXTRA_ID+extra_enemies,Attackers.EMBER,elapsed,faction,enemy_hp_percent)
		_heroic_spawn(ember,false)
		extra_enemies += 1
		if golem.has("route_id"): ember.route_id = golem.route_id
		var start: float = maxf(0.0,float(golem.distance)-index*Attackers.EMBER_SPACING)
		ember.distance = start
		ember.delay = -start/float(ember.speed)
		ember.birth = {"golem":golem.id,"index":index,"distance":start} # naissance affichée à l'éclatement (v0.272, rendu seulement)
		var entry_slow: float = 0.0 if rules_v254 else 4.0 if B_STASIS in bonuses else 2.0 if B_CALTROPS in bonuses else 0.0
		if entry_slow > 0.0: _slow_enemy(ember,entry_slow)
		survivors.append(ember)

## Bonus héroïques à l'apparition (v0.260) : Hiver éternel (vitesse ×0,8) pour tout ennemi ; Sceau des anciens (PV ×0,6) pour les attaquants rappelés
## du calendrier de la vague. Les types rappelés ne sont jamais des attaquants propres au biome de la mission.
func _heroic_spawn(enemy: Dictionary, scheduled: bool) -> void:
	if H_WINTER in bonuses: enemy.speed = float(enemy.speed)*float(hv("winter"))
	if scheduled and H_SEAL in bonuses and recalled_attackers.any(func(group): return int(group[1]) == int(enemy.type)):
		enemy.max_hp = float(enemy.max_hp)*float(hv("seal_hp"))
		enemy.hp = enemy.max_hp

## Champion de la vague en cours (v0.258) : tiré une fois par vague avec la graine de la partie (`Champions.plan`), sans toucher au générateur des bonus.
func champion_plan_for_wave() -> Dictionary:
	if champion_chapter <= 0: return {}
	if not _champion_plans.has(wave):
		_champion_plans[wave] = Champions.plan(spawn_schedule,wave,champion_chapter,posmod(int(initial_rng_seed),2147483629))
	return _champion_plans[wave]

## Transforme un ennemi en champion : PV (+50 %, doublés pour le Colosse), or doublé, puis effets permanents des traits.
func _make_champion(enemy: Dictionary, traits: Array) -> void:
	enemy.champion = true
	enemy.traits = traits.duplicate()
	var factor: float = Champions.COLOSSUS_HP_FACTOR if "colossus" in traits else Champions.HP_FACTOR
	enemy.max_hp = float(enemy.max_hp)*factor
	enemy.hp = enemy.max_hp
	enemy.reward = int(enemy.get("reward",3))*Champions.REWARD_FACTOR
	enemy.last_hit_at = float(enemy.spawn_time)
	if "haste" in traits: enemy.speed = float(enemy.speed)*Champions.HASTE_SPEED
	if "colossus" in traits: enemy.speed = float(enemy.speed)*Champions.COLOSSUS_SPEED
	if "shield" in traits: enemy.shield = float(enemy.max_hp)*Champions.SHIELD_FRACTION
	if "plunderer" in traits: enemy.fortress_damage = int(enemy.get("fortress_damage",1))*Champions.PLUNDER_FACTOR
	event_log.append("%.9f champion %d %s" % [elapsed,enemy.id,",".join(traits)])

func _pulsing_champion(enemy: Dictionary) -> bool:
	return enemy.get("champion",false) and (Champions.has_trait(enemy,"regen") or Champions.has_trait(enemy,"healer") or Champions.has_trait(enemy,"galvanizing"))

## Impulsion d'une seconde : régénération, soins des voisins et élan des voisins. Événement du moteur : même résultat quel que soit le pas.
func _champion_pulses() -> void:
	if champion_chapter <= 0: return
	while champion_pulse_next <= elapsed+EPS:
		for champion in enemies:
			if not _pulsing_champion(champion) or float(champion.hp) <= 0.0: continue
			if Champions.has_trait(champion,"regen") and champion_pulse_next-float(champion.get("last_hit_at",-INF)) >= Champions.REGEN_QUIET-EPS:
				champion.hp = minf(float(champion.max_hp),float(champion.hp)+float(champion.max_hp)*Champions.REGEN_FRACTION)
			for other in enemies:
				if other.id == champion.id or float(other.hp) <= 0.0 or enemy_underground(other) or enemy_separation_squared(champion,other) > Champions.NEAR_RADIUS*Champions.NEAR_RADIUS: continue
				if Champions.has_trait(champion,"healer"): other.hp = minf(float(other.max_hp),float(other.hp)+float(other.max_hp)*Champions.HEAL_FRACTION)
				if Champions.has_trait(champion,"galvanizing") and not other.has("boost_until"):
					other.boost_start = elapsed;other.boost_until = elapsed+Champions.PULSE;other.boost_rate = Champions.GALVANIZE_RATE
		champion_pulse_next += Champions.PULSE

## À la mort d'un champion : Scission (deux petits ennemis à 25 % de ses PV, sur sa route) et Vengeur (élan des voisins pendant 3 s).
func _champion_death(champion: Dictionary, survivors: Array[Dictionary]) -> void:
	if Champions.has_trait(champion,"split"):
		for index in range(Champions.SPLIT_PARTS):
			var part: Dictionary = make_enemy(Attackers.FIRST_EXTRA_ID+extra_enemies,Champions.SPLIT_TYPE,elapsed,faction,enemy_hp_percent)
			_heroic_spawn(part,false)
			extra_enemies += 1
			if champion.has("route_id"): part.route_id = champion.route_id
			part.max_hp = float(champion.max_hp)*Champions.SPLIT_FRACTION
			part.hp = part.max_hp
			var start: float = maxf(0.0,float(champion.distance)-index*Attackers.EMBER_SPACING)
			part.distance = start
			part.delay = -start/float(part.speed)
			survivors.append(part)
		event_log.append("%.9f scission %d" % [elapsed,champion.id])
	if Champions.has_trait(champion,"avenger"):
		for other in enemies+survivors: # ennemis encore présents, y compris ceux pas encore traités dans cet instant et les morceaux d'une Scission
			if other.id == champion.id or float(other.hp) <= 0.0 or other.has("boost_until") or enemy_separation_squared(champion,other) > Champions.AVENGER_RADIUS*Champions.AVENGER_RADIUS: continue
			other.boost_start = elapsed;other.boost_until = elapsed+Champions.AVENGER_SECONDS;other.boost_rate = Champions.AVENGER_RATE
		event_log.append("%.9f vengeur %d" % [elapsed,champion.id])

## Crabe pilleur : vole de l'or en atteignant la forteresse, sans jamais rendre le trésor négatif ; la Herse l'en empêche.
func _steal_gold(enemy: Dictionary) -> void:
	var stolen: int = mini(gold,Attackers.CRAB_THEFT)
	gold -= stolen
	event_log.append("%.9f vol %d -%d" % [elapsed, enemy.id, stolen])
	if stolen > 0: _affix_event({"kind":"theft","at":enemy_position(enemy),"amount":stolen})

## Ennemis de la vague : calendrier et Braises créées en combat.
func planned_enemies() -> int:
	return spawn_schedule.size()+extra_enemies

func _apply_curse(source_id: int, enemy_id: int, damage: float) -> void:
	var surviving: Array[Dictionary] = []
	for curse in curses:
		if curse.source_id != source_id or curse.enemy_id != enemy_id:
			surviving.append(curse)
	surviving.append({"source_id": source_id, "enemy_id": enemy_id,
		"damage": damage, "next_at": elapsed + 1.0, "ticks_left": 3 if B_TENACIOUS in bonuses else 2}) # Malédiction tenace (R-39) : une échéance de plus
	curses = surviving

static func _add_damage(damage: Dictionary, id: int, amount: float) -> void:
	damage[id] = damage.get(id, 0.0) + amount

func _target_priority(a: Dictionary, b: Dictionary) -> bool:
	if not routes.is_empty():
		var first: float = enemy_arrival_delay(a) if route_target_policy=="arrival_time" else enemy_route_length(a)-a.distance
		var second: float = enemy_arrival_delay(b) if route_target_policy=="arrival_time" else enemy_route_length(b)-b.distance
		if first != second: return first < second
		return a.id < b.id
	return _progress_priority(a,b)

func configure_route_target_policy(value: Variant) -> bool:
	# Historical diagnostics only; freeze the rule before any player decision.
	if not value is String or value not in ["arrival_time","remaining_distance"] or routes.is_empty(): return false
	if not action_history.is_empty() or phase!="preparation" or wave!=1 or gold!=INITIAL_GOLD: return false
	route_target_policy=value
	return true

static func _progress_priority(a: Dictionary, b: Dictionary) -> bool:
	if a.distance != b.distance:
		return a.distance > b.distance
	return a.id < b.id

func _nearby_priority(a: Dictionary, b: Dictionary) -> bool:
	if a.squared != b.squared: return a.squared < b.squared
	return _target_priority(a.enemy,b.enemy)

static func _secondary_priority(a: Dictionary, b: Dictionary) -> bool:
	if a.squared != b.squared:
		return a.squared < b.squared
	return _progress_priority(a.enemy, b.enemy)

func point_on_path(progress: float) -> Vector2:
	return position_at(progress, path_points, path_length)

func route_by_id(id: Variant) -> Dictionary:
	if not id is String: return {}
	for route in routes:
		if route.id==id: return route
	return {}

func enemy_route(enemy: Dictionary) -> Dictionary:
	return route_by_id(enemy.get("route_id",""))

func enemy_route_length(enemy: Dictionary) -> float:
	return path_length if routes.is_empty() else float(enemy_route(enemy).path_length)

func enemy_arrival_delay(enemy: Dictionary) -> float:
	if flood_start >= 0.0 or enemy.has("slow_until") or enemy.has("delay") or enemy.has("boost_until"): return maxf(0.0,time_at_distance(enemy,enemy_route_length(enemy))-elapsed)
	return maxf(0.0,enemy_route_length(enemy)-enemy.distance)/float(enemy.get("speed",1.0))

func enemy_route_points(enemy: Dictionary) -> Array[Vector2]:
	if routes.is_empty(): return path_points
	var route: Dictionary = enemy_route(enemy)
	var points: Array[Vector2] = [];points.assign(route.path_points);return points

func enemy_position(enemy: Dictionary) -> Vector2:
	return position_at(enemy.distance,enemy_route_points(enemy),enemy_route_length(enemy))

func enemy_separation_squared(first: Dictionary, second: Dictionary) -> float:
	return Routes.cross_separation_squared(first.distance,enemy_route_points(first),enemy_route_length(first),second.distance,enemy_route_points(second),enemy_route_length(second))

## Fenêtres où ce défenseur peut viser cet ennemi : sa portée, moins les passages sous terre de la taupe.
func _reachable_windows(defender: Dictionary, enemy: Dictionary) -> Array:
	var windows: Array = _windows_for(defender,enemy)
	return windows if int(enemy.get("type",1)) != Attackers.MOLE else Attackers.surface_windows(windows,enemy_route_length(enemy))

## Vrai si l'ennemi est une taupe actuellement sous terre : elle ne peut être ni visée, ni touchée par une zone.
func enemy_underground(enemy: Dictionary) -> bool:
	return int(enemy.get("type",1)) == Attackers.MOLE and Attackers.underground(float(enemy.distance),enemy_route_length(enemy))

func _windows_for(defender: Dictionary, enemy: Dictionary) -> Array:
	var stormy: bool = storm_active_now() and defender.has("storm_windows")
	if not routes.is_empty(): return defender.get("storm_route_windows" if stormy else "route_windows",{}).get(enemy.get("route_id",""),[])
	return defender.storm_windows if stormy else defender.windows

static func coverage_windows(center: Vector2, radius: float, route_points: Array[Vector2] = PATH_POINTS) -> Array[Dictionary]:
	return Routes.coverage_windows(center,radius,route_points)

static func position_components(progress: float, route_points: Array[Vector2] = PATH_POINTS, route_length: float = PATH_LENGTH) -> Dictionary:
	return Routes.position_components(progress,route_points,route_length)

static func separation_squared(first: float, second: float, route_points: Array[Vector2] = PATH_POINTS, route_length: float = PATH_LENGTH) -> float:
	return Routes.separation_squared(first,second,route_points,route_length)

static func position_at(progress: float, route_points: Array[Vector2] = PATH_POINTS, route_length: float = PATH_LENGTH) -> Vector2:
	return Routes.position_at(progress,route_points,route_length)
