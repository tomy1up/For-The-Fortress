extends Node2D
var entry_forecast: Array[Dictionary] = []
var highlighted_entries: Array[int] = []

const Model = preload("res://scripts/valley_model.gd")
const MarshArt = preload("res://scripts/marsh_art.gd")
const SoundPlayer = preload("res://scripts/sound_player.gd")
const SoundDirector = preload("res://scripts/sound_director.gd")
const HordeArt = preload("res://scripts/horde_art.gd")
const AllianceArt = preload("res://scripts/alliance_art.gd")
const EnemyArt = preload("res://scripts/enemy_art.gd")
const EnemyWalkArt = preload("res://scripts/enemy_walk_art.gd")
const SheetAnimations = preload("res://scripts/animation_library.gd")
const RoadTiles = preload("res://scripts/road_tiles.gd")
const TerrainBoard = preload("res://scripts/terrain_board.gd")
const DecorArt = preload("res://scripts/decor_art.gd")
const TombArt = preload("res://scripts/tomb_art.gd")
const ShopArt = preload("res://scripts/shop_art.gd")
const FortressArt = preload("res://scripts/fortress_art.gd")
const WaveCues = preload("res://scripts/wave_cues.gd")
const ORIGIN := Vector2(658, 174)
const AXIS := Vector2(27, 13.5)
const INK := Color("d9e4d7")
const SLOT_FILL := Color("213e3b")
const IMPACT_DURATION := 0.32 # Secondes de simulation, comme les autres effets du combat.
const DAMAGE_TRAIL_DURATION := 0.40
const HIT_FLASH_DURATION := 0.16
const HIT_REACTION_DURATION := 0.28
## Signal bref d'élimination (décision du porteur, 15 novembre 2026, réglages de prototype à confirmer) : bref éclat et fondu d'environ 0,15 s pour les ennemis
## ordinaires, flexion et fondu de 0,25 s pour les élites, traitement long conservé pour les boss. Rendu seulement : aucun effet sur le combat.
const ELIMINATION_DURATION := 0.15
const ELITE_ELIMINATION_DURATION := 0.25
const BOSS_ELIMINATION_DURATION := 0.45
const ELITE_TYPES: Array[int] = [3,5,6,10]
const BOSS_TYPES: Array[int] = [7]
const BURST_MERGE_DISTANCE := 20.0 # px d'écran : des éclats plus proches (et simultanés) n'en forment qu'un
var _ghost_alpha: float = 1.0
var _ghost_squash: float = 1.0
var _ghost_stretch: float = 1.0
const MAX_ELIMINATION_EFFECTS := 24
var elimination_tail: float = 0.0
var sound_player: Node = null
var sound_director: RefCounted = null
## Suivi purement visuel des défenseurs (achat, passage de niveau, revente), cadencé en temps réel : le modèle ne bouge pas en préparation.
var _seen_model: Object = null
var _arm_counts: Dictionary = {} # tirs vus par défenseur (instance_id), pour l'alternance des bras du Lanceur double troll
var _shot_arms: Dictionary = {}
var _arm_last_id: int = 0
var _seen_defenders: Array[Dictionary] = []
var _defender_events: Dictionary = {}
var _sold_ghosts: Array[Dictionary] = []
var level_rings: Dictionary = {} # emplacement -> âge de l'anneau de niveau (Forge ardente, Promotion, Ascension ; v0.307)
var flag_phase: float = 0.0
var frozen_ambient: bool = false # captures et vérifications automatiques : le battement du fanion ne dépend plus du nombre d'images écoulées (images reproductibles)
var model: RefCounted:
	set(value):
		model = value
		reset_royal_animation()
		level_rings.clear()
		_badge_blend.clear()
		terrain_details.assign(scenery_for(model.map_definition) if model != null else [])
var terrain_details: Array[Dictionary] = []
var selected: int = -1
var purchase_preview: Dictionary = {}
var upgrade_preview: Dictionary = {}
var preview_synergy_unit: Dictionary = {}
var inspected_enemy_id: int = -1
var _breach_shift: float = NAN
var _enemy_bars: Array[Rect2] = [] # barres de vie dessinées dans l'image en cours
var royal_hurt_age: float = 2.0
var royal_rally_age: float = 2.0
var breach_feedback: Dictionary = {}:
	set(value):
		breach_feedback = value
		_breach_shift = NAN # la bulle choisit sa place à son prochain dessin
		if int(value.get("damage",0)) > 0 and int(value.get("count",0)) > 0: royal_hurt_age = 0.0

func reset_royal_animation() -> void:
	royal_hurt_age = 2.0;royal_rally_age = 2.0

func signal_wave_started() -> void:
	royal_rally_age = 0.0

var font: Font = ThemeDB.fallback_font

var _terrain_board := TerrainBoard.new()

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_terrain_board)

func _process(delta: float) -> void:
	_track_defenders()
	_age_level_rings(delta)
	_track_double_arms()
	_play_sounds()
	if _sheet_animation_running(): queue_redraw()
	if slot_numbers_remaining > 0.0:
		slot_numbers_remaining = maxf(0.0,slot_numbers_remaining-maxf(0.0,delta))
		queue_redraw()
	royal_hurt_age = minf(2.0,royal_hurt_age+maxf(0.0,delta))
	royal_rally_age = minf(2.0,royal_rally_age+maxf(0.0,delta))
	if not frozen_ambient: flag_phase = fmod(flag_phase+maxf(0.0,delta),TAU)
	if model == null or model.active or model.phase not in ["finished","bonus","victory","defeat"]:
		elimination_tail = 0.0
	elif elimination_tail < elimination_window()+LONGEST_LANDING:
		elimination_tail = minf(elimination_window()+LONGEST_LANDING,elimination_tail+maxf(0.0,delta))
		queue_redraw()

## Sons de combat (banques libres, voir `sound_bank.gd`) : détectés d'après les événements du modèle, jamais écrits dans le modèle.
func _play_sounds() -> void:
	if model == null or not is_inside_tree(): return
	if sound_player == null:
		sound_player = SoundPlayer.new()
		add_child(sound_player)
		sound_director = SoundDirector.new(launch_delay,PROJECTILE_FLIGHT)
	sound_player.play_all(sound_director.update(model))

## Recalage visuel des dégâts (retour du porteur, 16 novembre 2026) : le coup est résolu à l'instant du tir, mais l'affichage (barre de vie, éclat, mort) attend l'arrivée du projectile
## (lâcher différé puis vol). Les dégâts sur la durée (brûlure, malédiction) s'affichent à leur instant. Rendu seulement : le combat ne change pas.
static func damage_landing_delay(event: Dictionary) -> float:
	if str(event.get("component","")) == "curse" or int(event.get("source_type",-1)) < 0: return 0.0
	return launch_delay({"type":int(event.source_type)})+projectile_flight(int(event.source_type))

## Types dont le projectile n'est pas dessiné en vol quand la cible est déjà derrière le point de lâcher à l'écran (à bout portant) : l'impact est alors joué au lâcher, sans attendre le vol.
const NO_FLIGHT_TYPES: Array[int] = [16,19,21,24,26,27,28,32,38,40,41,42,43,44,45,49]
## Types sans projectile ni impact (v0.235) : l'Éclaireur-observateur désigne sa cible au fanion ; ses dégâts et son losange s'affichent au geste pointé (délai de `LAUNCH_DELAYS`).
const SIGNAL_TYPES: Array[int] = [31]
const OBSERVER_TYPE := 31

## Durée de vol visible d'un tir : nulle à bout portant pour les types ci-dessus (le tir passé doit porter la clé `arm` pour le type 27, voir `with_arm`).
static func flight_time(shot: Dictionary) -> float:
	if int(shot.get("type",-1)) in SIGNAL_TYPES: return 0.0
	if int(shot.get("type",-1)) in NO_FLIGHT_TYPES and (project(shot.to).x-shot_origin(shot).x)*shot_facing(shot) <= (WARLORD_NEAR if int(shot.type) == WARLORD_TYPE else 0.0): return 0.0
	return projectile_flight(int(shot.get("type",-1)))

## Vol visible du tir qui a produit un événement (retrouvé d'après son type et son instant), PROJECTILE_FLIGHT par défaut.
func flight_for(source_type: int, time: float) -> float:
	if source_type in SIGNAL_TYPES: return 0.0
	if model == null or source_type not in NO_FLIGHT_TYPES: return projectile_flight(source_type)
	for shot in model.shots:
		if int(shot.get("type",-1)) == source_type and absf(float(shot.get("time",-1.0))-time) < 0.0005: return flight_time(with_arm(shot))
	return projectile_flight(source_type)

## Délai entre le tir et l'arrivée visible du projectile pour un événement (comme `damage_landing_delay`, avec la géométrie du tir quand elle est connue).
func landing_delay(event: Dictionary) -> float:
	if str(event.get("component","")) == "curse" or int(event.get("source_type",-1)) < 0: return 0.0
	return launch_delay({"type":int(event.source_type)})+flight_for(int(event.source_type),float(event.time))

## Âge visuel d'un événement de dégâts ou d'élimination (négatif tant que le projectile n'est pas arrivé).
func event_age(event: Dictionary) -> float:
	return model.elapsed-float(event.time)-landing_delay(event)

## PV affichés : les dégâts dont le projectile n'est pas encore arrivé ne sont pas encore retirés.
func visual_hp(enemy: Dictionary) -> float:
	var shown: float = float(enemy.hp)
	if model == null: return shown
	for index in range(model.damage_events.size()-1,-1,-1):
		var event: Dictionary = model.damage_events[index]
		if model.elapsed-float(event.time) > LONGEST_LANDING: break
		if event.enemy_id == enemy.id and event_age(event) < 0.0 and model.elapsed >= float(event.time): shown += float(event.hp_before)-float(event.hp_after)
	return shown

func recent_eliminations(window: float = BOSS_ELIMINATION_DURATION) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if model == null or model.phase not in ["combat","finished","bonus","victory","defeat"]: return result
	for index in range(model.elimination_events.size()-1,-1,-1):
		var event: Dictionary = model.elimination_events[index]
		var raw_age: float = model.elapsed-event.time+(0.0 if model.active else elimination_tail)
		var age: float = raw_age-landing_delay(event)
		if raw_age >= window+LONGEST_LANDING: break
		if age >= window: continue
		if raw_age >= 0.0:
			result.append({"event":displayed_fall(event,raw_age),"age":age})
			if result.size() >= MAX_ELIMINATION_EFFECTS: break
	return result

## Élimination telle qu'elle est dessinée : un ennemi tué par le Seigneur de guerre continue de marcher jusqu'à l'arrivée de l'étincelle, au lieu de se figer une seconde. Le Golem reste à son
## point de chute, d'où partent ses Braises. Rendu seulement : les dégâts, l'or et les cibles suivent l'instant du modèle.
func displayed_fall(event: Dictionary, raw_age: float) -> Dictionary:
	if not event.has("walk") or int(event.type) == Model.Attackers.GOLEM: return event
	var walker: Dictionary = event.walk
	var start: float = float(event.time)
	var moved: float = model.distance_at(walker,start+clampf(raw_age,0.0,landing_delay(event)))-model.distance_at(walker,start)
	var length: float = model.enemy_route_length(walker)
	var shown: Dictionary = event.duplicate()
	shown.distance = minf(float(event.distance)+maxf(0.0,moved),length)
	shown.point = model.position_at(shown.distance,model.enemy_route_points(walker),length)
	return shown

## Temps pendant lequel une élimination peut encore se dessiner : tombe, planche de mort ou effet de boss.
static func elimination_window() -> float:
	return maxf(maxf(BOSS_ELIMINATION_DURATION,TombArt.DURATION),SheetAnimations.death_window())

static func elimination_duration(type: int) -> float:
	return BOSS_ELIMINATION_DURATION if type in BOSS_TYPES else ELITE_ELIMINATION_DURATION if type in ELITE_TYPES else ELIMINATION_DURATION

## Éclat d'une élimination ; `crowd` éliminations simultanées proches se regroupent en un seul éclat un peu plus large.
static func elimination_particles(event: Dictionary, age: float, crowd: int = 1) -> Array[Dictionary]:
	var particles: Array[Dictionary] = []
	var duration: float = elimination_duration(int(event.type))
	if age < 0.0 or age >= duration: return particles
	var t: float = age/duration
	var scale: float = (1.5 if event.type in BOSS_TYPES else 1.0)*(1.0+0.3*float(clampi(crowd,1,4)-1))
	var center: Vector2 = project(event.point)+Vector2(0,-10*scale)
	for index in range(5):
		var angle: float = index*TAU/5+fmod(float(event.enemy_id)*0.61,TAU)
		var offset := Vector2(cos(angle)*(4+14*t),sin(angle)*(2+5*t)-12*t)*scale
		particles.append({"point":center+offset,"radius":(4.0+1.4*(index%2))*(1.0-0.55*t)*scale,"alpha":0.65*(1.0-t)})
	return particles

static func project(point: Vector2) -> Vector2:
	return ORIGIN + Vector2((point.x - point.y) * AXIS.x, (point.x + point.y) * AXIS.y)

func purchase_ghost() -> Dictionary:
	if model == null or not model.can_build() or selected < 0 or selected >= model.defenders.size(): return {}
	if not model.defenders[selected].is_empty() or not purchase_preview.has("type"): return {}
	var type: int = int(purchase_preview.type)
	if type not in model.available_types(): return {}
	return {"slot":selected,"type":type,"point":project(_map_slots()[selected]),"available":model.purchase_error(selected,type).is_empty()}

static func range_outline(center: Vector2, radius: float) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for step in range(65):
		var angle: float = TAU * step / 64.0
		ring.append(project(center + Vector2(cos(angle), sin(angle)) * radius))
	return ring

static func impact_opacity(age: float) -> float:
	return clampf(1.0 - age / IMPACT_DURATION, 0.0, 1.0) if age >= 0.0 else 0.0

static func damage_opacity(age: float, duration: float = DAMAGE_TRAIL_DURATION) -> float:
	return clampf(1.0-age/duration,0.0,1.0) if age >= 0.0 and duration > 0.0 else 0.0

static func damage_span(event: Dictionary, maximum: float) -> Vector2:
	if maximum <= 0.0: return Vector2.ZERO
	return Vector2(clampf(event.hp_after/maximum,0.0,1.0),clampf(event.hp_before/maximum,0.0,1.0))

func recent_enemy_damage(enemy_id: int) -> Array[Dictionary]:
	var recent: Array[Dictionary] = []
	if model == null or not model.active: return recent
	for index in range(model.damage_events.size()-1,-1,-1):
		var event: Dictionary = model.damage_events[index]
		var age: float = event_age(event)
		if model.elapsed-float(event.time) >= DAMAGE_TRAIL_DURATION+LONGEST_LANDING: break
		if event.enemy_id == enemy_id and age >= 0.0 and age < DAMAGE_TRAIL_DURATION:
			var annotated: Dictionary = event.duplicate()
			annotated["landing_delay"] = landing_delay(event) # géométrie du tir connue ici (voir `flight_for`), pas dans la fonction statique de réaction
			recent.append(annotated)
	return recent

## Âge du dernier coup reçu par cet ennemi, ou une valeur négative s'il n'en a pas reçu récemment (animation `hurt`).
func last_hit_age(enemy_id: int) -> float:
	if model == null or not model.active: return -1.0
	for index in range(model.damage_events.size()-1,-1,-1):
		var event: Dictionary = model.damage_events[index]
		var age: float = event_age(event)
		if model.elapsed-float(event.time) > 3.5: break
		if event.enemy_id == enemy_id and age >= 0.0: return age
	return -1.0

func enemy_hit_strength(events: Array[Dictionary]) -> float:
	var strength: float = 0.0
	for event in events: strength = maxf(strength,damage_opacity(event_age(event),HIT_FLASH_DURATION))
	return strength

static func hit_reaction_pulse(age: float) -> float:
	if not is_finite(age) or age < 0.0 or age >= HIT_REACTION_DURATION: return 0.0
	# Une brève prise d’impact suivie d’un retour progressif au repos.
	if age < 0.045: return sin(age/0.045*PI/2.0)
	return pow(cos((age-0.045)/(HIT_REACTION_DURATION-0.045)*PI/2.0),2)

static func enemy_reaction_weight(type: int) -> float:
	return {3:0.7,5:0.55,6:0.7,7:0.45,8:0.35}.get(type,1.0)

func inspected_protection_links() -> Array[Dictionary]:
	var links: Array[Dictionary] = []
	if model == null or not model.active or inspected_enemy_id < 0: return links
	var positions: Dictionary = {}
	for enemy in model.enemies: positions[enemy.id] = model.enemy_position(enemy)
	for enemy in model.enemies:
		var guardian: int = Model.Banks.guardian_for(enemy,model.enemies,positions)
		if guardian >= 0 and (enemy.id == inspected_enemy_id or guardian == inspected_enemy_id):
			links.append({"enemy_id":enemy.id,"guardian_id":guardian,"from":positions[enemy.id],"to":positions[guardian]})
	return links

## Entrée d'où vient l'ennemi inspecté (v0.282, dessin de Codex validé) : en combat, sur les cartes à plusieurs entrées ; −1 sinon.
func inspected_entry_index() -> int:
	if model == null or not model.active or model.routes.size() < 2 or inspected_enemy_id < 0: return -1
	for enemy in model.enemies:
		if int(enemy.id) != inspected_enemy_id: continue
		for index in range(model.routes.size()):
			if model.routes[index].id == enemy.get("route_id",""): return index
	return -1

static func enemy_reaction_pose(enemy: Dictionary, events: Array[Dictionary], now: float) -> Dictionary:
	var strength: float = 0.0
	for event in events:
		if event.get("enemy_id",-1) != enemy.id: continue
		var lost: float = maxf(0.0,float(event.hp_before)-float(event.hp_after))
		if lost <= 0.0 or enemy.get("max_hp",0.0) <= 0.0: continue
		var fraction: float = clampf(lost/float(enemy.max_hp),0.0,1.0)
		var pulse: float = hit_reaction_pulse(now-float(event.time)-float(event.get("landing_delay",damage_landing_delay(event))))*(0.35+0.65*sqrt(fraction))
		strength = maxf(strength,pulse) # Les coups simultanés ne cumulent pas leur recul.
	strength *= enemy_reaction_weight(int(enemy.get("type",1)))
	return {"strength":strength,"offset":Vector2(-3.5*strength,0.7*strength),"rotation":-0.105*strength}

static func enemy_body_transform(enemy: Dictionary, facing: float, pose: Dictionary, elapsed: float, moving: bool, route_direction := Vector2.ZERO) -> Transform2D:
	var scale: float = _enemy_scale(enemy)
	var stride: float = sin(elapsed*10.0*enemy.get("speed",1.0)+enemy.id)*2.0 if moving else 0.0
	# Les pieds restent proches de leur ancrage. Ni recul logique, ni ralentissement.
	var offset: Vector2 = pose.get("offset",Vector2.ZERO)
	var mirror := Transform2D(Vector2(facing*scale,0),Vector2(0,scale),Vector2.ZERO)
	var reaction := Transform2D(float(pose.get("rotation",0.0)),Vector2.ONE,0.0,offset)
	var result: Transform2D = mirror*reaction
	if route_direction != Vector2.ZERO:
		result.origin += (route_direction-Vector2(facing, 0.0))*offset.x*scale
	result.origin.y -= absf(stride)*0.3*scale
	return result

static func secondary_segments(shot: Dictionary) -> Array[PackedVector2Array]:
	var segments: Array[PackedVector2Array] = []
	var origin: Vector2 = shot.to
	for target in shot.get("secondary", []):
		segments.append(PackedVector2Array([project(origin), project(target)]))
		if Model.family(shot.type) == 3: origin = target
	return segments

const ARROW_TYPES: Array[int] = [11] # Tireur d'élite elfe : flèche, bien que sa famille de combat reste celle de l'arbalétrier.
const BULLET_TYPE := 12 # Arquebusière naine : balle de plomb et traînée de poudre, bien que sa famille de combat reste celle de l'archer.
const CANNON_TYPE := 13 # Bombardier nain : boulet en cloche.
const SHORT_BOLT_TYPE := 47 # Tirailleur gnome : carreau court d'arbalète de poing.
const SWORD_TYPE := 46 # Fantassin squelette : coup d'épée courte, sans projectile lancé.
const PIKE_TYPES: Array[int] = [14,20] # Piquier humain et lance-épieu orc : coup à courte portée, sans projectile lancé.
const PEBBLE_TYPE := 25 # Fronde elfe : galet, bien que sa famille de combat reste celle de l'archer.
const FIRE_TYPE := 15 # Pyromancien humain : boule de feu.
const SHARD_TYPES: Array[int] = [18] # Lance-éclats gobelin : éclat de cristal dessiné par le jeu (le Mage de givre a son cristal depuis la v0.234).
const CARTRIDGE_TYPE := 37 # Piégeur nain : cartouche en bois.
## Cartouche du Piégeur nain (lot Codex 4fb5e10, v0.236) : 12 px de large à l'écran, un tour complet sur un arc de 16 px, retournée avec la pose.
const CARTRIDGE_TEXTURE: Texture2D = preload("res://assets/units/shop/cartouche_piegeur_v001.png")
const CARTRIDGE_WIDTH := 12.0
const CARTRIDGE_ARC := 16.0
const BOLT_TYPES: Array[int] = [38,43] # Balliste royale et baliste de guerre : gros carreau de siège.
const RUNE_TYPE := 42 # Poseur de mines : disque runique.
## Braise du Gobelin des braises (lot Codex d9fea47, v0.238) : 8 px de large, vol rectiligne, pointe vers la cible selon l'axe du dessin, retournée avec la pose avant la rotation.
const KAMIKAZE_TYPE := 44
## Hache du Chef de guerre vétéran (lot Codex 2199f08, v0.239) : 16 px de haut, départ à 48° puis un tour complet sur un vol rectiligne, retournée avec la pose.
const WARVETERAN_TYPE := 45
const WARVETERAN_AXE_TEXTURE: Texture2D = preload("res://assets/units/shop/hache_chef_guerre_v001.png")
const WARVETERAN_AXE_HEIGHT := 16.0
const WARVETERAN_AXE_ANGLE := 48.0
const EMBER_SHARD_TEXTURE: Texture2D = preload("res://assets/units/shop/braise_facette_v001.png")
const EMBER_SHARD_WIDTH := 8.0
const EMBER_SHARD_AXIS := Vector2(80.0,-149.0)
## Disque runique du Poseur de mines (lot Codex 9aae568, v0.238) : 14 px de large, un tour sur l'arc existant de la famille (15 px), retourné avec la pose.
const RUNE_TEXTURE: Texture2D = preload("res://assets/units/shop/disque_runique_v001.png")
const RUNE_WIDTH := 14.0
const VIAL_TYPE := 39 # Alchimiste gnome : fiole.
## Fiole ambrée de l'Alchimiste gnome (lot Codex 02cb36d, v0.236) : 11 px de large, un tour complet sur l'arc existant (10 px), retournée avec la pose.
const VIAL_TEXTURE: Texture2D = preload("res://assets/units/shop/fiole_ambre_v001.png")
const VIAL_WIDTH := 11.0
const COIN_TYPE := 36 # Marchand mercenaire : pièce d'or.
const GOLD_SHARD_TYPE := 32 # Prêtre guerrier : éclat doré.
const WISP_TYPE := 33 # Chaman des marais : feu follet.
const TOTEM_TYPE := 34 # Totem de guerre : impulsion partie de la gemme.
## Pillard gobelin (lot Codex 0ab5281, v0.237) : jeton de 8 px, un tour sur l'arc existant de la famille (8 px), retourné avec la pose ; badge de pillage à l'impact.
const PILLAGER_TYPE := 41
const TOKEN_TEXTURE: Texture2D = preload("res://assets/units/shop/jeton_pillard_v001.png")
const TOKEN_WIDTH := 8.0
## Repères de lâcher d'un seul point, en pixels d'écran depuis l'emplacement (tir vers la droite), retournés avec la pose (lacher.json des lots de Codex) :
## 33 lanceur d'éclats, 34 sapeur armé, 35 contact de la mailloche de l'Ancien des tribus, 36 pièce du Marchand mercenaire (fa8d42c), 37 main du Piégeur nain (4fb5e10),
## 38 rail de la Balliste royale (6b93bd1), 39 main de l'Alchimiste gnome (02cb36d), 40 glissière du Vétéran royal (20550ee), 41 main du Pillard gobelin (0ab5281),
## 42 main du Poseur de mines (9aae568), 43 rail de la Baliste de guerre (8372ff5), 44 main du Gobelin des braises (d9fea47), 45 main du Chef de guerre vétéran (2199f08).
const SINGLE_MUZZLES: Dictionary = {33: Vector2(14.3921,-48.139), 34: Vector2(-0.250984,-51.070203), 35: Vector2(13.45841,-32.28643), 36: Vector2(28.4303,-42.361), 37: Vector2(31.3447,-41.4565), 39: Vector2(25.1022,-39.3371), 40: Vector2(24.8734,-51.3522), 41: Vector2(37.9061,-34.5103), 42: Vector2(37.8149,-31.0235), 44: Vector2(27.1743,-39.7095), 45: Vector2(16.4023,-45.4077), 38: Vector2(25.6449,-29.8466), 43: Vector2(33.4177,-27.1519)}
const ELDER_TYPE := 35
## Prêtre guerrier (lot Codex c2d19e8, v0.236) : trois vues nommées ; paume avancée de chaque vue et angle réellement dessiné (`lachers.json`).
const PRIEST_TIPS: Dictionary = {-24: Vector2(20.3931,-54.0541), 0: Vector2(23.5577,-46.1523), 20: Vector2(21.6216,-41.2776)}
const PRIEST_PITCHES: Dictionary = {-24: -24.0, 0: -5.0, 20: 20.0}
const PRIEST_VARIANTS: Dictionary = {-24: "attack_up", 0: "attack", 20: "attack_down"}
const WISP_TEXTURE: Texture2D = preload("res://assets/units/shop/feu_follet_v001.png")
const WISP_PIVOT_PX := Vector2(52.5,72.5)
const WISP_SCALE := 0.05517241379310345
const TOTEM_PULSE_TEXTURE: Texture2D = preload("res://assets/units/shop/impulsion_totem_v001.png")
const TOTEM_PULSE_PIVOT_PX := Vector2(40.0,40.0)
const TOTEM_PULSE_SCALE := 0.138
const PULSE_TYPES: Array[int] = [34,35] # Totem de guerre et ancien des tribus : impulsion, onde cuivrée.
const DART_TYPE := 29 # Sarbacane gobeline : dard.
const STONE_TYPE := 19 # Catapulte gobeline : pierre en cloche.
const EMBER_TYPE := 21 # Brûleur de cendres : braise partie de la grille du brasero.
const LIGHTNING_TYPE := 22 # Mage de la foudre : éclair jusqu'aux cibles touchées.
const JAVELIN_TYPE := 17 # Lanceur de javeline troll : projectile de lance, pas de hache.
const PROJECTILE_FLIGHT := 0.12 # Habillage du tir déjà résolu ; aucune attente de dégâts.
## Paladin du Rempart (type 48, éclat de lumière ; lot Codex 97edcd02, validé par le porteur le 29 novembre 2026) : lâcher à 0,46 s depuis la tête du marteau (`lacher.json`),
## vol rectiligne de 0,17 s vers la position prévue de la cible à l'arrivée. Trois vues (`attack`, `attack_up`, `attack_down`) selon l'écart vertical à l'écran. Rendu seulement.
const PALADIN_TYPE := 48
const PALADIN_FLIGHT := 0.17
const PALADIN_TIPS: Dictionary = {"attack":Vector2(11.763,-38.5951),"attack_up":Vector2(10.6268,-44.4969),"attack_down":Vector2(10.0176,-30.2035)}
## Seigneur de guerre (type 49, frappe au sol et cri : lots Codex 729aebcd et 24119203, validés par le porteur le 29 novembre 2026). La lame touche le sol à 0,748 s, l'étincelle part du
## point de contact à 0,808 s et vole 0,20 s vers la position prévue de la cible ; à 4 px ou moins devant ce point, l'impact se joue au départ. Le geste dure 1,32 s, puis la garde repart de
## son image zéro. Le cri (1,20 s) se joue une fois, 0,20 s après le début de la première vague qui suit le placement ; deux ondes au sol jusqu'au rayon réel de l'aura, puis deux chevrons
## sur chaque allié réellement renforcé. Priorité à la frappe et à la désactivation. Rendu seulement : l'aura est permanente et le modèle inchangé.
const WARLORD_TYPE := 49
const WARLORD_CONTACT := 0.748
const WARLORD_FLIGHT := 0.20
const WARLORD_NEAR := 4.0
const WARLORD_GROUND := Vector2(23.7285,0.0)
const WARLORD_STRIKE := 1.32
const WARLORD_CRY := 1.20
const WARLORD_CRY_START := 0.20
const WARLORD_CRY_WAVES: Array[float] = [0.36,0.455]
const WARLORD_CRY_SPREAD := 0.44
const WARLORD_CRY_ALLY := 0.45
## Plus long délai entre un tir et l'arrivée de son projectile (Seigneur de guerre : 0,808 + 0,20 s) : les effets différés restent affichables jusque-là.
const LONGEST_LANDING := 1.01

static func projectile_flight(type: int) -> float:
	return PALADIN_FLIGHT if type == PALADIN_TYPE else WARLORD_FLIGHT if type == WARLORD_TYPE else PROJECTILE_FLIGHT

## Lâcher différé de certains gestes (secondes après le tir) : le projectile quitte la main à ce moment et le marqueur d'impact apparaît à son arrivée. Les dégâts restent résolus à l'instant du tir.
const LAUNCH_DELAYS: Dictionary = {4: 0.12, 5: 0.12, 11: 0.27, 12: 0.045, 13: 0.16, 14: 0.256, 15: 0.288, 17: 0.288, 18: 0.1125, 10: 0.52, 19: 0.5, 20: 0.28, 21: 0.336, 22: 0.32, 23: 0.6, 24: 0.44, 25: 0.4, 26: 0.52, 27: 0.48, 16: 0.36, 28: 0.56, 30: 0.36, 29: 0.24, 31: 0.32, 33: 0.4, 34: 0.3, 32: 0.32, 35: 0.36, 36: 0.4, 37: 0.36, 39: 0.4, 40: 0.36, 41: 0.36, 42: 0.4, 44: 0.4, 45: 0.4, 38: 0.32, 43: 0.32, 48: 0.46, 49: 0.808} # Sapeur gobelin (v0.210) : charge tenue pendant l'armé ; chaman orc (v0.211) : éclair libéré depuis le crâne du bâton.

## Visée inclinée du Tireur d'élite elfe (décision du porteur, 15 novembre 2026) : sept planches (0°, ±8°, ±16°, ±24°) ; l'angle est choisi une fois d'après la
## position à l'écran de la cible vue depuis le pivot de l'arc, puis sert à la pose, à l'origine de la flèche et à sa direction de départ. Positif : vers le bas.
const AIMED_TYPE := 11
## Lancer incliné du Javelinier troll (type 17, trois planches −12°, 0°, +12°, lâcher à 0,288 s) : points de départ de la pointe depuis le pied (`lachers.json`).
## Bombardier nain (type 13, lâcher à 0,16 s) : le boulet part à 26° au-dessus de l'horizontale puis suit une trajectoire en cloche.
## Piquier humain (type 14, estoc à deux mains, contact à 0,256 s) : trois planches (−12°, 0°, +12°), la pique est dessinée dans les planches ; seul l'éclat de contact est
## dessiné par le jeu, à la pointe donnée par angle (`contact.json`).
const PIKEMAN_TYPE := 14
const PIKE_TIPS: Dictionary = {-12:Vector2(49.6188,-37.8302),0:Vector2(50.294,-30.897),12:Vector2(49.6188,-23.9638)}
## Pyromancien humain (type 15, incantation, lâcher à 0,288 s) : trois planches (−12°, 0°, +12°), boule de feu lancée depuis le point donné par angle (`lachers.json`).
const PYROMANCER_TYPE := 15
const PYRO_TIPS: Dictionary = {-12:Vector2(32.8654,-50.375),0:Vector2(32.8465,-47.9359),12:Vector2(32.7376,-45.5035)}
## Lance-éclats gobelin (type 18, cristal lancé en ligne droite, lâcher à 0,1125 s) : cinq planches (−36°, −12°, 0°, +12°, +36°). La planche est celle dont l'angle s'écarte le moins
## de la droite entre sa propre pointe (`lachers.json`) et l'impact ; le cristal dessiné suit cette droite pendant tout le vol.
const SHARDTHROWER_TYPE := 18
const SHARD_TIPS: Dictionary = {-36:Vector2(16.1448,-34.5325),-12:Vector2(20.0201,-30.3707),0:Vector2(20.7757,-25.8869),12:Vector2(20.4848,-21.8582),36:Vector2(17.5151,-14.8514)}
## Sentinelle elfe (type 10, tir avec transfert de poids, flèche à 0,52 s en trajet rectiligne) : trois planches (−12°, 0°, +12°), choisie comme celle du Lance-éclats.
const SENTINEL_TYPE := 10
const SENTINEL_TIPS: Dictionary = {-12:Vector2(21.9512,-42.0693),0:Vector2(22.1997,-39.3846),12:Vector2(21.7661,-36.6909)}
## Brûleur de cendres (type 21, poussée du brasero, braise à 0,336 s) : trois planches (−12°, 0°, +12°), la braise part de la grille donnée par planche (`lachers.json`). Pas de trait de malédiction ;
## si la cible est derrière la grille en abscisse, le vol est omis (impact et flammes à l'arrivée seulement).
const EMBER_GRATE: Dictionary = {-12:Vector2(38.2931,-21.8431),0:Vector2(37.3524,-20.0139),12:Vector2(36.1413,-18.3476)}
## Mage de la foudre (type 22, charge puis éclair en chaîne, départ à 0,32 s) : trois planches (−12°, 0°, +12°), l'éclair part de la main avancée donnée par planche (`lachers.json`).
## Une seule chaîne relie la cible principale et les cibles secondaires réellement touchées, avec des ramifications et un éclat sur chaque cible touchée (pas d'anneau de zone).
const LIGHTNING_HANDS: Dictionary = {-12:Vector2(33.7671,-54.6456),0:Vector2(33.5726,-52.1781),12:Vector2(33.2027,-49.7461)}
## Archer double (type 23, tir unique, flèche à 0,60 s) : cinq planches (−36°, −12°, 0°, +12°, +36°) ; la planche est choisie comme celle du Lance-éclats d'après le segment depuis sa propre pointe encochée (`lachers.json`),
## la flèche suit ce segment en ligne droite jusqu'à l'impact. Le tir unique et le bonus sur cible blessée restent ceux du modèle.
const DOUBLE_ARCHER_TYPE := 23
const DOUBLE_ARCHER_TIPS: Dictionary = {-36:Vector2(18.8839,-50.0676),-12:Vector2(21.6973,-46.0707),0:Vector2(22.0608,-43.1431),12:Vector2(21.6973,-40.2154),36:Vector2(18.8839,-36.2185)}
## Arbalète lourde (type 24, tir unique, carreau à 0,44 s) : six planches (−24°, −12°, 0°, +12°, +24°, +36°) choisies comme celles du Lance-éclats d'après le segment depuis leur propre pointe (`lachers.json`) ;
## le carreau suit ce segment en ligne droite ; si la cible est déjà derrière la pointe à l'écran, seul l'impact est joué. Multiplicateurs de dégâts inchangés.
const HEAVY_CROSSBOW_TYPE := 24
const HEAVY_CROSSBOW_TIPS: Dictionary = {-24:Vector2(34.1793,-45.1271),-12:Vector2(37.5025,-37.5104),0:Vector2(39.1696,-29.3692),12:Vector2(39.1075,-21.0593),24:Vector2(37.3191,-12.9439),36:Vector2(33.8825,-5.3776)}
## Fronde elfe (type 25, galet à 0,40 s sur la première pose à poche vide) : cinq planches (−12°, 0°, +12°, +24°, +36°) choisies comme celles du Lance-éclats d'après le segment depuis leur propre repère
## (`lachers.json`, retourné avec la planche) ; petit galet du jeu en ligne droite, impact unique.
const SLING_TIPS: Dictionary = {-12:Vector2(-7.7875,-71.8596),0:Vector2(-4.5179,-71.5098),12:Vector2(-1.1735,-70.4733),24:Vector2(2.1359,-68.7885),36:Vector2(5.2289,-66.5305)}
## Hache en chaîne (type 26, lancer puis ricochets, départ à 0,52 s) : cinq planches (−12°, 0°, +12°, +24°, +36°) choisies comme celles du Lance-éclats d'après le segment depuis leur propre repère (`lachers.json`,
## centre de la dernière hache tenue, retourné avec la planche) ; la même hache (`hache_double.png`) vole en ligne droite puis suit les points de `shot.secondary` (0,068 s par ricochet, remontée de 3 px) ;
## l'éclat de chaque impact apparaît à l'arrivée de la hache. Si la cible est déjà derrière le repère à l'écran, la hache n'est pas dessinée en vol.
const CHAIN_AXE_TYPE := 26
const CHAIN_AXE_TIPS: Dictionary = {-12:Vector2(30.6191,-42.4234),0:Vector2(31.458,-35.9809),12:Vector2(31.3951,-29.5322),24:Vector2(30.7863,-23.1865),36:Vector2(29.2924,-17.2422)}
const CHAIN_AXE_ANGLES: Dictionary = {-12:-28.0,0:-16.0,12:-4.0,24:8.0,36:20.0}
const CHAIN_AXE_BOUNCE := 0.068
const CHAIN_AXE_TEXTURE: Texture2D = preload("res://assets/units/shop/hache_double_v001.png")
const CHAIN_AXE_PIVOT_PX := Vector2(574.0,207.0)
const CHAIN_AXE_SCALE := 0.05228215767634855
## Lanceur double troll (type 27, deux haches lancées en alternance, départ à 0,48 s) : six planches, trois par bras (bras bas : `attack`, `attack_up`, `attack_down` ; bras haut : `attack_close`,
## `attack_close_up`, `attack_close_down`). Le bras alterne à chaque tir enregistré de chaque défenseur, en commençant par la hache basse, et l'alternance se poursuit entre les vagues (état de rendu seulement,
## jamais écrit dans le modèle). La planche est celle du bras actif dont l'inclinaison suit le mieux le trajet depuis son propre centre (`lachers.json`, retourné avec la planche) ; la hache du bras tourne
## le long du trajet rectiligne ; un seul projectile par tir ; à bout portant, si l'impact est déjà derrière le point de lâcher, la hache n'est pas dessinée en vol.
const DOUBLE_THROWER_TYPE := 27
const DOUBLE_THROWER_POSES: Dictionary = {
	"attack":{"arm":0,"pitch":0,"center":Vector2(11.2731,-45.148),"angle":-203.0},"attack_up":{"arm":0,"pitch":-12,"center":Vector2(9.5483,-47.5518),"angle":-215.0},"attack_down":{"arm":0,"pitch":24,"center":Vector2(13.5929,-39.8767),"angle":-179.0},
	"attack_close":{"arm":1,"pitch":0,"center":Vector2(25.3151,-45.4138),"angle":48.0},"attack_close_up":{"arm":1,"pitch":-12,"center":Vector2(24.3075,-48.8412),"angle":36.0},"attack_close_down":{"arm":1,"pitch":24,"center":Vector2(26.1978,-38.2167),"angle":72.0}}
const DOUBLE_THROWER_SCALE := 0.05585106382978723
const DOUBLE_THROWER_AXES: Array = [
	{"texture":preload("res://assets/units/shop/hache_basse_v001.png"),"pivot":Vector2(67.0,84.0)},
	{"texture":preload("res://assets/units/shop/hache_haute_v001.png"),"pivot":Vector2(119.0,63.0)}]
## Veilleur des cendres (type 16, lancer de hachette, départ à 0,36 s) : trois planches (−12°, 0°, +12°) choisies comme celles du Lance-éclats d'après le segment depuis leur propre point de départ
## (`lachers.json`, retourné avec la pose, avec son angle) ; la hachette tourne sur elle-même le long d'un segment direct ; si la cible est déjà derrière le point de lâcher, seul l'impact est joué.
const WATCHER_TYPE := 16
const WATCHER_TIPS: Dictionary = {-12:Vector2(21.4933,-22.5124),0:Vector2(20.396,-19.4904),12:Vector2(18.9145,-16.7227)}
const WATCHER_TEXTURE: Texture2D = preload("res://assets/units/shop/hachette_v001.png")
const WATCHER_PIVOT_PX := Vector2(119.0,37.0)
const WATCHER_SCALE := 0.12427184466019417
## Lanceur de masse orc (type 28, lancer en poses entières, départ à 0,56 s sur la première pose à main ouverte ; lot de Codex `5238ec8` validé par le porteur le 21 novembre 2026) :
## cinq planches (−12°, 0°, +12°, +24°, +36°) choisies comme celles du Lance-éclats d'après le segment depuis leur propre repère (`lachers.json` de `poses_entieres`, centre de la masse tenue
## depuis le pied, retourné avec la planche) ; la masse (`masse.png`) part de l'angle de sa silhouette dans la planche et tourne pendant un vol rectiligne jusqu'à l'impact unique ;
## si l'impact est déjà derrière le repère à l'écran, seul l'impact est joué. Multiplicateurs contre les lourds et les petits inchangés (modèle).
const MACEMAN_TYPE := 28
const MACE_TIPS: Dictionary = {-12:Vector2(26.1379,-53.0788),0:Vector2(24.7959,-56.3749),12:Vector2(27.846,-45.2976),24:Vector2(26.5175,-35.6184),36:Vector2(22.1455,-24.9904)}
const MACE_ANGLES: Dictionary = {-12:23.6,0:13.0,12:41.44,24:52.83,36:71.48}
const MACE_TEXTURE: Texture2D = preload("res://assets/units/shop/masse_v001.png")
const MACE_PIVOT_PX := Vector2(278.0,148.0)
const MACE_SCALE := 0.06407766990291262
## Mage de givre (type 30, formation puis projection d'un cristal, départ à 0,36 s sur la première pose à paume vide ; lot de Codex `43b95a7`, intégré à la demande du porteur le 21 novembre 2026) :
## trois vues (`attack` à −16°, `attack_up` à −32°, `attack_down` à +22°) choisies comme celles du Lance-éclats d'après le segment depuis leur propre repère (`lachers.json`, depuis le pied) ;
## la pose, le repère et le cristal (`Eclat_givre.png`, dessiné à −16°) sont retournés ensemble ; le cristal file en ligne droite jusqu'à l'impact. Dégâts et ralentissement inchangés (modèle).
const FROST_TYPE := 30
const FROST_TIPS: Dictionary = {-32:Vector2(24.3925,-55.0642),-16:Vector2(29.482,-49.1733),22:Vector2(28.7396,-40.0906)}
const FROST_VARIANTS: Dictionary = {-32:"attack_up",-16:"attack",22:"attack_down"}
const FROST_TEXTURE: Texture2D = preload("res://assets/units/shop/eclat_givre_v001.png")
const FROST_PIVOT_PX := Vector2(28.5,14.0)
const FROST_SCALE := 0.137045
const FROST_ART_ANGLE := -16.0
## Sarbacane gobeline (type 29, inspiration puis souffle, dard à 0,24 s au premier souffle ; lot de Codex `112ffcd`, intégré à la demande du porteur le 21 novembre 2026) : trois vues
## (`attack_up`, `attack`, `attack_down`) dont le tube est dessiné à −22,36°, −2° et +16,28° ; la vue retenue est celle dont le tube est le plus proche de l'axe entre sa propre ouverture
## (`lachers.json`, depuis le pied, retournée avec la pose) et l'impact ; le dard dessiné par le jeu part de cette ouverture et file en ligne droite. Multiplicateurs inchangés (modèle).
const BLOWGUN_TIPS: Dictionary = {-24:Vector2(30.9147,-39.0668),0:Vector2(34.3862,-31.2049),16:Vector2(30.861,-23.4418)}
const BLOWGUN_PITCHES: Dictionary = {-24:-22.36,0:-2.0,16:16.28}
const BLOWGUN_VARIANTS: Dictionary = {-24:"attack_up",0:"attack",16:"attack_down"}
const SHARD_TEXTURE: Texture2D = preload("res://assets/units/shop/eclat_v001.png")
const SHARD_PIVOT_PX := Vector2(181.0,36.0)
const SHARD_SCALE := 0.10441044104410441
## Catapulte gobeline (type 19, bras sur pivot, lâcher à 0,50 s) : trois planches (profil, vue du dessus « up », vue du dessous « down ») selon la hauteur de la cible au sol à l'écran.
## La pierre part du centre donné par planche (`lacher.json`, depuis le pied, côté horizontal retourné pour un tir à gauche) et suit une courbe quadratique dont la tangente initiale a la pente de la planche.
const CATAPULT_CENTERS: Dictionary = {"":Vector2(28.1625,-45.6041),"_up":Vector2(24.9855,-31.5008),"_down":Vector2(24.9855,-56.4851)}
const CATAPULT_SLOPES: Dictionary = {"":1.6297,"_up":2.352,"_down":1.352}
const CATAPULT_CONTROL := 0.44
const CATAPULT_DIAGONAL_MIN := 5.0
const CATAPULT_DIAGONAL_RATIO := 0.16
const CATAPULT_TEXTURE: Texture2D = preload("res://assets/units/shop/pierre_v001.png")
const CATAPULT_PIVOT_PX := Vector2(93.0,59.0)
const CATAPULT_SCALE := 0.106
## Lance-épieu orc (type 20, estoc à deux mains, contact à 0,28 s) : sept planches ; celle retenue est celle dont la pointe au contact (`contact.json`, depuis le pied, signe
## horizontal retourné pour un coup à gauche) est la plus proche de l'impact projeté. Un seul éclat de contact est dessiné à cette pointe, selon l'angle de la planche.
const SPEARMAN_TYPE := 20
const SPEAR_POINTS: Dictionary = {"attack":{"pitch":0,"point":Vector2(47.9702,-24.0115)},"attack_up12":{"pitch":-12,"point":Vector2(46.8385,-33.3695)},"attack_down12":{"pitch":12,"point":Vector2(47.1458,-14.6209)},
	"attack_close":{"pitch":0,"point":Vector2(39.1025,-24.0115)},"attack_far":{"pitch":0,"point":Vector2(56.099,-24.0115)},"attack_close_up":{"pitch":-12,"point":Vector2(33.6424,-33.3695)},"attack_close_down":{"pitch":12,"point":Vector2(33.9497,-14.6209)}}
const STEP_TYPES: Array[int] = [14,15,17,21,22]
const TILTED_TYPES: Array[int] = [10,11,14,15,17,18,21,22,23,24,25,26,16,28,30,29,32]
const CURVED_TYPES: Array[int] = [11,13,17]
const JAVELIN_PIVOT := Vector2(0.0,-41.3453)
const JAVELIN_TIPS: Dictionary = {-12:Vector2(55.3409,-51.4028),0:Vector2(56.1005,-41.3453),12:Vector2(54.9211,-31.3319)}
const JAVELIN_STEP := 12
const CANNON_ANGLE := 26.0
const JAVELIN_TEXTURE: Texture2D = preload("res://assets/units/shop/javeline_v001.png")
const JAVELIN_PIVOT_PX := Vector2(485.0,28.0) # pointe dans l'image source (495 x 60)
const JAVELIN_SCALE := 0.12
const AIM_PIVOT := Vector2(0.0,-33.44) # pivot de l'arc, depuis le pied
const AIM_LENGTH := 38.2 # pivot -> pointe de la flèche encochée
const AIM_STEP := 8
const AIM_LIMIT := 24

static func aim_pitch(shot: Dictionary) -> int:
	if int(shot.get("type",-1)) in [SHARDTHROWER_TYPE,SENTINEL_TYPE,DOUBLE_ARCHER_TYPE,HEAVY_CROSSBOW_TYPE,PEBBLE_TYPE,CHAIN_AXE_TYPE,WATCHER_TYPE,MACEMAN_TYPE,FROST_TYPE,DART_TYPE,GOLD_SHARD_TYPE]:
		var impact: Vector2 = project(shot.to)+Vector2(0,-12)
		var facing_side: float = shot_facing(shot)
		var best: int = 0
		var best_error: float = INF
		var tips: Dictionary = step_tips(int(shot.type))
		for candidate in tips:
			var tip: Vector2 = project(shot.from)+Vector2(tips[candidate].x*facing_side,tips[candidate].y)
			var line: Vector2 = impact-tip
			var error: float = absf(rad_to_deg(atan2(line.y,maxf(absf(line.x),0.0001)))-drawn_pitch(int(shot.type),int(candidate)))
			if error < best_error: best_error = error;best = int(candidate)
		return best
	if int(shot.get("type",-1)) in STEP_TYPES:
		var hand: Vector2 = project(shot.from)+Vector2(0.0,float(step_tips(int(shot.type))[0].y))
		var gap: Vector2 = project(shot.to)+Vector2(0,-12)-hand
		var angle: float = rad_to_deg(atan2(gap.y,maxf(absf(gap.x),0.0001)))
		return clampi(int(roundf(angle/float(JAVELIN_STEP)))*JAVELIN_STEP,-JAVELIN_STEP,JAVELIN_STEP)
	var pivot: Vector2 = project(shot.from)+AIM_PIVOT
	var delta: Vector2 = project(shot.to)+Vector2(0,-12)-pivot
	var degrees: float = rad_to_deg(atan2(delta.y,maxf(absf(delta.x),0.0001)))
	return clampi(int(roundf(degrees/float(AIM_STEP)))*AIM_STEP,-AIM_LIMIT,AIM_LIMIT)

## Angle réellement dessiné d'une planche inclinée : celui de son nom, sauf pour la Sarbacane gobeline (angle du tube dans `lachers.json`).
static func drawn_pitch(type: int, pitch: int) -> float:
	return float(BLOWGUN_PITCHES[pitch]) if type == DART_TYPE else float(PRIEST_PITCHES[pitch]) if type == GOLD_SHARD_TYPE else float(pitch)

static func step_tips(type: int) -> Dictionary:
	return PIKE_TIPS if type == PIKEMAN_TYPE else PYRO_TIPS if type == PYROMANCER_TYPE else SHARD_TIPS if type == SHARDTHROWER_TYPE else SENTINEL_TIPS if type == SENTINEL_TYPE else EMBER_GRATE if type == EMBER_TYPE else LIGHTNING_HANDS if type == LIGHTNING_TYPE else DOUBLE_ARCHER_TIPS if type == DOUBLE_ARCHER_TYPE else HEAVY_CROSSBOW_TIPS if type == HEAVY_CROSSBOW_TYPE else SLING_TIPS if type == PEBBLE_TYPE else CHAIN_AXE_TIPS if type == CHAIN_AXE_TYPE else WATCHER_TIPS if type == WATCHER_TYPE else MACE_TIPS if type == MACEMAN_TYPE else FROST_TIPS if type == FROST_TYPE else BLOWGUN_TIPS if type == DART_TYPE else PRIEST_TIPS if type == GOLD_SHARD_TYPE else JAVELIN_TIPS

## Planche inclinée d'un tir : nommée par son angle (`attack_up12`…), sauf les trois vues nommées du Mage de givre.
static func tilted_variant(shot: Dictionary) -> String:
	if int(shot.get("type",-1)) == FROST_TYPE: return str(FROST_VARIANTS[aim_pitch(shot)])
	if int(shot.get("type",-1)) == DART_TYPE: return str(BLOWGUN_VARIANTS[aim_pitch(shot)])
	if int(shot.get("type",-1)) == GOLD_SHARD_TYPE: return str(PRIEST_VARIANTS[aim_pitch(shot)])
	return aim_variant(aim_pitch(shot))

static func aim_variant(pitch: int) -> String:
	return "attack" if pitch == 0 else "attack_%s%d" % ["down" if pitch > 0 else "up",absi(pitch)]

static func aim_direction(shot: Dictionary) -> Vector2:
	if int(shot.get("type",-1)) == SPEARMAN_TYPE:
		var spear_angle: float = deg_to_rad(float(SPEAR_POINTS[spear_variant(shot)].pitch))
		return Vector2(shot_facing(shot)*cos(spear_angle),sin(spear_angle))
	if int(shot.get("type",-1)) == CANNON_TYPE: return Vector2(shot_facing(shot)*cos(deg_to_rad(CANNON_ANGLE)),-sin(deg_to_rad(CANNON_ANGLE)))
	var angle: float = deg_to_rad(float(aim_pitch(shot)))
	return Vector2(shot_facing(shot)*cos(angle),sin(angle))

static func aimed_origin(shot: Dictionary) -> Vector2:
	if int(shot.get("type",-1)) in STEP_TYPES or int(shot.get("type",-1)) in [SHARDTHROWER_TYPE,SENTINEL_TYPE,DOUBLE_ARCHER_TYPE,HEAVY_CROSSBOW_TYPE,PEBBLE_TYPE,CHAIN_AXE_TYPE,WATCHER_TYPE,MACEMAN_TYPE,FROST_TYPE,DART_TYPE,GOLD_SHARD_TYPE]:
		var tip: Vector2 = step_tips(int(shot.type))[aim_pitch(shot)]
		return project(shot.from)+Vector2(tip.x*shot_facing(shot),tip.y)
	return project(shot.from)+AIM_PIVOT+aim_direction(shot)*AIM_LENGTH

## Trajet de la flèche : part dans l'axe du trait dessiné puis rejoint le point d'impact (courbe quadratique dont la tangente initiale est l'axe de visée).
static func aimed_curve(shot: Dictionary, progress: float) -> Dictionary:
	var origin: Vector2 = shot_origin(shot)
	var target: Vector2 = project(shot.to)+Vector2(0,-12)
	var control: Vector2 = origin+aim_direction(shot)*(target-origin).length()*0.5
	var inverse: float = 1.0-progress
	var point: Vector2 = origin*inverse*inverse+control*2.0*inverse*progress+target*progress*progress
	var tangent: Vector2 = ((control-origin)*inverse+(target-control)*progress).normalized()
	return {"point":point,"direction":tangent}

## Vue de la Catapulte gobeline : « » (profil), « _up » ou « _down », d'après l'écart vertical entre l'emplacement et le point visé au sol, à l'écran.
static func catapult_view(from_board: Vector2, to_board: Vector2) -> String:
	var gap: Vector2 = project(to_board)-project(from_board)
	var limit: float = maxf(CATAPULT_DIAGONAL_MIN,CATAPULT_DIAGONAL_RATIO*absf(gap.x))
	if gap.y < -limit: return "_up"
	if gap.y > limit: return "_down"
	return ""

static func catapult_origin(shot: Dictionary) -> Vector2:
	var center: Vector2 = CATAPULT_CENTERS[catapult_view(shot.from,shot.to)]
	return project(shot.from)+Vector2(center.x*shot_facing(shot),center.y)

## La pierre n'est pas dessinée en vol quand la cible est déjà derrière la cuillère en abscisse (la zone s'affiche seulement à l'arrivée).
static func catapult_stone_flies(shot: Dictionary) -> bool:
	return (project(shot.to).x-catapult_origin(shot).x)*shot_facing(shot) > 0.0

static func catapult_curve(shot: Dictionary, progress: float) -> Dictionary:
	var origin: Vector2 = catapult_origin(shot)
	var target: Vector2 = project(shot.to)+Vector2(0,-12)
	var reach: float = (target.x-origin.x)*CATAPULT_CONTROL
	var control: Vector2 = origin+Vector2(reach,-absf(reach)*float(CATAPULT_SLOPES[catapult_view(shot.from,shot.to)]))
	var inverse: float = 1.0-progress
	var point: Vector2 = origin*inverse*inverse+control*2.0*inverse*progress+target*progress*progress
	var tangent: Vector2 = ((control-origin)*inverse+(target-control)*progress).normalized()
	return {"point":point,"direction":tangent}

static func spear_tip(shot: Dictionary, variant: String) -> Vector2:
	var point: Vector2 = SPEAR_POINTS[variant].point
	return project(shot.from)+Vector2(point.x*shot_facing(shot),point.y)

static func spear_variant(shot: Dictionary) -> String:
	var impact: Vector2 = project(shot.to)+Vector2(0,-12)
	var best: String = "attack"
	var best_distance: float = INF
	for variant in SPEAR_POINTS:
		var distance: float = spear_tip(shot,variant).distance_to(impact)
		if distance < best_distance-0.000001: best_distance = distance;best = variant
	return best

static func double_variant(shot: Dictionary) -> String:
	var impact: Vector2 = project(shot.to)+Vector2(0,-12)
	var facing_side: float = shot_facing(shot)
	var best: String = "attack_close" if int(shot.get("arm",0)) == 1 else "attack"
	var best_error: float = INF
	for variant in DOUBLE_THROWER_POSES:
		var pose: Dictionary = DOUBLE_THROWER_POSES[variant]
		if int(pose.arm) != int(shot.get("arm",0)): continue
		var line: Vector2 = impact-(project(shot.from)+Vector2(pose.center.x*facing_side,pose.center.y))
		var error: float = absf(rad_to_deg(atan2(line.y,maxf(absf(line.x),0.0001)))-float(pose.pitch))
		if error < best_error: best_error = error;best = variant
	return best

static func double_origin(shot: Dictionary) -> Vector2:
	var center: Vector2 = DOUBLE_THROWER_POSES[double_variant(shot)].center
	return project(shot.from)+Vector2(center.x*shot_facing(shot),center.y)

static func shot_origin(shot: Dictionary, pose_age: float = 0.0) -> Vector2:
	if int(shot.get("type",-1)) == DOUBLE_THROWER_TYPE: return double_origin(shot)
	if int(shot.get("type",-1)) == SPEARMAN_TYPE: return spear_tip(shot,spear_variant(shot))
	if int(shot.get("type",-1)) == STONE_TYPE: return catapult_origin(shot)
	if int(shot.get("type",-1)) == PALADIN_TYPE:
		var hammer: Vector2 = PALADIN_TIPS[paladin_variant(shot)]
		return project(shot.from)+Vector2(hammer.x*shot_facing(shot),hammer.y)
	if int(shot.get("type",-1)) == WARLORD_TYPE: return project(shot.from)+Vector2(WARLORD_GROUND.x*shot_facing(shot),WARLORD_GROUND.y)
	if int(shot.get("type",-1)) in TILTED_TYPES: return aimed_origin(shot)
	if SINGLE_MUZZLES.has(int(shot.get("type",-1))):
		var tip: Vector2 = SINGLE_MUZZLES[int(shot.type)]
		return project(shot.from)+Vector2(tip.x*shot_facing(shot),tip.y)
	# Points d'équipement des silhouettes, distincts du centre logique de portée.
	var art = defender_art(int(shot.type))
	var muzzle: Vector2 = art.MUZZLES[int(shot.type)]
	var pose := {"pulse": attack_pulse(pose_age), "direction": shot_facing(shot)}
	return project(shot.from)+attack_transform(int(shot.type), pose)*muzzle

static func defender_art(type: int) -> GDScript:
	return ShopArt if ShopArt.TEXTURES.has(type) else AllianceArt if AllianceArt.TEXTURES.has(type) else HordeArt

static func shot_facing(shot: Dictionary) -> float:
	return -1.0 if project(shot.to).x < project(shot.from).x else 1.0

## Point visé à l'écran : l'impact du modèle, ou la position prévue de la cible (`aim`, éclat du Paladin).
static func shot_target(shot: Dictionary) -> Vector2:
	return (shot.aim if shot.has("aim") else project(shot.to))+Vector2(0,-12)

## Vue de frappe du Paladin, d'après l'écart vertical à l'écran entre l'emplacement et la cible.
static func paladin_variant(shot: Dictionary) -> String:
	var gap: Vector2 = project(shot.to)-project(shot.from)
	var limit: float = maxf(5.0,0.33*absf(gap.x))
	return "attack_up" if gap.y < -limit else "attack_down" if gap.y > limit else "attack"

## Où le projectile du Paladin ou du Seigneur arrive : position prévue de la cible vivante à l'arrivée, sinon le point de son élimination, sinon l'impact du modèle.
func arrival_point(shot: Dictionary) -> Vector2:
	var arrival: float = float(shot.get("time",0.0))+launch_delay(shot)+flight_time(shot)
	var target: int = int(shot.get("target_id",-1))
	if model != null and target >= 0:
		for enemy in model.enemies:
			if int(enemy.id) != target: continue
			return project(model.position_at(model.distance_at(enemy,arrival),model.enemy_route_points(enemy),model.enemy_route_length(enemy)))
		for index in range(model.elimination_events.size()-1,-1,-1):
			if int(model.elimination_events[index].enemy_id) == target: return project(displayed_fall(model.elimination_events[index],arrival-float(model.elimination_events[index].time)).point)
	return project(shot.to)

## Le début du ralentissement s'affiche à l'arrivée du projectile qui l'inflige (le modèle l'applique dès le tir) : Paladin (v0.272), puis Mage de givre et Chaman des marais
## (v0.285, décision du porteur du 1er décembre 2026 : « Oui, aligne-les »). La première arrivée visible d'un de ces tirs sur la cible affiche le repère. Un ralentissement déjà
## en cours le reste ; celui d'un piège (Chausse-trappes, entrée de carte) n'attend rien.
const SLOW_DISPLAY_TYPES: Array[int] = [FROST_TYPE,WISP_TYPE,PALADIN_TYPE]
func slow_display_pending(enemy: Dictionary) -> bool:
	if model == null or not enemy.has("slow_start"): return false
	var start: float = float(enemy.slow_start)
	if model.elapsed-start >= LONGEST_LANDING: return false
	var started: bool = false # le ralentissement vient bien d'un de ces tirs
	var shown: float = INF
	for index in range(model.shots.size()-1,-1,-1):
		var shot: Dictionary = model.shots[index]
		var time: float = float(shot.time)
		if time < start-0.0005: break
		if int(shot.get("type",-1)) not in SLOW_DISPLAY_TYPES or int(shot.get("target_id",-1)) != int(enemy.id): continue
		started = started or is_equal_approx(time,start)
		shown = minf(shown,time+launch_delay(shot)+flight_time(shot))
	return started and model.elapsed < shown

static func projectile_position(shot: Dictionary, age: float) -> Vector2:
	var progress: float = clampf(age / projectile_flight(int(shot.type)),0.0,1.0)
	var origin: Vector2 = shot_origin(shot)
	var target: Vector2 = shot_target(shot)
	var point: Vector2 = origin.lerp(target,progress)
	if int(shot.type) in CURVED_TYPES: return aimed_curve(shot,progress).point
	if int(shot.type) == STONE_TYPE: return catapult_curve(shot,progress).point
	if int(shot.type) in [MACEMAN_TYPE,DART_TYPE,WISP_TYPE,TOTEM_TYPE,ELDER_TYPE,KAMIKAZE_TYPE,WARVETERAN_TYPE] or int(shot.type) in BOLT_TYPES: return point # vol rectiligne de la masse, du dard, du feu follet, de l'impulsion du totem, de l'onde de l'ancien, de la braise, de la hache du chef de guerre et des carreaux de siège
	if Model.family(shot.type) in [3,4]: point.y -= sin(PI*progress)*(15.0 if Model.family(shot.type) == 4 else 8.0)
	elif int(shot.type) == CANNON_TYPE: point.y -= sin(PI*progress)*12.0
	elif int(shot.type) == CARTRIDGE_TYPE: point.y -= sin(PI*progress)*CARTRIDGE_ARC
	elif int(shot.type) == VIAL_TYPE: point.y -= sin(PI*progress)*10.0
	elif int(shot.type) == EMBER_TYPE: point.y -= sin(PI*progress)*6.0
	return point

func _draw_projectile(shot: Dictionary, age: float, color: Color) -> void:
	if age < 0.0 or age >= projectile_flight(int(shot.type)): return
	var point: Vector2 = projectile_position(shot,age)
	var origin: Vector2 = shot_origin(shot)
	var target: Vector2 = shot_target(shot)
	var direction: Vector2 = (target-origin).normalized()
	if direction.is_zero_approx(): direction = Vector2.RIGHT
	if int(shot.type) in CURVED_TYPES: direction = aimed_curve(shot,clampf(age/PROJECTILE_FLIGHT,0.0,1.0)).direction
	if int(shot.type) in [PIKEMAN_TYPE,SPEARMAN_TYPE]: direction = aim_direction(shot)
	var side: Vector2 = direction.orthogonal()
	if int(shot.type) == PALADIN_TYPE:
		_draw_light_bolt(point,direction,side,point.distance_to(origin))
		return
	if int(shot.type) == JAVELIN_TYPE:
		_draw_javelin(point,direction,side,shot_facing(shot))
		return
	if int(shot.type) == BULLET_TYPE:
		_draw_bullet(point,direction)
		return
	if int(shot.type) == CANNON_TYPE:
		_draw_cannonball(point,direction)
		return
	if int(shot.type) == SWORD_TYPE:
		_draw_sword_strike(origin,direction,side,age/PROJECTILE_FLIGHT)
		return
	if int(shot.type) == HEAVY_CROSSBOW_TYPE and (target.x-origin.x)*shot_facing(shot) <= 0.0: return # cible derrière la pointe : impact seul
	if int(shot.type) == WATCHER_TYPE:
		if (target.x-origin.x)*shot_facing(shot) > 0.0: _draw_hatchet(point,shot,age)
		return
	if int(shot.type) == MACEMAN_TYPE:
		if (target.x-origin.x)*shot_facing(shot) > 0.0: _draw_mace(point,shot,age)
		return
	if int(shot.type) == FROST_TYPE:
		_draw_frost_crystal(point,direction,shot_facing(shot))
		return
	if int(shot.type) == DOUBLE_THROWER_TYPE:
		if (target.x-origin.x)*shot_facing(shot) > 0.0: _draw_double_axe(point,shot,age)
		return
	if int(shot.type) == SHARDTHROWER_TYPE:
		_draw_crystal_shard(point,direction,shot_facing(shot))
		return
	if int(shot.type) in [PIKEMAN_TYPE,SPEARMAN_TYPE]:
		_draw_pike_contact(origin,direction,side,age/PROJECTILE_FLIGHT)
		return
	if int(shot.type) in PIKE_TYPES:
		_draw_pike_thrust(origin,direction,side,age/PROJECTILE_FLIGHT)
		return
	if int(shot.type) == PEBBLE_TYPE:
		_draw_pebble(point,direction)
		return
	if int(shot.type) == FIRE_TYPE:
		_draw_fireball(point,direction,age,1.0)
		return
	if int(shot.type) == EMBER_TYPE:
		if (project(shot.to).x-origin.x)*shot_facing(shot) > 0.0: _draw_fireball(point,direction,age,0.6)
		return
	if int(shot.type) in SHARD_TYPES:
		_draw_shard(point,direction,side)
		return
	if int(shot.type) == CARTRIDGE_TYPE:
		_draw_cartridge(point,shot,age)
		return
	if int(shot.type) == WARVETERAN_TYPE:
		_draw_warveteran_axe(point,shot,age)
		return
	if int(shot.type) == KAMIKAZE_TYPE:
		_draw_ember_shard(point,direction,shot_facing(shot))
		return
	if int(shot.type) == RUNE_TYPE:
		_draw_rune_disc(point,shot,age)
		return
	if int(shot.type) == SHORT_BOLT_TYPE:
		_draw_short_bolt(point,direction,side)
		return
	if int(shot.type) in BOLT_TYPES:
		_draw_ballista_bolt(point,direction,side)
		return
	if int(shot.type) == VIAL_TYPE:
		_draw_vial(point,shot,age)
		return
	if int(shot.type) == PILLAGER_TYPE:
		_draw_token(point,shot,age)
		return
	if int(shot.type) == COIN_TYPE:
		_draw_coin(point,age)
		return
	if int(shot.type) == GOLD_SHARD_TYPE:
		_draw_shard(point,direction,side,Color("f3d27a"))
		return
	if int(shot.type) == WISP_TYPE:
		_draw_wisp(point,shot_facing(shot))
		return
	if int(shot.type) in PULSE_TYPES:
		if int(shot.type) == TOTEM_TYPE: _draw_totem_pulse(point)
		else: _draw_pulse(point,age,Color("d99a5b"))
		return
	if int(shot.type) == DART_TYPE:
		_draw_dart(point,direction,side)
		return
	if int(shot.type) == STONE_TYPE:
		if catapult_stone_flies(shot): _draw_stone(point,shot_facing(shot))
		return
	if int(shot.type) == LIGHTNING_TYPE:
		_draw_lightning(shot,origin,target,age)
		return
	var style: int = 0 if int(shot.type) in ARROW_TYPES else Model.family(int(shot.type))
	match style:
		0,1:
			var length: float = 13.0 if style == 0 else 9.0
			draw_line(point-direction*length,point,Color("ead9a8"),1.8 if style == 0 else 3.0,true)
			draw_colored_polygon(PackedVector2Array([point+direction*3,point-direction*3+side*3,point-direction*3-side*3]),Color("e4f0e7"))
			for sign in [-1,1]: draw_line(point-direction*(length-3),point-direction*length+side*sign*3,color,1.5,true)
		2:
			draw_circle(point,7,Color(color,0.12),true,-1,true)
			draw_circle(point,3.5,color,true,-1,true)
			draw_circle(point+Vector2(-1,-1),1.5,Color("ecffff"),true,-1,true)
		3:
			if int(shot.type) == CHAIN_AXE_TYPE:
				if (target.x-origin.x)*shot_facing(shot) > 0.0: _draw_chain_axe(point,shot,age)
			else: _draw_spinning_axe(point, age)
		4:
			var roll := sin(age/PROJECTILE_FLIGHT*PI)*0.75*shot_facing(shot)
			var fuse := point+Vector2(4,-8).rotated(roll)
			draw_circle(point,5,Color("253a3e"),true,-1,true)
			draw_arc(point,4,3.7+roll,5.0+roll,8,Color("a6b7a9"),1.5,true)
			draw_line(point+Vector2(2,-4).rotated(roll),fuse,Color("d8b16b"),1.5,true)
			draw_circle(fuse,4.0,Color(1.0,0.57,0.22,0.26),true,-1,true)
			draw_circle(fuse,1.7,Color("fff0b4"),true,-1,true)
			for spark in range(3):
				var phase := fposmod(age*17.0+float(spark)/3.0,1.0)
				var offset := Vector2.UP.rotated(roll+(spark-1)*0.65)*lerpf(2.0,7.0,phase)
				draw_circle(fuse+offset,1.1,Color(1.0,0.72,0.34,1.0-phase),true,-1,true)
		5:
			var cross := PackedVector2Array([point+Vector2(0,-6),point+Vector2(4,0),point+Vector2(0,6),point+Vector2(-4,0)])
			draw_colored_polygon(cross,color)
			draw_line(point+Vector2(0,-3),point+Vector2(0,3),Color("f5def5"),1.5,true)

## Éclat du Paladin : cœur blanc, bords dorés et courte traînée, en ligne droite.
func _draw_light_bolt(point: Vector2, direction: Vector2, side: Vector2, travelled: float) -> void:
	var tail: float = minf(16.0,travelled)
	draw_line(point-direction*tail,point,Color(1.0,0.83,0.38,0.30),5.0,true)
	draw_line(point-direction*tail*0.6,point,Color(1.0,0.93,0.66,0.55),2.4,true)
	draw_colored_polygon(PackedVector2Array([point+direction*7.5,point+side*4.0,point-direction*5.5,point-side*4.0]),Color("f2bd45"))
	draw_colored_polygon(PackedVector2Array([point+direction*4.5,point+side*2.0,point-direction*3.0,point-side*2.0]),Color("fffbe8"))

## Arrivée de l'éclat : lueur dorée brève et quatre rayons courts.
func _draw_light_impact(point: Vector2, age: float, alpha: float) -> void:
	var t: float = clampf(age/IMPACT_DURATION,0.0,1.0)
	draw_circle(point,5.0+7.0*t,Color(1.0,0.82,0.36,0.34*alpha),true,-1,true)
	draw_circle(point,maxf(0.6,4.2*(1.0-t)),Color(1.0,0.98,0.88,0.95*alpha),true,-1,true)
	for index in range(4):
		var ray: Vector2 = Vector2.RIGHT.rotated(index*PI/2.0+PI/4.0)
		draw_line(point+ray*(5.0+6.0*t),point+ray*(9.0+9.0*t),Color(1.0,0.86,0.45,0.85*alpha),1.8,true)

## Galet de la fronde elfe (type 25) : petite pierre grise et sillage léger.
func _draw_pebble(point: Vector2, direction: Vector2) -> void:
	draw_line(point-direction*8.0,point,Color(0.85,0.85,0.8,0.35),1.6,true)
	draw_circle(point,3.0,Color("6f726c"),true,-1,true)
	draw_circle(point+Vector2(-0.8,-0.8),1.0,Color("c9ccc2"),true,-1,true)

## Boule de feu (pyromancien) ou braise (brûleur de cendres, échelle réduite) : noyau clair, halo orange, étincelles.
func _draw_fireball(point: Vector2, direction: Vector2, age: float, scale: float) -> void:
	for trail in range(3):
		draw_circle(point-direction*(4.0+trail*4.5)*scale,(4.2-trail*1.0)*scale,Color(1.0,0.45,0.12,0.30-trail*0.08),true,-1,true)
	draw_circle(point,7.0*scale,Color(1.0,0.4,0.1,0.22),true,-1,true)
	draw_circle(point,4.2*scale,Color("ff8a2a"),true,-1,true)
	draw_circle(point,2.2*scale,Color("fff0b4"),true,-1,true)
	for spark in range(3):
		var phase := fposmod(age*19.0+float(spark)/3.0,1.0)
		draw_circle(point+Vector2.UP.rotated((spark-1)*0.9)*lerpf(3.0,8.0,phase)*scale,1.0,Color(1.0,0.75,0.3,1.0-phase),true,-1,true)

## Éclat de cristal du lance-éclats gobelin : losange turquoise allongé.
func _draw_shard(point: Vector2, direction: Vector2, side: Vector2, fill: Color = Color("7fe8e0")) -> void:
	var shard := PackedVector2Array([point+direction*6.0,point+side*2.4,point-direction*5.0,point-side*2.4])
	draw_colored_polygon(shard,fill)
	shard.append(shard[0])
	draw_polyline(shard,Color("1a4a50"),1.1,true)
	draw_line(point-direction*5.0,point+direction*3.0,Color(1.0,1.0,1.0,0.6),0.9,true)

## Cartouche en bois du piégeur nain : petit cylindre cerclé de fer.
func _draw_cartridge(point: Vector2, shot: Dictionary, age: float) -> void:
	var facing: float = shot_facing(shot)
	var scale: float = CARTRIDGE_WIDTH/CARTRIDGE_TEXTURE.get_size().x
	draw_set_transform(point,clampf(age/PROJECTILE_FLIGHT,0.0,1.0)*TAU*facing,Vector2(facing,1.0))
	draw_texture_rect(CARTRIDGE_TEXTURE,Rect2(-CARTRIDGE_TEXTURE.get_size()*scale*0.5,CARTRIDGE_TEXTURE.get_size()*scale),false)
	draw_set_transform(Vector2.ZERO)

## Gros carreau de siège de la Balliste royale et de la Baliste de guerre : long fût, pointe de fer et empennage (vol rectiligne depuis le rail, v0.239).
func _draw_ballista_bolt(point: Vector2, direction: Vector2, side: Vector2) -> void:
	var tail: Vector2 = point-direction*20.0
	draw_line(tail,point,Color("1a2524"),4.4,true)
	draw_line(tail,point,Color("c8a46a"),2.6,true)
	var head := PackedVector2Array([point+direction*8.0,point+side*3.2,point-side*3.2])
	draw_colored_polygon(head,Color("d6dad8"))
	draw_line(tail,tail+direction*6.0+side*3.4,Color("e4e0cf"),1.6,true)
	draw_line(tail,tail+direction*6.0-side*3.4,Color("e4e0cf"),1.6,true)

## Hache du Chef de guerre vétéran : le dessin du lot de Codex (`Hache_chef_guerre.png`), départ à 48° puis un tour complet pendant le vol, retournée avec la pose.
func _draw_warveteran_axe(point: Vector2, shot: Dictionary, age: float) -> void:
	var facing: float = shot_facing(shot)
	var scale: float = WARVETERAN_AXE_HEIGHT/WARVETERAN_AXE_TEXTURE.get_size().y
	draw_set_transform(point,(deg_to_rad(WARVETERAN_AXE_ANGLE)+clampf(age/PROJECTILE_FLIGHT,0.0,1.0)*TAU)*facing,Vector2(facing,1.0))
	draw_texture_rect(WARVETERAN_AXE_TEXTURE,Rect2(-WARVETERAN_AXE_TEXTURE.get_size()*scale*0.5,WARVETERAN_AXE_TEXTURE.get_size()*scale),false)
	draw_set_transform(Vector2.ZERO)

## Braise du Gobelin des braises : le dessin du lot de Codex (`Braise_facette.png`), retourné avec la pose puis tourné pour que l'axe du dessin pointe sur la cible.
static func ember_shard_rotation(direction: Vector2, facing: float) -> float:
	var axis := Vector2(EMBER_SHARD_AXIS.x*facing,EMBER_SHARD_AXIS.y)
	return direction.angle()-axis.angle()

func _draw_ember_shard(point: Vector2, direction: Vector2, facing: float) -> void:
	var scale: float = EMBER_SHARD_WIDTH/EMBER_SHARD_TEXTURE.get_size().x
	draw_set_transform(point,ember_shard_rotation(direction,facing),Vector2(facing,1.0))
	draw_texture_rect(EMBER_SHARD_TEXTURE,Rect2(-EMBER_SHARD_TEXTURE.get_size()*scale*0.5,EMBER_SHARD_TEXTURE.get_size()*scale),false)
	draw_set_transform(Vector2.ZERO)

## Disque runique du Poseur de mines : le dessin du lot de Codex (`Disque_runique.png`), un tour complet pendant le vol, retourné avec la pose.
func _draw_rune_disc(point: Vector2, shot: Dictionary, age: float) -> void:
	var facing: float = shot_facing(shot)
	var scale: float = RUNE_WIDTH/RUNE_TEXTURE.get_size().x
	draw_set_transform(point,clampf(age/PROJECTILE_FLIGHT,0.0,1.0)*TAU*facing,Vector2(facing,1.0))
	draw_texture_rect(RUNE_TEXTURE,Rect2(-RUNE_TEXTURE.get_size()*scale*0.5,RUNE_TEXTURE.get_size()*scale),false)
	draw_set_transform(Vector2.ZERO)

## Carreau court de l'arbalète de poing du tirailleur gnome : petit fût clair, pointe de fer, deux plumes.
func _draw_short_bolt(point: Vector2, direction: Vector2, side: Vector2) -> void:
	var tail: Vector2 = point-direction*9.0
	draw_line(tail,point,Color("1a2524"),3.0,true)
	draw_line(tail,point,Color("d9bf8a"),1.6,true)
	draw_colored_polygon(PackedVector2Array([point+direction*4.0,point+side*2.0,point-side*2.0]),Color("d6dad8"))
	draw_line(tail,tail+direction*3.0+side*2.0,Color("c0504a"),1.2,true)
	draw_line(tail,tail+direction*3.0-side*2.0,Color("c0504a"),1.2,true)

## Fiole de l'alchimiste gnome : verre verdâtre qui tourne, liquide vif.
func _draw_vial(point: Vector2, shot: Dictionary, age: float) -> void:
	var facing: float = shot_facing(shot)
	var scale: float = VIAL_WIDTH/VIAL_TEXTURE.get_size().x
	draw_set_transform(point,clampf(age/PROJECTILE_FLIGHT,0.0,1.0)*TAU*facing,Vector2(facing,1.0))
	draw_texture_rect(VIAL_TEXTURE,Rect2(-VIAL_TEXTURE.get_size()*scale*0.5,VIAL_TEXTURE.get_size()*scale),false)
	draw_set_transform(Vector2.ZERO)

## Jeton du Pillard gobelin : le dessin du lot de Codex (`Jeton_pillard.png`), 8 px de large, un tour complet pendant le vol, retourné avec la pose.
func _draw_token(point: Vector2, shot: Dictionary, age: float) -> void:
	var facing: float = shot_facing(shot)
	var scale: float = TOKEN_WIDTH/TOKEN_TEXTURE.get_size().x
	draw_set_transform(point,clampf(age/PROJECTILE_FLIGHT,0.0,1.0)*TAU*facing,Vector2(facing,1.0))
	draw_texture_rect(TOKEN_TEXTURE,Rect2(-TOKEN_TEXTURE.get_size()*scale*0.5,TOKEN_TEXTURE.get_size()*scale),false)
	draw_set_transform(Vector2.ZERO)

## Pièce du marchand mercenaire : disque d'or qui tourne sur lui-même.
func _draw_coin(point: Vector2, age: float) -> void:
	var squash: float = absf(cos(age/PROJECTILE_FLIGHT*TAU*1.5))*0.8+0.2
	draw_set_transform(point,0.0,Vector2(1.0,squash))
	draw_circle(Vector2.ZERO,4.4,Color("8a6a1c"),true,-1,true)
	draw_circle(Vector2.ZERO,3.3,Color("f3d27a"),true,-1,true)
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)

## Feu follet du chaman des marais : lueur verte qui palpite.
## Feu follet de la Chamane des marais : la volute du lot de Codex (`Feu_follet.png`), debout, retournée avec la pose selon le côté du tir.
func _draw_wisp(point: Vector2, facing: float) -> void:
	draw_set_transform(point,0.0,Vector2(facing,1.0))
	draw_texture_rect(WISP_TEXTURE,Rect2(-WISP_PIVOT_PX*WISP_SCALE,WISP_TEXTURE.get_size()*WISP_SCALE),false)
	draw_set_transform(Vector2.ZERO)

## Impulsion du Totem de guerre : le dessin du lot de Codex (`Impulsion_totem.png`), centré sur son trajet.
func _draw_totem_pulse(point: Vector2) -> void:
	draw_texture_rect(TOTEM_PULSE_TEXTURE,Rect2(point-TOTEM_PULSE_PIVOT_PX*TOTEM_PULSE_SCALE,TOTEM_PULSE_TEXTURE.get_size()*TOTEM_PULSE_SCALE),false)

## Impulsion du totem de guerre (dorée) ou onde de l'ancien des tribus (cuivrée) : anneau qui grandit en avançant.
func _draw_pulse(point: Vector2, age: float, color: Color) -> void:
	var grow: float = clampf(age/PROJECTILE_FLIGHT,0.0,1.0)
	draw_arc(point,3.0+grow*6.0,0.0,TAU,20,Color(color,0.9-grow*0.4),2.0,true)
	draw_circle(point,2.2,color,true,-1,true)

## Dard de la sarbacane gobeline : fine tige claire à pointe sombre.
func _draw_dart(point: Vector2, direction: Vector2, side: Vector2) -> void:
	draw_line(point-direction*11.0,point,Color("e7d9a8"),1.6,true)
	draw_line(point-direction*11.0,point-direction*8.0+side*2.0,Color("c0504a"),1.2,true)
	draw_line(point-direction*11.0,point-direction*8.0-side*2.0,Color("c0504a"),1.2,true)
	draw_circle(point,1.6,Color("2f3a34"),true,-1,true)

## Pierre de la catapulte gobeline : le dessin du lot de Codex (`pierre.png`), retourné une seule fois selon le côté du tir.
func _draw_stone(point: Vector2, facing: float) -> void:
	draw_set_transform(point,0.0,Vector2(facing,1.0))
	draw_texture_rect(CATAPULT_TEXTURE,Rect2(-CATAPULT_PIVOT_PX*CATAPULT_SCALE,CATAPULT_TEXTURE.get_size()*CATAPULT_SCALE),false)
	draw_set_transform(Vector2.ZERO)

## Éclair du mage de la foudre : tracé brisé depuis la main avancée jusqu'à la cible, puis vers les cibles secondaires réellement touchées.
func _draw_lightning(shot: Dictionary, origin: Vector2, target: Vector2, age: float) -> void:
	var fade: float = 1.0-clampf(age/PROJECTILE_FLIGHT,0.0,1.0)*0.4
	var chains: Array = [[origin,target]]
	var previous: Vector2 = target
	for extra in shot.get("secondary",[]):
		var point: Vector2 = project(extra)+Vector2(0,-12)
		chains.append([previous,point])
		previous = point
	for link in chains:
		var path := _jagged_path(link[0],link[1],int(age*60.0))
		draw_polyline(path,Color(0.55,0.75,1.0,0.45*fade),5.0,true)
		draw_polyline(path,Color(0.92,0.97,1.0,fade),1.8,true)
		# Ramifications : brèves branches de part et d'autre du tracé principal.
		for index in range(1,path.size()-1,2):
			var forward: Vector2 = (path[index+1]-path[index-1]).normalized()
			var side_sign: float = 1.0 if (index/2+int(age*60.0)) % 2 == 0 else -1.0
			var tip: Vector2 = path[index]+(forward*0.5+forward.orthogonal()*side_sign).normalized()*7.0
			draw_line(path[index],tip,Color(0.55,0.75,1.0,0.4*fade),3.0,true)
			draw_line(path[index],tip,Color(0.92,0.97,1.0,0.85*fade),1.1,true)
	# Éclat sur chaque cible réellement touchée.
	for hit in [target]+chains.slice(1).map(func(link): return link[1]):
		var flare: float = fade
		draw_circle(hit,5.0,Color(0.55,0.75,1.0,0.35*flare),true,-1,true)
		draw_circle(hit,2.4,Color(0.95,0.99,1.0,flare),true,-1,true)
		for ray in range(4):
			var spoke: Vector2 = Vector2.RIGHT.rotated(ray*PI/2.0+PI/4.0)
			draw_line(hit+spoke*3.0,hit+spoke*7.0,Color(0.92,0.97,1.0,0.8*flare),1.2,true)

static func _jagged_path(from: Vector2, to: Vector2, seed_value: int) -> PackedVector2Array:
	var path := PackedVector2Array([from])
	var axis: Vector2 = to-from
	var normal: Vector2 = axis.orthogonal().normalized()
	var steps: int = maxi(3,int(axis.length()/9.0))
	for step in range(1,steps):
		var jitter: float = sin(float(seed_value*37+step*91))*5.0
		path.append(from+axis*float(step)/float(steps)+normal*jitter)
	path.append(to)
	return path

## Boulet du bombardier nain (type 13) : sphère de fonte avec fumée de poudre.
func _draw_cannonball(point: Vector2, direction: Vector2) -> void:
	for puff in range(3):
		draw_circle(point-direction*(5.0+puff*5.0),3.5-puff*0.8,Color(0.78,0.78,0.74,0.32-puff*0.08),true,-1,true)
	draw_circle(point,4.6,Color("1d2224"),true,-1,true)
	draw_circle(point+Vector2(-1.4,-1.4),1.6,Color("c7d2cf"),true,-1,true)

## Éclat de cristal du Lance-éclats (type 18) : le dessin du lot de Codex, orienté selon la droite de vol ; le reflet à gauche garde l'éclairage en haut.
func _draw_crystal_shard(point: Vector2, direction: Vector2, facing: float) -> void:
	draw_set_transform_matrix(Transform2D(direction,direction.orthogonal()*facing,point))
	draw_texture_rect(SHARD_TEXTURE,Rect2(-SHARD_PIVOT_PX*SHARD_SCALE,SHARD_TEXTURE.get_size()*SHARD_SCALE),false)
	draw_set_transform(Vector2.ZERO)

## Éclat de contact du Piquier humain (type 14) : bref éclat à la pointe de la pique dessinée dans la planche (aucune pique dessinée par le jeu).
func _draw_pike_contact(origin: Vector2, direction: Vector2, side: Vector2, progress: float) -> void:
	var t: float = clampf(progress,0.0,1.0)
	var fade: float = 1.0-t
	draw_circle(origin,3.6*(1.0-0.4*t),Color(1.0,0.97,0.85,0.55*fade),true,-1,true)
	for index in range(3):
		var spread: float = (float(index)-1.0)*0.7
		var ray: Vector2 = (direction.rotated(spread)*(4.0+7.0*t))
		draw_line(origin+ray*0.4,origin+ray,Color(1.0,1.0,0.92,0.9*fade),1.4,true)
	draw_circle(origin,1.6,Color(1.0,1.0,1.0,fade),true,-1,true)

## Coup de pique de l'ancien rendu (lance-épieu orc, type 20) : la pointe jaillit vers la cible sur 15 px puis se retire.
func _draw_pike_thrust(origin: Vector2, direction: Vector2, side: Vector2, progress: float) -> void:
	var reach: float = sin(PI*clampf(progress,0.0,1.0))*15.0
	var tip: Vector2 = origin+direction*reach
	draw_line(origin-direction*6.0,tip,Color("1a2524"),3.6,true)
	draw_line(origin-direction*6.0,tip,Color("c79a62"),2.0,true)
	var head := PackedVector2Array([tip+direction*6.0,tip+side*2.6,tip-side*2.6])
	draw_colored_polygon(head,Color("dfeae6"))
	draw_line(tip+direction*6.0,tip-direction*1.0,Color(1.0,1.0,1.0,0.6),1.0,true)

## Coup d'épée courte du fantassin squelette : croissant clair qui balaie un arc devant lui. L'épée elle-même est dans le sprite : on ne redessine pas de lame.
func _draw_sword_strike(origin: Vector2, direction: Vector2, _side: Vector2, progress: float) -> void:
	var t: float = clampf(progress,0.0,1.0)
	var center: float = direction.angle()
	var head: float = center+lerpf(-0.95,0.95,t)
	var tail: float = head-0.9
	var fade: float = 1.0-t*0.5
	var radius: float = 15.0
	var base: Vector2 = origin-direction*3.0
	draw_arc(base,radius,tail,head,14,Color(0.96,0.93,0.82,0.38*fade),8.0,true)
	draw_arc(base,radius,tail+0.25,head,12,Color(0.98,0.96,0.88,0.95*fade),3.4,true)
	draw_circle(base+Vector2.from_angle(head)*radius,2.0,Color(1.0,1.0,0.95,fade),true,-1,true)

## Balle de l'arquebusière naine (type 12) : boule de plomb précédée d'un éclat de poudre, sans empennage de flèche.
func _draw_bullet(point: Vector2, direction: Vector2) -> void:
	draw_line(point-direction*9.0,point,Color(1.0,0.82,0.45,0.55),2.2,true)
	draw_circle(point,2.6,Color("2a2d2e"),true,-1,true)
	draw_circle(point+Vector2(-0.8,-0.8),1.0,Color("d8e2dc"),true,-1,true)

## Javeline du lanceur de javeline troll (type 17) : lance droite, sans rotation, au lieu de la hache de sa famille.
func _draw_javelin(point: Vector2, direction: Vector2, side: Vector2, facing: float = 1.0) -> void:
	if JAVELIN_TEXTURE != null:
		# Dessin du lot de Codex : le même sprite que la javeline tenue en main ; le reflet à gauche garde l'éclairage en haut.
		draw_set_transform_matrix(Transform2D(direction,direction.orthogonal()*facing,point))
		draw_texture_rect(JAVELIN_TEXTURE,Rect2(-JAVELIN_PIVOT_PX*JAVELIN_SCALE,Vector2(495.0,60.0)*JAVELIN_SCALE),false)
		draw_set_transform(Vector2.ZERO)
		return
	var tail: Vector2 = point-direction*17.0
	draw_line(tail,point,Color("1a2524"),3.6,true)
	draw_line(tail,point,Color("c79a62"),2.0,true)
	var head := PackedVector2Array([point+direction*7.0,point+side*2.8,point-side*2.8])
	draw_colored_polygon(head,Color("d6e6e0"))
	head.append(head[0])
	draw_polyline(head,Color("1a2524"),1.2,true)
	draw_line(tail,tail+direction*5.0+side*3.0,Color("e0b44a"),1.4,true)
	draw_line(tail,tail+direction*5.0-side*3.0,Color("e0b44a"),1.4,true)

## Pastilles d'état au-dessus de la barre de PV, dans l'ordre marque, pillage, volatilité, centrées avec 18 px d'entraxe.
## `shots` (les tirs de la vague) : le losange d'une marque nouvelle de l'Éclaireur-observateur ou du Totem de guerre attend son geste ou son impulsion.
static func enemy_badges(enemy: Dictionary, elapsed: float, shots: Array = []) -> Array[String]:
	var badges: Array[String] = []
	if float(enemy.get("marked_until",-1.0)) > elapsed and not mark_display_pending(enemy,elapsed,shots): badges.append("mark")
	if float(enemy.get("loot_until",-1.0)) >= elapsed and not loot_display_pending(enemy,elapsed,shots): badges.append("loot")
	if float(enemy.get("volatile_until",-1.0)) >= elapsed and not enemy.get("exploded",false) and not effect_display_pending(enemy,elapsed,shots,"volatile",VOLATILE_DISPLAY_TYPES): badges.append("volatile")
	return badges

## Losange différé (v0.235-v0.236) : une marque nouvelle de l'Éclaireur-observateur s'affiche à son geste pointé (0,32 s après le tir, lot Codex 88784cf),
## celle du Totem de guerre à l'arrivée de son impulsion (0,42 s, lot b36a4eb). Le losange apparaît à la première arrivée visible d'un tir marqueur sur la cible
## depuis la pose de la marque : une marque posée entre-temps par un autre tir (Marque du chasseur, autre marqueur sans délai) s'affiche aussitôt. Une marque déjà visible
## (renouvellement, Marque du chasseur) le reste. Rendu seulement : le modèle applique la marque et son bonus dès le tir.
const MARK_DISPLAY_DELAYS: Dictionary = {31: 0.32, 34: 0.42}

## Badge de pillage du Pillard gobelin (v0.237, demande du porteur) : un pillage nouveau s'affiche à l'impact du jeton (0,36 s + vol, soit 0,48 s, ou 0,36 s sans vol à bout portant).
## Le Marchand mercenaire suit la même règle depuis la v0.283 (décision du porteur du 1er décembre 2026 : « Oui, aligne-le ») : badge à l'arrivée de la pièce (0,40 s + vol, soit 0,52 s).
## Un badge déjà visible le reste lors d'un renouvellement ; la première arrivée visible d'un tir pillard sur la cible l'affiche. Rendu seulement : le pillage du modèle prend effet dès le tir.
const LOOT_DISPLAY_TYPES: Array[int] = [COIN_TYPE,PILLAGER_TYPE]
## Badge de volatilité du Gobelin des braises (v0.238, demande du porteur) : à l'impact de la braise (0,52 s, ou 0,40 s sans vol). L'Alchimiste suit la même règle depuis la v0.284
## (décision du porteur du 1er décembre 2026 : « Oui, aligne-le ») : badge à l'arrivée de la fiole (0,40 s + vol, soit 0,52 s). Rendu seulement.
const VOLATILE_DISPLAY_TYPES: Array[int] = [VIAL_TYPE,KAMIKAZE_TYPE]

## Badge d'état différé jusqu'à l'impact du projectile (`key` : clé notée par le modèle sur le tir, « new » ou « renewed »), pour les types de `types`.
static func effect_display_pending(enemy: Dictionary, elapsed: float, shots: Array, key: String, types: Array) -> bool:
	var id: int = int(enemy.get("id",-1))
	var placed := -INF
	for shot in shots:
		if int(shot.get("target_id",-2)) == id and str(shot.get(key,"")) == "new" and float(shot.get("time",0.0)) <= elapsed: placed = maxf(placed,float(shot.get("time",0.0)))
	if placed == -INF: return false
	var shown := INF
	for shot in shots:
		var time: float = float(shot.get("time",0.0))
		if int(shot.get("target_id",-2)) == id and shot.has(key) and time >= placed and time <= elapsed:
			shown = minf(shown,time+(launch_delay(shot)+flight_time(shot) if int(shot.get("type",-1)) in types else 0.0))
	return elapsed < shown

static func loot_display_pending(enemy: Dictionary, elapsed: float, shots: Array) -> bool:
	var id: int = int(enemy.get("id",-1))
	var placed := -INF
	for shot in shots:
		if int(shot.get("target_id",-2)) == id and str(shot.get("loot","")) == "new" and float(shot.get("time",0.0)) <= elapsed: placed = maxf(placed,float(shot.get("time",0.0)))
	if placed == -INF: return false
	var shown := INF
	for shot in shots:
		var time: float = float(shot.get("time",0.0))
		if int(shot.get("target_id",-2)) == id and shot.has("loot") and time >= placed and time <= elapsed:
			shown = minf(shown,time+(launch_delay(shot)+flight_time(shot) if int(shot.get("type",-1)) in LOOT_DISPLAY_TYPES else 0.0))
	return elapsed < shown

static func mark_display_pending(enemy: Dictionary, elapsed: float, shots: Array) -> bool:
	var id: int = int(enemy.get("id",-1))
	var placed := -INF
	for shot in shots:
		if int(shot.get("target_id",-2)) == id and str(shot.get("mark","")) == "new" and float(shot.get("time",0.0)) <= elapsed: placed = maxf(placed,float(shot.get("time",0.0)))
	if placed == -INF: return false
	var shown := INF
	for shot in shots:
		var time: float = float(shot.get("time",0.0))
		if int(shot.get("target_id",-2)) == id and shot.has("mark") and time >= placed and time <= elapsed:
			shown = minf(shown,time+float(MARK_DISPLAY_DELAYS.get(int(shot.get("type",-1)),0.0)))
	return elapsed < shown

## Repères compacts des effets de boutique (lots 815fc15 et eb15ffb de Codex, validés par le porteur le 22 novembre 2026) : quand une autre cible
## porteuse d'un état passe à moins de 64 px (distance projetée), les cercles s'effacent au profit d'une rangée sur fond sombre reliée à la jauge ;
## l'espacement passe de 26 à 9 px et les symboles de 22 à 9 px, entièrement à 40 px. Quand un état voisin apparaît, expire ou meurt avec sa cible,
## le passage se fait en BADGE_BLEND_TIME secondes de combat (il suit la vitesse et s'arrête avec la pause). Bornes : réglages de prototype à confirmer.
## Rangée resserrée contre la jauge et cadre de la cible inspectée (v0.332, maquettes 3d3e1d25 et f3182274 de Codex, intégration demandée par le porteur le 20 décembre 2026) :
## la rangée de la v0.242 (15 px d'espacement, 16 px de haut) recouvrait celle du voisin quand les ennemis se suivaient à une vingtaine de pixels.
const BADGE_COMPACT_FAR := 64.0
const BADGE_COMPACT_NEAR := 40.0
const BADGE_CENTER := -10.0 # cercles d'une cible isolée, par rapport au haut de la barre
const BADGE_COMPACT_CENTER := -7.0
const BADGE_COMPACT_HEIGHT := 10.0
const BADGE_COMPACT_SPACING := 9.0
const BADGE_COMPACT_SIZE := 9.0
const BADGE_SHIELD_LIFT := Vector2(3.0,7.0) # jauge de bouclier longue, écu doré des groupes
const BADGE_INSPECTED_CENTER := -14.0
const BADGE_INSPECTED_FRAME := Vector2(36,14)
const BADGE_FILL := Color(0.035,0.085,0.08)
const BADGE_BLEND_TIME := 0.25
var _badge_frame := Rect2() # cadre des états de la cible inspectée, pour l'image en cours
var _badge_blend: Dictionary = {} # id d'ennemi -> {"value", "time"} : compacité affichée et temps de combat de la dernière image

static func badge_compactness(nearest: float) -> float:
	return 1.0-smoothstep(BADGE_COMPACT_NEAR,BADGE_COMPACT_FAR,nearest)

static func blend_compactness(previous: float, target: float, dt: float) -> float:
	return move_toward(previous,target,maxf(0.0,dt)/BADGE_BLEND_TIME)

## Compacité visée : distance projetée à la plus proche autre cible qui affiche un état.
func badge_target(enemy: Dictionary) -> float:
	var nearest := INF
	var here: Vector2 = project(model.enemy_position(enemy))
	for other in model.enemies:
		if other.id == enemy.id or float(other.get("hp",0.0)) <= 0.0 or enemy_badges(other,model.elapsed,model.shots).is_empty(): continue
		nearest = minf(nearest,here.distance_to(project(model.enemy_position(other))))
	return badge_compactness(nearest)

## Compacité affichée : suit la cible sans saut quand un état voisin apparaît ou expire. Une cible qui reçoit son premier état part directement de la valeur visée.
func badge_compactness_now(enemy: Dictionary) -> float:
	var target: float = badge_target(enemy)
	var previous: Dictionary = _badge_blend.get(enemy.id,{})
	var value: float = target
	if not previous.is_empty() and model.elapsed >= float(previous.time):
		value = blend_compactness(float(previous.value),target,model.elapsed-float(previous.time))
	_badge_blend[enemy.id] = {"value":value,"time":model.elapsed}
	return value

## Signes de la rangée serrée, au pixel (maquette 3d3e1d25 de Codex) : losange de marque, pièce du pillage, éclat de volatilité. Les grands symboles réduits à 9 px ne se lisent plus.
const BADGE_SIGNS: Dictionary = {
	"mark":["....#....","...###...","..##.##..",".##...##.","..##.##..","...###...","....#...."],
	"loot":["...###...","..##o##..",".###o###.",".###o###.",".###o###.","..#####..","...###..."],
	"volatile":["..#...#..","..#####..","..#####..","###ooo###","..#####..","..#####..","..#...#.."]}
const BADGE_SIGN_COLORS: Dictionary = {"mark":[Color("ff709e")],"loot":[Color("ffdd63"),Color("77420c")],"volatile":[Color("ff8633"),Color("fff0bc")]}
static var _badge_signs: Dictionary = {}
static func badge_sign(name: String) -> Texture2D:
	if not _badge_signs.has(name):
		var rows: Array = BADGE_SIGNS[name]
		var image := Image.create_empty(str(rows[0]).length(),rows.size(),false,Image.FORMAT_RGBA8)
		for y in range(rows.size()):
			for x in range(str(rows[y]).length()):
				var ink: int = "#o".find(str(rows[y])[x])
				if ink >= 0: image.set_pixel(x,y,BADGE_SIGN_COLORS[name][ink])
		_badge_signs[name] = ImageTexture.create_from_image(image)
	return _badge_signs[name]

## Place d'une rangée d'états : centre, emprise et compacité. `bar` est le coin haut gauche de la barre de vie. Un bouclier relève la rangée serrée au-dessus de sa jauge ;
## la cible inspectée dans un groupe prend un cadre fixe, relié à sa jauge par le chevron d'inspection.
static func badge_layout(bar: Vector2, count: int, compactness: float, lift: float, inspected: bool) -> Dictionary:
	var tight: float = BADGE_INSPECTED_CENTER if inspected else BADGE_COMPACT_CENTER-lift
	if compactness >= 1.0: bar = bar.round() # signes nets, comme l'écu doré
	var center: Vector2 = bar+Vector2(12,lerpf(BADGE_CENTER,tight,compactness))
	var spacing: float = lerpf(FX_BADGE_SPACING,BADGE_COMPACT_SPACING,compactness)
	var loose := Vector2(float(count-1)*FX_BADGE_SPACING+FX_BADGE_SIZE.x*1.24,FX_BADGE_SIZE.y*1.24)
	var row: Vector2 = BADGE_INSPECTED_FRAME if inspected else Vector2(float(count)*BADGE_COMPACT_SPACING+4.0,BADGE_COMPACT_HEIGHT)
	var size: Vector2 = loose.lerp(row,compactness)
	return {"center":center,"spacing":spacing,"row":Rect2(center-row*0.5,row),"rect":Rect2(center-size*0.5,size)}

## Hauteur prise par le bouclier au-dessus de la barre : jauge longue, ou écu doré des groupes serrés.
func badge_shield_lift(enemy: Dictionary) -> float:
	return lerpf(BADGE_SHIELD_LIFT.x,BADGE_SHIELD_LIFT.y,alarm_compact(int(enemy.id))) if float(enemy.get("shield",0.0)) > 0.0 else 0.0

func enemy_bar_position(enemy: Dictionary, point: Vector2) -> Vector2:
	return point+Vector2(-12,-39*_enemy_scale(enemy))-Vector2(0,updraft_lift(enemy))

## Cadre de la cible inspectée, connu avant le dessin des ennemis ; vide si elle est isolée, sans état ou sans barre de vie affichée.
func inspected_badge_frame(points: Dictionary) -> Rect2:
	for enemy in model.enemies:
		if int(enemy.id) != inspected_enemy_id or not points.has(int(enemy.id)) or model.enemy_underground(enemy): continue
		var count: int = enemy_badges(enemy,model.elapsed,model.shots).size()
		if count == 0: break
		var compactness: float = badge_compactness_now(enemy)
		if compactness > 0.0: return badge_layout(enemy_bar_position(enemy,points[int(enemy.id)]),count,compactness,0.0,true).rect
	return Rect2()

## Seuls les voisins dont la rangée toucherait le cadre de la cible inspectée s'effacent, le temps du survol.
func badges_hidden(enemy: Dictionary, rect: Rect2) -> bool:
	return int(enemy.id) != inspected_enemy_id and _badge_frame.has_area() and _badge_frame.intersects(rect)

func _draw_enemy_badges(enemy: Dictionary, bar_position: Vector2) -> void:
	var badges: Array[String] = enemy_badges(enemy,model.elapsed,model.shots)
	if badges.is_empty():
		_badge_blend.erase(enemy.id)
		return
	var textures := {"mark":FX_MARK,"loot":FX_LOOT,"volatile":FX_VOLATILE}
	var compactness: float = badge_compactness_now(enemy)
	var inspected: bool = int(enemy.id) == inspected_enemy_id
	var layout: Dictionary = badge_layout(bar_position,badges.size(),compactness,badge_shield_lift(enemy),inspected)
	if badges_hidden(enemy,layout.rect): return
	var group_center: Vector2 = layout.center
	var row: Rect2 = layout.row
	if compactness > 0.0 and inspected:
		draw_rect(row,Color(BADGE_FILL,compactness))
		draw_rect(row.grow(-0.5),Color(BAR_INSPECTED,compactness),false,1.0)
	elif compactness > 0.0:
		var radius: float = row.size.y*0.5
		var fill := Color(BADGE_FILL,0.93*compactness)
		draw_rect(row.grow_individual(-radius,0,-radius,0),fill)
		draw_circle(Vector2(row.position.x+radius,group_center.y),radius,fill,true,-1,true)
		draw_circle(Vector2(row.end.x-radius,group_center.y),radius,fill,true,-1,true)
	var spacing: float = layout.spacing
	var size: float = lerpf(FX_BADGE_SIZE.x,BADGE_COMPACT_SIZE,compactness)
	for index in range(badges.size()):
		var center: Vector2 = group_center+Vector2((float(index)-float(badges.size()-1)*0.5)*spacing,0)
		if compactness < 1.0: # Cercles des cibles isolées (fond sombre : le marqueur reste lisible sur tous les décors), effacés en groupe.
			var fade: float = 1.0-compactness
			draw_circle(center,FX_BADGE_SIZE.x*0.62,Color(0.05,0.07,0.06,0.78*fade),true,-1,true)
			draw_arc(center,FX_BADGE_SIZE.x*0.62,0.0,TAU,20,Color(FX_BADGE_COLORS[badges[index]],fade),1.6,true)
		var texture: Texture2D = textures[badges[index]]
		if compactness < 1.0:
			var inset: float = (7.0 if badges[index] == "loot" else 3.0)*compactness # recadrage de l'essai de Codex pendant le passage en rangée
			draw_texture_rect_region(texture,Rect2(center-Vector2.ONE*size*0.5,Vector2.ONE*size),Rect2(Vector2.ONE*inset,texture.get_size()-Vector2.ONE*2.0*inset),Color(1,1,1,1.0-compactness))
		if compactness > 0.0:
			var sign: Texture2D = badge_sign(badges[index])
			draw_texture(sign,(center-sign.get_size()*0.5).round() if compactness >= 1.0 else center-sign.get_size()*0.5,Color(1,1,1,compactness))

## Explosions de réaction en chaîne : anneau bref et éclats, à la position de l'ennemi mort.
func _stage_volatile_bursts() -> void:
	for event in model.explosion_events:
		var age: float = model.elapsed-float(event.time)
		if age < 0.0 or age >= FX_BURST_DURATION: continue
		var scale: float = (0.7+age/FX_BURST_DURATION*0.5)*clampf(float(event.radius)/1.4,0.8,1.6)
		var size := Vector2(41,27)*scale
		var center: Vector2 = project(event.position)+Vector2(0,-6)
		_at(project(event.position).y,STAGE_ABOVE,"volatile",draw_texture_rect.bind(FX_BURST,Rect2(center-size*0.5,size),false,Color(1,1,1,1.0-age/FX_BURST_DURATION)))

## Hache en chaîne : la texture du lot de Codex, partie de l'angle de la planche puis en rotation comme la hache ordinaire ; retournée une seule fois selon le côté du tir.
func _draw_chain_axe(point: Vector2, shot: Dictionary, age: float) -> void:
	var facing: float = shot_facing(shot)
	var start_angle: float = deg_to_rad(float(CHAIN_AXE_ANGLES[aim_pitch(shot)]))
	draw_set_transform(point,(start_angle+age/PROJECTILE_FLIGHT*TAU)*facing,Vector2(facing,1.0))
	draw_texture_rect(CHAIN_AXE_TEXTURE,Rect2(-CHAIN_AXE_PIVOT_PX*CHAIN_AXE_SCALE,CHAIN_AXE_TEXTURE.get_size()*CHAIN_AXE_SCALE),false)
	draw_set_transform(Vector2.ZERO)

func _draw_hatchet(point: Vector2, shot: Dictionary, age: float) -> void:
	var facing: float = shot_facing(shot)
	var start_angle: float = deg_to_rad(float(aim_pitch(shot)))
	draw_set_transform(point,(start_angle+age/PROJECTILE_FLIGHT*TAU)*facing,Vector2(facing,1.0))
	draw_texture_rect(WATCHER_TEXTURE,Rect2(-WATCHER_PIVOT_PX*WATCHER_SCALE,WATCHER_TEXTURE.get_size()*WATCHER_SCALE),false)
	draw_set_transform(Vector2.ZERO)

## Masse du Lanceur de masse orc : part de l'angle de sa silhouette dans la planche choisie, puis un tour complet pendant le vol ; retournée une seule fois selon le côté du tir.
func _draw_mace(point: Vector2, shot: Dictionary, age: float) -> void:
	var facing: float = shot_facing(shot)
	var start_angle: float = deg_to_rad(float(MACE_ANGLES[aim_pitch(shot)]))
	draw_set_transform(point,(start_angle+age/PROJECTILE_FLIGHT*TAU)*facing,Vector2(facing,1.0))
	draw_texture_rect(MACE_TEXTURE,Rect2(-MACE_PIVOT_PX*MACE_SCALE,MACE_TEXTURE.get_size()*MACE_SCALE),false)
	draw_set_transform(Vector2.ZERO)

## Cristal du Mage de givre : l'image (dessinée à −16° vers la droite) est retournée avec la pose, puis orientée dans l'axe du trajet rectiligne.
func _draw_frost_crystal(point: Vector2, direction: Vector2, facing: float) -> void:
	draw_set_transform(point,frost_rotation(direction,facing)*facing,Vector2(facing,1.0))
	draw_texture_rect(FROST_TEXTURE,Rect2(-FROST_PIVOT_PX*FROST_SCALE,FROST_TEXTURE.get_size()*FROST_SCALE),false)
	draw_set_transform(Vector2.ZERO)

## Rotation de l'image du cristal avant retournement : l'axe du trajet, ramené du côté droit, moins l'angle du dessin.
static func frost_rotation(direction: Vector2, facing: float) -> float:
	return atan2(direction.y,direction.x*facing)-deg_to_rad(FROST_ART_ANGLE)

func _draw_double_axe(point: Vector2, shot: Dictionary, age: float) -> void:
	var facing: float = shot_facing(shot)
	var axe: Dictionary = DOUBLE_THROWER_AXES[int(shot.get("arm",0))]
	var start_angle: float = deg_to_rad(float(DOUBLE_THROWER_POSES[double_variant(shot)].angle))
	draw_set_transform(point,(start_angle+age/PROJECTILE_FLIGHT*TAU)*facing,Vector2(facing,1.0))
	draw_texture_rect(axe.texture,Rect2(-axe.pivot*DOUBLE_THROWER_SCALE,axe.texture.get_size()*DOUBLE_THROWER_SCALE),false)
	draw_set_transform(Vector2.ZERO)

## Bras actif du Lanceur double troll pour un tir : alternance par défenseur suivie côté rendu (voir `_track_double_arms`).
func with_arm(shot: Dictionary) -> Dictionary:
	if int(shot.get("type",-1)) == PALADIN_TYPE:
		var aimed: Dictionary = shot.duplicate()
		aimed.aim = arrival_point(shot)
		return aimed
	if int(shot.get("type",-1)) != DOUBLE_THROWER_TYPE: return shot
	var key: String = "%d:%.5f" % [int(shot.get("slot",-1)),float(shot.get("time",0.0))]
	if not _shot_arms.has(key): _track_double_arms() # tir pas encore vu par `_process` (première image d'une capture)
	var copy: Dictionary = shot.duplicate()
	copy.arm = int(_shot_arms.get(key,0))
	return copy

func _track_double_arms() -> void:
	if model == null:
		_arm_counts.clear();_shot_arms.clear();_arm_last_id = 0
		return
	if model.next_instance_id < _arm_last_id: _arm_counts.clear();_shot_arms.clear()
	_arm_last_id = model.next_instance_id
	if model.shots.is_empty():
		_shot_arms.clear()
		return
	for shot in model.shots:
		if int(shot.get("type",-1)) != DOUBLE_THROWER_TYPE: continue
		var key: String = "%d:%.5f" % [int(shot.get("slot",-1)),float(shot.get("time",0.0))]
		if _shot_arms.has(key): continue
		var slot: int = int(shot.get("slot",-1))
		var id: int = int(model.defenders[slot].get("instance_id",-1)) if slot >= 0 and slot < model.defenders.size() and not model.defenders[slot].is_empty() else -1
		var count: int = int(_arm_counts.get(id,0))
		_shot_arms[key] = count%2
		_arm_counts[id] = count+1

func _draw_spinning_axe(point: Vector2, age: float) -> void:
	var rotation: float = age/PROJECTILE_FLIGHT*TAU
	var shaft := Vector2(cos(rotation),sin(rotation))
	var edge: Vector2 = shaft.orthogonal()
	draw_line(point-shaft*6,point+shaft*5,Color("1a2524"),4.0,true)
	draw_line(point-shaft*6,point+shaft*5,Color("d0ac75"),2.5,true)
	var blade := PackedVector2Array([point+shaft*4,point+shaft*7+edge*6,point-shaft*2+edge*7,point-shaft*3+edge*3])
	draw_colored_polygon(blade,Color("c9e5da"))
	blade.append(blade[0])
	draw_polyline(blade,Color("1a2524"),1.4,true)

func _draw_hit_marker(point: Vector2, alpha: float, primary: bool, type: int, age: float) -> void:
	type = Model.family(type)
	var color: Color = [Color("f0d796"),Color("e1e9dc"),Color("90dceb"),Color("a8ddbd"),Color("f2b269"),Color("d1a3ed")][type]
	color.a = alpha
	var spread: float = (5.0 if primary else 3.0)+minf(maxf(age,0.0)/IMPACT_DURATION,1.0)*4.0
	if type == 5:
		var diamond := PackedVector2Array([point+Vector2(0,-spread),point+Vector2(spread*0.65,0),point+Vector2(0,spread),point+Vector2(-spread*0.65,0),point+Vector2(0,-spread)])
		draw_polyline(diamond,color,1.8,true)
	else:
		draw_circle(point,spread,color,false,1.7 if primary else 1.2,true)
		if primary:
			for index in range(4):
				var direction := Vector2.RIGHT.rotated(index*PI/2+PI/4)
				draw_line(point+direction*(spread+2),point+direction*(spread+5),color,1.5,true)
	if age < 0.08: draw_circle(point,2.5 if primary else 1.5,Color(color,alpha*0.8),true,-1,true)

static func launch_delay(shot: Dictionary) -> float:
	return float(LAUNCH_DELAYS.get(int(shot.get("type",-1)),0.0))

## Profondeur d'un tir (v0.287) : le projectile passe du tireur à la cible ; l'impact suit sa cible, même si elle a avancé depuis le tir.
const SHOT_MUZZLE_REACH := 30.0 # px : près de son point de départ, le projectile reste devant son tireur
const CONTACT_TYPES: Array[int] = [SWORD_TYPE,PIKEMAN_TYPE,SPEARMAN_TYPE,LIGHTNING_TYPE] # coups et éclairs qui relient le tireur à la cible

## Appui de l'ennemi touché au point donné : le plus proche de ceux que ce tir a blessés, sinon le point lui-même.
func hit_depth(point: Vector2, time: float, enemy_id: int = -1) -> float:
	if _feet.has(enemy_id): return maxf(point.y,_feet[enemy_id].y)
	var best: float = point.y
	var gap: float = 60.0
	for index in range(model.damage_events.size()-1,-1,-1):
		var event: Dictionary = model.damage_events[index]
		if float(event.time) < time-0.0005: break
		if absf(float(event.time)-time) > 0.0005 or not _feet.has(int(event.enemy_id)): continue
		var foot: Vector2 = _feet[int(event.enemy_id)]
		if foot.distance_to(point) < gap:
			gap = foot.distance_to(point)
			best = maxf(point.y,foot.y)
	return best

func shot_depth(shot: Dictionary) -> float:
	return hit_depth(project(shot.to),float(shot.get("time",0.0)),int(shot.get("target_id",-1)))

## Profondeur d'un trait qui relie le tireur à la cible : le plus proche des deux.
func link_depth(shot: Dictionary) -> float:
	return maxf(project(shot.from).y,shot_depth(shot))

func flight_depth(shot: Dictionary, age: float) -> float:
	var from: float = project(shot.from).y
	if int(shot.get("type",-1)) in CONTACT_TYPES: return link_depth(shot)
	var depth: float = lerpf(from,shot_depth(shot),clampf(age/projectile_flight(int(shot.type)),0.0,1.0))
	return maxf(from,depth) if projectile_position(shot,age).distance_to(shot_origin(shot)) < SHOT_MUZZLE_REACH else depth

func _stage_impact(shot: Dictionary, age: float) -> void:
	if int(shot.get("type",-1)) == WARLORD_TYPE:
		_stage_warlord_strike(shot,age)
		return
	if int(shot.get("type",-1)) in SIGNAL_TYPES: return # ni flèche héritée de la famille, ni impact : le losange suffit
	var delay: float = launch_delay(shot)
	if delay <= 0.0:
		_stage_impact_body(shot,age,true)
		return
	if age < delay: return
	var flight: float = flight_time(shot)
	if age < delay+flight:
		var flight_color: Color = _impact_color(Model.family(shot.type))
		if Model.family(shot.type) == 5 and int(shot.type) not in [EMBER_TYPE,WISP_TYPE]: _at(link_depth(shot),STAGE_ABOVE,"bolt",_draw_cast_bolt.bind(shot,age,flight_color,1.0)) # pas d'éclair de famille avec le feu follet
		_at(flight_depth(shot,age-delay),STAGE_ABOVE,"projectile",_draw_projectile.bind(shot,age-delay,flight_color))
		return
	_stage_impact_body(shot,age-delay-flight,false)

## Éclair du chaman : tracé brisé de la main (ou du crâne du bâton) jusqu'à la cible.
func _draw_cast_bolt(shot: Dictionary, age: float, color: Color, alpha: float) -> void:
	var origin: Vector2 = shot_origin(shot,age)
	var target: Vector2 = project(shot.to)+Vector2(0,-12)
	var direction: Vector2 = target-origin
	var side: Vector2 = direction.normalized().orthogonal()
	var bolt := PackedVector2Array([origin,origin+direction*0.3+side*4,origin+direction*0.55-side*4,origin+direction*0.78+side*3,target])
	draw_polyline(bolt,Color(color,alpha*0.65),1.5,true)

## Instant de pose d'une malédiction, déduit de ses tics (aucun état de simulation ajouté).
static func curse_applied_at(curse: Dictionary) -> float:
	return float(curse.next_at)-(3.0-float(curse.ticks_left))

## Types qui infligent une brûlure (Pyromancien humain, Brûleur de cendres) : leurs dégâts sur la durée se dessinent en flammes, pas en anneau de malédiction.
const FIRE_CURSE_TYPES: Array[int] = [15,21]
const BURN_TICK_FLARE := 0.45

func curse_source_type(curse: Dictionary) -> int:
	for defender in model.defenders:
		if not defender.is_empty() and int(defender.get("instance_id",-1)) == int(curse.source_id): return int(defender.type)
	return -1

## Brûlure en cours sur un ennemi : petites langues de flamme qui vacillent (dessinées dans le repère de l'ennemi, centré sur ses pieds).
func _draw_burning(phase: float) -> void:
	for index in range(3):
		var wobble: float = sin(phase*9.0+float(index)*2.1)
		var x: float = (float(index)-1.0)*5.5
		var base: float = -9.0-float(index%2)*3.0
		var height: float = 9.0+3.0*wobble
		var outer := PackedVector2Array([Vector2(x-3.2,base),Vector2(x-1.0+wobble*0.8,base-height*0.55),Vector2(x+wobble,base-height),Vector2(x+1.6,base-height*0.5),Vector2(x+3.2,base)])
		draw_colored_polygon(outer,Color(0.98,0.45,0.12,0.92))
		var inner := PackedVector2Array([Vector2(x-1.6,base),Vector2(x+wobble*0.6,base-height*0.62),Vector2(x+1.6,base)])
		draw_colored_polygon(inner,Color(1.0,0.86,0.32,0.95))

## Éclat orange et nombre qui monte à chaque tic de brûlure (le tic réel du modèle ; amount = PV retirés).
func _draw_burn_tick(center: Vector2, enemy: Dictionary, amount: float, age: float) -> void:
	if age < 0.0 or age >= BURN_TICK_FLARE or amount <= 0.0: return
	var t: float = age/BURN_TICK_FLARE
	var scale: float = _enemy_scale(enemy)
	var body: Vector2 = center+Vector2(0,-14.0*scale)
	draw_circle(body,(7.0+9.0*t)*scale,Color(1.0,0.55,0.15,0.55*(1.0-t)),true,-1,true)
	draw_arc(body,(10.0+8.0*t)*scale,0.0,TAU,20,Color(1.0,0.8,0.35,0.85*(1.0-t)),2.0,true)
	var font: Font = ThemeDB.fallback_font
	var text_point: Vector2 = center+Vector2(0,-39.0*scale-10.0-14.0*t)
	var label: String = "-%d" % int(roundf(amount))
	draw_string_outline(font,text_point+Vector2(-10,0),label,HORIZONTAL_ALIGNMENT_CENTER,20,13,4,Color(0.2,0.05,0.0,1.0-t))
	draw_string(font,text_point+Vector2(-10,0),label,HORIZONTAL_ALIGNMENT_CENTER,20,13,Color(1.0,0.78,0.38,1.0-t))

## L'anneau de malédiction d'un chaman orc apparaît avec l'arrivée de l'éclair, pas au départ du tir (rendu seul : la malédiction existe dès le tir).
func curse_ring_visible(curse: Dictionary) -> bool:
	var source_type := -1
	for defender in model.defenders:
		if not defender.is_empty() and int(defender.get("instance_id",-1)) == int(curse.source_id):
			source_type = int(defender.type);break
	var delay: float = float(LAUNCH_DELAYS.get(source_type,0.0))
	if delay <= 0.0: return true
	return model.elapsed-curse_applied_at(curse) >= delay+flight_for(source_type,curse_applied_at(curse))

static func _impact_color(type: int) -> Color:
	return [Color("f0d796"),Color("e1e9dc"),Color("90dceb"),Color("a8ddbd"),Color("f2b269"),Color("d1a3ed")][type]

func _stage_impact_body(shot: Dictionary, age: float, flight: bool) -> void:
	var alpha: float = impact_opacity(age)
	if alpha <= 0.0 or not shot.has("type"): return
	var type: int = Model.family(shot.type)
	var color: Color = [Color("f0d796"),Color("e1e9dc"),Color("90dceb"),Color("a8ddbd"),Color("f2b269"),Color("d1a3ed")][type]
	color.a = alpha
	var depth: float = shot_depth(shot)
	if int(shot.type) == PALADIN_TYPE:
		_at(depth,STAGE_ABOVE,"impact",_draw_light_impact.bind(shot_target(shot),age,alpha))
		return
	var height := Vector2(0,-12)
	var origin: Vector2 = shot_origin(shot)
	var target: Vector2 = project(shot.to)+height
	# L'impact est visible dès le tir : le déplacement bref ne retarde aucun dégât.
	_at(depth,STAGE_ABOVE,"impact",_draw_hit_marker.bind(target,alpha,true,type,age))
	if type == 5 and flight and int(shot.type) not in [EMBER_TYPE,WISP_TYPE]:
		_at(link_depth(shot),STAGE_ABOVE,"bolt",_draw_cast_bolt.bind(shot,age,color,alpha))
	elif type in [0,1,2]:
		_at(link_depth(shot),STAGE_ABOVE,"trail",draw_line.bind(origin,target,Color(color,alpha*0.22),1.0 if type != 1 else 1.5,true))
	elif flight:
		var trail := PackedVector2Array()
		for index in range(9): trail.append(projectile_position(shot,PROJECTILE_FLIGHT*index/8.0))
		_at(link_depth(shot),STAGE_ABOVE,"trail",draw_polyline.bind(trail,Color(color,alpha*0.18),1.0,true))
	if flight: _at(flight_depth(shot,age),STAGE_ABOVE,"projectile",_draw_projectile.bind(shot,age,color))
	if type in [2,4] and int(shot.type) != LIGHTNING_TYPE: _mark(project(shot.to).y,_draw_area_ring.bind(shot,age,color,alpha))
	var segments := secondary_segments(shot)
	var bounce_duration := CHAIN_AXE_BOUNCE if int(shot.type) == CHAIN_AXE_TYPE else (IMPACT_DURATION-PROJECTILE_FLIGHT)/maxi(1,segments.size())
	var before: float = depth
	for index in range(segments.size()):
		var segment := segments[index]
		var secondary: Vector2 = segment[1]+height
		var after: float = hit_depth(segment[1],float(shot.get("time",0.0)))
		if type == 3:
			var start: Vector2 = segment[0]+height
			var progress := (age if int(shot.type) == CHAIN_AXE_TYPE else age-PROJECTILE_FLIGHT)/bounce_duration-index
			_at(maxf(before,after),STAGE_ABOVE,"trail",draw_line.bind(start,secondary,Color(color,alpha*0.65),1.8,true))
			if progress >= 0.0 and progress < 1.0:
				var axe: Vector2 = start.lerp(secondary,progress)-Vector2(0.0,sin(PI*progress)*(3.0 if int(shot.type) == CHAIN_AXE_TYPE else 4.0))
				_at(lerpf(before,after,progress),STAGE_ABOVE,"projectile",_draw_chain_axe.bind(axe,shot,PROJECTILE_FLIGHT+age) if int(shot.type) == CHAIN_AXE_TYPE else _draw_spinning_axe.bind(axe,age))
			before = after
		if int(shot.type) != CHAIN_AXE_TYPE or age >= float(index+1)*bounce_duration: _at(after,STAGE_ABOVE,"impact",_draw_hit_marker.bind(secondary,alpha,false,type,age))

## Cercle d'un effet de zone, à plat sur le sol. Rayon exact, remplissage discret ; seules les victimes réelles sont marquées.
func _draw_area_ring(shot: Dictionary, age: float, color: Color, alpha: float) -> void:
	var radius: float = shot.get("radius",1.0)
	var ring := range_outline(shot.to,radius)
	draw_colored_polygon(ring,Color(color,alpha*0.045))
	draw_polyline(ring,Color(color,alpha*0.6),1.5,true)
	var inner := range_outline(shot.to,radius*(0.25+0.75*minf(age/0.18,1.0)))
	draw_polyline(inner,Color(color,alpha*0.4),1,true)

static func enemy_art_id(enemy: Dictionary, defending_faction: int = -1) -> String:
	if defending_faction in [0,1]: return Model.Enemies.for_profile(int(enemy.get("type",1)),defending_faction).id
	if EnemyArt.TEXTURES.has(enemy.get("identity_id","")): return enemy.identity_id
	return Model.Enemies.for_profile(int(enemy.get("type",1)),0).id

static func enemy_bounds(enemy: Dictionary, defending_faction: int = -1, route_points: Array[Vector2] = Model.PATH_POINTS, route_length: float = Model.PATH_LENGTH) -> Rect2:
	var center: Vector2 = project(Model.position_at(enemy.distance,route_points,route_length))
	var scale: float = _enemy_scale(enemy)
	var width: float = maxf(28.0,32.0*scale)
	var bounds := Rect2(center+Vector2(-width/2.0,-39.0*scale),Vector2(width,47.0*scale))
	if EnemyArt.TEXTURES.has(enemy_art_id(enemy,defending_faction)):
		var image: Rect2 = EnemyArt.destination(enemy_art_id(enemy,defending_faction))
		var mirrored: bool = true
		if SheetAnimations.has_animation(enemy_art_id(enemy,defending_faction),"walk"):
			var sheet: Dictionary = SheetAnimations.spec_for(enemy_art_id(enemy,defending_faction))
			image = SheetAnimations.body_destination(sheet,sheet.animations.walk)
			mirrored = not SheetAnimations.is_four_view(sheet) # Quatre vues réelles : aucune image retournée.
			if enemy_art_id(enemy,defending_faction) in ROUTE_TILTED_WALKERS: image = route_tilted_bounds(image,EnemyWalkArt.path_motion(enemy.distance,route_points,AXIS).direction)
		if mirrored and enemy_facing(enemy,route_points,route_length) < 0.0: image.position.x = -image.end.x
		bounds = bounds.merge(Rect2(center+image.position*scale,image.size*scale).grow(1.0))
	return bounds.grow(8.0) # Marge fixe couvrant les poses, sans survol qui tremble avec le corps.

static func route_facing(direction: Vector2) -> float:
	return -1.0 if direction.x < 0.0 else 1.0

static func enemy_facing(enemy: Dictionary, route_points: Array[Vector2] = Model.PATH_POINTS, route_length: float = Model.PATH_LENGTH) -> float:
	var distance: float = clampf(enemy.distance,0.0,route_length)
	return route_facing(EnemyWalkArt.path_motion(distance,route_points,AXIS).direction)


func enemy_at(point: Vector2) -> int:
	if model == null: return -1
	var found: int = -1
	var front_y: float = -INF
	for enemy in model.enemies:
		if enemy.hp <= 0.0 or not enemy_bounds(enemy,model.faction,model.enemy_route_points(enemy),model.enemy_route_length(enemy)).has_point(point): continue
		var y: float = project(model.enemy_position(enemy)).y
		if y >= front_y: # Même priorité visuelle que le dessin, dernier acteur en cas d'égalité.
			front_y = y
			found = enemy.id
	return found

static func covered_route(center: Vector2, radius: float, route_points: Array[Vector2] = Model.PATH_POINTS, route_length: float = Model.PATH_LENGTH) -> Array[PackedVector2Array]:
	var sections: Array[PackedVector2Array] = []
	for window in Model.coverage_windows(center, radius, route_points):
		var points := PackedVector2Array([project(Model.position_at(window.first,route_points,route_length))])
		var distance: float = 0.0
		for index in range(1, route_points.size()):
			distance += route_points[index-1].distance_to(route_points[index])
			if distance > window.first + Model.EPS and distance < window.last - Model.EPS:
				points.append(project(route_points[index]))
		points.append(project(Model.position_at(window.last,route_points,route_length)))
		sections.append(points)
	return sections


func synergy_links(candidate: Dictionary = {}) -> Array[Dictionary]:
	var links: Array[Dictionary] = []
	if model == null or selected < 0 or selected >= model.defenders.size(): return links
	var unit: Dictionary = model.defenders[selected] if candidate.is_empty() else candidate
	if unit.is_empty() or int(unit.get("type",-1)) not in model.available_types(): return links
	for rule in Model.Campaign.PROXIMITY + Model.Campaign.SPECIALISATIONS:
		for partner in model.synergy_partners(selected,rule,-1,candidate):
			links.append({"code":rule.code,"partner":partner,"specialised":rule.has("branches")})
	return links

const SYNERGY_INK := Color("122021")
func _draw_synergy_links(candidate: Dictionary = {}) -> void:
	var planned: bool = not candidate.is_empty()
	for link in synergy_links(candidate):
		var offset := Vector2(0,4 if link.specialised else 0)
		var start: Vector2 = project(_map_slots()[selected]) + offset
		var finish: Vector2 = project(_map_slots()[link.partner]) + offset
		var color := Color("8bd5e6") if planned else Color("8cbde0") if link.specialised else Color("e1bb70")
		_draw_synergy_link(start,finish,color,planned)

## Cases où recruter un partenaire de proximité (v0.290, maquette 62a48555 de Codex, intégration demandée par le porteur le 1er décembre 2026 : « Oui, intègre-le ») : familles que le
## défenseur sélectionné attend encore et cases libres à cinq cases au plus, selon la mesure du modèle. Vide hors des achats, pendant un aperçu, ou s'il ne manque rien. Le prix et les limites
## de recrutement restent indiqués au moment du choix d'une recrue.
static func missing_proximity(model, slot: int) -> Dictionary:
	if model == null or not model.synergies_enabled or not model.can_build() or slot < 0 or slot >= model.defenders.size(): return {}
	var unit: Dictionary = model.defenders[slot]
	if unit.is_empty(): return {}
	var families: Array[int] = []
	for rule in Model.Campaign.PROXIMITY:
		var side: int = rule.types.find(Model.family(unit.type))
		if side >= 0 and model.synergy_partners(slot,rule).is_empty(): families.append(int(rule.types[1-side]))
	var places: Array[int] = []
	for other in range(model.slots.size()):
		if model.defenders[other].is_empty() and model.slots[slot].distance_squared_to(model.slots[other]) <= 25.0: places.append(other)
	return {} if families.is_empty() or places.is_empty() else {"families":families,"slots":places}

func open_synergy_slots() -> Array:
	if not preview_synergy_unit.is_empty() or not purchase_preview.is_empty() or not upgrade_preview.is_empty(): return []
	return missing_proximity(model,selected).get("slots",[])

## Maillon cyan à plat sur la case : deux anneaux de 4 px de rayon, décalés.
const OPEN_SLOT_COLOR := Color("8bd5e6")
## Liseré du losange (v0.293, dessin 3d0ff098 de Codex, accepté par le porteur le 1er décembre 2026) : il reste visible quand un défenseur cache le maillon.
## Maillon décalé (v0.296, maquette de Codex acceptée par le porteur le 2 décembre 2026) : `spot` est le centre du maillon, celui de la case s'il n'est pas déplacé.
func _draw_open_synergy_slot(center: Vector2, diamond: PackedVector2Array, spot: Vector2) -> void:
	var rim: PackedVector2Array = diamond.duplicate();rim.append(diamond[0])
	draw_polyline(rim,SYNERGY_INK,4.0,true)
	draw_polyline(rim,OPEN_SLOT_COLOR,2.0,true)
	if spot == center:
		for offset in [Vector2(-3.5,1.0),Vector2(3.5,-1.0)]:
			draw_circle(center+offset,4.0,SYNERGY_INK,true,-1,true)
			draw_circle(center+offset,4.0,OPEN_SLOT_COLOR,false,1.2,true)
		return
	var line: Array = link_line(center,spot)
	draw_line(line[0],line[1],SYNERGY_INK,3.8,true)
	draw_line(line[0],line[1],OPEN_SLOT_COLOR,1.4,true)
	var ellipse := PackedVector2Array()
	for step in range(24): ellipse.append(spot+Vector2(cos(TAU*step/24.0)*LINK_SPOT.x*0.5,sin(TAU*step/24.0)*LINK_SPOT.y*0.5))
	draw_colored_polygon(ellipse,SYNERGY_INK)
	for offset in [Vector2(-2.8,0.8),Vector2(2.8,-0.8)]: draw_circle(spot+offset,3.15,OPEN_SLOT_COLOR,false,1.2,true)

## Places essayées pour un maillon décalé, par rapport au centre de la case, dans l'ordre de la maquette ; réserve de 18 × 12 px entièrement sur le plateau.
const LINK_SHIFTS: Array[Vector2] = [Vector2(-24,-15),Vector2(24,-15),Vector2(-32,0),Vector2(32,0),Vector2(-24,17),Vector2(24,17),Vector2(0,-24),Vector2(0,24),
	Vector2(-37,-12),Vector2(37,-12),Vector2(-37,12),Vector2(37,12),Vector2(-30,-25),Vector2(30,-25),Vector2(-46,0),Vector2(46,0),Vector2(-30,25),Vector2(30,25),Vector2(0,-37),Vector2(0,37)]
const LINK_SPOT := Vector2(18,12)
const LINK_SIDE_SAMPLES := 30 # un point par pixel environ sur chaque côté du losange
const LINK_VISIBLE_RUN := 12 # points visibles consécutifs qui suffisent à lire le liseré
const LINK_NEAR := 2.0 # longueur du trait vérifiée libre au bord du maillon (relevé : 250 places sur 252 cas, comme la maquette)
## Place de repli (v0.312, maquette ebd7c40f de Codex) : essayée seulement pour un maillon resté au centre faute de place après les vingt essais.
## Mêmes contrôles, contre tous les autres maillons, trait orienté vers le maillon et dégagé sur ses 6 px près du maillon (deux cas sur 13 248, en mission 192).
const LINK_FALLBACK := Vector2(-52,0)
const LINK_FALLBACK_NEAR := 6.0

## Trait d'un maillon décalé : du bord du losange au bord de l'ellipse du maillon.
static func link_line(center: Vector2, spot: Vector2) -> Array:
	var direction: Vector2 = (spot-center).normalized()
	var radius: float = 1.0/sqrt(pow(direction.x/(LINK_SPOT.x*0.5),2)+pow(direction.y/(LINK_SPOT.y*0.5),2))
	return [center+diamond_edge(spot-center),spot-direction*radius]

## Point caché par un défenseur au repos ou par le contour estimé de la forteresse.
static func link_hidden(point: Vector2, obstacles: Dictionary) -> bool:
	if obstacles.bodies.any(func(body: Rect2) -> bool: return body.has_point(point)): return true
	for shape in FORTRESS_OUTLINE:
		if Geometry2D.is_point_in_polygon(point-obstacles.castle,PackedVector2Array(shape)): return true
	return false

## Plus longue suite de points visibles sur un côté du losange.
static func longest_visible_run(from: Vector2, to: Vector2, obstacles: Dictionary) -> int:
	var run: int = 0;var best: int = 0
	for sample in range(LINK_SIDE_SAMPLES):
		if link_hidden(from.lerp(to,(sample+0.5)/LINK_SIDE_SAMPLES),obstacles): run = 0
		else: run += 1;best = maxi(best,run)
	return best

func _board_outline() -> PackedVector2Array:
	var board: Vector2i = model.map_definition.size if model != null else Model.Maps.valley().size
	var outline := PackedVector2Array()
	for corner in [Vector2.ZERO,Vector2(board.x,0),Vector2(board.x,board.y),Vector2(0,board.y)]: outline.append(project(corner))
	return outline

## Centre du maillon de chaque case compatible. Il quitte la case quand son centre est caché et qu'aucun côté du losange ne garde douze points visibles d'affilée :
## première place de `LINK_SHIFTS` dont la réserve tient sur le plateau sans toucher d'autre losange, de défenseur, de maillon déjà déplacé ni la forteresse,
## et dont le trait reste libre près du maillon. Sans place, il essaie la place de repli (v0.312), puis reste au centre. Les positions ne dépendent que des rectangles de repos : elles ne bougent pas avec les poses.
func open_link_spots(open_slots: Array) -> Dictionary:
	var spots: Dictionary = {}
	if open_slots.is_empty(): return spots
	var obstacles: Dictionary = marker_obstacles()
	var board: PackedVector2Array = _board_outline()
	var placed: Array[Rect2] = []
	for slot in open_slots:
		var center: Vector2 = project(_map_slots()[slot]);spots[slot] = center
		if not link_hidden(center,obstacles): continue
		var diamond: PackedVector2Array = slot_diamond(center)
		if range(4).any(func(side: int) -> bool: return longest_visible_run(diamond[side],diamond[(side+1)%4],obstacles) >= LINK_VISIBLE_RUN): continue
		for offset in LINK_SHIFTS:
			var spot: Vector2 = center+offset;var box := Rect2(spot-LINK_SPOT*0.5,LINK_SPOT)
			if not Array(box_polygon(box)).all(func(corner: Vector2) -> bool: return Geometry2D.is_point_in_polygon(corner,board)): continue
			if range(obstacles.diamonds.size()).any(func(other: int) -> bool: return other != slot and box_touches_shape(box,obstacles.diamonds[other])): continue
			if obstacles.bodies.any(func(body: Rect2) -> bool: return body.intersects(box)) or placed.any(func(other: Rect2) -> bool: return other.intersects(box)): continue
			if FORTRESS_OUTLINE.any(func(shape: Array) -> bool: return box_touches_shape(Rect2(box.position-obstacles.castle,box.size),PackedVector2Array(shape))): continue
			var line: Array = link_line(center,spot);var length: float = line[0].distance_to(line[1])
			if range(int(LINK_NEAR)+1).any(func(step: int) -> bool: return link_hidden(line[1].move_toward(line[0],minf(float(step),length)),obstacles)): continue
			spots[slot] = spot;placed.append(box)
			break
	_link_fallback(spots,open_slots,obstacles,board)
	return spots

## Second passage (v0.312) : un maillon caché resté au centre essaie la place de repli `LINK_FALLBACK`.
func _link_fallback(spots: Dictionary, open_slots: Array, obstacles: Dictionary, board: PackedVector2Array) -> void:
	for slot in open_slots:
		var center: Vector2 = project(_map_slots()[slot])
		if spots[slot] != center or not link_hidden(center,obstacles): continue
		var diamond: PackedVector2Array = slot_diamond(center)
		if range(4).any(func(side: int) -> bool: return longest_visible_run(diamond[side],diamond[(side+1)%4],obstacles) >= LINK_VISIBLE_RUN): continue
		var spot: Vector2 = center+LINK_FALLBACK;var box := Rect2(spot-LINK_SPOT*0.5,LINK_SPOT)
		if not Array(box_polygon(box)).all(func(corner: Vector2) -> bool: return Geometry2D.is_point_in_polygon(corner,board)): continue
		if range(obstacles.diamonds.size()).any(func(other: int) -> bool: return other != slot and box_touches_shape(box,obstacles.diamonds[other])): continue
		if obstacles.bodies.any(func(body: Rect2) -> bool: return body.intersects(box)): continue
		if FORTRESS_OUTLINE.any(func(shape: Array) -> bool: return box_touches_shape(Rect2(box.position-obstacles.castle,box.size),PackedVector2Array(shape))): continue
		if spots.keys().any(func(other: int) -> bool: return other != slot and Rect2(spots[other]-LINK_SPOT*0.5,LINK_SPOT).intersects(box)): continue
		var line: Array = link_line(center,spot)
		if (line[1]-line[0]).dot(spot-center) <= 0.0: continue
		if range(int(LINK_FALLBACK_NEAR)+1).any(func(step: int) -> bool: return link_hidden(line[1].move_toward(line[0],float(step)),obstacles)): continue
		spots[slot] = spot

## Lien de synergie (v0.280, dessin de Codex validé) : filet sombre sous un trait plein (actif) ou en tirets (prévu), losange au milieu, disque cerclé chez le partenaire.
func _draw_synergy_link(start: Vector2, finish: Vector2, color: Color, planned: bool) -> void:
	var length: float = start.distance_to(finish)
	var direction: Vector2 = (finish-start).normalized()
	var strokes: Array[Vector2] = [Vector2(0.0,length)]
	if planned:
		strokes.clear()
		for step in range(0,int(ceil(length)),14): strokes.append(Vector2(step,minf(step+8,length)))
	for stroke in strokes:
		draw_line(start+direction*stroke.x,start+direction*stroke.y,SYNERGY_INK,5,true)
		draw_line(start+direction*stroke.x,start+direction*stroke.y,color,2,true)
	var middle: Vector2 = (start+finish)*0.5
	var diamond := PackedVector2Array([middle+Vector2(0,-6),middle+Vector2(7,0),middle+Vector2(0,6),middle+Vector2(-7,0)])
	draw_colored_polygon(diamond,SYNERGY_INK if planned else color)
	diamond.append(diamond[0])
	draw_polyline(diamond,color if planned else SYNERGY_INK,1.5,true)
	draw_circle(finish,7,SYNERGY_INK,true,-1,true)
	draw_circle(finish,5.5,color,false,1.5,true)

func polygon(points: Array[Vector2], color: Color) -> void:
	var projected := PackedVector2Array()
	for point in points:
		projected.append(project(point))
	draw_colored_polygon(projected, color)

## Emplacement sélectionné (v0.280, dessin de Codex validé) : pointes dorées aux deux bouts du losange. Les étiquettes E1 à E6 sont retirées du plateau depuis la v0.286
## (décision du porteur du 1er décembre 2026) ; la fiche, l'aide clavier et les bilans gardent le numéro de l'emplacement.
const SLOT_INK := Color("132625")
const SLOT_ACCENT := Color("f4d28c")
static func slot_corners(center: Vector2) -> Array[PackedVector2Array]:
	var corners: Array[PackedVector2Array] = []
	for side in [-1,1]:
		var tip := center+Vector2(side*26,0)
		corners.append(PackedVector2Array([tip+Vector2(-side*9,-4.5),tip,tip+Vector2(-side*9,4.5)]))
	return corners

func _draw_slot_selection(center: Vector2) -> void:
	for corner in slot_corners(center):
		draw_polyline(corner,SLOT_INK,5.5,true)
		draw_polyline(corner,SLOT_ACCENT,2.75,true)

## Touches des emplacements (v0.293, dessin 1fe19d92 de Codex, accepté par le porteur le 1er décembre 2026) : deux secondes et demie après une touche 1 à 6, un cartouche en forme de touche
## relié à la pointe du losange, au-dessus des unités. Le plateau se lit sans eux le reste du temps.
const SLOT_NUMBER_SECONDS := 2.5
const SLOT_NUMBER_FADE := 0.4
const KEYCAP_SIZE := Vector2(18,16)
const KEYCAP_CUT := 2.0
const KEYCAP_FILLS: Array[Color] = [Color("22372f"),Color("423822")] # autre case, case sélectionnée
const KEYCAP_EDGES: Array[Color] = [Color("8eb1a6"),SLOT_ACCENT]
const KEYCAP_DIGITS: Array[Color] = [Color("e0e7db"),SLOT_ACCENT]
## Places essayées, dans l'ordre : sous la pointe basse, à droite, à gauche (v0.293), puis en bas à droite et en bas à gauche (v0.296, maquette de Codex acceptée
## par le porteur le 2 décembre 2026). Chacune avec la pointe du losange qu'elle rejoint et le bord du cartouche où arrive le trait.
const KEYCAP_PLACES: Array = [[Vector2(0,23),Vector2(0,13),Vector2(0,-8)],[Vector2(36,0),Vector2(26,0),Vector2(-9,0)],[Vector2(-36,0),Vector2(-26,0),Vector2(9,0)],
	[Vector2(26,22),Vector2(13,6.5),Vector2(-4,-8)],[Vector2(-26,22),Vector2(-13,6.5),Vector2(4,-8)]]
const KEYCAP_USUAL := 3 # les trois premières places : repli quand aucune place n'est entièrement libre
const KEYCAP_DIAGONALS: Array[int] = [3,4]
## Places de l'affinage (v0.296, accepté par le porteur le 4 décembre 2026), après les cinq précédentes : le trait suit l'axe du centre de la case à celui du cartouche.
const KEYCAP_SPARES: Array[Vector2] = [Vector2(35,18),Vector2(-35,18),Vector2(45,12),Vector2(-45,12),Vector2(43,-9),Vector2(-43,-9)]
## Zone de carte des cartouches, avec leur marge de 1 px ; zone de protection de la forteresse, autour de son centre.
const KEYCAP_ZONE := Rect2(302,60,978,540)
const KEYCAP_FORTRESS := Rect2(-40,-65,85,87)
var slot_numbers_remaining: float = 0.0

func show_slot_numbers() -> void:
	slot_numbers_remaining = SLOT_NUMBER_SECONDS
	queue_redraw()

## Encombrement d'un défenseur au repos, des deux côtés, pour que le cartouche ne bouge pas avec les poses.
static func defender_footprint(point: Vector2, type: int) -> Rect2:
	var area: Rect2 = defender_art(type).destination(type)
	var reach: float = maxf(absf(area.position.x),absf(area.end.x))
	return Rect2(point+Vector2(-reach,area.position.y),Vector2(reach*2.0,area.size.y))

## Une place, par rapport au centre de la case : [centre du cartouche, départ du trait sur le losange, arrivée du trait sur le cartouche].
static func keycap_place(place: int) -> Array:
	if place < KEYCAP_PLACES.size():
		var usual: Array = KEYCAP_PLACES[place]
		return [usual[0],usual[1],usual[0]+usual[2]]
	var center: Vector2 = KEYCAP_SPARES[place-KEYCAP_PLACES.size()]
	var reach: float = minf(9.0/absf(center.x) if center.x != 0.0 else INF,8.0/absf(center.y) if center.y != 0.0 else INF) # bord du cartouche (demi-axes 9 et 8)
	return [center,diamond_edge(center),center*(1.0-reach)]

## Point du bord d'un losange de case (demi-axes 26 et 13) dans la direction donnée.
static func diamond_edge(direction: Vector2) -> Vector2:
	return direction/(absf(direction.x)/26.0+absf(direction.y)/13.0)

static func keycap_area(point: Vector2, place: int) -> Rect2:
	return Rect2(point+keycap_place(place)[0]-KEYCAP_SIZE*0.5,KEYCAP_SIZE)

static func slot_diamond(center: Vector2) -> PackedVector2Array:
	return PackedVector2Array([center+Vector2(-26,0),center+Vector2(0,-13),center+Vector2(26,0),center+Vector2(0,13)])

static func box_polygon(box: Rect2) -> PackedVector2Array:
	return PackedVector2Array([box.position,Vector2(box.end.x,box.position.y),box.end,Vector2(box.position.x,box.end.y)])

static func box_touches_shape(box: Rect2, shape: PackedVector2Array) -> bool:
	return not Geometry2D.intersect_polygons(box_polygon(box),shape).is_empty()

static func segment_touches_box(from: Vector2, to: Vector2, box: Rect2) -> bool:
	if box.has_point(from) or box.has_point(to): return true
	var corners: PackedVector2Array = box_polygon(box)
	for side in range(4):
		if Geometry2D.segment_intersects_segment(from,to,corners[side],corners[(side+1)%4]) != null: return true
	return false

## Encombrements du plateau pour les repères : défenseurs au repos (deux orientations), losanges des cases, zone de protection de la forteresse.
func marker_obstacles() -> Dictionary:
	var bodies: Array[Rect2] = [];var diamonds: Array[PackedVector2Array] = []
	for slot in range(_map_slots().size()):
		var point: Vector2 = project(_map_slots()[slot])
		diamonds.append(slot_diamond(point))
		if model != null and not model.defenders[slot].is_empty(): bodies.append(defender_footprint(point,int(model.defenders[slot].type)))
	var castle: Vector2 = castle_center()
	return {"bodies":bodies,"diamonds":diamonds,"castle":castle,"fortress":Rect2(castle+KEYCAP_FORTRESS.position,KEYCAP_FORTRESS.size)}

## Contacts d'un cartouche (avec sa marge) : défenseur, autre losange, zone de la forteresse.
static func keycap_contacts(box: Rect2, slot: int, obstacles: Dictionary) -> Dictionary:
	var diamond: bool = false
	for other in range(obstacles.diamonds.size()):
		if other != slot and box_touches_shape(box,obstacles.diamonds[other]): diamond = true
	return {"body":obstacles.bodies.any(func(body: Rect2) -> bool: return body.intersects(box)),"diamond":diamond,"fortress":obstacles.fortress.intersects(box)}

## Place du cartouche de chaque case (v0.296, maquettes de Codex acceptées par le porteur les 2 et 4 décembre 2026).
## 1. Dans l'ordre des cases, la première des cinq places qui reste dans la zone de carte sans toucher ni défenseur, ni cartouche déjà posé, ni autre losange
##    (les places en diagonale évitent aussi la forteresse). À défaut, parmi les trois places usuelles libres de cartouche : sans défenseur, puis sans losange, puis dans l'ordre.
## 2. Affinage : un cartouche qui touche encore un défenseur, un autre losange ou la forteresse prend la première place dégagée parmi les cinq places et les six
##    places de repli, sans toucher les autres cartouches, et dont le trait ne traverse ni défenseur, ni forteresse, ni autre losange, ni autre cartouche ou trait.
##    Sans place dégagée, il garde la sienne. Relevé sur 200 missions, deux factions et quatre peuplements : mêmes contacts que la maquette (169 défenseurs, 0 losange, 36 forteresse).
## `refine` faux : règle de l'étape 1 seule (contrôles).
func keycap_places(refine: bool = true) -> Array[int]:
	var obstacles: Dictionary = marker_obstacles()
	var points: Array[Vector2] = []
	for slot in _map_slots(): points.append(project(slot))
	var result: Array[int] = [];var posed: Array[Rect2] = []
	for slot in range(points.size()):
		var chosen: int = -1;var fallback: int = -1;var fallback_score: int = 99
		for place in range(KEYCAP_PLACES.size()):
			var box: Rect2 = keycap_area(points[slot],place).grow(1.0)
			if not KEYCAP_ZONE.encloses(box) or posed.any(func(other: Rect2) -> bool: return other.intersects(box)): continue
			var contacts: Dictionary = keycap_contacts(box,slot,obstacles)
			if not contacts.body and not contacts.diamond and not (place in KEYCAP_DIAGONALS and contacts.fortress):
				chosen = place;break
			var score: int = (2 if contacts.body else 0)+(1 if contacts.diamond else 0)
			if place < KEYCAP_USUAL and score < fallback_score: fallback = place;fallback_score = score
		result.append(chosen if chosen >= 0 else fallback if fallback >= 0 else 0)
		posed.append(keycap_area(points[slot],result[slot]).grow(1.0))
	if not refine: return result
	for slot in range(points.size()):
		var contacts: Dictionary = keycap_contacts(keycap_area(points[slot],result[slot]).grow(1.0),slot,obstacles)
		if not contacts.body and not contacts.diamond and not contacts.fortress: continue
		for place in range(KEYCAP_PLACES.size()+KEYCAP_SPARES.size()):
			if place == result[slot]: continue
			var box: Rect2 = keycap_area(points[slot],place).grow(1.0)
			if not KEYCAP_ZONE.encloses(box): continue
			var touched: Dictionary = keycap_contacts(box,slot,obstacles)
			if touched.body or touched.diamond or touched.fortress: continue
			var crowded: bool = false
			for other in range(points.size()):
				if other != slot and keycap_area(points[other],result[other]).grow(1.0).intersects(box): crowded = true
			if crowded or not _keycap_line_clear(points,result,slot,place,obstacles): continue
			result[slot] = place
			break
	return result

## Trait d'une place : il ne traverse ni défenseur, ni forteresse, ni autre losange, ni autre cartouche, ni le trait d'un autre cartouche.
func _keycap_line_clear(points: Array[Vector2], places: Array[int], slot: int, place: int, obstacles: Dictionary) -> bool:
	var line: Array = keycap_place(place);var from: Vector2 = points[slot]+line[1];var to: Vector2 = points[slot]+line[2]
	if obstacles.bodies.any(func(body: Rect2) -> bool: return segment_touches_box(from,to,body)) or segment_touches_box(from,to,obstacles.fortress): return false
	for other in range(points.size()):
		if other == slot: continue
		if not Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([from,to]),obstacles.diamonds[other]).is_empty(): return false
		if segment_touches_box(from,to,keycap_area(points[other],places[other])): return false
		var other_line: Array = keycap_place(places[other])
		if Geometry2D.segment_intersects_segment(from,to,points[other]+other_line[1],points[other]+other_line[2]) != null: return false
	return true

static func keycap_outline(box: Rect2, cut: float) -> PackedVector2Array:
	var a: Vector2 = box.position;var b: Vector2 = box.end
	return PackedVector2Array([Vector2(a.x+cut,a.y),Vector2(b.x-cut,a.y),Vector2(b.x,a.y+cut),Vector2(b.x,b.y-cut),Vector2(b.x-cut,b.y),Vector2(a.x+cut,b.y),Vector2(a.x,b.y-cut),Vector2(a.x,a.y+cut)])

func _draw_slot_numbers() -> void:
	if slot_numbers_remaining <= 0.0: return
	var alpha: float = clampf(slot_numbers_remaining/SLOT_NUMBER_FADE,0.0,1.0)
	var places: Array[int] = keycap_places()
	for index in range(_map_slots().size()):
		var center: Vector2 = project(_map_slots()[index])
		var place: Array = keycap_place(places[index])
		var tone: int = int(selected == index)
		var box: Rect2 = keycap_area(center,places[index])
		draw_line(center+place[1],center+place[2],Color(SLOT_INK,alpha),3.5,true)
		draw_line(center+place[1],center+place[2],Color(KEYCAP_EDGES[tone],alpha),1.5,true)
		draw_colored_polygon(keycap_outline(box.grow(1.0),KEYCAP_CUT+1.0),Color(SLOT_INK,alpha))
		draw_colored_polygon(keycap_outline(box,KEYCAP_CUT),Color(KEYCAP_EDGES[tone],alpha))
		draw_colored_polygon(keycap_outline(box.grow(-1.5),KEYCAP_CUT-0.5),Color(KEYCAP_FILLS[tone],alpha))
		var width: float = font.get_string_size(str(index+1),HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
		draw_string(font,box.get_center()+Vector2(-width*0.5,4.5),str(index+1),HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color(KEYCAP_DIGITS[tone],alpha))

## Portée sur la route (v0.280, dessin de Codex validé) : filet sombre de 7 px et trait coloré de 3,5 px, découpés par l'anneau de portée là où la route le traverse.
const RANGE_ROAD_INK := Color("233734")
const RANGE_ROAD_ACCENTS: Array[Color] = [Color("efd197"),Color("9fdfed")] # portée actuelle, aperçu
var _range_road: Dictionary = {} # dernier calcul, refait quand la sélection, la portée ou la route couverte change
func _draw_covered_routes(center: Vector2, radius: float, preview: bool) -> void:
	var sections: Array[PackedVector2Array] = map_covered_routes(center,radius)
	if _range_road.is_empty() or _range_road.center != center or _range_road.radius != radius or _range_road.sections != sections:
		_range_road = covered_route_bands(sections,center,radius)
		_range_road.merge({"center":center,"radius":radius,"sections":sections})
	for band in [[_range_road.ink,RANGE_ROAD_INK],[_range_road.accent,RANGE_ROAD_ACCENTS[int(preview)]]]:
		for patch in band[0]:
			draw_colored_polygon(patch,band[1])
			draw_polyline(patch,band[1],1.0,true)

## Bandes de route couverte, déjà découpées et fermées : {ink, accent}. Une section réduite à un point (route tangente à l'anneau) ne dessine rien.
static func covered_route_bands(sections: Array[PackedVector2Array], center: Vector2, radius: float) -> Dictionary:
	var result: Dictionary = {"ink":[],"accent":[]}
	var ellipse: PackedVector2Array = range_outline(center,radius)
	ellipse.remove_at(ellipse.size()-1) # le point qui ferme l'anneau gêne les opérations sur les polygones
	var insets: Array[PackedVector2Array] = Geometry2D.offset_polygon(ellipse,-1.75,Geometry2D.JOIN_MITER)
	for section in sections:
		if section.size() < 2 or (section.size() == 2 and section[0].distance_squared_to(section[1]) < 0.0001): continue
		var outline: PackedVector2Array = section.duplicate()
		var fill: PackedVector2Array = section.duplicate()
		for end in [0,section.size()-1]:
			var toward_end: Vector2 = (section[end]-section[1 if end == 0 else end-1]).normalized()
			var flat: Vector2 = (section[end]-project(center))/AXIS
			if absf((Vector2(flat.y+flat.x,flat.y-flat.x)*0.5).length()-radius) <= 0.01: # bout sur l'anneau : prolongé, puis arrêté par la découpe
				outline[end] += toward_end*(2.0*radius*AXIS.length()+7.0)
				fill[end] += toward_end*(2.0*radius*AXIS.length()+7.0)
			else: outline[end] += toward_end*1.75 # entrée ou sortie de carte à l'intérieur de l'anneau
		result.ink.append_array(_clipped_band(outline,3.5,ellipse))
		for inset in insets: result.accent.append_array(_clipped_band(fill,1.75,inset))
	return result

static func _clipped_band(points: PackedVector2Array, half_width: float, fence: PackedVector2Array) -> Array[PackedVector2Array]:
	var patches: Array[PackedVector2Array] = []
	var strokes: Array[PackedVector2Array] = Geometry2D.offset_polyline(points,half_width,Geometry2D.JOIN_MITER,Geometry2D.END_BUTT)
	if points.size() > 2 and strokes.any(func(stroke: PackedVector2Array) -> bool: return Geometry2D.is_polygon_clockwise(stroke)):
		# Route qui se recoupe : la bande entoure un trou, qui serait peint plein. Deux moitiés, coupées au milieu d'un segment, n'en entourent pas.
		var cut: int = points.size()/2
		var middle: Vector2 = (points[cut-1]+points[cut])*0.5
		var first: PackedVector2Array = points.slice(0,cut);first.append(middle)
		var second := PackedVector2Array([middle]);second.append_array(points.slice(cut))
		patches.append_array(_clipped_band(first,half_width,fence));patches.append_array(_clipped_band(second,half_width,fence))
		return patches
	for stroke in strokes:
		for patch in Geometry2D.intersect_polygons(stroke,fence):
			if patch.size() < 3 or Geometry2D.triangulate_polygon(patch).is_empty(): continue
			patch.append(patch[0])
			patches.append(patch)
	return patches

func _map_slots() -> Array[Vector2]:
	return model.slots if model != null else Model.SLOTS

func _map_path() -> Array[Vector2]:
	return model.path_points if model != null else Model.PATH_POINTS

## Tronçons inondés projetés à l'écran, un tracé par tronçon.
static func flooded_polylines(definition: Dictionary) -> Array[PackedVector2Array]:
	var result: Array[PackedVector2Array] = []
	for stretch in definition.get("flooded",[]):
		var points: Array[Vector2] = []
		var length: float = definition.path_length
		if definition.has("routes"):
			for route in definition.routes:
				if route.id == stretch.route: points.assign(route.path_points);length = route.path_length
		else: points.assign(definition.path_points)
		if points.is_empty(): continue
		var line := PackedVector2Array()
		var steps: int = maxi(2,ceili((float(stretch.to)-float(stretch.from))*4.0))
		for step in range(steps+1): line.append(project(Model.position_at(lerpf(float(stretch.from),float(stretch.to),float(step)/steps),points,length)))
		result.append(line)
	return result

static func routes_for(definition: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if definition.has("routes"): result.assign(definition.routes)
	else: result.append({"id":"main","path_points":definition.path_points,"path_length":definition.path_length})
	return result

func map_covered_routes(center: Vector2, radius: float) -> Array[PackedVector2Array]:
	var sections: Array[PackedVector2Array] = []
	for route in routes_for(model.map_definition):
		var points: Array[Vector2] = [];points.assign(route.path_points)
		sections.append_array(covered_route(center,radius,points,route.path_length))
	return sections

func entry_coverage_percentages(center: Vector2, radius: float) -> Array[int]:
	var percentages: Array[int] = []
	for route in model.routes:
		var points: Array[Vector2] = []
		points.assign(route.path_points)
		var length := 0.0
		for window in Model.coverage_windows(center,radius,points):
			length += window.last-window.first
		percentages.append(clampi(roundi(100.0*length/route.path_length),0,100))
	return percentages

static func _segment_in_rect(first: Vector2, last: Vector2, area: Rect2) -> bool:
	if area.has_point(first) or area.has_point(last): return true
	var corners: Array[Vector2] = [area.position,Vector2(area.end.x,area.position.y),area.end,Vector2(area.position.x,area.end.y)]
	for index in range(4):
		if Geometry2D.segment_intersects_segment(first,last,corners[index],corners[(index+1)%4]) != null: return true
	return false

static func scenery_bounds(item: Dictionary) -> Rect2:
	var center: Vector2 = project(item.point)
	if item.kind in ["willow","ruin","reeds"]: return MarshArt.bounds(center,item.kind)
	return Rect2(center+Vector2(-16,-46),Vector2(32,60)) if item.kind == "pine" else Rect2(center+Vector2(-13,-14),Vector2(26,23))

## `everywhere` : sans tenir compte des vides du plateau (outil qui dessine les silhouettes).
static func scenery_for(definition: Dictionary, everywhere: bool = false) -> Array[Dictionary]:
	# Habillage des nouveaux terrains uniquement. Aucun tirage du générateur de combat.
	var result: Array[Dictionary] = []
	var mountain: bool = definition.get("decoration","") == "mountain"
	var marsh: bool = definition.get("decoration","") == "marsh"
	if not mountain and not marsh and definition.get("id","") not in Model.Maps.CHAPTER_ONE_MAPS and not Model.Maps.Unique.BOARDS.has(definition.get("id","")): return result
	if not Model.Maps.validation_error(definition).is_empty(): return result
	var board := PackedVector2Array([project(Vector2.ZERO),project(Vector2(definition.size.x,0)),project(Vector2(definition.size)),project(Vector2(0,definition.size.y))])
	var reserved: Array[Rect2] = [fortress_bounds(project(definition.path_points[-1]),fortress_shift(definition)).grow(12)]
	for route in routes_for(definition): reserved.append(Rect2(project(route.path_points[0])+Vector2(-60,-43),Vector2(116,65)))
	for slot in definition.slots: reserved.append(Rect2(project(slot)+Vector2(-44,-78),Vector2(88,110)))
	var candidates: Array[Dictionary] = []
	var seed_value: int = absi(String(definition.id).hash())
	var unique: bool = Model.Maps.Unique.BOARDS.has(definition.id)
	var finer: int = 2 if unique else 1 # plus d'emplacements : il en faut plus de places possibles pour garder un décor
	for x in range(12*finer):
		for y in range(7*finer):
			var order: int = (x*29+y*47+seed_value)%101
			var kind: String = ["pine","shrub","rock"][order%3]
			if marsh: kind = ["reeds","ruin","willow"][order%3]
			if mountain and kind == "shrub": kind = "rock"
			candidates.append({"point":Vector2(0.8+x*1.45/finer,0.8+y*1.35/finer),"kind":kind,"order":order})
	candidates.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return a.order < b.order)
	var land: Dictionary = DecorArt.land(str(definition.id)) if unique and not everywhere else {} # ces plateaux ont leurs vides : rien n'y flotte
	for candidate in candidates:
		if not land.is_empty() and not DecorArt.on_land(land,candidate.point): continue
		var area: Rect2 = scenery_bounds(candidate)
		var clear: bool = true
		for corner in [area.position,Vector2(area.end.x,area.position.y),area.end,Vector2(area.position.x,area.end.y)]:
			if not Geometry2D.is_point_in_polygon(corner,board): clear = false;break
		if not clear: continue
		for exclusion in reserved:
			if area.intersects(exclusion): clear = false;break
		if not clear: continue
		for route in routes_for(definition):
			for segment in range(1,route.path_points.size()):
				if _segment_in_rect(project(route.path_points[segment-1]),project(route.path_points[segment]),area.grow(20)): clear = false;break
			if not clear: break
		if not clear: continue
		for placed in result:
			if area.grow(7).intersects(scenery_bounds(placed)): clear = false;break
		if clear: result.append(candidate)
		if result.size() >= 22: break
	# Sur un terrain encombré, une ruine plus compacte remplace un saule déjà dégagé.
	# Ses limites sont incluses dans celles de l'arbre : les marges restent préservées.
	if marsh and not result.any(func(item):return item.kind=="ruin"):
		for item in result:
			if item.kind=="willow": item.kind = "ruin";break
	result.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return project(a.point).y < project(b.point).y)
	return result

## Pièce de décor dessinée autour de son point d'appui, réduite et éventuellement retournée en miroir dans son cadre.
func _draw_scaled_piece(center: Vector2, piece: Dictionary) -> void:
	draw_set_transform(center,0.0,Vector2(float(piece.facing)*float(piece.scale),float(piece.scale)))
	draw_texture_rect(piece.texture,piece.rect,false)
	draw_set_transform(Vector2.ZERO)

func _draw_terrain_detail(item: Dictionary) -> void:
	var center: Vector2 = project(item.point)
	var map_id: String = str(model.map_definition.get("id","")) if model != null else ""
	var piece: Dictionary = DecorArt.slate_prop(map_id,item.kind,int(item.get("order",0))) # Pins et ardoises dessinés par Codex (missions 21 à 40).
	if piece.is_empty(): piece = DecorArt.ford_prop(map_id,item.kind,int(item.get("order",0))) # Décor du Gué dessiné par Codex (missions 1 à 20).
	if not piece.is_empty():
		_draw_scaled_piece(center,piece)
		return
	if item.kind in ["willow","ruin","reeds"]:
		var art: Texture2D = MarshArt.prop_texture(str(model.map_definition.get("id","")) if model != null else "",item.kind,int(item.get("order",0)))
		if art != null: draw_texture_rect(art,MarshArt.bounds(center,item.kind),false) # Pièces dessinées par Codex (missions 41 à 50).
		else: MarshArt.draw_detail(self,center,item.kind)
		return
	if item.kind == "pine": _draw_tree(center);return
	if item.kind == "rock":
		draw_colored_polygon(PackedVector2Array([center+Vector2(-12,2),center+Vector2(-7,-9),center+Vector2(3,-13),center+Vector2(12,-3),center+Vector2(10,4),center+Vector2(-2,7)]),Color("697765"))
		draw_colored_polygon(PackedVector2Array([center+Vector2(-7,-9),center+Vector2(3,-13),center+Vector2(12,-3),center]),Color("95a08a"))
		draw_line(center+Vector2(3,-13),center,Color("52634f"),2,true)
	else:
		draw_circle(center+Vector2(-6,-2),6,Color("2b5140"))
		draw_circle(center+Vector2(5,-4),7,Color("496e50"))
		draw_circle(center+Vector2(0,-8),5,Color("5f8154"))
		if item.order%2 == 0:
			draw_circle(center+Vector2(-4,-6),1.5,Color("d6be78"))
			draw_circle(center+Vector2(6,-8),1.5,Color("d6be78"))

## Profondeur du plateau (v0.287, décision du porteur du 1er décembre 2026 : « Oui, corrige tout » ; règle dans `AGENTS.md`). Tout ce qui occupe l'espace du monde est rangé
## dans `_stage` avec la hauteur à l'écran de son appui au sol, puis dessiné du plus lointain au plus proche. À égalité d'appui : les volumes fixes et ce qui est posé au sol
## (STAGE_BEHIND), les unités (STAGE_UNIT), puis les effets attachés (STAGE_ABOVE). Les marques à plat des unités (ombre, aura, givre, anneau) passent sous tous les volumes.
const STAGE_BEHIND := -1
const STAGE_UNIT := 0
const STAGE_ABOVE := 1
var _stage: Array[Dictionary] = []
var _flat_marks: Array[Dictionary] = []
var _feet: Dictionary = {} # ennemi affiché (vivant ou qui tombe) -> appui à l'écran
var _compact_shields: Array[Dictionary] = []
var _inspected_bar := Vector2.INF # milieu du haut de la barre de l'ennemi inspecté
var _guardian_bar := Vector2.INF # et de celle de la Tortue gardienne qui encaisse une partie de ses dégâts
var _inspected_guardian_id: int = -1

func _at(depth: float, rank: int, kind: String, drawing: Callable) -> void:
	_stage.append({"depth":depth,"rank":rank,"order":_stage.size(),"kind":kind,"draw":drawing})

## Marque à plat d'une unité : sous tous les volumes, la plus proche par-dessus la plus lointaine.
func _mark(depth: float, drawing: Callable) -> void:
	_flat_marks.append({"depth":depth,"rank":STAGE_UNIT,"order":_flat_marks.size(),"draw":drawing})

static func stage_before(a: Dictionary, b: Dictionary) -> bool:
	if a.depth != b.depth: return a.depth < b.depth
	return a.rank < b.rank if a.rank != b.rank else a.order < b.order

## Chemin des attaquants, dalle par dalle (`road_tiles.gd`). Les formes ne sont refaites que si la carte change.
var _road: Dictionary = {}

func _draw_road(definition: Dictionary, limits: Rect2) -> void:
	var routes: Array = routes_for(definition)
	var key: int = hash([routes.map(func(route: Dictionary) -> Array: return route.path_points),str(definition.decoration),limits])
	if _road.get("key") != key:
		_road = RoadTiles.build(routes,project,RoadTiles.style(str(definition.decoration)).tones,limits)
		_road.key = key
	var style: Dictionary = RoadTiles.style(str(definition.decoration))
	draw_mesh(_road.mesh,null)
	draw_multiline(_road.joints,style.joint,RoadTiles.JOINT_WIDTH,true)
	draw_multiline(_road.edges,style.edge,RoadTiles.EDGE_WIDTH,true)

func _draw() -> void:
	_stage.clear()
	_flat_marks.clear()
	var definition: Dictionary = model.map_definition if model != null else Model.Maps.valley()
	var mountain: bool = definition.decoration == "mountain"
	var marsh: bool = definition.decoration == "marsh"
	var citadel: bool = definition.decoration == "citadel" # Repères de couleur neutres, habillage par faction à produire (TODO_VISUELS.md).
	var volcanic: bool = definition.decoration == "volcanic" # Repères de couleur neutres, habillage à produire (TODO_VISUELS.md).
	var board: Vector2i = definition.size
	var ghost: Dictionary = purchase_ghost()
	var corners: Array[Vector2] = [Vector2.ZERO, Vector2(board.x, 0), Vector2(board.x, board.y), Vector2(0, board.y)]
	var palette: Dictionary = DecorArt.palette(str(definition.decoration),model.faction if model != null else 0)
	var relief: bool = _terrain_board.display(str(definition.get("id","")),str(definition.decoration),model.faction if model != null else 0) # Plateau peint du biome, derrière tout le reste.
	if not relief:
		var base := PackedVector2Array()
		for corner in corners:
			base.append(project(corner) + Vector2(0, 16))
		draw_colored_polygon(base, Color("172c2b"))
		# Deux faces donnent de l'épaisseur au plateau, sans déplacer sa surface logique.
		for edge in [[corners[1],corners[2],Color("315247") if marsh else Color("4a403d") if volcanic else Color("4a4a52") if citadel else Color("34444c") if mountain else Color("263e34")],[corners[2],corners[3],Color("233e37") if marsh else Color("352e2d") if volcanic else Color("35353c") if citadel else Color("27363f") if mountain else Color("1c322c")]]:
			var first: Vector2 = project(edge[0])
			var last: Vector2 = project(edge[1])
			var face_color: Color = edge[2] if palette.is_empty() else palette.face_right if edge[0] == corners[1] else palette.face_left
			draw_colored_polygon(PackedVector2Array([first,last,last+Vector2(0,16),first+Vector2(0,16)]),face_color)
	if not relief: polygon(corners, palette.ground if not palette.is_empty() else MarshArt.GROUND if marsh else Color("3d3837") if volcanic else Color("55555d") if citadel else Color("4a5b65") if mountain else Color("3a513e"))
	if marsh:
		var ponds: Dictionary = MarshArt.pool_layer(str(definition.get("id","")))
		if ponds.is_empty(): MarshArt.draw_ground(self,project,false,definition.get("water_areas",MarshArt.POOLS))
		else: draw_texture_rect(ponds.texture,ponds.area,false) # Bassins dessinés par Codex (missions 41 à 50), avant la chaussée.
	if not relief: # Joints des dalles aux demi-entiers, comme ceux du chemin ; un plateau peint porte déjà les siens.
		for x in range(board.x):
			draw_line(project(Vector2(x+0.5, 0)), project(Vector2(x+0.5, board.y)), Color(0.75, 0.86, 0.7, 0.055), 1)
		for y in range(board.y):
			draw_line(project(Vector2(0, y+0.5)), project(Vector2(board.x, y+0.5)), Color(0.75, 0.86, 0.7, 0.055), 1)
	if definition.decoration == "valley":
		var river: Dictionary = DecorArt.ford_overlay(str(definition.get("id","")),"riviere_du_gue")
		if river.is_empty(): _draw_valley_water()
		else: draw_texture_rect(river.texture,river.rect,false) # Rivière dessinée par Codex, sous la chaussée.
		var fall: Dictionary = DecorArt.ford_overlay(str(definition.get("id","")),"cascade_gue")
		if relief and not fall.is_empty(): draw_texture_rect(fall.texture,fall.rect,false) # La rivière tombe du bord du plateau.
	var ash: Dictionary = DecorArt.overlay(str(definition.decoration))
	if not ash.is_empty(): draw_texture(ash.texture,ash.position) # Cendres : après la couleur du sol, avant la chaussée.
	var screen_routes: Array[PackedVector2Array] = []
	for entry in routes_for(definition):
		var route := PackedVector2Array()
		for point in entry.path_points: route.append(project(point))
		screen_routes.append(route)
	_draw_fortress_yard(project(_map_path()[-1]))
	_draw_road(definition,Rect2() if relief else Rect2(Vector2.ZERO,Vector2(board)))
	# Tronçons inondés : repère fonctionnel provisoire, habillage à produire (TODO_VISUELS.md).
	var water: Dictionary = DecorArt.water_overlay_for(definition)
	if not water.is_empty():
		draw_texture(water.texture,water.position) # Calque d'eau de Codex, au-dessus de la chaussée et de ses joints, sous emplacements et unités.
	else:
		for line in flooded_polylines(definition):
			draw_polyline(line,Color(0.22,0.5,0.58,0.62),20,true)
			draw_polyline(line,Color(0.55,0.82,0.88,0.55),2,true)
	var highlighted_segments := {}
	for index in highlighted_entries:
		if index < 0 or index >= screen_routes.size():
			continue
		var route := screen_routes[index]
		for step in range(1, route.size()):
			var start := route[step-1]
			var finish := route[step]
			var segment := Vector4(start.x, start.y, finish.x, finish.y)
			var tint := Color("f2dfb2") if highlighted_segments.has(segment) else entry_color(index)
			highlighted_segments[segment] = tint
	for segment: Vector4 in highlighted_segments:
		draw_line(Vector2(segment.x, segment.y), Vector2(segment.z, segment.w), highlighted_segments[segment], 5.0, true)
	if model != null: _draw_flood(screen_routes,MarshArt.ROAD if marsh else Color("b3a17b"))
	if definition.decoration == "valley":
		var bridge: Dictionary = DecorArt.ford_overlay(str(definition.get("id","")),"pont_du_gue")
		if bridge.is_empty(): _draw_valley_bridge()
		else: draw_texture_rect(bridge.texture,bridge.rect,false) # Pont dessiné par Codex, au-dessus de la chaussée, avant les unités.
	var preview: Dictionary = purchase_preview if not purchase_preview.is_empty() else upgrade_preview
	if model != null and selected >= 0 and not preview.is_empty():
		var preview_ring := range_outline(_map_slots()[selected], preview.range)
		draw_colored_polygon(preview_ring, Color(0.35, 0.8, 0.95, 0.12))
		draw_polyline(preview_ring, Color("8bd5e6"), 2.5, true)
		_draw_covered_routes(_map_slots()[selected],float(preview.range),true)
		if not preview_synergy_unit.is_empty(): _draw_synergy_links(preview_synergy_unit)
	if model != null and selected >= 0 and not model.defenders[selected].is_empty():
		var stats: Dictionary = model.get_stats(selected)
		var shown_range: float = float(stats.range)*model.range_factor_now() # Rafale de sable : l'anneau montre la portée réduite.
		if int(model.defenders[selected].type) == PALADIN_TYPE: _draw_paladin_reach(_map_slots()[selected])
		var ring := range_outline(_map_slots()[selected], shown_range)
		draw_colored_polygon(ring, Color(0.8, 0.85, 0.5, 0.05))
		draw_polyline(ring, Color(0.8, 0.85, 0.5, 0.35), 1.5, true)
		if preview.is_empty(): _draw_covered_routes(_map_slots()[selected],shown_range,false)
		if preview.is_empty(): _draw_synergy_links()
	var open_slots: Array = open_synergy_slots()
	var link_spots: Dictionary = open_link_spots(open_slots) # maillons décalés hors d'une case cachée (v0.296)
	for index in range(_map_slots().size()):
		var center: Vector2 = project(_map_slots()[index])
		var diamond := PackedVector2Array([center + Vector2(-26, 0), center + Vector2(0, -13), center + Vector2(26, 0), center + Vector2(0, 13)])
		draw_colored_polygon(diamond, SLOT_FILL)
		draw_polyline(PackedVector2Array([diamond[0], diamond[1], diamond[2], diamond[3], diamond[0]]), Color("ddbd78") if selected == index else Color("779b89"), 2, true)
		if index in open_slots: _draw_open_synergy_slot(center,diamond,link_spots.get(index,center))
		if selected == index: _draw_slot_selection(center)
	var inspected_entry: int = inspected_entry_index()
	for index in range(screen_routes.size()):
		var entrance: Vector2 = screen_routes[index][0]
		if index == inspected_entry:
			draw_arc(entrance,9.0,0.0,TAU,32,Color("152722"),4.0,true)
			draw_arc(entrance,9.0,0.0,TAU,32,entry_color(index),2.0,true)
		if index in highlighted_entries:
			draw_arc(entrance, 9.0, 0.0, TAU, 24, entry_color(index), 2.0, true)
		_draw_entrance_arrow(screen_routes[index],ENTRANCE_ARROW_FILL if screen_routes.size()==1 else entry_color(index))
		draw_circle(entrance,5,Color("debd7f") if screen_routes.size()==1 else entry_color(index))
	if model != null:
		var protection_positions: Dictionary = {}
		for enemy in model.enemies:
			if model.active and not model.protection_events.is_empty():
				protection_positions[enemy.id] = model.enemy_position(enemy)
			if enemy.type != Model.Banks.GUARD_TYPE: continue
			var ring := PackedVector2Array()
			var center: Vector2 = model.enemy_position(enemy)
			for step in range(49): ring.append(project(center+Vector2.from_angle(TAU*step/48)*Model.Banks.RADIUS))
			draw_polyline(ring,Color(0.62,0.79,0.43,0.42),1.4,true)
		_inspected_guardian_id = -1
		for link in inspected_protection_links():
			if int(link.enemy_id) == inspected_enemy_id: _inspected_guardian_id = int(link.guardian_id)
			draw_line(project(link.from)+Vector2(0,-12),project(link.to)+Vector2(0,-12),Color(0.72,0.89,0.56,0.65),1.5,true)
			draw_arc(project(link.from)+Vector2(0,3),12,0,TAU,32,Color("b8d889"),1.5,true)
		_draw_sandstorm()
		_draw_seamist()
		_draw_biome_affix()
		_draw_headwinds_sheet()
		_stage_actors(ghost)
		_stage_effects(protection_positions)
	_stage_board(definition)
	_flat_marks.sort_custom(stage_before)
	for mark in _flat_marks: mark.draw.call()
	if model != null: _draw_warlord_cries()
	_stage.sort_custom(stage_before)
	_compact_shields.clear()
	_enemy_bars.clear()
	_inspected_bar = Vector2.INF
	_guardian_bar = Vector2.INF
	for item in _stage: item.draw.call()
	_draw_board_captions()
	_draw_slot_numbers()
	if model != null:
		for badge in _compact_shields: _draw_compact_shield(badge.at,badge.enemy,float(badge.fade))
		_draw_inspection_marks(_inspected_bar,_guardian_bar)
		_draw_thefts()
		_draw_headwinds()
	_draw_affix_banner()
	_draw_entry_labels(inspected_entry)
	if not breach_feedback.is_empty(): _draw_breach_feedback()

## Volumes fixes de la carte : arbres, décors, pièces et forteresse, chacun à son appui.
func _stage_board(definition: Dictionary) -> void:
	for index in range(definition.trees.size()): _at(project(definition.trees[index]).y,STAGE_BEHIND,"tree",_draw_fixed_tree.bind(definition,index))
	for item in terrain_details: _at(project(item.point).y,STAGE_BEHIND,"detail",_draw_terrain_detail.bind(item))
	if model != null: _stage_decor_props(definition)
	var anchor: Vector2 = project(_map_path()[-1])
	_at(castle_center().y,STAGE_BEHIND,"fortress",_draw_fortress.bind(anchor))

func _stage_decor_props(definition: Dictionary) -> void:
	for prop in DecorArt.props(str(definition.id),str(definition.decoration),model.faction): _at(project(prop.point).y,STAGE_BEHIND,"prop",_draw_decor_prop.bind(prop))

## Unités : l'appui au sol donne la profondeur, jamais la hauteur du dessin (saut, vol, levée de naissance d'une Braise).
func _stage_actors(ghost: Dictionary) -> void:
	_feet.clear()
	for slot in range(model.defenders.size()):
		if model.defenders[slot].is_empty(): continue
		var point: Vector2 = project(_map_slots()[slot])
		_mark(point.y,_draw_defender_marks.bind(slot,point))
		_at(point.y,STAGE_UNIT,"defender",_draw_defender_actor.bind(slot,point))
	var points: Dictionary = {}
	for enemy in model.enemies:
		var birth: Dictionary = ember_birth(enemy)
		if not birth.is_empty() and float(birth.age) < 0.0: continue # Braise pas encore libérée : le Golem est intact jusqu'à l'arrivée du projectile
		var offset: Vector2 = ember_offset(enemy,birth)
		var point: Vector2 = project(model.position_at(display_distance(enemy),model.enemy_route_points(enemy),model.enemy_route_length(enemy)))+offset
		points[int(enemy.id)] = point
		_feet[int(enemy.id)] = point-Vector2(0,offset.y)
		_mark(point.y-offset.y,_draw_enemy_marks.bind(enemy,point))
		_at(point.y-offset.y,STAGE_UNIT,"enemy",_draw_enemy_actor.bind(enemy,point,birth))
	if not ghost.is_empty():
		_mark(ghost.point.y,_draw_purchase_ring.bind(ghost))
		_at(ghost.point.y,STAGE_UNIT,"ghost",_draw_purchase_ghost.bind(ghost))
	_update_alarm_crowd(points)
	_badge_frame = inspected_badge_frame(points)

## Effets ancrés au sol ou attachés à une unité. Les vapeurs toxiques et les volutes du Drain d'âmes restent des nappes à plat, sous les silhouettes.
func _stage_effects(protection_positions: Dictionary) -> void:
	_stage_eruption()
	var rocks: Vector2 = rockfall_origin()
	if rocks.is_finite(): _at(rocks.y,STAGE_BEHIND,"rockfall",_draw_rockfall)
	var falls: Array[Dictionary] = recent_eliminations(elimination_window())
	for fall in falls: _feet[int(fall.event.enemy_id)] = project(fall.event.point) # l'impact suit aussi un ennemi qui tombe
	_stage_golem_bursts()
	_stage_volatile_bursts()
	_stage_biome_affix_events()
	if model.active:
		for event in model.protection_events:
			var age: float = model.elapsed-event.time
			if age < 0.0 or age >= 0.4: continue
			var from: Vector2 = project(protection_positions.get(event.get("protected_id", -1),event.from))
			var to: Vector2 = project(protection_positions.get(event.get("guardian_id", -1),event.to))
			_at(maxf(from.y,to.y),STAGE_ABOVE,"protection",draw_line.bind(from+Vector2(0,-12),to+Vector2(0,-12),Color(0.83,0.96,0.52,(1.0-age/0.4)*0.85),2.0,true))
		for shot in model.shots: _stage_impact(with_arm(shot),model.elapsed-shot.time)
	_stage_eliminations(falls)
	_stage_sold_defenders()

## Marques à plat d'un défenseur : aura, puis ombre.
func _draw_defender_marks(slot: int, point: Vector2) -> void:
	var type: int = int(model.defenders[slot].type)
	if type == PALADIN_TYPE: draw_texture(PALADIN_AURA_SOURCE,point+PALADIN_AURA_SOURCE_AT)
	if paladin_reaches(slot): draw_texture(PALADIN_AURA_ALLY,point+PALADIN_AURA_ALLY_AT)
	elif model.guardian_aura(slot) > 0.0: draw_texture_rect(FX_AURA,Rect2(point+Vector2(-13.0,-3.0),Vector2(26,17)),false)
	if not defender_art(type).TEXTURES.has(type): return
	draw_set_transform(point+Vector2(0,2),0,Vector2(1,0.45))
	draw_circle(Vector2.ZERO,12,Color(0,0,0,0.25),true,-1,true)
	draw_set_transform(Vector2.ZERO)

func _draw_defender_actor(slot: int, point: Vector2) -> void:
	var defender: Dictionary = model.defenders[slot]
	_draw_warlord_rally(slot)
	_draw_defender(point,defender.type,defender.get("level",1),defender.get("branch",-1),defender_pose(slot))
	# Anneau de niveau (v0.307, maquettes 21ce9a4a et d4392fb3) : juste après le badge, à la profondeur de l'appui du défenseur.
	if level_rings.has(slot): _draw_level_ring(point+level_badge_spot(point,project(_map_path()[-1]),castle_shift()),float(level_rings[slot]))

## Marques à plat d'un ennemi : givre, aura de champion, anneau d'inspection et ombre. Sous terre, il ne reste que l'ombre de la pose qui s'enfonce.
func _draw_enemy_marks(enemy: Dictionary, point: Vector2) -> void:
	if model.enemy_underground(enemy):
		if burrow_ready() and burrow_entry(float(enemy.distance)) < 1.0: _draw_enemy_shadow(point,enemy,1.0)
		return
	if Model.enemy_is_slowed(enemy) and not slow_display_pending(enemy): draw_texture_rect(FX_SLOW,Rect2(point+Vector2(-19.0,-7.0),Vector2(38,19)),false)
	_draw_champion_aura(point,enemy)
	_draw_enemy_shadow(point,enemy,1.0)

## Ombre d'un ennemi, et anneau doré si c'est l'ennemi inspecté (jamais sur une silhouette qui s'efface).
func _draw_enemy_shadow(point: Vector2, enemy: Dictionary, alpha: float) -> void:
	var scale: float = _enemy_scale(enemy)
	draw_set_transform(point,0.0,Vector2.ONE*scale)
	if enemy.id == inspected_enemy_id and alpha >= 1.0: draw_arc(Vector2(0,3),14,0,TAU,32,Color("edcc80"),2,true)
	draw_circle(Vector2(0,3),10,Color(0,0,0,0.25*alpha),true,-1,true)
	draw_set_transform(Vector2.ZERO)

## Couleur d'une barre de vie (v0.293, dessin 96a0b974 de Codex, accepté par le porteur le 1er décembre 2026) : atténuée pour un ennemi ordinaire indemne, vive dès qu'il est blessé. Les
## champions, les ennemis à bouclier et les profils particuliers gardent la teinte vive ; l'ennemi inspecté, le doré.
const BAR_INSPECTED := Color("edcc80")
const BAR_ORDINARY := Color("a1ba75")
const BAR_UNHARMED := Color("6c825b")
static func enemy_bar_color(enemy: Dictionary, ratio: float, inspected: int) -> Color:
	if int(enemy.get("id",-2)) == inspected: return BAR_INSPECTED
	var plain: bool = int(enemy.get("type",1)) <= 5 and not enemy.get("champion",false) and float(enemy.get("shield",0.0)) <= 0.0
	return BAR_UNHARMED if plain and ratio >= 1.0 else BAR_ORDINARY

## Ennemi et ce qui est attaché à son corps : barre de vie, badges, bouclier, traits, brûlure.
func _draw_enemy_actor(enemy: Dictionary, point: Vector2, birth: Dictionary) -> void:
	if model.enemy_underground(enemy):
		_draw_burrow(point,enemy)
		return
	var feedback: Array[Dictionary] = recent_enemy_damage(enemy.id)
	_burrow_sink = burrow_sink(enemy)
	_draw_pillager(point,enemy,enemy_hit_strength(feedback),enemy_reaction_pose(enemy,feedback,model.elapsed))
	if _burrow_sink > 0.0: _draw_burrow_sheet("rise",point,enemy,1.0-_burrow_sink)
	_burrow_sink = 0.0
	if birth.has("age") and float(birth.age) < EMBER_BIRTH_BAR: return # jauges des deux Braises : après leur écart
	if enemy.has("boost_until"): _draw_speed_lines(point,enemy)
	var ratio: float = clampf(visual_hp(enemy) / enemy.get("max_hp", 40.0), 0.0, 1.0)
	var bar_position: Vector2 = enemy_bar_position(enemy,point)
	if int(enemy.id) == inspected_enemy_id: _inspected_bar = bar_position+Vector2(12,0)
	if int(enemy.id) == _inspected_guardian_id: _guardian_bar = bar_position+Vector2(12,0)
	draw_rect(Rect2(bar_position, Vector2(24, 4)), Color("472f2a"))
	draw_rect(Rect2(bar_position, Vector2(24 * ratio, 4)), enemy_bar_color(enemy,ratio,inspected_enemy_id))
	_enemy_bars.append(Rect2(bar_position,Vector2(24,4)))
	_draw_enemy_badges(enemy,bar_position)
	var compact: float = alarm_compact(int(enemy.id))
	_draw_enemy_shield(point,enemy,bar_position,compact)
	if compact > 0.0 and float(enemy.get("shield",0.0)) > 0.0: _compact_shields.append({"at":bar_position,"enemy":enemy,"fade":compact})
	_draw_champion_glyphs(enemy,bar_position)
	for event in feedback:
		if str(event.get("component","")) == "curse" and int(event.get("source_type",-1)) in FIRE_CURSE_TYPES:
			_draw_burn_tick(point,enemy,float(event.hp_before)-float(event.hp_after),event_age(event))
	for event in feedback:
		var span: Vector2 = damage_span(event,enemy.get("max_hp",40.0))
		if span.y > span.x:
			draw_rect(Rect2(bar_position+Vector2(24*span.x,0),Vector2(24*(span.y-span.x),4)),Color(Color("f3dfba"),damage_opacity(event_age(event))))

## Éliminations récentes : planche de mort quand l'ennemi en a une pour sa direction, sinon fondu de sa pose courante (orientation et équipement conservés)
## et bref éclat, regroupé quand plusieurs ennemis ordinaires tombent au même endroit au même moment.
## Éclat au sol commun aux deux capitaines de garnison (lot 17c7c760 de Codex, validé par le porteur le 22 novembre 2026) : la planche
## `effect.garrison_elimination/death` (0,25 s) se joue au point d'appui à l'instant visuel de l'élimination (après le vol du projectile) et remplace
## les particules génériques de la Garnison ; la flexion, le fondu et la planche de mort du capitaine sont conservés. Des éliminations proches
## (moins de 43 px et 45 ms d'écart) partagent un éclat centré, agrandi de 14 % par capitaine supplémentaire jusqu'à trois.
const GARRISON_GLINT_ID := "effect.garrison_elimination"
const GLINT_MERGE_DISTANCE := 43.0
const GLINT_MERGE_TIME := 0.045
const GLINT_GROWTH := 0.14

static func merge_glint(glints: Array[Dictionary], point: Vector2, age: float, distance: float = GLINT_MERGE_DISTANCE, window: float = GLINT_MERGE_TIME, side: float = 1.0) -> void:
	for glint in glints:
		if glint.point.distance_to(point) >= distance or absf(float(glint.age)-age) >= window: continue
		glint.point = (glint.point*float(glint.count)+point)/float(glint.count+1)
		glint.count += 1
		return
	glints.append({"point":point,"age":age,"count":1,"side":side})

## Élimination du Bouquetin (lot Codex 9ce24ce7, validé par le porteur le 28 novembre 2026) : la silhouette garde sa dernière posture, charge comprise,
## et s'efface en 0,15 s ; une bouffée de poussière (planche `death`, 0,25 s, échelle 0,77) la remplace, partagée par les éliminations proches
## comme l'éclat de la Garnison (moins de 43 px et 45 ms, +14 % par ennemi jusqu'à trois). Particules génériques si la planche manque.
const IBEX_DUST_ID := "effect.ibex_elimination"
const IBEX_DUST_SCALE := 0.77
## Éliminations de la Braise, du Scorpion et de la Taupe (lots Codex 67de7243, acac6997 et 2e73e8ce, validés par le porteur les 28 et 29 novembre 2026) : la dernière pose s'efface sur place,
## en s'affaissant pour le Scorpion et la Taupe, et une planche au sol remplace les particules génériques. Les éliminations proches partagent un effet, agrandi de 14 % par ennemi jusqu'à trois.
const ELIMINATION_SHEETS: Dictionary = {
	15:{"id":"effect.ember_extinction","scale":1.0,"fade":0.07,"collapse":0.0,"distance":16.0,"time":0.065,"oriented":false},
	16:{"id":"effect.scorpion_elimination","scale":0.78,"fade":0.13,"collapse":0.35,"distance":24.0,"time":0.065,"oriented":true},
	17:{"id":"effect.mole_elimination","scale":0.84,"fade":0.18,"collapse":0.35,"distance":26.0,"time":0.065,"oriented":false},
	18:{"id":"effect.crab_elimination","scale":0.88,"fade":0.16,"collapse":0.30,"distance":26.0,"time":0.065,"oriented":false}} # Crabe : lot Codex f8c20aff, validé le 29 novembre 2026 (v0.282)

static func elimination_sheet(type: int) -> Dictionary:
	if not ELIMINATION_SHEETS.has(type): return {}
	var spec: Dictionary = SheetAnimations.spec_for(str(ELIMINATION_SHEETS[type].id))
	return ELIMINATION_SHEETS[type] if not spec.is_empty() and spec.animations.has("death") else {}

static func glint_scale(count: int) -> float:
	return 1.0+GLINT_GROWTH*float(clampi(count,1,3)-1)

func _stage_eliminations(falls: Array[Dictionary]) -> void:
	var bursts: Array[Dictionary] = []
	var glints: Array[Dictionary] = []
	var glint_spec: Dictionary = SheetAnimations.spec_for(GARRISON_GLINT_ID)
	var glint_duration: float = float(glint_spec.animations.death.duration) if not glint_spec.is_empty() and glint_spec.animations.has("death") and SheetAnimations.texture_for(GARRISON_GLINT_ID,glint_spec.animations.death) != null else 0.0
	var dusts: Array[Dictionary] = []
	var puffs: Dictionary = {}
	var dust_spec: Dictionary = SheetAnimations.spec_for(IBEX_DUST_ID)
	var dust_duration: float = float(dust_spec.animations.death.duration) if not dust_spec.is_empty() and dust_spec.animations.has("death") and SheetAnimations.texture_for(IBEX_DUST_ID,dust_spec.animations.death) != null else 0.0
	for effect in falls:
		var event: Dictionary = effect.event
		var age: float = effect.age
		var type: int = int(event.type)
		var id: String = enemy_art_id({"type":type},model.faction)
		var foot: Vector2 = project(event.point)
		var spec: Dictionary = SheetAnimations.spec_for(id)
		var enemy := {"id":event.enemy_id,"type":type,"distance":float(event.get("distance",0.0)),"route_id":event.get("route_id",""),"hp":0.0}
		for key in ["charged","boost_start","boost_until","boost_rate"]:
			if event.has(key): enemy[key] = event[key]
		if event.has("boost_until"): enemy.charge_time = float(event.time)
		if has_tomb(type):
			if age < 0.0: # le projectile n'est pas encore arrivé : l'ennemi reste intact, ou sous terre
				if not model.enemy_underground(enemy): _stage_fading_enemy(enemy,event,0.0,1.0,false,false)
			elif age < TombArt.DURATION:
				_mark(foot.y,_draw_enemy_shadow.bind(foot,enemy,TombArt.shadow(age)))
				_at(foot.y,STAGE_BEHIND,"death",_draw_tomb.bind(id,enemy,event,age))
			continue
		var motion := EnemyWalkArt.path_motion(enemy.distance,model.enemy_route_points(enemy),AXIS)
		var state: String = SheetAnimations.death_state(spec,motion.get("direction",Vector2.ZERO))
		if type == Model.Garrison.TYPE and glint_duration > 0.0 and age >= 0.0 and age < glint_duration: merge_glint(glints,project(event.point),age)
		if type == Model.Attackers.IBEX and dust_duration > 0.0 and age >= 0.0 and age < dust_duration: merge_glint(dusts,project(event.point),age)
		var sheet: Dictionary = elimination_sheet(type)
		if not sheet.is_empty() and age >= 0.0 and age < float(SheetAnimations.spec_for(str(sheet.id)).animations.death.duration):
			var group: Array[Dictionary] = puffs.get(type,[] as Array[Dictionary])
			merge_glint(group,project(event.point),age,float(sheet.distance),float(sheet.time),route_facing(motion.direction) if sheet.oriented else 1.0)
			puffs[type] = group
		if state != "" and age >= 0.0:
			_at(foot.y,STAGE_BEHIND,"death",_draw_sheet_death.bind(id,state,event,age))
			continue
		var duration: float = elimination_duration(type)
		if not sheet.is_empty(): duration = float(sheet.fade)
		elif type == Model.Attackers.GOLEM and golem_burst_ready(): duration = GOLEM_FADE
		if type == Model.Attackers.MOLE and burrow_ready() and model.enemy_underground(enemy): continue # éliminée sous terre (brûlure, malédiction) : l'effet au sol suffit
		if age < 0.0:
			# Le projectile n'est pas encore arrivé : l'ennemi reste à l'écran, intact, à l'endroit de sa chute.
			if type not in BOSS_TYPES: _stage_fading_enemy(enemy,event,0.0,duration,false,false)
			continue
		if age >= duration: continue
		if type not in BOSS_TYPES: _stage_fading_enemy(enemy,event,age,duration,type in ELITE_TYPES,true,float(sheet.get("collapse",0.0)))
		if not sheet.is_empty() or (type == Model.Attackers.GOLEM and golem_burst_ready()): continue # planche au sol à la place des particules
		if type == Model.Garrison.TYPE and glint_duration > 0.0: continue # L'éclat remplace les particules génériques.
		if type == Model.Attackers.IBEX and dust_duration > 0.0: continue # La poussière du Bouquetin aussi.
		var point: Vector2 = project(event.point)
		var merged: bool = false
		if type not in BOSS_TYPES and type not in ELITE_TYPES:
			for burst in bursts:
				if burst.point.distance_to(point) < BURST_MERGE_DISTANCE and absf(float(burst.age)-age) < 0.08:
					burst.crowd += 1;merged = true;break
		if not merged: bursts.append({"event":event,"age":age,"point":point,"crowd":1})
	for burst in bursts:
		for particle in elimination_particles(burst.event,burst.age,burst.crowd):
			_at(burst.point.y,STAGE_ABOVE,"death_effect",draw_circle.bind(particle.point,particle.radius,Color(Color("d6c7a6"),particle.alpha)))
	for glint in glints:
		var anim: Dictionary = glint_spec.animations.death
		var region: Rect2 = SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,SheetAnimations.phase(anim,0.0,0.0,float(glint.age))))
		var rect: Rect2 = SheetAnimations.destination(glint_spec,anim)
		var scale: float = glint_scale(int(glint.count))
		_at(glint.point.y,STAGE_ABOVE,"death_effect",draw_texture_rect_region.bind(SheetAnimations.texture_for(GARRISON_GLINT_ID,anim),Rect2(glint.point+rect.position*scale,rect.size*scale),region))
	for dust in dusts:
		var anim: Dictionary = dust_spec.animations.death
		var region: Rect2 = SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,SheetAnimations.phase(anim,0.0,0.0,float(dust.age))))
		var rect: Rect2 = SheetAnimations.destination(dust_spec,anim)
		var scale: float = IBEX_DUST_SCALE*glint_scale(int(dust.count))
		_at(dust.point.y,STAGE_ABOVE,"death_effect",draw_texture_rect_region.bind(SheetAnimations.texture_for(IBEX_DUST_ID,anim),Rect2(dust.point+rect.position*scale,rect.size*scale),region))
	for type in puffs:
		for puff in puffs[type]: _at(puff.point.y,STAGE_ABOVE,"death_effect",_draw_ground_sheet.bind(str(ELIMINATION_SHEETS[type].id),puff.point,float(puff.age),float(ELIMINATION_SHEETS[type].scale)*glint_scale(int(puff.count)),float(puff.side)))

## Vrai si cet ennemi se transforme en tombe. Le Golem éclate toujours : on doit voir naître ses deux Braises.
func has_tomb(type: int) -> bool:
	return type != Model.Attackers.GOLEM and TombArt.ready(enemy_art_id({"type":type},model.faction))

## Vrai tant que l'ennemi se voit s'écraser. Tué sous terre, il ne se montre pas : sa tombe sort directement du sol.
func crushed_in_view(enemy: Dictionary, age: float) -> bool:
	return age < TombArt.CRUSHED and not model.enemy_underground(enemy)

## Élimination en pierre tombale (voir `tomb_art.gd`), du fond vers l'avant : pierre, butte de terre, ennemi qui s'écrase dans sa pose du moment, poussière.
func _draw_tomb(id: String, enemy: Dictionary, event: Dictionary, age: float) -> void:
	var foot: Vector2 = project(event.point)
	var size: float = TombArt.size_for(_enemy_scale(enemy))
	var stone: Dictionary = TombArt.stone(age)
	if stone.visible:
		var shown: float = TombArt.BASE-float(stone.sunk) # la pierre s'enfonce : seul le haut dépasse du sol
		if shown > 0.0:
			draw_set_transform(foot,deg_to_rad(float(stone.tilt)),Vector2(stone.stretch)*TombArt.PIXEL*size)
			draw_texture_rect_region(TombArt.texture(id),Rect2(Vector2(-TombArt.FOOT.x,TombArt.BASE-shown-TombArt.FOOT.y),Vector2(TombArt.SIDE,shown)),Rect2(0,0,TombArt.SIDE,shown))
		var mound: Dictionary = TombArt.mound(age)
		draw_set_transform(foot,0.0,Vector2.ONE*float(mound.size)*TombArt.PIXEL*size)
		draw_texture_rect(TombArt.texture(TombArt.MOUND),Rect2(-TombArt.FOOT,Vector2.ONE*TombArt.SIDE),false,Color(1,1,1,float(mound.alpha)))
	if crushed_in_view(enemy,age):
		var crushed: Vector2 = TombArt.crush(age)
		_ghost_alpha = 0.99 # sans les effets d'un ennemi vivant
		_ghost_stretch = crushed.x
		_ghost_squash = crushed.y
		_draw_pillager(foot,enemy,0.5*(1.0-age/TombArt.CRUSHED),{})
		_ghost_alpha = 1.0
		_ghost_stretch = 1.0
		_ghost_squash = 1.0
	draw_set_transform(Vector2.ZERO)
	if not SheetAnimations.has_animation(TombArt.DUST_ID,"death"): return
	if age >= TombArt.LAST_DUST.x: _draw_ground_sheet(TombArt.DUST_ID,foot,(age-TombArt.LAST_DUST.x)*TombArt.LAST_DUST.z,size*TombArt.LAST_DUST.y)
	elif age >= TombArt.DUST_AT: _draw_ground_sheet(TombArt.DUST_ID,foot,age-TombArt.DUST_AT,size)

func _stage_fading_enemy(enemy: Dictionary, event: Dictionary, age: float, duration: float, flex: bool, flash: bool = true, collapse: float = 0.0) -> void:
	var foot: Vector2 = project(event.point)
	_mark(foot.y,_draw_enemy_shadow.bind(foot,enemy,1.0-clampf(age/duration,0.0,1.0)))
	_at(foot.y,STAGE_BEHIND,"death",_draw_fading_enemy.bind(enemy,event,age,duration,flex,flash,collapse))

## Pose courante de l'ennemi éliminé, qui s'éclaircit jusqu'à disparaître ; les élites fléchissent légèrement sur place.
func _draw_fading_enemy(enemy: Dictionary, event: Dictionary, age: float, duration: float, flex: bool, flash: bool = true, collapse: float = 0.0) -> void:
	var t: float = clampf(age/duration,0.0,1.0)
	_ghost_alpha = 1.0-t
	_ghost_squash = 1.0-0.14*sin(PI*t) if flex else 1.0-collapse*smoothstep(0.0,1.0,t)
	_draw_pillager(project(event.point),enemy,(1.0-t)*0.5 if flash else 0.0,{})
	_ghost_alpha = 1.0
	_ghost_squash = 1.0

func _enemy_tint(hit_strength: float) -> Color:
	var color: Color = EnemyArt.tint(hit_strength)
	color.a = _ghost_alpha
	return color

## Flèche au départ d'une route (v0.293, dessins 17714000 et 99264595 de Codex, acceptés par le porteur le 1er décembre 2026) : dans l'axe du premier tronçon, pointe à 10 px du départ, sous
## les volumes. Dorée sur une carte à une seule entrée, à la couleur de l'entrée sur les autres.
const ENTRANCE_ARROW_FILL := Color("efd197")
const ENTRANCE_ARROW_INK := Color("182420")
const ENTRANCE_ARROW_GAP := 10.0
const ENTRANCE_ARROW_LENGTH := 22.0
const ENTRANCE_ARROW_HEAD := Vector2(9,12) # longueur et largeur de la tête
const ENTRANCE_ARROW_SHAFT := 5.4
static func entrance_arrow(route: PackedVector2Array) -> PackedVector2Array:
	if route.size() < 2 or route[0].is_equal_approx(route[1]): return PackedVector2Array()
	var forward: Vector2 = route[0].direction_to(route[1]);var side: Vector2 = forward.orthogonal()
	var tip: Vector2 = route[0]-forward*ENTRANCE_ARROW_GAP
	var neck: Vector2 = tip-forward*ENTRANCE_ARROW_HEAD.x;var tail: Vector2 = tip-forward*ENTRANCE_ARROW_LENGTH
	var head: Vector2 = side*ENTRANCE_ARROW_HEAD.y*0.5;var shaft: Vector2 = side*ENTRANCE_ARROW_SHAFT*0.5
	return PackedVector2Array([tail+shaft,neck+shaft,neck+head,tip,neck-head,neck-shaft,tail-shaft])

func _draw_entrance_arrow(route: PackedVector2Array, fill: Color) -> void:
	var arrow: PackedVector2Array = entrance_arrow(route)
	if arrow.is_empty(): return
	draw_colored_polygon(arrow,fill)
	arrow.append(arrow[0])
	draw_polyline(arrow,ENTRANCE_ARROW_INK,2.5,true)

## Cartouches des cartes à plusieurs entrées (v0.293, dessin 99264595 de Codex) : numéro, et effectif annoncé en préparation (`count`, −1 sinon). `main` : seule entrée au plus grand effectif.
const ENTRY_LABEL_HEIGHT := 24.0
const ENTRY_LABEL_NUMBER := 28.0
const ENTRY_LABEL_COUNT := 64.0
const ENTRY_COUNT_AT := 35.0
const ENTRY_LABEL_FILL := Color("10271f")
func entry_label_layouts() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if model==null or model.routes.size()<2: return result
	var busiest_route := ""
	var highest_count := 0
	for entry in entry_forecast:
		if entry.count > highest_count:
			highest_count = entry.count
			busiest_route = entry.route_id
		elif entry.count == highest_count:
			busiest_route = ""
	for index in range(model.routes.size()):
		var route_id: String = model.routes[index].id
		var count: int = -1
		for entry in entry_forecast:
			if entry.route_id==route_id: count = int(entry.count)
		var width: float = ENTRY_LABEL_NUMBER if count < 0 else maxf(ENTRY_LABEL_COUNT,ENTRY_COUNT_AT+font.get_string_size("×%d" % count,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+8.0)
		var gate: Vector2 = project(model.routes[index].path_points[0])
		var origin: Vector2 = gate+Vector2(-width/2.0,-76.0-ENTRY_LABEL_HEIGHT)
		if Model.Maps.Unique.BOARDS.has(model.map_definition.id): # entrées de tous les côtés : le cartouche se tient derrière la flèche, hors du plateau
			var forward: Vector2 = gate.direction_to(project(model.routes[index].path_points[1]))
			var behind: Vector2 = gate-forward*(ENTRANCE_ARROW_GAP+ENTRANCE_ARROW_LENGTH+4.0)
			origin = behind-Vector2(width if forward.x > 0.0 else 0.0,ENTRY_LABEL_HEIGHT if forward.y > 0.0 else 0.0)
			if origin.x < ENTRY_LABEL_ZONE.position.x: origin = Vector2(ENTRY_LABEL_ZONE.position.x,origin.y-10.0) # à l'écart du panneau de gauche, au-dessus de la flèche
		result.append({"area":Rect2(origin,Vector2(width,ENTRY_LABEL_HEIGHT)),"number":index+1,"count":count,"main":not busiest_route.is_empty() and route_id == busiest_route,"color":entry_color(index)})
	var areas: Array[Rect2] = []
	for entry in result: areas.append(entry.area)
	var separated: Array[Rect2] = separate_entry_labels(areas)
	for index in range(result.size()): result[index].area = separated[index]
	return result

## Cartouche rempli : entrée survolée (cartouche ou prévision), ou entrée de l'ennemi inspecté.
static func entry_label_filled(index: int, inspected_entry: int, highlighted: Array) -> bool:
	return index == inspected_entry or index in highlighted

func _draw_entry_labels(inspected_entry: int) -> void:
	var labels: Array[Dictionary] = entry_label_layouts()
	for index in range(labels.size()):
		var entry: Dictionary = labels[index]
		var filled: bool = entry_label_filled(index,inspected_entry,highlighted_entries)
		var box := StyleBoxFlat.new();box.bg_color = entry.color if filled else ENTRY_LABEL_FILL;box.border_color = entry.color
		box.set_border_width_all(2 if entry.main else 1);box.set_corner_radius_all(4)
		draw_style_box(box,entry.area)
		var at: Vector2 = entry.area.position
		var ink: Color = ENTRY_LABEL_FILL if filled else entry.color
		var width: float = font.get_string_size(str(entry.number),HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
		draw_string(font,at+Vector2((ENTRY_LABEL_NUMBER-width)*0.5,16),str(entry.number),HORIZONTAL_ALIGNMENT_LEFT,-1,12,ink)
		if int(entry.count) < 0: continue
		draw_line(at+Vector2(27.5,5),at+Vector2(27.5,19),Color(ink,0.55),1.0)
		draw_string(font,at+Vector2(ENTRY_COUNT_AT,16),"×%d" % entry.count,HORIZONTAL_ALIGNMENT_LEFT,-1,12,ENTRY_LABEL_FILL if filled else INK)

## Étiquettes d'entrée écartées les unes des autres (v0.240) : avec les effectifs annoncés en préparation, les étiquettes d'entrées voisines se chevauchaient
## (46 cas sur 38 missions des chapitres 6 à 20), et le survol désignait alors la mauvaise entrée. Dans l'ordre des entrées, une étiquette garde sa place
## si elle ne touche aucune étiquette déjà posée ; sinon elle prend, parmi les places collées à gauche, à droite, au-dessus ou au-dessous d'une étiquette
## déjà posée, la plus proche de sa place d'origine qui reste dans la zone de carte, hors du bloc d'informations en haut à droite, sans toucher d'autre étiquette.
const ENTRY_LABEL_GAP := 4.0
const ENTRY_LABEL_ZONE := Rect2(330,64,926,530)
static func separate_entry_labels(areas: Array[Rect2]) -> Array[Rect2]:
	var placed: Array[Rect2] = []
	var touches := func(area: Rect2) -> bool: return placed.any(func(other: Rect2) -> bool: return other.grow(ENTRY_LABEL_GAP-0.5).intersects(area))
	for area in areas:
		var best: Rect2 = area
		if touches.call(area):
			var best_distance: float = INF
			for other in placed:
				for position in [Vector2(other.position.x-ENTRY_LABEL_GAP-area.size.x,area.position.y),Vector2(other.end.x+ENTRY_LABEL_GAP,area.position.y),
						Vector2(area.position.x,other.position.y-ENTRY_LABEL_GAP-area.size.y),Vector2(area.position.x,other.end.y+ENTRY_LABEL_GAP)]:
					var candidate := Rect2(position,area.size)
					if not ENTRY_LABEL_ZONE.encloses(candidate) or candidate.intersects(AFFIX_BANNER_HUD) or touches.call(candidate): continue
					var distance: float = candidate.position.distance_to(area.position)
					if distance < best_distance:
						best_distance = distance
						best = candidate
		placed.append(best)
	return placed

static func entry_color(index: int) -> Color:
	return [Color("e5c779"),Color("83c4c6"),Color("c8a6e3")][index%3]

## Texte de la bulle (v0.293, dessin d0a23898 de Codex, accepté par le porteur le 1er décembre 2026) : la perte de PV, seule à gauche.
## Plusieurs arrivées (v0.320, maquette de Codex acceptée pour le prototype par le porteur le 9 décembre 2026) : « ×N » à droite, après le pictogramme des ennemis,
## à la place de « · N passés » ; N compte les arrivées bloquées, comme avant.
static func breach_text(_count: int, damage: int) -> String:
	return "−%d PV" % damage

static func breach_group(count: int) -> String:
	return "" if count <= 1 else "×%d" % count

## Largeur de la bulle : écu et perte (48 px de marges), puis pour un groupe 31 px autour du pictogramme et 10 px après « ×N » en 14 px.
const BREACH_GROUP_ICON := preload("res://assets/ui/icons/ennemis_24.png")
const BREACH_GROUP_INKS: Array[Color] = [Color("e1dbcd"),Color("eddfd6")] # pictogramme, nombre
static func breach_width(face: Font, count: int, damage: int) -> float:
	var loss: float = ceilf(face.get_string_size(breach_text(count,damage),HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)
	var group: String = breach_group(count)
	return loss+48.0 if group.is_empty() else 36.0+loss+31.0+ceilf(face.get_string_size(group,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x)+10.0

## Partie droite d'une bulle de groupe dont le coin est `corner` : filet 8 px après la perte, pictogramme 18 × 18, « ×N » ; vide pour une seule arrivée.
static func breach_group_layout(face: Font, count: int, damage: int, corner: Vector2) -> Dictionary:
	var group: String = breach_group(count)
	if group.is_empty(): return {}
	var split: Vector2 = corner+Vector2(44.0+ceilf(face.get_string_size(breach_text(count,damage),HORIZONTAL_ALIGNMENT_LEFT,-1,15).x),0)
	return {"line":[split+Vector2(0,6),split+Vector2(0,24)],"icon":Rect2(split+Vector2(5,6),Vector2(18,18)),"text":group,"text_at":split+Vector2(24,20)}

## Place de la bulle (v0.293, dessin 86ab4ed6 de Codex, accepté par le porteur le 1er décembre 2026) : choisie à son apparition parmi sept décalages, la première qui ne couvre aucune barre
## d'ennemi, ou la moins couvrante ; elle ne bouge plus ensuite, et sa pointe vise toujours la forteresse.
const BREACH_SHIFTS: Array[float] = [0.0,16.0,-16.0,32.0,-32.0,48.0,-48.0]
const BREACH_TIP_MARGIN := 12.0
static func breach_shift(center: Vector2, width: float, top: float, bars: Array[Rect2]) -> float:
	var best: float = 0.0;var smallest: float = INF
	for shift in BREACH_SHIFTS:
		var box := Rect2(Vector2(clampf(center.x-width*0.5+shift,330.0,1256.0-width),top),Vector2(width,30))
		if shift != 0.0 and (center.x < box.position.x+BREACH_TIP_MARGIN or center.x > box.end.x-BREACH_TIP_MARGIN): continue
		var covered: float = 0.0
		for bar in bars: covered += box.grow(3.0).intersection(bar).get_area()
		if covered < smallest: smallest = covered;best = shift
		if covered <= 0.0: break
	return best

func _draw_breach_feedback() -> void:
	var area: Rect2 = castle_bounds()
	var center: Vector2 = castle_center()
	# Cartouche à l'écu fendu (v0.280, dessin de Codex validé) : pointe vers la forteresse, teintes renforcées quand l'arrivée est fatale.
	var fatal: bool = model.fortress_hp <= 0
	var text: String = breach_text(breach_feedback.count,breach_feedback.damage)
	var width: float = breach_width(font,breach_feedback.count,breach_feedback.damage)
	if is_nan(_breach_shift): _breach_shift = breach_shift(center,width,area.position.y-36,_enemy_bars)
	var box := Rect2(Vector2(clampf(center.x-width/2.0+_breach_shift,330.0,1256.0-width),area.position.y-36),Vector2(width,30))
	var accent := Color("ed8b77") if fatal else Color("dda18f")
	var style := StyleBoxFlat.new()
	style.bg_color = Color("34201f") if fatal else Color("28241f")
	style.border_color = accent
	style.set_border_width_all(1);style.set_corner_radius_all(6)
	var tip := Vector2(clampf(center.x,box.position.x+12.0,box.end.x-12.0),box.end.y-1.0)
	draw_colored_polygon(PackedVector2Array([tip+Vector2(-6,0),tip+Vector2(6,0),tip+Vector2(0,6)]),accent)
	draw_colored_polygon(PackedVector2Array([tip+Vector2(-4,0),tip+Vector2(4,0),tip+Vector2(0,4)]),style.bg_color)
	draw_style_box(style,box)
	var icon: Vector2 = box.position+Vector2(15,15)
	draw_colored_polygon(PackedVector2Array([icon+Vector2(-7,-7),icon+Vector2(7,-7),icon+Vector2(7,2),icon+Vector2(0,8),icon+Vector2(-7,2)]),accent)
	draw_polyline(PackedVector2Array([icon+Vector2(2,-6),icon+Vector2(-2,-1),icon+Vector2(1,0),icon+Vector2(-1,5)]),style.bg_color,1.75,true)
	draw_line(box.position+Vector2(28,6),box.position+Vector2(28,24),Color(accent,0.32),1.0,true)
	draw_string(font,box.position+Vector2(36,21),text,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("f6dbcd"))
	# Groupe (v0.320) : filet, pictogramme des ennemis en 18 px et « ×N » en 14 px, après la perte.
	var group: Dictionary = breach_group_layout(font,breach_feedback.count,breach_feedback.damage,box.position)
	if group.is_empty(): return
	draw_line(group.line[0],group.line[1],Color(accent,0.32),1.0,true)
	draw_texture_rect(BREACH_GROUP_ICON,group.icon,false,BREACH_GROUP_INKS[0])
	draw_string(font,group.text_at,group.text,HORIZONTAL_ALIGNMENT_LEFT,-1,14,BREACH_GROUP_INKS[1])

## Repères de l'ennemi inspecté (v0.280, dessins de Codex validés), par-dessus les acteurs : chevron doré sur sa barre, bouclier bleu à côté de la barre de la Tortue gardienne qui le protège.
const GUARDIAN_SHIELD: Array[Vector2] = [Vector2(-5,-15),Vector2(0,-17),Vector2(5,-15),Vector2(4,-10),Vector2(0,-6),Vector2(-4,-10)]
func _draw_inspection_marks(inspected_bar: Vector2, guardian_bar: Vector2) -> void:
	if guardian_bar.is_finite():
		var anchor: Vector2 = guardian_bar+Vector2(20,14)
		var shield := PackedVector2Array()
		for point in GUARDIAN_SHIELD: shield.append(anchor+point)
		draw_colored_polygon(shield,Color("bde4e9"))
		shield.append(shield[0])
		draw_polyline(shield,Color("172b33"),2.0,true)
		draw_line(anchor+Vector2(0,-14),anchor+Vector2(0,-9),Color("467482"),1.5,true)
	if inspected_bar.is_finite():
		var chevron := PackedVector2Array([inspected_bar+Vector2(-5,-8),inspected_bar+Vector2(0,-3),inspected_bar+Vector2(5,-8)])
		draw_polyline(chevron,Color("172320"),4.0,true)
		draw_polyline(chevron,Color("f3d98f"),2.0,true)

const UNIT_INK := Color("192a2b")
const ATTACK_POSE_DURATION := 0.26
const ERUPTION_EFFECT_ID := "effect.eruption"
const REGEN_EFFECT_ID := "effect.regeneration"
const STORM_EFFECT_ID := "effect.sandstorm"
const HEADWINDS_EFFECT_ID := "effect.headwinds"
## Repères d'effets de la boutique (Codex, 14 novembre 2026) : dimensions d'affichage de la fiche `design/Visuels_Effets_Boutique.md`.
const FX_SLOW := preload("res://assets/effects/shop/slow.png")
const FX_MARK := preload("res://assets/effects/shop/mark.png")
const FX_LOOT := preload("res://assets/effects/shop/loot.png")
const FX_VOLATILE := preload("res://assets/effects/shop/volatile.png")
const FX_AURA := preload("res://assets/effects/shop/aura.png")
## Aura du Paladin du Rempart (lot Codex 7e9cd365, validé par le porteur le 29 novembre 2026) : repère doré sous le Paladin, repère bleu sous les alliés qu'il renforce, et rayon en pointillés
## quand il est sélectionné. Images à leur taille native. Les autres auras gardent leur repère commun.
const PALADIN_AURA_SOURCE := preload("res://assets/effects/paladin/aura_paladin_source.png")
const PALADIN_AURA_ALLY := preload("res://assets/effects/paladin/aura_paladin_allie.png")
const PALADIN_AURA_SOURCE_AT := Vector2(-21,-10)
const PALADIN_AURA_ALLY_AT := Vector2(-16,-8)
const FX_BURST := preload("res://assets/effects/shop/volatile_burst.png")
const FX_BADGE_SIZE := Vector2(22,22) # lisibilité (v0.223) : 16 px était trop petit dans une grosse bataille
const FX_BADGE_SPACING := 26.0
const FX_BADGE_COLORS: Dictionary = {"mark":Color(1.0,0.45,0.62),"loot":Color(1.0,0.82,0.3),"volatile":Color(1.0,0.55,0.15)}
const FX_BURST_DURATION := 0.45
const ROCKFALL_EFFECT_ID := "effect.rockfall"
const SEAMIST_EFFECT_ID := "effect.seamist"
# Recul horizontal, inclinaison en radians, élévation : habillage des tirs résolus.
const ATTACK_MOTIONS: Array[Vector3] = [
	Vector3(2.8,-0.035,0.0), # Archer : traction et petit recul.
	Vector3(4.0,-0.025,0.0), # Arbalétrier : recul plus sec.
	Vector3(0.8,0.015,2.5), # Mage : légère élévation de l'incantation.
	Vector3(2.0,0.070,1.0), # Troll : engagement du corps dans le lancer.
	Vector3(1.6,0.055,2.0), # Sapeur : lancer avec petit bond.
	Vector3(0.8,-0.025,2.5), # Chaman : élévation et bascule du totem.
]

# Animation issue des tirs réels, dans le temps simulé. Aucune horloge ni RNG de jeu modifiée.
static func attack_pulse(age: float) -> float:
	if age < 0.0 or age >= ATTACK_POSE_DURATION: return 0.0
	return sin(PI * age / ATTACK_POSE_DURATION)

## Chemins de toutes les routes de la carte (le chemin unique en repli).
func _all_route_points() -> Array:
	var result: Array = []
	if model == null: return result
	if model.routes.is_empty(): result.append(model.path_points)
	else:
		for route in model.routes: result.append(route.path_points)
	return result

## Côté (-1 gauche, +1 droite, 0 si indéterminé) vers lequel un défenseur placé en `slot_point` fait face par défaut : le point le plus proche
## de la route, cherché sur chaque tronçon de chaque route en coordonnées du plateau, puis comparé à l'écran. Les égalités gardent l'ordre de la carte.
static func road_facing(slot_point: Vector2, routes: Array) -> float:
	var best_point: Vector2 = road_point(slot_point,routes)
	if best_point == slot_point and routes.is_empty(): return 0.0
	var dx: float = project(best_point).x-project(slot_point).x
	if absf(dx) < 0.01: return 0.0
	return -1.0 if dx < 0.0 else 1.0

## Point de route le plus proche de `slot_point` (le point lui-même si aucune route).
static func road_point(slot_point: Vector2, routes: Array) -> Vector2:
	var best_distance: float = INF
	var best_point: Vector2 = slot_point
	for points in routes:
		for index in range(points.size()-1):
			var start: Vector2 = points[index]
			var segment: Vector2 = points[index+1]-start
			var length_squared: float = segment.length_squared()
			var along: float = 0.0 if length_squared <= 0.0 else clampf((slot_point-start).dot(segment)/length_squared,0.0,1.0)
			var nearest: Vector2 = start+segment*along
			var distance: float = slot_point.distance_squared_to(nearest)
			if distance < best_distance-0.000001:
				best_distance = distance;best_point = nearest
	return best_point

func defender_pose(slot: int) -> Dictionary:
	var pose: Dictionary = {"pulse":0.0,"direction":1.0}
	if model == null or slot < 0 or slot >= model.defenders.size(): return pose
	var defender: Dictionary = model.defenders[slot]
	# Garde par défaut (décision du porteur, 15 novembre 2026) : face au tronçon de route le plus proche, au placement et entre les vagues.
	# Pendant la vague, la direction de la dernière cible garde la priorité.
	var road: float = road_facing(model.slots[slot],_all_route_points())
	if road != 0.0: pose.direction = road
	if defender.has("last_target_position") and (model.active or road == 0.0):
		pose.direction = shot_facing({"from": model.slots[slot], "to": defender.last_target_position})
	if int(defender.get("type",-1)) == STONE_TYPE:
		# Catapulte : vue de garde selon la dernière cible, sinon le point de route le plus proche.
		var watched: Vector2 = road_point(model.slots[slot],_all_route_points())
		if defender.has("last_target_position") and (model.active or road == 0.0): watched = defender.last_target_position
		pose.idle_variant = "idle"+catapult_view(model.slots[slot],watched)
	var event: Dictionary = _defender_events.get(slot,{})
	if not event.is_empty():
		pose[str(event.kind)+"_age"] = Time.get_ticks_msec()/1000.0-float(event.start)
	if not model.active: return pose
	var eruption: Dictionary = model.eruption_status()
	if not eruption.is_empty() and eruption.state == "active" and eruption.slot == slot:
		pose.disabled = true
		pose.disabled_age = float(model.affix_of("eruptions").duration)-float(eruption.remaining)
	var warlord: bool = int(defender.get("type",-1)) == WARLORD_TYPE
	var cry: float = warlord_cry_age(slot)
	if cry >= 0.0:
		pose.cry_age = cry
		if cry >= WARLORD_CRY: pose.guard_age = cry-WARLORD_CRY
	# Garder le côté du dernier tir de cet emplacement après la fin du mouvement.
	for index in range(model.shots.size()-1,-1,-1):
		var shot: Dictionary = with_arm(model.shots[index])
		var age: float = model.elapsed-shot.time
		if shot.slot != slot or age < 0.0: continue
		pose.pulse = attack_pulse(age)
		pose.attack_age = age
		if warlord and age >= WARLORD_STRIKE: pose.guard_age = minf(age-WARLORD_STRIKE,float(pose.get("guard_age",INF)))
		pose.direction = shot_facing(shot)
		if int(shot.get("type",-1)) in TILTED_TYPES: pose.attack_variant = tilted_variant(shot)
		if int(shot.get("type",-1)) == SPEARMAN_TYPE: pose.attack_variant = spear_variant(shot)
		if int(shot.get("type",-1)) == PALADIN_TYPE: pose.attack_variant = paladin_variant(shot)
		if int(shot.get("type",-1)) == DOUBLE_THROWER_TYPE: pose.attack_variant = double_variant(shot)
		if int(shot.get("type",-1)) == STONE_TYPE:
			var view: String = catapult_view(shot.from,shot.to)
			pose.attack_variant = "attack"+view
			pose.idle_variant = "idle"+view
		if shot.get("type", -1) == 0:
			pose.archer_stage = AllianceArt.archer_shot_stage(age, defender.ready_at-shot.time)
		elif shot.get("type", -1) == 1:
			pose.crossbow_reload = age >= ATTACK_POSE_DURATION and age < minf(0.72, (defender.ready_at-shot.time)*0.8)
		elif shot.get("type", -1) == 2 and age < ATTACK_POSE_DURATION:
			pose.staff_flash = 1.0-smoothstep(0.0, ATTACK_POSE_DURATION, age)
		break
	return pose

static func attack_transform(type: int, pose: Dictionary) -> Transform2D:
	type = Model.family(type)
	var pulse: float = clampf(pose.get("pulse",0.0),0.0,1.0)
	var direction: float = pose.get("direction",1.0)
	var motion: Vector3 = ATTACK_MOTIONS[type]
	return Transform2D(motion.y*pulse*direction,Vector2(direction,1.0),0.0,Vector2(-direction*motion.x*pulse,-motion.z*pulse))

func _unit_shape(points: Array[Vector2], color: Color, width: float = 1.5) -> void:
	var contour := PackedVector2Array(points)
	draw_colored_polygon(contour,color)
	contour.append(contour[0])
	draw_polyline(contour,UNIT_INK,width,true)

func _unit_disk(center: Vector2, radius: float, color: Color) -> void:
	draw_circle(center,radius,UNIT_INK,true,-1,true)
	draw_circle(center,radius-1.2,color,true,-1,true)

func _unit_stroke(from: Vector2, to: Vector2, color: Color, width: float = 3.0) -> void:
	draw_line(from,to,UNIT_INK,width+2.0,true)
	draw_line(from,to,color,width,true)

func _unit_face(skin: Color, wide: float, y: float, tusks: bool = false) -> void:
	_unit_disk(Vector2(0,y),wide,skin)
	draw_line(Vector2(-3,y-1),Vector2(-1,y-1),UNIT_INK,1.5,true)
	draw_line(Vector2(2,y-1),Vector2(4,y-1),UNIT_INK,1.5,true)
	if tusks:
		for side in [-1,1]:
			_unit_shape([Vector2(side*4,y+5),Vector2(side*5,y),Vector2(side*2,y+4)],Color("fff0c9"),0.8)

static func ghost_alpha(ghost: Dictionary) -> float:
	return 0.52 if ghost.available else 0.34

## Anneau de l'aperçu d'achat, à plat.
func _draw_purchase_ring(ghost: Dictionary) -> void:
	if not defender_art(ghost.type).TEXTURES.has(ghost.type): return
	draw_set_transform(ghost.point+Vector2(0,2),0,Vector2(1,0.45))
	draw_arc(Vector2.ZERO,13,0,TAU,32,Color(Color("8bd5e6"),ghost_alpha(ghost)),1.5,true)
	draw_set_transform(Vector2.ZERO)

func _draw_purchase_ghost(ghost: Dictionary) -> void:
	var art = defender_art(ghost.type)
	if not art.TEXTURES.has(ghost.type): return
	var alpha: float = ghost_alpha(ghost)
	draw_set_transform(ghost.point)
	draw_texture_rect_region(art.TEXTURES[ghost.type],art.destination(ghost.type),art.FRAMES[ghost.type].source,Color(0.76,0.97,1.0,alpha))
	draw_set_transform(Vector2.ZERO)

func _draw_defender(center: Vector2, type: int, level: int = 1, branch: int = -1, pose: Dictionary = {}) -> void:
	var art = defender_art(type)
	if not art.TEXTURES.has(type): return
	_draw_illustrated_defender(center,type,pose,art)
	_draw_level_badge(center,level,branch)

func _draw_illustrated_defender(center: Vector2, type: int, pose: Dictionary, art: GDScript) -> void:
	var sheet_id: String = SheetAnimations.defender_id(type)
	var sheet: Dictionary = SheetAnimations.spec_for(sheet_id)
	if not sheet.is_empty() and SheetAnimations.defender_state(sheet,pose) != "":
		_draw_sheet_defender(center,sheet_id,sheet,pose)
		return
	var transform: Transform2D = attack_transform(type,pose)
	transform.origin += center
	draw_set_transform_matrix(transform)
	var texture: Texture2D = AllianceArt.ARCHER_SHOT_TEXTURES[pose.get("archer_stage", 0)] if type == 0 else art.TEXTURES[type]
	if type == 1 and pose.get("crossbow_reload", false):
		texture = AllianceArt.CROSSBOW_RELOAD_TEXTURE
	draw_texture_rect_region(texture,art.destination(type),art.FRAMES[type].source)
	var flash: float = pose.get("staff_flash", 0.0)
	if flash > 0.0:
		var crystal: Vector2 = art.MUZZLES[type]
		draw_circle(crystal, 7.0+3.0*(1.0-flash), Color(0.40,0.87,1.0,0.24*flash), true, -1.0, true)
		draw_circle(crystal, 3.0, Color(0.86,0.98,1.0,0.8*flash), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)

## Défenseur animé par planche : désactivé (Éruptions), tir en cours, sinon repos. Côté de tir par miroir.
func _draw_sheet_defender(center: Vector2, id: String, spec: Dictionary, pose: Dictionary) -> void:
	var state: String = SheetAnimations.defender_state(spec,pose)
	var anim: Dictionary = spec.animations[state]
	var texture: Texture2D = SheetAnimations.texture_for(id,anim)
	if texture == null: return
	var side: float = float(pose.get("direction",1.0))*SheetAnimations.base_facing(spec)
	draw_set_transform(center,0.0,Vector2(side,1.0))
	var age: float = float(pose.get("attack_age" if state.begins_with("attack") else state+"_age",0.0))
	var cycle: float = SheetAnimations.phase(anim,0.0,float(pose.get("guard_age",_ambient_clock())),age)
	var region: Rect2 = SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,cycle))
	draw_texture_rect_region(texture,SheetAnimations.destination(spec,anim),region)
	draw_set_transform(Vector2.ZERO)

## Anneaux de niveau (v0.307) : posés au retour visible sur le plateau, ils vieillissent en temps réel comme les autres signaux et s'effacent après 0,8 s.
func ring_levels(slots: Array) -> void:
	for slot in slots: level_rings[int(slot)] = 0.0
	queue_redraw()

func _draw_level_ring(badge: Vector2, age: float) -> void:
	WaveCues.draw_level_ring(self,badge,age)

func _age_level_rings(delta: float) -> void:
	if level_rings.is_empty(): return
	for slot in level_rings.keys():
		level_rings[slot] = float(level_rings[slot])+maxf(0.0,delta)
		if float(level_rings[slot]) >= WaveCues.RING_DURATION: level_rings.erase(slot)
	queue_redraw()

## Compare les défenseurs du modèle à ceux vus à l'image précédente pour déclencher achat, passage de niveau et revente.
func _track_defenders() -> void:
	if model == null:
		_seen_model = null;_seen_defenders.clear();_defender_events.clear();_sold_ghosts.clear()
		return
	var now: float = Time.get_ticks_msec()/1000.0
	var current_state: Array[Dictionary] = []
	for slot in range(model.defenders.size()):
		var defender: Dictionary = model.defenders[slot]
		current_state.append({} if defender.is_empty() else {"type":defender.type,"level":defender.get("level",1),"branch":defender.get("branch",-1)})
	# Nouveau modèle, ou retour à l'état initial : on adopte l'état sans animer.
	if _seen_model != model or model.action_history.is_empty():
		_seen_model = model;_seen_defenders = current_state;_defender_events.clear();_sold_ghosts.clear()
		return
	for slot in range(current_state.size()):
		var before: Dictionary = _seen_defenders[slot] if slot < _seen_defenders.size() else {}
		var after: Dictionary = current_state[slot]
		if after.is_empty():
			if not before.is_empty():
				_sold_ghosts.append({"type":before.type,"slot":slot,"start":now})
			_defender_events.erase(slot)
		elif before.is_empty() or before.type != after.type:
			_defender_events[slot] = {"kind":"buy","start":now}
		elif int(after.level) > int(before.level):
			_defender_events[slot] = {"kind":"level_up","start":now}
	_seen_defenders = current_state
	_sold_ghosts = _sold_ghosts.filter(func(ghost: Dictionary) -> bool: return now-float(ghost.start) < 4.0)
	for slot in _defender_events.keys():
		if now-float(_defender_events[slot].start) > 4.0: _defender_events.erase(slot)

## Vrai tant qu'une animation par planche exige un redessin continu (repos, achat, revente, niveau).
func _sheet_animation_running() -> bool:
	if model == null: return false
	for affix in [model.combat_affix,model.recalled_affix]:
		if affix.get("id","") in ["headwinds","sandstorm","rockfall","seamist","flood","miasma","alarm","updraft","souldrain"]: return true
	if not _sold_ghosts.is_empty(): return true
	for defender in model.defenders:
		if not defender.is_empty() and not SheetAnimations.spec_for(SheetAnimations.defender_id(int(defender.type))).is_empty(): return true
	return false

## Pastille de niveau : à droite des pieds, sauf si la forteresse, plus proche, la cache ; elle passe alors à gauche, ou à hauteur d'épaule (v0.287, habillage de prototype à confirmer).
## Quand les trois places touchent la forteresse, la pastille passe à hauteur du socle, à droite, si elle y est dégagée à 12 px (v0.293, dessin 6ef37219 de Codex, accepté par le porteur le 1er décembre 2026).
const BADGE_SPOTS: Array[Vector2] = [Vector2(16,6),Vector2(-16,6),Vector2(-20,-14)]
const BADGE_FAR_SPOT := Vector2(35,0)
const BADGE_CLEARANCE := 12.0
## Silhouette simplifiée de la forteresse (tour de gauche, donjon, souverain), autour de son centre : commune aux deux factions.
const FORTRESS_OUTLINE: Array = [
	[Vector2(-50,-42),Vector2(-43,-52),Vector2(-38,-61),Vector2(-34,-58),Vector2(-24,-50),Vector2(-24,20),Vector2(-50,20)],
	[Vector2(-27,-55),Vector2(-20,-66),Vector2(20,-66),Vector2(32,-58),Vector2(54,-40),Vector2(54,23),Vector2(-27,23)],
	[Vector2(-10,-62),Vector2(-10,-84),Vector2(0,-90),Vector2(10,-84),Vector2(10,-62)]]

static func behind_fortress(point: Vector2) -> bool:
	for sample in [Vector2.ZERO,Vector2(6,0),Vector2(-6,0),Vector2(0,6),Vector2(0,-6)]:
		for shape in FORTRESS_OUTLINE:
			if Geometry2D.is_point_in_polygon(point+sample,PackedVector2Array(shape)): return true
	return false

static func near_fortress(point: Vector2, radius: float) -> bool:
	for step in range(24):
		for shape in FORTRESS_OUTLINE:
			if Geometry2D.is_point_in_polygon(point+Vector2.from_angle(TAU*step/24.0)*radius,PackedVector2Array(shape)): return true
	return behind_fortress(point)

static func level_badge_spot(center: Vector2, anchor: Vector2, shift: Vector2 = FORTRESS_SHIFTS.east) -> Vector2:
	var castle: Vector2 = fortress_center(anchor,shift)
	if center.y >= castle.y: return BADGE_SPOTS[0]
	for spot in BADGE_SPOTS:
		if not behind_fortress(center+spot-castle): return spot
	return BADGE_SPOTS[0] if near_fortress(center+BADGE_FAR_SPOT-castle,BADGE_CLEARANCE) else BADGE_FAR_SPOT

func _draw_level_badge(center: Vector2, level: int, branch: int) -> void:
	if level > 1:
		var badge: Vector2 = center + level_badge_spot(center,project(_map_path()[-1]),castle_shift())
		_unit_disk(badge,11 if level == 4 else 9,Color("7b6c41") if level == 4 else Color("304d42"))
		var badge_text: String = str(level) + ("A" if branch == 0 else "B") if level == 4 else str(level)
		draw_string(font,badge+Vector2(-7 if level == 4 else -3,4),badge_text,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("efe0b8"))


## Arbre fixe de la carte : pièce dessinée du Gué, ou dessin vectoriel.
func _draw_fixed_tree(definition: Dictionary, index: int) -> void:
	var pine: Dictionary = DecorArt.ford_tree(str(definition.get("id","")),index)
	if pine.is_empty(): _draw_tree(project(definition.trees[index]))
	else: _draw_scaled_piece(project(definition.trees[index]),pine)

func _draw_tree(center: Vector2) -> void:
	draw_circle(center + Vector2(0, 3), 10, Color(0, 0, 0, 0.1))
	draw_line(center, center + Vector2(0, -22), Color("80755a"), 3)
	for crown in [[14.0,-8.0,-31.0],[11.0,-18.0,-39.0],[7.5,-28.0,-45.0]]:
		var left: Vector2 = center+Vector2(-crown[0],crown[1])
		var right: Vector2 = center+Vector2(crown[0],crown[1])
		var tip: Vector2 = center+Vector2(0,crown[2])
		draw_colored_polygon(PackedVector2Array([left,tip,right]),Color("2b5140"))
		draw_colored_polygon(PackedVector2Array([tip,right,center+Vector2(0,crown[1])]),Color("496e50"))

static func fortress_style(faction: int) -> Dictionary:
	if faction == 1:
		return {"faction":1,"wall":Color("956746"),"shade":Color("624c3c"),"roof":Color("a63f31"),"flag":Color("bd4936"),"trim":Color("c5bda7")}
	return {"faction":0,"wall":Color("c2c8b6"),"shade":Color("84958a"),"roof":Color("356582"),"flag":Color("376b99"),"trim":Color("d9b968")}

## Forteresse dans le prolongement du chemin : décalage de son centre selon le côté donné par la carte (`fortress_side`). « east » : cour allongée, pour dégager les
## placements des nouvelles silhouettes. Vers le haut de l'écran, elle reste plus près de la route pour ne pas cacher ce qui passe derrière.
const FORTRESS_SHIFTS: Dictionary = {"east":Vector2(68,26),"south":Vector2(-68,26),"north":Vector2(54,-21),"west":Vector2(-54,-21)}
static func fortress_shift(definition: Dictionary) -> Vector2:
	return FORTRESS_SHIFTS[str(definition.get("fortress_side","east"))]

static func fortress_center(anchor: Vector2, shift: Vector2 = FORTRESS_SHIFTS.east) -> Vector2:
	return anchor+shift

static func fortress_bounds(anchor: Vector2, shift: Vector2 = FORTRESS_SHIFTS.east) -> Rect2:
	return Rect2(fortress_center(anchor,shift)+Vector2(-50,-101),Vector2(106,124))

## Centre et cadre de la forteresse de la carte affichée.
func castle_shift() -> Vector2:
	return fortress_shift(model.map_definition if model != null else {})
func castle_center() -> Vector2:
	return fortress_center(project(_map_path()[-1]),castle_shift())
func castle_bounds() -> Rect2:
	return fortress_bounds(project(_map_path()[-1]),castle_shift())

static func fortress_condition(hp: int, maximum: int) -> int:
	if hp <= 0: return 3
	if maximum <= 0: return 0
	var ratio: float = float(hp)/maximum
	return 2 if ratio <= 0.25 else 1 if ratio <= 0.5 else 0

## Jauge au pied de la forteresse (v0.293, dessin 151a309b de Codex, accepté par le porteur le 1er décembre 2026), à la place de son libellé : absente à pleine santé, elle montre la part de PV
## restante, aux seuils de l'aspect du bâtiment. Les PV exacts restent dans le panneau.
const FORTRESS_GAUGE_SIZE := Vector2(70,8)
const FORTRESS_GAUGE_DROP := 27.0
const FORTRESS_GAUGE_INK := Color("111b1b")
const FORTRESS_GAUGE_GROUND := Color("28312e")
const FORTRESS_GAUGE_FILLS: Array[Color] = [Color("c8d08c"),Color("e2be78"),Color("ef8c7c"),Color("ef8c7c")] # selon `fortress_condition`
const FORTRESS_GAUGE_EDGES: Array[Color] = [Color("73755b"),Color("73755b"),Color("a56459"),Color("a56459")]
static func fortress_gauge_area(anchor: Vector2, shift: Vector2 = FORTRESS_SHIFTS.east) -> Rect2:
	return Rect2(fortress_center(anchor,shift)+Vector2(-FORTRESS_GAUGE_SIZE.x*0.5,FORTRESS_GAUGE_DROP),FORTRESS_GAUGE_SIZE)

## Largeur remplie, au pixel : 2 px au moins tant qu'il reste un PV.
static func fortress_gauge_fill(hp: int, maximum: int) -> float:
	var room: float = FORTRESS_GAUGE_SIZE.x-2.0
	return 0.0 if hp <= 0 or maximum <= 0 else clampf(roundf(room*hp/maximum),2.0,room)

## Repères du plateau au-dessus des unités (v0.288, décision du porteur du 1er décembre 2026 : « Oui, passe-les ») : la jauge de la forteresse.
## Les repères de combat (écus, inspection, vol d'or, bandeaux) restent par-dessus.
func fortress_gauge_visible() -> bool:
	return model != null and model.fortress_hp < model.max_hp

func _draw_board_captions() -> void:
	if not fortress_gauge_visible(): return
	var condition: int = fortress_condition(model.fortress_hp,model.max_hp)
	var area: Rect2 = fortress_gauge_area(project(_map_path()[-1]),castle_shift())
	draw_rect(area.grow(1.0),FORTRESS_GAUGE_INK)
	draw_rect(area,FORTRESS_GAUGE_EDGES[condition])
	var inner: Rect2 = area.grow(-1.0)
	draw_rect(inner,FORTRESS_GAUGE_GROUND)
	draw_rect(Rect2(inner.position,Vector2(fortress_gauge_fill(model.fortress_hp,model.max_hp),inner.size.y)),FORTRESS_GAUGE_FILLS[condition])
	for part in [0.25,0.5]: draw_rect(Rect2(inner.position+Vector2(inner.size.x*part-1.0,0),Vector2(1,inner.size.y)),Color(FORTRESS_GAUGE_INK,0.7))

## Cour de la forteresse : à plat, sous les volumes.
func _draw_fortress_yard(anchor: Vector2) -> void:
	var terrain: Dictionary = _terrain_board.shown
	var shift: Vector2 = castle_shift()
	draw_set_transform(anchor,0.0,Vector2(signf(shift.x),signf(shift.y))) # la cour part vers la forteresse, de quelque côté qu'elle soit
	if terrain.has("yard"): draw_texture_rect(terrain.yard,terrain.yard_rect,false) # Cour dallée dessinée par Codex.
	else: draw_colored_polygon(PackedVector2Array([Vector2(-12,0),Vector2(36,-5),Vector2(111,29),Vector2(68,49)]),Color("576650"))
	draw_set_transform(Vector2.ZERO)

## Bâtiment, dégâts, souverain et drapeau, à l'appui du bâtiment (`fortress_center`).
func _draw_fortress(anchor: Vector2) -> void:
	var center: Vector2 = fortress_center(anchor,castle_shift())
	var faction: int = FortressArt.side(model.faction if model != null else 0)
	var style: Dictionary = fortress_style(faction)
	var condition: int = fortress_condition(model.fortress_hp,model.max_hp) if model != null else 0
	var offset: Vector2 = FortressArt.shake(royal_hurt_age)
	var body: Rect2 = FortressArt.building_rect(faction)
	body.position += center+offset
	var brightness: float = 1.0-condition*0.13
	if royal_hurt_age < 0.15: brightness += 0.22*(1.0-royal_hurt_age/0.15)
	draw_texture_rect_region(FortressArt.BUILDINGS[faction],body,FortressArt.SOURCES[faction],Color(brightness,brightness,brightness,1))
	var damage: Texture2D = FortressArt.damage_overlay(faction,condition) # Remplace la fissure générique (v0.241).
	if damage != null: draw_texture_rect(damage,body,false,Color(brightness,brightness,brightness,1))
	if condition >= 2:
		for index in range(3):
			var t: float = fmod(flag_phase/TAU+float(index)/3.0,1.0)
			draw_circle(center+Vector2(-12+index*11+sin(t*TAU)*2,-45-t*22),3+3*t,Color(Color("6d7167"),0.28*(1-t)))
	var hp: int = model.fortress_hp if model != null else 20
	var pose: int = FortressArt.king_pose(hp,royal_hurt_age,royal_rally_age)
	var king_center: Vector2 = center+offset+FortressArt.king_anchor(faction)
	var royal: Transform2D = FortressArt.king_transform(pose,flag_phase,royal_hurt_age)
	royal.origin += king_center
	draw_set_transform_matrix(royal)
	draw_texture_rect_region(FortressArt.KINGS[faction],FortressArt.king_rect(faction,pose),FortressArt.KING_FRAMES[faction][pose].source)
	draw_set_transform(Vector2.ZERO)
	# Bannière décalée : elle ne traverse ni le visage ni la couronne du souverain.
	var pole: Vector2 = center+Vector2(34,-25 if condition == 3 else -94)
	draw_line(center+Vector2(34,-10 if condition == 3 else -45),pole,style.trim,1.8,true)
	var flutter: float = sin(flag_phase)*1.5
	draw_colored_polygon(PackedVector2Array([pole+Vector2(1,0),pole+Vector2(19,3+flutter),pole+Vector2(17,13+flutter),pole+Vector2(1,11)]),style.flag)

static func _enemy_scale(enemy: Dictionary) -> float:
	var scale: float = [0.7, 1.0, 0.85, 1.2, 1.0, 1.5, 1.3, 1.7, 1.4, 1.1, 1.6, 0.8, 1.1, 1.05, 1.45, 0.55, 1.0, 0.85, 1.0][enemy.get("type", 1)]
	return scale*Model.Champions.COLOSSUS_SCALE if Model.Champions.has_trait(enemy,"colossus") else scale

static func enemy_color(type: int) -> Color:
	return [Color("789263"), Color("b45f4c"), Color("c6a16a"), Color("9e6659"), Color("967556"), Color("838e85"), Color("9777a6"), Color("aca384"),Color("91ab72"),Color("5f9aa0"),Color("b8a05c"),Color("8fb4d8"),Color("8a7f9c"),Color("c9cfe0"),Color("d9683a"),Color("f09a35"),Color("e3c25c"),Color("7a6d80"),Color("d85c52")][type]

func _draw_pillager(center: Vector2, enemy: Dictionary, hit_strength: float = 0.0, pose: Dictionary = {}) -> void:
	var id: String = enemy_art_id(enemy,model.faction)
	var scale: float = _enemy_scale(enemy)
	var sheet_walk: bool = SheetAnimations.has_animation(id,"walk")
	var route_points: Array[Vector2] = model.enemy_route_points(enemy)
	var motion := EnemyWalkArt.path_motion(display_distance(enemy), route_points, AXIS)
	var jump: Dictionary = updraft_event(enemy)
	if not jump.is_empty(): # bond : la foulée est tenue au décollage et rejoint celle du trajet à l'atterrissage
		var planted := EnemyWalkArt.path_motion(float(jump.from_distance),route_points,AXIS)
		motion.travel = lerpf(float(planted.travel),float(motion.travel),smoothstep(UPDRAFT_WALK_RETURN,UPDRAFT_HOP,model.elapsed-float(jump.time)))
	var facing := route_facing(motion.direction)
	draw_set_transform(center,0.0,Vector2.ONE*scale)
	for curse in model.curses:
		if curse.enemy_id != enemy.id or not curse_ring_visible(curse): continue
		if curse_source_type(curse) in FIRE_CURSE_TYPES:
			_draw_burning(model.elapsed+float(enemy.id)*0.37) # brûlure : flammes sur la cible
			break
		draw_arc(Vector2(0,-13),19,0,TAU,24,Color("be83d3"),1.5,true)
		var mark := Vector2(0,-45)
		draw_colored_polygon(PackedVector2Array([mark+Vector2(0,-5),mark+Vector2(4,0),mark+Vector2(0,5),mark+Vector2(-4,0)]),Color("d6a1ef"))
		break
	if _ghost_alpha >= 1.0: _draw_regeneration_swirl(enemy)
	var body: Transform2D = enemy_body_transform(enemy,facing,pose,model.elapsed,model.active and not sheet_walk, motion.get("direction", Vector2.ZERO))
	if _ghost_squash != 1.0 or _ghost_stretch != 1.0: body = body.scaled_local(Vector2(_ghost_stretch,_ghost_squash))
	body.origin += center-Vector2(0,updraft_lift(enemy)) # l'ombre reste sur la route
	if sheet_walk and id in ROUTE_TILTED_WALKERS: body = route_tilted(body,motion.direction)
	draw_set_transform_matrix(body)
	if sheet_walk:
		_draw_sheet_walker(id,enemy,motion,scale,facing,body,hit_strength)
	else:
		draw_texture_rect_region(EnemyArt.TEXTURES[id],EnemyArt.destination(id),EnemyArt.FRAMES[id].source,_enemy_tint(hit_strength)*EnemyArt.placeholder_tint(id))
	if enemy.type == Model.Banks.GUARD_TYPE and model.active and _ghost_alpha >= 1.0:
		for index in range(model.protection_events.size()-1,-1,-1):
			var event: Dictionary = model.protection_events[index]
			var age: float = model.elapsed-event.time
			if age >= 0.4: break
			if age < 0.0 or event.get("guardian_id", -1) != enemy.id: continue
			var strength := 1.0-age/0.4
			var shell: Vector2 = GUARD_SHELL
			draw_circle(shell,11.0+5.0*(1.0-strength),Color(0.78,0.96,0.49,0.18*strength),true,-1,true)
			draw_arc(shell,10.0+4.0*(1.0-strength),PI,TAU,20,Color(0.86,1.0,0.62,0.90*strength),2.0,true)
			break
	draw_set_transform(Vector2.ZERO)

## Milieu de la carapace de la Tortue gardienne, centré sur l'appui dans ses quatre vues peintes : l'éclat de protection s'y dessine.
const GUARD_SHELL := Vector2(0,-15)

## Relève du Revenant (v0.242, signalé par Codex, lot 7cdfeaf) : le modèle le fait avancer pendant les 0,72 s de relève (règle inchangée), ce qui
## faisait glisser ses poses basses d'environ 20 px. L'affichage garde l'appui au point de chute pendant les poses basses (REVENANT_RISE_HOLD, 0,27 s),
## puis le raccorde progressivement à la position du modèle en avançant le long de la route (virages et orientation compris) jusqu'à la fin de la relève.
## Réglage de prototype à confirmer. Rendu seulement : les tirs et le survol gardent la position du modèle.
const REVENANT_RISE_HOLD := 0.27

static func rise_weight(age: float, hold: float, duration: float) -> float:
	if duration <= hold or age >= duration: return 1.0
	return smoothstep(hold,duration,age)

## Naissance des deux Braises d'un Golem (lot Codex f70b7100, validé par le porteur le 28 novembre 2026) : elles paraissent quand le Golem éclate à l'écran, donc à l'arrivée du projectile,
## s'écartent de 11 à 14 px de part et d'autre du sens de marche du Golem (lot aeb387ff, validé le 29 novembre 2026 : au virage, chacune suivait sa propre direction et elles partaient du
## même côté) avec une levée de 5 px, puis rejoignent leur position de combat en 0,38 s ; leurs jauges reviennent à 0,25 s. L'avance prise par le modèle pendant l'attente du
## projectile est rattrapée sur la même durée. Rendu seulement : position, vitesse et instant de naissance restent ceux du modèle.
const EMBER_BIRTH := 0.38
const EMBER_BIRTH_BAR := 0.25
const EMBER_SPREAD := Vector2(11.0,14.0)
const EMBER_OPEN := 0.12
const EMBER_HOLD := 0.24
const EMBER_LIFT := 5.0
const GOLEM_BURST_ID := "effect.magma_golem_burst"
const GOLEM_BURST_SCALE := 0.92
const GOLEM_FADE := 0.10

## Naissance en cours : âge visuel (négatif tant que le Golem n'a pas éclaté à l'écran), retard d'affichage et repère ; vide sinon.
func ember_birth(enemy: Dictionary) -> Dictionary:
	if model == null or not enemy.has("birth") or model.elapsed-float(enemy.spawn_time) > 2.0: return {}
	for index in range(model.elimination_events.size()-1,-1,-1):
		var event: Dictionary = model.elimination_events[index]
		if int(event.enemy_id) != int(enemy.birth.golem): continue
		var delay: float = landing_delay(event)
		var age: float = model.elapsed-float(event.time)-delay
		return {"age":age,"delay":delay,"index":int(enemy.birth.index),"distance":float(enemy.birth.distance),"fall":float(event.distance)} if age < EMBER_BIRTH else {}
	return {}

static func ember_spread(age: float) -> Vector2:
	if age < 0.0 or age >= EMBER_BIRTH: return Vector2.ZERO
	var t: float = age/EMBER_BIRTH
	var back: float = 1.0-smoothstep(0.4,1.0,t)
	return Vector2(lerpf(EMBER_SPREAD.x,EMBER_SPREAD.y,smoothstep(0.0,EMBER_OPEN,age))*(1.0-smoothstep(EMBER_HOLD,EMBER_BIRTH,age)),-EMBER_LIFT*sin(PI*minf(1.0,t*1.6))*back)

func ember_offset(enemy: Dictionary, birth: Dictionary) -> Vector2:
	if birth.is_empty(): return Vector2.ZERO
	var front: float = route_facing(EnemyWalkArt.path_motion(float(birth.fall),model.enemy_route_points(enemy),AXIS).direction)
	var spread: Vector2 = ember_spread(float(birth.age))
	return Vector2(spread.x*front*(1.0 if int(birth.index) == 0 else -1.0),spread.y)

func golem_burst_ready() -> bool:
	var spec: Dictionary = SheetAnimations.spec_for(GOLEM_BURST_ID)
	return not spec.is_empty() and spec.animations.has("death")

## Éclatement du Golem, au sol sous les unités, à l'arrivée du projectile ; remplace le disque et l'anneau génériques.
func _stage_golem_bursts() -> void:
	if not golem_burst_ready(): return
	for effect in recent_eliminations(float(SheetAnimations.spec_for(GOLEM_BURST_ID).animations.death.duration)):
		if int(effect.event.type) == Model.Attackers.GOLEM and float(effect.age) >= 0.0: _at(project(effect.event.point).y,STAGE_BEHIND,"golem_burst",_draw_ground_sheet.bind(GOLEM_BURST_ID,project(effect.event.point),float(effect.age),GOLEM_BURST_SCALE))

func _draw_ground_sheet(id: String, point: Vector2, age: float, scale: float, side: float = 1.0) -> void:
	var spec: Dictionary = SheetAnimations.spec_for(id)
	var anim: Dictionary = spec.animations.death
	var texture: Texture2D = SheetAnimations.texture_for(id,anim)
	if texture == null or age >= float(anim.duration): return
	draw_set_transform(point,0.0,Vector2(side,1.0)*scale)
	draw_texture_rect_region(texture,SheetAnimations.destination(spec,anim),SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,SheetAnimations.phase(anim,0.0,0.0,age))))
	draw_set_transform(Vector2.ZERO)

## Distance le long de la route où l'ennemi est dessiné : celle du modèle, sauf pendant un bond des Courants ascendants, la relève du Revenant et la naissance différée d'une Braise.
func display_distance(enemy: Dictionary) -> float:
	var jump: Dictionary = updraft_event(enemy)
	if not jump.is_empty(): return lerpf(float(jump.from_distance),float(enemy.distance),smoothstep(0.0,UPDRAFT_HOP,model.elapsed-float(jump.time)))
	if enemy.has("birth"):
		var birth: Dictionary = ember_birth(enemy)
		if not birth.is_empty() and float(birth.delay) > 0.0:
			var lead: float = minf(float(birth.delay)*float(enemy.speed),maxf(0.0,float(enemy.distance)-float(birth.distance)))
			return float(enemy.distance)-lead*(1.0-smoothstep(0.0,EMBER_BIRTH,float(birth.age)))
	if model == null or not enemy.has("risen_at") or not enemy.has("risen_distance"): return float(enemy.distance)
	var rise: Dictionary = SheetAnimations.spec_for(enemy_art_id(enemy,model.faction)).get("animations",{}).get("rise",{})
	var age: float = model.elapsed-float(enemy.risen_at)
	if rise.is_empty() or age < 0.0: return float(enemy.distance)
	return lerpf(float(enemy.risen_distance),float(enemy.distance),rise_weight(age,REVENANT_RISE_HOLD,float(rise.duration)))

## Marche inclinée sur la pente du chemin (validée par le porteur le 23 novembre 2026 pour la Tortue gardienne et l'Ours, qui ont depuis quatre vues peintes, sans inclinaison) :
## la moitié de l'angle projeté, soit 13,3° sur les diagonales isométriques, signée selon le sens du trajet. Seule la silhouette tourne, autour de son ancre.
const ROUTE_TILTED_WALKERS: Array[String] = ["enemy.neutral.ibex"] # Bouquetin : marche de Codex (lot 6b9c4c9b, validée le 28 novembre 2026, v0.265)

static func route_tilt(direction: Vector2) -> float:
	if absf(direction.x) < 0.05: return 0.0
	return 0.5*atan2(direction.y,absf(direction.x))*signf(direction.x)

static func route_tilted(body: Transform2D, direction: Vector2) -> Transform2D:
	var tilted: Transform2D = Transform2D(route_tilt(direction),Vector2.ZERO)*body
	tilted.origin = body.origin
	return tilted

## Emprise de la silhouette inclinée, avant le miroir appliqué par `enemy_bounds`.
static func route_tilted_bounds(image: Rect2, direction: Vector2) -> Rect2:
	return Transform2D(route_tilt(Vector2(absf(direction.x),direction.y)),Vector2.ZERO)*image

## Charge du Bouquetin (lot Codex 3fd547c7, validé par le porteur le 28 novembre 2026) : quatre degrés de posture (`enemy.neutral.ibex.charge_1` à `_4`),
## mêmes cadre, ancre, hauteur et foulée que la marche. Pendant la charge propre au profil 13 (`charged`, bonus de vitesse `Attackers.CHARGE_RATE`),
## l'effort monte en 0,28 s, puis redescend pendant les 0,33 dernières secondes du bonus, avec une interpolation douce sur le temps de combat ;
## le degré le plus proche de l'effort est dessiné (aucun : marche). Orientation, inclinaison et phase de foulée restent celles de la marche.
const IBEX_SHEET_ID := "enemy.neutral.ibex"
const IBEX_CHARGE_DEGREES := 4
const IBEX_CHARGE_IN := 0.28
const IBEX_CHARGE_OUT := 0.33

static func ibex_charge_effort(enemy: Dictionary, time: float) -> float:
	if not enemy.get("charged",false) or not enemy.has("boost_until") or not is_equal_approx(float(enemy.get("boost_rate",0.0)),Model.Attackers.CHARGE_RATE): return 0.0
	var start: float = float(enemy.get("boost_start",float(enemy.boost_until)-Model.Attackers.CHARGE_SECONDS))
	var rise: float = clampf((time-start)/IBEX_CHARGE_IN,0.0,1.0)
	var fall: float = clampf((float(enemy.boost_until)-time)/IBEX_CHARGE_OUT,0.0,1.0)
	return smoothstep(0.0,1.0,minf(rise,fall))

static func ibex_charge_degree(enemy: Dictionary, time: float) -> int:
	return int(round(ibex_charge_effort(enemy,time)*IBEX_CHARGE_DEGREES))

## Ennemi animé par une planche d'images (format de `animation_library.gd`) : cycle de marche réglé sur la distance parcourue.
func _draw_sheet_walker(id: String, enemy: Dictionary, motion: Dictionary, scale: float, facing: float, body: Transform2D, hit_strength: float) -> void:
	if id == IBEX_SHEET_ID:
		var degree: int = ibex_charge_degree(enemy,float(enemy.get("charge_time",model.elapsed))) # éliminé : posture figée à l'instant de l'élimination
		var charge_id: String = "%s.charge_%d" % [IBEX_SHEET_ID,degree]
		if degree > 0 and SheetAnimations.has_animation(charge_id,"walk"): id = charge_id
	var spec: Dictionary = SheetAnimations.spec_for(id)
	var info: Dictionary = {"hurt_age":last_hit_age(enemy.id),"direction":motion.get("direction",Vector2.ZERO)}
	if model.active: info.spawn_age = model.elapsed-float(enemy.get("spawn_time",0.0))
	if enemy.has("risen_at"): info.rise_age = model.elapsed-float(enemy.risen_at)
	var state: String = SheetAnimations.enemy_state(spec,info)
	if state == "": return
	var anim: Dictionary = spec.animations[state]
	var texture: Texture2D = SheetAnimations.texture_for(id,anim)
	if texture == null: return
	if SheetAnimations.is_four_view(spec): draw_set_transform_matrix(body*Transform2D(Vector2(facing,0),Vector2(0,1),Vector2.ZERO)) # quatre vues dessinées : le miroir de la route est annulé, la latéralité de l'équipement est celle du dessin
	elif SheetAnimations.base_facing(spec) < 0.0: draw_set_transform_matrix(body*Transform2D(Vector2(-1,0),Vector2(0,1),Vector2.ZERO))
	var age: float = float(info.rise_age) if state == "rise" else float(info.hurt_age) if state == "hurt" else float(info.get("spawn_age",0.0))
	var cycle: float = SheetAnimations.phase(anim,float(motion.get("travel",0.0))/scale,model.elapsed,age,fposmod(float(enemy.id)*0.37,1.0))
	var region: Rect2 = SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,cycle))
	var rect: Rect2 = SheetAnimations.destination(spec,anim)
	if _burrow_sink > 0.0:
		var sunk: Dictionary = sunk_pose(rect,region,_burrow_sink,SheetAnimations.body_destination(spec,anim))
		if sunk.region.size.y <= 0.0: return
		rect = sunk.rect;region = sunk.region
	draw_texture_rect_region(texture,rect,region,_enemy_tint(hit_strength))

## Pièces de décor posées sur le plateau (portails, remparts, basalte…), sous les unités et l'interface.
func _draw_decor_prop(prop: Dictionary) -> void:
	draw_set_transform(project(prop.point),0.0,Vector2.ONE)
	draw_texture_rect(prop.texture,prop.destination,false)
	draw_set_transform(Vector2.ZERO)

## Repère fonctionnel provisoire de l'affixe Tempête de sable (chapitre 12) : voile de sable sur le plateau pendant la rafale,
## liséré qui s'épaissit pendant l'avertissement. L'habillage (voile, rafales, avertissement) revient à Codex (TODO_VISUELS.md).
func _draw_sandstorm() -> void:
	if model == null or not model.storm_enabled(): return
	var status: Dictionary = model.storm_status()
	if status.is_empty(): return
	var board: Vector2i = model.map_definition.size
	var corners: Array[Vector2] = [Vector2.ZERO,Vector2(board.x,0),Vector2(board.x,board.y),Vector2(0,board.y)]
	var area := PackedVector2Array()
	for corner in corners: area.append(project(corner))
	# Habillage de Codex : planches de l'effet `effect.sandstorm`, étirées sur l'emprise du plateau (avertissement en progression, rafale en boucle).
	var spec: Dictionary = SheetAnimations.spec_for(STORM_EFFECT_ID)
	var sheet_name: String = "warning" if status.state == "warning" else "storm"
	if not spec.is_empty() and spec.animations.has(sheet_name):
		var anim: Dictionary = spec.animations[sheet_name]
		var texture: Texture2D = SheetAnimations.texture_for(STORM_EFFECT_ID,anim)
		if texture != null:
			var bounds := Rect2(area[0],Vector2.ZERO)
			for point in area: bounds = bounds.expand(point)
			var progress_value: float = clampf(1.0-float(status.remaining)/float(model.affix_of("sandstorm").warning),0.0,1.0) if status.state == "warning" else 0.0
			var region: Rect2 = SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,SheetAnimations.phase(anim,0.0,model.elapsed,progress_value)))
			draw_texture_rect_region(texture,bounds,region)
			return
	if status.state == "warning":
		var progress: float = clampf(1.0-float(status.remaining)/float(model.affix_of("sandstorm").warning),0.0,1.0)
		var outline: PackedVector2Array = area.duplicate();outline.append(outline[0])
		draw_polyline(outline,Color(0.93,0.78,0.45,0.25+0.5*progress),2.0+4.0*progress,true)
	else:
		draw_colored_polygon(area,Color(0.86,0.7,0.42,0.22))
		var clock: float = model.elapsed # Temps de combat : suit la vitesse du jeu, la pause et le rejeu.
		for index in range(14):
			var lane: float = fposmod(float(index)*0.381966,1.0)
			var shift: float = fposmod(clock*0.5+float(index)*0.173,1.0)
			var start: Vector2 = project(Vector2(float(board.x)*(shift*1.2-0.1),float(board.y)*lane))
			draw_line(start,start+Vector2(34,-7),Color(0.97,0.88,0.62,0.45),1.5,true)

## État et phase de la planche d'Éboulement (lot Codex ff4df682, validé par le porteur le 24 novembre 2026) : chute dès l'activation, tas en boucle sur un nombre entier
## de cycles pour raccorder son image 0 aux deux transitions, dégagement sur la fin du blocage. Rendu seulement : les horaires de réouverture ne changent pas.
static func rockfall_sheet(spec: Dictionary, status: Dictionary, duration: float, warning: float, elapsed: float) -> Dictionary:
	if spec.is_empty() or status.is_empty(): return {}
	var animations: Dictionary = spec.animations
	if status.state == "warning":
		if not animations.has("warning"): return {}
		return {"state":"warning","phase":clampf(1.0-float(status.remaining)/warning,0.0,1.0)}
	if not animations.has("blocked"): return {}
	var blocked: Dictionary = animations.blocked
	var arrival: float = float(animations.spawn.duration) if animations.has("spawn") else 0.0
	var clearance: float = float(animations.death.duration) if animations.has("death") else 0.0
	if arrival+clearance <= 0.0 or arrival+clearance >= duration:
		return {"state":"blocked","phase":SheetAnimations.phase(blocked,0.0,elapsed,0.0)}
	var remaining: float = float(status.remaining)
	var age: float = duration-remaining
	if age < arrival: return {"state":"spawn","phase":age/arrival}
	if remaining <= clearance: return {"state":"death","phase":1.0-remaining/clearance}
	var middle: float = duration-arrival-clearance
	var cycles: float = maxf(1.0,round(middle*float(blocked.fps)/float(blocked.frames)))
	return {"state":"blocked","phase":fposmod((age-arrival)/middle*cycles,1.0)}

## Repère fonctionnel provisoire de l'affixe Éboulement (chapitre 14) : anneau qui pulse à l'entrée touchée pendant l'avertissement,
## éboulis gris pendant le blocage. L'habillage revient à Codex (TODO_VISUELS.md). Le mouvement suit le temps de combat.
## Appui de l'amas (entrée visée), ou Vector2.INF s'il n'y a rien à dessiner.
func rockfall_origin() -> Vector2:
	if model == null or not model.rockfall_enabled(): return Vector2.INF
	var status: Dictionary = model.rockfall_status()
	if status.is_empty(): return Vector2.INF
	for route in model.routes:
		if route.id == status.route_id and not route.path_points.is_empty(): return project(route.path_points[0])
	return project(model.path_points[0]) if model.routes.size() < 2 and not model.path_points.is_empty() else Vector2.INF # Carte à une seule entrée.

func _draw_rockfall() -> void:
	var origin: Vector2 = rockfall_origin()
	if not origin.is_finite(): return
	var status: Dictionary = model.rockfall_status()
	# Habillage de Codex : planches de l'effet `effect.rockfall` posées au sol sur l'entrée visée (avertissement en progression, blocage en boucle).
	var spec: Dictionary = SheetAnimations.spec_for(ROCKFALL_EFFECT_ID)
	var sheet: Dictionary = rockfall_sheet(spec,status,float(model.affix_of("rockfall").duration),float(model.affix_of("rockfall").warning),model.elapsed)
	if not sheet.is_empty():
		var anim: Dictionary = spec.animations[sheet.state]
		var texture: Texture2D = SheetAnimations.texture_for(ROCKFALL_EFFECT_ID,anim)
		if texture != null:
			var region: Rect2 = SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,float(sheet.phase)))
			draw_set_transform(origin,0.0,Vector2.ONE)
			draw_texture_rect_region(texture,SheetAnimations.destination(spec,anim),region)
			draw_set_transform(Vector2.ZERO)
			return
	if status.state == "warning":
		var progress: float = clampf(1.0-float(status.remaining)/float(model.affix_of("rockfall").warning),0.0,1.0)
		var pulse: float = 0.5+0.5*sin(model.elapsed*TAU*2.0)
		draw_arc(origin,16.0+10.0*progress,0.0,TAU,32,Color(0.95,0.55,0.25,0.35+0.4*pulse),2.0+2.0*progress,true)
	else:
		var rubble: Array[Vector2] = [Vector2(-14,2),Vector2(-6,-8),Vector2(4,-12),Vector2(14,-4),Vector2(10,6),Vector2(-2,10)]
		var shape := PackedVector2Array()
		for point in rubble: shape.append(origin+point)
		draw_colored_polygon(shape,Color(0.38,0.36,0.4,0.95))
		draw_polyline(shape+PackedVector2Array([shape[0]]),Color(0.16,0.15,0.18,0.9),1.5,true)
		for offset in [Vector2(-6,-2),Vector2(5,-5),Vector2(1,4)]: draw_circle(origin+offset,3.0,Color(0.52,0.5,0.54,0.95))

## Repère fonctionnel provisoire de l'affixe Brume marine (chapitre 18) : liséré clair pendant l'avertissement, voile blanc-bleu sur le plateau
## pendant la brume. L'habillage revient à Codex (TODO_VISUELS.md). Le mouvement suit le temps de combat.
## Repères provisoires dessinés par le code pour les affixes de la v0.245 (habillage à produire par Codex, TODO_VISUELS.md) : liséré à l'annonce,
## voile pendant l'effet, puis signaux brefs des impulsions (cor, bonds, soins). Rendu seulement.
const BIOME_AFFIX_COLORS: Dictionary = {"flood":Color(0.30,0.62,0.85),"miasma":Color(0.52,0.72,0.32),"alarm":Color(0.95,0.72,0.30),"updraft":Color(0.72,0.90,0.98),"souldrain":Color(0.66,0.42,0.86)}
const BIOME_EVENT_DURATION := 0.5

## Courants ascendants (v0.282, planches et réglages de Codex validés le 29 novembre 2026) : filets de vent à l'annonce, remous au départ et au retour au sol (partagés par les ennemis
## voisins), silhouette qui décrit une parabole pendant que son ombre glisse sur la route. Rendu seulement : le bond du modèle reste immédiat. Repère provisoire si les planches manquent.
const UPDRAFT_ID := "effect.updraft"
const UPDRAFT_HOP := 0.34
const UPDRAFT_LAND := 0.30 # début du remous de retour au sol
const UPDRAFT_WALK_RETURN := 0.24
const UPDRAFT_HEIGHT := 20.0 # par case de bond
const UPDRAFT_EAGLE := 0.47
const UPDRAFT_MERGE_DISTANCE := 25.0
const UPDRAFT_MERGE_TIME := 0.045
const UPDRAFT_GROWTH := 0.10
const UPDRAFT_SPOTS: Array[float] = [0.19,0.47,0.76] # remous de l'annonce, le long de chaque route
const UPDRAFT_SPOT_GAP := 53.0

func updraft_ready() -> bool:
	if not SheetAnimations.has_animation(UPDRAFT_ID,"hurt"): return false
	return SheetAnimations.texture_for(UPDRAFT_ID,SheetAnimations.spec_for(UPDRAFT_ID).animations.hurt) != null

## Bond en cours de cet ennemi ; vide sinon, ou s'il est sous terre. Les événements sont rangés par instant : la recherche s'arrête au premier trop ancien.
func updraft_event(enemy: Dictionary) -> Dictionary:
	if model == null or model.affix_events.is_empty(): return {}
	for index in range(model.affix_events.size()-1,-1,-1):
		var event: Dictionary = model.affix_events[index]
		if model.elapsed-float(event.time) >= UPDRAFT_HOP: return {}
		if str(event.kind) != "updraft" or int(event.get("enemy_id",-1)) != int(enemy.get("id",-2)) or not event.has("from_distance"): continue
		return event if updraft_ready() and not model.enemy_underground(enemy) else {}
	return {}

## Hauteur de la silhouette et de ses jauges au-dessus de la route, en pixels.
func updraft_lift(enemy: Dictionary) -> float:
	var jump: Dictionary = updraft_event(enemy)
	if jump.is_empty(): return 0.0
	var t: float = clampf((model.elapsed-float(jump.time))/UPDRAFT_HOP,0.0,1.0)
	return clampf(float(jump.hop)*UPDRAFT_HEIGHT,3.0,UPDRAFT_HEIGHT)*4.0*t*(1.0-t)*(UPDRAFT_EAGLE if int(enemy.get("type",-1)) == Model.Eagle.TYPE else 1.0)

func _draw_updraft_frame(state: String, origin: Vector2, clock: float, scale: float, alpha: float, angle: float = 0.0) -> void:
	var spec: Dictionary = SheetAnimations.spec_for(UPDRAFT_ID)
	if not spec.get("animations",{}).has(state): return
	var anim: Dictionary = spec.animations[state]
	var texture: Texture2D = SheetAnimations.texture_for(UPDRAFT_ID,anim)
	if texture == null: return
	draw_set_transform(origin,angle,Vector2.ONE*scale)
	draw_texture_rect_region(texture,SheetAnimations.destination(spec,anim),SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,SheetAnimations.phase(anim,0.0,model.elapsed,clock))),Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)

## Points des remous de l'annonce, sans doublon là où les routes se rejoignent.
func updraft_spots() -> Array[Vector2]:
	var spots: Array[Vector2] = []
	for route in routes_for(model.map_definition):
		var path: Array[Vector2] = [];path.assign(route.path_points)
		for fraction in UPDRAFT_SPOTS:
			var point: Vector2 = project(model.position_at(float(route.path_length)*fraction,path,float(route.path_length)))
			if not spots.any(func(other: Vector2): return other.distance_to(point) < UPDRAFT_SPOT_GAP): spots.append(point)
	return spots

func _draw_updraft_warning(status: Dictionary, affix: Dictionary) -> bool:
	if not updraft_ready(): return false
	if status.state != "warning": return true
	for spot in updraft_spots(): _at(spot.y,STAGE_BEHIND,"wind",_draw_updraft_frame.bind("warning",spot,clampf(1.0-float(status.remaining)/float(affix.warning),0.0,1.0),0.82,0.88))
	return true

## Remous de départ et de retour au sol, regroupés séparément.
func updraft_groups() -> Dictionary:
	var launches: Array[Dictionary] = []
	var landings: Array[Dictionary] = []
	var landing_time: float = float(SheetAnimations.spec_for(UPDRAFT_ID).animations.death.duration)
	for event in model.affix_events:
		if str(event.kind) != "updraft": continue
		var age: float = model.elapsed-float(event.time)
		if age >= 0.0 and age < UPDRAFT_LAND: merge_glint(launches,project(event.from),age,UPDRAFT_MERGE_DISTANCE,UPDRAFT_MERGE_TIME)
		if age >= UPDRAFT_LAND and age < UPDRAFT_LAND+landing_time: merge_glint(landings,project(event.to),age-UPDRAFT_LAND,UPDRAFT_MERGE_DISTANCE,UPDRAFT_MERGE_TIME)
	return {"launches":launches,"landings":landings}

func _stage_updraft_groups() -> void:
	if not model.affix_events.any(func(event): return str(event.kind) == "updraft") or not updraft_ready(): return
	var groups: Dictionary = updraft_groups()
	for launch in groups.launches: _at(launch.point.y,STAGE_ABOVE,"wind",_draw_updraft_frame.bind("spawn",launch.point,float(launch.age),0.85*(1.0+UPDRAFT_GROWTH*float(mini(3,int(launch.count))-1)),0.86))
	for landing in groups.landings: _at(landing.point.y,STAGE_ABOVE,"wind",_draw_updraft_frame.bind("death",landing.point,float(landing.age),0.82*(1.0+UPDRAFT_GROWTH*float(mini(3,int(landing.count))-1)),0.82))

## Filet de vent sous les pieds de l'ennemi qui bondit, orienté selon la route.
func _stage_updraft_wake(event: Dictionary, age: float) -> bool:
	if not updraft_ready(): return false
	if age >= UPDRAFT_HOP: return true
	var feet: Vector2 = project(event.from).lerp(project(event.to),smoothstep(0.0,UPDRAFT_HOP,age))
	var angle: float = (project(event.to)-project(event.from)).angle()
	var height: float = 0.0
	for enemy in model.enemies:
		if int(enemy.id) != int(event.get("enemy_id",-1)): continue
		var path: Array[Vector2] = model.enemy_route_points(enemy)
		var distance: float = display_distance(enemy)
		feet = project(model.position_at(distance,path,model.enemy_route_length(enemy)))
		height = updraft_lift(enemy)
		angle = EnemyWalkArt.path_motion(distance,path,AXIS).direction.angle()
		break
	_at(feet.y,STAGE_ABOVE,"wind",_draw_updraft_frame.bind("hurt",feet-Vector2(0,height*0.74),age,0.83,0.92,angle))
	return true

func _draw_biome_affix() -> void:
	if model == null: return
	for id in model.biome_affix_ids(): _draw_biome_affix_for(id)

## Un affixe de biome (celui du biome ou le rappelé de l'Héroïque, v0.259).
func _draw_biome_affix_for(id: String) -> void:
	var affix: Dictionary = model.affix_of(id)
	var status: Dictionary = model.biome_affix_status(id)
	if status.is_empty(): return
	var board: Vector2i = model.map_definition.size
	var area := PackedVector2Array()
	for corner in [Vector2.ZERO,Vector2(board.x,0),Vector2(board.x,board.y),Vector2(0,board.y)]: area.append(project(corner))
	var color: Color = BIOME_AFFIX_COLORS[id]
	if id == "updraft" and _draw_updraft_warning(status,affix): return
	if id == "souldrain" and _draw_souldrain_sheets(status,area,color): return
	if id == "flood" and _flood_ready(): return # Eau dessinée sur la chaussée, sous le pont (`_draw_flood`).
	if id == "miasma" and _draw_miasma_sheets(status): return
	if status.state == "warning":
		var progress: float = clampf(1.0-float(status.remaining)/float(affix.warning),0.0,1.0)
		var outline: PackedVector2Array = area.duplicate();outline.append(outline[0])
		draw_polyline(outline,Color(color,0.25+0.5*progress),2.0+4.0*progress,true)
	elif affix.has("duration"):
		draw_colored_polygon(area,Color(color,0.16))
		for index in range(10):
			var lane: float = fposmod(float(index)*0.381966,1.0)
			var shift: float = fposmod(model.elapsed*0.18+float(index)*0.173,1.0)
			var start: Vector2 = project(Vector2(float(board.x)*shift,float(board.y)*lane))
			draw_line(start,start+Vector2(34,-7),Color(color.lightened(0.35),0.32*sin(shift*PI)),2.5,true)

## Habillage de la Crue (lot Codex 1220a07b, validé par le porteur le 24 novembre 2026) : filets d'eau à l'annonce, puis lame d'eau au centre de la chaussée,
## rides et écume orientées sur chaque tronçon, avec un fondu aux extrémités. Dessinée après la chaussée et son surlignage, sous le pont, le décor et les unités.
## L'eau est pré-mélangée à la couleur de la chaussée : les tronçons et les raccords arrondis se recouvrent sans former de taches plus sombres.
const FLOOD_EFFECT_ID := "effect.flood"
const FLOOD_COLOR := Color(0.10,0.47,0.57)
const FLOOD_OPACITY := 0.62
const FLOOD_WIDTH := 16.1
const FLOOD_RISE := 0.52
const FLOOD_RECEDE := 0.62
const FLOOD_EDGE_FADE := 14.0

static func flood_level(age: float, remaining: float) -> float:
	return clampf(minf(age/FLOOD_RISE,remaining/FLOOD_RECEDE),0.0,1.0)

## Tronçons de chaussée à l'écran, une seule fois chacun quand plusieurs entrées les partagent.
static func unique_segments(routes: Array[PackedVector2Array]) -> Array[PackedVector2Array]:
	var seen: Dictionary = {}
	var result: Array[PackedVector2Array] = []
	for route in routes:
		for index in range(1,route.size()):
			var start: Vector2 = route[index-1]
			var finish: Vector2 = route[index]
			if start.is_equal_approx(finish): continue
			var key: String = "%.2f,%.2f,%.2f,%.2f" % [start.x,start.y,finish.x,finish.y]
			if seen.has(key): continue
			seen[key] = true
			result.append(PackedVector2Array([start,finish]))
	return result

## Opacité de l'écume à une distance `along` du début d'un tronçon de longueur `length`.
static func flood_edge_alpha(along: float, length: float) -> float:
	return clampf(minf(along,length-along)/FLOOD_EDGE_FADE,0.0,1.0)

func _flood_ready() -> bool:
	var spec: Dictionary = SheetAnimations.spec_for(FLOOD_EFFECT_ID)
	if spec.is_empty(): return false
	for sheet_name in ["warning","storm"]:
		if not spec.animations.has(sheet_name) or SheetAnimations.texture_for(FLOOD_EFFECT_ID,spec.animations[sheet_name]) == null: return false
	return true

func _draw_flood(screen_routes: Array[PackedVector2Array], road: Color) -> void:
	if not model.flood_enabled() or not _flood_ready(): return
	var status: Dictionary = model.biome_affix_status("flood")
	if status.is_empty(): return
	var spec: Dictionary = SheetAnimations.spec_for(FLOOD_EFFECT_ID)
	var warning: bool = status.state == "warning"
	var anim: Dictionary = spec.animations["warning" if warning else "storm"]
	var level: float = 1.0
	var cycle: float = 0.0
	if warning:
		cycle = clampf(1.0-float(status.remaining)/float(model.affix_of("flood").warning),0.0,1.0)
	else:
		level = flood_level(float(model.affix_of("flood").duration)-float(status.remaining),float(status.remaining))
		cycle = SheetAnimations.phase(anim,0.0,model.elapsed,0.0)
	if level <= 0.0: return
	var segments: Array[PackedVector2Array] = unique_segments(screen_routes)
	if not warning:
		var water: Color = road.lerp(FLOOD_COLOR,FLOOD_OPACITY*level)
		var width: float = FLOOD_WIDTH*level
		for segment in segments: draw_line(segment[0],segment[1],water,width,true)
		for route in screen_routes:
			for index in range(1,route.size()-1): draw_circle(route[index],width/2.0,water,true,-1,true)
	var texture: Texture2D = SheetAnimations.texture_for(FLOOD_EFFECT_ID,anim)
	var frame: Rect2 = SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,cycle))
	var tile: Rect2 = SheetAnimations.destination(spec,anim)
	var sheet_width: float = float(texture.get_width())
	for segment in segments:
		var length: float = segment[0].distance_to(segment[1])
		var along: Vector2 = (segment[1]-segment[0])/length
		var across := Vector2(-along.y,along.x)
		var cuts: Array[float] = [0.0,length,minf(FLOOD_EDGE_FADE,length),maxf(0.0,length-FLOOD_EDGE_FADE)]
		var step: float = tile.size.x
		var mark: float = step
		while mark < length:
			cuts.append(mark);mark += step
		cuts.sort()
		for index in range(1,cuts.size()):
			var from: float = cuts[index-1]
			var to: float = cuts[index]
			if to-from < 0.01: continue
			var start_in_tile: float = from-floorf((from+0.001)/step)*step
			var u0: float = (frame.position.x+start_in_tile/step*frame.size.x)/sheet_width
			var u1: float = (frame.position.x+(start_in_tile+to-from)/step*frame.size.x)/sheet_width
			var top: float = tile.position.y
			var bottom: float = tile.end.y
			var points := PackedVector2Array([segment[0]+along*from+across*top,segment[0]+along*to+across*top,segment[0]+along*to+across*bottom,segment[0]+along*from+across*bottom])
			var a0 := Color(1.0,1.0,1.0,level*flood_edge_alpha(from,length))
			var a1 := Color(1.0,1.0,1.0,level*flood_edge_alpha(to,length))
			draw_polygon(points,PackedColorArray([a0,a1,a1,a0]),PackedVector2Array([Vector2(u0,0.0),Vector2(u1,0.0),Vector2(u1,1.0),Vector2(u0,1.0)]),texture)

## Habillage des Vapeurs toxiques (lot Codex 5069d4fd, validé par le porteur le 24 novembre 2026) : une volute sur chaque bassin à l'annonce,
## puis des nappes sur les bassins et une volute plus petite au pied de chaque défenseur pendant l'effet. Dessiné avant les silhouettes et les jauges.
const MIASMA_EFFECT_ID := "effect.miasma"
const MIASMA_RISE := 0.43
const MIASMA_FADE := 0.72
const MIASMA_SLOT_SCALE := 0.67
const MIASMA_SLOT_OPACITY := 0.88
const MIASMA_SLOT_DROP := 4.0
## Côté (racine de l'aire, en cases) du plus petit et du plus grand bassin des missions 41 à 60 : échelle de 0,74 à 1,27 entre les deux.
const MIASMA_POOL_SIDES := Vector2(1.095,3.399)
const MIASMA_POOL_SCALES := Vector2(0.74,1.27)

static func miasma_alpha(age: float, remaining: float) -> float:
	return clampf(minf(age/MIASMA_RISE,remaining/MIASMA_FADE),0.0,1.0)

static func miasma_pool_scale(pool: Rect2) -> float:
	var t: float = clampf((sqrt(pool.get_area())-MIASMA_POOL_SIDES.x)/(MIASMA_POOL_SIDES.y-MIASMA_POOL_SIDES.x),0.0,1.0)
	return lerpf(MIASMA_POOL_SCALES.x,MIASMA_POOL_SCALES.y,t)

func _draw_miasma_sheets(status: Dictionary) -> bool:
	var spec: Dictionary = SheetAnimations.spec_for(MIASMA_EFFECT_ID)
	var warning: bool = status.state == "warning"
	var sheet_name: String = "warning" if warning else "mist"
	if spec.is_empty() or not spec.animations.has(sheet_name): return false
	var anim: Dictionary = spec.animations[sheet_name]
	var texture: Texture2D = SheetAnimations.texture_for(MIASMA_EFFECT_ID,anim)
	if texture == null: return false
	var progress: float = clampf(1.0-float(status.remaining)/float(model.affix_of("miasma").warning),0.0,1.0) if warning else 0.0
	var alpha: float = 1.0 if warning else miasma_alpha(float(model.affix_of("miasma").duration)-float(status.remaining),float(status.remaining))
	var destination: Rect2 = SheetAnimations.destination(spec,anim)
	var spots: Array[Dictionary] = []
	for pool in model.map_definition.get("water_areas",MarshArt.POOLS):
		spots.append({"point":project(pool.get_center()),"scale":miasma_pool_scale(pool),"alpha":alpha})
	if not warning:
		for slot in range(model.defenders.size()):
			if model.defenders[slot].is_empty(): continue
			spots.append({"point":project(_map_slots()[slot])+Vector2(0.0,MIASMA_SLOT_DROP),"scale":MIASMA_SLOT_SCALE,"alpha":alpha*MIASMA_SLOT_OPACITY})
	for spot in spots:
		var point: Vector2 = spot.point
		var cycle: float = progress if warning else SheetAnimations.phase(anim,0.0,model.elapsed,0.0,fposmod(point.x*0.013+point.y*0.029,1.0))
		draw_set_transform(point,0.0,Vector2.ONE*float(spot.scale))
		draw_texture_rect_region(texture,destination,SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,cycle)),Color(1.0,1.0,1.0,float(spot.alpha)))
	draw_set_transform(Vector2.ZERO)
	return true

## Habillage du Drain d'âmes (lot Codex 666c6ac9, validé par le porteur le 24 novembre 2026) : volutes près des bords à l'annonce et pendant l'effet,
## puis, à chaque soin, un éclat au point de chute, une âme qui file vers l'ennemi soigné et un éclat d'absorption. Rendu seulement, sur le temps de combat.
const SOULDRAIN_EFFECT_ID := "effect.souldrain"
const SOULDRAIN_WISPS: Array[Vector2] = [Vector2(0.17,0.08),Vector2(0.53,0.09),Vector2(0.88,0.10),Vector2(0.91,0.49),Vector2(0.89,0.84),Vector2(0.58,0.91),Vector2(0.25,0.89),Vector2(0.11,0.48)]
const SOULDRAIN_WISP_SCALE := 0.83
const SOULDRAIN_FADE_IN := 0.26
const SOULDRAIN_FADE_OUT := 0.34
const SOULDRAIN_TINT := 0.052
const SOUL_FLIGHT_START := 0.10
const SOUL_FLIGHT_END := 0.33
const SOUL_ABSORB_START := 0.30
const SOUL_SOURCE_LIFT := 9.0
const SOUL_TARGET_LIFT := 12.0
const SOUL_TRAIL_SEGMENTS := 6

static func souldrain_mist_alpha(age: float, remaining: float) -> float:
	return clampf(minf(age/SOULDRAIN_FADE_IN,remaining/SOULDRAIN_FADE_OUT),0.0,1.0)

static func soul_arc_height(length: float) -> float:
	return clampf(length*0.2,4.0,11.0)

static func soul_size(length: float) -> float:
	return clampf(length/48.0,0.32,1.0)

static func soul_point(source: Vector2, target: Vector2, t: float) -> Vector2:
	return source.lerp(target,t)+Vector2(0.0,-sin(clampf(t,0.0,1.0)*PI)*soul_arc_height(source.distance_to(target)))

func _draw_souldrain_sheets(status: Dictionary, area: PackedVector2Array, color: Color) -> bool:
	var spec: Dictionary = SheetAnimations.spec_for(SOULDRAIN_EFFECT_ID)
	var warning: bool = status.state == "warning"
	var sheet_name: String = "warning" if warning else "mist"
	if spec.is_empty() or not spec.animations.has(sheet_name): return false
	var anim: Dictionary = spec.animations[sheet_name]
	var texture: Texture2D = SheetAnimations.texture_for(SOULDRAIN_EFFECT_ID,anim)
	if texture == null: return false
	var progress: float = 0.0
	var alpha: float = 1.0
	if warning:
		progress = clampf(1.0-float(status.remaining)/float(model.affix_of("souldrain").warning),0.0,1.0)
		var outline: PackedVector2Array = area.duplicate();outline.append(outline[0])
		draw_polyline(outline,Color(color,0.25+0.5*progress),2.0,true)
	else:
		alpha = souldrain_mist_alpha(float(model.affix_of("souldrain").duration)-float(status.remaining),float(status.remaining))
		draw_colored_polygon(area,Color(color,SOULDRAIN_TINT*alpha))
	var board: Vector2i = model.map_definition.size
	var destination: Rect2 = SheetAnimations.destination(spec,anim)
	for index in range(SOULDRAIN_WISPS.size()):
		var spot: Vector2 = SOULDRAIN_WISPS[index]
		var cycle: float = progress if warning else SheetAnimations.phase(anim,0.0,model.elapsed,0.0,float(index)*0.137)
		draw_set_transform(project(Vector2(float(board.x)*spot.x,float(board.y)*spot.y)),0.0,Vector2.ONE*SOULDRAIN_WISP_SCALE)
		draw_texture_rect_region(texture,destination,SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,cycle)),Color(1.0,1.0,1.0,alpha))
	draw_set_transform(Vector2.ZERO)
	return true

## Appui de l'ennemi soigné, suivi pendant sa marche ; sa position au moment du soin sert de repli s'il a disparu.
func _soul_target_foot(event: Dictionary) -> Vector2:
	var id: int = int(event.get("target_id",-1))
	for enemy in model.enemies:
		if int(enemy.id) == id: return project(model.position_at(display_distance(enemy),model.enemy_route_points(enemy),model.enemy_route_length(enemy)))
	return project(event.to)

func _draw_soul_frame(spec: Dictionary, sheet_name: String, point: Vector2, cycle: float, rotation_value: float = 0.0, size: float = 1.0) -> void:
	var anim: Dictionary = spec.animations[sheet_name]
	draw_set_transform(point,rotation_value,Vector2.ONE*size)
	draw_texture_rect_region(SheetAnimations.texture_for(SOULDRAIN_EFFECT_ID,anim),SheetAnimations.destination(spec,anim),SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,cycle)))
	draw_set_transform(Vector2.ZERO)

## Faux si les planches manquent : le repère provisoire reste alors dessiné. `bursts` retient les éclats de départ déjà posés pour cet événement.
func _stage_soul_sheet(event: Dictionary, age: float, color: Color, bursts: Dictionary) -> bool:
	var spec: Dictionary = SheetAnimations.spec_for(SOULDRAIN_EFFECT_ID)
	if spec.is_empty(): return false
	for sheet_name in ["spawn","idle","death"]:
		if not spec.animations.has(sheet_name) or SheetAnimations.texture_for(SOULDRAIN_EFFECT_ID,spec.animations[sheet_name]) == null: return false
	var source: Vector2 = project(event.from)+Vector2(0.0,-SOUL_SOURCE_LIFT)
	var target: Vector2 = _soul_target_foot(event)+Vector2(0.0,-SOUL_TARGET_LIFT)
	var burst_key: String = "%s:%s" % [str(event.time),str(event.get("source_id",event.from))]
	var burst_time: float = float(spec.animations.spawn.duration)
	if age < burst_time and not bursts.has(burst_key):
		bursts[burst_key] = true
		_at(source.y+SOUL_SOURCE_LIFT,STAGE_ABOVE,"soul",_draw_soul_frame.bind(spec,"spawn",source,age/burst_time))
	if age >= SOUL_FLIGHT_START and age < SOUL_FLIGHT_END:
		var t: float = (age-SOUL_FLIGHT_START)/(SOUL_FLIGHT_END-SOUL_FLIGHT_START)
		_at(lerpf(source.y+SOUL_SOURCE_LIFT,target.y+SOUL_TARGET_LIFT,t),STAGE_ABOVE,"soul",_draw_soul_flight.bind(spec,source,target,t,age,color))
	var absorb: Dictionary = spec.animations.death
	if age >= SOUL_ABSORB_START and age < SOUL_ABSORB_START+float(absorb.duration):
		_at(target.y+SOUL_TARGET_LIFT,STAGE_ABOVE,"soul",_draw_soul_frame.bind(spec,"death",target,(age-SOUL_ABSORB_START)/float(absorb.duration)))
	return true

## Âme en vol : traînée et tête orientée.
func _draw_soul_flight(spec: Dictionary, source: Vector2, target: Vector2, t: float, age: float, color: Color) -> void:
	var head: Vector2 = soul_point(source,target,t)
	for step in range(SOUL_TRAIL_SEGMENTS):
		var near: float = maxf(0.0,t-0.035*step)
		var far: float = maxf(0.0,t-0.035*(step+1))
		draw_line(soul_point(source,target,near),soul_point(source,target,far),Color(color.lightened(0.25),0.55*(1.0-float(step)/SOUL_TRAIL_SEGMENTS)),1.2,true)
	var ahead: Vector2 = soul_point(source,target,minf(1.0,t+0.04))-head
	var heading: float = ahead.angle() if ahead.length_squared() > 0.0001 else (target-source).angle()
	_draw_soul_frame(spec,"idle",head,SheetAnimations.phase(spec.animations.idle,0.0,age,0.0),heading,soul_size(source.distance_to(target)))

func _stage_biome_affix_events() -> void:
	if model == null or model.affix_events.is_empty(): return
	var default_color: Color = BIOME_AFFIX_COLORS.get(str(model.combat_affix.get("id","")),Color.WHITE)
	var soul_bursts: Dictionary = {}
	_stage_updraft_groups()
	for event in model.affix_events:
		var color: Color = BIOME_AFFIX_COLORS.get({"alarm":"alarm","updraft":"updraft","soul":"souldrain"}.get(str(event.kind),""),default_color)
		var age: float = model.elapsed-float(event.time)
		if age < 0.0 or age >= BIOME_EVENT_DURATION: continue
		match str(event.kind):
			"charge": _at(project(event.at).y,STAGE_BEHIND,"charge",_draw_biome_affix_event.bind(event,age,color))
			"burst":
				if not golem_burst_ready(): _at(project(event.at).y,STAGE_ABOVE,"burst",_draw_biome_affix_event.bind(event,age,color))
			"alarm":
				if not _stage_alarm_event("level_up",event,age): _at(project(event.at).y,STAGE_ABOVE,"alarm",_draw_biome_affix_event.bind(event,age,color))
			"shield_break":
				_stage_alarm_event("death",event,age)
			"updraft":
				if not _stage_updraft_wake(event,age): _at(project(event.to).y,STAGE_ABOVE,"wind",_draw_biome_affix_event.bind(event,age,color))
			"soul":
				if not _stage_soul_sheet(event,age,color,soul_bursts): _at(maxf(project(event.from).y,project(event.to).y),STAGE_ABOVE,"soul",_draw_biome_affix_event.bind(event,age,color))

## Anneau de la charge du Bouquetin, et repères provisoires des affixes dont les planches manquent.
func _draw_biome_affix_event(event: Dictionary, age: float, color: Color) -> void:
	var t: float = age/BIOME_EVENT_DURATION
	match str(event.kind):
		"charge":
			draw_arc(project(event.at)+Vector2(0,2),8.0+16.0*t,0.0,TAU,24,Color(0.86,0.9,1.0,0.85*(1.0-t)),2.0,true)
		"burst":
			draw_circle(project(event.at)+Vector2(0,-10),6.0+18.0*t,Color(1.0,0.55,0.18,0.45*(1.0-t)),true,-1,true)
			draw_arc(project(event.at)+Vector2(0,-10),8.0+22.0*t,0.0,TAU,24,Color(1.0,0.78,0.35,0.9*(1.0-t)),2.0,true)
		"alarm":
			draw_arc(project(event.at)+Vector2(0,-14),10.0+14.0*t,0.0,TAU,24,Color(color,0.85*(1.0-t)),2.0,true)
		"updraft":
			var from: Vector2 = project(event.from)
			var to: Vector2 = project(event.to)
			draw_line(from+Vector2(0,-6),to+Vector2(0,-6),Color(color,0.8*(1.0-t)),3.0,true)
			draw_circle(to+Vector2(0,-6),4.0*(1.0-t)+1.0,Color(color,0.8*(1.0-t)),true,-1,true)
		"soul":
			var source: Vector2 = project(event.from)+Vector2(0,-12)
			var target: Vector2 = project(event.to)+Vector2(0,-12)
			draw_line(source,source.lerp(target,minf(1.0,t*2.0)),Color(color,0.8*(1.0-t)),2.0,true)
			draw_circle(source.lerp(target,minf(1.0,t*2.0)),3.0,Color(color.lightened(0.3),0.9*(1.0-t)),true,-1,true)

## Vol d'or du Crabe pilleur (lot Codex e51aa9a6, validé par le porteur le 29 novembre 2026) : pastille ambre à droite de la forteresse (à gauche si elle déborde), avec une pièce qui tourne
## une fois. Les vols rapprochés (0,12 s et 48 px au plus) s'additionnent ; rien sans vol effectif. La perte de PV garde son bandeau rouge.
const THEFT_EVENT_DURATION := 1.2
const THEFT_FADE := 0.78
const THEFT_COIN := preload("res://assets/effects/crab/piece_vol_12.png")
const THEFT_COIN_FRAMES := 12
const THEFT_COIN_TIME := 0.23
const THEFT_MERGE_TIME := 0.12
const THEFT_MERGE_DISTANCE := 48.0
const THEFT_RIGHT_EDGE := 1238.0

static func theft_groups(events: Array, now: float) -> Array[Dictionary]:
	var groups: Array[Dictionary] = []
	for event in events:
		if str(event.kind) != "theft" or float(event.time) > now or int(event.amount) <= 0: continue
		var last: Dictionary = groups.back() if not groups.is_empty() else {}
		if not last.is_empty() and float(event.time)-float(last.first) <= THEFT_MERGE_TIME and project(event.at).distance_to(project(last.at)) <= THEFT_MERGE_DISTANCE:
			last.amount += int(event.amount);last.latest = float(event.time)
		else: groups.append({"amount":int(event.amount),"first":float(event.time),"latest":float(event.time),"at":event.at})
	return groups.filter(func(group: Dictionary) -> bool: return now-float(group.latest) < THEFT_EVENT_DURATION)

## Cadre de la pastille : à droite des limites de la forteresse, sinon à gauche ; les pastilles suivantes montent de 28 px.
static func theft_area(at: Vector2, width: float, row: int, shift: Vector2 = FORTRESS_SHIFTS.east) -> Rect2:
	var bounds: Rect2 = fortress_bounds(project(at),shift)
	var place := Vector2(bounds.end.x+10.0,bounds.position.y+50.0-28.0*row)
	if place.x+width > THEFT_RIGHT_EDGE: place.x = bounds.position.x-width-10.0
	return Rect2(place,Vector2(width,25.0))

## Cadres des pastilles de vol visibles, rangée par rangée (v0.308 : le signal de la porte s'en écarte, maquette cdc81dbd).
func theft_areas() -> Array[Rect2]:
	var areas: Array[Rect2] = []
	for group in theft_groups(model.affix_events,model.elapsed): areas.append(theft_area(group.at,font.get_string_size("−%d or" % int(group.amount),HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+40.0,areas.size(),castle_shift()))
	return areas

func _draw_thefts() -> void:
	var row: int = 0
	var areas: Array[Rect2] = theft_areas()
	for group in theft_groups(model.affix_events,model.elapsed):
		var age: float = model.elapsed-float(group.latest)
		var alpha: float = 1.0-smoothstep(THEFT_FADE,THEFT_EVENT_DURATION,age)
		var label: String = "−%d or" % int(group.amount)
		var area: Rect2 = areas[row]
		var frame := StyleBoxFlat.new()
		frame.bg_color = Color(Color("291d11"),0.96*alpha);frame.border_color = Color(Color("e0a64d"),alpha)
		frame.set_corner_radius_all(5);frame.set_border_width_all(1)
		draw_style_box(frame,area)
		var pose: int = clampi(floori(age/THEFT_COIN_TIME*THEFT_COIN_FRAMES),0,THEFT_COIN_FRAMES-1)
		draw_texture_rect_region(THEFT_COIN,Rect2(area.position+Vector2(7,4),Vector2(16,16)),Rect2(pose*16,0,16,16),Color(1,1,1,alpha))
		draw_string(font,area.position+Vector2(28,17),label,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color(1.0,0.88,0.57,alpha))
		row += 1

## Passage sous terre de la Taupe (lot Codex 720f1976, validé par le porteur le 29 novembre 2026) : entrée sur 0,20 case sous terre (`warning`), monticule qui roule (`walk`, phase liée à la
## distance à l'écran), sortie sur 0,21 case en surface (`rise`). La pose de marche s'enfonce et se rogne au ras du sol. Rendu seulement : les fenêtres où elle est ciblable ne changent pas.
const BURROW_EFFECT_ID := "effect.mole_burrow"
const BURROW_IN := 0.20
const BURROW_OUT := 0.21
var _burrow_sink: float = 0.0 # enfoncement de la pose dessinée : 0 en surface, 1 entièrement sous terre

func burrow_ready() -> bool:
	var spec: Dictionary = SheetAnimations.spec_for(BURROW_EFFECT_ID)
	return not spec.is_empty() and spec.animations.has("warning") and spec.animations.has("walk") and spec.animations.has("rise")

static func burrow_entry(distance: float) -> float:
	return clampf((fposmod(distance,Model.Attackers.BURROW_CYCLE)-Model.Attackers.BURROW_SURFACE)/BURROW_IN,0.0,1.0)

## Progression de la sortie de terre : 1 hors d'une sortie. La Taupe remonte à la fin d'un cycle, ou pour la dernière case avant la forteresse.
static func burrow_exit(distance: float, length: float) -> float:
	for point in [floorf(distance/Model.Attackers.BURROW_CYCLE)*Model.Attackers.BURROW_CYCLE,length-Model.Attackers.BURROW_LAST_TILE]:
		if point > 0.0 and distance >= point and distance < point+BURROW_OUT and Model.Attackers.underground(point-0.0001,length): return (distance-point)/BURROW_OUT
	return 1.0

func burrow_sink(enemy: Dictionary) -> float:
	if int(enemy.get("type",-1)) != Model.Attackers.MOLE or not burrow_ready(): return 0.0
	return 1.0-burrow_exit(float(enemy.distance),model.enemy_route_length(enemy))

func _draw_burrow_sheet(state: String, point: Vector2, enemy: Dictionary, progress: float) -> void:
	var spec: Dictionary = SheetAnimations.spec_for(BURROW_EFFECT_ID)
	var anim: Dictionary = spec.animations[state]
	var texture: Texture2D = SheetAnimations.texture_for(BURROW_EFFECT_ID,anim)
	if texture == null: return
	var motion := EnemyWalkArt.path_motion(display_distance(enemy),model.enemy_route_points(enemy),AXIS)
	var phase: float = SheetAnimations.phase(anim,float(motion.travel),0.0,0.0,fposmod(float(enemy.id)*0.37,1.0)) if state == "walk" else clampf(progress,0.0,1.0)
	draw_set_transform(point,0.0,Vector2(route_facing(motion.direction)*SheetAnimations.base_facing(spec),1.0))
	draw_texture_rect_region(texture,SheetAnimations.destination(spec,anim),SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,phase)))
	draw_set_transform(Vector2.ZERO)

## Pose qui s'enfonce : décalée vers le bas et rognée au ras du sol (`rect` et `region` de la pose entière). La descente se mesure sur le corps (`body`), pas sur la case, dont les marges
## changent d'une planche à l'autre ; `BURROW_DEPTH` garde le rythme validé avec les planches de la v0.272.
const BURROW_DEPTH := 1.3
static func sunk_pose(rect: Rect2, region: Rect2, sink: float, body: Rect2 = rect) -> Dictionary:
	var ground: float = lerpf(body.end.y,2.0,smoothstep(0.0,0.3,sink))
	var shifted := Rect2(rect.position+Vector2(0.0,-body.position.y*BURROW_DEPTH*sink),rect.size)
	var shown: float = clampf((ground-shifted.position.y)/rect.size.y,0.0,1.0)
	return {"rect":Rect2(shifted.position.x,minf(shifted.position.y,ground),rect.size.x,rect.size.y*shown),"region":Rect2(region.position,Vector2(region.size.x,region.size.y*shown))}

## Taupe sous terre : un monticule qui avance, sans corps ni jauge, pour montrer qu'elle ne peut pas être visée.
func _draw_burrow(point: Vector2, enemy: Dictionary) -> void:
	if burrow_ready():
		var entry: float = burrow_entry(float(enemy.distance))
		if entry < 1.0:
			_burrow_sink = maxf(entry,0.001)
			_draw_pillager(point,enemy)
			_burrow_sink = 0.0
			_draw_burrow_sheet("warning",point,enemy,entry)
		else: _draw_burrow_sheet("walk",point,enemy,0.0)
		return
	var size: float = _enemy_scale(enemy)
	var mound := PackedVector2Array()
	for step in range(17):
		var angle: float = PI+PI*step/16.0
		mound.append(point+Vector2(cos(angle)*20.0,sin(angle)*12.0+1.0)*size)
	draw_colored_polygon(mound,Color("6b5442"))
	draw_polyline(mound,Color("a58a6a"),1.5,true)
	var wobble: float = sin(model.elapsed*9.0+float(enemy.id))*2.0
	draw_circle(point+Vector2(-13.0+wobble,3.0)*size,2.4,Color("c7a981"),true,-1,true)
	draw_circle(point+Vector2(13.0-wobble,3.0)*size,2.2,Color("c7a981"),true,-1,true)
	draw_circle(point+Vector2(wobble*0.5,-5.0)*size,1.8,Color("c7a981"),true,-1,true)

## Traits de vitesse derrière un ennemi poussé (charge du bouquetin, scorpion dans la tempête).
func _draw_speed_lines(point: Vector2, enemy: Dictionary) -> void:
	var distance: float = display_distance(enemy)
	var behind: Vector2 = project(model.position_at(maxf(0.0,distance-0.6),model.enemy_route_points(enemy),model.enemy_route_length(enemy)))
	if behind.is_equal_approx(point): return
	var back: Vector2 = (behind-point).normalized()
	var size: float = _enemy_scale(enemy)
	for index in range(4):
		var phase: float = fposmod(model.elapsed*3.0+float(index)/4.0,1.0)
		var from: Vector2 = point+Vector2(0.0,(-3.0-7.0*index)*size)+back*(17.0+9.0*phase)*size
		draw_line(from,from+back*17.0*size,Color(0.14,0.1,0.07,0.55*(1.0-phase*0.6)),4.5,true)
		draw_line(from,from+back*17.0*size,Color(1.0,0.96,0.78,1.0-phase*0.6),2.5,true)

## Bouclier du Cor d'alarme : bouclier à facettes de Codex (planche `idle`) dans les missions au cor, anneau provisoire sinon ; jauge au-dessus des PV.
## Dans les groupes serrés (v0.282, réglage de Codex validé), l'enveloppe et la jauge s'effacent au profit d'un écu doré de 8 × 8 px et d'une réserve courte, dessinés par-dessus les silhouettes.
const SHIELD_COMPACT_NEAR := 21.0 # voisin à cette distance à l'écran : repère compact entièrement visible
const SHIELD_COMPACT_FAR := 34.0
const SHIELD_COMPACT_FADE := 0.78 # part de l'enveloppe effacée à la fin de la transition
func alarm_compact(enemy_id: int) -> float:
	return 1.0-smoothstep(SHIELD_COMPACT_NEAR,SHIELD_COMPACT_FAR,float(alarm_crowd.get(enemy_id,INF))) if alarm_crowd.has(enemy_id) else 0.0

func _shield_ratio(enemy: Dictionary) -> float:
	var full: float = float(enemy.max_hp)*(Model.Champions.SHIELD_FRACTION if Model.Champions.has_trait(enemy,"shield") else float(model.affix_of("alarm").get("shield_percent",10))/100.0)
	return clampf(float(enemy.get("shield",0.0))/full,0.0,1.0)

func _draw_compact_shield(bar_position: Vector2, enemy: Dictionary, fade: float) -> void:
	var pin: Vector2 = bar_position.round()+Vector2(1,-2)
	var dark := Color(0.13,0.085,0.04,fade)
	var gold := Color(0.99,0.79,0.36,fade)
	draw_colored_polygon(PackedVector2Array([pin+Vector2(0,-6),pin+Vector2(8,-6),pin+Vector2(8,-2),pin+Vector2(4,2),pin+Vector2(0,-2)]),dark)
	draw_colored_polygon(PackedVector2Array([pin+Vector2(1,-5),pin+Vector2(7,-5),pin+Vector2(7,-2),pin+Vector2(4,0),pin+Vector2(1,-2)]),gold)
	draw_rect(Rect2(pin+Vector2(2,-4),Vector2(4,1)),Color(1,0.94,0.63,fade))
	draw_rect(Rect2(pin+Vector2(8,-3),Vector2(15,3)),dark)
	draw_rect(Rect2(pin+Vector2(9,-2),Vector2(maxf(1.0,ceilf(13.0*_shield_ratio(enemy))),1)),gold)

func _draw_enemy_shield(point: Vector2, enemy: Dictionary, bar_position: Vector2, compact: float = 0.0) -> void:
	var shield: float = float(enemy.get("shield",0.0))
	if shield <= 0.0: return
	var size: float = _enemy_scale(enemy)
	var idle: Dictionary = _alarm_spec().animations.idle if alarm_sheets_ready() else {}
	if idle.is_empty() or not _draw_alarm_frame("idle",point,SheetAnimations.phase(idle,0.0,model.elapsed,0.0,fposmod(float(enemy.id)*0.37,1.0)),size,alarm_crowding(int(enemy.id))*Vector2(1.0-compact*SHIELD_COMPACT_FADE,1.0)):
		draw_arc(point+Vector2(0,-16.0*size),16.0*size,0.0,TAU,28,Color(0.98,0.84,0.46,0.75),1.6,true)
	draw_rect(Rect2(bar_position+Vector2(0,-4),Vector2(24.0*_shield_ratio(enemy),2)),Color(0.98,0.84,0.46,1.0-compact))

## Champion mutant (v0.258) : aura au sol, couleur du premier trait, anneau intérieur du second. Habillage de Codex (lot d7a5ed24, validé par le porteur
## le 28 novembre 2026) : anneau segmenté blanc teinté, 44 × 19,8 px avant l'échelle de l'ennemi, au centre de l'ombre ; second trait à 77 % de la taille.
## Le contour externe pulse en temps de combat. Repère provisoire (ellipse pleine) si la texture manque.
const CHAMPION_TRAITS_TEXTURE := preload("res://assets/effects/champions/traits.png")
const CHAMPION_AURA_TEXTURE := preload("res://assets/effects/champions/aura.png")
const CHAMPION_ICON_SIZE := 11
const CHAMPION_ICON_STEP := 12
const CHAMPION_AURA_SIZE := Vector2(44.0,19.8)
const CHAMPION_AURA_INNER := 0.77

func _draw_champion_aura(point: Vector2, enemy: Dictionary) -> void:
	if not enemy.get("champion",false): return
	var traits: Array = enemy.get("traits",[])
	if traits.is_empty(): return
	var size: float = _enemy_scale(enemy)
	var color: Color = Model.Champions.COLORS.get(traits[0],Color.WHITE)
	var pulse: float = 0.5+0.5*sin(model.elapsed*4.0)
	if CHAMPION_AURA_TEXTURE != null:
		var outer: Vector2 = CHAMPION_AURA_SIZE*size
		draw_texture_rect(CHAMPION_AURA_TEXTURE,Rect2(point-outer/2.0,outer),false,Color(color,0.72+0.28*pulse))
		if traits.size() > 1:
			var inner: Vector2 = outer*CHAMPION_AURA_INNER
			draw_texture_rect(CHAMPION_AURA_TEXTURE,Rect2(point-inner/2.0,inner),false,Model.Champions.COLORS.get(traits[1],color))
		return
	var ring := PackedVector2Array()
	for index in range(24):
		var angle: float = TAU*index/24.0
		ring.append(point+Vector2(cos(angle)*17.0,sin(angle)*7.0)*size)
	draw_colored_polygon(ring,Color(color,0.22+0.12*pulse))
	ring.append(ring[0])
	draw_polyline(ring,Model.Champions.COLORS.get(traits[-1],color),1.6,true)

## Icônes des traits, à gauche de la jauge : pictogramme de Codex à taille native (cellule `index × 12` de la planche, origine arrondie au pixel) ;
## pastille de la couleur du trait et sa lettre pour un trait inconnu ou sans planche.
func _draw_champion_glyphs(enemy: Dictionary, bar_position: Vector2) -> void:
	if not enemy.get("champion",false): return
	var traits: Array = enemy.get("traits",[])
	for index in range(traits.size()):
		var center: Vector2 = bar_position+Vector2(-7.0-11.0*index,2.0)
		var cell: int = Model.Champions.TRAITS.find(str(traits[index]))
		if cell >= 0 and CHAMPION_TRAITS_TEXTURE != null:
			var origin: Vector2 = (center-Vector2.ONE*CHAMPION_ICON_SIZE/2.0).round()
			draw_texture_rect_region(CHAMPION_TRAITS_TEXTURE,Rect2(origin,Vector2.ONE*CHAMPION_ICON_SIZE),Rect2(cell*CHAMPION_ICON_STEP,0,CHAMPION_ICON_SIZE,CHAMPION_ICON_SIZE))
			continue
		draw_circle(center,5.5,Color(0.08,0.06,0.05,0.9),true,-1,true)
		draw_circle(center,4.5,Model.Champions.COLORS.get(traits[index],Color.WHITE),true,-1,true)
		var glyph: String = Model.Champions.GLYPHS.get(traits[index],"?")
		var width: float = font.get_string_size(glyph,HORIZONTAL_ALIGNMENT_LEFT,-1,8).x
		draw_string(font,center+Vector2(-width/2.0,3.0),glyph,HORIZONTAL_ALIGNMENT_LEFT,-1,8,Color(0.08,0.06,0.05))

func _draw_seamist() -> void:
	if model == null or not model.mist_enabled(): return
	var status: Dictionary = model.mist_status()
	if status.is_empty(): return
	var board: Vector2i = model.map_definition.size
	var area := PackedVector2Array()
	for corner in [Vector2.ZERO,Vector2(board.x,0),Vector2(board.x,board.y),Vector2(0,board.y)]: area.append(project(corner))
	# Habillage de Codex : planches de l'effet `effect.seamist`, étirées sur l'emprise du plateau (avertissement en progression, brume en boucle sur le temps de combat).
	var spec: Dictionary = SheetAnimations.spec_for(SEAMIST_EFFECT_ID)
	var sheet_name: String = "warning" if status.state == "warning" else "mist"
	if not spec.is_empty() and spec.animations.has(sheet_name):
		var anim: Dictionary = spec.animations[sheet_name]
		var texture: Texture2D = SheetAnimations.texture_for(SEAMIST_EFFECT_ID,anim)
		if texture != null:
			var bounds := Rect2(area[0],Vector2.ZERO)
			for point in area: bounds = bounds.expand(point)
			var progress_value: float = clampf(1.0-float(status.remaining)/float(model.affix_of("seamist").warning),0.0,1.0) if status.state == "warning" else 0.0
			var region: Rect2 = SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,SheetAnimations.phase(anim,0.0,model.elapsed,progress_value)))
			draw_texture_rect_region(texture,bounds,region)
			return
	if status.state == "warning":
		var progress: float = clampf(1.0-float(status.remaining)/float(model.affix_of("seamist").warning),0.0,1.0)
		var outline: PackedVector2Array = area.duplicate();outline.append(outline[0])
		draw_polyline(outline,Color(0.85,0.93,0.96,0.25+0.5*progress),2.0+4.0*progress,true)
	else:
		draw_colored_polygon(area,Color(0.85,0.93,0.97,0.28))
		var clock: float = model.elapsed
		for index in range(8):
			var lane: float = fposmod(float(index)*0.381966,1.0)
			var shift: float = fposmod(clock*0.12+float(index)*0.211,1.0)
			var start: Vector2 = project(Vector2(float(board.x)*(shift*1.2-0.1),float(board.y)*lane))
			draw_line(start,start+Vector2(60,-12),Color(0.95,0.98,1.0,0.35),6.0,true)

## Remous au pied de Gueule-de-Vase quand elle est dans l'eau et qu'il lui manque des PV (effet `effect.regeneration`).
## La phase suit le temps de combat. Le dessin se fait dans le repère de l'ennemi, pieds à l'origine.
func _draw_regeneration_swirl(enemy: Dictionary) -> void:
	if enemy.get("type",1) != Model.Drowned.TYPE or not SheetAnimations.has_animation(REGEN_EFFECT_ID,"regen"): return
	if not model.enemy_in_water(enemy) or float(enemy.hp) >= float(enemy.get("max_hp",enemy.hp)): return
	var spec: Dictionary = SheetAnimations.spec_for(REGEN_EFFECT_ID)
	var anim: Dictionary = spec.animations.regen
	var texture: Texture2D = SheetAnimations.texture_for(REGEN_EFFECT_ID,anim)
	if texture == null: return
	var region: Rect2 = SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,SheetAnimations.phase(anim,0.0,model.elapsed,0.0,fposmod(float(enemy.id)*0.37,1.0))))
	draw_texture_rect_region(texture,SheetAnimations.destination(spec,anim),region)

## Mort d'un ennemi par planche : jouée une fois à l'endroit de l'élimination, dans le sens du chemin.
func _draw_sheet_death(id: String, state: String, event: Dictionary, age: float) -> void:
	var spec: Dictionary = SheetAnimations.spec_for(id)
	var anim: Dictionary = spec.animations[state]
	if age < 0.0 or age >= float(anim.duration): return
	var texture: Texture2D = SheetAnimations.texture_for(id,anim)
	if texture == null: return
	var enemy := {"type":event.type,"route_id":event.get("route_id","")}
	var route_points: Array[Vector2] = model.enemy_route_points(enemy)
	var motion := EnemyWalkArt.path_motion(float(event.get("distance",0.0)),route_points,AXIS)
	var side: float = 1.0 if SheetAnimations.is_four_view(spec) else route_facing(motion.direction)*SheetAnimations.base_facing(spec) # quatre vues : pas de miroir
	draw_set_transform(project(event.point),0.0,Vector2(side,1.0)*_enemy_scale(enemy))
	var region: Rect2 = SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,SheetAnimations.phase(anim,0.0,0.0,age)))
	draw_texture_rect_region(texture,SheetAnimations.destination(spec,anim),region)
	draw_set_transform(Vector2.ZERO)

## Horloge des animations d'ambiance (pulsation du bandeau d'affixe, traînées des vents contraires) : figée pendant les captures automatiques.
func _ambient_clock() -> float:
	return 0.0 if frozen_ambient else Time.get_ticks_msec()/1000.0

## Défenseurs revendus : l'animation `sell` joue à leur ancien emplacement.
func _stage_sold_defenders() -> void:
	var now: float = Time.get_ticks_msec()/1000.0
	for ghost in _sold_ghosts:
		var id: String = SheetAnimations.defender_id(int(ghost.type))
		var spec: Dictionary = SheetAnimations.spec_for(id)
		var age: float = now-float(ghost.start)
		if spec.is_empty() or SheetAnimations.defender_state(spec,{"sell_age":age}) != "sell": continue
		var point: Vector2 = project(_map_slots()[int(ghost.slot)])
		_at(point.y,STAGE_ABOVE,"sold",_draw_sheet_defender.bind(point,id,spec,{"sell_age":age}))

## Rafales au sol des Vents contraires (lot 208a6aa de Codex, validé par le porteur le 22 novembre 2026) : la planche
## `effect.headwinds/idle` (60 images, 24 par seconde, boucle de 2,5 s) est étirée sur le rectangle des quatre coins projetés
## du plateau, sous le décor et les unités, pendant le combat seulement. Sa phase suit `model.elapsed` : elle suit la vitesse
## du jeu et s'arrête avec la pause. Le bandeau reste affiché en préparation.
func headwinds_sheet_visible() -> bool:
	if model == null or model.affix_of("headwinds").is_empty() or not model.active: return false
	if not SheetAnimations.has_animation(HEADWINDS_EFFECT_ID,"idle"): return false
	return SheetAnimations.texture_for(HEADWINDS_EFFECT_ID,SheetAnimations.spec_for(HEADWINDS_EFFECT_ID).animations.idle) != null

func headwinds_area() -> Rect2:
	var board := Vector2(model.map_definition.size)
	var bounds := Rect2(project(Vector2.ZERO),Vector2.ZERO)
	for corner in [Vector2(board.x,0),board,Vector2(0,board.y)]: bounds = bounds.expand(project(corner))
	return bounds

func headwinds_frame() -> int:
	var anim: Dictionary = SheetAnimations.spec_for(HEADWINDS_EFFECT_ID).animations.idle
	return SheetAnimations.frame_index(anim,SheetAnimations.phase(anim,0.0,model.elapsed,0.0))

func _draw_headwinds_sheet() -> void:
	if not headwinds_sheet_visible(): return
	var anim: Dictionary = SheetAnimations.spec_for(HEADWINDS_EFFECT_ID).animations.idle
	draw_texture_rect_region(SheetAnimations.texture_for(HEADWINDS_EFFECT_ID,anim),headwinds_area(),SheetAnimations.frame_region(anim,headwinds_frame()))

## Repli si la planche des rafales manque : traînées claires provisoires qui traversent le plateau à contre-courant des défenseurs.
func _draw_headwinds() -> void:
	if model == null or model.affix_of("headwinds").is_empty(): return
	if SheetAnimations.has_animation(HEADWINDS_EFFECT_ID,"idle") and SheetAnimations.texture_for(HEADWINDS_EFFECT_ID,SheetAnimations.spec_for(HEADWINDS_EFFECT_ID).animations.idle) != null: return
	var board := Vector2(model.map_definition.size)
	var clock: float = _ambient_clock()
	for index in range(16):
		var lane: float = fposmod(float(index)*0.381966,1.0)
		var progress: float = fposmod(clock*0.22+float(index)*0.137,1.0)
		var start: Vector2 = project(Vector2(board.x*(1.05-1.1*progress),board.y*lane))
		var alpha: float = sin(progress*PI)*0.32
		draw_line(start,start+Vector2(-26,-5),Color(0.9,0.97,1.0,alpha),1.5,true)
		draw_line(start+Vector2(-6,3),start+Vector2(-20,0),Color(0.9,0.97,1.0,alpha*0.6),1.0,true)

## Repère fonctionnel provisoire de l'affixe Éruptions : l'habillage (lave, cendres) revient à Codex (TODO_VISUELS.md).
func _eruption_warning_sheet() -> bool:
	return SheetAnimations.has_animation(ERUPTION_EFFECT_ID,"warning")

## Avertissement des Éruptions par planche (effet « effect.eruption ») : au sol, sous les unités, pendant l'état `warning`.
## La progression 0 → 1 vient du jeu (`1 - remaining / warning`), donc suit la vitesse et la pause.
## Éruption : l'alerte au bord du socle juste avant son défenseur, les cendres juste après.
func _stage_eruption() -> void:
	if not model.eruption_enabled(): return
	var status: Dictionary = model.eruption_status()
	if status.is_empty(): return
	var depth: float = project(_map_slots()[status.slot]).y
	_at(depth,STAGE_BEHIND,"eruption_warning",_draw_eruption_warning)
	_at(depth,STAGE_ABOVE,"eruption",_draw_eruption)
	_at(depth,STAGE_ABOVE,"eruption_badge",_draw_eruption_badge.bind(project(_map_slots()[status.slot]),int(model.defenders[status.slot].type),str(status.state)))

## Repère des Éruptions au-dessus du défenseur visé (v0.289, maquette ffe021e3 de Codex, intégration demandée par le porteur le 1er décembre 2026 : « Oui, intègre-le ») : pictogramme
## de la phase dans un médaillon, orange pendant l'annonce et rouge pendant l'arrêt, à 14 px au-dessus du haut de la pose fixe (hauteur stable pendant les gestes). Même profondeur que le
## défenseur, après ses cendres. Remplace le numéro d'emplacement du bandeau, qui ne se lit plus sur le plateau depuis la v0.286.
const ERUPTION_BADGE_RADIUS := 11.0
const ERUPTION_BADGE_ICON := 18.0
const ERUPTION_BADGE_LIFT := 14.0
const ERUPTION_BADGE_FILL := Color(0.07,0.09,0.08,0.96)
const ERUPTION_BADGE_COLORS: Dictionary = {"warning":Color(1.0,0.62,0.16),"active":Color(0.95,0.32,0.26)}

static func eruption_badge_center(point: Vector2, type: int) -> Vector2:
	return point+Vector2(0.0,defender_art(type).destination(type).position.y-ERUPTION_BADGE_LIFT)

func _draw_eruption_badge(point: Vector2, type: int, state: String) -> void:
	var center: Vector2 = eruption_badge_center(point,type)
	var accent: Color = ERUPTION_BADGE_COLORS[state]
	draw_colored_polygon(PackedVector2Array([center+Vector2(-3.5,ERUPTION_BADGE_RADIUS-1.5),center+Vector2(3.5,ERUPTION_BADGE_RADIUS-1.5),center+Vector2(0.0,ERUPTION_BADGE_RADIUS+3.0)]),accent)
	draw_circle(center,ERUPTION_BADGE_RADIUS,accent,true,-1,true)
	draw_circle(center,ERUPTION_BADGE_RADIUS-1.6,ERUPTION_BADGE_FILL,true,-1,true)
	draw_texture_rect(affix_icon({"id":"eruptions","state":state}),Rect2(center-Vector2.ONE*ERUPTION_BADGE_ICON*0.5,Vector2.ONE*ERUPTION_BADGE_ICON),false)

func _draw_eruption_warning() -> void:
	if model == null or not model.eruption_enabled() or not _eruption_warning_sheet(): return
	var status: Dictionary = model.eruption_status()
	if status.is_empty() or status.state != "warning": return
	var spec: Dictionary = SheetAnimations.spec_for(ERUPTION_EFFECT_ID)
	var anim: Dictionary = spec.animations.warning
	var texture: Texture2D = SheetAnimations.texture_for(ERUPTION_EFFECT_ID,anim)
	if texture == null: return
	var progress: float = clampf(1.0-float(status.remaining)/float(model.affix_of("eruptions").warning),0.0,1.0)
	var region: Rect2 = SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,SheetAnimations.phase(anim,0.0,0.0,progress)))
	draw_set_transform(project(_map_slots()[status.slot]),0.0,Vector2.ONE)
	draw_texture_rect_region(texture,SheetAnimations.destination(spec,anim),region)
	draw_set_transform(Vector2.ZERO)

func _draw_eruption() -> void:
	if model == null or not model.eruption_enabled(): return
	var status: Dictionary = model.eruption_status()
	if status.is_empty(): return
	if status.state == "warning" and _eruption_warning_sheet(): return # Remplacé par la planche d'avertissement, dessinée sous les unités.
	var center: Vector2 = project(_map_slots()[status.slot])
	# Désactivation par planche (effet `effect.eruption`, animation `disabled`) : cendres au-dessus des pieds, âge = durée − temps restant.
	if status.state == "active" and SheetAnimations.has_animation(ERUPTION_EFFECT_ID,"disabled"):
		var spec: Dictionary = SheetAnimations.spec_for(ERUPTION_EFFECT_ID)
		var anim: Dictionary = spec.animations.disabled
		var texture: Texture2D = SheetAnimations.texture_for(ERUPTION_EFFECT_ID,anim)
		if texture != null:
			var age: float = float(model.affix_of("eruptions").duration)-float(status.remaining)
			var region: Rect2 = SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,SheetAnimations.phase(anim,0.0,0.0,age)))
			draw_set_transform(center,0.0,Vector2.ONE)
			draw_texture_rect_region(texture,SheetAnimations.destination(spec,anim),region)
			draw_set_transform(Vector2.ZERO)
			return
	var diamond := PackedVector2Array([center+Vector2(-26,0),center+Vector2(0,-13),center+Vector2(26,0),center+Vector2(0,13)])
	if status.state == "warning":
		var pulse: float = 0.5+0.5*sin(model.elapsed*9.0)
		draw_colored_polygon(diamond,Color(1.0,0.42,0.08,0.22+0.28*pulse))
		draw_polyline(PackedVector2Array([diamond[0],diamond[1],diamond[2],diamond[3],diamond[0]]),Color(1.0,0.55,0.15,0.95),3.0,true)
	else:
		draw_colored_polygon(diamond,Color(0.1,0.08,0.08,0.82))
		for index in range(5):
			var drift := Vector2(sin(index*2.1+model.elapsed*1.3)*9.0,-14.0-index*4.0+cos(index*1.7+model.elapsed)*2.0)
			draw_circle(center+drift,10.0-index,Color(0.36,0.34,0.33,0.55))

## Bandeau d'affixe de la mission (lisibilité, v0.223) : annonce, compte à rebours et effet de l'événement en cours, au-dessus du plateau.
## Retourne {} sans affixe actif ; sinon {"text", "state" ("warning", "active" ou "permanent"), "fraction" (temps restant / durée de la phase)}.
## Habillage du Cor d'alarme (lot Codex 1ceb2750, validé par le porteur le 28 novembre 2026 ; lisibilité des boucliers en groupe à affiner ensuite) :
## cor dans le bandeau (`warning` en progression pendant l'annonce, `spawn` à l'impulsion puis dernière pose tenue), éclat d'application (`level_up`)
## suivi sur l'ennemi, bouclier à facettes (`idle`) tant que la réserve tient, éclats de rupture (`death`). Contour et éclat atténués quand un autre
## ennemi est proche à l'écran (entre 46 et 15 px : opacité de 0,94 à 0,42, échelle de 1 à 0,80). Rendu seulement, sur le temps de combat.
const ALARM_EFFECT_ID := "effect.alarm"
const ALARM_BANNER_SCALE := 0.44
const ALARM_BANNER_OFFSET := Vector2(-1,1)
const ALARM_CROWD_FAR := 46.0
const ALARM_CROWD_NEAR := 15.0
var alarm_crowd: Dictionary = {} # identifiant d'ennemi -> distance à l'écran du voisin le plus proche, recalculée à chaque image

func _alarm_spec() -> Dictionary:
	return SheetAnimations.spec_for(ALARM_EFFECT_ID)

## Vrai si la mission a le Cor d'alarme (biome ou rappel) et si les cinq planches sont présentes ; sinon les repères provisoires restent.
func alarm_sheets_ready() -> bool:
	if model == null or model.affix_of("alarm").is_empty(): return false
	var spec: Dictionary = _alarm_spec()
	if spec.is_empty(): return false
	for sheet_name in ["warning","spawn","level_up","idle","death"]:
		if not spec.animations.has(sheet_name) or SheetAnimations.texture_for(ALARM_EFFECT_ID,spec.animations[sheet_name]) == null: return false
	return true

## Atténuation dans les groupes : [opacité, échelle] selon la distance au voisin le plus proche.
static func alarm_crowd_factor(distance: float) -> Vector2:
	var t: float = clampf((ALARM_CROWD_FAR-distance)/(ALARM_CROWD_FAR-ALARM_CROWD_NEAR),0.0,1.0)
	return Vector2(lerpf(0.94,0.42,t),lerpf(1.0,0.80,t))

func alarm_crowding(enemy_id: int) -> Vector2:
	return alarm_crowd_factor(float(alarm_crowd.get(enemy_id,INF)))

func _update_alarm_crowd(points: Dictionary) -> void:
	alarm_crowd.clear()
	if not alarm_sheets_ready(): return
	var ids: Array = points.keys()
	for a in ids:
		var nearest: float = INF
		for b in ids:
			if a != b: nearest = minf(nearest,(points[a] as Vector2).distance_to(points[b]))
		alarm_crowd[a] = nearest

## Une image d'une planche du cor, ancrée au point donné ; faux si les planches manquent.
func _draw_alarm_frame(sheet_name: String, point: Vector2, cycle: float, size: float, crowd: Vector2 = Vector2(1.0,1.0)) -> bool:
	if not alarm_sheets_ready(): return false
	var spec: Dictionary = _alarm_spec()
	var anim: Dictionary = spec.animations[sheet_name]
	draw_set_transform(point,0.0,Vector2.ONE*size*crowd.y)
	draw_texture_rect_region(SheetAnimations.texture_for(ALARM_EFFECT_ID,anim),SheetAnimations.destination(spec,anim),SheetAnimations.frame_region(anim,SheetAnimations.frame_index(anim,clampf(cycle,0.0,0.9999) if sheet_name != "idle" else cycle)),Color(1,1,1,crowd.x))
	draw_set_transform(Vector2.ZERO)
	return true

## Éclat d'application (`level_up`) ou de rupture (`death`) suivi sur l'ennemi par son identifiant, position de l'événement en repli.
func _stage_alarm_event(sheet_name: String, event: Dictionary, age: float) -> bool:
	if not alarm_sheets_ready(): return false
	var duration: float = float(_alarm_spec().animations[sheet_name].duration)
	if age >= duration: return true
	var id: int = int(event.get("enemy_id",-1))
	var point: Vector2 = project(event.at)
	var size: float = 1.0
	for enemy in model.enemies:
		if int(enemy.id) == id:
			point = project(model.position_at(display_distance(enemy),model.enemy_route_points(enemy),model.enemy_route_length(enemy)))
			size = _enemy_scale(enemy)
	_at(point.y,STAGE_ABOVE,"alarm",_draw_alarm_frame.bind(sheet_name,point,age/duration,size,alarm_crowding(id)))
	return true

## Cor dans le bandeau : annonce en progression, puis ondes de l'impulsion et dernière pose tenue jusqu'à la fin du bandeau.
func _draw_alarm_banner_horn(banner: Dictionary, icon: Vector2) -> bool:
	if str(banner.get("id","")) != "alarm" or not alarm_sheets_ready(): return false
	var spec: Dictionary = _alarm_spec()
	var cycle: float = 1.0-float(banner.fraction)
	var sheet_name: String = "warning"
	if banner.state != "warning":
		sheet_name = "spawn"
		cycle = minf(1.0,(1.0-float(banner.fraction))*Model.BIOME_PULSE_DISPLAY/float(spec.animations.spawn.duration))
	return _draw_alarm_frame(sheet_name,icon+ALARM_BANNER_OFFSET,cycle,ALARM_BANNER_SCALE)

static func affix_banner(model) -> Dictionary:
	if model == null: return {}
	var banners: Array[Dictionary] = [affix_banner_for(model,model.combat_affix),affix_banner_for(model,model.active_recalled_affix(),true)]
	for state in ["active","warning","permanent"]:
		for banner in banners:
			if not banner.is_empty() and banner.state == state: return banner
	return {}

## Bandeau d'un affixe : celui du biome ou, préfixé « Rappel », l'affixe rappelé de l'Héroïque (v0.259).
static func affix_banner_for(model, affix: Dictionary, recalled: bool = false) -> Dictionary:
	if model == null or affix.is_empty(): return {}
	var id: String = str(affix.get("id",""))
	var prefix: String = "Rappel · " if recalled else ""
	if id == "headwinds":
		return {"id":id,"text":prefix+"Vents contraires · cadence −%d %%" % (100-int(affix.cadence_percent)),"state":"permanent","fraction":1.0}
	var status: Dictionary = {}
	var name: String = ""
	var effect: String = ""
	match id:
		"flood","miasma","alarm","updraft","souldrain":
			status = model.biome_affix_status(id);name = Model.Campaign.BIOME_AFFIX_NAMES[id];effect = Model.Campaign.biome_affix_effect(affix)
		"eruptions":
			status = model.eruption_status();name = "Éruption" # le défenseur visé porte le médaillon sur le plateau (v0.289)
		"sandstorm":
			status = model.storm_status();name = "Tempête de sable";effect = "portée −%d %%" % int(affix.range_percent)
		"seamist":
			status = model.mist_status();name = "Brume marine";effect = "or −%d %%" % int(affix.gold_percent)
		"rockfall":
			status = model.rockfall_status();name = "Éboulement"
			if not status.is_empty():
				if model.routes.size() < 2: effect = "l'entrée sera bloquée" if status.state == "warning" else "entrée bloquée"
				else:
					for index in range(model.routes.size()):
						if str(model.routes[index].id) == str(status.route_id): effect = "entrée %d %s" % [index+1,"sera bloquée" if status.state == "warning" else "bloquée"]
	if status.is_empty(): return {}
	var remaining: float = maxf(0.0,float(status.remaining))
	var warning: bool = status.state == "warning"
	var phase_length: float = float(affix.warning) if warning else float(affix.get("duration",Model.BIOME_PULSE_DISPLAY))
	var text: String = ("%s dans %d s" % [name,int(ceil(remaining))]) if warning else ("%s · encore %d s" % [name,int(ceil(remaining))])
	if not warning and not affix.has("duration"): text = name # Impulsion instantanée : pas de durée à afficher.
	if id == "updraft" and recalled and warning: # forme courte : l'annonce du rappel, plus longue, coupait « case » à droite (v0.280)
		effect = "bond %d case%s" % [int(affix.get("tiles",1)),"s" if int(affix.get("tiles",1)) > 1 else ""]
	if id == "eruptions" and not warning: text = "%s · %d s d'arrêt" % [name,int(ceil(remaining))]
	if not effect.is_empty(): text += " · " + effect
	return {"text":prefix+text,"state":str(status.state),"fraction":clampf(remaining/phase_length,0.0,1.0) if phase_length > 0.0 else 0.0,"id":id}

## Place commune du bandeau d'affixe (v0.241, après les missions 36 et 39 des Vents contraires et 173, 177 et 178 de la Brume marine) :
## une place fixe, la même pour tous les affixes et toutes les cartes, dans la bande du haut de l'écran, entre le titre et le bloc
## d'informations de droite (faction et vague, talents, fiche d'ennemi : 892 à 1260 px, 24 à 292 px). Elle reste hors du plateau
## (sommet à 174 px) et au-dessus des étiquettes d'entrée (zone à partir de 64 px), sur l'axe de l'annonce de vague de main.gd
## (350 à 870 px, 24 à 78 px). Le bandeau s'efface tant que cette annonce est affichée (`top_notice_visible`).
## Remplace le placement glissant de la v0.239, qui finissait sur le plateau quand les étiquettes occupaient le haut de la carte.
const AFFIX_BANNER_SIZE := Vector2(430,34)
const AFFIX_BANNER_AREA := Rect2(Vector2(395,24),AFFIX_BANNER_SIZE)
const AFFIX_BANNER_HUD := Rect2(892,24,368,268)
var top_notice_visible: bool = false
static func affix_banner_area() -> Rect2:
	return AFFIX_BANNER_AREA

func affix_banner_shown() -> bool:
	return not top_notice_visible and not affix_banner(model).is_empty()

## Pictogrammes du bandeau (v0.280, dessins de Codex validés) : annonce puis activité, ou une seule image pour un affixe permanent. Le Cor d'alarme garde son cor animé sur le plateau ;
## dans le bandeau, ses deux pictogrammes du lot 5B (v0.323, maquette de Codex 7098806a, acceptée par le porteur le 11 décembre 2026).
const AFFIX_ICONS: Dictionary = {
	"alarm":[preload("res://assets/ui/combat/affixes/cor_warning_24.png"),preload("res://assets/ui/combat/affixes/cor_active_24.png")],
	"flood":[preload("res://assets/ui/combat/affixes/crue_warning_24.png"),preload("res://assets/ui/combat/affixes/crue_active_24.png")],
	"headwinds":[preload("res://assets/ui/combat/affixes/vents_permanent_24.png")],
	"miasma":[preload("res://assets/ui/combat/affixes/vapeurs_warning_24.png"),preload("res://assets/ui/combat/affixes/vapeurs_active_24.png")],
	"eruptions":[preload("res://assets/ui/combat/affixes/eruption_warning_24.png"),preload("res://assets/ui/combat/affixes/eruption_active_24.png")],
	"sandstorm":[preload("res://assets/ui/combat/affixes/tempete_warning_24.png"),preload("res://assets/ui/combat/affixes/tempete_active_24.png")],
	"rockfall":[preload("res://assets/ui/combat/affixes/eboulement_warning_24.png"),preload("res://assets/ui/combat/affixes/eboulement_active_24.png")],
	"updraft":[preload("res://assets/ui/combat/affixes/courants_warning_24.png"),preload("res://assets/ui/combat/affixes/courants_active_24.png")],
	"seamist":[preload("res://assets/ui/combat/affixes/brume_warning_24.png"),preload("res://assets/ui/combat/affixes/brume_active_24.png")],
	"souldrain":[preload("res://assets/ui/combat/affixes/drain_warning_24.png"),preload("res://assets/ui/combat/affixes/drain_active_24.png")]
}
static func affix_icon(banner: Dictionary) -> Texture2D:
	var icons: Array = AFFIX_ICONS.get(str(banner.get("id","")),[])
	return null if icons.is_empty() else icons[0 if icons.size() == 1 or banner.state == "warning" else 1]

func _draw_affix_banner() -> void:
	if not affix_banner_shown(): return
	var banner: Dictionary = affix_banner(model)
	var font: Font = ThemeDB.fallback_font
	var size := AFFIX_BANNER_SIZE
	var area: Rect2 = affix_banner_area()
	var warning: bool = banner.state == "warning"
	var pulse: float = 0.5+0.5*sin(_ambient_clock()*8.0)
	var accent: Color = Color(1.0,0.62,0.16) if warning else Color(0.95,0.32,0.26) if banner.state == "active" else Color(0.6,0.8,0.95)
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.07,0.09,0.08,0.88)
	box.border_color = Color(accent,0.55+0.45*pulse) if warning else accent
	box.set_border_width_all(2)
	box.set_corner_radius_all(7)
	draw_style_box(box,area)
	# Pictogramme : triangle d'alerte (annonce), disque plein (en cours), vague (permanent).
	var icon: Vector2 = area.position+Vector2(20,17)
	var picture: Texture2D = affix_icon(banner)
	if picture != null: draw_texture(picture,icon-Vector2(12,12))
	elif _draw_alarm_banner_horn(banner,icon): pass
	elif banner.state == "permanent":
		draw_arc(icon,7.0,0.0,TAU,16,accent,2.0,true)
	else:
		draw_colored_polygon(PackedVector2Array([icon+Vector2(0,-9),icon+Vector2(9,7),icon+Vector2(-9,7)]),accent)
		draw_string(font,icon+Vector2(-3,6),"!",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color(0.1,0.07,0.04))
	draw_string(font,area.position+Vector2(38,22),str(banner.text),HORIZONTAL_ALIGNMENT_LEFT,size.x-48.0,15,Color(0.97,0.95,0.88))
	if banner.state != "permanent":
		draw_rect(Rect2(area.position+Vector2(8,size.y-6),Vector2((size.x-16.0)*float(banner.fraction),3)),accent)

func _draw_valley_water() -> void:
	# La rivière et le pont sont des éléments visuels, sans collision.
	polygon([Vector2(5.86,0),Vector2(7.14,0),Vector2(7.14,10),Vector2(5.86,10)],Color("68755a"))
	polygon([Vector2(6, 0), Vector2(7, 0), Vector2(7, 10), Vector2(6, 10)], Color("407b7d"))
	polygon([Vector2(6.76,0),Vector2(7,0),Vector2(7,10),Vector2(6.76,10)],Color("315e67"))
	for y in range(10):
		draw_line(project(Vector2(6.16,y+0.24)),project(Vector2(6.52,y+0.28)),Color("83b7ab"),1.2,true)
		draw_line(project(Vector2(6.45,y+0.65)),project(Vector2(6.82,y+0.68)),Color("659c9c"),1.2,true)

func _draw_valley_bridge() -> void:
	polygon([Vector2(5.8, 6.55), Vector2(7.2, 6.55), Vector2(7.2, 7.45), Vector2(5.8, 7.45)], Color("77654c"))
	for plank in range(8):
		var x: float = 5.85 + plank * 0.18
		draw_line(project(Vector2(x, 6.6)), project(Vector2(x, 7.4)), Color("b29a6b"), 2)
	for bank in [6.55,7.45]:
		var first: Vector2 = project(Vector2(5.8,bank))
		var last: Vector2 = project(Vector2(7.2,bank))
		draw_line(first+Vector2(0,-5),last+Vector2(0,-5),Color("c3aa78"),2,true)
		for post in [first,last]: draw_line(post,post+Vector2(0,-8),Color("725c42"),3,true)

## Le Paladin renforce-t-il vraiment cet emplacement ? Même règle que `guardian_aura` du modèle, pour les seuls Paladins.
func paladin_reaches(slot: int) -> bool:
	for source in range(model.defenders.size()):
		if source == slot or int(model.defenders[source].get("type",-1)) != PALADIN_TYPE: continue
		if model.slots[source].distance_to(model.slots[slot]) <= float(Model.ROSTER[PALADIN_TYPE].aura_radius)+Model.EPS: return true
	return false

## Rayon de soutien du Paladin sélectionné : un segment sur deux du contour au sol. Le cercle plein, plus petit, reste sa portée d'attaque.
func _draw_paladin_reach(source: Vector2) -> void:
	var ring: PackedVector2Array = range_outline(source,float(Model.ROSTER[PALADIN_TYPE].aura_radius))
	for index in range(0,ring.size()-1,2): draw_line(ring[index],ring[index+1],Color(0.68,0.84,0.96,0.72),1.5,true)

## Âge du cri de guerre de cet emplacement (négatif : aucun cri). Une fois, à la première vague qui suit le placement.
func warlord_cry_age(slot: int) -> float:
	if model == null or not model.active or slot < 0 or slot >= model.defenders.size(): return -1.0
	var defender: Dictionary = model.defenders[slot]
	if int(defender.get("type",-1)) != WARLORD_TYPE or int(model.bought_waves.get(defender.get("instance_id",-1),-1)) != int(model.wave): return -1.0
	return maxf(-1.0,model.elapsed-WARLORD_CRY_START)

## Deux ondes cuivrées au sol, de 0,12 case au rayon réel de l'aura.
func _draw_warlord_cries() -> void:
	for slot in range(model.defenders.size()):
		var age: float = warlord_cry_age(slot)
		if age < 0.0 or age > WARLORD_CRY: continue
		for index in range(WARLORD_CRY_WAVES.size()):
			var progress: float = (age-WARLORD_CRY_WAVES[index])/WARLORD_CRY_SPREAD
			if progress < 0.0 or progress > 1.0: continue
			var radius: float = lerpf(0.12,float(Model.ROSTER[WARLORD_TYPE].aura_radius),progress)
			var line := PackedVector2Array()
			for step in range(73): line.append(project(_map_slots()[slot]+Vector2.from_angle(TAU*step/72.0)*radius)+Vector2(0,1))
			var alpha: float = sin(PI*progress)*(0.85 if index == 0 else 0.42)
			draw_polyline(line,Color(0.86,0.26,0.08,alpha*0.23),6.0,true)
			draw_polyline(line,Color(1.0,0.72,0.34,alpha),1.6,true)

## Progression du signal d'un allié renforcé par le Seigneur en `source` (négative hors du rayon ou avant l'arrivée de la première onde, plus de 1 après).
func warlord_rally(source: int, slot: int) -> float:
	var age: float = warlord_cry_age(source)
	if age < 0.0 or source == slot or model.defenders[slot].is_empty(): return -1.0
	var distance: float = model.slots[source].distance_to(model.slots[slot])
	var radius: float = float(Model.ROSTER[WARLORD_TYPE].aura_radius)
	if distance > radius+Model.EPS: return -1.0
	return (age-WARLORD_CRY_WAVES[0]-WARLORD_CRY_SPREAD*distance/radius)/WARLORD_CRY_ALLY

## Anneau et deux chevrons qui montent autour de l'allié renforcé, à l'arrivée de la première onde.
func _draw_warlord_rally(slot: int) -> void:
	for source in range(model.defenders.size()):
		var t: float = warlord_rally(source,slot)
		if t < 0.0 or t > 1.0: continue
		var foot: Vector2 = project(_map_slots()[slot])
		var alpha: float = sin(PI*t)
		var ring := PackedVector2Array()
		for step in range(33): ring.append(foot+Vector2.from_angle(TAU*step/32.0)*Vector2(14.0+4.0*t,7.0))
		draw_polyline(ring,Color(1.0,0.71,0.34,alpha),2.1,true)
		for side in [-1,1]:
			var tip: Vector2 = foot+Vector2(17*side,-11.0-20.0*t)
			draw_polyline(PackedVector2Array([tip+Vector2(-3,3),tip,tip+Vector2(3,3)]),Color(1.0,0.82,0.49,alpha),1.5,true)

## Frappe du Seigneur : éclat au contact de la lame, étincelle retenue au sol, vol rectiligne puis impact.
func _stage_warlord_strike(shot: Dictionary, age: float) -> void:
	var contact: float = age-WARLORD_CONTACT
	var time: float = age-launch_delay(shot)
	var flight: float = flight_time(shot)
	if contact < 0.0 or time > flight+0.18: return
	var from: float = project(shot.from).y
	if contact < 0.16: _at(from,STAGE_ABOVE,"impact",_draw_warlord_contact.bind(shot_origin(shot),contact/0.16))
	var depth: float = from
	if time >= flight: depth = hit_depth(arrival_point(shot),float(shot.get("time",0.0)),int(shot.get("target_id",-1)))
	elif time >= 0.0:
		var start: Vector2 = shot_origin(shot)
		var end: Vector2 = arrival_point(shot)+Vector2(0,-9)
		depth = lerpf(from,arrival_point(shot).y,time/flight)
		if start.distance_to(start.lerp(end,time/flight)) < SHOT_MUZZLE_REACH or (end.x-start.x)*shot_facing(shot) <= WARLORD_NEAR: depth = maxf(depth,from)
	_at(depth,STAGE_ABOVE,"projectile" if time < flight else "impact",_draw_warlord_strike.bind(shot,age))

func _draw_warlord_contact(start: Vector2, burst: float) -> void:
	draw_set_transform(start,0.0,Vector2(1.0,0.44))
	draw_arc(Vector2.ZERO,3.0+7.0*burst,0.0,TAU,18,Color(0.90,0.56,0.30,(1.0-burst)*0.65),1.4,true)
	draw_set_transform(Vector2.ZERO)
	for index in range(5):
		var ray: Vector2 = Vector2.from_angle(-PI*(0.15+0.7*float(index)/4.0))
		var tip: Vector2 = start+ray*(1.0+10.0*burst)
		draw_line(tip,tip+ray*(4.5-1.5*burst),Color(1.0,0.67,0.25,1.0-burst),1.4,true)

func _draw_warlord_strike(shot: Dictionary, age: float) -> void:
	var contact: float = age-WARLORD_CONTACT
	var time: float = age-launch_delay(shot)
	var flight: float = flight_time(shot)
	if contact < 0.0 or time > flight+0.18: return
	var start: Vector2 = shot_origin(shot)
	if time < 0.0:
		draw_circle(start,3.0,Color(1.0,0.61,0.24,0.85),true,-1,true)
		draw_circle(start,1.6,Color(1.0,0.93,0.65),true,-1,true)
		return
	var end: Vector2 = arrival_point(shot)+Vector2(0,-9)
	if time < flight:
		if (end.x-start.x)*shot_facing(shot) <= WARLORD_NEAR: # cible passée derrière la lame (v0.282, lot Codex cd44387f) : lueur au sol, pas d'étincelle à contresens
			draw_circle(start,2.0,Color(1.0,0.82,0.46,1.0-time/flight),true,-1,true)
			return
		var t: float = time/flight
		var point: Vector2 = start.lerp(end,t)
		var forward: Vector2 = start.direction_to(end)
		var cross: Vector2 = forward.orthogonal()
		var tail: Vector2 = start.lerp(end,maxf(0.0,t-0.24))
		draw_line(tail,point,Color(0.91,0.33,0.10,0.5),5.0,true)
		draw_line(tail,point,Color(1.0,0.64,0.22,0.9),2.2,true)
		draw_colored_polygon(PackedVector2Array([point+forward*4.8,point+cross*2.4,point-forward*4.8,point-cross*2.4]),Color("ffca65"))
		draw_line(point-forward*1.3,point+forward*3.6,Color("fff2bc"),1.9,true)
		return
	var fade: float = (time-flight)/0.18
	for index in range(5):
		var ray := Vector2.from_angle(TAU*index/5.0)
		draw_line(end+ray*(2.0+4.0*fade),end+ray*(6.0+7.0*fade),Color(1.0,0.52,0.24,1.0-fade),1.5,true)
	draw_circle(end,2.4,Color(1.0,0.86,0.6,1.0-fade),true,-1,true)
