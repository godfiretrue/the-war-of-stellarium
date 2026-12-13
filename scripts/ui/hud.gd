class_name GameHUD
extends CanvasLayer
## Player-facing HUD and the player's map controller.
##
## Owns the two-step order flow (select a province, press March, click a
## neighbour), the recruit buttons, the queued-orders list and the keyboard
## shortcuts. Every rule change still goes through GameState, so the player and
## the bot share one rules path and the player also only queues orders.
##
## Layout lives in scenes/ui/hud.tscn; this script only fills it. All text goes
## through Loc, so changing the language retranslates the HUD in place.

const PLAYER := Balance.PLAYER_FACTION
## Cards grow with their content but never past this share of the screen.
const CARD_MAX_HEIGHT_RATIO := 0.40
const ORDER_ROW_HEIGHT := 40.0
const BATTLE_ROW_HEIGHT := 92.0
const TOAST_HOLD_SECONDS := 2.6

const MENU_SAVE := 0
const MENU_OPTIONS := 1
const MENU_MAIN := 2

var game: GameState
var turn_manager: Node
var map_view: MapView

var selected_province_id: String = ""
var march_origin_id: String = ""
## Last hovered march target, so changing the troop count refreshes the forecast.
var preview_target_id: String = ""
## The roster has more units than the two recruit buttons; this is the shown pair.
var recruit_page: int = 0

var _last_battles: Array = []
var _game_over_winner := -2

var _orders_collapsed := true
var _had_orders := false
var _toast_tween: Tween
var _pulse_tween: Tween
var _pulse_hot := false

@onready var _root: Control = $Root
@onready var _emblem: PanelContainer = $Root/TopBar/TopMargin/TopRow/Emblem
@onready var _faction_dot: ColorRect = $Root/TopBar/TopMargin/TopRow/Emblem/FactionDot
@onready var _faction_name: Label = $Root/TopBar/TopMargin/TopRow/FactionName
@onready var _gold_chip: PanelContainer = $Root/TopBar/TopMargin/TopRow/GoldChip
@onready var _gold_icon: UiIcon = $Root/TopBar/TopMargin/TopRow/GoldChip/GoldBox/GoldIcon
@onready var _gold: Label = $Root/TopBar/TopMargin/TopRow/GoldChip/GoldBox/Gold
@onready var _gold_income: Label = $Root/TopBar/TopMargin/TopRow/GoldChip/GoldBox/GoldIncome
@onready var _manpower_chip: PanelContainer = $Root/TopBar/TopMargin/TopRow/ManpowerChip
@onready var _manpower_icon: UiIcon = $Root/TopBar/TopMargin/TopRow/ManpowerChip/ManpowerBox/ManpowerIcon
@onready var _manpower: Label = $Root/TopBar/TopMargin/TopRow/ManpowerChip/ManpowerBox/Manpower
@onready var _manpower_income: Label = $Root/TopBar/TopMargin/TopRow/ManpowerChip/ManpowerBox/ManpowerIncome
@onready var _resource_chip: PanelContainer = $Root/TopBar/TopMargin/TopRow/ResourceChip
@onready var _resource_icon: UiIcon = $Root/TopBar/TopMargin/TopRow/ResourceChip/ResourceBox/ResourceIcon
@onready var _resource: Label = $Root/TopBar/TopMargin/TopRow/ResourceChip/ResourceBox/Resource
@onready var _resource_income: Label = $Root/TopBar/TopMargin/TopRow/ResourceChip/ResourceBox/ResourceIncome
@onready var _victory_chip: PanelContainer = $Root/TopBar/TopMargin/TopRow/VictoryChip
@onready var _victory_title: Label = $Root/TopBar/TopMargin/TopRow/VictoryChip/VictoryBox/VictoryTitle
@onready var _victory_bar: ProgressBar = $Root/TopBar/TopMargin/TopRow/VictoryChip/VictoryBox/VictoryBar
@onready var _victory_value: Label = $Root/TopBar/TopMargin/TopRow/VictoryChip/VictoryBox/VictoryValue
@onready var _victory_info: Button = $Root/TopBar/TopMargin/TopRow/VictoryChip/VictoryBox/VictoryInfo
@onready var _turn_badge: PanelContainer = $Root/TopBar/TopMargin/TopRow/TurnBadge
@onready var _phase_dot: ColorRect = $Root/TopBar/TopMargin/TopRow/TurnBadge/TurnBox/PhaseDot
@onready var _turn: Label = $Root/TopBar/TopMargin/TopRow/TurnBadge/TurnBox/Turn
@onready var _menu_button: Button = $Root/TopBar/TopMargin/TopRow/MenuButton
@onready var _menu_popup: PopupMenu = $Root/TopBar/MenuPopup
@onready var _bottom_panel: PanelContainer = $Root/BottomPanel
@onready var _accent_bar: ColorRect = $Root/BottomPanel/PanelRow/AccentBar
@onready var _name: Label = $Root/BottomPanel/PanelRow/InfoBox/ProvinceName
@onready var _province_chips: HFlowContainer = $Root/BottomPanel/PanelRow/InfoBox/ProvinceChips
@onready var _meta: Label = $Root/BottomPanel/PanelRow/InfoBox/ProvinceMeta
@onready var _garrison_title: Label = $Root/BottomPanel/PanelRow/GarrisonBox/GarrisonHeader/GarrisonTitle
@onready var _attack_box: HBoxContainer = $Root/BottomPanel/PanelRow/GarrisonBox/GarrisonHeader/AttackBox
@onready var _attack_icon: UiIcon = $Root/BottomPanel/PanelRow/GarrisonBox/GarrisonHeader/AttackBox/AttackIcon
@onready var _attack_label: Label = $Root/BottomPanel/PanelRow/GarrisonBox/GarrisonHeader/AttackBox/AttackLabel
@onready var _attack_value: Label = $Root/BottomPanel/PanelRow/GarrisonBox/GarrisonHeader/AttackBox/AttackValue
@onready var _defense_box: HBoxContainer = $Root/BottomPanel/PanelRow/GarrisonBox/GarrisonHeader/DefenseBox
@onready var _defense_icon: UiIcon = $Root/BottomPanel/PanelRow/GarrisonBox/GarrisonHeader/DefenseBox/DefenseIcon
@onready var _defense_label: Label = $Root/BottomPanel/PanelRow/GarrisonBox/GarrisonHeader/DefenseBox/DefenseLabel
@onready var _defense_value: Label = $Root/BottomPanel/PanelRow/GarrisonBox/GarrisonHeader/DefenseBox/DefenseValue
@onready var _garrison_list: HBoxContainer = $Root/BottomPanel/PanelRow/GarrisonBox/GarrisonList
@onready var _recruit_title: Label = $Root/BottomPanel/PanelRow/ActionsBox/RecruitHeader/RecruitTitle
@onready var _recruit_a: Button = $Root/BottomPanel/PanelRow/ActionsBox/RecruitRow/RecruitA
@onready var _recruit_b: Button = $Root/BottomPanel/PanelRow/ActionsBox/RecruitRow/RecruitB
@onready var _recruit_names: Array[Label] = [
	$Root/BottomPanel/PanelRow/ActionsBox/RecruitRow/RecruitA/Content/Name,
	$Root/BottomPanel/PanelRow/ActionsBox/RecruitRow/RecruitB/Content/Name,
]
@onready var _recruit_gold_icons: Array[UiIcon] = [
	$Root/BottomPanel/PanelRow/ActionsBox/RecruitRow/RecruitA/Content/GoldIcon,
	$Root/BottomPanel/PanelRow/ActionsBox/RecruitRow/RecruitB/Content/GoldIcon,
]
@onready var _recruit_gold_costs: Array[Label] = [
	$Root/BottomPanel/PanelRow/ActionsBox/RecruitRow/RecruitA/Content/GoldCost,
	$Root/BottomPanel/PanelRow/ActionsBox/RecruitRow/RecruitB/Content/GoldCost,
]
@onready var _recruit_mp_icons: Array[UiIcon] = [
	$Root/BottomPanel/PanelRow/ActionsBox/RecruitRow/RecruitA/Content/ManpowerIcon,
	$Root/BottomPanel/PanelRow/ActionsBox/RecruitRow/RecruitB/Content/ManpowerIcon,
]
@onready var _recruit_mp_costs: Array[Label] = [
	$Root/BottomPanel/PanelRow/ActionsBox/RecruitRow/RecruitA/Content/ManpowerCost,
	$Root/BottomPanel/PanelRow/ActionsBox/RecruitRow/RecruitB/Content/ManpowerCost,
]
@onready var _recruit_page: Button = $Root/BottomPanel/PanelRow/ActionsBox/RecruitHeader/RecruitPage
@onready var _march: Button = $Root/BottomPanel/PanelRow/ActionsBox/ActionRow/March
@onready var _ambush: Button = $Root/BottomPanel/PanelRow/ActionsBox/ActionRow/Ambush
@onready var _end_turn: Button = $Root/EndTurnBox/EndTurn
@onready var _end_turn_orders: Label = $Root/EndTurnBox/EndTurnSummary/EndTurnOrders
@onready var _end_turn_gold: Label = $Root/EndTurnBox/EndTurnSummary/EndTurnGold
@onready var _orders_tab: Button = $Root/OrdersTab
@onready var _orders_card: PanelContainer = $Root/OrdersCard
@onready var _orders_title: Label = $Root/OrdersCard/OrdersBox/OrdersHeader/OrdersTitle
@onready var _orders_collapse: Button = $Root/OrdersCard/OrdersBox/OrdersHeader/OrdersCollapse
@onready var _orders_scroll: ScrollContainer = $Root/OrdersCard/OrdersBox/OrdersScrollWrap/OrdersScroll
@onready var _orders_list: VBoxContainer = $Root/OrdersCard/OrdersBox/OrdersScrollWrap/OrdersScroll/OrdersList
@onready var _orders_fade: TextureRect = $Root/OrdersCard/OrdersBox/OrdersScrollWrap/OrdersFade
@onready var _battle_card: PanelContainer = $Root/BattleCard
@onready var _battle_title: Label = $Root/BattleCard/BattleBox/BattleHeader/BattleTitle
@onready var _battle_dismiss: Button = $Root/BattleCard/BattleBox/BattleHeader/BattleDismiss
@onready var _battle_scroll: ScrollContainer = $Root/BattleCard/BattleBox/BattleScroll
@onready var _battle_list: VBoxContainer = $Root/BattleCard/BattleBox/BattleScroll/BattleList
@onready var _toast: PanelContainer = $Root/Toast
@onready var _toast_label: Label = $Root/Toast/ToastLabel
@onready var _march_panel: PanelContainer = $Root/MarchPanel
@onready var _march_label: Label = $Root/MarchPanel/MarchBox/MarchLabel
@onready var _march_count: SpinBox = $Root/MarchPanel/MarchBox/MarchCount
@onready var _preview_card: PanelContainer = $Root/PreviewCard
@onready var _preview_title: Label = $Root/PreviewCard/PreviewBox/PreviewTitle
@onready var _preview_power: Label = $Root/PreviewCard/PreviewBox/PreviewPower
@onready var _preview_losses: Label = $Root/PreviewCard/PreviewBox/PreviewLosses
@onready var _preview_band: Label = $Root/PreviewCard/PreviewBox/PreviewBand
@onready var _preview_note: Label = $Root/PreviewCard/PreviewBox/PreviewNote
@onready var _settings_panel: SettingsPanel = $Root/SettingsPanel
@onready var _first_turn_hint: PanelContainer = $Root/FirstTurnHint
@onready var _hint_text: Label = $Root/FirstTurnHint/HintBox/HintText
@onready var _hint_close: Button = $Root/FirstTurnHint/HintBox/HintClose
@onready var _settings: GameSettings = get_node("/root/Settings")
@onready var _sound: SoundManager = get_node("/root/Sound")


