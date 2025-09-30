extends Area3D

@onready var parent = get_parent()  # Dio CharacterBody3D

func _ready() -> void:
	connect("body_entered", Callable(self, "_on_body_entered"))

func _on_body_entered(body: Node) -> void:
	# Check if the collider is an attack
	if body.is_in_group("player_attack"):  # group your attack hitboxes
		if parent.has_method("take_damage"):
			parent.take_damage(10, body.global_transform.basis.z)
