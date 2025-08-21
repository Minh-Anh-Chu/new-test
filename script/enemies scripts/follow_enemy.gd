extends CharacterBody2D

@export var enemy_stats : Stats = load("res://resources/enemies resources/follow_enemies_stats.tres")

#Get player
@onready var player = get_node("/root/Main Scene/Player")

@export var drops : Array[PackedScene] = [
	preload("res://scenes/power ups/ally_ship_powerup.tscn"),
	preload("res://scenes/power ups/increase_bulletspeed_powerup.tscn"),
	preload("res://scenes/power ups/muzzle_up_powerup.tscn")
]
@export var drop_chance: Array[float] = [
	0.1,
	0.2,
	0.1
]

var health = enemy_stats.hp
var speed = enemy_stats.speed

func _physics_process(delta):
	move_to_player(delta)

#Get player position -> move toward that position
func move_to_player(delta):
	if player != null:
		var direction = global_position.direction_to(player.global_position)
		velocity = velocity.move_toward(direction * speed, delta * 1000)
		move_and_slide()

#Take damage from bullet, if health =< 0 despawn
func take_damage(damage):
	health -= damage
	
	if health <= 0:
		if drops.size() > 0:
			_fix_item_drop_array()
			_drop_power_up()
		Global.score += 10
		queue_free()

#Hurt player when colliding
func _on_area_2d_body_entered(body):
	print('hit player')
	
	#Disapeares
	queue_free()
	
	if body.has_method("take_damage"):
		body.take_damage(10)

func _fix_item_drop_array():
	if drop_chance.size() < drops.size():
		drop_chance.resize(drops.size())
	elif drops.size() < drop_chance.size():
		drops.resize(drop_chance.size())

func _drop_power_up():
	var rand: float = randf_range(0.0, 3.0)
	
	var update_drop_value: float = 0.0
	
	for i in drop_chance.size():
		update_drop_value += drop_chance[i]
		if rand <= update_drop_value:
			if drops[i] == null:
				return
			
			var drop = drops[i].instantiate()
			drop.global_position = global_position
			get_tree().current_scene.call_deferred("add_child", drop)
			break
