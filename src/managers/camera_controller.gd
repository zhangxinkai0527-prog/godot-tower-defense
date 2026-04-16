extends Camera2D

@export var map_width: float = 3200.0
@export var map_height: float = 3200.0
@export var move_speed: float = 900.0
@export var zoom_step: float = 0.1
@export var min_zoom: float = 0.45
@export var max_zoom: float = 1.4


func _ready() -> void:
	position = Vector2(map_width, map_height) * 0.5
	limit_left = 0
	limit_top = 0
	limit_right = int(map_width)
	limit_bottom = int(map_height)


func _process(delta: float) -> void:
	var movement := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	position += movement * move_speed * delta


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_set_zoom_level(zoom.x - zoom_step)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_set_zoom_level(zoom.x + zoom_step)


func _set_zoom_level(next_zoom: float) -> void:
	var clamped: float = clampf(next_zoom, min_zoom, max_zoom)
	zoom = Vector2(clamped, clamped)