func _ready() -> void:
	game = get_node_or_null("/root/Game") as GameState
	turn_manager = get_node_or_null("/root/TurnManager")
	map_view = get_parent() as MapView

	if game == null or turn_manager == null:
		push_error("GameHUD: Game/TurnManager autoloads are missing")
		return

	_style()
	_connect_signals()
	_setup_focus_neighbors()
	_build_menu()

	_battle_card.visible = false
	_orders_card.visible = false
	_preview_card.visible = false
	_toast.visible = false
	_orders_collapsed = true
	_pulse_hot = false

	if game.map_state != null:
		var capital := game.map_state.capital_of(PLAYER)
		if capital != null:
			_select(capital.id)
		else:
			_refresh()
	else:
		_refresh()


func _connect_signals() -> void:
	game.state_changed.connect(_refresh)
	game.orders_changed.connect(_refresh_orders)
	turn_manager.phase_changed.connect(_on_phase_changed)
	turn_manager.resolution_finished.connect(_on_resolution_finished)
	turn_manager.game_finished.connect(_on_game_finished)
	_settings.changed.connect(_retranslate)

	if map_view != null:
		map_view.province_clicked.connect(_on_map_clicked)
		map_view.province_selected.connect(_on_map_selection)
		map_view.province_hovered.connect(_on_map_hover)
	_march_count.value_changed.connect(_on_march_count_changed)

	_recruit_a.pressed.connect(_on_recruit.bind(0))
	_recruit_b.pressed.connect(_on_recruit.bind(1))
	_recruit_page.pressed.connect(_on_recruit_page_pressed)
	_march.pressed.connect(_on_march_pressed)
	_ambush.pressed.connect(_on_ambush_pressed)
	_end_turn.pressed.connect(_on_end_turn_pressed)
	_menu_button.pressed.connect(_open_menu)
	_menu_popup.id_pressed.connect(_on_menu_id)
	_orders_tab.pressed.connect(_toggle_orders)
	_orders_collapse.pressed.connect(_toggle_orders)
	_orders_scroll.get_v_scroll_bar().value_changed.connect(func(_v: float) -> void: _update_orders_fade())
	_orders_scroll.resized.connect(_update_orders_fade)
	_battle_dismiss.pressed.connect(_dismiss_battles)
	_settings_panel.closed.connect(_on_settings_closed)
	_hint_close.pressed.connect(_dismiss_first_turn_hint)
	_end_turn.resized.connect(_on_end_turn_resized)


# --- Focus navigation ----------------------------------------------------

## HUD buttons are focusable so a gamepad (or Tab) can move between them.
## Explicit neighbours keep that movement predictable: the buttons form a
## clockwise loop around the screen instead of jumping to whichever control
## happens to be geometrically closest. Godot skips hidden neighbours, so the
## orders/battle cards simply drop out of the loop while they are collapsed.
func _setup_focus_neighbors() -> void:
	var loop: Array[Control] = [
		_menu_button,      # top right
		_victory_info,     # victory tooltip, top bar
		_hint_close,       # turn-1 hint, hidden once dismissed
		_battle_dismiss,   # battle card, right edge
		_end_turn,         # bottom right
		_march,            # bottom centre
		_ambush,           # bottom centre, beside March
		_recruit_b,
		_recruit_page,     # cycles the recruit roster
		_recruit_a,        # bottom left-centre
		_orders_tab,       # left edge
		_orders_collapse,  # orders card, left edge
	]
	for index in loop.size():
		var button: Control = loop[index]
		var previous: Control = loop[(index - 1 + loop.size()) % loop.size()]
		var following: Control = loop[(index + 1) % loop.size()]
		button.focus_neighbor_left = previous.get_path()
		button.focus_neighbor_right = following.get_path()


# --- Look ----------------------------------------------------------------

