extends CharacterBody3D

# --- Movement parameters ---
@export var walk_speed: float = -6.0
@export var run_speed: float = -12.0
@export var jump_force: float = 8.0
@export var gravity: float = 30.0
@export var turn_speed: float = 8.0
@export var air_control: float = 0.5

# --- Attack ---
@export var punch_cooldown: float = 0.4
@export var combo_cooldown: float = 0.5
var attack_timer_punch: float = 0.0
var combo_stage: int = 0
var combo_timer: float = 0.0

# --- Health / Hit System ---
@export var max_health: int = 100
var health: int = max_health
@export var hit_stun_duration: float = 0.5
@export var knockback_force: float = 8.0
var hit_stun_timer: float = 0.0
var invincible: bool = false

# --- Nodes ---
@onready var anim: AnimationPlayer = $rig/AnimationPlayer
@onready var rig: Node3D = $rig
@onready var cam_origin: Node3D = $CamOrigin
@onready var spring_arm: SpringArm3D = $CamOrigin/SpringArm3D
@onready var camera: Camera3D = $CamOrigin/SpringArm3D/Camera3D
@onready var fist_hitbox: Area3D = $"Star Platinum (part 3)/Star Platinum (part 3)_arm/FistHitbox"

# --- Camera ---
var camera_offset: Vector3 = Vector3(0, 2.5, 4.5)
var camera_smoothness: float = 8.0
@export var mouse_sensitivity: float = 0.003
var yaw: float = 0.0
var pitch: float = 10.0
var smoothed_yaw: float = 0.0
var smoothed_pitch: float = 0.0
var mouse_smoothness: float = 12.0

# --- Input ---
var input_dir: Vector3 = Vector3.ZERO

# --- State ---
enum State { IDLE, WALK, RUN, JUMP, PUNCH, COMBO, HIT }
var state: State = State.IDLE


signal health_changed(current: int, max: int)

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	spring_arm.spring_length = camera_offset.z
	anim.animation_finished.connect(_on_animation_finished)
	fist_hitbox.monitoring = false
	fist_hitbox.connect("body_entered", Callable(self, "_on_fist_body_entered"))
	
	# Emit once at start so the UI syncs
	emit_signal("health_changed", health, max_health)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		yaw -= event.relative.x * mouse_sensitivity
		pitch = clamp(pitch - event.relative.y * mouse_sensitivity, -20, 50)

func _process(delta: float) -> void:
	# Smooth camera behind player
	smoothed_yaw = lerp(smoothed_yaw, yaw, delta * mouse_smoothness)
	smoothed_pitch = lerp(smoothed_pitch, pitch, delta * mouse_smoothness)

	var rot = Basis(Vector3.UP, smoothed_yaw)
	var target_pos = global_transform.origin + rot.z * camera_offset.z + Vector3(0, camera_offset.y, 0)
	cam_origin.global_transform.origin = cam_origin.global_transform.origin.lerp(target_pos, delta * camera_smoothness)

	var look_at_pos = global_transform.origin + Vector3(0, 1.5, 0)
	cam_origin.look_at(look_at_pos, Vector3.UP)

	# Combo timer
	if combo_timer > 0:
		combo_timer -= delta
	else:
		combo_stage = 0

func _physics_process(delta: float) -> void:
	# Handle hit stun first
	if state == State.HIT:
		hit_stun_timer -= delta
		if hit_stun_timer <= 0:
			invincible = false
			state = State.IDLE
		move_and_slide()
		play_animation()
		return

	handle_input()
	attack_timer_punch = max(attack_timer_punch - delta, 0)

	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Move
	move_and_slide()

	# Smooth rotation to movement
	if input_dir.length() > 0.1 and state not in [State.PUNCH, State.COMBO]:
		face_direction(input_dir, delta)

	play_animation()

