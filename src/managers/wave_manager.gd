extends Node

signal wave_started(wave_number: int, total_waves: int)
signal run_cleared()
signal enemy_count_changed(active_count: int)

@export var enemy_scene: PackedScene
@export var enemy_parent: NodePath
@export var core_path: NodePath
@export var map_width: float = 3200.0
@export var map_height: float = 3200.0
@export var spawn_margin: float = 80.0

var active_enemy_count: int = 0
var total_waves: int = 0
var _spawns_finished: bool = false
var _run_started: bool = false


func start_run() -> void:
	if _run_started:
		return
	_run_started = true
	active_enemy_count = 0
	_spawns_finished = false
	var wave_data: Array = DataRepository.get_waves()
	total_waves = wave_data.size()
	await _run_waves(wave_data)


func _run_waves(wave_data: Array) -> void:
	for index in range(wave_data.size()):
		if GameState.is_game_over():
			return

		var wave: Dictionary = wave_data[index]
		GameState.award_wave_stipend(index + 1)
		GameState.set_wave(index + 1, wave_data.size())
		GameState.set_status("Wave %d incoming" % (index + 1))
		wave_started.emit(index + 1, wave_data.size())

		await get_tree().create_timer(float(wave.get("start_delay", 1.0))).timeout
		for entry in wave.get("entries", []):
			var enemy_id := str(entry.get("enemy_id", ""))
			var count := int(entry.get("count", 0))
			for _spawn_index in range(count):
				if GameState.is_game_over():
					return
				_spawn_enemy(enemy_id)
				await get_tree().create_timer(float(wave.get("interval", 0.8))).timeout

	_spawns_finished = true
	_try_finish_run()


func _spawn_enemy(enemy_id: String) -> void:
	if enemy_scene == null:
		push_error("WaveManager is missing enemy_scene.")
		return

	var enemy_container: Node = get_node_or_null(enemy_parent)
	if enemy_container == null:
		push_error("WaveManager could not find the enemy parent node.")
		return

	var core: Node2D = get_node_or_null(core_path)
	if core == null:
		push_error("WaveManager could not find the core node.")
		return

	var enemy_data: Dictionary = DataRepository.get_enemy(enemy_id)
	if enemy_data.is_empty():
		push_error("Enemy config not found: %s" % enemy_id)
		return

	var allowed_enemies: Array = EraSystem.get_available_enemies()
	if not allowed_enemies.is_empty() and not allowed_enemies.has(enemy_id):
		push_warning("Enemy %s is not in the current era pool and was skipped." % enemy_id)
		return

	var enemy = enemy_scene.instantiate()
	enemy_container.add_child(enemy)
	var spawn_position: Vector2 = _pick_spawn_position()
	if enemy.has_method("setup"):
		enemy.setup(enemy_data, spawn_position, core.global_position)
	enemy.enemy_died.connect(_on_enemy_died)
	enemy.enemy_reached_goal.connect(_on_enemy_reached_goal)
	active_enemy_count += 1
	enemy_count_changed.emit(active_enemy_count)


func _on_enemy_died(_enemy: Node2D, reward: int) -> void:
	active_enemy_count = max(active_enemy_count - 1, 0)
	GameState.gain_gold(reward)
	enemy_count_changed.emit(active_enemy_count)
	_try_finish_run()


func _on_enemy_reached_goal(_enemy: Node2D) -> void:
	active_enemy_count = max(active_enemy_count - 1, 0)
	GameState.damage_base(1)
	enemy_count_changed.emit(active_enemy_count)
	_try_finish_run()


func _try_finish_run() -> void:
	if not _spawns_finished:
		return
	if active_enemy_count > 0:
		return
	if GameState.is_game_over():
		return
	run_cleared.emit()


func _pick_spawn_position() -> Vector2:
	var side := randi() % 4
	if side == 0:
		return Vector2(randf_range(0.0, map_width), spawn_margin)
	if side == 1:
		return Vector2(map_width - spawn_margin, randf_range(0.0, map_height))
	if side == 2:
		return Vector2(randf_range(0.0, map_width), map_height - spawn_margin)
	return Vector2(spawn_margin, randf_range(0.0, map_height))
