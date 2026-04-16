extends Node

const TOWERS_PATH := "res://data/towers.json"
const ENEMIES_PATH := "res://data/enemies.json"
const WAVES_PATH := "res://data/waves.json"
const ERAS_PATH := "res://data/eras.json"

var towers_by_id: Dictionary = {}
var enemies_by_id: Dictionary = {}
var waves: Array = []
var eras_by_id: Dictionary = {}
var current_era_id: String = "faith"


func _ready() -> void:
	load_all()


func load_all() -> void:
	towers_by_id = _index_by_id(_load_array_file(TOWERS_PATH, "towers"))
	enemies_by_id = _index_by_id(_load_array_file(ENEMIES_PATH, "enemies"))
	waves = _load_array_file(WAVES_PATH, "waves")
	var eras_payload: Dictionary = _load_json_file(ERAS_PATH)
	if eras_payload.has("current_era"):
		current_era_id = str(eras_payload["current_era"])
	else:
		push_error("eras.json is missing current_era, falling back to faith.")
	current_era_id = current_era_id if current_era_id != "" else "faith"
	eras_by_id = _index_by_id(_extract_array(eras_payload, "eras", ERAS_PATH))


func get_tower(tower_id: String) -> Dictionary:
	return towers_by_id.get(tower_id, {}).duplicate(true)


func get_enemy(enemy_id: String) -> Dictionary:
	return enemies_by_id.get(enemy_id, {}).duplicate(true)


func get_waves() -> Array:
	return waves.duplicate(true)


func get_era(era_id: String) -> Dictionary:
	return eras_by_id.get(era_id, {}).duplicate(true)


func has_era(era_id: String) -> bool:
	return eras_by_id.has(era_id)


func _load_array_file(path: String, root_key: String) -> Array:
	var payload: Dictionary = _load_json_file(path)
	return _extract_array(payload, root_key, path)


func _load_json_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("Config file does not exist: %s" % path)
		return {}

	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Could not open config file: %s" % path)
		return {}

	var raw: String = file.get_as_text()
	var parsed = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Config file is not a valid JSON object: %s" % path)
		return {}

	return parsed


func _extract_array(payload: Dictionary, root_key: String, source_path: String) -> Array:
	var result: Variant = payload.get(root_key, [])
	if typeof(result) != TYPE_ARRAY:
		push_error("%s -> %s is not an array." % [source_path, root_key])
		return []
	return result


func _index_by_id(items: Array) -> Dictionary:
	var indexed: Dictionary = {}
	for item in items:
		if typeof(item) != TYPE_DICTIONARY:
			push_error("Config entries must be dictionaries.")
			continue
		if not item.has("id"):
			push_error("Config entry is missing an id field: %s" % [str(item)])
			continue
		indexed[str(item["id"])] = item
	return indexed
