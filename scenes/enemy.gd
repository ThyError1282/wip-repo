extends CharacterBody3D

# --- Movement parameters ---
@export var walk_speed: float = 4.0
@export var run_speed: float = 6.0
@export var jump_force: float = 5.0
@export var gravity: float = 30.0

# --- Target and attacks ---
@export var target: Node3D
@export var knife_cooldown: float = 2.5

# --- Enemy stats ---
@export var max_health: int = 100
var health: int = max_health
var invincible: bool = false

# --- Nodes ---
@onready var nav: NavigationAgent3D = $NavigationAgent3D
@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var knife_scene = preload("res://knife.tscn")

# --- State machine ---
enum State { IDLE, WALK, RUN, JUMP, THROW, HIT, DEAD }
var state: State = State.IDLE

# --- Attack timers ---
var attack_timer_knife: float = 0.0
var hit_stun_timer: float = 0.0
@export var hit_stun_duration: float = 0.5

# --- Initialization ---
func _ready() -> void:
	if target:
		nav.target_position = target.global_position
	# Set initial health in Global
	Global.set_health("enemy", health)

# --- Main physics loop ---
func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return

	if target and target.is_inside_tree():
		nav.target_position = target.global_position
		var next_point = nav.get_next_path_position()
		var dir = (next_point - global_position).normalized()

		# --- Determine state based on distance ---
		var dist = global_position.distance_to(target.global_position)
		if dist > 30.0:
			state = State.RUN
		elif dist > 20.0:
			state = State.WALK
		else:
			state = State.THROW      # mid/long-range knife attack

		handle_state(dir, delta)

	# --- Update attack timers ---
	attack_timer_knife = max(attack_timer_knife - delta, 0)
	hit_stun_timer = max(hit_stun_timer - delta, 0)
	if hit_stun_timer <= 0 and invincible:
		invincible = false

	# --- Apply gravity ---
	if not is_on_floor():
		velocity.y -= gravity * delta

	move_and_slide()
	play_animation()

# --- State handling ---
func handle_state(dir: Vector3, delta: float) -> void:
	match state:
		State.IDLE:
			velocity.x = lerp(velocity.x, 0, 0.2)
			velocity.z = lerp(velocity.z, 0, 0.2)

		State.WALK:
			velocity.x = dir.x * walk_speed
			velocity.z = dir.z * walk_speed

		State.RUN:
			velocity.x = dir.x * run_speed
			velocity.z = dir.z * run_speed

		State.JUMP:
			if is_on_floor():
				velocity.y = jump_force

		State.THROW:
			velocity.x = 0
			velocity.z = 0
			if attack_timer_knife <= 0:
				var lock_on = randi() % 2 == 0  # 50% chance
				throw_knife(lock_on)
				attack_timer_knife = knife_cooldown

		State.HIT:
			# Small knockback already applied in take_damage()
			pass

		State.DEAD:
			velocity = Vector3.ZERO

# --- Animations ---
func play_animation() -> void:
	match state:
		State.IDLE:
			anim.play("idle")
		State.WALK:
			anim.play("walk")
		State.RUN:
			anim.play("run")
		State.JUMP:
			anim.play("jump")
		State.THROW:
			anim.play("throw_knives")
		State.HIT:
			anim.play("hit")
		State.DEAD:
			anim.play("die")

# --- Knife attack ---
func throw_knife(lock_on: bool) -> void:
	var knife = knife_scene.instantiate()
	get_tree().current_scene.add_child(knife)
	knife.global_transform = $rig/Skeleton3D/dio.global_transform
	if lock_on and target:
		knife.target = target

# --- Take damage ---
func take_damage(amount: int, knockback_dir: Vector3 = Vector3.ZERO) -> void:
	if invincible or state == State.DEAD:
		return

	health -= amount
	Global.set_health("enemy", health)
	Global.add_score(10)  # Add score for each hit

	if health <= 0:
		die()
		return

	state = State.HIT
	hit_stun_timer = hit_stun_duration
	invincible = true

	if knockback_dir != Vector3.ZERO:
		velocity = knockback_dir.normalized() * 10.0
		velocity.y = 2.0

# --- Death ---
func die() -> void:
	if state == State.DEAD:
		return
	state = State.DEAD
	Global.set_health("enemy", 0)
	Global.add_score(100)  # Bonus points for kill
	anim.play("die")
	await anim.animation_finished
	if anim.current_animation == "die":
		get_tree().change_scene_to_file("res://you_win.tscn")
