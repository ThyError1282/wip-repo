extends AnimationPlayer

func _ready():
	speed_scale = 0.3
	play("star float")
	
func _on_animation_finished(anim_name):
	play("star float")