func _style() -> void:
	_root.theme = UiStyle.hud_theme()

	var emblem_box := UiStyle.flat(Color(0.08, 0.09, 0.14, 0.95), UiStyle.GOLD_TRIM, 4)
	emblem_box.set_content_margin_all(6.0)
	_emblem.add_theme_stylebox_override("panel", emblem_box)
	_faction_dot.color = UiStyle.HUMAN
	_faction_name.add_theme_color_override("font_color", UiStyle.TEXT)
	_faction_name.text = Loc.faction_name(PLAYER)

	var chips: Array[PanelContainer] = [_gold_chip, _manpower_chip, _resource_chip]
	var accents: Array[Color] = [
		Color(0.91, 0.77, 0.42), Color(0.56, 0.78, 0.91), Color(0.79, 0.65, 0.91),
	]
	for index in chips.size():
		chips[index].add_theme_stylebox_override(
			"panel", UiStyle.capsule(Color(0.07, 0.08, 0.13, 0.85), Color(accents[index], 0.40))
		)
	_gold_icon.kind = UiIcon.Kind.COIN
	_gold_icon.tint = accents[0]
	_manpower_icon.kind = UiIcon.Kind.MANPOWER
	_manpower_icon.tint = accents[1]
	_resource_icon.kind = UiIcon.Kind.ETHER
	_resource_icon.tint = accents[2]
	_victory_chip.add_theme_stylebox_override(
		"panel", UiStyle.capsule(Color(0.07, 0.08, 0.13, 0.85), Color(UiStyle.GOLD_TRIM.r, UiStyle.GOLD_TRIM.g, UiStyle.GOLD_TRIM.b, 0.40))
	)
	UiStyle.apply_victory_bar(_victory_bar)
	UiStyle.apply_ghost_button(_victory_info)
	_victory_info.add_theme_font_size_override("font_size", 10)
	_turn.add_theme_color_override("font_color", UiStyle.GOLD)

	UiStyle.apply_hud_button(_recruit_a)
	UiStyle.apply_hud_button(_recruit_b)
	# Cost + unit name have to share one short line, so these two buttons use
	# the small font instead of the default HUD button size.
	_recruit_a.add_theme_font_size_override("font_size", 10)
	_recruit_b.add_theme_font_size_override("font_size", 10)
	for index in _recruit_gold_icons.size():
		_recruit_gold_icons[index].kind = UiIcon.Kind.COIN
		_recruit_gold_icons[index].tint = UiStyle.GOLD
		_recruit_mp_icons[index].kind = UiIcon.Kind.MANPOWER
		_recruit_mp_icons[index].tint = UiStyle.ACCENT
	for label in _recruit_names:
		_style_recruit_label(label)
	for label in _recruit_gold_costs:
		_style_recruit_label(label)
	for label in _recruit_mp_costs:
		_style_recruit_label(label)
	UiStyle.apply_tab_button(_recruit_page)
	_recruit_page.add_theme_font_size_override("font_size", UiStyle.FONT_SMALL)
	UiStyle.apply_hud_button(_march)
	UiStyle.apply_hud_button(_ambush)
	_attack_icon.kind = UiIcon.Kind.SWORD
	_attack_icon.tint = UiStyle.ACCENT
	_defense_icon.kind = UiIcon.Kind.SHIELD
	_defense_icon.tint = UiStyle.GOLD
	UiStyle.apply_primary_button(_end_turn)
	UiStyle.apply_ghost_button(_menu_button)
	UiStyle.apply_ghost_button(_orders_collapse)
	UiStyle.apply_ghost_button(_battle_dismiss)
	UiStyle.apply_tab_button(_orders_tab)
	_menu_button.add_theme_font_size_override("font_size", 16)

	_orders_card.add_theme_stylebox_override("panel", UiStyle.orders_panel())
	_orders_fade.texture = _orders_fade_texture()
	_battle_card.add_theme_stylebox_override("panel", UiStyle.hud_panel())
	_march_panel.add_theme_stylebox_override("panel", UiStyle.hud_panel())
	_preview_card.add_theme_stylebox_override("panel", UiStyle.hud_panel())
	_first_turn_hint.add_theme_stylebox_override("panel", UiStyle.orders_panel())
	UiStyle.apply_ghost_button(_hint_close)
	_hint_close.add_theme_font_size_override("font_size", UiStyle.FONT_SMALL)
	_hint_text.add_theme_color_override("font_color", UiStyle.TEXT_DIM)
	_end_turn_orders.add_theme_font_size_override("font_size", 12)
	_end_turn_gold.add_theme_font_size_override("font_size", 12)
	_end_turn_gold.add_theme_color_override("font_color", UiStyle.TEXT)

	var toast_box := UiStyle.flat(Color(0.030, 0.038, 0.065, 0.97), UiStyle.GOLD_TRIM, 6)
	toast_box.set_border_width_all(1)
	toast_box.set_content_margin_all(8.0)
	toast_box.content_margin_left = 18.0
	toast_box.content_margin_right = 18.0
	_toast.add_theme_stylebox_override("panel", toast_box)


func _on_end_turn_resized() -> void:
	_end_turn.pivot_offset = _end_turn.size * 0.5


func _build_menu() -> void:
	_menu_popup.add_item(Loc.t("save"), MENU_SAVE)
	_menu_popup.add_item(Loc.t("options"), MENU_OPTIONS)
	_menu_popup.add_item(Loc.t("menu"), MENU_MAIN)
	_refresh_menu()


func _refresh_menu() -> void:
	_menu_popup.set_item_text(MENU_SAVE, Loc.t("save"))
	_menu_popup.set_item_text(MENU_OPTIONS, Loc.t("options"))
	_menu_popup.set_item_text(MENU_MAIN, Loc.t("menu"))
	var can_save: bool = turn_manager.is_player_planning() and not game.has_queued_orders()
	_menu_popup.set_item_disabled(MENU_SAVE, not can_save)
	_menu_button.tooltip_text = Loc.t("tip_menu_button")


func _open_menu() -> void:
	_refresh_menu()
	_menu_popup.reset_size()
	var pos := _menu_button.global_position + Vector2(0, _menu_button.size.y + 4)
	_menu_popup.position = Vector2i(pos)
	_menu_popup.popup()


func _on_menu_id(id: int) -> void:
	_sound.play("click")
	match id:
		MENU_SAVE:
			_on_save_pressed()
		MENU_OPTIONS:
			_open_settings()
		MENU_MAIN:
			_on_menu_pressed()


# --- Toast ---------------------------------------------------------------

## Small upper-centre message used for every hint and every rules error.
func _show_toast(text: String) -> void:
	if text.is_empty():
		return
	_toast_label.text = text
	_toast.visible = true
	if _toast_tween != null:
		_toast_tween.kill()
	_toast.modulate.a = 0.0
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "modulate:a", 1.0, 0.16)
	_toast_tween.tween_interval(TOAST_HOLD_SECONDS)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.35)
	_toast_tween.tween_callback(func() -> void: _toast.visible = false)


# --- Refresh -------------------------------------------------------------

func _refresh() -> void:
	if game == null or game.map_state == null:
		return

	_refresh_economy()
	_turn.text = Loc.t("turn_badge", [turn_manager.turn_number, Loc.phase_short(turn_manager.phase)])
	_style_turn_badge()

	_refresh_static_text()
	_refresh_selection()
	_refresh_buttons()
	_refresh_orders()
	_refresh_menu()
	_update_first_turn_hint()
	_update_end_turn_pulse()


## The turn-1 hint teaches the four controls the player needs first. It lives in
## Settings, not in the save, so Continue and new games share one dismissal.
func _update_first_turn_hint() -> void:
	_hint_text.text = Loc.t("first_turn_hint")
	_hint_close.text = Loc.t("close")
	_first_turn_hint.visible = turn_manager.turn_number == 1 \
		and turn_manager.is_player_planning() and not _settings.first_turn_hint_seen
	if _first_turn_hint.visible:
		_position_first_turn_hint()


## Keeps the hint just above the dock, stepping sideways if it would cover the
## selected province. The dock is the other fixed overlay at that height.
func _position_first_turn_hint() -> void:
	if _first_turn_hint == null or get_viewport() == null:
		return
	var view_size := get_viewport().get_visible_rect().size
	var hint_w := maxf(_first_turn_hint.size.x, 420.0)
	var hint_h := maxf(_first_turn_hint.size.y, 32.0)
	var dock_top := view_size.y - 134.0
	if _bottom_panel != null:
		dock_top = _bottom_panel.position.y
	var y := dock_top - hint_h - 8.0
	var x := (view_size.x - hint_w) * 0.5

	var province := _selected_province()
	if province != null and map_view != null:
		var screen_pos: Vector2 = map_view.get_global_transform_with_canvas() \
			* province.map_position
		if Rect2(x, y, hint_w, hint_h).grow(16.0).has_point(screen_pos):
			if screen_pos.x >= view_size.x * 0.5:
				x = 12.0
			else:
				x = view_size.x - hint_w - 12.0

	_first_turn_hint.position = Vector2(x, y)


func _dismiss_first_turn_hint() -> void:
	_first_turn_hint.visible = false
	_settings.mark_first_turn_hint_seen()


func _refresh_economy() -> void:
	_gold.text = str(game.get_gold(PLAYER))
	_manpower.text = str(game.get_manpower(PLAYER))

	var key := game.faction_resource_key(PLAYER)
	var resource_value := game.get_resource(PLAYER, key)
	_resource.text = "%d %s" % [resource_value, Loc.resource_name(key)]

	var income := game.income_for(PLAYER)
	var upkeep := game.upkeep_for(PLAYER)
	var gold_net := int(income.get("gold", 0)) - upkeep
	var manpower_net := int(income.get("manpower", 0))
	var resources: Dictionary = income.get("resources", {})
	var resource_income := int(resources.get(key, 0))

	_gold_income.text = Loc.t("chip_income", [gold_net])
	_manpower_income.text = Loc.t("chip_income", [manpower_net])
	_resource_income.text = Loc.t("chip_income", [resource_income])

	var progress := game.domination_progress(PLAYER)
	var share := int(floor(float(progress["share"]) * 100.0))
	var streak := int(progress["streak"])
	_victory_bar.value = clampf(float(share), 0.0, 100.0)
	_victory_value.text = Loc.t("chip_percent", [share])
	var held_cities := game.map_state.city_count(PLAYER) if game.map_state != null else 0
	var total_cities := game.map_state.city_count_total() if game.map_state != null else 0
	var victory_tip := "%s\n%s\n%s" % [
		Loc.t("tip_domination"),
		Loc.t("tip_victory_cities", [held_cities, total_cities, share]),
		Loc.t("domination_progress", [share, streak, int(progress["required"])]),
	]
	_victory_chip.tooltip_text = victory_tip
	_victory_info.tooltip_text = victory_tip
	# Difficulty is context, not a per-turn statistic: it lives in the tooltip
	# so the top bar can lead with resources, victory and the active phase.
	_turn_badge.tooltip_text = Loc.t("difficulty_hud", [Loc.difficulty_name(game.difficulty)])

	_gold_chip.tooltip_text = Loc.t("tip_gold", [
		game.get_gold(PLAYER), int(income.get("gold", 0)), upkeep,
	])
	_manpower_chip.tooltip_text = Loc.t("tip_manpower", [
		game.get_manpower(PLAYER), int(income.get("manpower", 0)),
	])
	_resource_chip.tooltip_text = Loc.t("tip_resource", [
		Loc.resource_name(key), resource_value, resource_income,
	])


