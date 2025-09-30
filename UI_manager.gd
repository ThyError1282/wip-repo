extends CanvasLayer

# --- Node references ---
@onready var healthbars = $HUD/HealthBars
@onready var combo_counter = $HUD/ComboCounter
@onready var input_icons = $HUD/InputIcons
@onready var flash_overlay = $HUD/SpecialEffects/FlashOverlay

# --- Combo system ---
var combo: int = 0
var combo_timer: float = 0.0
var combo_reset_time: float = 2.0

func _process(delta: float) -> void:
	# combo timeout
	if combo > 0:
		combo_timer -= delta
		if combo_timer <= 0:
			reset_combo()

# -------------------------
#   HEALTH BAR MANAGEMENT
# -------------------------
func update_health(player: String, new_value: int) -> void:
	var hb = healthbars.get_node_or_null(player + "/HealthBar")
	if hb:
		hb.value = new_value

# -------------------------
#   COMBO COUNTER
# -------------------------
func add_hit() -> void:
	combo += 1
	combo_timer = combo_reset_time
	combo_counter.text = str(combo) + " HITS"

	# bounce animation
	combo_counter.scale = Vector2(1.5, 1.5)
	var tween = create_tween()
	tween.tween_property(combo_counter, "scale", Vector2.ONE, 0.2)

func reset_combo() -> void:
	combo = 0
	combo_counter.text = ""

# -------------------------
#   INPUT ICONS
# -------------------------
func show_button_pressed(button: String) -> void:
	var icon = input_icons.get_node_or_null(button)
	if icon:
		icon.scale = Vector2(1.2, 1.2)

func show_button_released(button: String) -> void:
	var icon = input_icons.get_node_or_null(button)
	if icon:
		icon.scale = Vector2.ONE

# -------------------------
#   FLASH EFFECT
# -------------------------
func flash() -> void:
	flash_overlay.color.a = 1.0
	var tween = create_tween()
	tween.tween_property(flash_overlay, "color:a", 0.0, 0.5)
