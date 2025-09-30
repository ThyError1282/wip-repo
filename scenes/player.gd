extends Sprite2D

var speed = 100

func _input(event):
	if event.is_action_pressed("up"): 
		position += Vector2.UP * speed
	if event.is_action_pressed("down"):
		position += Vector2.DOWN * speed
	if event.is_action_pressed("right"):
		position += Vector2.RIGHT * speed
	if event.is_action_pressed("left"):
		position += Vector2.LEFT * speed
		#break down of whats this is:
		# So i'm just getting this thing's position and adding something to it to move it.
		# however, position is in (x,y), and needs to add vector to your movement to actually do anything
		# so to get around this, I use Vector2.UP or DOWN or whatever, since it's automatically returns the value of
		# (0,-1) for up, (0,1) for down, etc. then I multiply the vector by an amount, and add that entire thing to position
		# oh yea, the event is a variable of whatever you pressed. the if's check what that was.
		#The "up" part in the event.blahblahblah("up") references the thing declared in the inputmap in the project settings, which i made a bunch called up, down,l ri9ght, left