## Button labels and tooltips that do not depend on the selection.
func _refresh_static_text() -> void:
	_faction_name.text = Loc.faction_name(PLAYER)
	_victory_title.text = Loc.t("victory_title")
	_victory_info.text = Loc.t("victory_info")
	_march.text = Loc.t("march_btn")
	_ambush.text = Loc.t("ambush_btn")
	_end_turn.text = Loc.t("end_turn")

	_orders_title.text = Loc.t("orders_title")
	_garrison_title.text = Loc.t("garrison_title")
	_attack_label.text = Loc.t("stat_attack")
	_defense_label.text = Loc.t("stat_defense")
	_recruit_title.text = Loc.t("recruit_header")
	_march_label.text = Loc.t("march_troops")
	_orders_tab.tooltip_text = Loc.t("tip_orders_toggle")
	_orders_collapse.tooltip_text = Loc.t("tip_orders_collapse")
	_battle_dismiss.tooltip_text = Loc.t("close")


func _style_turn_badge() -> void:
	var phase: int = turn_manager.phase
	var color := UiStyle.GOLD
	if phase == 1:
		color = UiStyle.DANGER
	elif phase == 2:
		color = UiStyle.ACCENT
	elif phase >= 3:
		color = UiStyle.TEXT_DIM
	_turn.add_theme_color_override("font_color", color)
	_phase_dot.color = color
	_turn_badge.add_theme_stylebox_override(
		"panel", UiStyle.capsule(Color(0.07, 0.08, 0.13, 0.85), Color(color, 0.45))
	)


func _refresh_selection() -> void:
	_clear_province_chips()
	var province := _selected_province()
	if province == null:
		_accent_bar.color = UiStyle.NEUTRAL
		_name.text = Loc.t("select_province")
		_name.add_theme_color_override("font_color", UiStyle.TEXT_DIM)
		_meta.visible = false
		_meta.text = ""
		_meta.tooltip_text = ""
		_clear_stats()
		_refresh_garrison(null)
		return

	var faction_color := UiStyle.faction_color(province.owner_faction)
	_accent_bar.color = faction_color

	var role := Loc.t("role_wildland") if province.is_wildland() else Loc.t("role_corridor")
	if province.is_capital:
		role = Loc.t("role_capital")
	elif province.is_city:
		role = Loc.t("role_castle")

	_name.text = province.display_name
	_name.add_theme_color_override(
		"font_color", UiStyle.GOLD if province.is_capital else UiStyle.TEXT
	)

	# Fog of war: remembered terrain stays on the map, but live garrison
	# intelligence (including a hidden ambush) is withheld from the player.
	var visible := game.is_province_visible(PLAYER, province.id)
	var explored := game.is_province_explored(PLAYER, province.id)
	if not visible:
		_name.text = province.display_name if explored else Loc.t("fog_unexplored")
		_name.add_theme_color_override("font_color", UiStyle.TEXT_DIM)
		_meta.text = Loc.t("fog_hidden") if explored else ""
		_meta.visible = explored
		_meta.tooltip_text = ""
		_clear_stats()
		_refresh_garrison(null)
		return

	_meta.visible = false
	_meta.text = ""

	# Terrain and fortress are the two inputs of the economy and the defence
	# multiplier, so the dock explains both without adding another text row.
	var base_income := province.base_income()
	var terrain_tip := Loc.t("tip_terrain", [
		int(base_income["gold"]),
		int(base_income["manpower"]),
		Balance.defense_multiplier(province.terrain, province.is_fortress),
	])
	if province.is_fortress:
		terrain_tip += "\n" + Loc.t("fortress_upkeep", [Balance.FORTRESS_UPKEEP_GOLD])
	if province.is_wildland():
		terrain_tip += "\n" + Loc.t("tip_wildland")

	_add_province_chip(role, UiStyle.GOLD if province.is_capital else UiStyle.NEUTRAL)
	_add_province_chip(Loc.territory_type(province.territory_type), UiStyle.NEUTRAL)
	_add_province_chip(Loc.faction_name(province.owner_faction), faction_color)
	_add_province_chip(Loc.terrain_name(province.terrain), UiStyle.ACCENT, terrain_tip)

	if not province.is_wildland():
		var gold_inc := int(base_income["gold"])
		if gold_inc > 0:
			_add_province_chip(Loc.t("chip_income_gold", [gold_inc]), UiStyle.GOLD, terrain_tip)
		if not province.resource_type.is_empty():
			_add_province_chip(
				Loc.t("income", [province.resource_per_turn, Loc.resource_name(province.resource_type)]),
				Color(0.79, 0.65, 0.91),
				terrain_tip
			)
	if province.unrest_turns > 0:
		_add_province_chip(Loc.t("unrest", [province.unrest_turns]), UiStyle.DANGER)
	if province.ambush:
		_add_province_chip(Loc.t("ambush_active"), UiStyle.DANGER)
	if province.is_impassable:
		_add_province_chip(Loc.t("peak_impassable"), UiStyle.TEXT_DIM)

	var troops := province.total_troops()
	var militia := province.home_guard if Balance.HOME_GUARD_ENABLED else 0

	# defense_power() already applies the terrain multiplier. Wildlands never
	# defend, so their stats stay blank even while an army is marching through.
	if not province.is_wildland() and (troops > 0 or militia > 0):
		_attack_box.visible = true
		_defense_box.visible = true
		_attack_value.text = "%.0f" % province.attack_power()
		_defense_value.text = "%.0f" % province.defense_power()
		_attack_box.tooltip_text = Loc.t("tip_stat_attack")
		_defense_box.tooltip_text = Loc.t("tip_stat_defense")
	else:
		_attack_box.visible = false
		_defense_box.visible = false

	_refresh_garrison(province)


func _clear_province_chips() -> void:
	for child in _province_chips.get_children():
		_province_chips.remove_child(child)
		child.queue_free()


func _add_province_chip(text: String, accent: Color, tooltip: String = "") -> void:
	var chip := PanelContainer.new()
	chip.mouse_filter = Control.MOUSE_FILTER_PASS if not tooltip.is_empty() else Control.MOUSE_FILTER_IGNORE
	chip.tooltip_text = tooltip
	chip.add_theme_stylebox_override("panel", UiStyle.info_chip_box(accent))

	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", UiStyle.FONT_SMALL)
	label.add_theme_color_override("font_color", UiStyle.TEXT)
	chip.add_child(label)
	_province_chips.add_child(chip)


## Garrison as small unit cards (icon + count + unit name) instead of one text line.
func _refresh_garrison(province: ProvinceData) -> void:
	for child in _garrison_list.get_children():
		_garrison_list.remove_child(child)
		child.queue_free()

	if province == null:
		_garrison_title.text = Loc.t("garrison_title")
		_add_garrison_empty()
		return

	var total := province.total_troops()
	_garrison_title.text = Loc.t("garrison_title")
	if total > 0:
		_garrison_title.text = "%s · %d" % [Loc.t("garrison_title"), total]

	for unit_id: String in province.garrison.keys():
		var count := int(province.garrison[unit_id])
		if count <= 0:
			continue
		var unit := UnitCatalog.get_unit(unit_id)
		# The unit's own colour matters in a wildland shared by both armies.
		var color_faction := unit.faction if unit != null else province.owner_faction
		var unit_color := UiStyle.faction_color(color_faction).lerp(UiStyle.GOLD, 0.15)
		var unit_label := Loc.unit_name(unit_id)
		var tooltip := "%s × %d" % [unit_label, count]
		if unit != null:
			tooltip = "%s\n%s %d · %s %d" % [
				Loc.t("garrison_unit_line", [unit_label, count]),
				Loc.t("stat_attack"), int(unit.attack),
				Loc.t("stat_defense"), int(unit.defense),
			]
		_garrison_list.add_child(_unit_card(
			unit_color, unit_label, count, tooltip, _unit_icon_kind(unit_id)
		))

	if province.home_guard > 0 and Balance.HOME_GUARD_ENABLED:
		_garrison_list.add_child(_unit_card(
			UiStyle.GOLD, Loc.t("militia_label"), province.home_guard,
			Loc.t("garrison_militia", [province.home_guard]), UiIcon.Kind.SHIELD
		))

	if _garrison_list.get_child_count() == 0:
		_add_garrison_empty()


func _add_garrison_empty() -> void:
	var label := Label.new()
	label.text = Loc.t("garrison_empty")
	label.add_theme_font_size_override("font_size", UiStyle.FONT_SMALL)
	label.add_theme_color_override("font_color", UiStyle.TEXT_DIM)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_garrison_list.add_child(label)


