extends CanvasLayer

@onready var panel: PanelContainer = $MarginContainer/PanelContainer
@onready var tower_panel: PanelContainer = $TowerPanel
@onready var inspect_panel: PanelContainer = $InspectPanel
@onready var settings_panel: PanelContainer = $SettingsPanel
@onready var build_preview_panel: PanelContainer = $BuildPreviewPanel
@onready var settings_button: Button = $SettingsButton
@onready var language_label: Label = $SettingsPanel/MarginContainer/VBoxContainer/LanguageLabel
@onready var language_option: OptionButton = $SettingsPanel/MarginContainer/VBoxContainer/LanguageOption
@onready var era_label: Label = $MarginContainer/PanelContainer/MarginContainer/VBoxContainer/TopRow/EraLabel
@onready var era_value: Label = $MarginContainer/PanelContainer/MarginContainer/VBoxContainer/TopRow/EraValue
@onready var gold_label: Label = $MarginContainer/PanelContainer/MarginContainer/VBoxContainer/StatsRow/GoldLabel
@onready var gold_value: Label = $MarginContainer/PanelContainer/MarginContainer/VBoxContainer/StatsRow/GoldValue
@onready var health_label: Label = $MarginContainer/PanelContainer/MarginContainer/VBoxContainer/StatsRow/HealthLabel
@onready var health_value: Label = $MarginContainer/PanelContainer/MarginContainer/VBoxContainer/StatsRow/HealthValue
@onready var wave_label: Label = $MarginContainer/PanelContainer/MarginContainer/VBoxContainer/StatsRow/WaveLabel
@onready var wave_value: Label = $MarginContainer/PanelContainer/MarginContainer/VBoxContainer/StatsRow/WaveValue
@onready var status_title: Label = $MarginContainer/PanelContainer/MarginContainer/VBoxContainer/StatusTitle
@onready var status_value: Label = $MarginContainer/PanelContainer/MarginContainer/VBoxContainer/StatusValue
@onready var help_value: Label = $MarginContainer/PanelContainer/MarginContainer/VBoxContainer/HelpValue
@onready var tower_title: Label = $TowerPanel/MarginContainer/VBoxContainer/TowerTitle
@onready var selected_title: Label = $TowerPanel/MarginContainer/VBoxContainer/SelectedTitle
@onready var tower_button_list: VBoxContainer = $TowerPanel/MarginContainer/VBoxContainer/TowerButtons
@onready var selected_tower_name: Label = $TowerPanel/MarginContainer/VBoxContainer/SelectedTowerName
@onready var selected_tower_desc: Label = $TowerPanel/MarginContainer/VBoxContainer/SelectedTowerDesc
@onready var selected_tower_stats: Label = $TowerPanel/MarginContainer/VBoxContainer/SelectedTowerStats
@onready var inspect_title: Label = $InspectPanel/MarginContainer/VBoxContainer/InspectTitle
@onready var inspect_name: Label = $InspectPanel/MarginContainer/VBoxContainer/InspectName
@onready var inspect_desc: Label = $InspectPanel/MarginContainer/VBoxContainer/InspectDesc
@onready var inspect_stats: Label = $InspectPanel/MarginContainer/VBoxContainer/InspectStats
@onready var build_preview_swatch: ColorRect = $BuildPreviewPanel/MarginContainer/Control/BuildPreviewSwatch
@onready var build_preview_icon: TextureRect = $BuildPreviewPanel/MarginContainer/Control/BuildPreviewIcon
@onready var center_message: Label = $CenterMessage
@onready var restart_button: Button = $RestartButton

var build_system: Node = null
var build_preview_active: bool = false
var build_preview_tower: Dictionary = {}


