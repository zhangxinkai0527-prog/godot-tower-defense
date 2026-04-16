extends Node

signal resources_changed(gold: int)
signal base_health_changed(current_health: int)
signal wave_changed(current_wave: int, total_waves: int)
signal status_message_changed(message: String)
signal game_over_changed(victory: bool, message: String)
signal bonus_awarded(amount: int, reason: String)
signal selection_changed(selection: Dictionary)

const STARTING_GOLD := 140
const STARTING_BASE_HEALTH := 20
const WAVE_STIPEND := 35

var gold: int = STARTING_GOLD
var base_health: int = STARTING_BASE_HEALTH
var current_wave: int = 0
var total_waves: int = 0
var is_over: bool = false
var is_victory: bool = false
var current_selection: Dictionary = {}


func reset_run(total_wave_count: int) -> void:
	gold = STARTING_GOLD
	base_health = STARTING_BASE_HEALTH
	current_wave = 0
	total_waves = total_wave_count
	is_over = false
	is_victory = false
	resources_changed.emit(gold)
	base_health_changed.emit(base_health)
	wave_changed.emit(current_wave, total_waves)
	status_message_changed.emit(LocalizationManager.tr_text("ui.prepare_defenses"))
	clear_selection()


func can_afford(cost: int) -> bool:
	return gold >= cost


func spend_gold(cost: int) -> bool:
	if cost < 0:
		return true
	if not can_afford(cost):
		return false
	gold -= cost
	resources_changed.emit(gold)
	return true


func gain_gold(amount: int) -> void:
	if amount <= 0:
		return
	gold += amount
	resources_changed.emit(gold)


func award_wave_stipend(wave_number: int) -> void:
	var stipend: int = WAVE_STIPEND
	if wave_number == 1:
		stipend = 20
	gold += stipend
	resources_changed.emit(gold)
	bonus_awarded.emit(stipend, LocalizationManager.tr_text("ui.wave_stipend"))


func damage_base(amount: int) -> void:
	if is_over:
		return
	base_health = max(base_health - amount, 0)
	base_health_changed.emit(base_health)
	if base_health <= 0:
		is_over = true
		is_victory = false
		status_message_changed.emit(LocalizationManager.tr_text("ui.base_lost"))
		game_over_changed.emit(false, LocalizationManager.tr_text("ui.defeat"))


func set_wave(current: int, total: int) -> void:
	current_wave = current
	total_waves = total
	wave_changed.emit(current_wave, total_waves)


func set_status(message: String) -> void:
	status_message_changed.emit(message)


func mark_victory() -> void:
	if is_over:
		return
	is_over = true
	is_victory = true
	status_message_changed.emit(LocalizationManager.tr_text("ui.victory_status"))
	game_over_changed.emit(true, LocalizationManager.tr_text("ui.victory"))


func is_game_over() -> bool:
	return is_over


func set_selection(selection: Dictionary) -> void:
	current_selection = selection.duplicate(true)
	selection_changed.emit(current_selection)


func clear_selection() -> void:
	current_selection = {}
	selection_changed.emit(current_selection)