func _unit_card(
	color: Color, unit_label: String, count: int, tooltip: String, kind: int = UiIcon.Kind.SHIELD
) -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(80, 48)
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	card.tooltip_text = tooltip
	card.add_theme_stylebox_override("panel", UiStyle.unit_card_box(PLAYER))

	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 2)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(box)

	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", 5)
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(top)

	var icon := UiIcon.new()
	icon.custom_minimum_size = Vector2(13, 13)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.kind = kind
	icon.tint = color
	top.add_child(icon)

	var label := Label.new()
	label.text = str(count)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", UiStyle.FONT_BODY)
	label.add_theme_color_override("font_color", UiStyle.TEXT)
	top.add_child(label)

	var name_label := Label.new()
	name_label.text = unit_label
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	name_label.add_theme_font_size_override("font_size", 9)
	name_label.add_theme_color_override("font_color", UiStyle.TEXT_DIM)
	box.add_child(name_label)
	return card


## Melee and ranged units get their own glyph so a garrison reads at a glance.
func _unit_icon_kind(unit_id: String) -> int:
	if unit_id.contains("sword") or unit_id.contains("boar"):
		return UiIcon.Kind.SWORD
	return UiIcon.Kind.BOW


func _clear_stats() -> void:
	_attack_box.visible = false
	_defense_box.visible = false
	_attack_value.text = ""
	_defense_value.text = ""


func _refresh_buttons() -> void:
	var player_planning: bool = turn_manager.is_player_planning()
	_end_turn.disabled = not player_planning

	var province := _selected_province()
	var owned: bool = province != null and province.is_owned_by(PLAYER)
	# An army standing in a corridor follows the city that owns it, but can still
	# march on and hide an ambush there (GameState enforces the same rule).
	var commandable: bool = province != null and province.can_order_from(PLAYER)
	var own_troops: int = province.troops_of(PLAYER) if province != null else 0
	var can_march := player_planning and commandable and own_troops > 0
	_march.disabled = not can_march
	_march.tooltip_text = _march_reason(player_planning, province, commandable, own_troops)

	var ambush_busy := province != null and (
		game.has_move_order(PLAYER, province.id)
		or game.has_recruit_order(PLAYER, province.id)
		or game.has_ambush_order(PLAYER, province.id)
	)
	var ambush_ready := player_planning and commandable and province != null \
		and province.can_ambush() and own_troops > 0 and not ambush_busy
	_ambush.disabled = not ambush_ready
	_ambush.tooltip_text = _ambush_reason(
		player_planning, province, commandable, ambush_busy, own_troops
	)

	# March is the expected next step while a move is armed; otherwise ending the
	# turn is. Only one of them wears the gold primary style at a time.
	if march_origin_id.is_empty():
		UiStyle.apply_hud_button(_march)
		UiStyle.apply_primary_button(_end_turn)
	else:
		UiStyle.apply_primary_button(_march)
		UiStyle.apply_hud_button(_end_turn)

	var is_city_province := province != null and province.is_city
	var in_unrest := province != null and province.unrest_turns > 0
	var can_recruit_base := player_planning and owned and is_city_province and not in_unrest

	var all_ids := UnitCatalog.units_for_faction(PLAYER)
	var page_count := maxi(ceili(float(all_ids.size()) / 2.0), 1)
	recruit_page = recruit_page % page_count
	var unit_ids := all_ids.slice(recruit_page * 2, recruit_page * 2 + 2)
	_recruit_page.text = Loc.t("recruit_page", [recruit_page + 1, page_count])
	_recruit_page.tooltip_text = Loc.t("tip_recruit_page")
	var buttons: Array[Button] = [_recruit_a, _recruit_b]
	for index in buttons.size():
		var button := buttons[index]
		if index >= unit_ids.size():
			button.visible = false
			continue
		button.visible = true

		var unit_id: String = unit_ids[index]
		var unit := UnitCatalog.get_unit(unit_id)
		var costs := game.recruit_costs(PLAYER, unit_id)
		var gold_cost := int(costs["gold"])
		var manpower_cost := int(costs["manpower"])
		# Cost icons and the short Loc name live inside the button; the full
		# name and cost are spelled out in the tooltip.
		_set_recruit_button_content(index, unit_id, gold_cost, manpower_cost)

		button.tooltip_text = Loc.t("recruit_tooltip", [
			Loc.unit_name(unit_id), int(unit.attack), int(unit.defense), int(unit.upkeep),
		])
		if game.capital_penalty_turns(PLAYER) > 0:
			button.tooltip_text = "%s\n%s" % [
				button.tooltip_text,
				Loc.t("capital_penalty", [game.capital_penalty_turns(PLAYER)]),
			]

		if province == null:
			button.disabled = true
			button.tooltip_text = "%s\n%s" % [
				button.tooltip_text, Loc.t("reason_no_selection"),
			]
		elif not owned:
			button.disabled = true
			button.tooltip_text = "%s\n%s" % [
				button.tooltip_text, Loc.t("reason_not_owned"),
			]
		elif not player_planning:
			button.disabled = true
			button.tooltip_text = "%s\n%s" % [
				button.tooltip_text, Loc.t("reason_not_planning"),
			]
		elif not is_city_province:
			# Corridors cannot recruit; show the unit but explain why it is off.
			button.disabled = true
			button.tooltip_text = "%s\n%s" % [
				button.tooltip_text, Loc.t("recruit_city_only"),
			]
		elif in_unrest:
			# A province just taken cannot raise troops until it settles.
			button.disabled = true
			button.tooltip_text = "%s\n%s" % [
				button.tooltip_text, Loc.t("recruit_unrest", [province.unrest_turns]),
			]
		else:
			button.tooltip_text = "%s\n%s" % [
				button.tooltip_text, _recruit_cost_tip(gold_cost, manpower_cost),
			]
			var affordable := game.can_afford(PLAYER, gold_cost, manpower_cost)
			button.disabled = not (can_recruit_base and affordable)
			if not affordable:
				button.tooltip_text = "%s\n%s" % [
					button.tooltip_text, Loc.t("recruit_reason_gold"),
				]

		# The button text is now drawn by child labels, so dim the whole button
		# to keep disabled recruits visually distinct.
		button.modulate = (
			Color(0.55, 0.55, 0.58, 1.0) if button.disabled else Color.WHITE
		)


func _style_recruit_label(label: Label) -> void:
	label.add_theme_color_override("font_color", UiStyle.TEXT)
	label.add_theme_font_size_override("font_size", 10)


func _set_recruit_button_content(
	index: int, unit_id: String, gold_cost: int, manpower_cost: int
) -> void:
	_recruit_names[index].text = Loc.unit_short_name(unit_id)
	_recruit_gold_costs[index].text = str(gold_cost)
	_recruit_mp_costs[index].text = str(manpower_cost)
	_recruit_mp_icons[index].visible = manpower_cost > 0
	_recruit_mp_costs[index].visible = manpower_cost > 0


func _recruit_cost_tip(gold_cost: int, manpower_cost: int) -> String:
	if manpower_cost > 0:
		return Loc.t("tip_recruit_cost_both", [gold_cost, manpower_cost])
	return Loc.t("tip_recruit_cost_gold", [gold_cost])


func _march_reason(
	player_planning: bool, province: ProvinceData, commandable: bool, own_troops: int
) -> String:
	if not player_planning:
		return Loc.t("reason_not_planning")
	if province == null:
		return Loc.t("reason_no_selection")
	if not commandable:
		return Loc.t("reason_not_owned")
	if own_troops <= 0:
		return Loc.t("reason_no_own_troops")
	return Loc.t("tip_march")


func _ambush_reason(
	player_planning: bool, province: ProvinceData, commandable: bool,
	busy: bool, own_troops: int
) -> String:
	if not player_planning:
		return Loc.t("reason_not_planning")
	if province == null:
		return Loc.t("reason_no_selection")
	if not commandable:
		return Loc.t("reason_not_owned")
	if province.ambush:
		return Loc.t("ambush_reason_active")
	if busy:
		return Loc.t("ambush_reason_busy")
	if own_troops <= 0:
		return Loc.t("ambush_reason_troops")
	if not province.is_ambush_ground():
		return Loc.t("ambush_reason_ground")
	return Loc.t("tip_ambush")


## Gentle pulse while the player still has orders queued or affordable troops
## waiting to be recruited; completely still otherwise.
func _update_end_turn_pulse() -> void:
	var hot: bool = turn_manager.is_player_planning() and (
		not game.queued_orders_for(PLAYER).is_empty() or _can_recruit_anything()
	)
	if hot == _pulse_hot:
		return
	_pulse_hot = hot

	if _pulse_tween != null:
		_pulse_tween.kill()
		_pulse_tween = null
	_end_turn.scale = Vector2.ONE
	_end_turn.modulate = Color.WHITE
	if not hot:
		return

	_on_end_turn_resized()
	_pulse_tween = create_tween().set_loops()
	_pulse_tween.tween_property(_end_turn, "scale", Vector2(1.035, 1.035), 1.0) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_pulse_tween.parallel().tween_property(_end_turn, "modulate", Color(1.06, 1.06, 1.06), 1.0)
	_pulse_tween.tween_property(_end_turn, "scale", Vector2.ONE, 1.0) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_pulse_tween.parallel().tween_property(_end_turn, "modulate", Color.WHITE, 1.0)


func _can_recruit_anything() -> bool:
	for unit_id: String in UnitCatalog.units_for_faction(PLAYER):
		var costs := game.recruit_costs(PLAYER, unit_id)
		if game.can_afford(PLAYER, int(costs["gold"]), int(costs["manpower"])):
			return true
	return false


