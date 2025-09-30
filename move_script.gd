extends CharacterBody3D

@export var speed := 6.0
@export var jump_force := 12.0
@export var gravity := -30.0

var velocity: Vector3

func _physics_process(delta):
	var input_dir = Vector3.ZERO
	
	input_dir.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	input_dir.z = Input.get_action_strength("move_backward") - Input.get_action_strength("move_forward")
	
	input_dir = input_dir.normalized()
	
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_force
	
	# Apply movement
	var direction = (transform.basis * input_dir).normalized()
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	
	move_and_slide()
