extends Node2D

const MAP_SIZE := Vector2(3200.0, 3200.0)

@onready var battlefield: Polygon2D = $World/Battlefield
@onready var border: Line2D = $World/Border
@onready var outer_ring: Line2D = $World/OuterRing
@onready var core_area: Area2D = $World/Core
@onready var core_visual: Polygon2D = $World/Core/Visual
@onready var core_halo: Line2D = $World/Core/Halo
@onready var wave_manager = $WaveManager
@onready var build_system = $BuildSystem


func _ready() -> void:
	randomize()
	_setup_battlefield()
	GameState.reset_run(DataRepository.get_waves().size())
	GameState.set_status("Defend the core from all directions")

	build_system.build_feedback.connect(_on_build_feedback)
	wave_manager.run_cleared.connect(_on_run_cleared)
	wave_manager.wave_started.connect(_on_wave_started)
	GameState.game_over_changed.connect(_on_game_over_changed)
	EraSystem.era_changed.connect(_on_era_changed)

	_apply_era_theme(EraSystem.get_current_era())
	wave_manager.start_run()


func _setup_battlefield() -> void:
	var rect_points := PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2(MAP_SIZE.x, 0.0),
		Vector2(MAP_SIZE.x, MAP_SIZE.y),
		Vector2(0.0, MAP_SIZE.y)
	])
	battlefield.polygon = rect_points
	border.clear_points()
	for point in rect_points:
		border.add_point(point)
	border.add_point(rect_points[0])
	_rebuild_ring(outer_ring, 1320.0, 64)

	var core_position := MAP_SIZE / 2.0
	core_area.global_position = core_position


func _on_build_feedback(message: String) -> void:
	GameState.set_status(message)


func _on_run_cleared() -> void:
	GameState.mark_victory()


func _on_wave_started(wave_number: int, _total_waves: int) -> void:
	var current_era: Dictionary = EraSystem.get_current_era()
	var transition_wave: int = int(current_era.get("transition_at_wave", -1))
	if transition_wave > 0 and wave_number == transition_wave:
		EraSystem.switch_era("trade")


func _on_game_over_changed(_victory: bool, _message: String) -> void:
	# HUD reacts through GameState signals; this stays as an extension hook.
	pass


func _on_era_changed(new_era_id: String) -> void:
	var era: Dictionary = EraSystem.get_current_era()
	_apply_era_theme(era)
	_upgrade_existing_towers(era)
	GameState.set_status("Era switched to %s" % new_era_id)


func _rebuild_ring(target: Line2D, radius: float, steps: int) -> void:
	target.clear_points()
	for step in range(steps + 1):
		var angle := TAU * float(step) / float(steps)
		target.add_point(MAP_SIZE / 2.0 + Vector2(cos(angle), sin(angle)) * radius)


func _apply_era_theme(era: Dictionary) -> void:
	var world_theme: Dictionary = era.get("world_theme", {})
	if world_theme.has("battlefield"):
		battlefield.color = Color(world_theme.get("battlefield", "#0d1b2a"))
	if world_theme.has("border"):
		border.default_color = Color(world_theme.get("border", "#7bdff299"))
	if world_theme.has("ring"):
		outer_ring.default_color = Color(world_theme.get("ring", "#f4d35e33"))
	if world_theme.has("core"):
		core_visual.color = Color(world_theme.get("core", "#ff5a5f"))
	if world_theme.has("halo"):
		core_halo.default_color = Color(world_theme.get("halo", "#f4d35ecc"))


func _upgrade_existing_towers(era: Dictionary) -> void:
	var replacements: Dictionary = era.get("tower_replacements", {})
	if replacements.is_empty():
		return
	for tower in $World/Towers.get_children():
		if not is_instance_valid(tower):
			continue
		var current_tower_id: String = str(tower.get("tower_id"))
		var next_tower_id: String = str(replacements.get(current_tower_id, ""))
		if next_tower_id == "":
			continue
		var tower_data: Dictionary = DataRepository.get_tower(next_tower_id)
		if tower_data.is_empty():
			continue
		if tower.has_method("replace_with"):
			tower.replace_with(tower_data)
