extends TextureRect

var target: Node3D
var camera: Camera3D

func _process(_delta: float) -> void:
	if not target or not camera: return
	if not target.is_inside_tree(): return

	var screen_pos = camera.unproject_position(target.global_position + Vector3(0, 2, 0))
	position = screen_pos - size * 0.5