func handle_input() -> void:
	var move_input = Input.get_vector("left", "right", "up", "down")

	# Camera-relative movement
	var cam_rot = Basis(Vector3.UP, smoothed_yaw)
	var forward = -cam_rot.z   # ensure forward = -Z
	var right = -cam_rot.x

	input_dir = (forward * move_input.y + right * move_input.x)
	if input_dir.length() > 0:
		input_dir = input_dir.normalized()
	else:
		input_dir = Vector3.ZERO

	var speed = run_speed if Input.is_action_pressed("run") else walk_speed

	# --- Attack / Combo ---
	if Input.is_action_just_pressed("basic_attack") and attack_timer_punch <= 0:
		if combo_stage == 0:
			state = State.PUNCH
			attack_timer_punch = punch_cooldown
			combo_stage = 1
			combo_timer = combo_cooldown
		elif combo_stage == 1:
			state = State.COMBO
			attack_timer_punch = punch_cooldown
			combo_stage = 2
			combo_timer = combo_cooldown
		return

	# --- Jump ---
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_force
		state = State.JUMP
		return

	# --- Movement ---
	if state not in [State.PUNCH, State.COMBO]:
		if input_dir.length() > 0:
			if is_on_floor():
				velocity.x = input_dir.x * speed
				velocity.z = input_dir.z * speed
				state = State.RUN if speed == run_speed else State.WALK
			else:
				velocity.x = lerp(velocity.x, input_dir.x * speed, air_control)
				velocity.z = lerp(velocity.z, input_dir.z * speed, air_control)
		else:
			if is_on_floor():
				velocity.x = lerp(velocity.x, 0.0, 0.2)
				velocity.z = lerp(velocity.z, 0.0, 0.2)
				state = State.IDLE

	# Reset jump
	if is_on_floor() and state == State.JUMP:
		state = State.IDLE

func face_direction(direction: Vector3, delta: float) -> void:
	if direction.length() < 0.1:
		return
	var target = global_transform.origin + direction
	var new_basis = global_transform.looking_at(target, Vector3.UP).basis
	global_transform.basis = global_transform.basis.slerp(new_basis, turn_speed * delta)

func play_animation() -> void:
	match state:
		State.IDLE:
			anim.play("idle", 0.2)
		State.WALK:
			anim.play("walk", 0.15)
		State.RUN:
			anim.play("run", 0.15)
		State.JUMP:
			anim.play("jump", 0.1)
		State.PUNCH:
			anim.play("star_punch", 0.05)
			fist_hitbox.monitoring = true
		State.COMBO:
			anim.play("combo_punch", 0.05)
			fist_hitbox.monitoring = true
		State.HIT:
			anim.play("hit", 0.05)

# --- Combat functions ---
func take_damage(amount: int, knockback_dir: Vector3 = Vector3.ZERO) -> void:
	if invincible:
		return

	health -= amount
	Global.set_health("player", health)  # ✅ Update global manager

	if health <= 0:
		die()
		return

	state = State.HIT
	hit_stun_timer = hit_stun_duration
	invincible = true

	# Knockback
	if knockback_dir != Vector3.ZERO:
		velocity = knockback_dir.normalized() * knockback_force
		velocity.y = jump_force * 0.4  # small lift

	play_animation()

func die() -> void:
	print("Player died")
	Global.set_health("player", 0)  # ✅ force sync with UI
	Global.score = 0
	emit_signal("score_changed", 0)
	get_tree().change_scene_to_file("res://game_over.tscn")

func star_punch() -> void:
	print("ORA! Jotaro punches!")

func _on_animation_finished(anim_name: String) -> void:
	fist_hitbox.monitoring = false
	if anim_name in ["star_punch", "combo_punch"]:
		var speed = run_speed if Input.is_action_pressed("run") else walk_speed
		if input_dir.length() > 0:
			state = State.RUN if speed == run_speed else State.WALK
		elif is_on_floor():
			state = State.IDLE

func _on_fist_body_entered(body: Node) -> void:
	if body.has_method("take_damage"):
		var damage = 10
		body.take_damage(damage, (body.global_transform.origin - global_transform.origin).normalized())
