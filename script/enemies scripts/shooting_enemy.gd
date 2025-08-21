extends CharacterBody2D

@export var enemy_stats : Stats = load("res://resources/enemies resources/shooting_enemies_stats.tres")

#Get player
@onready var player = get_node("/root/Main Scene/Player")
@onready var enemy_bullet = preload("res://scenes/entities/enemy bullet/enemy_bullet.tscn")

var health = enemy_stats.hp
var speed = enemy_stats.speed

@onready var bullet_spawn_point = $BulletPivot/BulletSpawnPoint

@export var drops : Array[PackedScene] = [
	preload("res://scenes/power ups/ally_ship_powerup.tscn"),
	preload("res://scenes/power ups/increase_bulletspeed_powerup.tscn"),
	preload("res://scenes/power ups/muzzle_up_powerup.tscn")
]
@export var drop_chance: Array[float] = [
	0.1,
	0.4,
	0.2
]

func _physics_process(delta):
	move(delta)

func move(delta):
	position.y += delta * 70

func enemy_shoot():
	var bullet = enemy_bullet.instantiate()
	bullet.global_position = bullet_spawn_point.global_position
	bullet.global_rotation = bullet_spawn_point.global_rotation
	bullet_spawn_point.add_child(bullet)

#Take damage from bullet, if health =< 0 despawn
func take_damage(damage):
	health -= damage
	
	if health <= 0:
		if drops.size() > 0:
			_fix_item_drop_array()
			_drop_power_up()
		Global.score += 20
		queue_free()

func _on_timer_timeout():
	enemy_shoot()

func _fix_item_drop_array():
	if drop_chance.size() < drops.size():
		drop_chance.resize(drops.size())
	elif drops.size() < drop_chance.size():
		drops.resize(drop_chance.size())

func _drop_power_up():
	var rand: float = randf_range(0.0, 1.0)
	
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