func _retranslate() -> void:
	# The language lives in Settings; re-render everything that carries text.
	if game == null:
		return
	_faction_name.text = Loc.faction_name(PLAYER)
	_refresh()
	_refresh_menu()
	if _battle_card.visible and not _last_battles.is_empty():
		_render_battles()
	if _preview_card.visible and not preview_target_id.is_empty():
		_refresh_preview(preview_target_id)


# --- Player actions ------------------------------------------------------

func _on_recruit(index: int) -> void:
	if not turn_manager.is_player_planning() or selected_province_id.is_empty():
		return

	var unit_ids := UnitCatalog.units_for_faction(PLAYER)
	var actual_index := recruit_page * 2 + index
	if actual_index < 0 or actual_index >= unit_ids.size():
		return

	var result := game.queue_recruit(PLAYER, selected_province_id, unit_ids[actual_index], 1)
	if not bool(result.get("ok", false)):
		_show_toast(Loc.reason(String(result.get("reason", ""))))
	else:
		_sound.play("recruit")
	_refresh()


## The roster is larger than the two recruit buttons; cycle the shown pair.
func _on_recruit_page_pressed() -> void:
	var page_count := maxi(ceili(float(UnitCatalog.units_for_faction(PLAYER).size()) / 2.0), 1)
	recruit_page = (recruit_page + 1) % page_count
	_refresh_buttons()


func _on_march_pressed() -> void:
	if not turn_manager.is_player_planning():
		_show_toast(Loc.t("hint_bot_turn"))
		return

	if not march_origin_id.is_empty():
		_cancel_march()
		return

	var province := _selected_province()
	if province == null or not province.can_order_from(PLAYER):
		return
	if province.troops_of(PLAYER) <= 0:
		_show_toast(Loc.t("reason_no_own_troops"))
		return

	march_origin_id = selected_province_id
	_show_toast(Loc.t("hint_march"))
	_open_march_panel(province.troops_of(PLAYER))
	if map_view != null:
		map_view.set_march_targets(PackedStringArray(province.neighbors), province.id)
	_refresh_buttons()


func _on_ambush_pressed() -> void:
	if not turn_manager.is_player_planning() or selected_province_id.is_empty():
		return
	_cancel_march()
	var result := game.queue_ambush(PLAYER, selected_province_id)
	if not bool(result.get("ok", false)):
		_show_toast(Loc.reason(String(result.get("reason", ""))))
	else:
		_show_toast(Loc.t("order_short_ambush"))
		_sound.play("queue")
	_refresh()


func _on_end_turn_pressed() -> void:
	if not turn_manager.is_player_planning():
		return
	_cancel_march()
	_dismiss_battles()
	_sound.play("end_turn")
	turn_manager.end_player_turn()


func _on_save_pressed() -> void:
	if not turn_manager.is_player_planning() or game.has_queued_orders():
		_show_toast(Loc.t("save_turn_start_only"))
		return
	var saved := SaveSystem.save_game(game, turn_manager.turn_number)
	_show_toast(Loc.t("saved") if saved else Loc.t("save_failed"))


func _open_settings() -> void:
	_cancel_march()
	_settings_panel.open()


func _on_settings_closed() -> void:
	_refresh()


func _on_menu_pressed() -> void:
	# Only save when the queue is empty, so a resumed game never starts half
	# planned. Leaving with queued orders simply discards them.
	if turn_manager.is_player_planning() and not game.has_queued_orders():
		SaveSystem.save_game(game, turn_manager.turn_number)
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")


func _on_map_clicked(province_id: String) -> void:
	if _settings_panel.visible:
		return
	if not march_origin_id.is_empty():
		_handle_march_click(province_id)
	else:
		_select(province_id)


## Keeps the panel in sync when the map selects a province on its own (capital
## on load, battle-report focus).
func _on_map_selection(province_id: String) -> void:
	if selected_province_id == province_id:
		return
	selected_province_id = province_id
	_refresh()


func _handle_march_click(target_id: String) -> void:
	var origin_id := march_origin_id
	var map := game.map_state

	if not turn_manager.is_player_planning():
		_cancel_march()
		return

	if not map.are_adjacent(origin_id, target_id):
		_cancel_march()
		_show_toast(Loc.t("hint_not_neighbor"))
		_select(target_id)
		return

	var origin := map.get_province(origin_id)
	var wanted := mini(int(_march_count.value), origin.troops_of(PLAYER))
	var result := game.queue_move(PLAYER, origin_id, target_id, _units_for_count(origin, wanted))
	_cancel_march()

	if not bool(result.get("ok", false)):
		_show_toast(Loc.reason(String(result.get("reason", ""))))
		_refresh()
		return

	_show_toast(Loc.t("hint_order_queued"))
	_sound.play("queue")
	_select(origin_id)


func _cancel_march() -> void:
	march_origin_id = ""
	preview_target_id = ""
	_preview_card.visible = false
	_march_panel.visible = false
	if map_view != null:
		map_view.set_march_targets(PackedStringArray())
	if _march != null:
		UiStyle.apply_hud_button(_march)
	_refresh_buttons()


## Shows the troop-count chooser for the armed march, defaulting to the whole
## garrison so the player can still send everything with one click.
func _open_march_panel(available: int) -> void:
	_march_label.text = Loc.t("march_troops")
	_march_count.min_value = 1
	_march_count.max_value = maxi(available, 1)
	_march_count.value = maxi(available, 1)
	_march_panel.visible = true


## Changing the troop count re-runs the forecast for the province under the
## pointer, so the player can tune the army before committing the order.
func _on_march_count_changed(_value: float) -> void:
	if not preview_target_id.is_empty():
		_refresh_preview(preview_target_id)


## March mode only: hovering a highlighted neighbour shows the forecast. Nothing
## is queued until the click, and the panel never intercepts map input.
func _on_map_hover(province_id: String) -> void:
	if march_origin_id.is_empty() or province_id.is_empty():
		preview_target_id = ""
		_preview_card.visible = false
		return
	if game.map_state == null or not game.map_state.are_adjacent(march_origin_id, province_id):
		preview_target_id = ""
		_preview_card.visible = false
		return
	_refresh_preview(province_id)


func _refresh_preview(target_id: String) -> void:
	var map := game.map_state
	var origin := map.get_province(march_origin_id)
	var target := map.get_province(target_id)
	if origin == null or target == null:
		_preview_card.visible = false
		return

	preview_target_id = target_id
	_preview_card.visible = true
	_preview_title.text = Loc.t("preview_title", [target.display_name])
	_preview_title.add_theme_color_override(
		"font_color", UiStyle.DANGER if target.ambush else UiStyle.GOLD
	)
	_preview_power.text = ""
	_preview_losses.text = ""
	_preview_band.text = ""
	_preview_note.text = ""

	# Fog is also intelligence: never reveal a hidden garrison through maths.
	if not game.is_province_visible(PLAYER, target_id):
		_preview_note.text = Loc.t("preview_low_intel")
		return

	var wanted := mini(int(_march_count.value), origin.troops_of(PLAYER))
	var prediction := CombatResolver.predict(
		_units_for_count(origin, wanted), target, PLAYER
	)
	if bool(prediction["undefended"]):
		_preview_note.text = Loc.t("preview_free")
		return

	var expected := Dictionary(prediction["expected"])
	var best := Dictionary(prediction["best"])
	var worst := Dictionary(prediction["worst"])
	var low := mini(int(best["attacker_losses"]), int(worst["attacker_losses"]))
	var high := maxi(int(best["attacker_losses"]), int(worst["attacker_losses"]))
	var outcome := Loc.t("preview_capture") if bool(expected["captured"]) else Loc.t("preview_hold")

	_preview_power.text = Loc.t("preview_power", [
		float(expected["attacker_power"]), float(expected["defender_power"]),
		float(expected["ratio"]) * 100.0,
	])
	_preview_losses.text = Loc.t("preview_losses", [
		int(expected["attacker_losses"]), int(expected["defender_losses"]),
	])
	_preview_band.text = Loc.t("preview_band", [low, high, outcome])
	_preview_note.text = Loc.t("preview_note")


## The first `count` of our own troops in a province, used for partial marches.
## Unit order is stable, so the same count always sends the same stack. Enemy
## units sharing a wildland corridor are never picked.
func _units_for_count(province: ProvinceData, count: int) -> Dictionary:
	var sending: Dictionary = {}
	var remaining: int = maxi(count, 0)
	for unit_id: String in province.garrison.keys():
		if remaining <= 0:
			break
		var take: int = mini(province.troops_of_type(PLAYER, unit_id), remaining)
		if take > 0:
			sending[unit_id] = take
			remaining -= take
	return sending


func _select(province_id: String) -> void:
	selected_province_id = province_id
	if map_view != null:
		map_view.select_province(province_id)
	_refresh()
	_position_orders_card()


func _selected_province() -> ProvinceData:
	if game == null or game.map_state == null or selected_province_id.is_empty():
		return null
	return game.map_state.get_province(selected_province_id)


