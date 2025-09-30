extends Node3D

@export var speed: float = 20.0
@export var max_distance: float = 150.0
var target: Node3D = null
var start_position: Vector3

func _ready() -> void:
	start_position = global_position
	# Connect the signal if not connected in the editor
	if $Knife/Area3D and not $Knife/Area3D.is_connected("body_entered", Callable(self, "_on_area_3d_body_entered")):
		$Knife/Area3D.body_entered.connect(_on_area_3d_body_entered)

func _physics_process(delta: float) -> void:
	var move_dir: Vector3
	if target and target.is_inside_tree():
		move_dir = (target.global_position - global_position).normalized()
	else:
		# Forward direction of the knife (make sure +Z or -Z matches your mesh orientation)
		move_dir = -transform.basis.z  

	global_translate(move_dir * speed * delta)

	if global_position.distance_to(start_position) > max_distance:
		queue_free()

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		var knockback_dir = (body.global_transform.origin - global_transform.origin).normalized()
		body.take_damage(15, knockback_dir)  # pass damage + knockback
		queue_free()
	elif body.is_in_group("obstacle"):
		queue_free()
