extends Node2D

@onready var base_visual: Polygon2D = $BaseVisual
@onready var range_ring: Line2D = $RangeRing
@onready var effect_root: Node2D = $EffectRoot
@onready var attack_beam: Line2D = $EffectRoot/AttackBeam
@onready var impact_ring: Line2D = $EffectRoot/ImpactRing
@onready var support_wave: Line2D = $EffectRoot/SupportWave
@onready var hit_area: Area2D = $HitArea

var tower_id: String = ""
var tower_name: String = ""
var description_text: String = ""
var cost: int = 0
var range_radius: float = 180.0
var attack_damage: float = 10.0
var attack_speed: float = 1.0
var targeting: String = "first"
var effect_tags: Array = []
var era_id: String = ""
var tower_kind: String = "single"
var splash_radius: float = 0.0
var chain_count: int = 0
var chain_range: float = 0.0
var chain_falloff: float = 1.0
var growth_per_kill: float = 0.0
var growth_bonus_damage: float = 0.0
var aura_radius: float = 0.0
var buff_attack_multiplier: float = 1.0
var buff_speed_multiplier: float = 1.0
var cooldown_remaining: float = 0.0
var pulse_time: float = 0.0
var beam_time_remaining: float = 0.0
var impact_time_remaining: float = 0.0
var support_time_remaining: float = 0.0


func _ready() -> void:
	add_to_group("towers")
	_rebuild_range_ring()
	attack_beam.visible = false
	impact_ring.visible = false
	support_wave.visible = false
	hit_area.input_event.connect(_on_hit_area_input_event)


func setup(data: Dictionary) -> void:
	tower_id = str(data.get("id", "tower"))
	tower_name = str(data.get("name", tower_id))
	description_text = str(data.get("description", ""))
	cost = int(data.get("cost", 0))
	range_radius = float(data.get("range", 180.0))
	attack_damage = float(data.get("damage", 10.0))
	attack_speed = float(data.get("attack_speed", 1.0))
	targeting = str(data.get("targeting", "first"))
	era_id = str(data.get("era_id", ""))
	tower_kind = str(data.get("tower_kind", "single"))
	splash_radius = float(data.get("splash_radius", 0.0))
	chain_count = int(data.get("chain_count", 0))
	chain_range = float(data.get("chain_range", 0.0))
	chain_falloff = float(data.get("chain_falloff", 1.0))
	growth_per_kill = float(data.get("growth_per_kill", 0.0))
	aura_radius = float(data.get("aura_radius", 0.0))
	buff_attack_multiplier = float(data.get("buff_attack_multiplier", 1.0))
	buff_speed_multiplier = float(data.get("buff_speed_multiplier", 1.0))
	effect_tags = data.get("effect_tags", [])
	_apply_visuals(data.get("visual", {}))
	_rebuild_range_ring()
	_reset_effect_colors()


func _process(delta: float) -> void:
	if GameState.is_game_over():
		return
	if pulse_time > 0.0:
		pulse_time = max(pulse_time - delta, 0.0)
		base_visual.scale = Vector2.ONE * lerp(1.0, 1.12, pulse_time / 0.12)
	else:
		base_visual.scale = Vector2.ONE

	if tower_kind == "buff":
		pulse_time = 0.2
		_update_support_wave(delta)
		return

	_update_attack_effects(delta)

	cooldown_remaining = max(cooldown_remaining - delta, 0.0)
	if cooldown_remaining > 0.0:
		return

	var target = _pick_target()
	if target == null:
		return

	_perform_attack(target)
	cooldown_remaining = 1.0 / max(_get_effective_attack_speed(), 0.01)
	pulse_time = 0.12