# --- Keyboard ------------------------------------------------------------

## Shortcuts are read in _input, before the GUI gets the event. A focused HUD
## button would otherwise consume Space/Enter and the shortcut would be lost;
## marking the key handled also stops that button from acting on it twice.
func _input(event: InputEvent) -> void:
	if event is not InputEventKey or not event.pressed or event.echo:
		return
	if _settings_panel != null and _settings_panel.visible:
		return

	var key := (event as InputEventKey).keycode
	match key:
		KEY_SPACE:
			_on_end_turn_pressed()
		KEY_M:
			_on_march_pressed()
		KEY_A:
			_on_ambush_pressed()
		KEY_ESCAPE:
			if not march_origin_id.is_empty():
				_cancel_march()
		KEY_S:
			_on_save_pressed()
		KEY_R:
			_on_recruit(0)
		_:
			return
	get_viewport().set_input_as_handled()


# --- Signals -------------------------------------------------------------

func _on_phase_changed(_phase: int) -> void:
	if turn_manager.is_player_planning():
		# Only bot planning needs a message; resolution blinks past.
		pass
	elif turn_manager.is_bot_planning():
		_show_toast(Loc.t("hint_bot_turn"))
		_cancel_march()
	_refresh()


func _on_resolution_finished(summary: Dictionary) -> void:
	_last_battles = summary.get("battles", [])
	if _last_battles.is_empty():
		_battle_card.visible = false
		return
	_render_battles()


## Renders every battle of the turn in one scrollable panel. Rows stay until
## dismissed or a new turn is ended, so the report can be read at leisure.
func _render_battles() -> void:
	for child in _battle_list.get_children():
		_battle_list.remove_child(child)
		child.queue_free()

	_battle_title.text = Loc.t("battles_title", [_last_battles.size()])
	_battle_scroll.custom_minimum_size.y = _card_list_height(_last_battles.size(), BATTLE_ROW_HEIGHT)
	for result_variant in _last_battles:
		var result: Dictionary = result_variant
		var row := PanelContainer.new()
		row.custom_minimum_size = Vector2(0, BATTLE_ROW_HEIGHT)
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		row.tooltip_text = Loc.t("battle_focus_tip")
		row.add_theme_stylebox_override("panel", UiStyle.row_box())

		var column := VBoxContainer.new()
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_theme_constant_override("separation", 1)
		row.add_child(column)

		var lines := _battle_text(result).split("\n")
		for index in lines.size():
			var label := Label.new()
			label.text = lines[index]
			label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.add_theme_font_size_override(
				"font_size", UiStyle.FONT_BODY if index == 0 else UiStyle.FONT_SMALL
			)
			var color := UiStyle.TEXT
			if index == 0 and bool(result.get("ambush", false)):
				color = UiStyle.DANGER
			elif index == 1:
				color = UiStyle.TEXT_DIM
			elif index >= 2:
				color = UiStyle.GOLD if bool(result.get("captured", false)) else UiStyle.TEXT_DIM
			label.add_theme_color_override("font_color", color)
			column.add_child(label)

		row.gui_input.connect(_on_battle_row_input.bind(result))
		row.mouse_entered.connect(_on_battle_row_hover.bind(row, true))
		row.mouse_exited.connect(_on_battle_row_hover.bind(row, false))
		_battle_list.add_child(row)

	_battle_card.visible = true
	_battle_card.modulate.a = 1.0


func _on_battle_row_hover(row: PanelContainer, hovered: bool) -> void:
	row.add_theme_stylebox_override(
		"panel", UiStyle.row_hover_box() if hovered else UiStyle.row_box()
	)


func _on_battle_row_input(event: InputEvent, result: Dictionary) -> void:
	if event is not InputEventMouseButton:
		return
	var button_event := event as InputEventMouseButton
	if not button_event.pressed or button_event.button_index != MOUSE_BUTTON_LEFT:
		return
	var province_id := String(result.get("province_id", ""))
	if province_id.is_empty():
		province_id = String(result.get("to_id", ""))
	if province_id.is_empty():
		return
	if map_view != null:
		map_view.focus_province(province_id)
	_select(province_id)


func _dismiss_battles() -> void:
	_battle_card.visible = false


func _battle_text(result: Dictionary) -> String:
	var from_name := String(result.get("from_name", result.get("province_name", "?")))
	var to_name := String(result.get("to_name", result.get("province_name", "?")))
	var losses := Loc.t("battle_losses", [
		int(result.get("attacker_losses", 0)), int(result.get("defender_losses", 0)),
	])
	var outcome := Loc.t("battle_captured") if bool(result.get("captured", false)) \
		else Loc.t("battle_held")

	if bool(result.get("swap", false)):
		return "%s\n%s\n%s" % [
			Loc.t("battle_swap_line", [from_name, to_name]),
			losses,
			outcome,
		]

	var title := Loc.t("battle_field", [String(result.get("province_name", "?"))])
	var province := _province(String(result.get("province_id", "")))
	if province != null and province.is_city:
		title = Loc.t("battle_siege", [province.display_name])
	if bool(result.get("ambush", false)):
		title = Loc.t("battle_ambush", [to_name])

	# Show what made the defence strong or weak: terrain, a fortress and an
	# ambush all come from the battle result, never from live board state (the
	# province may have changed hands since the report was produced).
	var reasons: Array[String] = [Loc.t("battle_defence_terrain", [
		Loc.terrain_name(int(result.get("terrain", Balance.Terrain.PLAINS))),
	])]
	if bool(result.get("is_fortress", false)):
		reasons.append(Loc.t("battle_defence_fortress"))
	if bool(result.get("ambush", false)):
		reasons.append(Loc.t("battle_defence_ambush"))

	var lines: Array[String] = [
		title,
		Loc.t("battle_line", [
			Loc.faction_name(int(result.get("attacker_faction", 0))),
			Loc.faction_name(int(result.get("defender_faction", 1))),
			float(result.get("attacker_power", 0.0)),
			float(result.get("defender_power", 0.0)),
		]),
		"%s · %s" % [losses, outcome],
		" · ".join(reasons),
	]
	var militia_start := int(result.get("defender_home_guard", 0)) \
		+ int(result.get("home_guard_losses", 0))
	if militia_start > 0:
		lines.append(Loc.t("battle_militia", [
			militia_start, int(result.get("home_guard_losses", 0)),
		]))
	return "\n".join(lines)


# --- Queued orders -------------------------------------------------------

func _refresh_orders() -> void:
	if game == null or _orders_list == null:
		return
	for child in _orders_list.get_children():
		_orders_list.remove_child(child)
		child.queue_free()
	if map_view != null:
		map_view.set_hovered_order({})

	var orders := game.queued_orders_for(PLAYER)
	if orders.is_empty():
		_orders_collapsed = true
	_had_orders = not orders.is_empty()

	var entries := _merged_order_entries(orders)
	for entry in entries:
		_orders_list.add_child(_order_row(entry["order"], int(entry["cancel_index"])))

	if not entries.is_empty():
		var list_h := _card_list_height(entries.size(), 36.0)
		var dock_top := _bottom_panel.position.y if _bottom_panel != null else get_viewport().get_visible_rect().size.y - 130.0
		var max_scroll_h := maxf(36.0, dock_top - _orders_card.position.y - 54.0)
		_orders_scroll.custom_minimum_size.y = minf(list_h, max_scroll_h)
		_orders_card.size.y = 0.0

	var order_count := orders.size()
	_end_turn_orders.text = Loc.t("end_turn_orders", [order_count])
	_end_turn_orders.add_theme_color_override(
		"font_color", UiStyle.ACCENT if order_count > 0 else UiStyle.TEXT_DIM
	)
	_end_turn_gold.text = Loc.t("end_turn_gold", [game.get_gold(PLAYER)])

	_update_orders_visibility()
	_position_orders_card()
	call_deferred("_update_orders_fade")


func _merged_order_entries(orders: Array) -> Array:
	var entries: Array = []
	var recruit_by_key := {}
	for index in orders.size():
		var order: Dictionary = orders[index]
		if String(order.get("type", "")) == "recruit":
			var key := "%s:%s" % [String(order.get("province_id", "")), String(order.get("unit_id", ""))]
			if recruit_by_key.has(key):
				var existing: Dictionary = recruit_by_key[key]
				var merged_order: Dictionary = existing["order"]
				merged_order["count"] = int(merged_order.get("count", 0)) + int(order.get("count", 0))
				existing["cancel_index"] = index
				continue
			var copy := order.duplicate(true)
			var entry := {"order": copy, "cancel_index": index}
			recruit_by_key[key] = entry
			entries.append(entry)
		else:
			entries.append({"order": order, "cancel_index": index})
	return entries


func _update_orders_visibility() -> void:
	var count := game.queued_orders_for(PLAYER).size()
	if count == 0:
		_orders_tab.text = Loc.t("orders_tab_empty")
	else:
		_orders_tab.text = Loc.t("orders_tab", [count])
	_orders_card.visible = count > 0 and not _orders_collapsed
	_orders_tab.text = ("▾ " if _orders_card.visible else "▸ ") + _orders_tab.text


