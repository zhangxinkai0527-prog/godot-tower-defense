extends Node2D

signal enemy_died(enemy: Node2D, reward: int)
signal enemy_reached_goal(enemy: Node2D)

@onready var hull: Polygon2D = $Hull
@onready var hp_label: Label = $HPLabel
@onready var status_ring: Line2D = $StatusRing
@onready var pulse_ring: Line2D = $PulseRing
@onready var hit_area: Area2D = $HitArea

var enemy_id: String = ""
var enemy_name: String = ""
var description_text: String = ""
var max_hp: float = 1.0
var hp: float = 1.0
var speed: float = 60.0
var reward: int = 1
var tags: Array = []
var era_id: String = ""
var is_resolved: bool = false
var core_position: Vector2 = Vector2.ZERO
var spawn_position: Vector2 = Vector2.ZERO
var progress_ratio: float = 0.0
var armor_multiplier: float = 1.0
var current_speed_multiplier: float = 1.0
var sprint_cooldown: float = 0.0
var sprint_duration: float = 0.0
var support_cooldown: float = 0.0
var support_pulse_time: float = 0.0


func _ready() -> void:
	add_to_group("enemies")
	_update_hp_label()
	_configure_status_ring()
	pulse_ring.visible = false
	hit_area.input_event.connect(_on_hit_area_input_event)


func setup(data: Dictionary, start_position: Vector2, target_position: Vector2) -> void:
	enemy_id = str(data.get("id", "unknown_enemy"))
	enemy_name = str(data.get("name", enemy_id))
	description_text = str(data.get("description", ""))
	max_hp = float(data.get("max_hp", 1.0))
	hp = max_hp
	speed = float(data.get("speed", 60.0))
	reward = int(data.get("reward", 1))
	tags = data.get("tags", [])
	era_id = str(data.get("era_id", ""))
	spawn_position = start_position
	core_position = target_position
	global_position = start_position
	_configure_special_traits()
	_update_visual(data.get("visual", {}))
	_update_hp_label()


func _process(delta: float) -> void:
	if is_resolved or GameState.is_game_over():
		return
	_update_special_behavior(delta)
	var to_core := core_position - global_position
	var distance := to_core.length()
	var move_speed: float = speed * current_speed_multiplier
	if distance <= move_speed * delta:
		_resolve_goal()
		return

	if distance > 0.0:
		global_position += to_core.normalized() * move_speed * delta
		rotation = to_core.angle()

	var total_distance := spawn_position.distance_to(core_position)
	if total_distance > 0.0:
		progress_ratio = clamp(1.0 - (global_position.distance_to(core_position) / total_distance), 0.0, 1.0)


func apply_damage(amount: float) -> bool:
	if is_resolved:
		return false
	hp = max(hp - amount * armor_multiplier, 0.0)
	_update_hp_label()
	hull.scale = Vector2.ONE * 1.15
	if hp <= 0.0:
		_resolve_death()
		return true
	return false


func get_hp_ratio() -> float:
	if max_hp <= 0.0:
		return 0.0
	return hp / max_hp


func get_target_progress() -> float:
	return progress_ratio


func _resolve_death() -> void:
	if is_resolved:
		return
	is_resolved = true
	enemy_died.emit(self, reward)
	queue_free()


func _resolve_goal() -> void:
	if is_resolved:
		return
	is_resolved = true
	global_position = core_position
	enemy_reached_goal.emit(self)
	queue_free()


func _update_visual(visual: Dictionary) -> void:
	var tint := Color(0.48, 0.87, 0.95)
	if visual.has("color"):
		tint = Color(visual.get("color", "#7bdff2"))
	elif tags.has("armored"):
		tint = Color(0.96, 0.83, 0.37)
	elif tags.has("elite"):
		tint = Color(0.86, 0.51, 0.94)
	hull.color = tint
	scale = Vector2.ONE * float(visual.get("scale", 1.0))
	status_ring.default_color = tint
	pulse_ring.default_color = tint


func _update_hp_label() -> void:
	if hp_label == null:
		return
	hp_label.text = "%s/%s" % [int(ceil(hp)), int(max_hp)]
	hull.scale = hull.scale.lerp(Vector2.ONE, 0.18)