func _pick_target():
	var enemies: Array = get_tree().get_nodes_in_group("enemies")
	var chosen = null
	var chosen_progress := -1.0
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		var distance := global_position.distance_to(enemy.global_position)
		if distance > range_radius:
			continue
		var enemy_progress := 0.0
		if enemy.has_method("get_target_progress"):
			enemy_progress = float(enemy.get_target_progress())
		if targeting == "first":
			if enemy_progress > chosen_progress:
				chosen = enemy
				chosen_progress = enemy_progress
		elif chosen == null:
			chosen = enemy
	return chosen


func _perform_attack(target) -> void:
	if target == null:
		return

	var damage: float = _get_effective_attack_damage()

	if tower_kind == "aoe":
		_show_impact_at(global_position, range_radius, Color("#ff8c69"))
		for enemy in _get_enemies_in_radius(global_position, range_radius):
			_register_kill(enemy.apply_damage(damage))
		return

	_show_beam_to(target.global_position)

	if tower_kind == "chain":
		var chain_targets: Array = _build_chain_targets(target)
		var current_damage: float = damage
		_show_chain_effect(chain_targets)
		for enemy in chain_targets:
			_register_kill(enemy.apply_damage(current_damage))
			current_damage *= chain_falloff
		return

	_register_kill(target.apply_damage(damage))


func _build_chain_targets(first_target) -> Array:
	var chain_targets: Array = []
	chain_targets.append(first_target)
	var available: Array = _get_tree_enemies()

	while chain_targets.size() < max(chain_count, 1):
		var anchor := chain_targets[chain_targets.size() - 1] as Node2D
		if anchor == null:
			break

		var next_enemy = null
		var nearest_distance: float = INF

		for enemy in available:
			if chain_targets.has(enemy):
				continue

			var enemy_node := enemy as Node2D
			if enemy_node == null:
				continue

			var distance: float = anchor.global_position.distance_to(enemy_node.global_position)
			if distance > chain_range:
				continue

			if distance < nearest_distance:
				nearest_distance = distance
				next_enemy = enemy

		if next_enemy == null:
			break

		chain_targets.append(next_enemy)

	return chain_targets


func _get_enemies_in_radius(center: Vector2, radius: float) -> Array:
	var matches: Array = []
	for enemy in _get_tree_enemies():
		if center.distance_to(enemy.global_position) <= radius:
			matches.append(enemy)
	return matches


func _get_tree_enemies() -> Array:
	var valid_enemies: Array = []
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy):
			valid_enemies.append(enemy)
	return valid_enemies


func _get_effective_attack_damage() -> float:
	var damage_multiplier: float = 1.0
	for tower in _get_support_towers():
		damage_multiplier *= float(tower.buff_attack_multiplier)
	return attack_damage * damage_multiplier + growth_bonus_damage


func _get_effective_attack_speed() -> float:
	var speed_multiplier: float = 1.0
	for tower in _get_support_towers():
		speed_multiplier *= float(tower.buff_speed_multiplier)
	return attack_speed * speed_multiplier


func _get_support_towers() -> Array:
	var support_towers: Array = []
	for tower in get_tree().get_nodes_in_group("towers"):
		if not is_instance_valid(tower) or tower == self:
			continue
		if str(tower.tower_kind) != "buff":
			continue
		if tower.global_position.distance_to(global_position) > float(tower.aura_radius):
			continue
		support_towers.append(tower)
	return support_towers


func _register_kill(killed: bool) -> void:
	if not killed:
		return
	if growth_per_kill > 0.0:
		growth_bonus_damage += growth_per_kill
		base_visual.scale = Vector2.ONE * min(1.0 + growth_bonus_damage * 0.015, 1.5)


func _rebuild_range_ring() -> void:
	if range_ring == null:
		return
	range_ring.clear_points()
	var steps := 32
	for step in range(steps + 1):
		var angle := TAU * float(step) / float(steps)
		var display_radius := range_radius
		if tower_kind == "buff" and aura_radius > 0.0:
			display_radius = aura_radius
		range_ring.add_point(Vector2(cos(angle), sin(angle)) * display_radius)
	range_ring.visible = true


func replace_with(data: Dictionary) -> void:
	setup(data)


