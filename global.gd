extends Node

# --- Health + Score ---
var player_health: int = 100
var enemy_health: int = 100
var score: int = 0

# --- State machine (Jotaro + Enemy) ---
var jotaro_state: String = "idle"
var dio_state: String = "idle"

# --- Global dictionary for additional info ---
var game_data: Dictionary = {}  # <-- NEW dictionary

# --- Signals ---
signal health_changed(character: String, new_value: int)
signal state_changed(character: String, new_state: String)
signal score_changed(new_score: int)
signal data_changed(key: String, value)  # optional signal for dictionary updates

# --- Functions to safely update variables ---
func set_health(character: String, value: int) -> void:
	if character == "player":
		player_health = clamp(value, 0, 100)
		emit_signal("health_changed", "player", player_health)
	elif character == "enemy":
		enemy_health = clamp(value, 0, 100)
		emit_signal("health_changed", "enemy", enemy_health)

func change_state(character: String, new_state: String) -> void:
	if character == "player":
		jotaro_state = new_state
	elif character == "enemy":
		dio_state = new_state
	emit_signal("state_changed", character, new_state)

func add_score(amount: int) -> void:
	score += amount
	emit_signal("score_changed", score)

# --- Dictionary helper functions ---
func set_data(key: String, value) -> void:
	game_data[key] = value
	emit_signal("data_changed", key, value)

func get_data(key: String, default_value = null):
	return game_data.get(key, default_value)

func reset() -> void:
	player_health = 100
	enemy_health = 100
	score = 0
	jotaro_state = "idle"
	dio_state = "idle"
