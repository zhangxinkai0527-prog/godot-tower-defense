extends Node

signal build_feedback(message: String)
signal tower_catalog_changed(towers: Array)
signal selected_tower_changed(tower_data: Dictionary)
signal build_mode_changed(active: bool, tower_data: Dictionary)

@export var tower_scene: PackedScene
@export var tower_parent: NodePath
@export var world_root: NodePath
@export var core_path: NodePath
@export var map_width: float = 3200.0
@export var map_height: float = 3200.0
@export var edge_build_margin: float = 220.0
@export var core_exclusion_radius: float = 220.0
@export var tower_spacing: float = 72.0

var available_tower_ids: Array = []
var selected_tower_id: String = ""
var build_mode_active: bool = false


func _ready() -> void:
	if get_node_or_null(world_root) == null:
		push_error("BuildSystem could not find the world root.")
	if get_node_or_null(core_path) == null:
		push_error("BuildSystem could not find the core node.")
	EraSystem.era_changed.connect(_refresh_catalog)
	_refresh_catalog(EraSystem.current_era_id)


func _unhandled_input(event: InputEvent) -> void:
	if GameState.is_game_over():
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if build_mode_active:
				cancel_build_mode()
				get_viewport().set_input_as_handled()
			return
		if event.button_index != MOUSE_BUTTON_LEFT:
			return
		if not build_mode_active:
			return
		var world: Node = get_node_or_null(world_root)
		if world == null:
			return
		try_build(world.get_global_mouse_position())


func try_build(build_position: Vector2) -> void:
	var tower_data: Dictionary = _get_selected_tower_data()
	if tower_data.is_empty():
		build_feedback.emit(LocalizationManager.tr_text("ui.no_towers"))
		return

	var placement_error: String = _get_placement_error(build_position)
	if placement_error != "":
		build_feedback.emit(placement_error)
		return

	var tower_cost := int(tower_data.get("cost", 0))
	if not GameState.spend_gold(tower_cost):
		build_feedback.emit(LocalizationManager.tr_text("ui.not_enough", [_get_localized_tower_name(tower_data)]))
		return

	if tower_scene == null:
		build_feedback.emit(LocalizationManager.tr_text("ui.tower_scene_missing"))
		GameState.gain_gold(tower_cost)
		return

	var tower_container: Node = get_node_or_null(tower_parent)
	if tower_container == null:
		build_feedback.emit(LocalizationManager.tr_text("ui.tower_container_missing"))
		GameState.gain_gold(tower_cost)
		return

	var tower = tower_scene.instantiate()
	tower_container.add_child(tower)
	tower.global_position = build_position.snapped(Vector2(16.0, 16.0))
	if tower.has_method("setup"):
		tower.setup(tower_data)

	build_feedback.emit(LocalizationManager.tr_text("ui.built", [_get_localized_tower_name(tower_data)]))


func select_tower(tower_id: String) -> void:
	if tower_id == "" or not available_tower_ids.has(tower_id):
		return
	selected_tower_id = tower_id
	build_mode_active = true
	var tower_data: Dictionary = _get_selected_tower_data()
	selected_tower_changed.emit(tower_data)
	build_mode_changed.emit(true, tower_data)


func cancel_build_mode() -> void:
	build_mode_active = false
	build_mode_changed.emit(false, _get_selected_tower_data())


func get_available_tower_data() -> Array:
	var tower_data_list: Array = []
	for tower_id in available_tower_ids:
		var tower_data: Dictionary = DataRepository.get_tower(str(tower_id))
		if not tower_data.is_empty():
			tower_data_list.append(tower_data)
	return tower_data_list


func get_selected_tower_data() -> Dictionary:
	return _get_selected_tower_data()


func is_build_mode_active() -> bool:
	return build_mode_active


func _get_selected_tower_data() -> Dictionary:
	if selected_tower_id == "":
		return {}
	return DataRepository.get_tower(selected_tower_id)


func _refresh_catalog(_era_id: String) -> void:
	available_tower_ids = EraSystem.get_available_towers().duplicate()
	if available_tower_ids.is_empty():
		selected_tower_id = ""
		build_mode_active = false
		tower_catalog_changed.emit([])
		selected_tower_changed.emit({})
		build_mode_changed.emit(false, {})
		return
	if selected_tower_id == "" or not available_tower_ids.has(selected_tower_id):
		selected_tower_id = str(available_tower_ids[0])
	tower_catalog_changed.emit(get_available_tower_data())
	var tower_data: Dictionary = _get_selected_tower_data()
	selected_tower_changed.emit(tower_data)
	build_mode_changed.emit(build_mode_active, tower_data)


func _get_placement_error(build_position: Vector2) -> String:
	if build_position.x < edge_build_margin or build_position.y < edge_build_margin:
		return LocalizationManager.tr_text("ui.too_edge")
	if build_position.x > map_width - edge_build_margin or build_position.y > map_height - edge_build_margin:
		return LocalizationManager.tr_text("ui.too_edge")

	var core: Node2D = get_node_or_null(core_path)
	if core != null and build_position.distance_to(core.global_position) < core_exclusion_radius:
		return LocalizationManager.tr_text("ui.too_core")

	var tower_container: Node = get_node_or_null(tower_parent)
	if tower_container != null:
		for tower in tower_container.get_children():
			if build_position.distance_to(tower.global_position) < tower_spacing:
				return LocalizationManager.tr_text("ui.too_tower")

	return ""


func _get_localized_tower_name(tower_data: Dictionary) -> String:
	return LocalizationManager.get_entity_name("tower", str(tower_data.get("id", "")), str(tower_data.get("name", "Tower")))
