# EnemyAI.gd
extends CharacterBody3D

@export var projectile_scene: PackedScene
@export var throw_force: float = 10.0
@export var attack_range: float = 8.0
@export var attack_cooldown: float = 2.0

@onready var player = get_tree().get_first_node_in_group("player")
@onready var attack_timer = $AttackTimer

var health: int = 100

func _ready():
	attack_timer.wait_time = attack_cooldown
	attack_timer.timeout.connect(_on_attack_cooldown)

func _physics_process(_delta):
	if not player:
		return
	
	# Simple AI: face player and move towards them
	var direction = (player.global_position - global_position).normalized()
	look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
	
	# Move towards player if outside attack range
	var distance_to_player = global_position.distance_to(player.global_position)
	if distance_to_player > attack_range:
		velocity = direction * 3.0
		move_and_slide()
	
	# Attack if in range and cooldown is ready
	if distance_to_player <= attack_range and attack_timer.is_stopped():
		throw_projectile()
		attack_timer.start()

func throw_projectile():
	if not projectile_scene:
		return
	
	var projectile = projectile_scene.instantiate()
	get_parent().add_child(projectile)
	
	# Position projectile at throw point (you can create a Marker3D for this)
	projectile.global_position = global_position + Vector3(0, 1.5, 0)
	
	# Calculate direction towards player
	var direction = (player.global_position - projectile.global_position).normalized()
	projectile.launch(direction * throw_force)

func _on_attack_cooldown():
	# Cooldown finished, can attack again
	pass

func take_damage(damage: int):
	health -= damage
	if health <= 0:
		queue_free()