func _configure_special_traits() -> void:
	armor_multiplier = 1.0
	current_speed_multiplier = 1.0
	sprint_cooldown = randf_range(1.8, 3.2)
	sprint_duration = 0.0
	support_cooldown = randf_range(2.5, 4.2)
	support_pulse_time = 0.0

	if tags.has("armored"):
		armor_multiplier = 0.68
		status_ring.visible = true
		status_ring.width = 3.0
	elif tags.has("support"):
		status_ring.visible = true
		status_ring.width = 2.0
	elif tags.has("fast"):
		status_ring.visible = true
		status_ring.width = 2.0
	else:
		status_ring.visible = false


func _configure_status_ring() -> void:
	status_ring.clear_points()
	pulse_ring.clear_points()
	var steps: int = 20
	for step in range(steps + 1):
		var angle: float = TAU * float(step) / float(steps)
		var point := Vector2(cos(angle), sin(angle)) * 18.0
		status_ring.add_point(point)
		pulse_ring.add_point(point)


func _update_special_behavior(delta: float) -> void:
	current_speed_multiplier = 1.0
	pulse_ring.visible = false

	if tags.has("fast"):
		_update_fast_behavior(delta)
	if tags.has("support"):
		_update_support_behavior(delta)

	if tags.has("armored"):
		status_ring.rotation += delta * 0.7
	elif tags.has("fast"):
		status_ring.rotation += delta * 2.0
	elif tags.has("support"):
		status_ring.rotation -= delta * 1.5


func _update_fast_behavior(delta: float) -> void:
	if sprint_duration > 0.0:
		sprint_duration = max(sprint_duration - delta, 0.0)
		current_speed_multiplier = 1.65
		pulse_ring.visible = true
		pulse_ring.scale = Vector2.ONE * 1.15
		var sprint_modulate: Color = pulse_ring.modulate
		sprint_modulate.a = 0.7
		pulse_ring.modulate = sprint_modulate
		return

	sprint_cooldown = max(sprint_cooldown - delta, 0.0)
	if sprint_cooldown == 0.0:
		sprint_duration = 0.7
		sprint_cooldown = randf_range(2.4, 4.0)


func _update_support_behavior(delta: float) -> void:
	support_cooldown = max(support_cooldown - delta, 0.0)
	if support_pulse_time > 0.0:
		support_pulse_time = max(support_pulse_time - delta, 0.0)
		pulse_ring.visible = true
		pulse_ring.scale = Vector2.ONE * lerpf(1.0, 4.8, 1.0 - (support_pulse_time / 0.45))
		var support_modulate: Color = pulse_ring.modulate
		support_modulate.a = lerpf(0.6, 0.0, 1.0 - (support_pulse_time / 0.45))
		pulse_ring.modulate = support_modulate
		return

	if support_cooldown > 0.0:
		return

	support_cooldown = randf_range(3.2, 5.0)
	support_pulse_time = 0.45
	for enemy in get_tree().get_nodes_in_group("enemies"):
		var enemy_node := enemy as Node2D
		if enemy_node == null or enemy_node == self:
			continue
		if global_position.distance_to(enemy_node.global_position) > 180.0:
			continue
		if enemy.has_method("receive_support_pulse"):
			enemy.receive_support_pulse()


func receive_support_pulse() -> void:
	hp = min(hp + 8.0, max_hp)
	current_speed_multiplier = max(current_speed_multiplier, 1.18)
	_update_hp_label()
	pulse_ring.visible = true
	pulse_ring.scale = Vector2.ONE * 1.6
	var receive_modulate: Color = pulse_ring.modulate
	receive_modulate.a = 0.45
	pulse_ring.modulate = receive_modulate


func _on_hit_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		get_viewport().set_input_as_handled()
		GameState.set_selection(get_inspect_data())


func get_inspect_data() -> Dictionary:
	return {
		"kind": "enemy",
		"id": enemy_id,
		"name": LocalizationManager.get_entity_name("enemy", enemy_id, enemy_name),
		"description": LocalizationManager.get_entity_desc("enemy", enemy_id, description_text),
		"stats": {
			"health": int(ceil(hp)),
			"max_health": int(max_hp),
			"speed": int(round(speed)),
			"reward": reward,
			"tags": tags.duplicate()
		}
	}