func _apply_visuals(visual: Dictionary) -> void:
	if base_visual != null and visual.has("body_color"):
		base_visual.color = Color(visual.get("body_color", "#f4d35e"))
	if range_ring != null and visual.has("range_color"):
		range_ring.default_color = Color(visual.get("range_color", "#f4d35e40"))
	var visual_scale: float = float(visual.get("scale", 1.0))
	scale = Vector2.ONE * visual_scale


func _show_beam_to(target_position: Vector2) -> void:
	attack_beam.clear_points()
	attack_beam.add_point(Vector2.ZERO)
	attack_beam.add_point(to_local(target_position))
	attack_beam.visible = true
	beam_time_remaining = 0.08


func _show_impact_at(world_position: Vector2, radius: float, color: Color) -> void:
	impact_ring.clear_points()
	var steps: int = 20
	for step in range(steps + 1):
		var angle: float = TAU * float(step) / float(steps)
		impact_ring.add_point(to_local(world_position) + Vector2(cos(angle), sin(angle)) * max(radius, 28.0))
	impact_ring.default_color = color
	impact_ring.visible = true
	impact_time_remaining = 0.18


func _show_chain_effect(chain_targets: Array) -> void:
	attack_beam.clear_points()
	attack_beam.add_point(Vector2.ZERO)
	for enemy in chain_targets:
		attack_beam.add_point(to_local(enemy.global_position))
	attack_beam.default_color = Color("#7bdff2")
	attack_beam.visible = true
	beam_time_remaining = 0.12


func _update_attack_effects(delta: float) -> void:
	if beam_time_remaining > 0.0:
		beam_time_remaining = max(beam_time_remaining - delta, 0.0)
		if beam_time_remaining == 0.0:
			attack_beam.visible = false
			_reset_effect_colors()
	if impact_time_remaining > 0.0:
		impact_time_remaining = max(impact_time_remaining - delta, 0.0)
		impact_ring.width = lerp(7.0, 1.0, 1.0 - (impact_time_remaining / 0.18))
		if impact_time_remaining == 0.0:
			impact_ring.visible = false


func _update_support_wave(delta: float) -> void:
	support_time_remaining = wrapf(support_time_remaining + delta, 0.0, 1.2)
	var radius: float = lerpf(40.0, aura_radius, support_time_remaining / 1.2)
	support_wave.clear_points()
	var steps: int = 24
	for step in range(steps + 1):
		var angle: float = TAU * float(step) / float(steps)
		support_wave.add_point(Vector2(cos(angle), sin(angle)) * radius)
	support_wave.visible = true
	var support_modulate: Color = support_wave.modulate
	support_modulate.a = lerpf(0.55, 0.05, support_time_remaining / 1.2)
	support_wave.modulate = support_modulate


func _reset_effect_colors() -> void:
	attack_beam.default_color = base_visual.color
	impact_ring.default_color = base_visual.color
	support_wave.default_color = base_visual.color


func _on_hit_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		get_viewport().set_input_as_handled()
		GameState.set_selection(get_inspect_data())


func get_inspect_data() -> Dictionary:
	var effective_damage: float = _get_effective_attack_damage()
	return {
		"kind": "tower",
		"id": tower_id,
		"name": LocalizationManager.get_entity_name("tower", tower_id, tower_name),
		"description": LocalizationManager.get_entity_desc("tower", tower_id, description_text),
		"stats": {
			"cost": cost,
			"range": int(round(range_radius)),
			"aura_radius": int(round(aura_radius)),
			"damage": effective_damage,
			"base_damage": attack_damage,
			"attack_speed": attack_speed,
			"tower_kind": tower_kind,
			"growth_per_kill": growth_per_kill,
			"growth_bonus_damage": growth_bonus_damage,
			"chain_count": chain_count,
			"buff_attack_multiplier": buff_attack_multiplier,
			"buff_speed_multiplier": buff_speed_multiplier
		}
	}