func _toggle_orders() -> void:
	var count := game.queued_orders_for(PLAYER).size()
	if count == 0:
		_show_toast(Loc.t("orders_empty"))
		_orders_collapsed = true
	else:
		_orders_collapsed = not _orders_collapsed
	_update_orders_visibility()
	_position_orders_card()
	call_deferred("_update_orders_fade")


func _position_orders_card() -> void:
	if _orders_card == null or get_viewport() == null:
		return
	var view_size := get_viewport().get_visible_rect().size
	var card_w := maxf(_orders_card.size.x, 244.0)
	var default_x := 12.0
	var default_y := 94.0
	var target_x := default_x
	var target_y := default_y

	var province := _selected_province()
	if province != null and map_view != null:
		var screen_pos: Vector2 = map_view.get_global_transform_with_canvas() * province.map_position
		var dock_top := _bottom_panel.position.y if _bottom_panel != null else view_size.y - 130.0
		var covers_left: bool = screen_pos.x < default_x + card_w + 20.0 and screen_pos.y > 48.0 and screen_pos.y < dock_top
		if covers_left:
			if not _battle_card.visible:
				target_x = view_size.x - card_w - 12.0
				target_y = 62.0
			else:
				var below_battle := _battle_card.position.y + _battle_card.size.y + 8.0
				if below_battle + 120.0 < dock_top:
					target_x = view_size.x - card_w - 12.0
					target_y = below_battle

	_orders_card.position = Vector2(target_x, target_y)


func _orders_fade_texture() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([
		Color(UiStyle.PANEL.r, UiStyle.PANEL.g, UiStyle.PANEL.b, 0.0),
		Color(UiStyle.PANEL.r, UiStyle.PANEL.g, UiStyle.PANEL.b, 0.94),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0.5, 0.0)
	tex.fill_to = Vector2(0.5, 1.0)
	tex.width = 4
	tex.height = 18
	return tex


func _update_orders_fade() -> void:
	if _orders_fade == null or _orders_scroll == null:
		return
	var bar := _orders_scroll.get_v_scroll_bar()
	if bar == null:
		_orders_fade.visible = false
		return
	var scrollable := bar.max_value > _orders_scroll.size.y + 2.0
	var at_bottom := bar.value + _orders_scroll.size.y >= bar.max_value - 2.0
	_orders_fade.visible = _orders_card.visible and scrollable and not at_bottom


func _order_row(order: Dictionary, index: int) -> PanelContainer:
	var row := PanelContainer.new()
	row.custom_minimum_size = Vector2(0, 36)
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	row.tooltip_text = "%s\n%s" % [_order_text(order), Loc.t("order_hover_tip")]
	row.add_theme_stylebox_override("panel", UiStyle.row_box())

	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", 6)
	row.add_child(line)

	var order_type := String(order.get("type", ""))
	var is_move := order_type == "move"
	var is_ambush := order_type == "ambush"
	var icon := UiIcon.new()
	icon.custom_minimum_size = Vector2(13, 13)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.kind = UiIcon.Kind.MOVE if is_move else (
		UiIcon.Kind.AMBUSH if is_ambush else UiIcon.Kind.RECRUIT
	)
	icon.tint = UiStyle.ACCENT if is_move else (
		UiStyle.DANGER if is_ambush else UiStyle.GOLD
	)
	line.add_child(icon)

	var label := Label.new()
	label.text = _order_short_text(order)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", UiStyle.FONT_SMALL)
	label.add_theme_color_override("font_color", UiStyle.TEXT)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	line.add_child(label)

	var count := Label.new()
	count.text = _order_count_text(order)
	count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	count.add_theme_font_size_override("font_size", UiStyle.FONT_SMALL)
	count.add_theme_color_override("font_color", UiStyle.TEXT_DIM)
	count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.add_child(count)

	# Flat and small: the row is about the order, not the remove button. A
	# bordered 30px button also stole the width long province names need.
	var cancel := Button.new()
	cancel.text = "×"
	cancel.tooltip_text = Loc.t("cancel")
	cancel.custom_minimum_size = Vector2(20, 22)
	cancel.flat = true
	cancel.add_theme_font_size_override("font_size", UiStyle.FONT_BODY)
	cancel.add_theme_color_override("font_color", UiStyle.TEXT_DIM)
	cancel.add_theme_color_override("font_hover_color", UiStyle.DANGER)
	cancel.add_theme_color_override("font_pressed_color", UiStyle.DANGER)
	cancel.pressed.connect(_on_cancel_order.bind(index))
	line.add_child(cancel)

	row.gui_input.connect(_on_order_row_input.bind(order))
	row.mouse_entered.connect(_on_order_row_hover.bind(order, true))
	row.mouse_exited.connect(_on_order_row_hover.bind(order, false))
	return row


func _on_order_row_input(event: InputEvent, order: Dictionary) -> void:
	if event is not InputEventMouseButton:
		return
	var button_event := event as InputEventMouseButton
	if not button_event.pressed or button_event.button_index != MOUSE_BUTTON_LEFT:
		return
	var province_id := String(order.get("from_id", order.get("province_id", "")))
	if not province_id.is_empty():
		_select(province_id)


func _on_order_row_hover(order: Dictionary, hovered: bool) -> void:
	if map_view != null:
		map_view.set_hovered_order(order if hovered else {})


## Height for a card's scroll area: one row per entry, capped so a long list
## never pushes the card past the bottom of the screen. The 4px handles the
## VBox separation, otherwise two battles need a scrollbar for a 4px overflow.
func _card_list_height(rows: int, row_height: float) -> float:
	var max_height := get_viewport().get_visible_rect().size.y * CARD_MAX_HEIGHT_RATIO
	var needed := float(rows) * row_height + float(maxi(rows - 1, 0)) * 4.0
	return clampf(needed, row_height, maxf(max_height - 52.0, row_height))


func _order_short_text(order: Dictionary) -> String:
	var order_type := String(order.get("type", ""))
	if order_type == "move":
		return Loc.t("order_short_move", [
			_province_name(String(order.get("from_id", ""))),
			_province_name(String(order.get("to_id", ""))),
		])
	if order_type == "ambush":
		return Loc.t("order_short_ambush")
	return Loc.t("order_short_recruit", [
		int(order.get("count", 0)), Loc.unit_name(String(order.get("unit_id", ""))),
	])


func _order_count_text(order: Dictionary) -> String:
	if String(order.get("type", "")) == "move":
		var troops := CombatResolver.troop_count(order.get("units", {}))
		return Loc.t("order_count_one" if troops == 1 else "order_count", [troops])
	# The short text already reads "+1 Besteiros"; a trailing x1 only repeats it.
	return ""


func _order_text(order: Dictionary) -> String:
	var order_type := String(order.get("type", ""))
	if order_type == "move":
		var units: Dictionary = order.get("units", {})
		return Loc.t("order_move", [
			_province_name(String(order.get("from_id", ""))),
			_province_name(String(order.get("to_id", ""))),
			CombatResolver.troop_count(units),
		])
	if order_type == "ambush":
		return Loc.t("order_ambush", [_province_name(String(order.get("province_id", "")))])
	return Loc.t("order_recruit", [
		int(order.get("count", 0)),
		Loc.unit_name(String(order.get("unit_id", ""))),
		_province_name(String(order.get("province_id", ""))),
	])


func _on_cancel_order(index: int) -> void:
	var result := game.cancel_order(PLAYER, index)
	if not bool(result.get("ok", false)):
		_show_toast(Loc.reason(String(result.get("reason", ""))))
	_refresh()


func _province(province_id: String) -> ProvinceData:
	if game == null or game.map_state == null or province_id.is_empty():
		return null
	return game.map_state.get_province(province_id)


func _province_name(province_id: String) -> String:
	var province := _province(province_id)
	return province.display_name if province != null else province_id


func _on_game_finished(winner: int) -> void:
	_cancel_march()
	_game_over_winner = winner
	_build_game_over()


func _build_game_over() -> void:
	var existing := get_node_or_null("GameOver")
	if existing != null:
		existing.queue_free()

	var overlay := ColorRect.new()
	overlay.name = "GameOver"
	overlay.color = Color(0.02, 0.02, 0.04, 0.80)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	center.add_child(box)

	var won := _game_over_winner == PLAYER
	var title := Label.new()
	title.text = Loc.t("victory") if won else Loc.t("defeat")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", UiStyle.GOLD if won else UiStyle.DANGER)
	box.add_child(title)

	var subtitle := Label.new()
	subtitle.text = Loc.t("victory_body", [Loc.faction_name(_game_over_winner)])
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", UiStyle.TEXT)
	box.add_child(subtitle)

	var button := Button.new()
	button.text = Loc.t("new_game")
	button.custom_minimum_size = Vector2(200, 44)
	button.pressed.connect(_on_new_game_pressed)
	box.add_child(button)
	UiStyle.apply_menu_button(button)
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER


func _on_new_game_pressed() -> void:
	turn_manager.start_game()
	get_tree().reload_current_scene()
