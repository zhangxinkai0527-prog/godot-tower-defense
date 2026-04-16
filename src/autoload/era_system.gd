extends Node

signal era_changed(new_era_id: String)

var current_era_id: String = "faith"


func _ready() -> void:
	current_era_id = DataRepository.current_era_id
	if not DataRepository.has_era(current_era_id):
		push_warning("Current era %s does not exist, falling back to faith." % current_era_id)
		current_era_id = "faith"


func get_current_era() -> Dictionary:
	var era: Dictionary = DataRepository.get_era(current_era_id)
	if era.is_empty() and current_era_id != "faith":
		return DataRepository.get_era("faith")
	return era


func get_available_towers() -> Array:
	return get_current_era().get("tower_pool", [])


func get_available_enemies() -> Array:
	return get_current_era().get("enemy_pool", [])


func switch_era(next_era_id: String) -> bool:
	if next_era_id == "":
		push_warning("switch_era received an empty era id.")
		return false
	if not DataRepository.has_era(next_era_id):
		push_warning("Tried to switch to unknown era: %s" % next_era_id)
		return false
	current_era_id = next_era_id
	era_changed.emit(current_era_id)
	return true
