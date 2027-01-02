extends Node2D

class LiveTooltipLabel extends Label:
	var source: WeakRef
	func _process(_delta: float) -> void:
		var button: Object = source.get_ref()
		if button == null: return
		if button.tooltip_blocked or button.tooltip_quiet:
			hide()
			if get_parent() is PopupPanel: get_parent().hide()
			return
		if text != button.tooltip_text:
			text = button.tooltip_text
			reset_size()
			var popup: Node = get_parent()
			if popup is PopupPanel: popup.size = Vector2i.ZERO

class LiveTooltipButton extends Button:
	var tooltip_blocked: bool = false
	var tooltip_quiet: bool = false
	func _get_tooltip(_at_position: Vector2) -> String:
		return "" if tooltip_blocked or tooltip_quiet else tooltip_text
	func _make_custom_tooltip(for_text: String) -> Object:
		if for_text.is_empty(): return null
		var content := LiveTooltipLabel.new()
		content.source = weakref(self)
		content.text = for_text
		content.custom_minimum_size.x = 520
		content.size.x = 520
		content.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		content.add_theme_font_size_override("font_size",14)
		content.add_theme_color_override("font_color",Color("d9e4d7"))
		return content

const Model = preload("res://scripts/valley_model.gd")
const RunReport = preload("res://scripts/run_report.gd")
const MapView = preload("res://scripts/valley_view.gd")
const MetaProfile = preload("res://scripts/meta_profile.gd")
const Linked = Model.MetaTalents.Linked
const CampaignCatalogue = preload("res://scripts/campaign_catalogue.gd")
const CampaignScreen = preload("res://scripts/campaign_screen.gd")
const Portraits = preload("res://scripts/portraits.gd")
const BonusIcons = preload("res://scripts/bonus_icons.gd")
const SummaryMarks = preload("res://scripts/summary_marks.gd")
const ChoiceMarks = preload("res://scripts/choice_marks.gd")
const WaveCues = preload("res://scripts/wave_cues.gd")
const GateCues = preload("res://scripts/gate_cues.gd")
const InspectionMarks = preload("res://scripts/inspection_marks.gd")
const MenuMarks = preload("res://scripts/menu_marks.gd")
const ForecastMarks = preload("res://scripts/forecast_marks.gd")
const MissionMarks = preload("res://scripts/mission_marks.gd")
const OfferSheet = preload("res://scripts/offer_sheet.gd")
const OfferCartouches = preload("res://scripts/offer_cartouches.gd")
const WAVE_NOTICE_SECONDS: float = 2.0
const WAVE_COUNTDOWN_NOTICE_SECONDS: float = 5.0
var wave_notice_remaining: float = 0.0
var wave_notice_wave: int = -1
var wave_notice: Panel
var wave_notice_title: Label
var wave_notice_detail: Label
## Pictogramme de l'annonce de vague (v0.280, dessins de Codex validés) : sablier du compte à rebours, chevrons du départ, crâne de la finale.
const WAVE_ICONS: Dictionary = {"countdown":preload("res://assets/ui/combat/waves/vague_compte_24.png"),"start":preload("res://assets/ui/combat/waves/vague_depart_24.png"),"finale":preload("res://assets/ui/combat/waves/vague_finale_24.png")}
var wave_notice_frame: Panel
var wave_notice_icon: TextureRect
var wave_notice_styles: Array[StyleBoxFlat] = [] # ordinaire, finale
const MetaScreen = preload("res://scripts/meta_screen.gd")
var meta_profile: RefCounted
var meta_menu = MetaScreen.new()
var campaign_menu = CampaignScreen.new()
var shop_menu = preload("res://scripts/shop_screen.gd").new()
var campaign_navigation: bool = false
var meta_run_id: int = -1
var meta_run_earned: int = 0
## Mission jouable de référence. Récompenses de prototype, pas barème des 200 missions.
var mission_definition: Dictionary = CampaignCatalogue.runtime("campaign.001")
var meta_retry_remaining: float = 0.0
var run_final_map: bool = true # Le prototype a une carte ; le futur pilote de campagne gérera cette frontière.
var run_map_index: int = 0
var run_map_rewards: Dictionary = {} # Gains provisoires, en mémoire uniquement, par carte du parcours.
var meta_income: Label
var meta_progress_label: Label
var loadout_label: Label
var loadout_key: String = ""
var summary_loadout_content: Control
var summary_loadout_names: Array[Label] = []
var summary_loadout_points: Array[Label] = []
var summary_loadout_nodes: Array[Label] = []
var summary_loadout_extra: Array[Label] = []
var summary_loadout_scrollers: Array[ScrollContainer] = []
var summary_loadout_lists: Array[Control] = []
var summary_loadout_hp: Label
var summary_loadout_units: Array[Label] = []
var meta_buttons: Array[Button] = []
var home_resources: Array[Label] = []
var home_points: Array[Label] = []
var home_hp: Array[Label] = []
var home_hints: Array[Label] = []
## Synthèse illustrée de chaque faction (v0.300, maquette de Codex 5f668ea7) ; les libellés ci-dessus restent pour une sauvegarde à vérifier ou absente.
var home_progress: Array[Control] = []
var home_progress_key: String = ""
var summary_core_cards: Array[Panel] = []
var summary_core_titles: Array[Label] = []
var summary_meta_card: Panel
var summary_meta_value: Label
var summary_meta_status: Label
var summary_meta_note: Label
## XP gagnée dans le bilan de campagne (v0.323, maquette de Codex 3bdc1463, acceptée provisoirement par le porteur le 12 décembre 2026) : une fois le
## résultat enregistré, des cadres de 22 px remplacent la note : gain de la mission (pictogramme xp_16), mission déjà réussie, total de la faction,
## puis le prochain point ou le plafond. Le bouton Talents porte l'invitation quand des points restent à placer.
const XP_TAG_ICON := preload("res://assets/ui/icons/xp_16.png")
const XP_TAG_HEIGHT := 22.0
const XP_TAG_GAP := 8.0
const XP_TAG_PAD := 8.0
const XP_TAG_ICON_LEFT := 26.0 # début du libellé après le pictogramme
const XP_TAG_FONT := 13
const XP_TAG_FILL := Color("182c26")
const XP_TAG_EDGE := Color("3d584b")
const XP_TAG_INKS: Dictionary = {"gain":Color("afe0f1"),"none":Color("b8c5bd"),"replay":Color("c7d0c0"),"total":Color("c7d8d1"),"next":Color("c7d0c0")}
var summary_xp_tags: Control
var summary_xp_key: String = ""
var summary_talents_button: Button
var summary_campaign_button: Button
const INTER_WAVE_SECONDS: float = 30.0
const BREACH_NOTICE_SECONDS: float = 2.5
## Arrivées rapprochées (v0.323, maquette de Codex aff6faf6, acceptée par le porteur le 11 décembre 2026) : les pertes des arrivées qui suivent la première
## de moins de 0,40 s de combat s'additionnent dans la même bulle ; une arrivée plus tardive ouvre un nouveau groupe. Réglage de prototype à confirmer.
const BREACH_MERGE_SECONDS: float = 0.40
# Temporaire, demandé pour le débogage. Retirer 10.0 après les essais.
const COMBAT_SPEEDS: Array[float] = [1.5,2.0,10.0] # minimum ×1,5 : demande du porteur, 24 décembre 2026 (×1 jugé trop lent)
var model = Model.new()
var map_view = MapView.new()
var speed: float = COMBAT_SPEEDS[0]
var selected: int = -1
var choosing_faction: bool = true
var faction_panel: ColorRect
var map_caption: Label
var affix_label: Label
var faction_label: Label
var faction_buttons: Array[Button] = []
var status_label: Label
var guidance_label: Label
var time_label: Label
var hp_label: Label # valeurs des compteurs, sur toute la ligne pour le survol (v0.295)
var gold_label: Label
var tally_label: Label
var counter_captions: Array[Label] = [] # libellés des trois compteurs, après leur pictogramme (v0.295, maquette de Codex)
var counter_icons: Array[TextureRect] = []
var numbers_label: Label # chiffres détaillés, sous leur bouton (v0.291)
# Images du lot 4 de la revue de lisibilité (v0.292).
var affix_icons: Array[TextureRect] = []
var buy_portraits: Array[Control] = []
var buy_offers: Array[Control] = [] # prix et places de chaque recrue (v0.295)
var home_portraits: Array[Control] = []
var summary_boss_mark: TextureRect
var summary_army_portraits: Array[Control] = []
var performance_portraits: Array[Control] = []
var performance_bars: Array[Control] = [] # composition des dégâts de chaque défenseur (v0.298)
# Repères dessinés du bilan (v0.298, maquettes de Codex acceptées par le porteur les 3 et 5 décembre 2026).
var summary_tile_marks: Array[Control] = [] # trois tuiles puis la tuile des PO
var summary_po_heading: Label
var summary_tiles_key: String = "" # dernier calage des tuiles
var summary_health_track: Control
var summary_route_badges: Control # Essentiel : arrivées de la partie par entrée
var summary_wave_route_badges: Control # Vagues : arrivées de la vague choisie
var summary_fortress_heading: Label
var summary_fortress_icon: TextureRect
var summary_fortress_marks: Array[Control] = [] # pertes et soins de chaque vague
var summary_results: Array[Control] = [] # résultat de chaque vague, dessiné à la place du libellé (v0.304)
var summary_loss_chart: Control
var summary_loss_total: Label
var summary_loss_waves: Array[Button] = []
var summary_loss_wave_bars: Array[Control] = []
var summary_boss_heading: Label
var summary_boss_card: Control
var summary_boss_portrait: TextureRect
var summary_boss_name: Label
var summary_boss_badge: Panel
var summary_boss_status: Label
var summary_boss_hp_icon: TextureRect
var summary_boss_hp: Label
var performance_presence_header: Control
var performance_legend: Array[Control] = []
var bonus_audiences: Array[Array] = [] # portraits des bénéficiaires, par carte
var impact_slots: Array[int] = [] # défenseurs cités par le dernier détail de bonus calculé
var impact_units: Array[Dictionary] = [] # mêmes défenseurs, avec leurs valeurs changées (fiche de l'offre, v0.313)
var impact_preview: Dictionary = {} # aperçu du modèle lu par le dernier détail de bonus calculé
var combat_numbers_button: Button
var combat_numbers_visible: bool = false
var fortress_bar: ProgressBar
var fortress_fill: StyleBoxFlat
var details_label: Label
var detail_chips: Control # pastilles de caractéristiques sous ou au-dessus du texte de la fiche (v0.296, maquettes de Codex)
var details_top: float = 41.0 # haut de la zone de la fiche : plus haut devant les boutons de recrue
## Bonus des Vétérans (v0.280, dessin de Codex validé) : vagues tenues et gain de dégâts de l'unité sélectionnée (types 40 et 45).
var veteran_panel: Panel
var veteran_value: Label
var veteran_ticks: Array[ColorRect] = []
var inspection_numbers_button: Button
var inspection_numbers_visible: bool = false
var title_label: Label
var version_label: Label
var hint_label: Label
var start_button: Button
var countdown_bar: ProgressBar
var countdown_fill: StyleBoxFlat
var speed_button: Button
const SPEED_ICONS: Dictionary = {1.5:preload("res://assets/ui/combat/speed/x1.png"),2.0:preload("res://assets/ui/combat/speed/x2.png"),10.0:preload("res://assets/ui/combat/speed/x10.png")} # un chevron : vitesse minimale
var speed_icon: TextureRect
var reset_button: Button
var upgrade_button: Button
var specialisation_panel: ColorRect
var specialisation_title: Label
var specialisation_cost: Label
var specialisation_names: Array[Label] = []
var specialisation_descriptions: Array[Label] = []
var specialisation_stats: Array[Label] = []
var specialisation_chips: Array[Control] = [] # comparaison chiffrée de chaque branche en pastilles (v0.296)
var specialisation_buttons: Array[Button] = []
var specialisation_cancel: Button
var specialisation_numbers_button: Button
var specialisation_numbers_visible: bool = false
var pending_slot: int = -1
var pending_instance: int = -1
var sell_button: Button
var buy_buttons: Array[Button] = []
var hovered_purchase: int = -1
var focused_purchase: int = -1
var hovered_upgrade: bool = false
var purchase_quiet_rect: Rect2 = Rect2()
var focused_upgrade: bool = false
var hovered_branch: int = -1
var focused_branch: int = -1
var bonus_panel: ColorRect
var bonus_body: Panel
var bonus_impacts: Array[Label] = []
var bonus_impact_titles: Array[Label] = []
var bonus_impact_scrollers: Array[ScrollContainer] = []
## Emplacements de cartes de bonus : trois offres au choix, jusqu'à sept bonus acquis en Héroïque (v0.264).
const BONUS_SLOTS := 8
var bonus_contexts: Array[String] = ["","","","","","","",""]
var bonus_impact_keys: Array[String] = ["","","","","","","",""]
var bonus_title: Label
var bonus_subtitle: Label
var bonus_names: Array[Label] = []
var bonus_descriptions: Array[Label] = []
var bonus_buttons: Array[Button] = []
var bonus_cards: Array[Panel] = []
## Cadre ambre des cartes héroïques (lot Codex fe3b26f3, validé par le porteur le 29 novembre 2026) ; la fiche de détails et les autres raretés gardent leur fond.
const HEROIC_CARD_FRAME := preload("res://assets/ui/campaign/cadre_bonus_heroique.png")
var bonus_card_style: StyleBox
var heroic_card_style: StyleBoxTexture
var bonus_rarity_labels: Array[Label] = [] # Rareté des bonus rares et épiques (règles v0.233)
var bonus_icon_strips: Array[Control] = [] # pictogrammes de l'effet, dans chaque carte (v0.297, lot 5C de Codex)
var bonus_reroll: Button # Relance gratuite des trois offres, une par partie (règles v0.233)
var bonus_effects: Array[Label] = []
var bonus_scopes: Array[Label] = []
var bonus_notes: Array[Label] = []
var bonus_detail_buttons: Array[Button] = []
var bonus_states: Array[Control] = [] # état des protections et du Dernier souffle acquis, au-dessus du bouton de détail (v0.305)
var bonus_detail_state: Control # même état, à côté du titre de la fiche (v0.305)
var bonus_detail_strip: Control # pictogrammes de l'offre, à côté du titre de sa fiche (v0.313)
var bonus_paid_note: Label # « Achats déjà payés inchangés. », à droite du titre de l'aperçu des prix (v0.313)
var bonus_sheets: Array = [null,null,null,null,null,null,null,null] # fiche de l'aperçu de chaque offre, ou null pour le texte (v0.313)
var bonus_sheet_titles: Array[String] = ["","","","","","","",""] # titre propre de la zone d'aperçu (prix, or de combat)
var bonus_sheet_notes: Array[bool] = [false,false,false,false,false,false,false,false] # rappel des achats déjà payés
var bonus_card_focus: Node2D # deux coins sur la carte dont un bouton a le focus (v0.306)
var bonus_reroll_mark: Node2D # flèche et réserve de la relance, sur son bouton (v0.306)
var bonus_steps: Node2D # progression des deux choix d'une vague, à côté du titre (v0.306)
var max_health_badge: Node2D # variation du maximum de PV après le choix, sur la ligne de la forteresse (v0.306)
var pending_max_change: int = 0 # variation du maximum de PV gardée jusqu'à la fermeture du dernier panneau de choix (v0.306)
var repair_badge: Node2D # PV rendus par les réparations de fin de vague, sous la jauge de la forteresse (v0.307)
var interest_badge: Node2D # intérêts versés en fin de vague, sur la ligne de l'or (v0.307)
var gate_mark: Node2D # protection qui a servi ou Dernier souffle, près de la porte de la forteresse (v0.308)
var protection_rows: Control # protections restantes de la vague, dans le panneau gauche (v0.308)
var inspection_sheet: Control # statuts et effets temporaires en cadres dans la fiche d'inspection (v0.309)
var pending_wave_cues: Dictionary = {} # signaux de fin de vague gardés pendant les panneaux de choix, joués au retour sur le plateau (v0.307)
var bonus_details_back: Button
var bonus_detail_index: int = -1
var bonus_view_context: String = ""
var bonus_close: Button
var bonus_summary_button: Button
var overview_open: bool = false
## Choix de l'unité de boutique de la mission, avant la vague 1 (décision du porteur, 16 novembre 2026) : valable pour la mission seulement.
var shop_pick_open: bool = false
var shop_pick_panel: ColorRect
var shop_pick_list: VBoxContainer
var shop_pick_button: Button
var autoplay_started: bool = false
var countdown_wave: int = -1
var countdown_remaining: float = -1.0
var inspection_pointer := Vector2(-10000,-10000)
var enemy_inspector: Panel
var enemy_name: Label
var enemy_health: Label
var enemy_health_bar: ProgressBar
var enemy_threat: Label
var enemy_defeat: Label # « Défaite si cet ennemi passe », sous la menace quand elle est fatale (v0.295)
var enemy_reward: Label
var enemy_icons: Array[TextureRect] = [] # cœur, tour et pièces devant les PV, la menace et le butin (v0.295)
var enemy_portrait: TextureRect # portrait de la prévision de vague, dans la fiche de l'ennemi inspecté (v0.282, dessin de Codex validé)
var enemy_status: Label
var enemy_entry: Label
var enemy_prompt: Label
var summary_open: bool = false
var summary_button: Button
var summary_panel: ColorRect
var summary_title: Label
const SUMMARY_ICONS: Dictionary = {"victory":preload("res://assets/ui/combat/summary/victory.png"),"defeat":preload("res://assets/ui/combat/summary/defeat.png"),"continue":preload("res://assets/ui/combat/summary/continue.png")}
var summary_icon: TextureRect
var summary_subtitle: Label
var summary_totals: Label
var summary_rows: Array[Button] = []
var summary_selected_wave: int = 0
var summary_army_heading: Label
var summary_wave_arrivals: Label
var summary_bonus_heading: Label
var summary_loss_button: Button
var summary_final_button: Button
var summary_cells: Array = []
var summary_army: Array[Label] = []
var summary_bonuses: Array[Label] = []
var summary_close: Button
var summary_tab: int = 2
var summary_tabs: Array[Button] = []
var summary_wave_content: Control
var summary_performance_content: Control
var summary_essential_content: Control
var summary_key_values: Array[Label] = []
var summary_arrivals_by_entry: Label
var summary_loss_note: Label
var summary_boss_note: Label
var performance_list: VBoxContainer
var performance_rows: Array[Dictionary] = []
var report_button: Button
var report_status: Label
var report_folder: String = ""
var report_base: String = "user://rapports" # dossier des rapports exportés ; les tests en donnent un autre
var report_opener: Callable = Callable(OS,"shell_open") # ouverture du dossier ; les tests la remplacent pour ne rien ouvrir
var forecast_panel: Panel
var forecast_title: Label
var forecast_rows: Array[Control] = []
var forecast_names: Array[Label] = []
var forecast_details: Array[Label] = [] # PV d'un ennemi du groupe, après le cœur (v0.295)
var forecast_threats: Array[Label] = [] # PV perdus par la forteresse, après la tour (v0.295)
var forecast_icons: Array[Array] = [] # cœur et tour de chaque ligne
var forecast_reward_icon: TextureRect
var forecast_routes: Array[Label] = []
var forecast_marks: Array[ColorRect] = []
var forecast_portraits: Array[TextureRect] = []
var forecast_textures: Dictionary = {}
var forecast_reward: Label
var forecast_note: Label
var forecast_wave: int = -1
var forecast_data: Dictionary = {}
var forecast_key: String = ""
var forecast_abilities: Array = [] # capacités des attaquants des biomes, une par ligne (v0.311)
var forecast_tracks: Array = [] # pistes d'apparition, une par ligne (v0.311)
var forecast_times: Array = [] # horaires de chaque groupe par entrée, pour le survol d'une entrée (v0.322)
var forecast_scale: Label # échelle commune des pistes (v0.311)
var affix_cards: Control # affixe du biome et rappel en deux cadres (v0.312)
var affix_cards_key: String = ""
var mission_totals: Control # totaux de la mission sous le plateau (v0.312)
var mission_totals_key: String = ""
var breach_remaining: float = 0.0
var breach_batch_at: float = -INF # temps de combat de la première arrivée du groupe affiché (v0.323)
var boss_panel: Panel
var boss_name: Label
var boss_health: Label
var boss_bar: ProgressBar
var boss_threat: Label
var boss_portrait: TextureRect
var boss_styles: Array[StyleBoxFlat] = [] # arrivée ordinaire, arrivée fatale (v0.280, habillage de Codex validé)
var boss_marks: Dictionary = {} # cœur, tour et badge « Défaite » du bandeau (v0.321)
var countdown_badge: Panel # secondes restantes dans l'annonce de vague (v0.321)
var pause_badges: Array[Panel] = [null,null] # décompte suspendu : spécialisation, bonus (v0.321)
var synergy_row: Control # partenaires de synergie sous le plateau (v0.321)
var synergy_row_key: String = ""
var keyboard_focus_context: String = ""
var syncing_keyboard_focus: bool = false

func _ready() -> void:
	var isolated: bool = DisplayServer.get_name() == "headless" or "--script" in OS.get_cmdline_args() or "-s" in OS.get_cmdline_args()
	var mountain_workshop: bool = "--atelier-col" in OS.get_cmdline_user_args()
	var three_workshop: bool = "--atelier-trois" in OS.get_cmdline_user_args()
	var route_workshop: bool = three_workshop or mountain_workshop or "--atelier-routes" in OS.get_cmdline_user_args()
	if route_workshop:
		isolated = true
		var definition: Dictionary = Model.Maps.converging_workshop()
		if mountain_workshop: definition = Model.Maps.mountain_workshop()
		if three_workshop: definition = Model.Maps.for_id("slate_crossing")
		model = Model.new(true,definition)
		mission_definition = {}
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--capture="):
			isolated = true
			MapView.SoundPlayer.muted = true # captures et vérifications automatiques : aucun son sur les haut-parleurs
			map_view.frozen_ambient = true # et fanions immobiles, pour des images reproductibles
	var shop_trial: bool = "--essai-boutique" in OS.get_cmdline_user_args() and not isolated
	if shop_trial:
		# Essai de la boutique : profil séparé (progression habituelle intacte) avec toutes les unités déjà possédées.
		meta_profile = MetaProfile.new("user://progression_essai_boutique_v1.json")
		meta_profile.grant_all_shop_units()
	elif not isolated: meta_profile = MetaProfile.new()
	get_window().title = "%s · v%s" % ["For the Fortress! — "+model.map_definition.title,ProjectSettings.get_setting("application/config/version")]
	map_view.model = model
	add_child(map_view)
	_build_interface()
	if route_workshop:
		version_label.text = "Atelier routes · Aucun gain de progression"
		print("ROUTE_WORKSHOP=",JSON.stringify({"isolated":meta_profile==null,"routes":model.routes.size(),"mission_empty":mission_definition.is_empty(),"map_id":model.map_definition.id}))
	if shop_trial: version_label.text = "Essai boutique · toutes les unités possédées · profil séparé"
	_update_interface()
	var capture_path: String = ""
	var capture_state: String = "combat"
	var capture_faction: int = 0
	var capture_type: int = 0
	var capture_slot: int = 1
	var capture_timeline: Array[Dictionary] = []
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--capture="):
			capture_path = argument.trim_prefix("--capture=")
		elif argument.begins_with("--capture-timeline="):
			# Instants de combat (secondes simulées) où une image est enregistrée : `--capture-timeline=2,12,13.5,15`.
			# `V:T` joue directement la vague V (1 à 10, croissante) : `--capture-timeline=5:3,5:12,7:3` (voir design/Captures_en_combat.md).
			for part in argument.trim_prefix("--capture-timeline=").split(","):
				var pieces: PackedStringArray = part.split(":")
				var wave_part: int = 0
				var time_part: String = pieces[-1]
				if pieces.size() == 2:
					if not pieces[0].is_valid_int(): continue
					wave_part = int(pieces[0])
				elif pieces.size() != 1: continue
				if not time_part.is_valid_float() or float(time_part) < 0.0 or (wave_part != 0 and (wave_part < 1 or wave_part > 10)): continue
				var entry := {"wave":wave_part,"time":float(time_part)}
				if not capture_timeline.is_empty():
					var last: Dictionary = capture_timeline[-1]
					var same_wave: bool = wave_part == 0 or wave_part == int(last.wave) or int(last.wave) == 0
					if (same_wave and float(entry.time) <= float(last.time)) or (not same_wave and wave_part < int(last.wave)): continue
				capture_timeline.append(entry)
		elif argument == "--capture-faction=horde":
			capture_faction = 1
		elif argument.begins_with("--capture-type="):
			capture_type = clampi(int(argument.trim_prefix("--capture-type=")), 0, 47)
		elif argument.begins_with("--capture-slot="):
			capture_slot = clampi(int(argument.trim_prefix("--capture-slot=")), 0, 5)
		elif argument.begins_with("--capture-state="):
			capture_state = argument.trim_prefix("--capture-state=")
	if not capture_path.is_empty():
		print("UI_VERSION=",ProjectSettings.get_setting("application/config/version"))
		if capture_state == "selection":
			meta_profile = MetaProfile.new("")
			if "--capture-home=prepared" in OS.get_cmdline_user_args():
				meta_profile.data.banks[0].resource = 4;meta_profile.data.banks[0].points = 8;meta_profile.data.banks[0].ranks[0] = 5
				meta_profile.data.banks[1].resource = 25;meta_profile.data.banks[1].points = 3;meta_profile.data.banks[1].ranks[0] = 3
			if "--capture-home=maximum" in OS.get_cmdline_user_args():
				for bank in meta_profile.data.banks:
					bank.resource = 100;bank.points = 51;bank.ranks = _capture_expanded_ranks(0)
			for bank in meta_profile.data.banks: bank.xp = MetaProfile.Experience.xp_for_points(int(bank.points))
			if "--capture-home=blocked" in OS.get_cmdline_user_args():
				meta_profile.blocked = true;meta_profile.error = "Sauvegarde illisible simulée pour le contrôle."
		if "--capture-meta-rewards" in OS.get_cmdline_user_args():
			meta_profile = MetaProfile.new("")
			meta_profile.data.banks[capture_faction].resource = 6
			if "--capture-repeat-mission" in OS.get_cmdline_user_args():
				var first_id: int = meta_profile.begin_mission(capture_faction,mission_definition.id,60,10,100)
				var seeded: bool = meta_profile.credit_mission(first_id,capture_faction,10,true)
				assert(first_id > 0 and seeded)
		if "--capture-meta-loadout" in OS.get_cmdline_user_args():
			meta_profile = MetaProfile.new("")
			meta_profile.data.banks[capture_faction].points = 33
			meta_profile.data.banks[capture_faction].ranks = [5,3,2,1,0,5,3,2,1,0,5,3,2,1,0]
		if "--capture-expanded-summary" in OS.get_cmdline_user_args():
			meta_profile = MetaProfile.new("")
			meta_profile.data.banks[capture_faction].points = 51
			meta_profile.data.banks[capture_faction].ranks = _capture_expanded_ranks(0)
		if capture_state not in ["selection","talents","campaign_menu","campaign_sample","shop_menu","mission_scout"]:
			if "--capture-meta-intermediate" in OS.get_cmdline_user_args(): mission_definition = {}
			_choose_faction((0 if capture_type < 3 else 1) if capture_state in ["upgrade", "specialisation", "specialised"] else capture_faction)
			if "--capture-meta-pending" in OS.get_cmdline_user_args():
				meta_profile.blocked = true;meta_profile.error = "Échec d’enregistrement simulé pour cette capture."
			if "--capture-meta-intermediate" in OS.get_cmdline_user_args(): run_final_map = false
			if capture_state in ["bonus", "campaign", "victory", "overview", "boss_inspection", "summary", "forecast", "forecast_boss"]:
				_prepare_campaign_capture(capture_state)
			if capture_state == "defeat_summary":
				for wave in range(10):
					model.start(); model.advance(10000)
					if model.phase == "defeat": break
					if model.phase == "bonus": model.choose_bonus(model.bonus_offer[0])
					model.prepare_next_wave()
			if capture_state in ["upgrade", "specialisation", "specialised"]:
				if capture_state != "upgrade": model.gold = 1000 # Fixture de capture uniquement.
				model.buy(0, capture_type)
				model.upgrade(0)
				selected = 0
				map_view.selected = 0
				if capture_state != "upgrade":
					model.upgrade(0)
					if capture_state == "specialised": model.upgrade(0, 1)
					else: _upgrade()
				if capture_state == "upgrade": hovered_upgrade = true
				if capture_state == "specialisation": hovered_branch = 0
			if capture_state not in ["shop", "catalogue", "upgrade", "specialisation", "specialised", "bonus", "campaign", "victory", "overview", "purchase", "boss_inspection", "summary", "defeat_summary", "forecast", "forecast_boss"]:
				model.buy(0, model.available_types()[0])
				model.buy(1, model.available_types()[2 if capture_state == "curse" else 1])
			selected = 1 if capture_state == "curse" else 0
			if capture_state == "purchase":
				selected = 3
				hovered_purchase = capture_type % 3
			map_view.selected = selected
			if capture_state == "catalogue":
				model.spawn_schedule.clear()
				for type in range(Model.ENEMY_TYPES.size()):
					model.spawn_schedule.append({"time": 0.0, "type": type})
					var enemy: Dictionary = Model.make_enemy(type,type,0.0,model.faction)
					var progress: float = 2.0 + type * 3.5
					enemy.spawn_time = -progress / enemy.speed
					enemy.distance = progress
					model.enemies.append(enemy)
				model.spawned = model.enemies.size()
				model.phase = "combat"
			elif capture_state not in ["preparation", "shop", "upgrade", "specialisation", "specialised", "bonus", "campaign", "victory", "overview", "purchase", "boss_inspection", "summary", "defeat_summary", "forecast", "forecast_boss"]:
				model.start()
				model.advance(1.0 if capture_state == "curse" else 7.5 if capture_state in ["combat","inspection"] else 100.0)
		if capture_state == "bank_guardian":
			# Scène de contrôle isolée : dégâts réels sur un groupe rapproché.
			meta_profile = MetaProfile.new("")
			model = Model.new();map_view.model = model
			model.configure_wave_set(Model.Banks.ID);model.configure_enemy_hp(110);model.select_faction(capture_faction)
			mission_definition = CampaignCatalogue.runtime("campaign.011")
			model.buy(0,capture_faction*3);model.buy(1,capture_faction*3+1)
			model.wave = 2;model.spawn_schedule = Model.Campaign.schedule(2,model.wave_set_id)
			model.phase = "combat";model.spawned = 3
			for type in [8,1,2]:
				var enemy: Dictionary = Model.make_enemy(model.enemies.size(),type,0,capture_faction,110)
				enemy.distance = 8.0+model.enemies.size()*0.7;model.enemies.append(enemy)
			model._apply_damage({1:12.0,2:8.0});model.elapsed = 0.08
			if "--capture-guardian-moved" in OS.get_cmdline_user_args():
				model.elapsed = 0.24
				for enemy in model.enemies:
					enemy.distance += enemy.speed*model.elapsed
				var transfer: Dictionary = model.protection_events[0]
				print("GUARDIAN_MOVED=", not model.enemy_position(model.enemies[0]).is_equal_approx(transfer.to)
					and not model.enemy_position(model.enemies[transfer.protected_id]).is_equal_approx(transfer.from))
			selected = -1;map_view.selected = -1
			inspection_pointer = MapView.project(model.point_on_path(8.0))+Vector2(0,-42)
			if "--capture-guardian-inspection=protected" in OS.get_cmdline_user_args():
				inspection_pointer = MapView.enemy_bounds(model.enemies[2],capture_faction).get_center()
			if "--capture-guardian-inspection=cursed" in OS.get_cmdline_user_args():
				model.curses.assign([{"enemy_id":0,"source_id":0,"damage":1.0}])
			print("GUARDIAN_SNAPSHOT=",JSON.stringify({"isolated":meta_profile.path.is_empty(),"faction":model.faction,"hp":model.enemies[0].hp,"max_hp":model.enemies[0].max_hp,"victims":[model.enemies[1].hp,model.enemies[2].hp],"transfers":model.protection_events.size(),"wave_set_id":model.wave_set_id}))
		if capture_state in ["effects","damage_tick","elimination"]:
			if capture_state == "damage_tick": capture_type = 5
			model.reset()
			for argument in OS.get_cmdline_user_args():
				if argument.begins_with("--capture-hp-percent="): model.configure_enemy_hp(int(argument.trim_prefix("--capture-hp-percent="))) # cibles robustes : les marqueurs d'effet restent visibles
			var effect_faction: int = (0 if capture_type < 3 else 1) if capture_type < 6 else (0 if capture_type < 8 else 1) if capture_type < 10 else int(Model.Shop.for_type(capture_type).faction)
			if capture_type >= 6: model.configure_auxiliary(capture_type) # Alternatives de boutique (types 6 à 47) : capture visuelle de leur tir.
			model.select_faction(effect_faction)
			model.gold = 1000 # Fixture visuelle, pas une campagne jouée.
			model.buy(capture_slot, capture_type)
			model.wave = 1 if capture_state == "elimination" else 8
			model.spawn_schedule = Model.Campaign.schedule(model.wave)
			model.start()
			var found: bool = false
			for step in range(6000):
				model.advance(0.01)
				if capture_state == "elimination":
					found = not model.elimination_events.is_empty() and model.elapsed-model.elimination_events[-1].time < 0.01
				elif capture_state == "damage_tick":
					if not model.damage_events.is_empty() and not model.shots.is_empty():
						var event: Dictionary = model.damage_events[-1]
						found = event.hp_after > 0.0 and model.elapsed-event.time < 0.01 and model.elapsed-model.shots[-1].time > 0.5
				elif capture_type == 5 and not model.curses.is_empty(): found = true
				elif not model.shots.is_empty():
					var shot: Dictionary = model.shots[-1]
					var needs_secondary: bool = "--capture-secondary" in OS.get_cmdline_user_args() # contrôle des chaînes et ricochets : un tir qui touche réellement des cibles secondaires
					var shot_number: int = 1
					for argument in OS.get_cmdline_user_args():
						if argument.begins_with("--capture-shot-number="): shot_number = int(argument.trim_prefix("--capture-shot-number=")) # n-ième tir de la capture (alternance des bras du Lanceur double)
					found = (((capture_type < 2 or capture_type >= 6) and not needs_secondary) or not shot.secondary.is_empty()) and model.shots.size() >= shot_number and model.elapsed-shot.time < 0.01
				if found: break
			assert(found, "La capture doit montrer un effet réellement résolu.")
			if capture_state == "damage_tick":
				model.advance(0.04)
				print("DAMAGE_TICK_VISIBLE=true")
			if capture_state == "elimination":
				model.advance(0.12)
				print("ELIMINATION_VISIBLE=",not map_view.recent_eliminations().is_empty())
			if "--capture-attack-pose" in OS.get_cmdline_user_args(): model.advance(MapView.ATTACK_POSE_DURATION/2)
			for argument in OS.get_cmdline_user_args():
				if argument.begins_with("--capture-after="): model.advance(float(argument.trim_prefix("--capture-after="))) # contrôle des marqueurs d'effet quelques instants après l'impact
			if "--capture-projectile" in OS.get_cmdline_user_args(): model.advance(MapView.launch_delay({"type":capture_type})+MapView.PROJECTILE_FLIGHT/2) # lâcher différé compris
			if "--capture-axe-bounce" in OS.get_cmdline_user_args():
				var bounce_shot: Dictionary = model.shots.back()
				var segments := MapView.secondary_segments(bounce_shot)
				assert(capture_type == 3 and not segments.is_empty())
				var age := MapView.PROJECTILE_FLIGHT+(MapView.IMPACT_DURATION-MapView.PROJECTILE_FLIGHT)/(2.0*segments.size())
				model.advance(age-(model.elapsed-bounce_shot.time))
				print("AXE_BOUNCE=",JSON.stringify({"segments":segments.size(),"age":model.elapsed-bounce_shot.time,"isolated":meta_profile == null or meta_profile.path.is_empty()}))
			if "--capture-crossbow-reload" in OS.get_cmdline_user_args():
				model.advance(0.40)
				var reload_pose := map_view.defender_pose(capture_slot)
				print("CROSSBOW_RELOAD=", JSON.stringify({"active":reload_pose.get("crossbow_reload", false),"pulse":reload_pose.pulse,"isolated":meta_profile == null or meta_profile.path.is_empty()}))
			if "--capture-hit-motion" in OS.get_cmdline_user_args():
				model.advance(MapView.launch_delay({"type":capture_type})+MapView.PROJECTILE_FLIGHT+0.045) # l'affichage du coup attend l'arrivée du projectile (v0.222)
				var reacting: Array[Dictionary] = []
				for enemy in model.enemies:
					var pose: Dictionary = MapView.enemy_reaction_pose(enemy,map_view.recent_enemy_damage(enemy.id),model.elapsed)
					if pose.strength > 0.0: reacting.append({"id":enemy.id,"type":enemy.type,"strength":pose.strength,"offset":str(pose.offset),"rotation":pose.rotation})
				print("HIT_MOTION_SNAPSHOT=",JSON.stringify({"faction":model.faction,"reacting":reacting,"observations":model.damage_events.size(),"moving":model.active}))
			selected = capture_slot
			map_view.selected = capture_slot
			if "--capture-attack-rest" in OS.get_cmdline_user_args():
				var fired := map_view.defender_pose(capture_slot)
				model.phase = "finished"
				model.shots.clear()
				var resting := map_view.defender_pose(capture_slot)
				print("ATTACK_REST=",JSON.stringify({"shot": fired.direction,"rest": resting.direction,"pulse": resting.pulse,"isolated":meta_profile == null or meta_profile.path.is_empty()}))
			print("ATTACK_FACING=",int(map_view.defender_pose(capture_slot).direction))
		if capture_state == "wave_start":
			model.reset();model.select_faction(capture_faction)
			if "--capture-start-final" in OS.get_cmdline_user_args():
				model.wave = 10;model.spawn_schedule = Model.Campaign.schedule(10)
			_start();_process(0.2)
			print("WAVE_NOTICE_SNAPSHOT=",JSON.stringify({"visible":wave_notice.visible,"wave":model.wave,"title":wave_notice_title.text,"detail":wave_notice_detail.text,"active":model.active,"elapsed":model.elapsed,"remaining":wave_notice_remaining,"boss":boss_panel.visible}))
		if capture_state == "countdown_warning":
			model.reset();model.select_faction(capture_faction)
			if "--capture-countdown-final" in OS.get_cmdline_user_args(): model.wave = 9;model.spawn_schedule = Model.Campaign.schedule(9)
			model.phase = "finished";autoplay_started = true;countdown_wave = model.wave;countdown_remaining = 3.2
			_update_interface()
			print("COUNTDOWN_NOTICE_SNAPSHOT=",JSON.stringify({"visible":wave_notice.visible,"wave":model.wave,"title":wave_notice_title.text,"detail":wave_notice_detail.text,"seconds":countdown_badge.get_child(0).text if countdown_badge.visible else "","remaining":countdown_remaining,"active":model.active}))
		if capture_state == "breach":
			model.reset()
			model.select_faction(capture_faction)
			selected = -1
			map_view.selected = -1
			_start()
			_process(28.0/speed) # Première arrivée réelle sans défenseurs, budget normal : 28 s de jeu quelle que soit la vitesse.
		if capture_state == "bonus_preview":
			model.reset(); model.select_faction(capture_faction)
			model.gold = 10000 # Fixture pour vérifier six défenseurs, jamais en jeu normal.
			for slot in range(6):
				model.buy(slot,capture_faction*3+slot%3)
				if capture_type == 0:
					model.upgrade(slot); model.upgrade(slot); model.upgrade(slot,slot%2)
			model.fortress_hp = 13
			model.wave = 9
			model.phase = "bonus"
			model.bonus_offer.assign([0,8,11] if capture_type == 0 else [9,10,7])
			if capture_type == 2: model.bonus_offer.assign([1,3,4])
			if capture_type == 3: model.bonus_offer.assign([2,5,6])
			if capture_type in [4,5,6,7]: model.bonus_offer.assign([[14,15,16],[23,24,29],[30,37,52],[56,3,7]][capture_type-4]) # bonus à version Horde (v0.271)
		if capture_state == "defender_catalogue":
			model.reset(); model.select_faction(capture_faction); model.gold = 10000
			for slot in range(6):
				model.buy(slot,capture_faction*3+slot%3)
				for level in range([1,2,3,4,4,4][slot]-1): model.upgrade(slot,slot%2 if level == 2 else -1)
			selected = 3; map_view.selected = 3
		if capture_state == "debug_speed":
			model.reset(); model.select_faction(capture_faction)
			model.buy(0,capture_faction*3); model.buy(1,capture_faction*3+1)
			selected = 1; map_view.selected = 1; speed = 10.0
			_start(); _process(0.75)
		if "--capture-synergy-preview" in OS.get_cmdline_user_args():
			model.reset(); pending_slot = -1; pending_instance = -1
			model.select_faction(capture_faction)
			selected = 0; map_view.selected = 0
			if capture_state == "purchase":
				model.buy(1,capture_faction*3+1)
				hovered_purchase = 0
			else:
				model.gold = 10000 # Contrôle de deux branches, pas une campagne jouée.
				model.buy(0,capture_faction*3); model.buy(5,1 if capture_faction == 0 else 5)
				for slot in [0,5]: model.upgrade(slot); model.upgrade(slot)
				model.upgrade(5,1 if capture_faction == 0 else 0)
				_upgrade(); hovered_branch = 0
		for argument in OS.get_cmdline_user_args():
			if argument.begins_with("--capture-fortress-health="):
				var condition_name: String = argument.trim_prefix("--capture-fortress-health=")
				model.fortress_hp = {"damaged":10,"critical":4,"destroyed":0}.get(condition_name,20)
				if model.fortress_hp == 0: model.phase = "defeat"
		set_process(false)
		for argument in OS.get_cmdline_user_args():
			if not argument.begins_with("--capture-royal-state="): continue
			var royal_variant: String = argument.trim_prefix("--capture-royal-state=")
			model.reset();model.select_faction(capture_faction);map_view.reset_royal_animation()
			if royal_variant == "defeat": model.wave = 10;model.spawn_schedule = Model.Campaign.schedule(10)
			if royal_variant != "idle": _start()
			if royal_variant in ["hurt","defeat"]: _process(300 if royal_variant == "defeat" else 60)
			map_view._process(0.8 if royal_variant == "defeat" else 0.12)
			selected = -1;map_view.selected = -1
			print("ROYAL_SNAPSHOT=",JSON.stringify({"variant":royal_variant,"faction":model.faction,"hp":model.fortress_hp,"pose":MapView.FortressArt.king_pose(model.fortress_hp,map_view.royal_hurt_age,map_view.royal_rally_age),"castle":MapView.FortressArt.BUILDINGS[model.faction].resource_path,"king":MapView.FortressArt.KINGS[model.faction].resource_path,"isolated":meta_profile == null or meta_profile.path.is_empty()}))
		inspection_numbers_visible = "--capture-inspection-numbers" in OS.get_cmdline_user_args()
		if capture_state in ["finished","forecast","forecast_boss"]: autoplay_started = true
		_update_interface()
		if capture_state in ["summary","defeat_summary"]: _show_run_summary()
		if summary_open and "--capture-performance" in OS.get_cmdline_user_args(): _set_summary_tab(1)
		if summary_open and "--capture-waves" in OS.get_cmdline_user_args(): _set_summary_tab(0)
		for argument in OS.get_cmdline_user_args():
			if summary_open and argument.begins_with("--capture-summary-wave="): _capture_summary_wave(argument.trim_prefix("--capture-summary-wave="))
		if summary_open and "--capture-export-report" in OS.get_cmdline_user_args():
			_export_run_report()
			assert(not report_folder.is_empty(),"L’export de contrôle doit réussir.")
			print("RUN_REPORT_FOLDER=" + report_folder)
		if capture_state in ["inspection","boss_inspection"]:
			var target: Dictionary = {}
			for enemy in model.enemies:
				if capture_state == "inspection" or enemy.type == 7: target = enemy; break
			assert(not target.is_empty(),"La capture d'inspection requiert un ennemi vivant.")
			inspection_pointer = MapView.enemy_bounds(target,model.faction,model.path_points,model.path_length).get_center()
			_update_enemy_inspector()
		if "--capture-boss-only" in OS.get_cmdline_user_args():
			inspection_pointer = Vector2(30,60)
			_update_enemy_inspector()
			print("BOSS_STATUS_WITHOUT_HOVER=",boss_panel.visible and not enemy_inspector.visible)
		if capture_state in ["specialisation", "specialised"]:
			faction_label.text = "CONTRÔLE PROGRESSION · BUDGET IMPOSÉ"
		if capture_state == "catalogue":
			faction_label.text = "CATALOGUE ENNEMI · CONTRÔLE"
			status_label.text = "Profils de référence\nVue de contrôle"
		if capture_state in ["effects","damage_tick","elimination"]: faction_label.text = "CONTRÔLE EFFETS · BUDGET IMPOSÉ"
		if capture_state == "bonus_preview": bonus_title.text = "CONTRÔLE BONUS · BUDGET IMPOSÉ"
		if capture_state == "defender_catalogue": faction_label.text = "DÉFENSEURS · BUDGET IMPOSÉ"
		if "--capture-synergy-preview" in OS.get_cmdline_user_args() and capture_state == "specialisation": faction_label.text = "APERÇU SYNERGIES · BUDGET IMPOSÉ"
		for argument in OS.get_cmdline_user_args():
			# Capture de contrôle seulement : offres de bonus imposées (indices séparés par des virgules), pour vérifier l'affichage des raretés.
			if argument.begins_with("--capture-offer=") and model.phase == "bonus":
				var forced: Array[int] = []
				for part in argument.trim_prefix("--capture-offer=").split(","): forced.append(int(part))
				if forced.size() == 3 and forced.all(func(code): return code >= 0 and code < Model.Campaign.BONUSES.size() and code not in model.bonuses): 
					model.bonus_offer.assign(forced)
					_update_interface()
		for argument in OS.get_cmdline_user_args():
			if argument.begins_with("--capture-details="): _open_bonus_details(int(argument.trim_prefix("--capture-details=")))
		if "--capture-specialisation-numbers" in OS.get_cmdline_user_args():
			_toggle_specialisation_numbers()
		if capture_state == "talents":
			meta_profile = MetaProfile.new("")
			meta_profile.data.banks[capture_faction].resource = 36
			meta_profile.data.banks[capture_faction].points = 14
			meta_profile.data.banks[capture_faction].ranks = [5,3,2,1,0,1,0,0,0,0,0,0,0,0,0]
			meta_profile.data.banks[capture_faction].xp = MetaProfile.Experience.xp_for_points(14)
			meta_profile.data.banks[capture_faction].resets = 2
			if "--capture-reset-cap" in OS.get_cmdline_user_args(): meta_profile.data.banks[capture_faction].resets = 20
			if "--capture-meta-no-points" in OS.get_cmdline_user_args():
				meta_profile.data.banks[capture_faction].points = Model.MetaTalents.spent(meta_profile.data.banks[capture_faction].ranks)
				meta_profile.data.banks[capture_faction].resource = 0
				meta_profile.data.banks[capture_faction].xp = MetaProfile.Experience.xp_for_points(int(meta_profile.data.banks[capture_faction].points))
			var talent_start: String = ""
			for argument in OS.get_cmdline_user_args():
				if argument.begins_with("--capture-talent-start="): talent_start = argument.trim_prefix("--capture-talent-start=")
			if talent_start in ["fresh","first","invested","blocked"]:
				meta_profile = MetaProfile.new("")
				if talent_start in ["first","invested"]:
					for number in [1,2]:
						var entry: Dictionary = CampaignCatalogue.definition(number)
						var id: int = meta_profile.begin_mission(capture_faction,entry.id,entry.po,entry.waves,entry.xp)
						var credited: bool = meta_profile.credit_mission(id,capture_faction,entry.waves,true)
						if not credited: push_error("Échec du premier point dans le profil isolé.");return
					if talent_start == "invested":
						var allocated: bool = meta_profile.allocate(capture_faction,0)
						if not allocated: push_error("Affectation du point de contrôle refusée.");return
				if talent_start == "blocked":
					meta_profile.blocked = true;meta_profile.error = "Sauvegarde indisponible simulée pour le contrôle."
			_open_meta(capture_faction)
			for argument in OS.get_cmdline_user_args():
				if argument.begins_with("--capture-expanded-tree="):
					var tree: int = clampi(int(argument.trim_prefix("--capture-expanded-tree=")),0,2)
					meta_profile.data.banks[capture_faction].points = 51
					meta_profile.data.banks[capture_faction].ranks = _capture_expanded_ranks(tree)
					meta_profile.data.banks[capture_faction].xp = MetaProfile.Experience.TARGET_XP
					meta_menu.refresh()
					await get_tree().process_frame
					await get_tree().process_frame
					meta_menu._inspect(Model.MetaTalents.Expanded.index_for(tree,18))
					print("EXPANDED_SNAPSHOT=",JSON.stringify({"points":Model.MetaTalents.spent(meta_profile.data.banks[capture_faction].ranks),"tree":tree,"nodes":meta_menu.nodes.size(),"scroll":meta_menu.scrollers[tree].scroll_vertical,"title":meta_menu.detail_title.text,"isolated":meta_profile.path.is_empty()}))
			if "--capture-meta-preview" in OS.get_cmdline_user_args():
				meta_menu._inspect(5)
				print("META_RANK_PREVIEW=",meta_menu.detail_text.text.contains("Prochain rang"))
			if "--capture-meta-reset" in OS.get_cmdline_user_args():
				meta_menu._request_reset()
				var quote: Dictionary = meta_menu.reset_quote
				print("RESPEC_SNAPSHOT=",JSON.stringify({"isolated":meta_profile.path.is_empty(),"visible":meta_menu.confirm.visible,"price":quote.price,"balance_after":quote.balance_after,"free_before":quote.free_before,"free_after":quote.free_after,"next_price":quote.next_price,"dialog":meta_menu.confirm.dialog_text}))
			print("META_CAPTURE_ISOLATED=",meta_profile.path.is_empty())
			if "--capture-profile-protection" in OS.get_cmdline_user_args():
				var test_path: String = "user://test_packaged_protection_%d.json" % Time.get_ticks_usec()
				var legacy: Dictionary = MetaProfile.fresh();legacy.schema = 2
				for bank in legacy.banks:
					bank.erase("mission_rewards");bank.ranks = Model.MetaTalents.empty_ranks()
				var legacy_file := FileAccess.open(test_path,FileAccess.WRITE)
				legacy_file.store_buffer(MetaProfile.Codec.encode(legacy));legacy_file.close()
				var stored = MetaProfile.new(test_path)
				var id: int = stored.begin_run(capture_faction)
				var ok: bool = id > 0 and stored.credit(id,capture_faction,10,true)
				var xp_id: int = stored.begin_mission(capture_faction,"capture.xp",0,10,197)
				ok = ok and xp_id > 0 and stored.credit_mission(xp_id,capture_faction,10,true) and stored.allocate(capture_faction,0)
				var sealed: PackedByteArray = FileAccess.get_file_as_bytes(test_path)
				MetaProfile.Codec.cache.clear()
				var reopened = MetaProfile.new(test_path)
				ok = ok and not reopened.blocked and reopened.data.banks[capture_faction].resource == 60 and reopened.data.banks[capture_faction].ranks[0] == 1 and reopened.data.banks[capture_faction].xp == 197
				ok = ok and sealed.slice(0,MetaProfile.Codec.MAGIC.length()) == MetaProfile.Codec.MAGIC.to_utf8_buffer()
				var mission_id: int = reopened.begin_mission(capture_faction,"capture.mission",9)
				ok = ok and reopened.data.schema == MetaProfile.SCHEMA_VERSION and mission_id > 0 and reopened.credit_mission(mission_id,capture_faction,10,true)
				MetaProfile.Codec.cache.clear();reopened = MetaProfile.new(test_path)
				ok = ok and reopened.data.banks[capture_faction].resource == 69 and reopened.data.banks[capture_faction].mission_rewards.has("capture.mission")
				mission_id = reopened.begin_mission(capture_faction,"capture.mission",999)
				ok = ok and reopened.credit_mission(mission_id,capture_faction,10,true) and reopened.data.banks[capture_faction].resource == 69 and reopened.data.run.mission_earned == 0
				print("MISSION_LEDGER_PROTECTION=",ok)
				var parent_run: int = reopened.begin_mission(capture_faction,"capture.parent",0,10,10000)
				var parent_ok: bool = parent_run > 0 and reopened.credit_mission(parent_run,capture_faction,10,true)
				var parent_node: int = Linked.index_for(0,5);var child_node: int = Linked.index_for(0,7)
				for index in [0,0,parent_node,parent_node]: parent_ok = reopened.allocate(capture_faction,index) and parent_ok
				var unchanged: String = JSON.stringify(reopened.data)
				parent_ok = parent_ok and not reopened.allocate(capture_faction,child_node) and JSON.stringify(reopened.data) == unchanged
				parent_ok = reopened.allocate(capture_faction,parent_node) and parent_ok
				parent_ok = reopened.allocate(capture_faction,child_node) and parent_ok
				MetaProfile.Codec.cache.clear();reopened = MetaProfile.new(test_path)
				parent_ok = parent_ok and not reopened.blocked and reopened.data.banks[capture_faction].ranks[parent_node] == 3 and reopened.data.banks[capture_faction].ranks[child_node] == 1
				print("PARENT_PROTECTION=",parent_ok);ok = ok and parent_ok
				meta_profile = MetaProfile.new("");meta_profile.data = reopened.data.duplicate(true);_open_meta(capture_faction)
				meta_menu._inspect(child_node)
				for suffix in ["",".bak",".tmp",".v082.bak",".v084.bak",".v086.bak",".v087.bak"]:
					if FileAccess.file_exists(test_path+suffix): DirAccess.remove_absolute(test_path+suffix)
				print("PROFILE_PROTECTION=",ok)
		if "--capture-meta-rewards" in OS.get_cmdline_user_args():
			_update_meta_summary()
			print("META_REWARD_SNAPSHOT=",JSON.stringify({"faction":model.faction,"info":_meta_reward_summary(),"banks":[meta_profile.data.banks[0].resource,meta_profile.data.banks[1].resource],"isolated":meta_profile.path.is_empty(),"home":reset_button.visible,"talents":summary_talents_button.visible}))
		if "--capture-meta-loadout" in OS.get_cmdline_user_args():
			_refresh_loadout_label()
			if summary_open: _set_summary_tab(3)
			print("LOADOUT_SNAPSHOT=",JSON.stringify({"faction":model.faction,"points":Model.MetaTalents.spent(model.meta_ranks),"caption":loadout_label.text,"summary":summary_open,"tab":summary_tab,"readonly":not meta_menu.visible,"isolated":meta_profile.path.is_empty()}))
		if "--capture-expanded-summary" in OS.get_cmdline_user_args():
			_set_summary_tab(3)
			print("EXPANDED_SUMMARY=",JSON.stringify({"points":Model.MetaTalents.spent(model.meta_ranks),"visible":summary_loadout_extra[0].visible,"text":summary_loadout_extra[0].text,"isolated":meta_profile.path.is_empty()}))
		if "--capture-meta-rewards" in OS.get_cmdline_user_args() or "--capture-meta-loadout" in OS.get_cmdline_user_args():
			faction_label.text = "CONTRÔLE PROGRESSION · BUDGET IMPOSÉ"
		if capture_state == "selection":
			_refresh_home_progress()
			print("HOME_SNAPSHOT=",JSON.stringify({"isolated":meta_profile.path.is_empty(),"resources":[home_resources[0].text,home_resources[1].text],"points":[home_points[0].text,home_points[1].text],"hints":[home_hints[0].text,home_hints[1].text],"hp":[home_hp[0].text,home_hp[1].text],"notice":meta_income.text,"readonly":meta_profile.data.serial == 0 and not meta_menu.visible}))
		if capture_state == "talents":
			var states: Array[String] = []
			for button in meta_menu.nodes: states.append(button.state)
			var all_visible: bool = true
			for index in range(meta_menu.nodes.size()):
				all_visible = all_visible and meta_menu.boards[Linked.coordinates(index).x].get_global_rect().encloses(meta_menu.nodes[index].get_global_rect())
			print("LINKED_SNAPSHOT=",JSON.stringify({"all_visible":all_visible,"links_per_tree":Linked.PARENTS.size(),"valid":Linked.valid(meta_menu._current_ranks()),"prerequisites":states.count("prerequisite")}))
			print("TALENT_STATES_SNAPSHOT=",JSON.stringify({"heading":meta_menu.balance.text,"roles":meta_menu.point_labels.map(func(label): return label.text),"highlighted":meta_menu.nodes.filter(func(node): return node.highlighted).size(),"inspected":meta_menu.inspected,"hint":meta_menu.notice.text,"states":states,"isolated":meta_profile.path.is_empty(),"progress":meta_menu.boards[0].progress,"buy_hidden":not meta_menu.buy.visible and meta_menu.buy.disabled,"xp":meta_profile.data.banks[capture_faction].xp,"xp_label":meta_menu.xp_label.text}))
		if "--capture-fortress" in OS.get_cmdline_user_args():
			var style: Dictionary = MapView.fortress_style(model.faction)
			var condition: int = MapView.fortress_condition(model.fortress_hp,model.max_hp)
			print("FORTRESS_SNAPSHOT=",JSON.stringify({"faction":style.faction,"banner":style.flag.to_html(false),"e6_clear":not map_view.castle_bounds().has_point(MapView.project(model.slots[-1])),"hp":model.fortress_hp,"condition":condition,"gauge":MapView.fortress_gauge_fill(model.fortress_hp,model.max_hp)}))
		if "--capture-forecast-portraits" in OS.get_cmdline_user_args():
			var portraits: Array = []
			for index in range(forecast_data.groups.size()):
				var id: String = Model.Enemies.for_profile(forecast_data.groups[index].type,model.faction).id
				var texture: Texture2D = forecast_portraits[index].texture # portrait cadré de Codex depuis la v0.295
				portraits.append({"id":id,"profile":forecast_data.groups[index].type,"cropped":texture != null and texture == Portraits.enemy_portrait(id) and texture.resource_path == "res://assets/ui/portraits/enemies/%s.png" % id})
			print("FORECAST_PORTRAITS_SNAPSHOT=",JSON.stringify({"faction":model.faction,"wave":forecast_wave,"portraits":portraits,"visible":forecast_panel.visible}))
		if "--capture-hud" in OS.get_cmdline_user_args():
			if "--capture-combat-details" in OS.get_cmdline_user_args(): _toggle_combat_numbers()
			print("HUD_SNAPSHOT=",JSON.stringify({"details":combat_numbers_visible,"time_visible":time_label.visible,"tally":_combat_tally_text(),"numbers":numbers_label.text,"hp":fortress_bar.value,"max_hp":fortress_bar.max_value}))
		if capture_state == "purchase":
			var ghost: Dictionary = map_view.purchase_ghost()
			print("PURCHASE_GHOST_SNAPSHOT=",JSON.stringify({"visible":not ghost.is_empty(),"type":ghost.get("type",-1),"slot":ghost.get("slot",-1),"empty":model.defenders[selected].is_empty(),"gold":model.gold,"instances":model.next_instance_id}))
			if route_workshop: print("ROUTE_PURCHASE_HINT=",hint_label.text)
		if route_workshop and capture_state == "specialisation":
			print("ROUTE_SPECIALISATION=",JSON.stringify(specialisation_descriptions.map(func(label: Label): return label.text)))
		if capture_state == "campaign_menu": await _capture_campaign_menu(capture_faction)
		if capture_state == "campaign_sample": _capture_campaign_sample(capture_faction)
		if capture_state == "shop_menu": _capture_shop_menu(capture_faction)
		if capture_state == "mission_scout": _capture_mission_scout(capture_faction)
		if route_workshop and capture_state=="preparation":
			for argument in OS.get_cmdline_user_args():
				if argument.begins_with("--capture-route-wave="):
					model.wave = clampi(argument.trim_prefix("--capture-route-wave=").to_int(), 1, 10)
					model.spawn_schedule = Model.Campaign.schedule(model.wave, model.wave_set_id, model.extra_groups())
					_update_interface()
				if argument.begins_with("--capture-route-entry="):
					set_process(false)
					var index := clampi(argument.trim_prefix("--capture-route-entry=").to_int()-1,0,model.routes.size()-1)
					var area: Rect2 = map_view.entry_label_layouts()[index].area
					_update_wave_forecast(map_view.to_global(area.get_center()))
					print("ROUTE_ENTRY_HOVER=",JSON.stringify(map_view.highlighted_entries))
			if "--capture-route-hover" in OS.get_cmdline_user_args():
				set_process(false)
				_update_wave_forecast(forecast_rows[0].get_global_rect().get_center())
				print("ROUTE_HOVER_SNAPSHOT=",JSON.stringify({"isolated":meta_profile==null,"highlighted":map_view.highlighted_entries}))
			var group_routes: Array[String] = []
			for index in range(forecast_data.groups.size()):
				group_routes.append(forecast_routes[index].text if forecast_routes[index].visible else "")
			print("ROUTE_FORECAST_SNAPSHOT=",JSON.stringify({"faction":model.faction,"entries":map_view.entry_forecast,"note":forecast_note.text,"visible":forecast_panel.visible,"labels":map_view.entry_label_layouts().map(func(entry: Dictionary):return [entry.number,entry.count,entry.main]),"group_routes":group_routes}))
		if route_workshop and "--capture-route-inspection" in OS.get_cmdline_user_args():
			for enemy in model.enemies:
				if enemy.get("route_id","") != model.routes[1].id: continue
				inspection_pointer = MapView.enemy_bounds(enemy,model.faction,model.enemy_route_points(enemy),model.enemy_route_length(enemy)).get_center()
				break
			_update_enemy_inspector()
			print("ENEMY_ENTRY_SNAPSHOT=",JSON.stringify({"visible":enemy_inspector.visible,"entry":enemy_entry.text,"route":model.routes[1].id}))
		if capture_state == "wolf_walk":
			# Fixture visuelle isolée : quatre directions du trajet, sans profil joueur.
			model.enemies.clear();model.damage_events.clear();model.spawn_schedule.clear();model.spawned=4;model.phase="combat"
			var pose_offset:=0.0
			var route_impact := route_workshop and "--capture-route-hit" in OS.get_cmdline_user_args()
			for argument in OS.get_cmdline_user_args():
				if argument.begins_with("--capture-wolf-offset="): pose_offset=float(argument.trim_prefix("--capture-wolf-offset="))
			for index in range(4):
				var enemy: Dictionary=Model.make_enemy(index,1 if route_impact else 0,0.0,model.faction)
				enemy.distance=[2.0,7.0,11.5,16.5][index]+pose_offset
				if route_impact: enemy.route_id = model.routes[index%model.routes.size()].id
				model.enemies.append(enemy)
			if route_impact or "--capture-wolf-hit" in OS.get_cmdline_user_args():
				var damage := {}
				for enemy in model.enemies:
					damage[enemy.id] = enemy.max_hp*0.5
				model._apply_damage(damage)
				model.elapsed += 0.045
				print("WOLF_IMPACT_SNAPSHOT=",JSON.stringify({"events":model.damage_events.size(),"faction":model.faction}))
			_update_interface()
			print("WOLF_SNAPSHOT=",JSON.stringify({"isolated":meta_profile == null or meta_profile.path.is_empty(),"count":model.enemies.size(),"faction":model.faction,"four_views":MapView.SheetAnimations.is_four_view(MapView.SheetAnimations.spec_for("enemy.neutral.wolf"))}))
		map_view.queue_redraw()
		if capture_state == "bank_guardian":
			print("GUARDIAN_INSPECTION_SNAPSHOT=",JSON.stringify({"inspected":map_view.inspected_enemy_id,"status":enemy_status.text,"links":map_view.inspected_protection_links().size(),"visible":enemy_inspector.visible}))
		if not capture_timeline.is_empty(): await _capture_timeline(capture_path,capture_timeline)
		await RenderingServer.frame_post_draw
		var error: Error = get_viewport().get_texture().get_image().save_png(capture_path)
		print("CAPTURE_RESULT=", error)
		get_tree().quit(error)

func _capture_mission_scout(camp: int) -> void:
	meta_profile=MetaProfile.new("")
	var number:=1
	var wave := 0
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--capture-scout-mission="): number=clampi(int(argument.trim_prefix("--capture-scout-mission=")),1,20)
		if argument.begins_with("--capture-scout-wave="): wave = maxi(0, int(argument.trim_prefix("--capture-scout-wave=")))
	var before: String=JSON.stringify(meta_profile.data)
	_open_campaign(camp,(number-1)/10+1);campaign_menu._select((number-1)%10);campaign_menu._scout()
	var scout=campaign_menu.scout
	if wave > 0 and wave < scout.wave_filter.item_count:
		scout.wave_filter.select(wave)
		scout.wave_filter.item_selected.emit(wave)
	print("SCOUT_SNAPSHOT=",JSON.stringify({"isolated":meta_profile.path.is_empty(),"faction":camp,"mission":number,"visible":scout.visible,"blocked":campaign_menu.overlay_blocked,"unchanged":before==JSON.stringify(meta_profile.data),"heading":scout.heading.text,"subtitle":scout.subtitle.text,"entries":scout.entries,"names":scout.cards.filter(func(card):return card.visible).map(func(card):return card.get_node("Name").text),"details":scout.cards.filter(func(card):return card.visible).map(func(card):return card.get_node("Details").text),"note":scout.note.text}))

func _capture_shop_menu(camp: int) -> void:
	meta_profile=MetaProfile.new("");meta_profile.data.banks[camp].resource=420
	_open_campaign(camp);_open_shop(camp)
	var index: int=-1
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--capture-shop-comparison="): index=int(argument.trim_prefix("--capture-shop-comparison="))
	if "--capture-shop-owned" in OS.get_cmdline_user_args():
		shop_menu._buy(0);shop_menu._buy(1);shop_menu._select(1)
	if "--capture-shop-heroic" in OS.get_cmdline_user_args(): # amélioration héroïque (v0.268, contrôle seulement) : Héroïque ouvert, deux unités achetées, la première améliorée
		for number in range(1,101):
			var run: int = meta_profile.begin_mission(camp,CampaignCatalogue.id_for(number),0,10,0)
			meta_profile.credit_mission(run,camp,10,true)
		meta_profile.data.banks[camp].resource = 2000
		shop_menu._buy(0);shop_menu._buy(1);shop_menu._buy(0);shop_menu._select(0)
	var before: String=JSON.stringify(meta_profile.data)
	if index in [0,1]: shop_menu._compare(index)
	print("SHOP_COMPARISON_SNAPSHOT=",JSON.stringify({"isolated":meta_profile.path.is_empty(),"faction":camp,"comparison":shop_menu.comparison_overlay.visible,"index":index,"title":shop_menu.comparison_title.text,"headers":shop_menu.comparison_headers.map(func(label: Label):return label.text),"rows":shop_menu.comparison_rows.filter(func(row: Array):return row[0].visible).map(func(row: Array):return row.map(func(label: Label):return label.text)),"profile_unchanged":before==JSON.stringify(meta_profile.data),"balance":meta_profile.data.banks[camp].resource,"selected":meta_profile.selected_shop_type(camp)}))

func _capture_campaign_menu(camp: int) -> void:
	# Profils de contrôle isolés ; aucun accès à la progression du joueur.
	meta_profile = MetaProfile.new("")
	var variant: String = "fresh"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--capture-campaign="): variant = argument.trim_prefix("--capture-campaign=")
	if variant == "completed":
		var id: int = meta_profile.begin_mission(camp,"campaign.001",60,10,100)
		var credited: bool = meta_profile.credit_mission(id,camp,10,true)
		if not credited: push_error("Échec du profil de contrôle de campagne.");return
	var mountain_preview := variant in ["slate","slateplay","ridges","ridgesplay"] or variant.begins_with("ford") or variant.begins_with("mountain") or variant.begins_with("marsh") or variant.begins_with("volcano") or variant.begins_with("ash") or variant.begins_with("citadel") or variant.begins_with("garrison") or variant.begins_with("dune") or variant.begins_with("mine") or variant.begins_with("sky") or variant.begins_with("coast") or variant.begins_with("necro")
	var mountain_number := 21
	if variant.begins_with("ridges"): mountain_number = 22
	if variant.begins_with("ford"): mountain_number = clampi(variant.trim_prefix("ford").trim_suffix("play").trim_suffix("completed").to_int(),2,20)
	if variant.begins_with("marsh"): mountain_number = clampi(variant.trim_prefix("marsh").trim_suffix("play").trim_suffix("completed").to_int(),41,60)
	if variant.begins_with("volcano"): mountain_number = clampi(variant.trim_prefix("volcano").trim_suffix("play").trim_suffix("completed").to_int(),61,70)
	if variant.begins_with("ash"): mountain_number = clampi(variant.trim_prefix("ash").trim_suffix("play").trim_suffix("completed").to_int(),71,80)
	if variant.begins_with("citadel"): mountain_number = clampi(variant.trim_prefix("citadel").trim_suffix("play").trim_suffix("completed").to_int(),81,90)
	if variant.begins_with("garrison"): mountain_number = clampi(variant.trim_prefix("garrison").trim_suffix("play").trim_suffix("completed").to_int(),91,100)
	if variant.begins_with("dune"): mountain_number = clampi(variant.trim_prefix("dune").trim_suffix("play").trim_suffix("completed").to_int(),101,120)
	if variant.begins_with("mine"): mountain_number = clampi(variant.trim_prefix("mine").trim_suffix("play").trim_suffix("completed").to_int(),121,140)
	if variant.begins_with("sky"): mountain_number = clampi(variant.trim_prefix("sky").trim_suffix("play").trim_suffix("completed").to_int(),141,160)
	if variant.begins_with("coast"): mountain_number = clampi(variant.trim_prefix("coast").trim_suffix("play").trim_suffix("completed").to_int(),161,180)
	if variant.begins_with("necro"): mountain_number = clampi(variant.trim_prefix("necro").trim_suffix("play").trim_suffix("completed").to_int(),181,200)
	if variant.begins_with("mountain"):
		mountain_number = clampi(variant.trim_prefix("mountain").trim_suffix("play").trim_suffix("completed").to_int(),23,40)
	if (variant.begins_with("terrain") and variant.trim_prefix("terrain").is_valid_int()) or mountain_preview:
		var target := mountain_number if mountain_preview else clampi(int(variant.trim_prefix("terrain")),2,10)
		for number in range(1,target+1 if mountain_preview and variant.ends_with("completed") else target):
			var entry: Dictionary = CampaignCatalogue.definition(number)
			var id: int = meta_profile.begin_mission(camp,entry.id,entry.po,entry.waves,entry.xp)
			var credited: bool = meta_profile.credit_mission(id,camp,entry.waves,true)
			if not credited: push_error("Échec du profil isolé des aperçus de terrain.");return
	if variant == "blocked":
		meta_profile.blocked = true;meta_profile.error = "Sauvegarde indisponible simulée pour le contrôle."
	_open_campaign(camp,20 if variant == "future" else (mountain_number-1)/10+1 if mountain_preview else 1)
	# --capture-difficulty=1 : onglet de difficulté affiché (v0.257), avant un éventuel lancement « play ».
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--capture-difficulty="): campaign_menu._difficulty(clampi(argument.trim_prefix("--capture-difficulty=").to_int(),0,2))
	# Difficulté supérieure (v0.259) : les missions qui précèdent celle de la variante sont aussi réussies dans cette difficulté, puis la mission est choisie.
	if mountain_preview and campaign_menu.difficulty > 0:
		for number in range(mountain_number if variant.ends_with("completed") else mountain_number-1,CampaignCatalogue.INFINITE_REQUIREMENT): # ouverture : 100 missions du Normal
			var normal_run: int = meta_profile.begin_mission(camp,CampaignCatalogue.id_for(number+1),1,10,0)
			meta_profile.credit_mission(normal_run,camp,10,true)
		for number in range(1,mountain_number):
			var heroic_run: int = meta_profile.begin_mission(camp,CampaignCatalogue.id_for(number,campaign_menu.difficulty),1,10,0)
			meta_profile.credit_mission(heroic_run,camp,10,true)
		campaign_menu._difficulty(campaign_menu.difficulty)
		campaign_menu._chapter((mountain_number-1)/10+1);campaign_menu._select((mountain_number-1)%10)
	if mountain_preview and campaign_menu.difficulty == 0: campaign_menu._select((mountain_number-1)%10)
	if variant.begins_with("terrain") or variant == "locked2":
		campaign_menu._select(clampi(int(variant.trim_prefix("terrain")),2,10)-1 if variant != "locked2" else 1)
		campaign_menu.initial_focus().grab_focus()
	if variant == "future":
		campaign_menu._select(9);campaign_menu.nodes[9].grab_focus()
	if variant == "talents": campaign_menu._talents()
	if "--capture-heroic-overview" in OS.get_cmdline_user_args(): campaign_menu._heroic_detail() # fiche Héroïque du chapitre affiché (v0.267, contrôle seulement)
	if variant == "returned":
		meta_profile.data.banks[camp].points = 51;meta_profile.data.banks[camp].xp = 10000
		meta_profile.data.banks[camp].ranks = _capture_expanded_ranks(0)
		campaign_menu.refresh();campaign_menu._launch()
		_prepare_campaign_capture("victory");_sync_meta_rewards(true);_update_interface();_show_run_summary()
		_summary_to_campaign()
	await get_tree().process_frame
	await get_tree().process_frame
	var status: Dictionary = meta_profile.campaign_status(camp)
	var other: Dictionary = meta_profile.campaign_status(1-camp)
	var bank: Dictionary = meta_profile.data.banks[camp]
	var preview: Dictionary = campaign_menu.terrain_preview.geometry()
	var paths: Array = preview.get("paths",[])
	print("CAMPAIGN_SNAPSHOT=",JSON.stringify({"mission_states":campaign_menu.nodes.map(func(node): return node.state),"chapter_visible":campaign_menu.chapter_in_view(),"start_label":campaign_menu.start_button.text,"preview_map":preview.get("id",""),"preview_slots":preview.get("slots",[]).size(),"preview_routes":paths.size(),"preview_segments":0 if paths.is_empty() else paths[0].size()-1,"variant":variant,"faction":camp,"isolated":meta_profile.path.is_empty(),"menu":campaign_menu.visible,"talents":meta_menu.visible,"chapter":campaign_menu.chapter,"selected":(campaign_menu.chapter-1)*10+campaign_menu.selected+1,"completed":status.get("completed",-1),"other_completed":other.get("completed",-1),"disabled":campaign_menu.start_button.disabled,"po":bank.resource,"xp":bank.xp,"nodes":campaign_menu.nodes.size(),"chapters":campaign_menu.chapter_buttons.size(),"fresh":model.gold == 150 and model.bonuses.is_empty() and model.defenders.all(func(unit): return unit.is_empty()),"choosing":choosing_faction}))
	if "--capture-heroic-unit" in OS.get_cmdline_user_args() and campaign_menu.difficulty > 0: # unité héroïque (v0.269, contrôle seulement) : les 200 missions héroïques réussies
		for number in range(1,CampaignCatalogue.TOTAL_MISSIONS+1):
			if meta_profile.campaign_status(camp,campaign_menu.difficulty).missions[number-1]: continue
			var heroic_run: int = meta_profile.begin_mission(camp,CampaignCatalogue.id_for(number,campaign_menu.difficulty),1,10,0)
			meta_profile.credit_mission(heroic_run,camp,10,true)
		campaign_menu.refresh()
	if mountain_preview and variant.ends_with("play"):
		campaign_menu._launch()
		for argument in OS.get_cmdline_user_args(): # --capture-seed=N : graine fixe de la partie (tirages des bonus et des champions), pour des captures reproductibles.
			if argument.begins_with("--capture-seed="): model.rng.seed = argument.trim_prefix("--capture-seed=").to_int()
		print("SLATE_MISSION=",JSON.stringify({"map":model.map_definition.id,"routes":model.routes.size(),"hp_percent":model.enemy_hp_percent,"mission":mission_definition.get("id",""),"faction":model.faction,"menu":campaign_menu.visible,"hp":model.fortress_hp,"gold":model.gold,"forecast":map_view.entry_forecast.size(),"active_profile_run":meta_run_id > 0}))
		if variant.begins_with("marsh"): print("MARSH_SNAPSHOT=",JSON.stringify({"isolated":meta_profile.path.is_empty(),"map":model.map_definition.id,"decoration":model.map_definition.decoration,"scenery_count":map_view.terrain_details.size(),"affix_empty":model.combat_affix.is_empty(),"affix_visible":affix_label.visible}))
		if model.combat_affix.get("id","") == "headwinds": print("HEADWINDS_SNAPSHOT=",JSON.stringify({"affix":model.combat_affix,"visible":affix_label.visible,"text":affix_label.text}))
		if model.eruption_enabled(): print("ERUPTIONS_SNAPSHOT=",JSON.stringify({"affix":model.combat_affix,"visible":affix_label.visible,"text":affix_label.text}))
		if model.mist_enabled(): print("SEAMIST_SNAPSHOT=",JSON.stringify({"affix":model.combat_affix,"visible":affix_label.visible,"text":affix_label.text}))
		if model.storm_enabled(): print("SANDSTORM_SNAPSHOT=",JSON.stringify({"affix":model.combat_affix,"visible":affix_label.visible,"text":affix_label.text}))
		if "--capture-heroic-unit" in OS.get_cmdline_user_args() and model.heroic_unit_enabled: # unité héroïque posée à l'emplacement 3, emplacement 1 libre affiché
			model.gold = 5000;model.buy(2,model.available_types()[-1])
			selected = 0;map_view.selected = 0;_update_interface()
		if "--capture-mountain-defence" in OS.get_cmdline_user_args():
			if "--capture-full-army" in OS.get_cmdline_user_args():
				# Armée complète pour le contrôle visuel : six défenseurs de niveaux variés (or d'essai, pas une campagne jouée).
				model.gold = 5000
				for slot in range(model.slots.size()):
					model.buy(slot,camp*3+slot%3)
					for _upgrade in range(slot%3): model.upgrade(slot)
			else:
				model.buy(3,camp*3)
				model.buy(4,camp*3+1)
			selected = 3
			map_view.selected = 3
			_update_interface()

## Joue le combat de la mission en cours et enregistre une image à chaque instant demandé (fichier `<base>_tNN.NN.png`).
## Le temps est celui de la simulation : le résultat ne dépend ni de la vitesse ni de la machine.
func _capture_timeline(base: String, entries: Array[Dictionary]) -> void:
	for entry in entries:
		var wave_number: int = int(entry.wave)
		var time: float = float(entry.time)
		if wave_number > 0 and wave_number != model.wave:
			# Saut de vague pour le contrôle visuel : la vague demandée repart de zéro avec l'armée actuelle, sans jouer les précédentes.
			model.enemies.clear()
			model.phase = "finished"
			model.wave = wave_number-1
			if not model.prepare_next_wave(): return
		if model.phase == "preparation" and not model.start(): return
		_capture_timed_kills(time)
		if time > model.elapsed and model.active: model.advance(time-model.elapsed)
		_capture_forced_kills()
		_update_interface()
		map_view.queue_redraw()
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var path: String = ("%s_t%05.2f.png" if wave_number == 0 else "%s_v%02d_t%05.2f.png") % ([base.get_basename(),time] if wave_number == 0 else [base.get_basename(),wave_number,time])
		var error: Error = get_viewport().get_texture().get_image().save_png(path)
		print("TIMELINE_FRAME=",JSON.stringify({"time":time,"wave":model.wave,"enemies":model.enemies.size(),"elapsed":model.elapsed,"phase":model.phase,"file":path,"result":error,"eruption":model.eruption_status() if model.eruption_enabled() else {}}))

## Film d'éliminations : `--capture-kills=16:0+2,17.5:1` élimine à 16 s les ennemis de rang 0 et 2 (dans l'ordre d'arrivée), puis à 17,5 s celui de rang 1.
## Chaque instant se joue une seule fois, à la seconde simulée exacte : des captures lancées séparément montrent le même combat.
func _capture_timed_kills(until: float) -> void:
	for argument in OS.get_cmdline_user_args():
		if not argument.begins_with("--capture-kills="): continue
		for part in argument.trim_prefix("--capture-kills=").split(","):
			var pair: PackedStringArray = part.split(":")
			var instant: float = float(pair[0])
			if pair.size() < 2 or instant > until or instant <= model.elapsed or not model.active: continue
			model.advance(instant-model.elapsed)
			var damage := {}
			for rank in pair[1].split("+"):
				if int(rank) < model.enemies.size(): damage[model.enemies[int(rank)].id] = 1000000.0
			model._apply_damage(damage)

## Contrôle visuel du signal d'élimination : `--capture-kill=N,AGE` retire les N premiers ennemis à l'instant de l'image, puis laisse passer AGE secondes simulées.
func _capture_forced_kills() -> void:
	for argument in OS.get_cmdline_user_args():
		if not argument.begins_with("--capture-kill="): continue
		var parts: PackedStringArray = argument.trim_prefix("--capture-kill=").split(",")
		var damage := {}
		for index in range(mini(int(parts[0]),model.enemies.size())): damage[model.enemies[index].id] = 1000000.0
		model._apply_damage(damage)
		if parts.size() > 1 and model.active: model.advance(float(parts[1]))

func _capture_sample_combat() -> void:
	model.rng.seed = 42
	# Outil de contrôle (captures, tests de parcours) : ses stratégies sont réglées sur la courbe de base des PV d'ennemis, sans le coefficient de rééquilibrage de la v0.232 (la mission lancée garde ses PV réels jusqu'ici).
	var sample_number: int = CampaignCatalogue.number_for(str(mission_definition.get("id","")))
	if sample_number > 0: model.enemy_hp_percent = int(CampaignCatalogue.definition(sample_number).get("hp_percent",model.enemy_hp_percent))
	var positions: Array = [[1,2,4],[1,3,4],[1,2,4]][model.enemy_hp_percent-100] if model.enemy_hp_percent <= 102 else [0,1,2]
	var types: Array = [0,2,1] if model.faction == 1 and model.enemy_hp_percent > 100 else [0,1,2]
	if model.enemy_hp_percent in [104,107,108]: types = [0,1,2]
	var third_wave: int = 4
	var upgrade_wave: int = 5
	if model.faction == 1 and model.flood_enabled(): # Depuis la Crue (v0.245), l'ancienne stratégie fixe de la Horde perd la mission 6.
		types = [1,1,0];third_wave = 3;upgrade_wave = 4
	model.buy(positions[0],model.faction*3+types[0]);model.buy(positions[1],model.faction*3+types[1])
	for wave in range(1,11):
		if wave == 2 and (model.faction == 1 or model.enemy_hp_percent > 102): model.upgrade(positions[0])
		if wave >= third_wave and model.defenders[positions[2]].is_empty(): model.buy(positions[2],model.faction*3+types[2])
		if wave >= upgrade_wave:
			for slot in positions:
				if not model.defenders[slot].is_empty(): model.upgrade(slot,0 if model.defenders[slot].level == 3 else -1)
		model.start();model.advance(300)
		if model.phase == "defeat": return
		if model.phase == "bonus": model.choose_bonus(model.bonus_offer[0])
		if wave < 10: model.prepare_next_wave()

func _capture_campaign_sample(camp: int) -> void:
	meta_profile = MetaProfile.new("")
	var target: int = 3;var stage: String = "journey"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--capture-mission="): target = clampi(int(argument.trim_prefix("--capture-mission=")),2,10)
		if argument.begins_with("--capture-sample-state="): stage = argument.trim_prefix("--capture-sample-state=")
	for number in range(1,target+1):
		_open_campaign(camp);campaign_menu._select(number-1);campaign_menu._launch()
		if choosing_faction: push_error("Mission de contrôle non lancée.");return
		# Échantillon de contrôle : courbe de PV de base (sans le coefficient de rééquilibrage de la v0.232), pour garder des captures et des stratégies fixes.
		model.enemy_hp_percent = int(CampaignCatalogue.definition(number).get("hp_percent",model.enemy_hp_percent))
		if number == target and stage == "preparation": break
		if number == target and stage == "inspection":
			model.start();model.advance(1)
			var enemy: Dictionary = model.enemies[0]
			inspection_pointer = MapView.enemy_bounds(enemy,camp,model.path_points,model.path_length).get_center()
			break
		_capture_sample_combat();_sync_meta_rewards(true);_update_interface();_show_run_summary()
		if model.phase != "victory": push_error("Mission de contrôle non remportée.");return
		if number == target and stage == "summary":
			_export_run_report();print("RUN_REPORT_FOLDER=",report_folder);break
		_summary_to_campaign()
		if number == 2:
			var allocated: bool = meta_profile.allocate(camp,0)
			if not allocated: push_error("Premier point de contrôle non investi.");return
			campaign_menu.refresh()
	_update_interface()
	var bank: Dictionary = meta_profile.data.banks[camp]
	print("SAMPLE_SNAPSHOT=",JSON.stringify({"faction":camp,"mission":target,"stage":stage,"scenery_count":map_view.terrain_details.size(),"map":model.map_definition.id,"hp_percent":model.enemy_hp_percent,"xp":bank.xp,"po":bank.resource,"points":bank.points,"rank":bank.ranks[0],"completed":meta_profile.campaign_status(camp).completed,"other":meta_profile.campaign_status(1-camp).completed,"isolated":meta_profile.path.is_empty(),"summary":summary_open,"menu":campaign_menu.visible,"enemy_health":enemy_health.text,"title":map_caption.text,"selection":(campaign_menu.chapter-1)*10+campaign_menu.selected+1,"reward_note":summary_meta_note.text if summary_open else "","talent_action":summary_talents_button.text if summary_open else "","summary_mission":summary_subtitle.text if summary_open else ""}))

func _capture_linked_spend_to(ranks: Array, tree: int, target: int) -> bool:
	while Linked.tree_spent(ranks,tree) < target:
		var advanced: bool = false
		for local in range(21):
			if local in [9,18]: continue
			var index: int = Linked.index_for(tree,local)
			if Linked.allocation_error(ranks,index,51).is_empty():
				ranks[index] += 1;advanced = true;break
		if not advanced: return false
	return true
func _capture_linked_invest(ranks: Array, tree: int, local: int, target: int) -> bool:
	var index: int = Linked.index_for(tree,local)
	while ranks[index] < target:
		if not Linked.allocation_error(ranks,index,51).is_empty(): return false
		ranks[index] += 1
	return true
func _capture_expanded_ranks(tree: int) -> Array:
	var ranks: Array = Linked.empty_ranks()
	for target_tree in [tree,(tree+1)%3]:
		if not _capture_linked_invest(ranks,target_tree,5,3) or not _capture_linked_invest(ranks,target_tree,0,2) or not _capture_linked_invest(ranks,target_tree,7,3): return []
		if not _capture_linked_spend_to(ranks,target_tree,15) or not _capture_linked_invest(ranks,target_tree,9,1): return []
		if target_tree != tree:
			if not _capture_linked_spend_to(ranks,target_tree,20): return []
			continue
		if not _capture_linked_invest(ranks,tree,11,3) or not _capture_linked_spend_to(ranks,tree,25) or not _capture_linked_invest(ranks,tree,16,3): return []
		if not _capture_linked_spend_to(ranks,tree,30) or not _capture_linked_invest(ranks,tree,18,1): return []
	return ranks
func _process(delta: float) -> void:
	wave_notice_remaining = maxf(0.0,wave_notice_remaining-maxf(0.0,delta))
	meta_retry_remaining = maxf(0.0,meta_retry_remaining-delta)
	breach_remaining = maxf(0.0,breach_remaining-delta)
	if breach_remaining <= 0.0: map_view.breach_feedback = {}
	var was_active: bool = model.active
	var hp_before: int = model.fortress_hp
	var escaped_before: int = model.total_escaped
	var repaired_before: int = model.repaired_total
	var cut_before: int = model.pact_cut_total
	var events_before: int = model.event_log.size()
	model.advance(delta * speed)
	_sync_meta_rewards()
	var passed: int = model.total_escaped-escaped_before
	# Perte réellement subie aux passages (v0.307, maquette 2861dbc1) : sans les réparations ni le Pacte de sang de la même fin de vague.
	var lost: int = hp_before-model.fortress_hp+(model.repaired_total-repaired_before)-(model.pact_cut_total-cut_before)
	var cues: Dictionary = WaveCues.read_events(model.event_log,events_before)
	cues.repair = model.repaired_total-repaired_before
	cues.merge(GateCues.read_events(model.event_log,events_before))
	if passed > 0 and lost > 0:
		var first: float = _first_arrival_time(events_before)
		if not map_view.breach_feedback.is_empty() and first >= breach_batch_at and first-breach_batch_at <= BREACH_MERGE_SECONDS+0.000001:
			map_view.breach_feedback = {"count":int(map_view.breach_feedback.count)+passed,"damage":int(map_view.breach_feedback.damage)+lost}
		else:
			breach_batch_at = first
			map_view.breach_feedback = {"count":passed,"damage":lost}
		breach_remaining = BREACH_NOTICE_SECONDS
	_sync_countdown()
	# Une fin de combat arme le délai complet, même après une image très longue.
	if not was_active and model.phase == "finished" and countdown_remaining >= 0.0 and not _countdown_paused():
		countdown_remaining = maxf(0.0, countdown_remaining - delta)
		if countdown_remaining <= 0.0:
			_start()
	_update_interface()
	_queue_wave_cues(cues)
	map_view.queue_redraw()

## Temps de combat de la première arrivée à la forteresse parmi les événements récents (le moteur journalise chaque arrivée, bloquée ou non).
func _first_arrival_time(from: int) -> float:
	for index in range(from,model.event_log.size()):
		var event: String = model.event_log[index]
		if " arrivee " in event: return float(event.get_slice(" ",0))
	return model.elapsed

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		inspection_pointer = event.position
		_update_enemy_inspector()
		map_view.queue_redraw()

func _countdown_paused() -> bool:
	return pending_slot >= 0 or overview_open or shop_pick_open

func _sync_countdown() -> void:
	if model.phase == "bonus":
		overview_open = false # Le choix obligatoire remplace la simple lecture.
	if model.phase in ["victory", "defeat"]:
		autoplay_started = false
	if not autoplay_started or model.phase != "finished":
		countdown_wave = -1
		countdown_remaining = -1.0
	elif countdown_wave != model.wave:
		countdown_wave = model.wave
		countdown_remaining = INTER_WAVE_SECONDS

func _prepare_campaign_capture(state: String) -> void:
	# Référence financée au budget normal ; même politique que test_campaign.gd.
	model.rng.seed = 42
	# --capture-heroic (v0.261, contrôle seulement) : partie à bonus héroïques du chapitre 20 (choix héroïques aux vagues 2, 4 et 8 depuis la v0.264).
	var heroic: bool = "--capture-heroic" in OS.get_cmdline_user_args()
	if heroic: model.heroic_bonus_chapter = 20
	model.buy(0,model.faction*3)
	model.buy(1,model.faction*3+1)
	selected = 0
	map_view.selected = 0
	for wave in range(1,11):
		if wave >= 4 and model.defenders[2].is_empty(): model.buy(2,model.faction*3+2)
		if wave >= 5:
			for slot in [0,1,2]:
				if not model.defenders[slot].is_empty(): model.upgrade(slot,0 if model.defenders[slot].level == 3 else -1)
		model.start()
		if wave == 9 and state == "campaign":
			model.advance(12)
			return
		if wave == 10 and state == "boss_inspection":
			model.advance(5)
			return
		model.advance(300)
		if state == "bonus" and wave == (model.heroic_waves()[0] if heroic else model.bonus_waves()[0]):
			if heroic and model.phase == "bonus": model.choose_bonus(model.bonus_offer[0]) # second choix héroïque affiché
			return
		if model.phase == "defeat": return
		for _choice in range(3):
			if model.phase == "bonus": model.choose_bonus(model.bonus_offer[0])
		if (state == "forecast" and wave == 8) or (state == "forecast_boss" and wave == 9): return
		if state == "overview" and wave == 9:
			overview_open = true
			return
		if wave < 10: model.prepare_next_wave()

func _selection_blocked() -> bool:
	return meta_menu.visible or choosing_faction or pending_slot >= 0 or model.phase == "bonus" or overview_open or summary_open or shop_pick_open

func _select_slot(slot: int) -> bool:
	if _selection_blocked() or slot < 0 or slot >= model.slots.size(): return false
	selected = slot
	map_view.selected = slot
	_update_interface()
	map_view.queue_redraw()
	return true

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	if shop_menu.visible:
		shop_menu._unhandled_key_input(event)
		return
	if meta_menu.visible:
		if event.keycode == KEY_ESCAPE:
			meta_menu.close();get_viewport().set_input_as_handled()
		return
	if campaign_menu.visible:
		campaign_menu._unhandled_key_input(event)
		return
	if event.ctrl_pressed or event.alt_pressed or event.meta_pressed: return
	if event.keycode == KEY_ESCAPE or event.physical_keycode == KEY_ESCAPE:
		if bonus_panel.visible and bonus_detail_index >= 0:
			_close_bonus_details()
			get_viewport().set_input_as_handled()
			return
		if choosing_faction or model.phase == "bonus": return
		if shop_pick_open: _close_shop_pick()
		elif pending_slot >= 0: _cancel_specialisation()
		elif overview_open: _close_bonuses()
		elif summary_open: _close_run_summary()
		else: return
		get_viewport().set_input_as_handled()
		return
	var codes: Array[int] = [event.physical_keycode,event.keycode]
	for code in codes:
		var slot: int = code-KEY_1 if code >= KEY_1 and code <= KEY_8 else code-KEY_KP_1 if code >= KEY_KP_1 and code <= KEY_KP_8 else -1
		if slot >= 0:
			if _select_slot(slot):
				map_view.show_slot_numbers() # les numéros ne paraissent que pour qui se sert des touches (v0.291)
				get_viewport().set_input_as_handled()
			return

func _unhandled_input(event: InputEvent) -> void:
	if _selection_blocked(): return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var closest: int = -1
		var best: float = 27.0
		for index in range(model.slots.size()):
			var distance: float = MapView.project(model.slots[index]).distance_to(event.position)
			if distance < best:
				closest = index
				best = distance
		if closest >= 0:
			_select_slot(closest)

func _build_interface() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	var screen := Control.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tooltip_theme := Theme.new()
	var tooltip_style := StyleBoxFlat.new()
	tooltip_style.bg_color = Color("10271f")
	tooltip_style.border_color = Color("647d69")
	tooltip_style.set_border_width_all(1)
	tooltip_style.set_content_margin_all(12)
	tooltip_theme.set_stylebox("panel", "TooltipPanel", tooltip_style)
	tooltip_theme.set_font_size("font_size", "TooltipLabel", 14)
	tooltip_theme.set_color("font_color", "TooltipLabel", Color("e0e7db"))
	screen.theme = tooltip_theme
	ui.add_child(screen)
	MissionMarks.outlined(_label(screen, "FOR THE FORTRESS!", Vector2(32, 24), Vector2(300, 44), 29, Color("e0dbbf")))
	map_caption = MissionMarks.outlined(_label(screen, model.map_definition.title.to_upper(), Vector2(34, 71), Vector2(300, 24), 14, Color("9fb5a5")))
	for index in range(2): affix_icons.append(_picture(screen,Rect2(34+24*index,95,20,20)))
	affix_label = MissionMarks.outlined(_label(screen,"",Vector2(34,96),Vector2(440,20),13,Color("e5c777")))
	affix_label.tooltip_text = "Tous les défenseurs attaquent 10 % moins souvent. Les dégâts périodiques déjà appliqués gardent leur rythme."
	wave_notice = _panel(screen,Rect2(350,24,520,42))
	wave_notice_title = _label(wave_notice,"",Vector2(60,9),Vector2(446,24),18,Color("e5ca88"))
	wave_notice_detail = _label(wave_notice,"",Vector2(60,13),Vector2(446,18),13,Color("bbcbbf"))
	wave_notice_frame = _panel(wave_notice,Rect2(12,3,36,36))
	for colors in [["243427","806b44"],["342524","935d52"]]:
		var frame_style := StyleBoxFlat.new()
		frame_style.bg_color = Color(colors[0]);frame_style.border_color = Color(colors[1])
		frame_style.set_border_width_all(1);frame_style.set_corner_radius_all(5)
		wave_notice_styles.append(frame_style)
	wave_notice_icon = _picture(wave_notice_frame,Rect2(6,6,24,24))
	countdown_badge = MissionMarks.countdown_badge(wave_notice)
	wave_notice.visible = false
	faction_label = MissionMarks.outlined(_label(screen, "CHOIX DE FACTION", Vector2(898, 33), Vector2(350, 25), 13, Color("cdb47e")))
	loadout_label = MissionMarks.outlined(_label(screen,"",Vector2(948,64),Vector2(300,26),12,Color("b6c3b7")))
	loadout_label.mouse_filter = Control.MOUSE_FILTER_STOP
	var side := _panel(screen, Rect2(24, 122, 278, 632))
	# Forteresse, or, ennemis restants et boutons (v0.291) : la vague et le temps se lisent dans l'en-tête et sur le bouton, les groupes dans la prévision.
	# Compteurs (v0.295, maquette de Codex acceptée par le porteur le 4 décembre 2026) : pictogramme, libellé 32 px plus loin, valeur alignée sur le bord droit de la jauge.
	for row in range(3):
		var icon: TextureRect = _picture(side,Rect2(22,COUNTER_CENTERS[row]-12,24,24))
		icon.texture = Portraits.icon(COUNTER_ICONS[row])
		counter_icons.append(icon)
		counter_captions.append(_label(side,COUNTER_CAPTIONS[row],Vector2(54,COUNTER_CENTERS[row]-12),Vector2(150,24),14,COUNTER_CAPTION_COLORS[row]))
		counter_captions[row].vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hp_label = _counter_value(side,0,Color("e2d5ad"))
	fortress_bar = ProgressBar.new()
	fortress_bar.position = Vector2(22,52)
	fortress_bar.max_value = Model.INITIAL_HP
	fortress_bar.step = 0.0
	fortress_bar.show_percentage = false
	fortress_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fortress_bar.focus_mode = Control.FOCUS_NONE
	var fortress_background := StyleBoxFlat.new()
	fortress_background.bg_color = Color("253a31")
	fortress_background.set_corner_radius_all(2)
	fortress_fill = StyleBoxFlat.new()
	fortress_fill.set_corner_radius_all(2)
	fortress_bar.add_theme_stylebox_override("background",fortress_background)
	fortress_bar.add_theme_stylebox_override("fill",fortress_fill)
	side.add_child(fortress_bar)
	fortress_bar.size = Vector2(234,4)
	gold_label = _counter_value(side,1,Color("cdb47e"))
	tally_label = _counter_value(side,2,Color("aabbb0"))
	combat_numbers_button = _button(side,"Chiffres du combat",Rect2(22,122,234,24),_toggle_combat_numbers)
	numbers_label = _label(side, "", Vector2(22, 152), Vector2(238, 92), 14, Color("aabbb0"))
	guidance_label = _label(side, "", Vector2(22, 322), Vector2(238, 76), 14, Color("aabbb0")) # première vague d'une partie seulement
	status_label = _label(side, "", Vector2(22, 334), Vector2(238, 52), 16, Color("d0dfd1")) # résultat de la partie
	combat_numbers_button.add_theme_font_size_override("font_size",12)
	combat_numbers_button.size = Vector2(234,24)
	combat_numbers_button.tooltip_text = "Afficher les apparitions, éliminations, arrivées et le temps de combat.\nCette lecture ne suspend pas le combat ni le départ automatique."
	time_label = _label(side, "", Vector2(22, 246), Vector2(238, 24), 14, Color("aabbb0"))
	protection_rows = GateCues.ProtectionRows.new();side.add_child(protection_rows) # sous « Chiffres du combat » ou sous le temps de combat (v0.308)
	meta_progress_label = _label(side,"",Vector2(22,406),Vector2(238,18),12,Color("cdb47e"))
	time_label.mouse_filter = Control.MOUSE_FILTER_STOP
	time_label.tooltip_text = "Temps de jeu passé dans les combats, hors préparations et choix.\nIl avance plus vite que le temps réel, selon la vitesse choisie."
	start_button = _button(side, "Lancer la vague 1", Rect2(22, 428, 234, 44), _start)
	start_button.mouse_exited.connect(func(): start_button.tooltip_quiet = false)
	countdown_bar = ProgressBar.new()
	countdown_bar.position = Vector2(22,475)
	countdown_bar.max_value = INTER_WAVE_SECONDS
	countdown_bar.step = 0.0
	countdown_bar.show_percentage = false
	countdown_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	countdown_bar.focus_mode = Control.FOCUS_NONE
	var countdown_background := StyleBoxFlat.new()
	countdown_background.bg_color = Color("253a31")
	countdown_background.set_corner_radius_all(2)
	countdown_fill = StyleBoxFlat.new()
	countdown_fill.set_corner_radius_all(2)
	countdown_bar.add_theme_stylebox_override("background",countdown_background)
	countdown_bar.add_theme_stylebox_override("fill",countdown_fill)
	side.add_child(countdown_bar)
	countdown_bar.size = Vector2(234,4)
	speed_button = _button(side, "Vitesse ×1,5", Rect2(22, 482, 234, 40), _toggle_speed)
	speed_icon = _picture(speed_button,Rect2(13,8,24,24))
	reset_button = _button(side, "Rejouer", Rect2(22, 532, 234, 40), _reset)
	summary_button = _button(side,"Bilan",Rect2(144,532,112,40),_show_run_summary)
	summary_button.tooltip_text = "Voir le résultat de chaque vague et les améliorations de cette partie."
	bonus_summary_button = _button(side, "Bonus acquis · 0/4", Rect2(22, 582, 234, 32), _show_bonuses)
	bonus_summary_button.add_theme_font_size_override("font_size", 13)
	var info := _panel(screen, Rect2(330, 608, 926, 152))
	title_label = _label(info, "CONSTRUIRE · ALLIANCE", Vector2(24, 12), Vector2(690, 24), 13, Color("cdb47e"))
	title_label.clip_text = true
	inspection_numbers_button = _button(info,"Voir les chiffres",Rect2(732,10,170,26),_toggle_inspection_numbers)
	inspection_numbers_button.add_theme_font_size_override("font_size",13)
	inspection_numbers_button.tooltip_text = "Alterner les fiches et aides simplifiées ou chiffrées.\nPour comparer une recrue, survolez ensuite son bouton."
	details_label = _label(info, "", Vector2(24, 41), Vector2(876, 44), 14, Color("bbcbbf"))
	detail_chips = Portraits.StatChips.new();detail_chips.position = Vector2(24,41);info.add_child(detail_chips)
	_build_veteran_panel(info)
	for type in range(5): # trois types, l'option de boutique et l'unité héroïque (v0.269)
		var button: Button = _button(info, "", Rect2(24 + type * 294, 96, 278, 40), _buy.bind(type))
		button.add_theme_font_size_override("font_size", 14)
		button.mouse_entered.connect(_purchase_hover.bind(type, true))
		button.mouse_exited.connect(_purchase_hover.bind(type, false))
		button.focus_entered.connect(_purchase_focus.bind(type, true))
		button.focus_exited.connect(_purchase_focus.bind(type, false))
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var portrait := Portraits.Portrait.new(Rect2(5,4,40,44),false);button.add_child(portrait);buy_portraits.append(portrait)
		var offer := Portraits.Offer.new();button.add_child(offer);buy_offers.append(offer)
		buy_buttons.append(button)
	sell_button = _button(info, "", Rect2(24, 96, 278, 40), _sell)
	upgrade_button = _button(info, "", Rect2(318, 96, 278, 40), _upgrade)
	upgrade_button.mouse_entered.connect(_upgrade_hover.bind(true))
	upgrade_button.mouse_exited.connect(_upgrade_hover.bind(false))
	upgrade_button.focus_entered.connect(_upgrade_focus.bind(true))
	upgrade_button.focus_exited.connect(_upgrade_focus.bind(false))
	hint_label = MissionMarks.outlined(_label(screen, "", Vector2(347, 574), Vector2(890, 24), 13, Color("91a799")))
	hint_label.mouse_filter = Control.MOUSE_FILTER_STOP # Autoriser les infobulles des synergies.
	version_label = MissionMarks.outlined(_label(screen, "v%s" % ProjectSettings.get_setting("application/config/version"), Vector2(34, 776), Vector2(620, 20), 11, Color("718b7d")))

	_build_wave_forecast(screen)
	_build_boss_status(screen)
	_build_enemy_inspector(screen)
	_build_faction_selector(screen)
	_build_specialisation_selector(screen)
	_build_bonus_selector(screen)
	interest_badge = WaveCues.InterestBadge.new();gold_label.get_parent().add_child(interest_badge) # au-dessus de la ligne de l'or (v0.307)
	max_health_badge = ChoiceMarks.MaxHealthBadge.new();hp_label.get_parent().add_child(max_health_badge) # au-dessus de la ligne de la forteresse (v0.306)
	repair_badge = WaveCues.RepairBadge.new();map_view.add_child(repair_badge) # au-dessus du plateau, sous les panneaux (v0.307)
	gate_mark = GateCues.GateMark.new();map_view.add_child(gate_mark) # près de la porte, au-dessus du plateau, sous les panneaux (v0.308)
	_build_shop_pick(screen)
	_build_run_summary(screen)
	screen.add_child(campaign_menu)
	campaign_menu.mission_requested.connect(_launch_campaign_mission)
	campaign_menu.talents_requested.connect(_open_meta)
	campaign_menu.closed.connect(_campaign_closed)
	campaign_menu.shop_requested.connect(_open_shop)
	screen.add_child(shop_menu)
	shop_menu.closed.connect(_shop_closed)
	screen.add_child(meta_menu)
	meta_menu.closed.connect(_meta_closed)

func _build_boss_status(screen: Control) -> void:
	# Commence après la plus longue ligne d'affixe (34 à 445, v0.273) : le panneau en cachait la fin.
	boss_panel = _panel(screen,Rect2(460,82,460,72))
	for colors in [["192a25","596b55"],["2b201e","a56354"]]:
		var card := StyleBoxFlat.new()
		card.bg_color = Color(colors[0]);card.border_color = Color(colors[1])
		card.set_border_width_all(1);card.set_corner_radius_all(8)
		boss_styles.append(card)
	var boss_frame: Panel = _panel(boss_panel,Rect2(9,9,36,54))
	boss_portrait = _picture(boss_frame,Rect2(3,3,30,48))
	boss_name = _label(boss_panel,"",Vector2(51,6),Vector2(249,24),18,Color("e3c58c"))
	boss_health = _label(boss_panel,"",Vector2(302,8),Vector2(146,22),14,Color("e0e7db"))
	boss_health.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	boss_bar = ProgressBar.new()
	boss_bar.position = Vector2(51,34)
	boss_bar.show_percentage = false
	boss_bar.step = 0.0
	boss_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for key in ["background","fill"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("c58272") if key == "fill" else Color("253a31")
		style.set_corner_radius_all(3)
		boss_bar.add_theme_stylebox_override(key,style)
	boss_panel.add_child(boss_bar)
	boss_bar.size = Vector2(397,8)
	# Perte de la forteresse à droite de la tour (v0.321) : libellé construit à sa place, comme dans la maquette (hauteur prise avant la police).
	boss_threat = _label(boss_panel,"",MissionMarks.BOSS_THREAT_RECT.position,MissionMarks.BOSS_THREAT_RECT.size,13,MissionMarks.BOSS_THREAT_INKS[0])
	boss_marks = MissionMarks.boss_marks(boss_panel,boss_health,boss_threat) # v0.321 : PV et perte replacés à côté de leur pictogramme
	boss_panel.visible = false

const VETERAN_TYPES: Array[int] = [40,45]
const VETERAN_CAP: float = 0.90 # plafond de `pivot_bonus`
func _build_veteran_panel(info: Control) -> void:
	veteran_panel = _panel(info,Rect2(620,96,282,40))
	var style := StyleBoxFlat.new()
	style.bg_color = Color("1e332b");style.border_color = Color("4d6250")
	style.set_border_width_all(1);style.set_corner_radius_all(5)
	veteran_panel.add_theme_stylebox_override("panel",style)
	_label(veteran_panel,"Vagues tenues",Vector2(11,3),Vector2(145,21),13,Color("cedacb"))
	veteran_value = _label(veteran_panel,"",Vector2(153,3),Vector2(117,21),13,Color("f0ce84"))
	veteran_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for index in range(6):
		var tick := ColorRect.new()
		tick.position = Vector2(11+44*index,27);tick.size = Vector2(40,4)
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		veteran_panel.add_child(tick)
		veteran_ticks.append(tick)
	veteran_panel.hide()

func _update_veteran_panel(occupied: bool) -> void:
	veteran_panel.visible = occupied and int(model.defenders[selected].type) in VETERAN_TYPES
	if not veteran_panel.visible: return
	var gain: float = model.pivot_bonus(model.defenders[selected])
	var capped: bool = gain >= VETERAN_CAP-0.001
	veteran_value.text = "+%d %% de dégâts" % roundi(gain*100.0)
	veteran_value.add_theme_color_override("font_color",Color("f7e1a2") if capped else Color("e3c88d"))
	var filled: int = veteran_ticks.size() if capped else roundi(gain/float(Model.ROSTER[model.defenders[selected].type].pivot_bonus))
	for index in range(veteran_ticks.size()):
		veteran_ticks[index].color = Color("45584e") if index >= filled else Color("f2d385") if capped else Color("b89453")

func _update_boss_status() -> void:
	boss_panel.visible = false
	if choosing_faction or pending_slot >= 0 or overview_open or summary_open or not model.active: return
	for enemy in model.enemies:
		if enemy.type != 7 or enemy.hp <= 0.0: continue
		boss_panel.visible = true
		boss_name.text = "BOSS · " + Model.Enemies.for_profile(enemy.type,model.faction).name
		boss_bar.max_value = enemy.max_hp
		boss_bar.value = enemy.hp
		var fatal: bool = enemy.fortress_damage >= model.fortress_hp
		boss_portrait.texture = _forecast_portrait(7)
		boss_panel.add_theme_stylebox_override("panel",boss_styles[int(fatal)])
		# Bandeau du boss (v0.321, maquette d56b1ee3 de Codex acceptée par le porteur le 4 décembre 2026) : cœur et PV entiers, tour et perte de la forteresse,
		# badge « Défaite » seulement si l'arrivée est fatale.
		MissionMarks.show_boss(boss_marks,boss_health,boss_threat,_enemy_health_value(enemy),int(enemy.fortress_damage),fatal)
		return

## Groupes affichés au plus : la campagne en compte cinq au maximum (contrôle de Codex sur les 8 000 prévisions) ; quatre lignes cachaient le cinquième avant la v0.280.
const FORECAST_GROUPS: int = 6
const FORECAST_CHIPS: int = 3
const FORECAST_TOP: int = 42
## Repères d'entrée d'une ligne de prévision (v0.280, dessin de Codex validé) : numéro et effectif aux couleurs de la carte.
var forecast_chips: Array[Array] = []

func _build_forecast_chips(row: Control) -> void:
	var chips: Array = []
	for index in range(FORECAST_CHIPS):
		var chip: Panel = _panel(row,Rect2(50+77*index,39,73,15))
		var style := StyleBoxFlat.new()
		style.set_border_width_all(1);style.set_corner_radius_all(3)
		chip.add_theme_stylebox_override("panel",style)
		var text: Label = _label(chip,"",Vector2(1,-1),Vector2(71,16),10,Color.WHITE)
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		chip.hide()
		chips.append({"panel":chip,"style":style,"text":text})
	forecast_chips.append(chips)

## Remplace la ligne de texte par des repères quand ils tiennent tous ; sinon le texte reste affiché.
func _show_forecast_chips(index: int, entries: Array) -> void:
	for chip in forecast_chips[index]: chip.panel.hide()
	var shown: bool = not entries.is_empty() and entries.size() <= FORECAST_CHIPS
	forecast_routes[index].modulate.a = 0.0 if shown else 1.0
	if not shown: return
	for rank in range(entries.size()):
		var chip: Dictionary = forecast_chips[index][rank]
		var accent: Color = MapView.entry_color(int(entries[rank].number)-1)
		chip.style.bg_color = Color("13241f").lerp(accent,0.10)
		chip.style.border_color = Color("13241f").lerp(accent,0.62)
		chip.text.add_theme_color_override("font_color",accent.lerp(Color.WHITE,0.26))
		chip.text.text = "Entrée %d · %d" % [entries[rank].number,entries[rank].count]
		chip.panel.show()

func _build_wave_forecast(screen: Control) -> void:
	forecast_panel = _panel(screen,Rect2(946,96,310,156))
	forecast_title = _label(forecast_panel,"",Vector2(14,10),Vector2(282,24),16,Color("e0dbbf"))
	for index in range(FORECAST_GROUPS):
		var row := Control.new()
		row.position = Vector2(14,FORECAST_TOP+44*index)
		row.size = Vector2(282,40)
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		forecast_panel.add_child(row)
		forecast_rows.append(row)
		var mark := ColorRect.new()
		mark.position = Vector2(0,4)
		mark.size = Vector2(8,30)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(mark)
		forecast_marks.append(mark)
		var portrait := TextureRect.new()
		portrait.position = Vector2(12,2)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		portrait.focus_mode = Control.FOCUS_NONE
		row.add_child(portrait)
		portrait.size = Vector2(32,36)
		forecast_portraits.append(portrait)
		forecast_names.append(_label(row,"",Vector2(50,0),Vector2(232,20),14,Color("e0dbbf")))
		# PV, menace (v0.295, maquette de Codex acceptée par le porteur le 4 décembre 2026) : cœur à 0, tour à 92 dans la ligne, valeurs 20 px après.
		var icons: Array[TextureRect] = [_picture(row,Rect2(50,23,16,16)),_picture(row,Rect2(50+FORECAST_THREAT_X,23,16,16))]
		icons[0].texture = Portraits.icon("pv_16");icons[1].texture = Portraits.icon("forteresse_16")
		forecast_icons.append(icons)
		forecast_details.append(_label(row,"",Vector2(70,22),Vector2(FORECAST_THREAT_X-24,18),12,Color("d9e3d8")))
		forecast_threats.append(_label(row,"",Vector2(70+FORECAST_THREAT_X,22),Vector2(212-FORECAST_THREAT_X,18),12,Color("bbcbbf")))
		forecast_routes.append(_label(row,"",Vector2(50,39),Vector2(232,16),11,Color("cdb47e")))
		_build_forecast_chips(row)
		# Capacité du groupe et piste d'apparition (v0.311, maquettes 28e99ec5 et fa26ce63) : posées après le reste de la ligne, comme dans les maquettes.
		var ability := ForecastMarks.Ability.new()
		row.add_child(ability)
		forecast_abilities.append(ability)
		var track := ForecastMarks.Track.new()
		row.add_child(track)
		forecast_tracks.append(track)
	forecast_reward_icon = _picture(forecast_panel,Rect2(14,109,16,16))
	forecast_reward_icon.texture = Portraits.icon("or_16")
	forecast_reward = _label(forecast_panel,"",Vector2(34,106),Vector2(262,22),13,Color("e5c779"))
	forecast_note = _label(forecast_panel,"Survolez les groupes pour les détails.",Vector2(14,128),Vector2(282,18),11,Color("aabbb0"))
	forecast_scale = _label(forecast_panel,"",ForecastMarks.SCALE_LABEL.position,ForecastMarks.SCALE_LABEL.size,ForecastMarks.SCALE_FONT,ForecastMarks.SCALE_INK)
	forecast_scale.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	forecast_scale.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	forecast_scale.size = ForecastMarks.SCALE_LABEL.size # redonnée après la police de 10 px, comme dans la maquette (la hauteur suit sinon la police par défaut)
	forecast_panel.visible = false

## Tour de la menace à 92 px du cœur ; plus loin seulement si des PV exceptionnels la toucheraient.
const FORECAST_THREAT_X: float = 92.0
const FATAL_INK := Color("f1ac9c") # perte fatale : seul texte en corail des PV et de la menace (v0.295)
func _place_forecast_threat(index: int) -> void:
	var hp: Label = forecast_details[index]
	var width: float = hp.get_theme_font("font").get_string_size(hp.text,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
	var tower: float = 50.0+maxf(FORECAST_THREAT_X,20.0+width+6.0)
	hp.size.x = tower-hp.position.x-4.0
	forecast_icons[index][1].position.x = tower
	forecast_threats[index].position.x = tower+20.0
	forecast_threats[index].size.x = 282.0-forecast_threats[index].position.x

## Portrait cadré de Codex (v0.295) ; sinon la silhouette entière de l'attaquant.
func _forecast_portrait(profile: int) -> Texture2D:
	var identity: Dictionary = Model.Enemies.for_profile(profile,model.faction)
	if identity.is_empty(): return null
	var id: String = identity.id
	var cropped: Texture2D = Portraits.enemy_portrait(id)
	if cropped != null: return cropped
	if not forecast_textures.has(id):
		var texture := AtlasTexture.new()
		texture.atlas = MapView.EnemyArt.TEXTURES[id]
		texture.region = MapView.EnemyArt.FRAMES[id].source
		texture.filter_clip = true
		forecast_textures[id] = texture
	return forecast_textures[id]

func _update_wave_forecast(pointer := Vector2.INF) -> void:
	forecast_panel.visible = false
	map_view.entry_forecast.clear()
	map_view.highlighted_entries.clear()
	if choosing_faction or pending_slot >= 0 or overview_open or summary_open or model.phase not in ["preparation","finished"]: return
	var number: int = model.wave+1 if model.phase == "finished" else model.wave
	if number < 1 or number > Model.Campaign.WAVES.size(): return
	var key: String = JSON.stringify([number,model.faction,model.enemy_hp_percent,model.wave_set_id,model.extra_groups(),model.recalled_affix,model.routes.map(func(route: Dictionary):return route.id)])
	if forecast_wave != number or forecast_key != key:
		forecast_wave = number
		forecast_key = key
		forecast_data = model.forecast_for_routes(number)
		forecast_times = [] if forecast_data.is_empty() else ForecastMarks.entry_times(model,number,forecast_data.groups)
	if forecast_data.is_empty(): return
	forecast_panel.visible = true
	map_view.entry_forecast.assign(forecast_data.get("entries",[]))
	forecast_title.text = "Prochaine vague · %d ennemis" % forecast_data.total
	# Un seul groupe : les cartouches de la carte disent déjà combien d'ennemis arrivent par chaque entrée (v0.294, décision du porteur, 2 décembre 2026 : « Oui, allège-la »).
	var split_routes: bool = not map_view.entry_forecast.is_empty() and forecast_data.groups.size() > 1
	var row_step := 60 if split_routes else 44
	# Point survolé, le même pour les lignes, les cartouches du plateau et le survol croisé (v0.311) : celui donné, sinon la souris (sans caméra, mêmes coordonnées pour la prévision et le plateau).
	var at: Vector2 = pointer if pointer.is_finite() else forecast_panel.get_global_mouse_position()
	for index in range(forecast_rows.size()):
		forecast_rows[index].position.y = FORECAST_TOP+row_step*index
		forecast_rows[index].size.y = row_step-4
		forecast_routes[index].visible = split_routes
		forecast_rows[index].visible = index < forecast_data.groups.size()
		_show_forecast_chips(index,[])
		forecast_abilities[index].hide()
		forecast_tracks[index].hide()
		if index >= forecast_data.groups.size():
			forecast_portraits[index].texture = null
			continue
		var group: Dictionary = forecast_data.groups[index]
		if not model.routes.is_empty() and forecast_rows[index].get_global_rect().has_point(at):
			for entry in group.get("entries", []):
				map_view.highlighted_entries.append(int(entry.number)-1)
		forecast_portraits[index].texture = _forecast_portrait(group.type)
		forecast_portraits[index].modulate = MapView.EnemyArt.placeholder_tint(Model.Enemies.for_profile(group.type,model.faction).id)
		forecast_marks[index].color = MapView.enemy_color(group.type)
		forecast_names[index].text = "%d × %s%s" % [group.count,group.name," · BOSS" if group.type == 7 else ""]
		var fatal: bool = group.fortress_damage >= model.fortress_hp
		forecast_details[index].text = "%s PV" % RunReport.whole_hp(group.hp) # PV entiers (v0.303) : la menace se replace ensuite sur ce texte
		forecast_threats[index].text = "−%d PV%s" % [group.fortress_damage," · Défaite" if fatal else ""]
		forecast_threats[index].add_theme_color_override("font_color",FATAL_INK if fatal else Color("bbcbbf"))
		_place_forecast_threat(index)
		forecast_abilities[index].place(ForecastMarks.ability(model,group.type),group.type,forecast_rows[index].size.x,forecast_threats[index])
		forecast_rows[index].tooltip_text = "Groupe %d · %d × %s\n%s PV par ennemi\nPremière apparition : %s s après le départ\nDernière apparition : %s s après le départ\n%s\nSi un ennemi atteint la forteresse, elle perd %d PV.\nÉlimination : +%d or par ennemi" % [index+1,group.count,group.name,RunReport.whole_hp(group.hp),_number(group.first_at),_number(group.last_at),"Ennemi unique." if group.count == 1 else "Un ennemi toutes les %s s." % _number(group.interval),group.fortress_damage,group.reward]
		if group.type == Model.Drowned.TYPE: forecast_rows[index].tooltip_text += "\nGueule-de-Vase : régénère %d %% de ses PV maximum par seconde tant qu’il traverse un tronçon inondé." % roundi(Model.Drowned.REGEN_PER_SECOND*100.0)
		if group.type == Model.Revenant.TYPE: forecast_rows[index].tooltip_text += "\nRevenant : attaquant neutre qui se relève une fois avec la moitié de ses PV maximum."
		if Model.Attackers.RULES.has(group.type): forecast_rows[index].tooltip_text += "\n"+Model.Attackers.RULES[group.type]
		if group.type == Model.Eagle.TYPE: forecast_rows[index].tooltip_text += "\nAigle des cimes : attaquant neutre rapide et fragile, en groupes serrés."
		if group.type == Model.Garrison.TYPE: forecast_rows[index].tooltip_text += "\nGarnison : unité d’élite de la citadelle, plus résistante que l’élite ordinaire."
		if group.type == Model.Banks.GUARD_TYPE: forecast_rows[index].tooltip_text += "\nGardienne : encaisse 25 % des dégâts de ses voisins proches. Ne protège ni les boss ni les autres tortues. La protection cesse à sa mort."
		var routes_text: Array[String] = []
		for entry in group.get("entries",[]):
			routes_text.append("Entrée %d · %d"%[entry.number,entry.count])
			forecast_rows[index].tooltip_text += "\nEntrée %d : %d ennemi%s · de %s à %s s après le départ."%[entry.number,entry.count,"" if entry.count==1 else "s",_number(entry.first_at),_number(entry.last_at)]
		forecast_routes[index].text = " / ".join(routes_text)
		if split_routes: _show_forecast_chips(index,group.get("entries",[]))
		forecast_rows[index].tooltip_text += "\nHoraires et intervalles en secondes de jeu ; divisés par 1,5 en ×1,5, par 2 en ×2 et par 10 en ×10 debug."
	# Chronologie (v0.311, maquette fa26ce63) : dès deux groupes, une piste par ligne sur une échelle commune, libellée à la vitesse choisie.
	forecast_scale.visible = forecast_data.groups.size() > 1
	if forecast_scale.visible:
		var end: float = ForecastMarks.scale_end(forecast_data.groups)
		forecast_scale.text = ForecastMarks.scale_text(forecast_data.groups,speed)
		for index in range(forecast_data.groups.size()):
			forecast_tracks[index].place(ForecastMarks.span(forecast_data.groups[index],end),ForecastMarks.track_color(forecast_data.groups[index].type),forecast_rows[index].size.y)
	var footer: int = FORECAST_TOP+4+forecast_data.groups.size()*row_step
	forecast_reward.position.y = footer
	forecast_reward_icon.position.y = footer+3
	forecast_reward.text = "+%d or si tous éliminés" % forecast_data.income
	forecast_note.position.y = footer+22
	forecast_note.visible = model.wave == 1 and model.phase == "preparation" # aide de la première vague (v0.291)
	forecast_panel.size.y = footer+(50 if forecast_note.visible else 30)
	var map_pointer: Vector2 = map_view.to_local(at)
	var labels: Array[Dictionary] = map_view.entry_label_layouts()
	var map_route: int = -1
	for index in range(labels.size()):
		if labels[index].area.has_point(map_pointer):
			map_view.highlighted_entries.assign([index])
			map_route = index
			break
	_focus_forecast_chips(at,map_route)

## Survol croisé (v0.311, maquette 6c76c7ec), dès deux groupes : une puce survolée cible son seul trajet ; puis les puces des entrées ciblées
## se remplissent, dans le groupe survolé, ou dans tous les groupes depuis un cartouche du plateau. Le style de repos revient à la mise à jour suivante.
## Horaires par entrée (v0.322, maquette f58451d1) : une puce survolée montre les apparitions de son entrée sur la piste de sa ligne ; un cartouche
## du plateau (`map_route`), sur toutes les pistes. Le survol simple d'une ligne garde les pistes de repos.
func _focus_forecast_chips(pointer: Vector2, map_route: int = -1) -> void:
	if forecast_data.groups.size() < 2: return
	var hovered := -1
	var chip_route := -1
	for index in range(forecast_data.groups.size()):
		if not forecast_rows[index].get_global_rect().has_point(pointer): continue
		hovered = index
		var entries: Array = forecast_data.groups[index].get("entries",[])
		for rank in range(mini(entries.size(),FORECAST_CHIPS)):
			var chip: Dictionary = forecast_chips[index][rank]
			if chip.panel.visible and chip.panel.get_global_rect().has_point(pointer):
				chip_route = int(entries[rank].number)-1
				map_view.highlighted_entries.assign([chip_route])
				break
		break
	var focused: int = chip_route if chip_route >= 0 else map_route if hovered < 0 else -1
	if focused >= 0 and forecast_times.size() == forecast_data.groups.size():
		var end: float = ForecastMarks.scale_end(forecast_data.groups)
		for index in range(forecast_data.groups.size()):
			if chip_route < 0 or index == hovered: forecast_tracks[index].focus(forecast_times[index].get(focused+1,[]),end,focused)
	for index in range(forecast_data.groups.size()):
		if hovered >= 0 and index != hovered: continue
		var entries: Array = forecast_data.groups[index].get("entries",[])
		for rank in range(mini(entries.size(),FORECAST_CHIPS)):
			var route: int = int(entries[rank].number)-1
			if forecast_chips[index][rank].panel.visible and route in map_view.highlighted_entries: ForecastMarks.fill_chip(forecast_chips[index][rank],route)

func _build_run_summary(screen: Control) -> void:
	summary_panel = ColorRect.new()
	summary_panel.color = Color(0.02,0.04,0.035,0.95)
	summary_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.add_child(summary_panel)
	var panel: Panel = _panel(summary_panel,Rect2(154,70,972,660+SummaryMarks.FOOTER_EXTRA))
	summary_icon = _picture(panel,Rect2(24,20,32,32))
	summary_title = _label(panel,"",Vector2(67,18),Vector2(333,36),26,Color("e0dbbf"))
	summary_subtitle = _label(panel,"",Vector2(24,64),Vector2(924,48),14,Color("bbcbbf"))
	for index in range(4): summary_tabs.append(_button(panel,["Vagues","Défenseurs","Essentiel","Talents"][index],Rect2(420+132*[1,2,0,3][index],22,120,30),_set_summary_tab.bind(index)))
	summary_wave_content = Control.new()
	summary_wave_content.size = Vector2(972,600)
	summary_wave_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(summary_wave_content)
	var positions: Array[int] = [8,88,206,320,444,564,724]
	var widths: Array[int] = [70,110,108,116,112,152,192]
	var headings: Array[String] = ["Vague","Éliminés","Passés","PV perdus","Or gagné","Combat","Résultat"]
	for column in range(headings.size()):
		var heading: Label = _label(summary_wave_content,headings[column],Vector2(24+positions[column],124),Vector2(widths[column],24),13,Color("cdb47e"))
		if column == 3: summary_fortress_heading = heading
	# Colonne des PV de la forteresse (v0.298, maquette d19edcc8) : pictogramme, intitulé décalé, échelle au survol.
	summary_fortress_icon = _picture(summary_wave_content,Rect2(summary_fortress_heading.position+Vector2(0,2),Vector2(16,16)))
	summary_fortress_icon.texture = Portraits.icon(SummaryMarks.FORTRESS_ICON)
	summary_fortress_heading.text = SummaryMarks.FORTRESS_HEADING
	summary_fortress_heading.position.x += SummaryMarks.FORTRESS_SHIFT
	summary_fortress_heading.size.x -= SummaryMarks.FORTRESS_SHIFT
	summary_fortress_heading.mouse_filter = Control.MOUSE_FILTER_STOP
	for index in range(10):
		var row := Button.new()
		row.position = Vector2(24,154+25*index)
		row.size = Vector2(924,25)
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		row.toggle_mode = true
		for state in ["normal","hover","pressed","hover_pressed","disabled","focus"]:
			var style := StyleBoxFlat.new()
			style.bg_color = Color(0.7,0.65,0.4,0.16) if state in ["pressed","hover_pressed"] else Color(0.5,0.7,0.55,0.13) if state == "hover" else Color(0.4,0.6,0.5,0.05)
			if state == "focus": style.bg_color = Color.TRANSPARENT;style.set_border_width_all(1);style.border_color = Color("ddbd78")
			row.add_theme_stylebox_override(state,style)
		row.pressed.connect(_select_summary_wave.bind(index+1))
		row.focus_entered.connect(_select_summary_wave.bind(index+1))
		summary_wave_content.add_child(row)
		summary_rows.append(row)
		var cells: Array[Label] = []
		for column in range(headings.size()):
			cells.append(_label(row,"",Vector2(positions[column],3),Vector2(widths[column],20),13,Color("bbcbbf")))
		summary_cells.append(cells)
		# Résultat : pictogramme dans la réserve de 18 px au début de la cellule ; le libellé reste écrit, transparent (v0.304).
		var result := SummaryMarks.WaveResult.new();result.position = cells[6].position
		cells[6].modulate.a = 0.0
		row.add_child(result);summary_results.append(result)
		var marks := SummaryMarks.FortressMarks.new();marks.position = SummaryMarks.FORTRESS_AREA.position;marks.size = SummaryMarks.FORTRESS_AREA.size
		row.add_child(marks);summary_fortress_marks.append(marks)
		if index == 9: # vague du boss
			summary_boss_mark = _picture(row,Rect2(positions[0]+22,3,19,19));summary_boss_mark.texture = WAVE_ICONS["finale"]
	summary_totals = _label(summary_wave_content,"",Vector2(24,414),Vector2(924,26),14,Color("e0dbbf"))
	summary_army_heading = _label(summary_wave_content,"Défense finale",Vector2(24,448),Vector2(394,22),14,Color("cdb47e"))
	summary_final_button = _button(summary_wave_content,"Voir la défense finale",Rect2(432,444,190,26),_select_summary_wave.bind(0))
	summary_bonus_heading = _label(summary_wave_content,"Bonus choisis",Vector2(650,448),Vector2(298,22),14,Color("cdb47e"))
	for index in range(Model.Maps.MAX_SLOTS):
		var place := Vector2(24+306*(index/3),478+32*(index%3))
		var portrait := Portraits.Portrait.new(Rect2(place,Vector2(30,30)));summary_wave_content.add_child(portrait);summary_army_portraits.append(portrait)
		portrait.mouse_filter = Control.MOUSE_FILTER_STOP
		summary_army.append(_label(summary_wave_content,"",place+Vector2(38,8),Vector2(262,18),12,Color("bbcbbf")))
		summary_army[-1].add_theme_constant_override("line_spacing",-3)
	for index in range(8): # deux colonnes au-delà de quatre bonus (Héroïque : jusqu'à sept depuis la v0.264)
		summary_bonuses.append(_label(summary_wave_content,"",Vector2(650,472+25*(index%4)),Vector2(298,24),13,Color("bbcbbf")))
		summary_bonuses[-1].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary_wave_arrivals = _label(summary_wave_content,"",Vector2(24,574),Vector2(924,20),13,Color("cdb47e"))
	summary_wave_arrivals.size.y = 20
	summary_wave_route_badges = SummaryMarks.RouteBadges.new(true);summary_wave_route_badges.position = summary_wave_arrivals.position
	summary_wave_content.add_child(summary_wave_route_badges);summary_wave_route_badges.hide()
	summary_performance_content = Control.new()
	summary_performance_content.size = Vector2(972,600)
	summary_performance_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(summary_performance_content)
	var performance_headings: Array[String] = ["Défenseur","Vagues","Attaques","PV retirés","Dont boss"]
	var performance_positions: Array[int] = [0,360,455,550,720]
	for column in range(5): _label(summary_performance_content,performance_headings[column],Vector2(24+performance_positions[column],124),Vector2(350 if column == 0 else 145,24),13,Color("cdb47e"))
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(24,154); scroll.size = Vector2(924,380)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	summary_performance_content.add_child(scroll)
	performance_list = VBoxContainer.new()
	performance_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(performance_list)
	_label(summary_performance_content,"PV réellement retirés aux ennemis, sans compter les dégâts excédentaires.\nLe total inclut le boss. Survolez un défenseur pour le détail de ses attaques.",Vector2(24,544),Vector2(924,46),13,Color("bbcbbf"))
	# Numéros des vagues au-dessus des frises de présence (v0.298, maquette d2ce8f95).
	performance_presence_header = SummaryMarks.Timeline.new(true);performance_presence_header.position = SummaryMarks.PRESENCE_HEADER
	summary_performance_content.add_child(performance_presence_header)
	# Légende des trois parts de la barre (v0.298, maquette c4d3ae91), sous les explications.
	for part in range(SummaryMarks.DAMAGE_NAMES.size()):
		var x: float = 24+part*SummaryMarks.LEGEND_STEP
		var swatch := ColorRect.new();swatch.color = SummaryMarks.DAMAGE_TINTS[part];swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		swatch.position = Vector2(x,SummaryMarks.LEGEND_Y+7);swatch.size = Vector2(12,7)
		summary_performance_content.add_child(swatch);performance_legend.append(swatch)
		performance_legend.append(_label(summary_performance_content,SummaryMarks.DAMAGE_NAMES[part],Vector2(x+18,SummaryMarks.LEGEND_Y),Vector2(162,22),13,Color("d4ddd3")))
	summary_essential_content = Control.new()
	summary_essential_content.size = Vector2(972,600)
	summary_essential_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(summary_essential_content)
	for index in range(3):
		var card: Panel = _panel(summary_essential_content,Rect2(24+314*index,130,296,108))
		summary_core_cards.append(card)
		summary_core_titles.append(_label(card,["Forteresse","Ennemis passés","Or gagné au combat"][index],Vector2(SummaryMarks.TILE_TEXT_X,12),Vector2(216,24),16,Color("bbcbbf")))
		summary_key_values.append(_label(card,"",Vector2(SummaryMarks.TILE_TEXT_X,38),Vector2(216,44),30,Color("e6c987")))
		# Pictogramme de la tuile dans son cadre (v0.298, maquette 72d04170).
		var mark := SummaryMarks.TileMark.new(Portraits.icon(SummaryMarks.TILE_ICONS[index]),SummaryMarks.TILE_TINTS[index])
		mark.position = SummaryMarks.TILE_MARK.position;mark.size = SummaryMarks.TILE_MARK.size;card.add_child(mark);summary_tile_marks.append(mark)
	summary_health_track = SummaryMarks.HealthTrack.new();summary_health_track.position = SummaryMarks.HEALTH_TRACK.position
	summary_health_track.size = Vector2(264,SummaryMarks.HEALTH_TRACK.size.y);summary_core_cards[0].add_child(summary_health_track)
	summary_arrivals_by_entry = _label(summary_core_cards[1],"",Vector2(16,84),Vector2(264,19),13,Color("bbcbbf"))
	# Arrivées par entrée (v0.298, maquette c9b280ff) : pastilles à la place de la ligne, libellés complets au survol.
	summary_arrivals_by_entry.mouse_filter = Control.MOUSE_FILTER_STOP
	summary_route_badges = SummaryMarks.RouteBadges.new();summary_route_badges.position = summary_arrivals_by_entry.position
	summary_core_cards[1].add_child(summary_route_badges);summary_route_badges.hide()
	summary_meta_card = _panel(summary_essential_content,Rect2(726,130,222,108))
	summary_po_heading = _label(summary_meta_card,"PO de faction",Vector2(SummaryMarks.TILE_TEXT_X,12),Vector2(142,24),16,Color("bbcbbf"))
	summary_po_heading.mouse_filter = Control.MOUSE_FILTER_STOP
	summary_po_heading.tooltip_text = "Pièces d’or persistantes pour débloquer des unités dans la boutique. Les talents viennent de l’XP de mission ; aucun transfert depuis l’or de combat."
	summary_meta_value = _label(summary_meta_card,"",Vector2(SummaryMarks.TILE_TEXT_X,38),Vector2(142,40),30,Color("e6c987"))
	var po_mark := SummaryMarks.TileMark.new(Portraits.icon(SummaryMarks.PO_ICON),SummaryMarks.PO_TINT)
	po_mark.position = SummaryMarks.TILE_MARK.position;po_mark.size = SummaryMarks.TILE_MARK.size;summary_meta_card.add_child(po_mark);summary_tile_marks.append(po_mark)
	summary_meta_status = _label(summary_meta_card,"",Vector2(16,84),Vector2(190,18),12,Color("bbcbbf"))
	summary_meta_note = _label(summary_essential_content,"",Vector2(24,246),Vector2(924,22),13,Color("cdb47e"))
	summary_xp_tags = Control.new();summary_xp_tags.name = "XpTags";summary_xp_tags.position = summary_meta_note.position;summary_xp_tags.size = summary_meta_note.size
	summary_xp_tags.mouse_filter = Control.MOUSE_FILTER_STOP;summary_essential_content.add_child(summary_xp_tags);summary_xp_tags.hide()
	_label(summary_essential_content,"Les pertes de la forteresse",Vector2(24,270),Vector2(924,30),20,Color("e0dbbf"))
	summary_loss_note = _label(summary_essential_content,"",Vector2(24,314),Vector2(924,100),18,Color("bbcbbf"))
	summary_loss_button = _button(summary_essential_content,"Examiner les pertes",Rect2(24,426,500,32),_inspect_summary_losses)
	# Frise des pertes (v0.298, maquette 2b0f26cb) : total, puis une case par vague qui ouvre son détail dans l'onglet Vagues.
	summary_loss_chart = Control.new();summary_loss_chart.position = SummaryMarks.LOSS_CHART;summary_loss_chart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	summary_essential_content.add_child(summary_loss_chart)
	summary_loss_total = _label(summary_loss_chart,"",Vector2.ZERO,Vector2(348,24),17,Color("f0b09e"))
	for index in range(10):
		var cell: Button = _button(summary_loss_chart,str(index+1),Rect2(Vector2(index*SummaryMarks.LOSS_STEP,SummaryMarks.LOSS_TOP),SummaryMarks.LOSS_BUTTON),_open_summary_loss_wave.bind(index+1))
		cell.alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_theme_constant_override("outline_size",0)
		cell.add_theme_font_size_override("font_size",13)
		var bar := SummaryMarks.WaveBar.new();cell.add_child(bar)
		summary_loss_waves.append(cell);summary_loss_wave_bars.append(bar)
	summary_boss_heading = _label(summary_essential_content,"Boss final",Vector2(24,478),Vector2(924,30),20,Color("e0dbbf"))
	summary_boss_note = _label(summary_essential_content,"",Vector2(24,518),Vector2(924,30),18,Color("bbcbbf"))
	# Sort du boss final (v0.298, maquette 47de8103) : portrait, nom, pastille d'état et PV restants.
	summary_boss_card = Control.new();summary_boss_card.position = SummaryMarks.BOSS_CARD;summary_boss_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	summary_essential_content.add_child(summary_boss_card)
	summary_boss_portrait = _picture(summary_boss_card,Rect2(0,0,50,53))
	summary_boss_name = _label(summary_boss_card,"",Vector2(63,-1),Vector2(520,25),19,Color("e0dbbf"))
	summary_boss_badge = Panel.new();summary_boss_badge.position = Vector2(63,29);summary_boss_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	summary_boss_card.add_child(summary_boss_badge)
	summary_boss_status = _label(summary_boss_badge,"",Vector2(10,0),Vector2(0,22),14,Color("bdc9bc"))
	summary_boss_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	summary_boss_hp_icon = _picture(summary_boss_card,Rect2(0,32,16,16));summary_boss_hp_icon.texture = Portraits.icon("pv_16")
	summary_boss_hp = _label(summary_boss_card,"",Vector2(0,28),Vector2(170,24),14,Color("dfd6bd"))
	_label(summary_essential_content,"Vagues : déroulement complet · Défenseurs : contributions réelles, unités vendues incluses.",Vector2(24,562),Vector2(924,26),14,Color("91a799"))
	summary_loadout_content = Control.new();summary_loadout_content.size = Vector2(972,600)
	summary_loadout_content.mouse_filter = Control.MOUSE_FILTER_IGNORE;panel.add_child(summary_loadout_content)
	for tree in range(3):
		var card: Panel = _panel(summary_loadout_content,Rect2(24+314*tree,130,296,250))
		summary_loadout_names.append(_label(card,"",Vector2(16,12),Vector2(264,30),21,Color("e0dbbf")))
		summary_loadout_points.append(_label(card,"",Vector2(16,46),Vector2(264,24),14,Color("e6c987")))
		var talent_scroll := ScrollContainer.new();talent_scroll.position = Vector2(12,78);talent_scroll.size = Vector2(272,164)
		talent_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		card.add_child(talent_scroll);summary_loadout_scrollers.append(talent_scroll)
		var list := Control.new();list.custom_minimum_size = Vector2(252,148)
		talent_scroll.add_child(list);summary_loadout_lists.append(list)
		for node in range(Model.MetaTalents.Expanded.NODES_PER_TREE):
			var label: Label = _label(list,"",Vector2(4,4+37*node),Vector2(248,34),14,Color("bbcbbf"))
			label.mouse_filter = Control.MOUSE_FILTER_STOP
			if node < 4: summary_loadout_nodes.append(label)
			else: summary_loadout_extra.append(label)
	_label(summary_loadout_content,"Bonus permanents de cette partie",Vector2(24,396),Vector2(924,30),20,Color("e0dbbf"))
	summary_loadout_hp = _label(summary_loadout_content,"",Vector2(24,432),Vector2(924,26),16,Color("e6c987"))
	for unit in range(3): summary_loadout_units.append(_label(summary_loadout_content,"",Vector2(24,470+30*unit),Vector2(924,28),14,Color("bbcbbf")))
	_label(summary_loadout_content,"Lecture seule · Les niveaux, synergies et bonus obtenus pendant la partie s’ajoutent séparément.",Vector2(24,568),Vector2(924,24),13,Color("91a799"))
	report_button = _button(panel,"Exporter le rapport",Rect2(24,622,240,30),_export_run_report)
	# Message d'export sous son bouton, dans le pied commun aux quatre onglets ; chemin ou détail de l'erreur au survol (v0.304).
	report_status = _label(panel,"",Vector2(24,report_button.get_rect().end.y+SummaryMarks.REPORT_NOTE_GAP),Vector2(240,18),12,SummaryMarks.REPORT_FAILED_TINT)
	report_status.size.y = 18
	report_status.mouse_filter = Control.MOUSE_FILTER_STOP
	report_button.tooltip_text = "Enregistrer localement les vagues, bonus proposés et décisions de cette partie."
	summary_talents_button = _button(panel,"Préparer mes talents",Rect2(284,622,240,30),_summary_to_talents)
	summary_campaign_button = _button(panel,"Retour au parcours",Rect2(548,622,212,30),_summary_to_campaign)
	summary_campaign_button.hide()
	summary_talents_button.tooltip_text = "Revenir au choix de faction et préparer les talents de la prochaine partie."
	summary_close = _button(panel,"Fermer · Échap",Rect2(784,622,164,30),_close_run_summary)
	summary_panel.visible = false

func _summary_mission_caption() -> String:
	var number: int = CampaignCatalogue.number_for(mission_definition.get("id",""))
	var level: String = " · "+CampaignCatalogue.DIFFICULTY_NAMES[model.difficulty] if model.difficulty > 0 else "" # difficulté de campagne (v0.257)
	return ("Mission %d · %s" % [number,model.map_definition.title] if number > 0 else model.map_definition.title)+level

func _set_summary_tab(index: int) -> void:
	if not summary_open or index not in [0,1,2,3] or (index == 3 and not _run_finished()): return
	summary_tab = index
	summary_subtitle.text = "%s · %d/%d PV · %d or restants\nCombat : %s s · %s" % [_summary_mission_caption(),model.fortress_hp,model.max_hp,model.gold,("%.1f" % (model.completed_time+model.elapsed)).replace(".",","),"Choisissez une vague pour revoir sa défense et ses bonus." if index == 0 else "Survolez un défenseur pour ses contributions."]
	summary_wave_content.visible = index == 0
	summary_performance_content.visible = index == 1
	summary_essential_content.visible = index == 2
	summary_loadout_content.visible = index == 3
	if index == 2:
		summary_subtitle.text = "%s · %s\n%d or restants · Combat : %s s, hors préparation et choix." % [_summary_mission_caption(),"Dix vagues terminées" if model.phase == "victory" else "Défaite à la vague %d" % model.wave,model.gold,("%.1f" % (model.completed_time+model.elapsed)).replace(".",",")]
	if index == 3:
		summary_subtitle.text = "%s\nTalents fixés au départ · %d point%s actif%s · Rangs et bonus permanents de cette mission." % [_summary_mission_caption(),Model.MetaTalents.spent(model.meta_ranks),"s" if Model.MetaTalents.spent(model.meta_ranks) != 1 else "","s" if Model.MetaTalents.spent(model.meta_ranks) != 1 else ""]
	for tab in range(summary_tabs.size()): summary_tabs[tab].disabled = index == tab
	summary_tabs[3].visible = _run_finished()

func _populate_essential_summary() -> void:
	_update_meta_summary()
	summary_key_values[0].text = "%d / %d PV" % [model.fortress_hp,model.max_hp]
	summary_key_values[1].text = str(model.total_escaped)
	var arrivals := PackedStringArray()
	for index in range(model.routes.size()):
		arrivals.append("Entrée %d : %d" % [index+1, model.arrivals_by_route.get(model.routes[index].id, 0)])
	summary_arrivals_by_entry.text = " · ".join(arrivals)
	summary_arrivals_by_entry.visible = model.routes.size() > 1 # une seule entrée : le total de la tuile suffit (v0.298)
	summary_arrivals_by_entry.tooltip_text = summary_arrivals_by_entry.text
	_show_route_badges(summary_route_badges,summary_arrivals_by_entry,model.arrivals_by_route)
	summary_key_values[2].text = "%d or" % model.total_income
	_fit_summary_tiles()
	var lost: int = 0
	var first: int = -1
	var largest: int = 0
	var waves: Array[String] = []
	for record in model.wave_history:
		var taken: int = RunReport.wave_losses(record)
		lost += taken
		if taken > 0 and first < 0: first = record.wave
		if taken > largest:
			largest = taken; waves.clear()
		if taken == largest and largest > 0: waves.append(str(record.wave))
	if model.wave_history.is_empty(): summary_loss_note.text = "Aucun relevé de vague disponible."
	elif lost == 0: summary_loss_note.text = "Aucun PV perdu dans les vagues relevées."
	else:
		summary_loss_note.text = "%d PV perdus au combat.\nPremière perte : vague %d.\nPlus forte perte : %s (%d PV%s)." % [lost,first,("vagues " if waves.size() > 1 else "vague ")+", ".join(waves),largest," chacune" if waves.size() > 1 else ""]
	summary_loss_button.disabled = largest == 0
	summary_loss_button.text = "Aucun relevé à examiner" if model.wave_history.is_empty() else "Aucune perte à examiner" if largest == 0 else "Examiner les pertes · Vague %s" % waves[0]
	summary_loss_button.tooltip_text = "Aucun relevé de vague disponible." if model.wave_history.is_empty() else "Aucun PV perdu dans les relevés." if largest == 0 else "Voir la défense et les bonus au départ de cette vague. Les autres vagues restent sélectionnables dans le tableau."
	var boss: Dictionary = RunReport.boss_encounter(model)
	summary_boss_note.text = {"not_reached":"Vague 10 non atteinte.","not_spawned":"Pas encore apparu à la fin de la partie.","killed":"Boss éliminé.","escaped":"Le boss a atteint la forteresse.","present":"Encore en chemin à la fin de la partie."}.get(boss.status,"Issue non déterminée par le relevé.")
	_fill_summary_loss_chart()
	_fill_summary_boss(boss)

## Pastilles des entrées (v0.298, maquette c9b280ff) : sur une carte à plusieurs entrées dont le relevé est détaillé, elles
## remplacent la ligne écrite, gardée transparente pour son survol ; sinon la ligne reste telle quelle (vide le plus souvent).
func _show_route_badges(badges: Control, line: Label, source: Dictionary) -> void:
	var shown: bool = model.routes.size() > 1 and not line.text.is_empty() and line.visible
	var counts: Array[int] = []
	if shown:
		for route in model.routes: counts.append(int(source.get(route.id,0)))
	badges.show_values(counts)
	badges.visible = shown
	line.modulate.a = 0.0 if shown else 1.0

## Tuiles de l'onglet Essentiel (v0.298, maquette 72d04170) : textes à partir de x = 64 avec 16 px de marge à droite,
## police réduite si besoin ; jauge des PV restants sous le chiffre de la forteresse.
func _fit_summary_tiles() -> void:
	var key: String = JSON.stringify([summary_core_cards[0].size.x,summary_meta_card.size.x,summary_core_titles.map(func(label: Label) -> String: return label.text),summary_key_values.map(func(label: Label) -> String: return label.text),summary_po_heading.text,summary_meta_value.text,model.fortress_hp,model.max_hp])
	if key == summary_tiles_key: return # l'écran est mis à jour à chaque image : rien à refaire sans changement
	summary_tiles_key = key
	for index in range(3):
		var width: float = summary_core_cards[index].size.x-SummaryMarks.TILE_TEXT_MARGIN
		summary_core_titles[index].size.x = width;summary_key_values[index].size.x = width
		SummaryMarks.fit(summary_core_titles[index],16);SummaryMarks.fit(summary_key_values[index],30)
	for label in [summary_po_heading,summary_meta_value]: label.size.x = summary_meta_card.size.x-SummaryMarks.TILE_TEXT_MARGIN
	SummaryMarks.fit(summary_po_heading,16);SummaryMarks.fit(summary_meta_value,30)
	summary_health_track.size.x = summary_core_cards[0].size.x-32
	summary_health_track.show_ratio(float(model.fortress_hp)/maxi(1,model.max_hp))

## Frise des pertes (v0.298, maquette 2b0f26cb) : total des pertes brutes, une barre par vague sur l'échelle de la plus forte.
## Sans aucun relevé, le message et le bouton d'avant restent affichés.
func _fill_summary_loss_chart() -> void:
	var losses: Dictionary = {}
	var maximum: int = 0
	var total: int = 0
	var first: int = -1
	for record in model.wave_history:
		var loss: int = RunReport.wave_losses(record)
		losses[int(record.wave)] = loss
		if loss > 0 and first < 0: first = int(record.wave)
		maximum = maxi(maximum,loss);total += loss
	var charted: bool = not losses.is_empty()
	summary_loss_chart.visible = charted
	summary_loss_note.visible = not charted;summary_loss_button.visible = not charted
	summary_loss_total.text = "%d PV perdus" % total if total > 0 else "Aucun PV perdu"
	summary_loss_total.add_theme_color_override("font_color",Color("f0b09e") if total > 0 else Color("bedac0"))
	for index in range(10):
		var wave: int = index+1
		var amount: int = losses.get(wave,0)
		var cell: Button = summary_loss_waves[index]
		var base := StyleBoxFlat.new()
		base.bg_color = Color("1b322a") if losses.has(wave) else Color("12241f")
		base.border_color = Color("4a6558")
		base.set_border_width_all(1)
		base.set_corner_radius_all(4)
		base.content_margin_top = 43.0
		cell.add_theme_stylebox_override("normal",base)
		var hover: StyleBoxFlat = base.duplicate()
		hover.border_color = Color("accab6")
		hover.bg_color = Color("254136")
		cell.add_theme_stylebox_override("hover",hover)
		cell.add_theme_stylebox_override("pressed",hover)
		cell.add_theme_stylebox_override("disabled",base)
		cell.disabled = not losses.has(wave)
		cell.tooltip_text = "Vague %d · %d PV perdus" % [wave,amount] if losses.has(wave) else "Vague %d non relevée" % wave
		if wave == first: cell.tooltip_text += " · Première perte"
		if amount > 0 and amount == maximum: cell.tooltip_text += " · Plus forte perte"
		summary_loss_wave_bars[index].show_wave(amount,maximum,losses.has(wave),wave == first)

## Case de la frise : ouvre la vague dans l'onglet Vagues, focus sur sa ligne.
func _open_summary_loss_wave(wave: int) -> void:
	if not summary_open: return
	_set_summary_tab(0);_select_summary_wave(wave)
	if summary_selected_wave == wave: summary_rows[wave-1].grab_focus()

## Sort du boss final (v0.298, maquette 47de8103), d'après le relevé du boss et jamais d'après le résultat de la mission.
func _fill_summary_boss(result: Dictionary) -> void:
	summary_boss_heading.hide();summary_boss_note.hide()
	var status: String = str(result.status) if SummaryMarks.BOSS_LABELS.has(str(result.status)) else "unknown"
	var pending: bool = status in SummaryMarks.BOSS_PENDING
	summary_boss_portrait.texture = Portraits.enemy(7,model.faction)
	summary_boss_portrait.modulate.a = 0.48 if pending else 1.0
	summary_boss_name.text = str(result.get("name",""))
	var accent: Color = Color("bdc9bc") if pending else Color("bde1a4") if status == "killed" else Color("f1ac99") if status == "escaped" else Color("e6cd91")
	var text: String = SummaryMarks.BOSS_LABELS[status]
	var font: Font = summary_boss_status.get_theme_font("font")
	summary_boss_badge.size = Vector2(ceilf(font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x)+20,22)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("1f3630")
	style.border_color = Color(accent,0.65)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	summary_boss_badge.add_theme_stylebox_override("panel",style)
	summary_boss_status.text = text
	summary_boss_status.size = summary_boss_badge.size-Vector2(16,0)
	summary_boss_status.add_theme_color_override("font_color",accent)
	var hp_shown: bool = status in ["escaped","present"]
	summary_boss_hp_icon.visible = hp_shown;summary_boss_hp.visible = hp_shown
	if not hp_shown: return
	var x: float = 63+summary_boss_badge.size.x+16.0
	summary_boss_hp_icon.position.x = x;summary_boss_hp.position.x = x+21
	var hp: float = float(result.remaining_hp)
	summary_boss_hp.text = "%s / %s PV" % [RunReport.whole_hp(hp),RunReport.whole_hp(float(result.max_hp))]

func _capture_summary_wave(context: String) -> void:
	var before: String = JSON.stringify([RunReport.build(model),str(model.rng.state),meta_profile.data if meta_profile != null else null])
	if context == "losses": _inspect_summary_losses()
	else:
		_set_summary_tab(0);_select_summary_wave(4 if context == "final" else int(context))
		if context == "final": summary_final_button.pressed.emit()
	var army: Array[String] = []
	var bonuses: Array[String] = []
	for index in range(summary_army.size()):
		if not summary_army[index].text.is_empty(): army.append(summary_army_portraits[index].tooltip_text if summary_army_portraits[index].visible else summary_army[index].text)
	for label in summary_bonuses:
		if not label.text.is_empty(): bonuses.append(label.text)
	print("WAVE_CONTEXT_SNAPSHOT=",JSON.stringify({"context":context,"faction":model.faction,"selected":summary_selected_wave,"tab":summary_tab,"army":army,"bonuses":bonuses,"heading":summary_army_heading.text,"bonus_heading":summary_bonus_heading.text,"final_disabled":summary_final_button.disabled,"loss_disabled":summary_loss_button.disabled,"marked":summary_rows.filter(func(row):return row.button_pressed).size(),"enabled":summary_rows.filter(func(row):return not row.disabled).size(),"record_count":model.wave_history.size(),"readonly":before == JSON.stringify([RunReport.build(model),str(model.rng.state),meta_profile.data if meta_profile != null else null]),"isolated":meta_profile == null or meta_profile.path.is_empty()}))
	print("WAVE_ARRIVALS_SNAPSHOT=",JSON.stringify(summary_wave_arrivals.text))

func _inspect_summary_losses() -> void:
	if not summary_open: return
	var target: int = 0;var largest: int = 0
	for record in model.wave_history:
		if RunReport.wave_losses(record) > largest: largest = RunReport.wave_losses(record);target = record.wave
	if target == 0: return
	_set_summary_tab(0);_select_summary_wave(target);summary_rows[target-1].grab_focus()

func _select_summary_wave(number: int) -> void:
	if not summary_open or summary_tab != 0: return
	var record: Dictionary = {}
	for entry in model.wave_history:
		if entry.wave == number: record = entry;break
	if record.is_empty() and number != 0: return
	summary_selected_wave = number
	for index in range(10): summary_rows[index].set_pressed_no_signal(index+1 == number)
	summary_final_button.disabled = number == 0
	summary_army_heading.text = "Défense finale" if number == 0 else "Défense au départ · Vague %d" % number
	summary_bonus_heading.text = "Bonus choisis" if number == 0 else "Bonus actifs · Vague %d" % number
	var arrivals := PackedStringArray()
	if record.has("arrivals_by_route"):
		for index in range(model.routes.size()):
			arrivals.append("Entrée %d · %d" % [index+1, record.arrivals_by_route.get(model.routes[index].id, 0)])
	summary_wave_arrivals.text = "" if arrivals.is_empty() else "Ennemis ayant atteint la forteresse — " + "   /   ".join(arrivals)
	_show_route_badges(summary_wave_route_badges,summary_wave_arrivals,record.get("arrivals_by_route",{}))
	var army: Array = record.get("army",[])
	var bonuses: Array = record.get("bonuses",[])
	if number == 0:
		bonuses = model.bonuses
		for slot in range(model.defenders.size()):
			if model.defenders[slot].is_empty(): continue
			var unit: Dictionary = model.defenders[slot].duplicate(true);unit.slot = slot;army.append(unit)
	_fill_summary_army(army)
	_fill_summary_bonuses(bonuses)

func _populate_performance() -> void:
	performance_rows = RunReport.performance(model)
	for child in performance_list.get_children():
		performance_list.remove_child(child); child.queue_free()
	if performance_rows.is_empty():
		_label(performance_list,"Aucun défenseur n’a participé à une vague.",Vector2.ZERO,Vector2(900,44),14,Color("bbcbbf"))
	performance_portraits.clear();performance_bars.clear()
	var highest: float = 1.0
	for data in performance_rows: highest = maxf(highest,data.direct_hp+data.secondary_hp+data.curse_hp)
	# Vagues relevées (v0.298) : une case par vague dans la colonne Vagues ; numéros et légende seulement s'il y a des lignes.
	var recorded: Array[int] = []
	for record in model.wave_history: recorded.append(int(record.wave))
	performance_presence_header.visible = not performance_rows.is_empty()
	for item in performance_legend: item.visible = not performance_rows.is_empty()
	for data in performance_rows:
		var row := ColorRect.new()
		row.custom_minimum_size = Vector2(900,56)
		row.color = Color(0.4,0.6,0.5,0.07)
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		performance_list.add_child(row)
		var total: float = data.direct_hp+data.secondary_hp+data.curse_hp
		var values: Array[String] = ["%s\n%s" % [data.name,"Présent à la fin" if data.present_at_end else "Vendu"],str(data.waves.size()),str(data.attacks),RunReport.whole_amount(total),RunReport.whole_amount(data.boss_hp)]
		for column in range(5):
			var cell: Label = _label(row,values[column],Vector2([56,360,455,550,720][column],8),Vector2(294 if column == 0 else 145,42),13,Color("bbcbbf"))
			cell.visible = column != 1 # le nombre de vagues laisse place à la frise de présence (v0.298)
		var portrait := Portraits.Portrait.new(Rect2(6,5,42,46));row.add_child(portrait);performance_portraits.append(portrait)
		Portraits.show_unit(portrait,int(data.type),int(data.level),int(data.branch))
		portrait.faded = not data.present_at_end
		var presence := SummaryMarks.Timeline.new();presence.position = SummaryMarks.PRESENCE_ROW
		presence.recorded.assign(recorded);presence.present.assign(data.waves);presence.sold = not data.present_at_end;row.add_child(presence)
		var bar := SummaryMarks.Composition.new();bar.position = SummaryMarks.DAMAGE_AREA.position;bar.size = SummaryMarks.DAMAGE_AREA.size
		row.add_child(bar);performance_bars.append(bar)
		bar.show_parts(SummaryMarks.damage_widths(data,highest),total/highest)
		var detail: Array[String] = [data.name,"Vagues jouées : " + str(data.waves),"Attaques principales : %d · %s PV retirés" % [data.attacks,RunReport.whole_amount(data.direct_hp)]]
		if Model.family(data.type) in [2,3,4]: detail.append("%s : %d impacts · %s PV retirés" % ["Rebonds" if Model.family(data.type) == 3 else "Explosions",data.secondary_hits,RunReport.whole_amount(data.secondary_hp)])
		if Model.family(data.type) == 5: detail.append("Malédiction : %d déclenchements · %s PV retirés" % [data.curse_ticks,RunReport.whole_amount(data.curse_hp)])
		detail.append("Niveau %d" % data.level)
		if data.level == 4: detail.append(Model.stats_for(data.type,4,data.branch).branch_name)
		detail.append("Tirs simultanés : les PV retirés sont répartis proportionnellement aux dégâts.\nCes mesures ne suffisent pas à juger les synergies ou l’utilité d’une unité.")
		row.tooltip_text = "\n".join(detail)

func _export_run_report() -> void:
	if not summary_open or model.phase not in ["victory","defeat"]: return
	if not report_folder.is_empty():
		var error: int = report_opener.call(report_folder)
		if error != OK: _show_report_status(SummaryMarks.REPORT_OPEN_FAILED,report_folder,SummaryMarks.REPORT_FAILED_TINT)
		return
	var result: Dictionary = RunReport.export_local(model,report_base)
	if result.ok:
		report_folder = result.folder
		_show_report_status(SummaryMarks.REPORT_SAVED,report_folder,SummaryMarks.REPORT_SAVED_TINT)
		report_button.text = "Ouvrir le dossier du rapport"
		report_button.tooltip_text = "Ouvrir le dossier local contenant rapport.md et rapport.json."
	else:
		_show_report_status(SummaryMarks.REPORT_FAILED,result.error,SummaryMarks.REPORT_FAILED_TINT)

## Message court sous le bouton d'export : vert si le rapport est enregistré, corail sinon ; chemin ou détail au survol.
func _show_report_status(text: String, detail: String, tint: Color) -> void:
	report_status.text = text
	report_status.tooltip_text = detail
	report_status.add_theme_color_override("font_color",tint)

func _show_run_summary() -> void:
	if model.phase not in ["victory","defeat"] or overview_open or pending_slot >= 0: return
	_sync_meta_rewards(true)
	summary_open = true
	_populate_run_summary()
	_populate_performance()
	_populate_essential_summary()
	_populate_loadout_summary()
	if summary_tab == 3 and not _run_finished(): summary_tab = 2
	_set_summary_tab(summary_tab)
	_update_interface()
	summary_close.grab_focus()

## Pictogrammes devant la ligne de l'affixe (v0.292) : celui du biome, puis celui du rappel héroïque (estompé s'il est scellé).
func _refresh_affix_icons() -> void:
	var ids: Array[String] = []
	for affix in [model.combat_affix,model.recalled_affix]:
		var id: String = str(affix.get("id",""))
		if Portraits.affix(id) != null: ids.append(id)
	for index in range(affix_icons.size()):
		affix_icons[index].visible = affix_label.visible and index < ids.size()
		affix_icons[index].texture = Portraits.affix(ids[index]) if affix_icons[index].visible else null
		affix_icons[index].modulate.a = 0.4 if affix_icons[index].visible and ids[index] == str(model.recalled_affix.get("id","")) and model.active_recalled_affix().is_empty() else 1.0
	affix_label.position.x = 34.0+24.0*(ids.size() if affix_label.visible else 0)

## Affixe du biome et rappel héroïque en deux cadres (v0.312, maquette f55e3c03 de Codex) : dès qu'un rappel est prévu, ils remplacent la ligne
## et ses pictogrammes (la ligne garde son texte et son infobulle pour les relevés). Reconstruits quand un affixe ou le Sceau des anciens change.
func _refresh_affix_cards() -> void:
	var key: String = MissionMarks.affix_key(model) if affix_label.visible else ""
	if key != affix_cards_key:
		if affix_cards != null:
			affix_cards.get_parent().remove_child(affix_cards)
			affix_cards.queue_free()
			affix_cards = null
		affix_cards_key = key
		if not key.is_empty():
			affix_cards = MissionMarks.affix_cards(affix_label.get_parent(),model,boss_panel.position.x-MissionMarks.AFFIX_CLEARANCE)
			affix_label.get_parent().move_child(affix_cards,affix_label.get_index()+1) # même plan que la ligne remplacée
	if affix_cards != null: affix_label.hide()

## Totaux de la mission sous le plateau (v0.312, maquette af76d045 de Codex) : après une victoire ou une défaite, bilan fermé, ils remplacent
## le texte de la ligne d'aide, qui garde son infobulle des synergies. Reconstruits quand un total change.
func _refresh_mission_totals() -> void:
	var shown: bool = model.phase in ["victory","defeat"] and not summary_open
	var key: String = JSON.stringify(MissionMarks.totals(model)) if shown else ""
	if key != mission_totals_key:
		if mission_totals != null:
			hint_label.remove_child(mission_totals)
			mission_totals.queue_free()
			mission_totals = null
		mission_totals_key = key
		if shown: mission_totals = MissionMarks.mission_totals(hint_label,MissionMarks.totals(model))
	if shown: hint_label.text = ""

## Partenaires de synergie sous le plateau (v0.321, maquette 23b43e68 de Codex acceptée par le porteur le 4 décembre 2026) : pour le défenseur sélectionné,
## hors fenêtres, aperçu d'amélioration et fin de mission, un portrait par partenaire réellement lié remplace le texte de la ligne d'aide ; le partenaire
## encore à recruter reste écrit à la suite, et l'infobulle des synergies reste sur la ligne. Reconstruits quand un partenaire ou le texte change.
func _refresh_synergy_row() -> void:
	var partners: Dictionary = {}
	if selected >= 0 and not model.defenders[selected].is_empty() and pending_slot < 0 and not overview_open and map_view.upgrade_preview.is_empty() and model.phase not in ["victory","defeat"]:
		partners = MissionMarks.synergy_partners(model,selected)
	var detail: String = hint_label.text if not partners.is_empty() and not MapView.missing_proximity(model,selected).is_empty() else ""
	var parts: Array = []
	for partner in partners: parts.append([partner,model.defenders[partner].type,partners[partner]])
	var key: String = "" if partners.is_empty() else str([parts,detail])
	if key != synergy_row_key:
		if synergy_row != null:
			hint_label.remove_child(synergy_row)
			synergy_row.queue_free()
			synergy_row = null
		synergy_row_key = key
		if not key.is_empty(): synergy_row = MissionMarks.synergy_row(hint_label,model,partners,detail)
	if synergy_row != null: hint_label.text = ""

## Décompte suspendu entre deux vagues (v0.321, maquette 18f6bda1 de Codex acceptée par le porteur le 4 décembre 2026) : dans la fenêtre de spécialisation
## ou dans les bonus (liste et détail), tant que le délai avant la vague suivante est en pause. Le choix obligatoire d'un bonus n'est pas concerné.
func _update_pause_badges() -> void:
	var paused: bool = model.phase == "finished" and countdown_remaining > 0.0 and _countdown_paused()
	var hosts: Array[bool] = [pending_slot >= 0,pending_slot < 0 and overview_open]
	for index in range(pause_badges.size()):
		var badge: Panel = pause_badges[index]
		if badge == null: continue # fenêtre pas encore construite
		if not (paused and hosts[index]):
			badge.hide()
			continue
		if index == 1: badge.position = MissionMarks.pause_position(bonus_close)
		MissionMarks.show_pause(badge,model.wave+1,ceili(countdown_remaining))

func _refresh_loadout_label() -> void:
	var key: String = JSON.stringify([model.faction,model.meta_ranks])
	if key != loadout_key:
		loadout_key = key
		_fill_loadout_label()
	loadout_label.visible = not choosing_faction and not loadout_label.text.is_empty() # rien à dire sans talent (v0.291)

func _fill_loadout_label() -> void:
	var data: Dictionary = Model.MetaTalents.loadout_summary(model.faction,model.meta_ranks)
	if data.is_empty(): loadout_label.text = "Talents : configuration indisponible";loadout_label.tooltip_text = "";return
	loadout_label.text = "" if data.points == 0 else "Talents actifs · %d point%s (survol)" % [data.points,"s" if data.points > 1 else ""]
	var lines: Array[String] = ["Talents fixés au départ · Lecture seule"]
	for tree in data.trees: lines.append("%s : %d point%s" % [tree.name,tree.points,"s" if tree.points > 1 else ""])
	lines.append("PV supplémentaires au départ : +%d" % data.hp)
	for unit in data.units: lines.append("%s : %s" % [Model.Shop.family_label(unit.type),Model.MetaTalents.bonus_line(unit)])
	lines.append("Les bonus de cette tentative sont indiqués séparément dans Bonus acquis.")
	loadout_label.tooltip_text = "\n".join(lines)

func _populate_loadout_summary() -> void:
	var data: Dictionary = Model.MetaTalents.loadout_summary(model.faction,model.meta_ranks)
	if data.is_empty(): return
	for tree in range(3):
		var info: Dictionary = data.trees[tree]
		summary_loadout_names[tree].text = info.name
		summary_loadout_points[tree].text = "%d point%s actif%s" % [info.points,"s" if info.points > 1 else "","s" if info.points > 1 else ""]
		summary_loadout_lists[tree].custom_minimum_size.y = maxf(148,8+37*info.nodes.size())
		for index in range(Model.MetaTalents.Expanded.NODES_PER_TREE):
			var row: Label = summary_loadout_nodes[tree*4+index] if index < 4 else summary_loadout_extra[tree*(Model.MetaTalents.Expanded.NODES_PER_TREE-4)+index-4]
			row.visible = index < info.nodes.size() or (index == 0 and info.nodes.is_empty())
			row.tooltip_text = ""
			if index < info.nodes.size():
				var node: Dictionary = info.nodes[index]
				row.text = "%s · %d/%d" % [node.name,node.rank,node.maximum]
				row.tooltip_text = node.description
			elif index == 0: row.text = "Aucun point dans cet arbre."
			else: row.text = ""
	summary_loadout_hp.text = "Forteresse au départ : %d PV (+%d par les talents)" % [Model.INITIAL_HP+data.hp,data.hp]
	for index in range(3):
		var unit: Dictionary = data.units[index]
		summary_loadout_units[index].text = "%s · %s" % [Model.Shop.family_label(unit.type),Model.MetaTalents.bonus_line(unit)]

func _close_run_summary() -> void:
	summary_open = false
	_update_interface()
	if summary_button.visible: summary_button.grab_focus()

func _army_description(army: Array) -> Array[String]:
	var lines: Array[String] = []
	for unit in army:
		var text: String = "%s · Niveau %d" % [Model.ROSTER[unit.type].name,unit.level]
		if unit.level == 4: text += " · " + Model.stats_for(unit.type,4,unit.branch).branch_name
		lines.append(text)
	return lines

func _populate_run_summary() -> void:
	summary_selected_wave = 0
	summary_final_button.disabled = true
	summary_army_heading.text = "Défense finale";summary_bonus_heading.text = "Bonus choisis"
	summary_wave_arrivals.text = ""
	_show_route_badges(summary_wave_route_badges,summary_wave_arrivals,{})
	summary_icon.texture = SUMMARY_ICONS["defeat" if model.phase == "defeat" else "victory" if _run_finished() else "continue"]
	summary_title.text = ("Carte terminée" if model.phase == "victory" and not _run_finished() else "Victoire" if model.phase == "victory" else "Défaite") + " · " + ("Alliance" if model.faction == 0 else "Horde")
	summary_subtitle.text = "Forteresse : %d/%d PV · %d or restants · Survolez une ligne pour les unités et bonus de la vague.\nCombat cumulé : %s s, hors préparation et choix ; la vitesse réduit le temps réel." % [model.fortress_hp,model.max_hp,model.gold,("%.1f" % (model.completed_time+model.elapsed)).replace(".",",")]
	var lost: int = 0
	# Échelle commune des pertes et des soins (v0.298) : le plus grand mouvement d'une vague donne un trait complet.
	var scale_top: int = 1
	for item in model.wave_history:
		var movement: Vector2i = SummaryMarks.fortress_movement(item,RunReport.wave_losses(item))
		scale_top = maxi(scale_top,maxi(movement.x,movement.y))
	summary_fortress_heading.tooltip_text = "− PV perdus au combat · + PV rendus pendant la vague.\nMême échelle pour toutes les vagues · trait complet : %d PV." % scale_top
	for index in range(10):
		var record: Dictionary = {}
		for item in model.wave_history:
			if item.wave == index+1: record = item; break
		var values: Array[String] = [str(index+1),"—","—","—","—","—","Non relevée" if index+1 <= model.wave else "Non jouée"]
		summary_rows[index].tooltip_text = "Cette vague n’a pas de relevé." if index+1 <= model.wave else "La partie s’est terminée avant cette vague."
		var normal_style: StyleBoxFlat = summary_rows[index].get_theme_stylebox("normal")
		normal_style.bg_color = Color(0.4,0.6,0.5,0.07 if index%2 == 0 else 0.02)
		if not record.is_empty():
			lost += RunReport.wave_losses(record)
			var movement: Vector2i = SummaryMarks.fortress_movement(record,RunReport.wave_losses(record))
			summary_fortress_marks[index].show_wave(movement.x,movement.y,scale_top)
			values = [str(record.wave),str(record.killed),str(record.escaped),str(RunReport.wave_losses(record)),str(record.income),("%.1f s" % record.seconds).replace(".",","),"Défaite" if record.result == "defeat" else "Terminée"]
			if record.result == "defeat": normal_style.bg_color = Color(0.8,0.3,0.2,0.15)
			var names: Array[String] = []
			for code in record.bonuses: names.append(Model.Campaign.BONUSES[code].name)
			var army: Array[String] = _army_description(record.army)
			summary_rows[index].tooltip_text = "Vague %d : %d ennemis prévus, %d apparus, %d encore en chemin à la fin.\nForteresse : %d → %d PV\nDéfense au départ :\n%s\nBonus actifs : %s" % [record.wave,record.planned,record.spawned,record.remaining,record.hp_before,record.hp_after,"\n".join(army) if not army.is_empty() else "Aucun défenseur"," · ".join(names) if not names.is_empty() else "Aucun"]
			var healed: int = int(record.hp_after)-int(record.hp_before)+RunReport.wave_losses(record)
			if healed > 0: summary_rows[index].tooltip_text += "\nPV rendus à la forteresse : +%d" % healed
			if record.wave == 10: summary_rows[index].tooltip_text += "\n\n" + RunReport.boss_description(RunReport.boss_encounter(model))
		for column in range(values.size()): summary_cells[index][column].text = values[column]
		summary_results[index].show_result(values[6])
		# Une vague relevée montre ses traits ; sans relevé, le tiret reste écrit (v0.298).
		summary_fortress_marks[index].visible = not record.is_empty()
		summary_cells[index][3].visible = record.is_empty()
		summary_rows[index].disabled = record.is_empty()
		summary_rows[index].set_pressed_no_signal(false)
	summary_totals.text = "Total : %d éliminés · %d passés · %d PV perdus au combat · %d or gagnés au combat" % [model.total_killed,model.total_escaped,lost,model.total_income]
	var army: Array[Dictionary] = []
	for slot in range(model.defenders.size()):
		if not model.defenders[slot].is_empty():
			var unit: Dictionary = model.defenders[slot].duplicate(true)
			unit.slot = slot
			army.append(unit)
	_fill_summary_army(army)
	_fill_summary_bonuses(model.bonuses)

## Défense du bilan (v0.292) : portrait et pastille de niveau, nom et spécialisation ; description complète au survol.
func _fill_summary_army(army: Array) -> void:
	var lines: Array[String] = _army_description(army)
	for index in range(summary_army.size()):
		var portrait = summary_army_portraits[index]
		portrait.visible = index < army.size()
		var column: int = 205 if army.size() > 6 else 306 # trois colonnes plus étroites pour une septième et une huitième unité
		portrait.position = Vector2(24+column*(index/3),478+32*(index%3))
		summary_army[index].size.x = column-44
		summary_army[index].position = portrait.position+Vector2(38 if portrait.visible else 0,8)
		summary_army[index].text = "Aucun défenseur" if index == 0 and army.is_empty() else ""
		portrait.tooltip_text = ""
		if not portrait.visible: continue
		var unit: Dictionary = army[index]
		Portraits.show_unit(portrait,int(unit.type),int(unit.level),int(unit.branch))
		portrait.tooltip_text = lines[index]
		summary_army[index].text = Model.ROSTER[unit.type].name
		if unit.level < 4: continue
		summary_army[index].text += "\n"+Model.stats_for(unit.type,4,unit.branch).branch_name
		summary_army[index].position.y = portrait.position.y

## Bonus du bilan : une colonne jusqu'à quatre bonus ; au-delà (Héroïque), deux colonnes de quatre, noms abrégés si besoin.
func _fill_summary_bonuses(codes: Array) -> void:
	var two_columns: bool = codes.size() > 4
	for index in range(summary_bonuses.size()):
		var label: Label = summary_bonuses[index]
		label.position = Vector2(650+(index/4)*152 if two_columns else 650,472+25*(index%4))
		label.size = Vector2(146 if two_columns else 298,24)
		label.autowrap_mode = TextServer.AUTOWRAP_OFF if two_columns else TextServer.AUTOWRAP_WORD_SMART
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS if two_columns else TextServer.OVERRUN_NO_TRIMMING
		label.add_theme_font_size_override("font_size",12 if two_columns else 13)
		label.text = Model.Campaign.BONUSES[codes[index]].name if index < codes.size() else "Aucun bonus" if index == 0 else ""

func _build_enemy_inspector(screen: Control) -> void:
	enemy_prompt = MissionMarks.outlined(_label(screen,"Survolez un ennemi pour l’inspecter.",Vector2(946,96),Vector2(310,22),12,Color("aabbb0")))
	enemy_prompt.visible = false
	enemy_inspector = _panel(screen,Rect2(946,96,310,190))
	enemy_name = _label(enemy_inspector,"",Vector2(14,10),Vector2(282,24),17,Color("e0dbbf"))
	# PV, menace et butin (v0.295, maquette de Codex acceptée par le porteur le 4 décembre 2026) : pictogrammes en début de ligne, texte décalé de 22 px.
	for place in [Vector2(14,41),Vector2(14,86),Vector2(14,135)]:
		var icon: TextureRect = _picture(enemy_inspector,Rect2(place,Vector2(16,16)))
		icon.texture = Portraits.icon(["pv_16","forteresse_16","or_16"][enemy_icons.size()])
		enemy_icons.append(icon)
	enemy_health = _label(enemy_inspector,"",Vector2(36,38),Vector2(260,22),15,Color("e0e7db"))
	enemy_health_bar = ProgressBar.new()
	enemy_health_bar.position = Vector2(14,66)
	enemy_health_bar.show_percentage = false
	enemy_health_bar.step = 0.0
	enemy_health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for key in ["background","fill"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("a8c779") if key == "fill" else Color("253a31")
		style.set_corner_radius_all(3)
		enemy_health_bar.add_theme_stylebox_override(key,style)
	enemy_inspector.add_child(enemy_health_bar)
	enemy_health_bar.size = Vector2(282,8) # Redimensionner après application des styles, sans la hauteur du thème par défaut.
	enemy_threat = _label(enemy_inspector,"",Vector2(36,83),Vector2(198,22),14,Color("e0dbbf"))
	enemy_defeat = _label(enemy_inspector,"Défaite si cet ennemi passe",Vector2(36,105),Vector2(198,18),12,FATAL_INK)
	enemy_reward = _label(enemy_inspector,"",Vector2(36,132),Vector2(198,22),14,Color("e5c779"))
	var portrait_frame: Panel = _panel(enemy_inspector,Rect2(241,84,55,70))
	var portrait_style := StyleBoxFlat.new()
	portrait_style.bg_color = Color("102721");portrait_style.border_color = Color("425d4f")
	portrait_style.set_border_width_all(1);portrait_style.set_corner_radius_all(6)
	portrait_frame.add_theme_stylebox_override("panel",portrait_style)
	enemy_portrait = _picture(portrait_frame,Rect2(4,4,47,62))
	enemy_status = _label(enemy_inspector,"",Vector2(14,160),Vector2(282,18),12,Color("aabbb0"))
	enemy_entry = _label(enemy_inspector,"",Vector2(14,160),Vector2(282,18),12,Color("cdb47e"))
	enemy_entry.visible = false
	inspection_sheet = InspectionMarks.Sheet.new();enemy_inspector.add_child(inspection_sheet) # sur la ligne de statut (v0.309)
	enemy_inspector.visible = false

func _update_enemy_inspector() -> void:
	if enemy_inspector == null: return
	enemy_inspector.visible = false
	enemy_prompt.visible = false
	map_view.inspected_enemy_id = -1
	if choosing_faction or pending_slot >= 0 or overview_open or not model.active: return
	enemy_prompt.visible = model.wave == 1 # aide de la première vague (v0.291)
	var id: int = map_view.enemy_at(inspection_pointer)
	if id < 0: return
	for enemy in model.enemies:
		if enemy.id != id: continue
		map_view.inspected_enemy_id = id
		enemy_inspector.visible = true
		enemy_prompt.visible = false
		enemy_name.text = Model.Enemies.for_profile(enemy.type,model.faction).name + (" · BOSS" if enemy.type == 7 else " · CHAMPION" if enemy.get("champion",false) else "")
		enemy_portrait.texture = _forecast_portrait(enemy.type)
		enemy_portrait.modulate = MapView.EnemyArt.placeholder_tint(Model.Enemies.for_profile(enemy.type,model.faction).id)
		enemy_health.text = _enemy_health_value(enemy)+" PV"
		enemy_health_bar.max_value = enemy.max_hp
		enemy_health_bar.value = enemy.hp
		var fatal: bool = enemy.fortress_damage >= model.fortress_hp
		enemy_threat.text = "−%d PV à la forteresse" % enemy.fortress_damage
		enemy_threat.add_theme_color_override("font_color",FATAL_INK if fatal else Color("e0dbbf"))
		enemy_defeat.visible = fatal
		enemy_reward.text = "+%d or si éliminé" % enemy.reward
		enemy_entry.visible = not model.routes.is_empty()
		enemy_entry.text = ""
		for index in range(model.routes.size()):
			if model.routes[index].id == enemy.get("route_id",""):
				enemy_entry.text = "Vient de l’entrée %d" % [index+1]
				enemy_entry.add_theme_color_override("font_color",MapView.entry_color(index))
				break
		enemy_status.position.y = 182 if enemy_entry.visible else 160
		enemy_inspector.size.y = 212 if enemy_entry.visible else 190
		var cursed: bool = false
		for curse in model.curses:
			if curse.enemy_id == id: cursed = true; break
		# Statuts en cadres (v0.309, maquettes de Codex b3ad0fbd, b5f5a18b, 7055ce9e, 3a40a7e1, d100ac1f et 7ae98509) : traits du champion, bouclier, relève,
		# Gardienne et Gueule-de-Vase ; capacités des attaquants des biomes (v0.310, maquettes 28ae5a90, dc8f7e35, 76a5b2d8, b07ccb1c et 56681708), avec le seuil
		# de charge du Bouquetin sur la jauge ; les autres ennemis gardent la ligne écrite (origine, malédiction). Effets temporaires sur une rangée à part.
		var marks: Dictionary = InspectionMarks.status(model,enemy,map_view.inspected_protection_links(),map_view._shield_ratio(enemy))
		var written: bool = marks.family.is_empty()
		enemy_status.text = InspectionMarks.origin(model,enemy)+(" · Malédiction active" if cursed else "") if written else InspectionMarks.summary(marks)
		enemy_status.visible = written
		enemy_status.add_theme_color_override("font_color",Color("d3afe4") if cursed else Color("aabbb0"))
		inspection_sheet.position = enemy_status.position
		enemy_inspector.size.y = inspection_sheet.refresh(marks,InspectionMarks.effects(model,map_view,enemy),enemy_inspector.size.y,enemy_inspector.size.x,Rect2(enemy_health_bar.position,enemy_health_bar.size))
		return

func _build_faction_selector(screen: Control) -> void:
	faction_panel = ColorRect.new()
	faction_panel.color = Color(0.02, 0.04, 0.035, 0.94)
	faction_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.add_child(faction_panel)
	var panel: Panel = _panel(faction_panel, Rect2(240, 115, 800, 570))
	_label(panel, "Choisissez votre faction", Vector2(30, 28), Vector2(740, 42), 28, Color("e0dbbf"))
	_label(panel, "Trois défenseurs de départ par camp ; une unité de boutique peut s’ajouter.", Vector2(30, 88), Vector2(740, 30), 16, Color("aabbb0"))
	faction_buttons.append(_button(panel, "Alliance des Royaumes", Rect2(30, 138, 350, 52), _open_campaign.bind(0)))
	faction_buttons.append(_button(panel, "Horde des Cendres", Rect2(420, 138, 350, 52), _open_campaign.bind(1)))
	_label(panel, "Précision et attaque de groupe.", Vector2(30, 266), Vector2(350, 26), 15, Color("bbcbbf"))
	_label(panel, "Rebonds, explosifs et malédictions.", Vector2(420, 266), Vector2(350, 26), 15, Color("bbcbbf"))
	for camp in range(2):
		var x: float = 30+390*camp
		for unit in range(3): # les trois défenseurs de départ (v0.292)
			var portrait := Portraits.Portrait.new(Rect2(x+70*unit,200,62,60));panel.add_child(portrait);home_portraits.append(portrait)
			Portraits.show_unit(portrait,camp*3+unit)
			portrait.tooltip_text = Model.ROSTER[camp*3+unit].name
			portrait.mouse_filter = Control.MOUSE_FILTER_STOP
		home_resources.append(_label(panel,"",Vector2(x,298),Vector2(350,26),17,Color("e6c987")))
		home_points.append(_label(panel,"",Vector2(x,330),Vector2(350,26),15,Color("bbcbbf")))
		home_hp.append(_label(panel,"",Vector2(x,360),Vector2(350,24),14,Color("bbcbbf")))
		home_hints.append(_label(panel,"",Vector2(x,392),Vector2(350,44),13,Color("aabbb0")))
		meta_buttons.append(_button(panel,"Préparer les talents",Rect2(x,442,350,38),_open_meta.bind(camp)))
		meta_buttons[-1].disabled = meta_profile == null
		home_progress.append(MenuMarks.HomeProgress.new(Vector2(x,298),camp));panel.add_child(home_progress[-1]);home_progress[-1].hide()
		# Couleurs, emblème et contour de focus de la faction (v0.300, maquette de Codex 56d60989) ; parcours inchangés.
		MenuMarks.dress_faction(panel,faction_buttons[camp],meta_buttons[camp],camp)
	meta_income = _label(panel,"",Vector2(30,498),Vector2(740,26),13,Color("cdb47e"))
	meta_income.mouse_filter = Control.MOUSE_FILTER_STOP
	_label(panel,model.map_definition.title+" · Première victoire : 60 PO + 100 XP",Vector2(30,534),Vector2(740,24),13,Color("aabbb0"))

func _refresh_home_progress() -> void:
	if not choosing_faction: return
	var key: String = "none" if meta_profile == null else JSON.stringify([meta_profile.data.banks,meta_profile.blocked,meta_profile.error])
	if key == home_progress_key: return
	home_progress_key = key
	for camp in range(2):
		var illustrated: bool = meta_profile != null and not meta_profile.blocked
		home_progress[camp].visible = illustrated
		for label in [home_resources[camp],home_points[camp],home_hp[camp],home_hints[camp]]: label.visible = not illustrated # textes gardés pour les autres lectures
		meta_buttons[camp].disabled = meta_profile == null
		meta_buttons[camp].text = "Préparer les talents"
		meta_buttons[camp].tooltip_text = "Répartir les points débloqués par l’XP dans les trois arbres de cette faction."
		if meta_profile == null:
			home_resources[camp].text = "PO : indisponibles"
			home_points[camp].text = "Talents non chargés"
			home_hp[camp].text = ""
			home_hints[camp].text = "Progression permanente indisponible."
			continue
		if meta_profile.blocked:
			home_resources[camp].text = "PO : à vérifier"
			home_points[camp].text = "Talents : à vérifier"
			home_hp[camp].text = ""
			home_hints[camp].text = "Consultez les talents pour le détail."
			continue
		var bank: Dictionary = meta_profile.data.banks[camp]
		var active: int = Model.MetaTalents.spent(bank.ranks)
		var free: int = int(bank.points)-active
		home_resources[camp].text = "%d PO %s" % [bank.resource,"Alliance" if camp == 0 else "Horde"]
		home_resources[camp].tooltip_text = "Pièces d’or persistantes utilisables dans la boutique de cette faction. Les points de talent se débloquent par l’XP, sans dépenser ces PO."
		home_resources[camp].mouse_filter = Control.MOUSE_FILTER_STOP
		home_points[camp].text = "%d point%s actif%s · %d à placer" % [active,"s" if active != 1 else "","s" if active != 1 else "",free]
		home_hp[camp].text = "Forteresse au départ : %d PV" % [Model.INITIAL_HP+Model.MetaTalents.extra_hp(camp,bank.ranks)]
		var next_xp: int = MetaProfile.Experience.xp_for_points(int(bank.points)+1)
		var capped: bool = int(bank.points) >= Model.MetaTalents.MAX_POINTS
		home_progress[camp].show_bank(int(bank.resource),Model.INITIAL_HP+Model.MetaTalents.extra_hp(camp,bank.ranks),home_points[camp].text,int(bank.get("xp",0)),-1 if capped else next_xp,home_resources[camp].tooltip_text)
		if free > 0:
			meta_buttons[camp].text = "Placer les points" # leur nombre est sur la ligne des talents
			home_hints[camp].text = "Points débloqués : affectez-les avant de partir."
		elif int(bank.points) >= Model.MetaTalents.MAX_POINTS:
			home_hints[camp].text = "51 points de talent débloqués."
		else:
			home_hints[camp].text = "XP : %d / %d pour le prochain point." % [bank.get("xp",0),next_xp]
	meta_income.text = "L’XP débloque les talents · Les PO débloquent des unités."
	meta_income.tooltip_text = "PO = pièces d’or persistantes pour les déblocages de la boutique. L’XP, les PO et les points sont séparés par faction. L’or de combat sert au recrutement pendant la partie."
	if meta_profile == null: meta_income.text = "Progression permanente indisponible."
	elif meta_profile.blocked:
		meta_income.text = "Sauvegarde à vérifier · Consultez les talents pour le détail."
		meta_income.tooltip_text = meta_profile.error

func _open_meta(camp: int) -> void:
	if choosing_faction and meta_profile != null and not shop_menu.visible:
		meta_menu.open(meta_profile,camp)
		_update_interface()

func _open_shop(camp: int) -> void:
	if not choosing_faction or meta_profile == null or meta_menu.visible or not campaign_menu.visible: return
	shop_menu.open(meta_profile,camp);_update_interface()

func _shop_closed() -> void:
	_update_interface()
	if campaign_menu.visible:
		campaign_menu.refresh();campaign_menu.shop_button.grab_focus()

func _sync_meta_rewards(force: bool = false) -> bool:
	if meta_profile == null or choosing_faction: return false
	_record_provisional_rewards()
	if not _run_finished(): return false
	if not force and meta_retry_remaining > 0.0: return false
	if meta_run_id <= 0:
		meta_run_id = _begin_meta_run(model.faction)
		if meta_run_id <= 0:
			meta_retry_remaining = 2.0;return false
	var completed: int = 0
	for record in model.wave_history:
		if record.result == "cleared": completed = maxi(completed,int(record.wave))
	var before: int = int(meta_profile.data.banks[model.faction].resource)
	var previous: int = _previous_map_rewards()
	var committed: bool = meta_profile.credit_mission(meta_run_id,model.faction,completed,model.phase == "victory") if meta_profile.data.run.has("mission_id") else meta_profile.credit(meta_run_id,model.faction,completed,model.phase == "victory",previous)
	if committed:
		meta_run_earned += int(meta_profile.data.banks[model.faction].resource)-before
		meta_retry_remaining = 0.0;return true
	meta_retry_remaining = 2.0
	return false

func _run_finished() -> bool:
	return not choosing_faction and (model.phase == "defeat" or (model.phase == "victory" and (not mission_definition.is_empty() or run_final_map)))

func _cleared_wave_count() -> int:
	var completed: int = 0
	for record in model.wave_history:
		if record.result == "cleared": completed = maxi(completed,int(record.wave))
	return completed

func _record_provisional_rewards() -> void:
	if not choosing_faction: run_map_rewards[run_map_index] = MetaProfile.resource_total(_cleared_wave_count())

func _previous_map_rewards() -> int:
	var total: int = 0
	for index in run_map_rewards:
		if index != run_map_index: total += int(run_map_rewards[index])
	return total

func _meta_reward_summary() -> Dictionary:
	if meta_profile == null: return {}
	if not mission_definition.is_empty():
		var bank: Dictionary = meta_profile.data.banks[model.faction]
		var run: Dictionary = meta_profile.data.run
		var eligible: bool = meta_run_id > 0 and run.id == meta_run_id and run.faction == model.faction and run.get("mission_id","") == mission_definition.id
		var settled: bool = eligible and run.get("settled",false)
		var receipt: Dictionary = bank.mission_rewards.get(mission_definition.id,{})
		var first: bool = receipt.is_empty() or (eligible and receipt.get("run_id",-1) == meta_run_id)
		var can_reward: bool = first and (not _run_finished() or model.phase == "victory")
		var expected: int = int(run.get("mission_reward",mission_definition.po)) if can_reward else 0
		var saved: int = int(run.get("mission_earned",0)) if settled else 0
		var xp_expected: int = int(run.get("mission_xp_reward",mission_definition.xp)) if can_reward else 0
		return {"mission":true,"first":first,"waves":0,"bonus":0,"expected":expected,"saved":saved,"pending":maxi(0,expected-saved),"finished":_run_finished(),"ready":_run_finished() and settled,"balance":int(bank.resource),"affordable":0,"xp":int(bank.xp),"points":int(bank.points),"at_cap":bank.points >= MetaProfile.Experience.MAX_POINTS,"xp_expected":xp_expected,"xp_earned":int(run.get("mission_xp_earned",0)) if settled else 0}
	var completed: int = 0
	for record in model.wave_history:
		if record.result == "cleared": completed = maxi(completed,int(record.wave))
	var waves: int = MetaProfile.resource_total(completed)+_previous_map_rewards()
	var bonus: int = MetaProfile.WIN_REWARD if _run_finished() and model.phase == "victory" and completed == 10 else 0
	var eligible: bool = meta_run_id > 0 and meta_profile.data.run.id == meta_run_id and meta_profile.data.run.faction == model.faction
	var settled: bool = eligible and meta_profile.data.run.get("settled",false)
	var saved: int = MetaProfile.resource_total(int(meta_profile.data.run.completed),meta_profile.data.run.victory)+int(meta_profile.data.run.get("previous_maps",0)) if settled else 0
	var bank: Dictionary = meta_profile.data.banks[model.faction]
	return {"waves":waves,"bonus":bonus,"expected":waves+bonus,"saved":saved,"pending":maxi(0,waves+bonus-saved),"finished":_run_finished(),"ready":_run_finished() and settled and saved == waves+bonus,"balance":int(bank.resource),"affordable":0,"xp":int(bank.get("xp",0)),"points":int(bank.points),"at_cap":bank.points >= MetaProfile.Talents.MAX_POINTS}

func _update_meta_summary() -> void:
	_update_meta_summary_text()
	# Versement de PO (v0.298, maquette 72d04170) : vert clair s'il est positif et confirmé, neutre s'il est nul.
	if meta_profile != null:
		var info: Dictionary = _meta_reward_summary()
		var tone: Color = (SummaryMarks.PO_GAIN if int(info.saved) > 0 else SummaryMarks.PO_NONE) if info.ready else Color("e6c987")
		if summary_meta_value.get_theme_color("font_color") != tone: summary_meta_value.add_theme_color_override("font_color",tone)
	_fit_summary_tiles()

func _update_meta_summary_text() -> void:
	var visible_meta: bool = meta_profile != null
	summary_campaign_button.visible = visible_meta and campaign_navigation and _run_finished()
	summary_meta_card.visible = visible_meta;summary_meta_note.visible = visible_meta
	summary_xp_tags.visible = false
	summary_talents_button.visible = visible_meta
	for index in range(3):
		summary_core_cards[index].position.x = 24+(234 if visible_meta else 314)*index
		summary_core_cards[index].size.x = 222 if visible_meta else 296
	if not visible_meta: return
	var info: Dictionary = _meta_reward_summary()
	summary_campaign_button.disabled = not info.ready or meta_profile.blocked
	var camp: String = "Alliance" if model.faction == 0 else "Horde"
	if info.get("mission",false):
		summary_meta_value.text = "+%d" % info.saved if info.ready else "%d / %d" % [info.saved,info.expected]
		summary_meta_status.text = "Sauvegardées · "+camp if info.ready else "En attente du résultat" if not info.finished else "Enregistrement en attente"
		var bank: Dictionary = meta_profile.data.banks[model.faction]
		var invested: int = MetaProfile.Talents.spent(bank.ranks)
		var available: int = maxi(0,int(bank.points)-invested)
		var progress: String
		if available > 0:
			progress = "%d point%s de talent à placer" % [available,"s" if available > 1 else ""]
			if info.at_cap: progress += " · Plafond : 51/51 points"
		elif info.at_cap: progress = "Plafond : 51/51 points"
		else: progress = "Prochain point : encore %d XP" % maxi(0,MetaProfile.Experience.xp_for_points(int(bank.points)+1)-int(bank.xp))
		if not info.finished: summary_meta_note.text = "Première victoire : %s. Talents fixés pendant la mission." % CampaignCatalogue.reward_text(int(info.expected),int(info.xp_expected),false)
		elif not info.ready: summary_meta_note.text = "Gains non enregistrés : réessayez la sauvegarde avant de quitter ce résultat."
		elif not info.first: summary_meta_note.text = "Mission déjà réussie : aucun nouveau gain · "+progress
		else: summary_meta_note.text = "XP : +%d · Total : %d XP · %s" % [info.xp_earned,info.xp,progress]
		summary_meta_note.mouse_filter = Control.MOUSE_FILTER_STOP
		summary_meta_note.tooltip_text = meta_profile.error if not meta_profile.error.is_empty() else "Solde : %d PO %s · %d/51 points débloqués · %d investis · %d à placer." % [info.balance,camp,info.points,invested,available]
		if info.finished and info.ready: _show_xp_tags(info,available)
		summary_talents_button.visible = info.finished
		summary_talents_button.text = "Réessayer la sauvegarde" if not info.ready else "Placer mon point de talent" if available == 1 else "Placer mes %d points" % available if available > 1 else "Consulter mes talents"
		summary_talents_button.disabled = meta_profile.blocked
		return
	if not info.finished:
		summary_meta_value.text = "+%d" % info.expected
		summary_meta_status.text = "Provisoires · Partie en cours"
		summary_meta_note.text = "Ces PO seront versées au résultat final de cette partie, pas entre les cartes."
		summary_talents_button.visible = false
		return
	summary_meta_value.text = "+%d" % info.saved if info.ready else "%d / %d" % [info.saved,info.expected]
	summary_meta_status.text = "Sauvegardées · "+camp if info.ready else "Enregistrement en attente"
	summary_meta_status.add_theme_color_override("font_color",Color("bbcbbf") if info.ready else Color("ef9b89"))
	if info.ready:
		summary_meta_note.text = "Vagues : %d PO · Victoire : %d PO · Solde %s : %d PO · XP : %d · Talents : %d/51 points" % [info.waves,info.bonus,camp,info.balance,info.xp,info.points]
	else:
		summary_meta_note.text = "%d PO en attente · Réessayez la sauvegarde avant de préparer vos talents." % info.pending
	summary_meta_note.tooltip_text = meta_profile.error
	summary_meta_note.mouse_filter = Control.MOUSE_FILTER_STOP
	summary_talents_button.text = "Préparer mes talents" if info.ready else "Réessayer la sauvegarde"
	summary_talents_button.disabled = meta_profile.blocked

## Cadres de l'XP (v0.323) : à la place de la note, avec son infobulle ; reconstruits seulement quand leur contenu change.
func _show_xp_tags(info: Dictionary, available: int) -> void:
	var bank: Dictionary = meta_profile.data.banks[model.faction]
	var tags: Array = []
	var gained: int = int(info.xp_earned)
	if gained > 0: tags.append(["+%d XP" % gained,"gain",true])
	else:
		tags.append(["0 XP gagné","none",true])
		if not info.first: tags.append(["Mission déjà réussie","replay",false])
	tags.append(["%d XP au total" % int(info.xp),"total",false])
	if info.at_cap: tags.append(["51/51 points débloqués","next",false])
	elif available == 0: tags.append(["%d XP avant le prochain point" % (MetaProfile.Experience.xp_for_points(int(bank.points)+1)-int(bank.xp)),"next",false])
	summary_meta_note.hide()
	summary_xp_tags.show()
	summary_xp_tags.position = summary_meta_note.position;summary_xp_tags.size = summary_meta_note.size # même zone de survol que la note
	summary_xp_tags.tooltip_text = summary_meta_note.tooltip_text
	var key: String = JSON.stringify(tags)
	if key == summary_xp_key and summary_xp_tags.get_child_count() > 0: return
	summary_xp_key = key
	for child in summary_xp_tags.get_children(): summary_xp_tags.remove_child(child);child.queue_free()
	var x: float = 0.0
	for tag in tags:
		var tile := Panel.new();tile.name = "Tag_"+str(tag[1]);tile.mouse_filter = Control.MOUSE_FILTER_IGNORE;tile.position = Vector2(x,0)
		tile.add_theme_stylebox_override("panel",MenuMarks.flat(XP_TAG_FILL,XP_TAG_EDGE,4));summary_xp_tags.add_child(tile)
		var left: float = XP_TAG_ICON_LEFT if tag[2] else XP_TAG_PAD
		if tag[2]: MenuMarks.icon(tile,XP_TAG_ICON,Rect2(5,3,16,16)).name = "Icon"
		var words: Label = MenuMarks.text(tile,tag[0],Rect2(left,0,0,XP_TAG_HEIGHT),XP_TAG_FONT,XP_TAG_INKS[tag[1]]);words.name = "Text"
		var width: float = ceilf(words.get_theme_font("font").get_string_size(tag[0],HORIZONTAL_ALIGNMENT_LEFT,-1,XP_TAG_FONT).x)
		words.size.x = width
		tile.size = Vector2(left+width+XP_TAG_PAD,XP_TAG_HEIGHT)
		x = tile.get_rect().end.x+XP_TAG_GAP

func _summary_to_campaign() -> void:
	if not summary_open or not campaign_navigation or not _run_finished() or meta_profile == null: return
	if not _sync_meta_rewards(true): _update_meta_summary();return
	_close_run_summary();_reset()

func _summary_to_talents() -> void:
	if not summary_open or meta_profile == null or not _run_finished(): return
	var ready_before: bool = _meta_reward_summary().ready
	if not _sync_meta_rewards(true):
		_update_meta_summary();return
	_update_meta_summary()
	if not ready_before: return # Le premier clic de reprise confirme l'enregistrement ; le suivant quitte le bilan.
	var camp: int = model.faction
	_close_run_summary();_reset();_open_meta(camp)

func _begin_meta_run(faction: int) -> int:
	if mission_definition.is_empty(): return meta_profile.begin_run(faction) # Compatibilité des anciens parcours et de leurs tests.
	return meta_profile.begin_mission(faction,mission_definition.id,int(mission_definition.po),int(mission_definition.waves),int(mission_definition.xp))

func _open_campaign(faction: int, chapter: int = 0) -> void:
	if not choosing_faction or meta_menu.visible or faction not in [0,1]: return
	if meta_profile==null and not model.routes.is_empty():
		_choose_faction(faction)
		return
	campaign_menu.open(meta_profile,faction,chapter)
	keyboard_focus_context = ""
	_update_interface()

func _campaign_closed() -> void:
	campaign_navigation = false;keyboard_focus_context = ""
	_update_interface()

func _meta_closed() -> void:
	if campaign_menu.visible:
		campaign_menu.set_overlay_blocked(false)
		campaign_menu.refresh();campaign_menu.initial_focus().grab_focus()
	keyboard_focus_context = ""
	_update_interface()

func _launch_campaign_mission(id: String) -> void:
	if not choosing_faction or not campaign_menu.visible or meta_menu.visible or meta_profile == null or meta_profile.blocked: return
	var candidate: Dictionary = CampaignCatalogue.runtime(id)
	var difficulty: int = CampaignCatalogue.difficulty_for(id)
	if candidate.is_empty() or not CampaignCatalogue.difficulty_open(difficulty,meta_profile.campaign_statuses(campaign_menu.faction)) or not CampaignCatalogue.unlocked(CampaignCatalogue.number_for(id),meta_profile.campaign_status(campaign_menu.faction,difficulty)): return
	var definition: Dictionary = Model.Maps.for_id(candidate.map_id)
	if definition.is_empty(): return
	var prepared = Model.new(true,definition)
	if not prepared.map_error.is_empty() or not prepared.configure_enemy_hp(CampaignCatalogue.faction_hp_percent(CampaignCatalogue.number_for(id),campaign_menu.faction,difficulty)) or not prepared.configure_wave_set(candidate.get("wave_set_id","ford")): return
	if not prepared.configure_difficulty(difficulty): return
	if difficulty > 0 and not prepared.configure_champions((CampaignCatalogue.number_for(id)-1)/CampaignCatalogue.CHAPTER_SIZE+1): return # champions mutants (v0.258)
	if difficulty > 0 and not prepared.configure_heroic_bonuses((CampaignCatalogue.number_for(id)-1)/CampaignCatalogue.CHAPTER_SIZE+1): return # bonus héroïques (v0.260)
	if not prepared.configure_combat_affix(candidate.get("combat_affix",{})): return
	if not prepared.configure_wave_reinforcements(CampaignCatalogue.wave_reinforcements(CampaignCatalogue.number_for(id),campaign_menu.faction)): return
	# Cumul de l'Héroïque (v0.259) : ancien affixe décalé de 6 s et anciens attaquants, fixés par mission.
	if not prepared.configure_recalled_affix(CampaignCatalogue.recalled_affix(CampaignCatalogue.number_for(id),difficulty)): return
	if not prepared.configure_recalled_attackers(CampaignCatalogue.recalled_attackers(CampaignCatalogue.number_for(id),difficulty)): return
	if difficulty > 0 and not prepared.configure_heroic_upgrades(meta_profile.heroic_upgraded_types(campaign_menu.faction)): return # amélioration héroïque des unités de boutique (v0.268)
	if difficulty > 0 and meta_profile.heroic_unit_unlocked(campaign_menu.faction) and not prepared.configure_heroic_unit(true): return # unité héroïque (v0.269)
	mission_definition = candidate
	_choose_faction(campaign_menu.faction,prepared)
	if choosing_faction:
		campaign_menu.refresh();return
	campaign_navigation = true;campaign_menu.hide();keyboard_focus_context = ""
	_update_interface()

func _choose_faction(choice: int, replacement: RefCounted = null) -> void:
	if meta_menu.visible or not choosing_faction or choice not in [0,1]: return
	forecast_wave = -1
	var target: RefCounted = model if replacement == null else replacement
	var chosen: int = meta_profile.selected_shop_type(choice) if meta_profile != null else -1
	if not target.configure_auxiliary(chosen): return
	var prepared_run: int = -1
	var prepared_ranks: Array = []
	if meta_profile != null:
		prepared_ranks = meta_profile.data.banks[choice].ranks.duplicate()
		prepared_run = _begin_meta_run(choice)
		if prepared_run <= 0:
			_update_interface();return
	if replacement != null:
		model = replacement;map_view.model = model
		map_caption.text = model.map_definition.title.to_upper()+(" · "+CampaignCatalogue.DIFFICULTY_NAMES[model.difficulty].to_upper() if model.difficulty > 0 else "")
		get_window().title = "%s · v%s" % ["For the Fortress! — "+model.map_definition.title,ProjectSettings.get_setting("application/config/version")]
	if meta_profile != null: model.meta_ranks = prepared_ranks
	if model.select_faction(choice):
		meta_run_earned = 0
		run_final_map = true;run_map_index = 0;run_map_rewards.clear()
		meta_run_id = prepared_run
		meta_retry_remaining = 2.0 if meta_run_id <= 0 and meta_profile != null else 0.0
		choosing_faction = false
		# L'unité de boutique se choisit mission par mission : un éventuel choix fait dans la boutique ne vaut que pour cette mission.
		if meta_profile != null: meta_profile.select_shop_unit(choice,"")
		shop_pick_open = _shop_pick_available()
		_update_interface()

## Unités de boutique possédées par la faction en cours (profil de jeu ou d'essai).
func _owned_shop_cards() -> Array[Dictionary]:
	var cards: Array[Dictionary] = []
	if meta_profile == null or meta_profile.blocked or model.faction not in [0,1]: return cards
	var owned: Dictionary = meta_profile.data.banks[model.faction].shop_owned
	for card in Model.Shop.for_faction(model.faction):
		if owned.has(card.id): cards.append(card)
	return cards

## Le choix est possible tant que rien n'est acheté ni lancé (la configuration du combat est alors encore modifiable).
func _shop_pick_available() -> bool:
	return not choosing_faction and model.phase == "preparation" and model.wave == 1 and model.spawned == 0 and model.gold == Model.INITIAL_GOLD and model.action_history.all(func(entry): return entry.kind == "faction") and not _owned_shop_cards().is_empty()

func _build_shop_pick(screen: Control) -> void:
	shop_pick_panel = ColorRect.new()
	shop_pick_panel.color = Color(0.02,0.04,0.035,0.92)
	shop_pick_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shop_pick_panel.visible = false
	screen.add_child(shop_pick_panel)
	var panel: Panel = _panel(shop_pick_panel,Rect2(230,90,820,620))
	_label(panel,"Unité de boutique de cette mission",Vector2(28,22),Vector2(760,36),26,Color("e0dbbf"))
	var note: Label = _label(panel,"Choisissez-la avant la vague 1. Elle s'ajoute à vos trois unités habituelles ; le choix est fixé pour la mission et n'est pas conservé pour la suivante.",Vector2(28,66),Vector2(764,48),15,Color("aabbb0"))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size = Vector2(764,48)
	note.size = Vector2(764,48)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(28,122)
	scroll.size = Vector2(764,420)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	shop_pick_list = VBoxContainer.new()
	shop_pick_list.custom_minimum_size.x = 740
	shop_pick_list.add_theme_constant_override("separation",6)
	scroll.add_child(shop_pick_list)
	_button(panel,"Valider · Échap",Rect2(28,556,764,44),_close_shop_pick)
	shop_pick_button = _button(screen,"Unité de boutique",Rect2(1086,576,170,26),_open_shop_pick)
	shop_pick_button.add_theme_font_size_override("font_size",13)
	shop_pick_button.tooltip_text = "Choisir ou changer l'unité de boutique de cette mission, tant que vous n'avez rien acheté."
	shop_pick_button.visible = false

func _refresh_shop_pick() -> void:
	for child in shop_pick_list.get_children(): child.queue_free()
	var current: int = model.auxiliary_type
	var none_button := _button(shop_pick_list,("✔ " if current < 0 else "")+"Sans unité de boutique (trois unités habituelles)",Rect2(0,0,740,44),_pick_shop_unit.bind(-1))
	none_button.custom_minimum_size = Vector2(740,44)
	none_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	for state in ["normal","hover","pressed","disabled"]: none_button.get_theme_stylebox(state).content_margin_left = 60.0
	for card in _owned_shop_cards():
		var button := _button(shop_pick_list,("✔ " if current == card.type else "")+"%s · %d or · %s" % [card.name,int(card.stats.price),card.role],Rect2(0,0,740,44),_pick_shop_unit.bind(int(card.type)))
		button.custom_minimum_size = Vector2(740,44)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		for state in ["normal","hover","pressed","disabled"]: button.get_theme_stylebox(state).content_margin_left = 60.0
		var portrait := Portraits.Portrait.new(Rect2(8,3,42,38),false);button.add_child(portrait)
		Portraits.show_unit(portrait,int(card.type))
		button.tooltip_text = str(card.tradeoff)

func _open_shop_pick() -> void:
	if not _shop_pick_available(): return
	shop_pick_open = true
	_update_interface()

func _close_shop_pick() -> void:
	shop_pick_open = false
	_update_interface()

func _pick_shop_unit(type: int) -> void:
	if not _shop_pick_available(): return
	if not model.change_auxiliary(type): return
	map_view.queue_redraw()
	_update_interface()

func _build_specialisation_selector(screen: Control) -> void:
	specialisation_panel = ColorRect.new()
	specialisation_panel.color = Color(0.02, 0.04, 0.035, 0.28)
	specialisation_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.add_child(specialisation_panel)
	var panel: Panel = _panel(specialisation_panel, Rect2(24, 104, 398, 654))
	specialisation_title = _label(panel, "Spécialisation", Vector2(18, 14), Vector2(362, 32), 22, Color("e0dbbf"))
	specialisation_cost = _label(panel, "", Vector2(18, 52), Vector2(362, 62), 13, Color("cdb47e"))
	for branch in range(2):
		var y: int = 126 + branch * 224
		_panel(panel,Rect2(10,y-10,378,212))
		specialisation_names.append(_label(panel, "", Vector2(18, y), Vector2(362, 24), 16, Color("e0dbbf")))
		specialisation_descriptions.append(_label(panel, "", Vector2(18, y+28), Vector2(362, 36), 13, Color("aabbb0")))
		specialisation_descriptions[-1].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		specialisation_stats.append(_label(panel, "", Vector2(18, y+70), Vector2(362, 96), 13, Color("bbcbbf")))
		specialisation_stats[-1].visible = false # remplacé par les pastilles depuis la v0.296
		var chips := Portraits.StatChips.new();chips.position = Vector2(18,y+70);panel.add_child(chips);specialisation_chips.append(chips)
		specialisation_buttons.append(_button(panel, "Choisir cette spécialisation", Rect2(18, y+180, 362, 32), _choose_branch.bind(branch)))
		specialisation_buttons[-1].add_theme_font_size_override("font_size",14)
		specialisation_buttons[-1].mouse_entered.connect(_branch_hover.bind(branch,true))
		specialisation_buttons[-1].mouse_exited.connect(_branch_hover.bind(branch,false))
		specialisation_buttons[-1].focus_entered.connect(_branch_focus.bind(branch,true))
		specialisation_buttons[-1].focus_exited.connect(_branch_focus.bind(branch,false))
	specialisation_numbers_button = _button(panel,"Voir les chiffres",Rect2(18,568,362,28),_toggle_specialisation_numbers)
	specialisation_numbers_button.add_theme_font_size_override("font_size",14)
	specialisation_cancel = _button(panel, "Annuler · Échap", Rect2(117, 604, 164, 32), _cancel_specialisation)
	pause_badges[0] = MissionMarks.pause_badge(panel,false) # décompte suspendu (v0.321)

func _upgrade() -> void:
	if choosing_faction or overview_open or pending_slot >= 0 or selected < 0 or model.defenders[selected].is_empty():
		return
	var defender: Dictionary = model.defenders[selected]
	if defender.level == 3:
		if not model.upgrade_error(selected, 0).is_empty():
			return
		pending_slot = selected
		pending_instance = defender.instance_id
		specialisation_numbers_visible = false
		_update_specialisation_choices()
	else:
		model.upgrade(selected)
	_update_interface()
	map_view.queue_redraw()

func _update_specialisation_choices() -> void:
	if pending_slot < 0:
		return
	var defender: Dictionary = model.defenders[pending_slot]
	var type: int = defender.type
	specialisation_cost.text = "%s\nSpécialisation : %d or" % [Model.ROSTER[type].name,model.upgrade_cost(pending_slot)]
	if specialisation_numbers_visible: specialisation_cost.text += "\nTotal investi après amélioration : %d or" % (defender.paid+model.upgrade_cost(pending_slot))
	specialisation_numbers_button.text = "Masquer les chiffres" if specialisation_numbers_visible else "Voir les chiffres"
	var current: Dictionary = model.get_stats(pending_slot)
	for branch in range(2):
		var stats: Dictionary = model.get_stats(pending_slot, branch)
		specialisation_names[branch].text = ("A · " if branch == 0 else "B · ") + stats.branch_name
		specialisation_names[branch].add_theme_font_size_override("font_size",16 if specialisation_numbers_visible else 17)
		specialisation_descriptions[branch].text = _specialisation_pitch(type,branch)
		specialisation_descriptions[branch].position.y = 154+branch*224 if specialisation_numbers_visible or model.routes.size()>2 else 166+branch*224
		specialisation_descriptions[branch].size.y = 36 if specialisation_numbers_visible else 144 if model.routes.size()>2 else 100
		specialisation_descriptions[branch].add_theme_font_size_override("font_size",13 if specialisation_numbers_visible else 18)
		# Comparaison chiffrée en pastilles (v0.296, maquette de Codex acceptée par le porteur le 4 décembre 2026) : 7 px entre deux pastilles, 4 px entre deux lignes.
		specialisation_chips[branch].visible = specialisation_numbers_visible
		specialisation_chips[branch].show_chips(_comparison_chips(current,stats,type,true) if specialisation_numbers_visible else [],362.0,Vector2(7,4),specialisation_names[branch].get_theme_font("font"),14)
		specialisation_buttons[branch].disabled = not model.upgrade_error(pending_slot, branch).is_empty()
		var candidate: Dictionary = defender.duplicate(true)
		candidate.level = 4; candidate.branch = branch
		specialisation_buttons[branch].tooltip_text = _preview_synergy_tooltip(pending_slot,candidate)
		if model.routes.size() >= 2 and not is_equal_approx(current.range,stats.range):
			var center: Vector2 = model.slots[pending_slot]
			var before := map_view.entry_coverage_percentages(center,current.range)
			var after := map_view.entry_coverage_percentages(center,stats.range)
			var coverage_lines: Array[String] = []
			for index in range(before.size()):
				coverage_lines.append("Entrée %d · %d → %d %% à portée" % [index+1,before[index],after[index]])
			var coverage := "\n".join(coverage_lines)
			if not specialisation_numbers_visible:
				specialisation_descriptions[branch].text += "\n"+coverage
			specialisation_buttons[branch].tooltip_text += "\nTrajet à portée\n"+coverage
		specialisation_buttons[branch].text = "Choisir · %d or" % model.upgrade_cost(pending_slot)

func _toggle_specialisation_numbers() -> void:
	if pending_slot < 0: return
	var unit: Dictionary = model.defenders[pending_slot]
	if unit.is_empty() or unit.instance_id != pending_instance:
		_cancel_specialisation()
		return
	specialisation_numbers_visible = not specialisation_numbers_visible
	_update_specialisation_choices()
	_update_interface()

func _specialisation_pitch(type: int, branch: int) -> String:
	if type >= 6: return Model.Shop.BRANCHES[type][branch].description
	return [
		"Des tirs puissants et lointains, mais moins fréquents.",
		"Des volées rapides, avec une portée plus courte.",
		"De très gros impacts, plus de temps entre les tirs.",
		"Une très longue portée pour surveiller le chemin.",
		"Un impact puissant, une explosion plus faible.",
		"Une grande explosion : jusqu’à 4 ennemis autour de la cible.",
		"Un gros premier impact, un rebond plus faible.",
		"La hache ricoche jusqu’à 3 fois sur des ennemis différents.",
		"Un impact puissant et jusqu’à 3 victimes autour.",
		"Une large explosion : jusqu’à 5 victimes autour.",
		"Un gros coup immédiat, une malédiction plus légère.",
		"Une forte malédiction, au détriment du coup initial."
	][type*2+branch]

func _choose_branch(branch: int) -> void:
	if pending_slot < 0:
		return
	var defender: Dictionary = model.defenders[pending_slot]
	if defender.is_empty() or defender.instance_id != pending_instance:
		_cancel_specialisation()
		return
	if model.upgrade(pending_slot, branch):
		_cancel_specialisation()
	else:
		_update_specialisation_choices()
		_update_interface()

func _cancel_specialisation() -> void:
	pending_slot = -1
	pending_instance = -1
	specialisation_numbers_visible = false
	hovered_branch = -1
	focused_branch = -1
	hovered_upgrade = false
	focused_upgrade = false
	_update_interface()
	map_view.queue_redraw()

## Alternatives de la boutique étendue (types 10 et suivants) : leur texte de rôle et d'effet vient de leur carte, pas de leur famille de combat (le prêtre guerrier, de la famille du mage, ne produit pas d'explosion ; le totem, de celle des haches, ne rebondit pas).
func _shop_text_card(type: int) -> Dictionary:
	return Model.Shop.for_type(type) if type >= 10 else {} # unités de boutique et unités héroïques (v0.269)

func _effect_text(stats: Dictionary, type: int) -> String:
	var shop_card := _shop_text_card(type)
	if not shop_card.is_empty(): return shop_card.tradeoff
	var original_type: int = type
	type = Model.family(type)
	if type == 3:
		return "%s rebond%s : %s dégâts chacun, distance < %s." % [stats.secondary_cap, "" if stats.secondary_cap == 1 else "s successifs", _number(stats.secondary_damage), _number(stats.radius)]
	if type in [2, 4]:
		return "Explosion : %s dégâts × %s cibles secondaires, rayon < %s." % [_number(stats.secondary_damage), stats.secondary_cap, _number(stats.radius)]
	if type == 5:
		return "%s : %s dégâts à +1 s puis +2 s, même hors portée." % [_curse_label(original_type),_number(stats.curse_damage)]
	return ""

func _recruit_role(type: int) -> String:
	var shop_card := _shop_text_card(type)
	if not shop_card.is_empty(): return shop_card.role
	type = Model.family(type)
	return ["Tirs rapides sur une cible", "Longue portée, tirs espacés", "Explosion autour de la cible", "Rebonds entre ennemis proches", "Explosion contre les groupes", "Dégâts immédiats puis malédiction"][type]

func _recruit_effect(stats: Dictionary, type: int) -> String:
	var shop_card := _shop_text_card(type)
	if not shop_card.is_empty(): return shop_card.tradeoff
	type = Model.family(type)
	if type in [2,4]:
		return "Explosion : %s dégâts sur jusqu’à %d autres ennemis proches." % [_number(stats.secondary_damage), stats.secondary_cap]
	if type == 3:
		return "Rebond : %s dégâts sur jusqu’à %d autre ennemi proche." % [_number(stats.secondary_damage), stats.secondary_cap]
	if type == 5:
		return "Malédiction : %s dégâts après 1 s, puis %s après 2 s, même hors portée." % [_number(stats.curse_damage), _number(stats.curse_damage)]
	return "Chaque attaque touche un seul ennemi."

func _recruit_tooltip(type: int, error: String) -> String:
	var lines: Array[String] = [Model.ROSTER[type].name + " · " + _recruit_role(type)]
	var stats: Dictionary = model.purchase_preview_stats(selected,type)
	if not inspection_numbers_visible:
		return "" if error.is_empty() else "Achat impossible : " + error
	if not stats.is_empty():
		lines.append("Valeurs prévues à cet emplacement, bonus et synergies actuels inclus.")
		lines.append("%s dégâts directs · Une attaque toutes les %s s · Portée : %s" % [_number(stats.damage),_number(stats.interval),_number(stats.range)])
		lines.append(_recruit_effect(stats,type))
		if Model.family(type) in [2,3,4] and _shop_text_card(type).is_empty(): lines.append("%s : strictement moins de %s sur la carte." % ["Distance de rebond" if Model.family(type) == 3 else "Rayon de l’explosion",_number(stats.radius)])
		if Model.family(type) == 5: lines.append("Un nouveau tir de ce chaman renouvelle sa malédiction ; deux chamans conservent leurs effets séparés.")
		lines.append("La cible principale est l’ennemi à portée qui atteindra la forteresse le plus tôt, selon sa vitesse et sa route." if not model.routes.is_empty() else "La cible principale est l’ennemi à portée le plus avancé vers la forteresse.")
		lines.append("%d or · %d/2 exemplaires recrutés" % [model.purchase_cost(type),model.count_type(type)])
		if error.is_empty(): lines.append("Cliquez pour acheter.")
		if model.can_build(): lines.append("\n" + _preview_synergy_tooltip(selected,{"type":type,"level":1,"branch":-1}))
	if not error.is_empty(): lines.append("Achat impossible : " + error)
	return "\n".join(lines)

## Dégâts sur la durée : « Brûlure » pour les unités de feu (Pyromancien humain, Brûleur de cendres), « Malédiction » pour les autres.
func _curse_label(type: int) -> String:
	return "Brûlure" if type in MapView.FIRE_CURSE_TYPES else "Malédiction"

func _compact_damage(stats: Dictionary, type: int) -> String:
	var original_type: int = type
	type = Model.family(type)
	var result: String = "Dégâts : %s" % _number(stats.damage)
	# Alternatives de boutique sans effet secondaire (squelette, gnome) : ni rebond ni explosion a zero.
	if type in [2,4] and int(stats.get("secondary_cap",0)) > 0: result += " · Explosion : %s × %d autres max." % [_number(stats.secondary_damage),stats.secondary_cap]
	elif type == 3 and int(stats.get("secondary_cap",0)) > 0: result += " · Rebond : %s × %d max." % [_number(stats.secondary_damage),stats.secondary_cap]
	if float(stats.get("curse_damage",0.0)) > 0.0: result += " · %s : %s après 1 s et 2 s" % [_curse_label(original_type),_number(stats.curse_damage)]
	return result

## Pastilles de caractéristiques (v0.296, maquettes de Codex acceptées par le porteur le 4 décembre 2026). Une ligne de pastilles mesure 24 px ;
## la ligne de texte de la fiche se place au-dessus (rôle, vue simple) ou au-dessous (détail, vue chiffrée).
const CHIP_ROW: float = 24.0
const DETAIL_TEXT_ROW: float = 22.0

func _chip(icon: String, text: String, tip: String, mark: int = 0, barred: bool = false) -> Dictionary:
	return {"icon":icon,"picture":Portraits.icon(icon),"text":text,"tip":tip,"sign":mark,"barred":barred}

## Effet secondaire d'une unité, comme `_compact_damage` : explosion, rebond, puis dégâts sur la durée.
func _effect_chips(stats: Dictionary, type: int) -> Array:
	var chips: Array = []
	var family: int = Model.family(type)
	var cap: int = int(stats.get("secondary_cap",0))
	var radius: String = _number(float(stats.get("radius",0.0)))
	if family in [2,4] and cap > 0: chips.append(_chip("explosion_16","%s × %d autres max." % [_number(stats.secondary_damage),cap],"Explosion : %s dégâts sur jusqu’à %d autres ennemis, rayon < %s unités" % [_number(stats.secondary_damage),cap,radius]))
	elif family == 3 and cap > 0: chips.append(_chip("rebond_16","%s × %d max." % [_number(stats.secondary_damage),cap],"Rebond : %s dégâts sur jusqu’à %d autre%s ennemi%s, distance < %s unités" % [_number(stats.secondary_damage),cap,"s" if cap > 1 else "","s" if cap > 1 else "",radius]))
	var curse: float = float(stats.get("curse_damage",0.0))
	if curse > 0.0: chips.append(_chip(_curse_icon(type),"%s à %s" % [_number(curse),_curse_times()],"%s : %s dégâts à %s après le tir, même hors portée" % [_curse_label(type),_number(curse),_curse_times()]))
	return chips

## Échéances des dégâts sur la durée : une de plus avec le bonus Malédiction tenace (R-39).
func _curse_times() -> String:
	return "1, 2 et 3 s" if Model.B_TENACIOUS in model.bonuses else "1 s et 2 s"

func _curse_icon(type: int) -> String:
	return "brulure_16" if type in MapView.FIRE_CURSE_TYPES else "malediction_16"

## Dégâts, intervalle, portée et effet secondaire d'un défenseur (fiche et aperçu avant recrutement).
func _stat_chips(stats: Dictionary, type: int) -> Array:
	var chips: Array = [_chip("degats_16",_number(stats.damage),"Dégâts du tir principal : %s" % _number(stats.damage)),
		_chip("cadence_16","%s s / tir" % _number(stats.interval),"Intervalle entre deux attaques : %s s" % _number(stats.interval)),
		_chip("portee_16","%s unités" % _number(stats.range),"Portée : %s unités" % _number(stats.range))]
	chips.append_array(_effect_chips(stats,type))
	return chips

## Une valeur avant et après une amélioration : un seul chiffre si l'écran affiche le même, sinon « avant → après » et le signe du gain (+) ou du recul (−).
## Un intervalle plus court est un gain. `tip_unit` : unité de l'infobulle quand la pastille l'omet (portée).
func _compare_chip(icon: String, before: float, after: float, higher_is_better: bool, caption: String, unit: String = "", tip_unit: String = "", prefix: String = "") -> Dictionary:
	var first: String = prefix+_number(before);var second: String = prefix+_number(after)
	var tip: String = tip_unit if not tip_unit.is_empty() else unit
	if first == second: return _chip(icon,first+unit,"%s : %s%s" % [caption,first,tip])
	var gain: bool = (after > before) == higher_is_better
	return _chip(icon,"%s → %s%s" % [first,second,unit],"%s : %s → %s%s (%s)" % [caption,first,second,tip,"gain" if gain else "recul"],1 if gain else -1)

## Comparaison d'une amélioration ou d'une branche. `everything` (vue chiffrée) garde les valeurs stables et ajoute la limite de cibles et le rayon ;
## sinon seules les valeurs qui changent à l'écran restent.
func _comparison_chips(current: Dictionary, future: Dictionary, type: int, everything: bool) -> Array:
	var chips: Array = [_compare_chip("degats_16",float(current.damage),float(future.damage),true,"Dégâts du tir principal"),
		_compare_chip("cadence_16",float(current.interval),float(future.interval),false,"Intervalle entre deux attaques"," s"),
		_compare_chip("portee_16",float(current.range),float(future.range),true,"Portée",""," unités")]
	var family: int = Model.family(type)
	if family in [2,3,4] and (int(current.get("secondary_cap",0)) > 0 or int(future.get("secondary_cap",0)) > 0):
		var bounce: bool = family == 3
		chips.append(_compare_chip("rebond_16" if bounce else "explosion_16",float(current.get("secondary_damage",0.0)),float(future.get("secondary_damage",0.0)),true,"Dégâts de chaque rebond" if bounce else "Dégâts sur chaque voisin"))
		if everything:
			chips.append(_compare_chip("cibles_16",float(current.get("secondary_cap",0)),float(future.get("secondary_cap",0)),true,"Rebonds" if bounce else "Autres ennemis touchés"," max."))
			chips.append(_compare_chip("rayon_16",float(current.get("radius",0.0)),float(future.get("radius",0.0)),true,"Distance de rebond" if bounce else "Rayon de l’explosion",""," unités, limite stricte","<"))
	var curse_before: float = float(current.get("curse_damage",0.0));var curse_after: float = float(future.get("curse_damage",0.0))
	if curse_before > 0.0 or curse_after > 0.0: chips.append(_compare_chip(_curse_icon(type),curse_before,curse_after,true,_curse_label(type)+" à "+_curse_times(),""," dégâts"))
	if not everything: chips = chips.filter(func(chip: Dictionary) -> bool: return int(chip.sign) != 0)
	return chips

## Texte et pastilles de la fiche : sans pastille, le texte seul sur deux lignes ; sinon une ligne de texte au-dessus (`chips_first` faux) ou au-dessous de la ligne de pastilles.
func _show_details(text: String, chips: Array = [], chips_first: bool = false, spacing: float = 8.0) -> void:
	details_label.text = text
	detail_chips.show_chips(chips,details_label.size.x,Vector2(spacing,4.0),details_label.get_theme_font("font"),14)
	detail_chips.visible = not chips.is_empty()
	if chips.is_empty():
		details_label.position.y = details_top;details_label.size.y = 44.0
		details_label.add_theme_font_size_override("font_size",14 if inspection_numbers_visible else 16)
		return
	details_label.add_theme_font_size_override("font_size",14)
	details_label.size.y = DETAIL_TEXT_ROW
	detail_chips.position = Vector2(details_label.position.x,details_top if chips_first else details_top+CHIP_ROW)
	details_label.position.y = details_top+CHIP_ROW if chips_first else details_top

func _toggle_inspection_numbers() -> void:
	if choosing_faction or pending_slot >= 0 or overview_open or summary_open or model.phase == "bonus": return
	inspection_numbers_visible = not inspection_numbers_visible
	_update_interface()
	map_view.queue_redraw()

func _panel(parent: Control, rectangle: Rect2) -> Panel:
	var panel := Panel.new()
	panel.position = rectangle.position
	panel.size = rectangle.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("102923")
	style.border_color = Color("29463b")
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	return panel

## Image posée dans un panneau : ajustée à son cadre, sans capter la souris.
func _picture(parent: Control, area: Rect2) -> TextureRect:
	var picture := TextureRect.new()
	picture.position = area.position
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.focus_mode = Control.FOCUS_NONE
	parent.add_child(picture)
	picture.size = area.size
	return picture

func _label(parent: Control, text: String, point: Vector2, extent: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.position = point
	label.size = extent
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func _button(parent: Control, text: String, rectangle: Rect2, action: Callable) -> Button:
	var button := LiveTooltipButton.new()
	button.text = text
	button.position = rectangle.position
	button.size = rectangle.size
	button.add_theme_font_size_override("font_size", 15)
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("28493d") if state == "hover" else Color("1c3b31")
		if state == "disabled":
			style.bg_color = Color("193028")
		style.border_color = Color("738c67") if state == "hover" else Color("3c5a46")
		style.set_border_width_all(1)
		style.set_corner_radius_all(6)
		button.add_theme_stylebox_override(state, style)
	button.pressed.connect(action)
	parent.add_child(button)
	return button

func _start() -> void:
	if choosing_faction or pending_slot >= 0 or model.phase == "bonus" or overview_open or summary_open:
		return
	if model.phase == "finished": model.prepare_next_wave()
	if model.start():
		map_view.signal_wave_started()
		_announce_wave()
		start_button.tooltip_quiet = start_button.is_hovered()
		autoplay_started = true
		breach_remaining = 0.0
		map_view.breach_feedback = {}
	_update_interface()

func _show_wave_icon(kind: String, finale: bool) -> void:
	wave_notice_icon.texture = WAVE_ICONS["finale" if finale else kind]
	wave_notice_frame.add_theme_stylebox_override("panel",wave_notice_styles[int(finale)])

func _announce_wave() -> void:
	if not model.active or choosing_faction: return
	wave_notice_remaining = WAVE_NOTICE_SECONDS;wave_notice_wave = model.wave
	_show_wave_icon("start",model.wave == 10)
	_set_notice_text("VAGUE FINALE" if model.wave == 10 else "VAGUE %d / 10" % model.wave,model.wave == 10)
	var style: StyleBoxFlat = wave_notice.get_theme_stylebox("panel").duplicate()
	style.border_color = Color("c58272") if model.wave == 10 else Color("8a794f")
	wave_notice.add_theme_stylebox_override("panel",style)

## Annonce sur une seule ligne (v0.291 : l'effectif se lit dans la prévision) : le titre, et le nom du boss à sa droite pour la dernière vague. Le bandeau, plus bas, ne recouvre plus les
## étiquettes d'entrée. Pendant le compte à rebours (v0.321), titre et boss centrés sur la hauteur du bandeau, arrêtés avant le cartouche des secondes.
func _set_notice_text(title: String, finale: bool, countdown: bool = false) -> void:
	wave_notice_title.text = title
	wave_notice_detail.text = "Boss : "+Model.Enemies.for_profile(7,model.faction).name if finale else ""
	MissionMarks.place_notice_text(wave_notice,wave_notice_title,wave_notice_detail,countdown)

func _update_wave_notice() -> void:
	var permitted: bool = not choosing_faction and not meta_menu.visible and not overview_open and not summary_open and pending_slot < 0
	if permitted and autoplay_started and model.phase == "finished" and model.wave < 10 and countdown_remaining > 0.0 and countdown_remaining <= WAVE_COUNTDOWN_NOTICE_SECONDS and not _countdown_paused():
		wave_notice.visible = true;wave_notice.modulate.a = 1.0
		_show_wave_icon("countdown",model.wave == 9)
		var warning_style: StyleBoxFlat = wave_notice.get_theme_stylebox("panel")
		if warning_style.border_color != Color("b99b59"):
			warning_style = warning_style.duplicate();warning_style.border_color = Color("b99b59");wave_notice.add_theme_stylebox_override("panel",warning_style)
		# Compte à rebours (v0.321, maquette 8e5290e7 de Codex acceptée par le porteur le 4 décembre 2026) : la vague à gauche, les secondes à droite.
		_set_notice_text("VAGUE FINALE" if model.wave == 9 else "VAGUE %d / 10" % (model.wave+1),model.wave == 9,true)
		MissionMarks.show_countdown(countdown_badge,ceili(countdown_remaining))
		return
	countdown_badge.hide()
	wave_notice.visible = permitted and wave_notice_remaining > 0.0 and wave_notice_wave == model.wave and model.active
	var age: float = WAVE_NOTICE_SECONDS-wave_notice_remaining
	wave_notice.modulate.a = clampf(minf(age/0.12,wave_notice_remaining/0.4),0.0,1.0)

func _toggle_speed() -> void:
	if _selection_blocked(): return
	speed = COMBAT_SPEEDS[(COMBAT_SPEEDS.find(speed)+1)%COMBAT_SPEEDS.size()]
	_update_interface()

func _reset() -> void:
	if model.active or _selection_blocked():
		return
	if not choosing_faction and not _run_finished(): return
	if meta_profile != null and not choosing_faction and not _sync_meta_rewards(true):
		_update_interface();return # Ne pas détruire un résultat dont le versement n'est pas enregistré.
	var previous_faction: int = model.faction
	inspection_numbers_visible = false
	combat_numbers_visible = false
	overview_open = false
	autoplay_started = false
	countdown_wave = -1
	countdown_remaining = -1.0
	start_button.tooltip_quiet = false
	purchase_quiet_rect = Rect2()
	breach_remaining = 0.0
	map_view.slot_numbers_remaining = 0.0
	map_view.breach_feedback = {}
	_clear_wave_cues()
	bonus_contexts.assign(["","","","","","","",""])
	bonus_impact_keys.assign(["","","","","","","",""])
	bonus_detail_index = -1
	bonus_view_context = ""
	for scroll in bonus_impact_scrollers: scroll.scroll_vertical = 0
	model.reset()
	map_view.reset_royal_animation()
	meta_run_id = -1;meta_run_earned = 0;meta_retry_remaining = 0.0
	loadout_key = ""
	wave_notice_remaining = 0.0;wave_notice_wave = -1
	run_final_map = true;run_map_index = 0;run_map_rewards.clear()
	summary_tab = 2
	performance_rows.clear()
	report_folder = ""
	report_status.text = ""
	report_status.tooltip_text = ""
	report_button.text = "Exporter le rapport"
	report_button.tooltip_text = "Enregistrer localement les vagues, bonus proposés et décisions de cette partie."
	choosing_faction = true
	speed = COMBAT_SPEEDS[0]
	selected = -1
	map_view.selected = -1
	_update_interface()
	map_view.queue_redraw()
	if campaign_navigation:
		_open_campaign(previous_faction)

func _buy(type: int) -> void:
	if type < 0 or type >= model.available_types().size(): return
	if choosing_faction or pending_slot >= 0 or model.phase == "bonus" or overview_open:
		return
	var purchase_rect: Rect2 = buy_buttons[type].get_global_rect()
	if model.buy(selected, model.available_types()[type]) and purchase_rect.has_point(get_global_mouse_position()):
		purchase_quiet_rect = purchase_rect
	_update_interface()
	map_view.queue_redraw()

func _refresh_purchase_quiet(pointer: Vector2) -> void:
	if purchase_quiet_rect.has_area() and not purchase_quiet_rect.has_point(pointer):
		purchase_quiet_rect = Rect2()
	var quiet: bool = purchase_quiet_rect.has_area()
	sell_button.tooltip_quiet = quiet
	upgrade_button.tooltip_quiet = quiet

func _purchase_hover(type: int, entered: bool) -> void:
	if entered: hovered_purchase = type
	elif hovered_purchase == type: hovered_purchase = -1
	_update_interface()
	map_view.queue_redraw()

func _upgrade_hover(entered: bool) -> void:
	hovered_upgrade = entered
	_update_interface()
	map_view.queue_redraw()

func _upgrade_focus(entered: bool) -> void:
	if entered: purchase_quiet_rect = Rect2()
	focused_upgrade = entered
	_update_interface()
	map_view.queue_redraw()

func _branch_hover(branch: int, entered: bool) -> void:
	if entered: hovered_branch = branch
	elif hovered_branch == branch: hovered_branch = -1
	_update_interface()
	map_view.queue_redraw()

func _branch_focus(branch: int, entered: bool) -> void:
	if entered: focused_branch = branch
	elif focused_branch == branch: focused_branch = -1
	_update_interface()
	map_view.queue_redraw()

func _refresh_upgrade_preview() -> void:
	map_view.upgrade_preview = {}
	if choosing_faction or overview_open or not model.can_build() or selected < 0 or model.defenders[selected].is_empty():
		hovered_upgrade = false; focused_upgrade = false
		hovered_branch = -1; focused_branch = -1
		return
	var branch: int = -1
	if pending_slot >= 0:
		if pending_slot != selected or model.defenders[selected].instance_id != pending_instance: return
		branch = hovered_branch if hovered_branch >= 0 else focused_branch
		if branch < 0: return
	elif (not hovered_upgrade or purchase_quiet_rect.has_area()) and not focused_upgrade: return
	var future: Dictionary = model.upgrade_preview_stats(selected,branch)
	if future.is_empty(): return
	map_view.upgrade_preview = future
	var candidate: Dictionary = model.defenders[selected].duplicate(true)
	candidate.level += 1
	if candidate.level == 4: candidate.branch = branch
	map_view.preview_synergy_unit = candidate
	if pending_slot >= 0: return # La fenêtre compare déjà les deux branches.
	var current: Dictionary = model.get_stats(selected)
	title_label.text = "APERÇU NIVEAU %d · %s" % [model.defenders[selected].level+1,current.name.to_upper()]
	# Gains et reculs en pastilles (v0.296, maquette de Codex acceptée par le porteur le 4 décembre 2026) : vue simple, ce qui change puis le prix ;
	# vue chiffrée, toutes les valeurs, la limite de cibles et le rayon, puis l'effet détaillé.
	var upgraded_type: int = model.defenders[selected].type
	if inspection_numbers_visible:
		_show_details(_effect_text(future,upgraded_type),_comparison_chips(current,future,upgraded_type,true),true,7.0)
	else:
		var price: String = "Prix : %d or" % model.upgrade_cost(selected)
		if model.gold >= model.upgrade_cost(selected): price += " · Or restant : %d" % (model.gold-model.upgrade_cost(selected))
		_show_details(price,_comparison_chips(current,future,upgraded_type,false),true,7.0)
	var error: String = model.upgrade_error(selected)
	hint_label.text = error # le prix est sur le bouton, la portée prévue sur le plateau
	hint_label.tooltip_text = _preview_synergy_tooltip(selected,candidate)

func _purchase_focus(type: int, entered: bool) -> void:
	if entered: focused_purchase = type
	elif focused_purchase == type: focused_purchase = -1
	_update_interface()
	map_view.queue_redraw()

func _refresh_purchase_preview() -> void:
	map_view.purchase_preview = {}
	if choosing_faction or pending_slot >= 0 or overview_open or not model.can_build() or selected < 0 or not model.defenders[selected].is_empty():
		hovered_purchase = -1
		focused_purchase = -1
		return
	var offer: int = hovered_purchase if hovered_purchase >= 0 else focused_purchase
	if offer < 0 or offer >= model.available_types().size(): return
	var type: int = model.available_types()[offer]
	map_view.purchase_preview = model.purchase_preview_stats(selected, type)
	var stats: Dictionary = map_view.purchase_preview
	if stats.is_empty(): return
	stats["type"] = type # Métadonnée de rendu pour la silhouette avant achat.
	var candidate: Dictionary = {"type":type,"level":1,"branch":-1}
	map_view.preview_synergy_unit = candidate
	title_label.text = "APERÇU AVANT ACHAT · %s · NIVEAU 1" % stats.name.to_upper()
	var error: String = model.purchase_error(selected, type)
	# Valeurs prévues en pastilles, prix compris (v0.296, maquette de Codex acceptée par le porteur le 4 décembre 2026) : la pièce se barre seulement si l'or manque.
	var chips: Array = _stat_chips(stats,type)
	var cost: int = model.purchase_cost(type)
	chips.append(_chip("or_16","%d or" % cost,"Prix : %d or" % cost+(" · Or insuffisant" if error == "Or insuffisant." else ""),0,error == "Or insuffisant."))
	if inspection_numbers_visible: _show_details(_recruit_effect(stats,type),chips,true)
	else: _show_details(_recruit_role(type),chips)
	hint_label.text = "Synergies prévues : %d" % stats.synergies.size() if error.is_empty() else error
	hint_label.tooltip_text = _preview_synergy_tooltip(selected,candidate)
	if model.routes.size() >= 2:
		var coverage := map_view.entry_coverage_percentages(model.slots[selected],stats.range)
		var entries: Array[String] = []
		for index in range(coverage.size()): entries.append("Entrée %d : %d %%" % [index+1,coverage[index]])
		var route_hint := "Trajet à portée · " + " · ".join(entries)
		hint_label.tooltip_text += "\n"+route_hint
		if error.is_empty(): hint_label.text = route_hint

func _sell() -> void:
	if pending_slot >= 0 or overview_open:
		return
	model.sell(selected)
	_update_interface()
	map_view.queue_redraw()

func _toggle_combat_numbers() -> void:
	if _selection_blocked(): return
	combat_numbers_visible = not combat_numbers_visible
	_update_interface()

## Hauteur réservée sous le nom d'une recrue pour la pièce, le prix et les losanges (v0.295).
const OFFER_ROW: float = 20.0
## État de la ligne du prix selon la cause de refus du modèle, dans son ordre de priorité (v0.295, maquette de Codex) :
## limite d'exemplaires, puis or insuffisant ; toute autre cause (achats suspendus pendant la vague, emplacement à choisir, fenêtre ouverte) atténue tout.
func _offer_state(error: String, modal: bool) -> String:
	if modal: return "idle"
	match error:
		"": return "ready"
		"Une seule unité héroïque par mission.","Deux exemplaires de ce type sont déjà déployés.": return "limit"
		"Or insuffisant.": return "poor"
	return "idle"

## Nom de recrue coupé en deux lignes au plus près du milieu quand il dépasse son bouton (v0.292).
func _fit_caption(text: String, room: float, font_size: int) -> String:
	var font: Font = buy_buttons[0].get_theme_font("font")
	if font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x <= room: return text
	var best: int = -1
	for index in range(text.length()):
		if text[index] in [" ","-"] and (best < 0 or absi(index-text.length()/2) < absi(best-text.length()/2)): best = index
	if best < 0: return text
	# Un trait d'union reste en fin de première ligne (v0.295 : « Éclaireur-observateur » élargissait son bouton quand cinq recrues étaient proposées).
	return text.left(best+1)+"\n"+text.substr(best+1) if text[best] == "-" else text.left(best)+"\n"+text.substr(best+1)

func _combat_numbers_text() -> String:
	var numbers: String = "Apparus : %d / %d\nÉliminés : %d · Passés : %d\nEn chemin : %d" % [model.spawned+model.extra_enemies,model.planned_enemies(),model.killed,model.escaped,model.enemies.size()]
	var entries: Array[String] = []
	for route in model.routes: entries.append(str(model.wave_arrivals_by_route.get(route.id,0)))
	return numbers if entries.size() < 2 else numbers+"\nPassés par entrée : "+" / ".join(entries)

## Libellé et valeur du compteur d'ennemis (v0.295) : rien avant la vague, les ennemis restants pendant le combat, puis les éliminés sur l'effectif prévu.
func _combat_tally_parts() -> Array[String]:
	if model.phase == "preparation": return []
	if model.active: return ["Ennemis restants",str(maxi(0,model.planned_enemies()-model.killed-model.escaped))]
	return ["Éliminés","%d / %d" % [model.killed,model.planned_enemies()]]

const COUNTER_CENTERS: Array[int] = [34,74,104] # milieu des lignes forteresse, or et ennemis dans le panneau
const COUNTER_ICONS: Array[String] = ["forteresse_24","or_24","ennemis_24"]
const COUNTER_CAPTIONS: Array[String] = ["Forteresse","Or de combat",""]
const COUNTER_CAPTION_COLORS: Array[Color] = [Color("d4d7bd"),Color("cdb47e"),Color("b8c9bc")]
const COUNTER_SIZES: Array[int] = [21,16,16] # corps de référence des valeurs
const COUNTER_RIGHT: float = 256.0 # bord droit de la jauge de la forteresse
const COUNTER_GAP: float = 8.0 # écart minimal entre libellé et valeur

## Valeur d'un compteur, alignée à droite ; sa zone couvre toute la ligne, comme le survol d'avant la v0.295.
func _counter_value(parent: Control, row: int, color: Color) -> Label:
	var value: Label = _label(parent,"",Vector2(22,COUNTER_CENTERS[row]-(15 if row == 0 else 12)),Vector2(COUNTER_RIGHT-22,30 if row == 0 else 24),COUNTER_SIZES[row],color)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return value

## Police de la valeur réduite si un nombre exceptionnel la rapprocherait trop de son libellé.
func _fit_counter(row: int, value: Label) -> void:
	var font: Font = value.get_theme_font("font")
	var caption: Label = counter_captions[row]
	var room: float = COUNTER_RIGHT-caption.position.x-font.get_string_size(caption.text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x-COUNTER_GAP
	var size: int = COUNTER_SIZES[row]
	while size > 10 and font.get_string_size(value.text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x > room: size -= 1
	if value.get_theme_font_size("font_size") != size: value.add_theme_font_size_override("font_size",size)

## Une seule ligne (v0.291) : avant la vague, l'effectif se lit dans la prévision. Forme rédigée, pour les relevés de contrôle.
func _combat_tally_text() -> String:
	if model.phase == "preparation": return ""
	return "Ennemis restants : %d" % maxi(0,model.planned_enemies()-model.killed-model.escaped) if model.active else "Éliminés : %d sur %d" % [model.killed,model.planned_enemies()]

func _update_interface() -> void:
	affix_label.text = model.affix_description()
	affix_label.tooltip_text = model.affix_tooltip()
	if not model.recalled_affix.is_empty(): # Affixe rappelé de l'Héroïque (v0.259) : noms courts sur la ligne, règles complètes au survol.
		var recalled_name: String = str(CampaignCatalogue.AFFIX_NAMES.get(str(model.recalled_affix.id),""))
		affix_label.text = ("%s · rappel : %s" % [CampaignCatalogue.AFFIX_NAMES.get(str(model.combat_affix.get("id","")),""),recalled_name]) if not model.combat_affix.is_empty() else "Rappel : " + model.describe_affix(model.recalled_affix)
		affix_label.tooltip_text = (model.affix_tooltip()+"\n\n" if not model.combat_affix.is_empty() else "")+"Rappel d'un biome déjà traversé, %s : " % ("permanent" if CampaignCatalogue.Recalls.permanent_affix(str(model.recalled_affix.id)) else "décalé de %d s" % int(CampaignCatalogue.Recalls.AFFIX_OFFSET))+model.affix_rule(model.recalled_affix) # Vents contraires permanents (v0.299)
		if model.active_recalled_affix().is_empty(): # Sceau des anciens (v0.260)
			affix_label.text += " (scellé)"
			affix_label.tooltip_text += "\nSceau des anciens : cet affixe rappelé n'a plus d'effet."
	affix_label.visible = not choosing_faction and not (model.combat_affix.is_empty() and model.recalled_affix.is_empty())
	_refresh_affix_cards()
	_refresh_affix_icons()
	_refresh_loadout_label()
	_refresh_home_progress()
	_refresh_purchase_quiet(get_global_mouse_position())
	_sync_countdown()
	guidance_label.text = _guidance_text()
	map_view.preview_synergy_unit = {}
	var modal: bool = meta_menu.visible or shop_menu.visible or choosing_faction or pending_slot >= 0 or overview_open or summary_open or shop_pick_open or model.phase == "bonus"
	if shop_pick_open and not _shop_pick_available(): shop_pick_open = false
	shop_pick_panel.visible = shop_pick_open
	if shop_pick_open: _refresh_shop_pick()
	shop_pick_button.visible = _shop_pick_available() and not modal
	campaign_menu.set_overlay_blocked(meta_menu.visible or shop_menu.visible or not campaign_menu.visible)
	for control in faction_buttons+meta_buttons:
		control.focus_mode = Control.FOCUS_NONE if meta_menu.visible or campaign_menu.visible else Control.FOCUS_ALL
	if meta_profile != null:
		meta_profile.shop_locked = not choosing_faction and not _run_finished()
		var pending: int = MetaProfile.resource_total(_cleared_wave_count())+_previous_map_rewards()
		meta_progress_label.text = "PO en attente : %d" % pending if not _run_finished() else "Progression : sauvegarde à vérifier" if not meta_profile.error.is_empty() else "Progression : +%d PO %s" % [meta_run_earned,"Alliance" if model.faction == 0 else "Horde"]
		meta_progress_label.tooltip_text = "PO persistantes versées au résultat de cette partie. Elles sont distinctes de l’or de combat, utilisé pour recruter et améliorer vos défenseurs." if not _run_finished() else meta_profile.error if not meta_profile.error.is_empty() else "PO de cette faction enregistrées et conservées après fermeture du jeu."
		if not mission_definition.is_empty():
			var mission_info: Dictionary = _meta_reward_summary()
			meta_progress_label.text = "Gains : %s" % CampaignCatalogue.reward_text(int(mission_info.saved),int(mission_info.xp_earned)) if mission_info.ready else "Première victoire : %s" % CampaignCatalogue.reward_text(int(mission_info.expected),int(mission_info.xp_expected),false)
			meta_progress_label.tooltip_text = "PO et XP versées uniquement à la première victoire de cette mission pour cette faction. Rejouer ou perdre ne donne pas cette récompense. Les points de talent se débloquent par l’XP."
		meta_progress_label.mouse_filter = Control.MOUSE_FILTER_STOP
	if summary_open: _update_meta_summary()
	for control in [start_button,speed_button,reset_button,sell_button,upgrade_button,bonus_summary_button,summary_button,inspection_numbers_button,combat_numbers_button]+buy_buttons:
		control.set("tooltip_blocked",modal)
		control.focus_mode = Control.FOCUS_NONE if modal else Control.FOCUS_ALL
		if modal and control.has_focus(): control.release_focus()
	var terminal: bool = model.phase in ["victory","defeat"]
	summary_button.visible = terminal
	summary_button.disabled = modal
	summary_panel.visible = summary_open
	reset_button.size.x = 112 if terminal else 234
	reset_button.text = "Parcours" if terminal and campaign_navigation else "Rejouer"
	combat_numbers_button.disabled = modal
	combat_numbers_button.text = "Réduire les détails" if combat_numbers_visible else "Chiffres du combat"
	time_label.visible = combat_numbers_visible
	# Protections restantes (v0.308, maquette e6bbb2a5) : celles de la vague en cours, ou de la suivante entre deux vagues ; rien hors du plateau.
	var protections_shown: bool = not (choosing_faction or overview_open or summary_open or pending_slot >= 0) and model.phase in ["preparation","combat","finished"]
	protection_rows.refresh(GateCues.protection_state(model) if protections_shown else [],combat_numbers_visible)
	fortress_bar.max_value = model.max_hp
	fortress_bar.value = model.fortress_hp
	var fortress_condition: int = MapView.fortress_condition(model.fortress_hp,model.max_hp)
	fortress_fill.bg_color = Color("c58272") if fortress_condition >= 2 else Color("d0b874") if fortress_condition == 1 else Color("a1ba75")
	hp_label.text = "%d / %d PV" % [model.fortress_hp,model.max_hp]
	_fit_counter(0,hp_label)
	hp_label.add_theme_color_override("font_color",Color("ef9b89") if breach_remaining > 0.0 else Color("e2d5ad"))
	gold_label.text = str(model.gold)
	_fit_counter(1,gold_label)
	gold_label.tooltip_text = "Or temporaire de cette partie : recrutement, améliorations et ventes de défenseurs. Il est distinct des PO persistantes de votre faction."
	gold_label.mouse_filter = Control.MOUSE_FILTER_STOP
	faction_panel.visible = choosing_faction
	faction_label.text = "CHOIX DE FACTION" if choosing_faction else ("ALLIANCE" if model.faction == 0 else "HORDE") + "  /  VAGUE %d SUR 10" % model.wave
	specialisation_panel.visible = pending_slot >= 0
	start_button.disabled = modal or model.phase not in ["preparation","finished"]
	start_button.text = "Lancer la vague %d" % (model.wave+1 if model.phase == "finished" else model.wave) if model.phase in ["preparation","finished"] else "Combat en cours" if model.active else "Partie gagnée" if model.phase == "victory" else "Choisissez un bonus" if model.phase == "bonus" else "Partie terminée"
	if countdown_remaining >= 0.0:
		start_button.text = "En pause · %d s" % ceili(countdown_remaining) if _countdown_paused() else "Vague %d dans %d s" % [model.wave+1,ceili(countdown_remaining)]
	countdown_bar.visible = countdown_remaining >= 0.0
	countdown_bar.value = maxf(0.0,countdown_remaining)
	countdown_fill.bg_color = Color("77968e") if _countdown_paused() else Color("e49a7b") if countdown_remaining <= WAVE_COUNTDOWN_NOTICE_SECONDS else Color("d0b874")
	var preview_wave: int = mini(10, model.wave+1 if model.phase == "finished" else model.wave)
	var preview: Array[String] = []
	for group in Model.Campaign.groups_for(preview_wave,model.wave_set_id,model.extra_groups()):
		preview.append("%d %s · %s" % [group[1],Model.Enemies.for_profile(group[0],model.faction).name,"ennemi unique" if group[1] == 1 else "intervalle %s s" % _number(group[2])])
	start_button.tooltip_text = "Vague %d\n%s\n4 s entre la dernière apparition d’un groupe et la première du suivant.\nHoraires et intervalles en secondes de jeu ; divisés par 1,5 en ×1,5, par 2 en ×2 et par 10 en ×10 debug." % [preview_wave,"\n".join(preview)]
	if countdown_remaining >= 0.0:
		start_button.tooltip_text += "\nDépart automatique après le décompte. Cliquez pour lancer maintenant."
	speed_button.text = "Vitesse ×%s%s" % [_number(speed)," · debug" if speed == 10.0 else ""]
	speed_button.disabled = modal
	speed_icon.texture = SPEED_ICONS.get(speed,SPEED_ICONS[COMBAT_SPEEDS[0]])
	speed_icon.modulate.a = 0.42 if modal else 1.0
	speed_button.tooltip_text = "Alterner entre ×1,5, ×2 et ×10 (débogage temporaire).\nSeul le combat accélère ; les 30 secondes de préparation restent inchangées."
	reset_button.disabled = not _run_finished() or modal
	reset_button.visible = _run_finished()
	reset_button.tooltip_text = "Retour au parcours après le résultat de la mission. Vos PO, XP et talents sont conservés." if campaign_navigation else "Retour à l’accueil uniquement après la victoire finale ou la défaite. Vos PO et vos talents permanents sont conservés."
	match model.phase:
		"victory": status_label.text = "VICTOIRE · Dix vagues\nLa forteresse a survécu" if _run_finished() else "Carte terminée\nLa partie continue"
		"defeat": status_label.text = "Forteresse détruite"
		_: status_label.text = ""
	bonus_summary_button.text = "Bonus acquis · %d/%d" % [model.bonuses.size(),model.max_bonuses()]
	bonus_summary_button.disabled = modal
	_update_bonus_panel()
	var tally: Array[String] = _combat_tally_parts()
	counter_captions[2].text = "" if tally.is_empty() else tally[0]
	tally_label.text = "" if tally.is_empty() else tally[1]
	counter_icons[2].visible = not tally.is_empty()
	_fit_counter(2,tally_label)
	numbers_label.text = _combat_numbers_text() if combat_numbers_visible else ""
	tally_label.tooltip_text = "" if tally_label.text.is_empty() else "Les ennemis restants comprennent ceux sur la route et ceux qui ne sont pas encore apparus.\nLes ennemis ayant atteint la forteresse sont comptés pour cette vague."
	tally_label.mouse_filter = Control.MOUSE_FILTER_STOP
	time_label.text = ("Temps de combat : %.1f s" % (model.completed_time+model.elapsed)).replace(".", ",")
	hint_label.text = ""
	var occupied: bool = selected >= 0 and not model.defenders[selected].is_empty()
	_update_veteran_panel(occupied)
	inspection_numbers_button.visible = selected >= 0
	inspection_numbers_button.disabled = modal
	inspection_numbers_button.text = "Vue simplifiée" if inspection_numbers_visible else "Voir les chiffres"
	details_top = 36.0 if not occupied else 41.0 # boutons de recrue plus hauts que ceux de la fiche
	sell_button.visible = occupied
	sell_button.disabled = modal or not model.can_build()
	upgrade_button.visible = occupied
	var recruit_options := 0
	var missing_recruit_gold := 0
	for type in range(buy_buttons.size()):
		var button: Button = buy_buttons[type]
		if type >= model.available_types().size():
			button.hide();button.disabled = true;button.focus_mode = Control.FOCUS_NONE;continue
		button.focus_mode = Control.FOCUS_NONE if modal else Control.FOCUS_ALL
		var offers: int = model.available_types().size()
		var four: bool = offers >= 4
		var actual_type: int = model.available_types()[type]
		var offer: Dictionary = Model.ROSTER[actual_type]
		var limit: int = 1 if Model.Shop.is_heroic_unit(actual_type) else Model.MAX_COPIES
		var margin: float = 44.0 if offers == 5 else 54.0
		var width: float = 168.0 if offers == 5 else 211.5 if four else 278.0
		if button.get_theme_stylebox("normal").content_margin_left != margin: # appelé à chaque image : ne rien invalider sans changement
			for state in ["normal","hover","pressed","disabled"]:
				button.get_theme_stylebox(state).content_margin_left = margin
				button.get_theme_stylebox(state).content_margin_bottom = OFFER_ROW # le nom au-dessus de la ligne du prix (v0.295)
				button.get_theme_stylebox(state).content_margin_top = 0.0 # un nom sur deux lignes tient encore
		var font_size: int = 12 if offers == 5 else 13 if four else 14
		var caption: String = _fit_caption(str(offer.get("short_name",offer.name)),width-margin-6.0,font_size)
		if caption.contains("\n"): font_size = 11
		if button.get_theme_font_size("font_size") != font_size: button.add_theme_font_size_override("font_size",font_size)
		button.text = caption
		button.position = Vector2(24+type*(177.0 if offers == 5 else 221.5 if four else 294),92)
		button.size = Vector2(width,52)
		button.visible = not occupied
		buy_portraits[type].position = Vector2(2 if offers == 5 else 5,4)
		buy_portraits[type].size.x = 36 if offers == 5 else 42
		Portraits.show_unit(buy_portraits[type],actual_type)
		var purchase_error: String = model.purchase_error(selected, actual_type)
		buy_offers[type].show_offer(Vector2(width,52),margin,model.purchase_cost(actual_type),model.count_type(actual_type),limit,_offer_state(purchase_error,modal),button.get_theme_font("font"),font_size)
		button.tooltip_text = _recruit_tooltip(actual_type,purchase_error)
		button.disabled = modal or not purchase_error.is_empty()
		buy_portraits[type].faded = button.disabled
		if button.visible and not button.disabled:
			recruit_options += 1
		elif purchase_error == "Or insuffisant.":
			var missing: int = model.purchase_cost(actual_type)-model.gold
			missing_recruit_gold = missing if missing_recruit_gold == 0 else mini(missing_recruit_gold,missing)
	if selected < 0:
		title_label.text = "CONSTRUIRE · " + ("ALLIANCE" if model.faction == 0 else "HORDE")
		_show_details("Choisissez un emplacement sur la carte, à la souris ou avec les touches 1 à %d." % model.slots.size())
	elif occupied:
		var defender: Dictionary = model.defenders[selected]
		var stats: Dictionary = model.get_stats(selected)
		title_label.text = "%s · NIVEAU %d" % [stats.name.to_upper(), defender.level]
		if defender.level == 4:
			title_label.text += " · " + stats.branch_name
		# Caractéristiques en pastilles (v0.296, maquette de Codex acceptée par le porteur le 4 décembre 2026) : sous le rôle en vue simple ;
		# en vue chiffrée, au-dessus de l'effet détaillé, avec l'or investi à la fin.
		var chips: Array = _stat_chips(stats,defender.type)
		if inspection_numbers_visible:
			chips.append(_chip("or_16","%d or investis" % defender.paid,"Or investi dans ce défenseur : %d or" % defender.paid))
			_show_details(_effect_text(stats,defender.type),chips,true)
		else: _show_details(_specialisation_pitch(defender.type,defender.branch) if defender.level == 4 else _recruit_role(defender.type),chips)
		upgrade_button.text = "Niveau maximum" if defender.level == 4 else "Spécialisation · %d or" % model.upgrade_cost(selected) if defender.level == 3 else "Niveau %d · %d or" % [defender.level + 1, model.upgrade_cost(selected)]
		var improvement_error: String = model.upgrade_error(selected, 0 if defender.level == 3 else -1)
		upgrade_button.tooltip_text = _upgrade_tooltip(selected,improvement_error)
		upgrade_button.disabled = modal or not improvement_error.is_empty()
		sell_button.text = "Vendre · %d or" % model.refund(selected)
		sell_button.tooltip_text = "Vous récupérez %d or sur les %d or investis.\nPerte à la vente : %d or.\nOr disponible après vente : %d.\nLe défenseur est retiré de cet emplacement." % [model.refund(selected),defender.paid,defender.paid-model.refund(selected),model.gold+model.refund(selected)]
		if not model.can_build(): sell_button.tooltip_text += "\nVente possible uniquement entre les vagues."
	else:
		title_label.text = "EMPLACEMENT LIBRE"
		_show_details("Un défenseur par emplacement.") # les losanges des recrues montrent leur limite (v0.295, maquette de Codex)
	if selected >= 0 and not occupied and model.can_build() and not modal:
		if recruit_options > 0:
			hint_label.text = "Achat possible · Survolez une recrue pour voir sa portée." if recruit_options == 1 else "%d choix d’achat · Survolez une recrue pour voir sa portée." % recruit_options
		elif missing_recruit_gold > 0:
			hint_label.text = "Il manque %d or pour la recrue la moins chère." % missing_recruit_gold
		else:
			hint_label.text = "Limite de recrutement atteinte pour chaque type."
	if occupied:
		var effects: Dictionary = model.get_stats(selected)
		var missing: Dictionary = MapView.missing_proximity(model,selected) # cases marquées d'un maillon sur le plateau (v0.290)
		if not missing.is_empty(): hint_label.text = "Partenaire à recruter · " + " ou ".join(missing.families.map(func(family: int) -> String: return Model.ROSTER[family].name))
		else: hint_label.text = "Synergies actives : %d · Survolez pour les détails" % effects.synergies.size() if not effects.synergies.is_empty() else "Aucune synergie active · Survolez pour voir les associations possibles"
		hint_label.tooltip_text = _synergy_tooltip(selected)
		hint_label.tooltip_text += "\nChemin doré : portions à portée du défenseur sélectionné."
	else:
		hint_label.tooltip_text = ""
	if model.phase in ["victory","defeat"]:
		hint_label.text = "%d éliminés · %d passés · %d or gagnés · Survolez pour les synergies" % [model.total_killed,model.total_escaped,model.total_income] if occupied else "%d éliminés · %d passés · %d or gagnés au combat." % [model.total_killed,model.total_escaped,model.total_income]
	_refresh_mission_totals()
	_refresh_purchase_preview()
	_refresh_upgrade_preview()
	_refresh_synergy_row()
	_update_enemy_inspector()
	_update_wave_forecast()
	_update_boss_status()
	_update_wave_notice()
	_update_pause_badges()
	map_view.top_notice_visible = wave_notice.visible # Le bandeau d'affixe partage la bande du haut avec l'annonce de vague (v0.241).
	_sync_keyboard_focus()

## Consigne de trois lignes, à la première vague d'une partie seulement (v0.291).
func _guidance_text() -> String:
	if choosing_faction or model.wave != 1: return ""
	if model.phase == "preparation": return "Installez votre défense,\npuis lancez la première vague.\nEnsuite : 30 s entre les vagues."
	return "Vos unités attaquent seules.\nInspectez unités et ennemis\nou changez la vitesse." if model.active else ""

func _sync_keyboard_focus() -> void:
	if meta_menu.visible: return
	if syncing_keyboard_focus: return
	var context: String = ""
	var target: Button
	if campaign_menu.visible:
		context = "campaign:%d:%d" % [campaign_menu.faction,campaign_menu.chapter];target = campaign_menu.initial_focus()
	elif choosing_faction:
		context = "faction"; target = faction_buttons[0]
	elif pending_slot >= 0:
		context = "specialisation:%d:%d" % [pending_slot,pending_instance]; target = specialisation_cancel
	elif model.phase == "bonus":
		context = "bonus:%d:%d:%d" % [model.faction,model.wave,bonus_detail_index]
		if bonus_detail_index >= 0: target = bonus_details_back
		elif not model.bonus_offer.is_empty(): target = bonus_buttons[0]
	elif overview_open:
		context = "overview:%d" % bonus_detail_index
		target = bonus_details_back if bonus_detail_index >= 0 else bonus_close
	elif summary_open:
		context = "summary"; target = summary_close
	else:
		target = start_button if not start_button.disabled else bonus_summary_button
	var current: Control = get_viewport().gui_get_focus_owner()
	if context == keyboard_focus_context and current != null and current.is_visible_in_tree() and (not current is BaseButton or not current.disabled): return
	keyboard_focus_context = context
	if target == null or not target.is_visible_in_tree() or target.disabled: return
	syncing_keyboard_focus = true
	target.grab_focus()
	syncing_keyboard_focus = false

func _synergy_gain_text(type: int, rule: Dictionary, side: int) -> String:
	var gains: Array[String] = []
	for i in range(4):
		var gain: float = rule.effects[side][i]
		if gain > 0 and (i != 1 or Model.ROSTER[type].has("secondary_damage")) and (i != 2 or Model.ROSTER[type].has("curse_damage")):
			gains.append("+%s %s" % [_number(gain if i == 3 else gain*100), ["% aux dégâts directs", "% aux dégâts des rebonds" if Model.family(type) == 3 else "% aux dégâts des explosions", "% aux dégâts de malédiction", "de portée"][i]])
	return ", ".join(gains)

func _preview_synergy_tooltip(slot: int, candidate: Dictionary) -> String:
	var type: int = candidate.type
	var lines: Array[String] = ["SYNERGIES PRÉVUES · " + Model.ROSTER[type].name,"Liens bleus pointillés : partenaires après confirmation."]
	var count: int = 0
	for rule in Model.Campaign.PROXIMITY + Model.Campaign.SPECIALISATIONS:
		var side: int = rule.types.find(Model.family(type))
		if side < 0: continue
		var partners: Array[int] = model.synergy_partners(slot,rule,-1,candidate)
		if partners.is_empty(): continue
		count += 1
		var names: Array[String] = []
		for partner in partners: # sans numéro d'emplacement : les liens pointillés montrent lesquels (v0.290)
			var partner_label: String = Model.ROSTER[model.defenders[partner].type].name
			if partner_label not in names: names.append(partner_label)
		lines.append("\n%s avec %s" % ["Spécialisation" if rule.has("branches") else "Proximité"," ; ".join(names)])
		lines.append("Pour cette unité : " + _synergy_gain_text(type,rule,side))
	if count == 0: lines.append("\nAucune synergie avec votre défense actuelle pour ce choix.")
	lines.append("\nLes statistiques de l’aperçu incluent déjà ces effets.\nPlusieurs partenaires ne multiplient pas un même bonus.\nAucun achat ni changement avant confirmation.")
	return "\n".join(lines)

func _family_partner_name(type: int, branch: int = -1) -> String:
	if branch < 0: return Model.Shop.family_label(type)
	var names: Array[String] = [Model.ROSTER[type].name+" · "+Model.stats_for(type,4,branch).branch_name]
	for card in Model.Shop.CARDS:
		if card.family == type: names.append(card.name+" · "+Model.stats_for(card.type,4,branch).branch_name)
	return " / ".join(names)

func _synergy_tooltip(slot: int) -> String:
	var type: int = model.defenders[slot].type
	var descriptions: Array[String] = ["SYNERGIES · " + Model.ROSTER[type].name, "Traits dorés : proximité · Traits bleus : spécialisations"]
	for rule in Model.Campaign.PROXIMITY + Model.Campaign.SPECIALISATIONS:
		var side: int = rule.types.find(Model.family(type))
		if side < 0: continue
		var specialised: bool = rule.has("branches")
		var partner_type: int = rule.types[1-side]
		var partner_name: String = _family_partner_name(partner_type,rule.branches[1-side] if specialised else -1)
		var partners: Array[int] = model.synergy_partners(slot, rule)
		var status: String = "Active avec " + partner_name if not partners.is_empty() else "Inactive · Partenaire requis : " + partner_name
		descriptions.append("\n" + ("Spécialisation · " if specialised else "Proximité · ") + status)
		descriptions.append("Pour cette unité : " + _synergy_gain_text(type,rule,side))
		if specialised:
			descriptions.append("Votre spécialisation requise : " + Model.stats_for(type, 4, rule.branches[side]).branch_name + ".\nAucune limite de distance.")
		else:
			descriptions.append("Partenaire à 5 cases au plus." + ("" if not partners.is_empty() else " Entre les vagues, un maillon marque les cases libres possibles."))
	descriptions.append("\nUn même bonus ne se cumule pas avec plusieurs partenaires.\nLes statistiques affichées incluent déjà les synergies actives.")
	return "\n".join(descriptions)

func _enemy_health_text(enemy: Dictionary) -> String:
	return "PV : "+_enemy_health_value(enemy)

## PV restants sur PV maximum, entiers à toute difficulté (v0.303) : arrondis au plus proche, au moins 1 pour un ennemi vivant. La jauge lit les valeurs brutes.
func _enemy_health_value(enemy: Dictionary) -> String:
	return "%s / %s" % [RunReport.whole_hp(enemy.hp),RunReport.whole_hp(enemy.max_hp)]

func _number(value: float) -> String:
	return ("%.2f" % value).trim_suffix("0").trim_suffix("0").trim_suffix(".").replace(".", ",")

func _upgrade_tooltip(slot: int, error: String) -> String:
	var defender: Dictionary = model.defenders[slot]
	if defender.level >= 4: return "Niveau maximum atteint."
	if not inspection_numbers_visible:
		if not error.is_empty(): return "Amélioration impossible : " + error
		return "Choisissez une spécialisation ; aucun paiement avant confirmation." if defender.level == 3 else ""
	var cost: int = model.upgrade_cost(slot)
	var lines: Array[String] = ["Spécialisation au niveau 4" if defender.level == 3 else "Passage au niveau %d" % (defender.level+1),"Prix : %d or" % cost]
	if model.gold >= cost: lines.append("Or disponible après amélioration : %d." % (model.gold-cost))
	lines.append("Total investi après amélioration : %d or." % (defender.paid+cost))
	if defender.level == 3: lines.append("Choisissez l’une des deux branches. Aucun paiement avant confirmation.")
	if not error.is_empty(): lines.append("Amélioration impossible : " + error)
	return "\n".join(lines)

func _build_bonus_selector(screen: Control) -> void:
	bonus_panel = ColorRect.new()
	bonus_panel.color = Color(0.02,0.04,0.035,0.96)
	bonus_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.add_child(bonus_panel)
	var panel: Panel = _panel(bonus_panel,Rect2(100,166,1080,468))
	bonus_body = panel
	bonus_title = _label(panel,"",Vector2(28,24),Vector2(1024,40),26,Color("e0dbbf"))
	bonus_subtitle = _label(panel,"",Vector2(28,78),Vector2(1024,46),15,Color("aabbb0"))
	bonus_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Huit emplacements : trois offres au choix, jusqu'à sept bonus acquis (quatre choix par partie depuis la v0.232, plus deux choix héroïques en Héroïque depuis la v0.261,
	# trois à partir du chapitre 11 depuis la v0.264).
	heroic_card_style = StyleBoxTexture.new();heroic_card_style.texture = HEROIC_CARD_FRAME;heroic_card_style.set_texture_margin_all(24.0)
	for index in range(BONUS_SLOTS):
		var x: int = 28+index*348
		bonus_cards.append(_panel(panel,Rect2(x,126,328,464)))
		if index == 0: bonus_card_style = bonus_cards[0].get_theme_stylebox("panel")
		var strip := BonusIcons.Strip.new();bonus_cards[-1].add_child(strip);bonus_icon_strips.append(strip) # enfant de la carte : caché avec elle dans le détail
		bonus_names.append(_label(panel,"",Vector2(x,148),Vector2(328,54),18,Color("e0dbbf")))
		bonus_rarity_labels.append(_label(panel,"",Vector2(x+210,130),Vector2(100,18),13,Color("8fb8e8")))
		bonus_rarity_labels[-1].horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		bonus_names[-1].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bonus_effects.append(_label(panel,"",Vector2(x+18,218),Vector2(292,78),25,Color("e6c987")))
		bonus_scopes.append(_label(panel,"",Vector2(x+18,310),Vector2(292,60),16,Color("e0e7db")))
		bonus_notes.append(_label(panel,"",Vector2(x+18,382),Vector2(292,72),14,Color("aabbb0")))
		for label in [bonus_effects[-1],bonus_scopes[-1],bonus_notes[-1]]: label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var audience: Array = []
		for unit in range(Model.Maps.MAX_SLOTS):
			var portrait := Portraits.Portrait.new(Rect2(x+18+34*unit,382,30,32));panel.add_child(portrait);audience.append(portrait)
			portrait.mouse_filter = Control.MOUSE_FILTER_STOP
		bonus_audiences.append(audience)
		bonus_detail_buttons.append(_button(panel,"Voir les détails",Rect2(x+18,468,292,36),_open_bonus_details.bind(index)))
		var state := BonusIcons.StateChip.new(false);panel.add_child(state);state.hide();bonus_states.append(state)
		bonus_descriptions.append(_label(panel,"",Vector2(x,216),Vector2(320,108),16,Color("bbcbbf")))
		bonus_descriptions[-1].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bonus_impact_titles.append(_label(panel,"Avec votre défense actuelle",Vector2(x,318),Vector2(328,24),14,Color("cdb47e")))
		var scroll := ScrollContainer.new()
		scroll.position = Vector2(x,346)
		scroll.size = Vector2(328,168)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		panel.add_child(scroll)
		bonus_impact_scrollers.append(scroll)
		var impact := Label.new()
		impact.custom_minimum_size.x = 302
		impact.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		impact.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		impact.add_theme_font_size_override("font_size",13)
		impact.add_theme_color_override("font_color",Color("bbcbbf"))
		impact.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
		scroll.add_child(impact)
		bonus_impacts.append(impact)
		bonus_buttons.append(_button(panel,"Choisir ce bonus",Rect2(x+18,532,292,48),_choose_bonus.bind(index)))
	bonus_close = _button(panel,"Fermer · Échap",Rect2(442,408,196,36),_close_bonuses)
	bonus_reroll = _button(panel,"Relancer les offres",Rect2(784,26,268,40),_reroll_bonus)
	bonus_details_back = _button(panel,"Retour · Échap",Rect2(28,532,240,48),_close_bonus_details)
	bonus_detail_state = BonusIcons.StateChip.new(true);panel.add_child(bonus_detail_state);bonus_detail_state.hide()
	# Fiche d'une offre (v0.313, maquettes e7e3fd30 et 6abb1d1b de Codex) : sa bande de pictogrammes à côté du titre, le rappel des achats déjà payés.
	bonus_detail_strip = BonusIcons.Strip.new();panel.add_child(bonus_detail_strip);bonus_detail_strip.hide()
	bonus_paid_note = _label(panel,OfferSheet.PAID_NOTE,OfferSheet.PAID_NOTE_RECT.position,OfferSheet.PAID_NOTE_RECT.size,OfferSheet.PAID_NOTE_FONT,OfferSheet.PAID_NOTE_INK)
	bonus_paid_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT;bonus_paid_note.hide()
	# Choix des bonus (v0.306) : réserve de la relance sur son bouton, progression des deux choix, coins de la carte active (dessinés au-dessus des cartes).
	bonus_reroll_mark = ChoiceMarks.RerollMark.new();bonus_reroll.add_child(bonus_reroll_mark)
	bonus_steps = ChoiceMarks.ChoiceSteps.new();panel.add_child(bonus_steps)
	bonus_card_focus = ChoiceMarks.CardFocus.new();panel.add_child(bonus_card_focus)
	pause_badges[1] = MissionMarks.pause_badge(panel,true) # décompte suspendu (v0.321)
	if not get_viewport().gui_focus_changed.is_connected(_bonus_focus_changed): get_viewport().gui_focus_changed.connect(_bonus_focus_changed)

func _show_bonuses() -> void:
	if choosing_faction or pending_slot >= 0 or model.phase == "bonus" or summary_open: return
	overview_open = true
	bonus_detail_index = -1
	_update_interface()

func _close_bonuses() -> void:
	overview_open = false
	bonus_detail_index = -1
	_update_interface()

func _open_bonus_details(index: int) -> void:
	if not bonus_panel.visible: return
	var entries: Array[int] = model.bonus_offer if model.phase == "bonus" else model.bonuses
	if index < 0 or index >= entries.size(): return
	bonus_detail_index = index
	bonus_impact_scrollers[index].scroll_vertical = 0 # l'aperçu repart du haut à chaque ouverture (v0.315, maquette 750bfbf9)
	_update_interface()

func _close_bonus_details() -> void:
	var previous: int = bonus_detail_index
	bonus_detail_index = -1
	_update_interface()
	if previous >= 0 and previous < bonus_detail_buttons.size() and bonus_detail_buttons[previous].is_visible_in_tree():
		bonus_detail_buttons[previous].grab_focus()

## Couleurs des raretés de bonus (habillage fonctionnel de prototype, à confirmer) : rare bleu, épique violet.
const BONUS_RARITY_COLORS: Dictionary = {"rare":Color("8fb8e8"),"epic":Color("d6a6f0"),"heroic":Color("f2a65a")} # héroïque : ambre (v0.260), habillage de prototype

func _reroll_bonus() -> void:
	if model.phase != "bonus" or bonus_detail_index >= 0: return
	if model.reroll_bonus():
		bonus_impact_keys.assign(["","","","","",""])
		_update_interface()

func _choose_bonus(index: int) -> void:
	if model.phase != "bonus" or index < 0 or index >= model.bonus_offer.size(): return
	if bonus_detail_index >= 0 and bonus_detail_index != index: return
	var from_choice: bool = get_viewport().gui_get_focus_owner() in bonus_buttons
	var ordinary: bool = not model.heroic_choice
	var max_before: int = model.max_hp
	var levels_before: Array = model.defenders.map(func(defender: Dictionary) -> int: return 0 if defender.is_empty() else int(defender.level))
	model.choose_bonus(model.bonus_offer[index])
	pending_max_change += model.max_hp-max_before
	# Promotion et Ascension (v0.307, maquette d4392fb3) : défenseurs montés de niveau par le choix (personne n'achète ni ne vend pendant un choix).
	var promoted: Array[int] = []
	for slot in range(levels_before.size()):
		if not model.defenders[slot].is_empty() and int(model.defenders[slot].level) > levels_before[slot]: promoted.append(slot)
	bonus_detail_index = -1
	_update_interface()
	map_view.queue_redraw()
	# Passage au choix héroïque (v0.306, maquette 76ee96d3) : depuis un bouton de choix, le focus va au détail de la première nouvelle carte.
	if from_choice and ordinary and model.heroic_choice and bonus_detail_buttons[0].is_visible_in_tree(): bonus_detail_buttons[0].grab_focus()
	# Maximum de PV (v0.306, maquette a6f23fc6) et anneaux de Promotion (v0.307) : signaux au retour visible sur le plateau, après le dernier panneau de choix.
	_queue_wave_cues({"rings":promoted})

## Signaux de fin de vague (v0.307) : joués dès que le plateau est visible, ou gardés jusqu'à la fermeture du dernier panneau de choix, qui couvre l'écran.
## Ils s'ajoutent alors aux signaux du choix : variation totale du maximum de PV, une pastille par effet, un anneau par défenseur.
func _queue_wave_cues(cues: Dictionary) -> void:
	for key in ["repair","interest","pact"]: pending_wave_cues[key] = int(pending_wave_cues.get(key,0))+int(cues.get(key,0))
	pending_wave_cues.rings = pending_wave_cues.get("rings",[])+cues.get("rings",[])
	if not str(cues.get("blocked","")).is_empty(): pending_wave_cues.blocked = cues.blocked
	if cues.get("last_stand",false): pending_wave_cues.last_stand = true
	if model.phase != "bonus": _play_wave_cues()

func _play_wave_cues() -> void:
	var cues: Dictionary = pending_wave_cues
	pending_wave_cues = {}
	# Pacte de sang (maquette 1884ab7b) : « −1 max » en 14 px ; avec un choix qui change aussi le maximum, la pastille du choix montre la variation totale.
	var max_change: int = pending_max_change+int(cues.get("pact",0))
	if max_change != 0: max_health_badge.start(max_change,hp_label,counter_captions[0],ChoiceMarks.BADGE_FONT if pending_max_change != 0 else WaveCues.PACT_FONT)
	pending_max_change = 0
	# Réparations (maquette 20105d43) : gain effectif, sous la jauge de la forteresse. Intérêts (maquette 9da4013a) : versement, sur la ligne de l'or.
	if int(cues.get("repair",0)) > 0: repair_badge.start(int(cues.repair),map_view.castle_center()+WaveCues.REPAIR_OFFSET)
	if int(cues.get("interest",0)) > 0: interest_badge.start(int(cues.interest),gold_label,counter_captions[1])
	# Forge ardente (maquette 21ce9a4a), Promotion et Ascension (d4392fb3) : anneau sur le badge de niveau de chaque défenseur concerné.
	map_view.ring_levels(cues.rings)
	# Passage bloqué (v0.308, maquette e06c3792) et Dernier souffle (24707134) : près de la porte, à l'écart des pastilles de vol (cdc81dbd).
	# Le Dernier souffle passe avant un blocage de la même mise à jour, et un blocage ne l'interrompt pas.
	var gate: String = "souffle" if cues.get("last_stand",false) else str(cues.get("blocked",""))
	if gate == "souffle" or (not gate.is_empty() and not (gate_mark.visible and gate_mark.kind == "souffle")):
		gate_mark.start(gate,GateCues.mark_place(map_view.castle_center(),map_view.theft_areas()))

func _clear_wave_cues() -> void:
	pending_wave_cues = {}
	pending_max_change = 0
	max_health_badge.finish()
	repair_badge.finish()
	interest_badge.finish()
	gate_mark.finish()
	map_view.level_rings.clear()

## Carte active au clavier (v0.306, maquette 699b8b91) : deux coins sur la carte visible dont « Choisir ce bonus » ou « Voir les détails » a le focus,
## dans les offres comme dans les bonus acquis ; rien pour la relance, le retour, la fermeture ni dans la fiche.
func _refresh_card_focus() -> void:
	if bonus_card_focus == null: return
	var owner: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	var slot: int = -1
	if owner != null and bonus_panel.visible: # dans une fiche, les cartes et leurs boutons sont masqués
		slot = bonus_buttons.find(owner)
		if slot < 0: slot = bonus_detail_buttons.find(owner)
		if slot >= 0 and not bonus_cards[slot].is_visible_in_tree(): slot = -1
	if slot < 0: bonus_card_focus.visible = false
	else: bonus_card_focus.frame(bonus_cards[slot])

func _bonus_focus_changed(_control: Control) -> void:
	_refresh_card_focus()

## Espace insécable avant « % » : le signe ne passe jamais seul à la ligne (v0.291).
static func _tie_percent(text: String) -> String:
	return text.replace(" %","\u00a0%")

var _bonus_label_sizes: Dictionary = {}

## Plus grande taille de police, jusqu'à `base`, pour que le texte de la carte tienne dans `height` (v0.274 : un effet de trois lignes recouvrait les bénéficiaires).
func _fit_bonus_label(label: Label, base: int, height: int) -> void:
	var key: String = "%s|%d|%d|%d" % [label.text,base,int(label.size.x),height]
	if _bonus_label_sizes.has(key):
		label.add_theme_font_size_override("font_size",_bonus_label_sizes[key])
		return
	var size: int = base
	label.add_theme_font_size_override("font_size",size)
	while size > 12 and label.get_line_count()*label.get_line_height() > height:
		size -= 1
		label.add_theme_font_size_override("font_size",size)
	_bonus_label_sizes[key] = size

func _update_bonus_panel() -> void:
	var choosing: bool = model.phase == "bonus"
	bonus_panel.visible = choosing or overview_open
	if not bonus_panel.visible:
		bonus_detail_index = -1
		bonus_view_context = ""
		return
	var entries: Array[int] = model.bonus_offer if choosing else model.bonuses
	var view_context: String = JSON.stringify([choosing,model.faction,model.wave,entries])
	if view_context != bonus_view_context: bonus_detail_index = -1
	bonus_view_context = view_context
	var detailed: bool = bonus_detail_index >= 0 and bonus_detail_index < entries.size()
	bonus_body.position.y = 95 if choosing or detailed else 144
	bonus_body.size.y = 610 if choosing or detailed else 512
	bonus_title.text = Model.Campaign.BONUSES[entries[bonus_detail_index]].name if detailed else ("Choisissez un bonus héroïque" if model.heroic_choice else "Choisissez un bonus") if choosing else "Vos bonus de partie"
	bonus_subtitle.text = "" if detailed else (ChoiceMarks.PAIRED_SUBTITLE if not model.heroic_choice and model.paired_bonus_choice() else "Vague %d terminée · Prenez votre temps. Après le choix : 30 s de préparation.") % model.wave if choosing else "Aucun bonus acquis." if entries.is_empty() else "Actifs jusqu’à la fin de cette partie."
	# Le choix suspend le combat ; recalculer uniquement si une donnée d’aperçu change (éliminations de la partie : Frénésie sanguinaire, v0.317).
	var impact_key: String = JSON.stringify([model.faction,model.wave,model.bonus_offer,model.bonuses,model.defenders,model.gold,model.fortress_hp,model.max_hp,model.synergies_enabled,model.total_killed]) if choosing else ""
	# Quatre bonus acquis : cartes plus étroites pour tenir sur une ligne ; cinq ou six (Héroïque, v0.261) : deux rangées de trois ;
	# sept ou huit (Héroïque, chapitres 11 à 20, v0.264) : deux rangées de quatre cartes étroites ; sinon trois colonnes.
	var two_rows: bool = not choosing and entries.size() > 4
	var four_columns: bool = not choosing and (entries.size() == 4 or entries.size() > 6)
	var columns: int = 4 if four_columns else 3
	var step: int = 262 if four_columns else 348
	var card_width: int = 246 if four_columns else 328
	if two_rows:
		bonus_body.position.y = 95
		bonus_body.size.y = 610
	for index in range(BONUS_SLOTS):
		var x: int = 28+(index%columns if two_rows else index)*step
		var dy: int = (index/columns)*246 if two_rows else 0
		var inner: int = card_width-36
		var listed: bool = index < entries.size() and not detailed
		var selected_detail: bool = detailed and index == bonus_detail_index
		bonus_cards[index].visible = listed
		bonus_cards[index].position = Vector2(x,126+dy)
		bonus_cards[index].size = Vector2(card_width,464 if choosing else 236 if two_rows else 294)
		bonus_names[index].visible = listed
		bonus_names[index].position = Vector2(x+18,(140 if two_rows else 148)+dy)
		bonus_names[index].size = Vector2(inner,56)
		bonus_names[index].add_theme_font_size_override("font_size",17 if four_columns else 20) # cartes étroites : un nom long tient sur une ligne
		var rarity: String = Model.Campaign.bonus_rarity(entries[index]) if index < entries.size() else ""
		# Pictogrammes de l'effet (v0.297, lot 5C de Codex et maquettes acceptées par le porteur le 3 décembre 2026) : dans une offre, une bande de cases
		# de 32 px entre le nom et les chiffres ; dans les bonus acquis, une colonne de 24 px à gauche des chiffres, qui décale l'effet et sa portée.
		var icon_code: String = str(Model.Campaign.BONUSES[entries[index]].code) if index < entries.size() else ""
		var inset: float = 0.0 if choosing or icon_code.is_empty() else BonusIcons.text_inset(icon_code)
		var card_style: StyleBox = heroic_card_style if rarity == "heroic" else bonus_card_style
		if bonus_cards[index].get_theme_stylebox("panel") != card_style: bonus_cards[index].add_theme_stylebox_override("panel",card_style)
		bonus_names[index].add_theme_color_override("font_color",BONUS_RARITY_COLORS.get(rarity,Color("e0dbbf")))
		bonus_rarity_labels[index].visible = listed and rarity in ["rare","epic","heroic"]
		bonus_rarity_labels[index].text = {"rare":"Rare","epic":"Épique","heroic":"Héroïque"}.get(rarity,"")
		bonus_rarity_labels[index].add_theme_color_override("font_color",BONUS_RARITY_COLORS.get(rarity,Color("e0dbbf")))
		bonus_rarity_labels[index].position = Vector2(x+card_width-118,131+dy)
		bonus_effects[index].visible = listed
		bonus_effects[index].position = Vector2(x+18+inset,(230 if choosing else 174 if two_rows else 206)+dy)
		bonus_scopes[index].visible = listed
		bonus_scopes[index].position = Vector2(x+18+inset,(310 if choosing else 232 if two_rows else 274)+dy)
		# Hauteur des chiffres : 74 px sous la bande d'une offre ; jusqu'à 4 px de la portée dans un bonus acquis (maquette de Codex).
		var effect_height: int = 74 if choosing else int(bonus_scopes[index].position.y-bonus_effects[index].position.y)-4
		bonus_effects[index].size = Vector2(inner-inset,effect_height)
		bonus_notes[index].visible = listed and choosing
		var slots: Array[int] = []
		if index < entries.size() and _bonus_concerns_units(entries[index]): slots = _beneficiaries(entries[index])
		# Portée d'un bonus acquis : jusqu'à 3 px des portraits des bénéficiaires, ou du bouton du détail sans portrait.
		var scope_limit: float = float((284 if two_rows else 328)+dy) if not slots.is_empty() else float((326 if two_rows else 368)+dy)
		# État de la Herse, de la Muraille vivante et du Dernier souffle acquis (v0.305) : cadre de 22 px à 5 px au-dessus du bouton de détail ;
		# la portée s'arrête au-dessus du cadre.
		var state: Dictionary = BonusIcons.acquired_state(icon_code,model) if listed and not choosing and icon_code in BonusIcons.STATE_CODES else {}
		bonus_states[index].visible = not state.is_empty()
		if not state.is_empty():
			var state_top: float = float((326 if two_rows else 368)+dy)-BonusIcons.STATE_ABOVE_BUTTON
			bonus_states[index].show_state(icon_code,state)
			bonus_states[index].position = Vector2(x+18,state_top)
			scope_limit = minf(scope_limit,state_top)
		var scope_height: int = 60 if choosing else int(scope_limit-bonus_scopes[index].position.y)-3
		bonus_scopes[index].size = Vector2(inner-inset,scope_height)
		bonus_icon_strips[index].visible = listed
		if listed:
			bonus_icon_strips[index].show_bonus(icon_code,model.faction,choosing)
			bonus_icon_strips[index].position = Vector2(18,59) if choosing else bonus_effects[index].position-Vector2(inset,0)-bonus_cards[index].position
		bonus_notes[index].position = Vector2(x+18,382 if slots.is_empty() else 424)
		bonus_notes[index].size = Vector2(inner,72 if slots.is_empty() else 40)
		_show_bonus_audience(index,slots if listed or (selected_detail and not choosing) else [],Vector2(28,228) if selected_detail else Vector2(x+18,376 if choosing else (284 if two_rows else 328)+dy),Vector2(44,44) if choosing or selected_detail else Vector2(30 if four_columns else 44,34))
		bonus_detail_buttons[index].visible = listed
		bonus_detail_buttons[index].position = Vector2(x+18,468 if choosing else (326 if two_rows else 368)+dy)
		bonus_detail_buttons[index].size.x = inner
		bonus_descriptions[index].visible = selected_detail
		bonus_descriptions[index].position = Vector2(28,82)
		bonus_descriptions[index].size = Vector2(1024,88)
		bonus_descriptions[index].add_theme_font_size_override("font_size",18)
		bonus_impact_titles[index].visible = selected_detail
		bonus_impact_titles[index].position = Vector2(28,202)
		bonus_impact_scrollers[index].visible = selected_detail
		var lowered: float = 40.0 if not choosing and not slots.is_empty() else 0.0 # place des portraits d'un bonus acquis
		bonus_impact_scrollers[index].position = Vector2(28,240+lowered)
		bonus_impact_scrollers[index].size = Vector2(1024,250-lowered)
		bonus_impacts[index].custom_minimum_size.x = 994
		bonus_impacts[index].add_theme_font_size_override("font_size",15)
		bonus_buttons[index].visible = choosing and (listed or selected_detail)
		bonus_buttons[index].position = Vector2(768,532) if selected_detail else Vector2(x+18,532)
		if index < entries.size():
			var data: Dictionary = Model.Campaign.BONUSES[entries[index]]
			var card: Dictionary = _bonus_card_content(entries[index])
			bonus_names[index].text = data.name
			bonus_effects[index].text = _tie_percent(card.effect)
			# Trésor de guerre (R-42) et Fortune royale (R-59) acquis : l'or reçu au choix, « N or versés » ; la remise garde sa ligne (v0.305).
			var paid: int = Model.bonus_gold_change(entries[index])
			if not choosing and paid > 0:
				var effect_lines: PackedStringArray = bonus_effects[index].text.split("\n",false)
				effect_lines[0] = BonusIcons.PAID_GOLD % paid
				bonus_effects[index].text = "\n".join(effect_lines)
			_fit_bonus_label(bonus_effects[index],25 if choosing else 17 if four_columns else 19,effect_height)
			bonus_scopes[index].text = _tie_percent(card.scope)
			# Offres : portée à 16 px comme avant ; bonus acquis : police réduite si la portée ne tient pas au-dessus des portraits (v0.297).
			if choosing: bonus_scopes[index].add_theme_font_size_override("font_size",16)
			else: _fit_bonus_label(bonus_scopes[index],16,scope_height)
			bonus_notes[index].text = _tie_percent(card.note if not slots.is_empty() else _bonus_audience_text(entries[index])+"\n"+card.note)
			bonus_descriptions[index].text = _tie_percent(Model.Campaign.bonus_description(entries[index],model.faction))
			if choosing and bonus_impact_keys[index] != impact_key:
				var impact_text: String = _tie_percent(_bonus_impact_text(entries[index]))
				var context: String = "%d:%d:%d" % [model.faction,model.wave,entries[index]]
				if bonus_impacts[index].text != impact_text or bonus_contexts[index] != context:
					bonus_impacts[index].text = impact_text
					bonus_impact_scrollers[index].scroll_vertical = 0
					bonus_contexts[index] = context
				# Encarts de forteresse et d'économie (v0.314) et aperçus sur la miniature (v0.315) : valeurs lues sur les règles du modèle, sans rien changer.
				_set_offer_sheet(index,OfferSheet.build(impact_preview,impact_units,impact_text,OfferCartouches.facts(entries[index],model)))
				bonus_impact_keys[index] = impact_key
			elif not choosing:
				_set_offer_sheet(index,{})
				bonus_impacts[index].text = _tie_percent(card.scope+"\n\n"+("" if not slots.is_empty() else _bonus_audience_text(entries[index])+"\n")+card.note)
		# Zone d'aperçu d'une offre : titre propre aux prix et à l'or de combat (v0.313), aux encarts de forteresse et d'économie (v0.314) et aux aperçus sur la miniature (v0.315).
		bonus_impact_titles[index].text = (bonus_sheet_titles[index] if not bonus_sheet_titles[index].is_empty() else "Avec votre défense actuelle") if choosing else "Bénéficiaires"
	# Fiche d'une offre (v0.313, maquettes e7e3fd30 et 6abb1d1b) : la bande de pictogrammes de sa carte à côté du titre ; au-dessus des prix, le rappel des achats déjà payés.
	var offer_detail: bool = detailed and choosing
	bonus_detail_strip.visible = offer_detail
	if offer_detail:
		bonus_detail_strip.show_bonus(str(Model.Campaign.BONUSES[entries[bonus_detail_index]].code),model.faction,true)
		bonus_detail_strip.position = OfferSheet.strip_position(bonus_title)
	bonus_paid_note.visible = offer_detail and bonus_sheet_notes[bonus_detail_index]
	# Fiche d'un bonus acquis à repère : le même état, à 16 px après le titre (v0.305).
	var detail_code: String = str(Model.Campaign.BONUSES[entries[bonus_detail_index]].code) if detailed and not choosing else ""
	bonus_detail_state.visible = detail_code in BonusIcons.STATE_CODES
	if bonus_detail_state.visible:
		bonus_detail_state.show_state(detail_code,BonusIcons.acquired_state(detail_code,model))
		var title_width: float = bonus_title.get_theme_font("font").get_string_size(bonus_title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,bonus_title.get_theme_font_size("font_size")).x
		bonus_detail_state.position = bonus_title.position+Vector2(ceilf(title_width)+BonusIcons.STATE_TITLE_GAP,BonusIcons.STATE_TITLE_DROP)
	bonus_close.visible = not choosing and not detailed
	bonus_close.position = Vector2(784,26) if two_rows else Vector2(442,452)
	bonus_details_back.visible = detailed
	var rerolls: int = model.rerolls_available()
	bonus_reroll.visible = choosing and not detailed and model.rules_v232 and model.rules_v233
	bonus_reroll.disabled = rerolls <= 0
	# Relance (v0.306, maquette c482e5ce) : libellé court, flèche et réserve de la partie ; même infobulle pour les offres ordinaires et héroïques.
	bonus_reroll.text = ChoiceMarks.REROLL_READY if rerolls > 0 else ChoiceMarks.REROLL_USED
	bonus_reroll.tooltip_text = ChoiceMarks.REROLL_TOOLTIP if rerolls > 0 else ChoiceMarks.REROLL_USED_TOOLTIP
	bonus_reroll_mark.show_left(rerolls)
	# Deux choix (v0.306, maquette f2877db1) : progression à côté du titre, dans la liste des offres seulement.
	bonus_steps.visible = choosing and not detailed and model.paired_bonus_choice()
	if bonus_steps.visible:
		bonus_steps.position = ChoiceMarks.steps_position(bonus_title)
		bonus_steps.show_step(model.heroic_choice)
	_refresh_card_focus()

## Bonus qui changent les statistiques de défenseurs : leurs bénéficiaires se montrent par des portraits (v0.292).
func _bonus_concerns_units(code: int) -> bool:
	if code < Model.Campaign.LEGACY_BONUS_COUNT: return code not in [8,9,10]
	return str(Model.Campaign.BONUSES[code].audience) in ["units","all","immediate"] and code not in [Model.B_GAMBLE,Model.B_FORTRESS]

## Bénéficiaires d'un bonus, gardés tant que la défense, les bonus et la forteresse ne changent pas : le panneau se redessine à chaque image.
var _beneficiary_key: String = ""
var _beneficiary_cache: Dictionary = {}
func _beneficiaries(code: int) -> Array[int]:
	var parts: Array = [model.faction,model.bonuses,model.bonus_offer,model.wave,model.gold,model.fortress_hp,model.max_hp]
	for unit in model.defenders: parts.append([] if unit.is_empty() else [unit.type,unit.level,unit.get("branch",-1),unit.instance_id,unit.get("kills",0)])
	var key: String = str(parts)
	if key != _beneficiary_key: _beneficiary_key = key;_beneficiary_cache.clear()
	if not _beneficiary_cache.has(code): _beneficiary_cache[code] = model.bonus_beneficiaries(code)
	return _beneficiary_cache[code]

func _show_bonus_audience(index: int, slots: Array, at: Vector2, extent: Vector2) -> void:
	if slots.size() > 6: extent.x = floorf(6.0*(extent.x+4)/slots.size())-4 # une septième et une huitième unité tiennent sur la même ligne
	for rank in range(bonus_audiences[index].size()):
		var portrait = bonus_audiences[index][rank]
		portrait.visible = rank < slots.size()
		if not portrait.visible: continue
		var unit: Dictionary = model.defenders[slots[rank]]
		portrait.position = at+Vector2((extent.x+4)*rank,0);portrait.size = extent
		Portraits.show_unit(portrait,int(unit.type),int(unit.level),int(unit.get("branch",-1)))
		portrait.tooltip_text = "%s · Niveau %d" % [Model.ROSTER[unit.type].name,unit.level]

## Fiche de l'aperçu d'une offre (v0.313) : elle remplace le texte quand elle existe ; l'ancienne est retirée.
func _set_offer_sheet(index: int, built: Dictionary) -> void:
	var sheet: Control = built.get("sheet")
	if bonus_sheets[index] != null:
		bonus_impact_scrollers[index].remove_child(bonus_sheets[index])
		bonus_sheets[index].queue_free()
	bonus_sheets[index] = sheet
	bonus_sheet_titles[index] = str(built.get("title",""))
	bonus_sheet_notes[index] = bool(built.get("note",false))
	if sheet != null: bonus_impact_scrollers[index].add_child(sheet)
	bonus_impacts[index].visible = sheet == null

func _bonus_audience_text(code: int) -> String:
	if code == 8: return "Effet immédiat."
	if code in [9,10]: return "Pour vos prochains achats."
	if code >= Model.Campaign.LEGACY_BONUS_COUNT:
		var kind: String = Model.Campaign.BONUSES[code].audience
		if kind == "purchases": return "Pour vos prochains achats."
		if kind == "fortress": return "Effet sur votre forteresse."
		if kind == "gold": return "Effet sur votre or."
		if kind == "enemies": return "Tous les ennemis de la partie."
		if code in [Model.B_GAMBLE,Model.B_FORTRESS]: return "Effet immédiat sur la forteresse."
		if code in [Model.B_PROMOTION,Model.B_ASCENSION] and code in model.bonuses: return "Effet immédiat, déjà appliqué."
		if kind == "all" and _beneficiaries(code).is_empty(): return "Tous vos défenseurs, selon la cible visée."
	return "Aucun défenseur actuel concerné."

func _bonus_card_content(code: int) -> Dictionary:
	# Versions Horde des bonus faibles (v0.271) : textes de carte propres à la Horde (`horde_card` du catalogue pour les bonus 13 et suivants).
	var horde_v271: bool = model.faction == 1 and model.rules_v271
	if code >= Model.Campaign.LEGACY_BONUS_COUNT:
		var data: Dictionary = Model.Campaign.BONUSES[code]
		if horde_v271 and data.has("horde_card"): return data.horde_card.duplicate()
		return {"effect":data.effect,"scope":data.scope,"note":data.note}
	var alliance: bool = model.faction == 0
	if horde_v271:
		match code:
			3: return {"effect":"Rebonds et explosions\n+30 %, impacts +10 %","scope":"Trolls et gobelins, alternatives incluses.","note":"Malédictions inchangées."}
			7: return {"effect":"Dégâts +20 %","scope":"Défenseurs de niveau 2, 3 ou 4.","note":"Actuels et futurs."}
			8: return {"effect":"+4 PV, puis +1 PV\npar vague gagnée","scope":"Votre forteresse.","note":"Jamais au-delà du maximum."}
			9: return {"effect":"Améliorations −30 %","scope":"Prochaines améliorations et spécialisations.","note":"Achats passés inchangés."}
	match code:
		0: return {"effect":"+10 % à tous les dégâts","scope":"Tous vos défenseurs.","note":"Actuels et futurs."}
		1: return {"effect":"Tirs 8 % plus rapides","scope":"Tous vos défenseurs." if alliance else "Tous sauf les chamans.","note":"Spécialisations incluses."}
		2: return {"effect":"Portée +0,5","scope":"Tous vos défenseurs.","note":"Le cercle d’attaque s’agrandit."}
		3: return {"effect":"Dégâts d’explosion +20 %" if alliance else "Dégâts rebonds et\nexplosions +20 %","scope":"Vos mages." if alliance else "Trolls et gobelins, alternatives incluses.","note":"Tirs directs inchangés."}
		4: return {"effect":"Rayon d’explosion +0,2" if alliance else "Explosions / rebonds\n+0,2 de distance","scope":"Vos mages." if alliance else "Trolls et gobelins, alternatives incluses.","note":"Maximum de cibles inchangé."}
		5: return {"effect":"Dégâts des tirs +15 %","scope":"Tous vos défenseurs.","note":"Explosions inchangées." if alliance else "Rebonds, explosions et malédictions inchangés."}
		6: return {"effect":"Dégâts +15 %","scope":"Défenseurs de niveau 1 ou 2.","note":"Le gain cesse au niveau 3."}
		7: return {"effect":"Dégâts +12 %","scope":"Défenseurs de niveau 3 ou 4.","note":"Actuels et futurs."}
		8: return {"effect":"+4 PV actuels et maximum","scope":"Votre forteresse.","note":"Sans régénération automatique."}
		9: return {"effect":"Améliorations −10 %","scope":"Prochaines améliorations et spécialisations.","note":"Achats passés inchangés."}
		10: return {"effect":"Recrutement −10 %","scope":"Vos prochaines recrues.","note":"Achats passés inchangés."}
		11: return {"effect":"Dégâts +20 %","scope":"Ours, unités lourdes, gardes d’élite et boss.","note":"Priorité des cibles inchangée."}
	return {"effect":"","scope":"","note":""}

## Une valeur changée par un bonus : libellé, valeurs avant et après telles qu'affichées, et sens favorable (intervalle de tir : plus court).
func _impact_change(label: String, before: float, after: float, lower_better: bool = false) -> Dictionary:
	return {"label":label,"before":_number(before),"after":_number(after),"better":after < before if lower_better else after > before}

## Changements de statistiques d'un défenseur pour un bonus (aperçu avant/après), vides s'il n'est pas concerné.
func _bonus_unit_changes(code: int, unit: Dictionary) -> Array[Dictionary]:
	var changes: Array[Dictionary] = []
	var labels: Dictionary = {"damage":"Dégâts directs","secondary_damage":"Rebonds" if Model.family(unit.type) == 3 else "Explosion","curse_damage":"Malédiction","interval":"Intervalle (s)","range":"Portée","radius":"Distance de rebond" if Model.family(unit.type) == 3 else "Rayon d’explosion","secondary_cap":"Cibles secondaires","mark_bonus":"Marque","loot_bonus":"Pillage","volatile_damage":"Charge volatile","slow_seconds":"Ralentissement (s)"}
	for field in labels:
		if not unit.before.has(field) or not unit.after.has(field): continue
		if not is_equal_approx(float(unit.before[field]),float(unit.after[field])):
			changes.append(_impact_change(labels[field],float(unit.before[field]),float(unit.after[field]),field == "interval"))
	return changes

func _bonus_impact_text(code: int) -> String:
	impact_slots.clear()
	impact_units.clear()
	var preview: Dictionary = model.bonus_preview(code)
	impact_preview = preview
	if preview.is_empty(): return "Ce bonus est déjà actif."
	if code == Model.B_MARKET:
		var market: Array[String] = ["Prochains achats :"]
		for purchase in preview.purchases:
			market.append("%s : %d → %d or" % [Model.ROSTER[purchase.type].get("short_name",Model.ROSTER[purchase.type].name),purchase.before,purchase.after])
		market.append("\nProchaines améliorations :")
		for index in range(3):
			market.append("%s : %d → %d or" % [["Niveau 2","Niveau 3","Spécialisation"][index],preview.upgrades[index].before,preview.upgrades[index].after])
		market.append("Aucun remboursement des achats passés.")
		return "\n".join(market)
	if code == 8:
		return "PV actuels : %d → %d\nPV maximum : %d → %d\n\nEffet immédiat, sans soin automatique ensuite." % [preview.hp_before,preview.hp_after,preview.max_before,preview.max_after]
	var lines: Array[String] = []
	if int(preview.get("gold_after",preview.get("gold_before",0))) != int(preview.get("gold_before",0)):
		lines.append("Or : %d → %d" % [preview.gold_before,preview.gold_after])
	if code in [Model.B_LEVY,Model.B_ROYAL]:
		for purchase in preview.purchases:
			lines.append("%s : %d → %d or" % [Model.ROSTER[purchase.type].get("short_name",Model.ROSTER[purchase.type].name),purchase.before,purchase.after])
		for index in range(3):
			lines.append("%s : %d → %d or" % [["Niveau 2","Niveau 3","Spécialisation"][index],preview.upgrades[index].before,preview.upgrades[index].after])
		lines.append("Aucun remboursement des achats passés.")
		return "\n".join(lines)
	if code in [Model.B_REPAIRS,Model.B_INTEREST,Model.B_GATE,Model.B_LASTSTAND,Model.B_CALTROPS,Model.B_EXECUTE,Model.B_BOUNTY,Model.B_TREASURE]:
		if code != Model.B_TREASURE: lines.append(Model.Campaign.BONUSES[code].description)
		return "\n\n".join(lines)
	if code in [Model.B_GAMBLE,Model.B_FORTRESS,Model.B_BASTION]:
		lines.append("PV actuels : %d → %d\nPV maximum : %d → %d" % [preview.hp_before,preview.hp_after,preview.max_before,preview.max_after])
	if code == 9:
		lines.append("Prochaines améliorations uniquement :")
		for index in range(3):
			lines.append("%s : %d → %d or" % [["Niveau 2","Niveau 3","Spécialisation"][index],preview.upgrades[index].before,preview.upgrades[index].after])
		lines.append("Aucun remboursement des achats passés.")
		return "\n".join(lines)
	if code == 10:
		for purchase in preview.purchases:
			lines.append("%s :\n%d → %d or" % [Model.ROSTER[purchase.type].get("short_name",Model.ROSTER[purchase.type].name),purchase.before,purchase.after])
		lines.append("Prochaines recrues uniquement.")
		return "\n".join(lines)
	if code == 11: lines.append("Cibles uniquement : " + Model.Enemies.robust_names(model.faction) + ".")
	var affected: int = 0
	for unit in preview.units:
		var changes: Array[Dictionary] = []
		if code == 11:
			for component in ["direct","secondary","curse"]:
				if not is_equal_approx(unit.large_before[component],unit.large_after[component]):
					changes.append(_impact_change({"direct":"Dégâts directs","secondary":"Rebonds" if Model.family(unit.type) == 3 else "Explosion","curse":"Malédiction"}[component],unit.large_before[component],unit.large_after[component]))
		else:
			changes = _bonus_unit_changes(code,unit)
		var defender: Dictionary = model.defenders[unit.slot]
		var level: int = int(defender.level)
		var promoted: bool = int(unit.get("level_after",0)) > level
		if promoted: changes.push_front(_impact_change("Niveau",level,int(unit.level_after)))
		if changes.is_empty(): continue
		affected += 1
		impact_slots.append(int(unit.slot))
		var name: String = Model.ROSTER[unit.type].get("short_name",Model.ROSTER[unit.type].name)
		var shown: PackedStringArray = []
		for change in changes: shown.append("%s : %s → %s" % [change.label,change.before,change.after])
		impact_units.append({"slot":int(unit.slot),"type":int(defender.type),"level":level,"branch":int(defender.get("branch",-1)),"name":name,"changes":changes})
		lines.append("%s\n%s" % [name,"\n".join(shown)])
	if affected == 0:
		if code >= Model.Campaign.LEGACY_BONUS_COUNT and Model.Campaign.BONUSES[code].audience in ["enemies","fortress","gold"]:
			lines.append(Model.Campaign.BONUSES[code].description)
		elif code >= Model.Campaign.LEGACY_BONUS_COUNT and Model.Campaign.BONUSES[code].audience == "all" and code not in [Model.B_GAMBLE,Model.B_FORTRESS]:
			lines.append("%s\n%s\nS’applique à tous vos défenseurs, selon la cible visée." % [Model.Campaign.BONUSES[code].scope,Model.Campaign.BONUSES[code].note])
		else:
			lines.append("Aucun défenseur actuel concerné.\nPeut servir aux futures recrues selon ses conditions.")
	return "\n\n".join(lines)