func _ready() -> void:
	GameState.resources_changed.connect(_on_resources_changed)
	GameState.base_health_changed.connect(_on_base_health_changed)
	GameState.wave_changed.connect(_on_wave_changed)
	GameState.status_message_changed.connect(_on_status_changed)
	GameState.game_over_changed.connect(_on_game_over_changed)
	GameState.bonus_awarded.connect(_on_bonus_awarded)
	GameState.selection_changed.connect(_show_inspection)
	EraSystem.era_changed.connect(_refresh_era)
	LocalizationManager.language_changed.connect(_on_language_changed)

	restart_button.pressed.connect(_on_restart_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	language_option.item_selected.connect(_on_language_selected)
	restart_button.visible = false
	center_message.visible = false
	settings_panel.visible = false
	build_preview_panel.visible = false

	build_system = get_parent().get_node_or_null("BuildSystem")
	if build_system != null:
		build_system.tower_catalog_changed.connect(_rebuild_tower_buttons)
		build_system.selected_tower_changed.connect(_show_selected_tower)
		build_system.build_mode_changed.connect(_on_build_mode_changed)

	_setup_language_option()
	_refresh_language()
	_refresh_era(EraSystem.current_era_id)
	_on_resources_changed(GameState.gold)
	_on_base_health_changed(GameState.base_health)
	_on_wave_changed(GameState.current_wave, GameState.total_waves)
	_show_inspection(GameState.current_selection)


func _process(_delta: float) -> void:
	if not build_preview_active:
		return
	var mouse_position: Vector2 = get_viewport().get_mouse_position()
	build_preview_panel.position = mouse_position + Vector2(18.0, 18.0)


func _setup_language_option() -> void:
	language_option.clear()
	language_option.add_item("English")
	language_option.set_item_metadata(0, LocalizationManager.LANG_EN)
	language_option.add_item("\u4e2d\u6587")
	language_option.set_item_metadata(1, LocalizationManager.LANG_ZH)


func _refresh_language() -> void:
	era_label.text = LocalizationManager.tr_text("ui.era")
	gold_label.text = LocalizationManager.tr_text("ui.faith")
	health_label.text = LocalizationManager.tr_text("ui.base")
	wave_label.text = LocalizationManager.tr_text("ui.wave")
	status_title.text = LocalizationManager.tr_text("ui.status")
	help_value.text = LocalizationManager.tr_text("ui.help")
	tower_title.text = LocalizationManager.tr_text("ui.towers")
	selected_title.text = LocalizationManager.tr_text("ui.selected")
	inspect_title.text = LocalizationManager.tr_text("ui.inspect")
	language_label.text = LocalizationManager.tr_text("ui.language")
	settings_button.text = LocalizationManager.tr_text("ui.settings")
	restart_button.text = LocalizationManager.tr_text("ui.restart")

	if LocalizationManager.current_language == LocalizationManager.LANG_EN:
		language_option.select(0)
	else:
		language_option.select(1)

	if build_system != null:
		_rebuild_tower_buttons(build_system.get_available_tower_data())
		_show_selected_tower(build_system.get_selected_tower_data())
	_show_inspection(GameState.current_selection)

	if GameState.is_over:
		if GameState.is_victory:
			center_message.text = LocalizationManager.tr_text("ui.victory")
		else:
			center_message.text = LocalizationManager.tr_text("ui.defeat")
	if build_preview_active:
		_refresh_build_preview()


func _refresh_era(_new_era_id: String) -> void:
	var era: Dictionary = EraSystem.get_current_era()
	era_value.text = str(era.get("name", EraSystem.current_era_id))
	_apply_theme(era)


func _on_resources_changed(gold: int) -> void:
	gold_value.text = str(gold)


func _on_base_health_changed(current_health: int) -> void:
	health_value.text = str(current_health)


func _on_wave_changed(current_wave: int, total_waves: int) -> void:
	wave_value.text = "%d / %d" % [current_wave, total_waves]


func _on_status_changed(message: String) -> void:
	status_value.text = message


func _on_game_over_changed(_victory: bool, message: String) -> void:
	center_message.text = message
	center_message.visible = true
	restart_button.visible = true


func _on_bonus_awarded(amount: int, reason: String) -> void:
	status_value.text = "+%d %s: %s" % [amount, LocalizationManager.tr_text("ui.faith"), reason]


func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()


func _on_settings_pressed() -> void:
	settings_panel.visible = not settings_panel.visible


func _on_language_selected(index: int) -> void:
	var language_code: String = str(language_option.get_item_metadata(index))
	LocalizationManager.set_language(language_code)


func _on_language_changed(_language_code: String) -> void:
	_refresh_language()
	_refresh_era(EraSystem.current_era_id)


func _apply_theme(era: Dictionary) -> void:
	var ui_theme: Dictionary = era.get("ui_theme", {})
	var panel_color: Color = Color(ui_theme.get("panel", "#132238dd"))
	var accent_color: Color = Color(ui_theme.get("accent", "#f4d35e"))
	var text_color: Color = Color(ui_theme.get("text", "#f8f9fa"))

	panel.self_modulate = panel_color
	tower_panel.self_modulate = panel_color
	inspect_panel.self_modulate = panel_color
	settings_panel.self_modulate = panel_color
	build_preview_panel.self_modulate = panel_color
	restart_button.modulate = accent_color
	settings_button.modulate = accent_color
	center_message.add_theme_color_override("font_color", accent_color)

	var labels: Array[Label] = [
		era_label,
		era_value,
		gold_label,
		gold_value,
		health_label,
		health_value,
		wave_label,
		wave_value,
		status_title,
		status_value,
		help_value,
		language_label,
		selected_tower_desc,
		selected_tower_stats,
		inspect_desc,
		inspect_stats
	]
	for label in labels:
		label.add_theme_color_override("font_color", text_color)

	var accent_labels: Array[Label] = [
		tower_title,
		selected_title,
		selected_tower_name,
		inspect_title,
		inspect_name,
		era_label,
		gold_label,
		health_label,
		wave_label,
		status_title
	]
	for label in accent_labels:
		label.add_theme_color_override("font_color", accent_color)


func _rebuild_tower_buttons(towers: Array) -> void:
	for child in tower_button_list.get_children():
		child.queue_free()

	for tower_data_variant in towers:
		var tower_data: Dictionary = tower_data_variant
		var button: Button = Button.new()
		button.text = "%s (%s)" % [_get_localized_tower_name(tower_data), str(tower_data.get("cost", 0))]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.pressed.connect(_on_tower_button_pressed.bind(str(tower_data.get("id", ""))))
		tower_button_list.add_child(button)


func _show_selected_tower(tower_data: Dictionary) -> void:
	if tower_data.is_empty():
		selected_tower_name.text = LocalizationManager.tr_text("ui.no_tower")
		selected_tower_desc.text = ""
		selected_tower_stats.text = ""
		return

	selected_tower_name.text = _get_localized_tower_name(tower_data)
	selected_tower_desc.text = _get_localized_tower_desc(tower_data)
	selected_tower_stats.text = _build_tower_stats_text(tower_data)


func _show_inspection(selection: Dictionary) -> void:
	if selection.is_empty():
		inspect_name.text = LocalizationManager.tr_text("ui.inspect_empty")
		inspect_desc.text = ""
		inspect_stats.text = ""
		return

	var kind: String = str(selection.get("kind", ""))
	var entity_id: String = str(selection.get("id", ""))
	var stats: Dictionary = selection.get("stats", {})
	var fallback_name: String = str(selection.get("name", ""))
	var fallback_desc: String = str(selection.get("description", ""))

	inspect_name.text = "%s: %s" % [
		LocalizationManager.tr_text("ui.kind_%s" % kind),
		LocalizationManager.get_entity_name(kind, entity_id, fallback_name)
	]
	inspect_desc.text = LocalizationManager.get_entity_desc(kind, entity_id, fallback_desc)
	if kind == "tower":
		inspect_stats.text = _build_tower_stats_text({
			"id": entity_id,
			"stats_override": stats
		})
	else:
		inspect_stats.text = _build_enemy_stats_text(stats)


func _build_tower_stats_text(tower_data: Dictionary) -> String:
	var stats_source: Dictionary = tower_data.get("stats_override", tower_data)
	var kind: String = str(stats_source.get("tower_kind", tower_data.get("tower_kind", "single")))
	var shown_range: int = int(float(stats_source.get("range", tower_data.get("range", 0.0))))
	if kind == "buff":
		shown_range = int(float(stats_source.get("aura_radius", tower_data.get("aura_radius", 0.0))))
	var prefix: String = "%s: %s\n%s: %s\n%s: %s\n" % [
		LocalizationManager.tr_text("ui.cost"), str(stats_source.get("cost", tower_data.get("cost", 0))),
		LocalizationManager.tr_text("ui.range"), str(shown_range),
		LocalizationManager.tr_text("ui.kind_tower"), LocalizationManager.tr_text("ui.type_%s" % kind)
	]

	if kind == "buff":
		return prefix + "%s: +%s%% / +%s%%" % [
			LocalizationManager.tr_text("ui.support"),
			int((float(stats_source.get("buff_attack_multiplier", tower_data.get("buff_attack_multiplier", 1.0))) - 1.0) * 100.0),
			int((float(stats_source.get("buff_speed_multiplier", tower_data.get("buff_speed_multiplier", 1.0))) - 1.0) * 100.0)
		]

	if kind == "growth":
		return prefix + "%s: %s | %s: +%s\n+%s / kill" % [
			LocalizationManager.tr_text("ui.damage"),
			str(stats_source.get("damage", tower_data.get("damage", 0))),
			LocalizationManager.tr_text("ui.growth_bonus"),
			str(stats_source.get("growth_bonus_damage", tower_data.get("growth_bonus_damage", 0))),
			str(stats_source.get("growth_per_kill", tower_data.get("growth_per_kill", 0)))
		]

	if kind == "chain":
		return prefix + "%s: %s | %s: %s" % [
			LocalizationManager.tr_text("ui.damage"),
			str(stats_source.get("damage", tower_data.get("damage", 0))),
			LocalizationManager.tr_text("ui.chains"),
			str(stats_source.get("chain_count", tower_data.get("chain_count", 0)))
		]

	return prefix + "%s: %s | %s: %s" % [
		LocalizationManager.tr_text("ui.damage"),
		str(stats_source.get("damage", tower_data.get("damage", 0))),
		LocalizationManager.tr_text("ui.speed"),
		str(stats_source.get("attack_speed", tower_data.get("attack_speed", 0)))
	]


func _build_enemy_stats_text(stats: Dictionary) -> String:
	return "%s: %s / %s\n%s: %s\n%s: %s" % [
		LocalizationManager.tr_text("ui.health"),
		str(stats.get("health", 0)),
		str(stats.get("max_health", 0)),
		LocalizationManager.tr_text("ui.speed"),
		str(stats.get("speed", 0)),
		LocalizationManager.tr_text("ui.reward"),
		str(stats.get("reward", 0))
	]


func _get_localized_tower_name(tower_data: Dictionary) -> String:
	return LocalizationManager.get_entity_name("tower", str(tower_data.get("id", "")), str(tower_data.get("name", "Tower")))


func _get_localized_tower_desc(tower_data: Dictionary) -> String:
	return LocalizationManager.get_entity_desc("tower", str(tower_data.get("id", "")), str(tower_data.get("description", "")))


func _on_tower_button_pressed(tower_id: String) -> void:
	if build_system != null:
		build_system.select_tower(tower_id)


func _on_build_mode_changed(active: bool, tower_data: Dictionary) -> void:
	build_preview_active = active and not tower_data.is_empty()
	build_preview_tower = tower_data.duplicate(true)
	build_preview_panel.visible = build_preview_active
	if build_preview_active:
		_refresh_build_preview()


func _refresh_build_preview() -> void:
	if not build_preview_active:
		return
	var visual: Dictionary = build_preview_tower.get("visual", {})
	build_preview_swatch.color = Color(str(visual.get("body_color", "#f4d35e")))
	var icon_path: String = str(build_preview_tower.get("icon_path", ""))
	if icon_path != "" and ResourceLoader.exists(icon_path):
		build_preview_icon.texture = load(icon_path)
		build_preview_icon.visible = true
	else:
		build_preview_icon.texture = null
		build_preview_icon.visible = false
