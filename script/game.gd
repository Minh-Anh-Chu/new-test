extends Node2D

@onready var hud = $"UI Layer/HUD"

@onready var player_spawn_pos = $PlayerSpawnPos
@export var player1 = preload("res://scenes/player/player.tscn")

#Enemies Spawner
@onready var enemy_container = $EnemyContainer
@export var PopcornEnemies : PackedScene = preload("res://scenes/misc/enemy_path_follow.tscn")
@export var ShooterEnemies : PackedScene = preload("res://scenes/entities/shooting_enemy.tscn")
@export var BomberEnemies : PackedScene = preload("res://scenes/entities/follow_enemy.tscn")

@onready var popcorn_enemies_spawn1 = $EnemyContainer/EnemyPath1
@onready var popcorn_enemies_spawn2 = $EnemyContainer/EnemyPath2
@onready var popcorn_enemies_spawn3 = $EnemyContainer/EnemyPath3
@onready var spawn_offset_timer = $PopcornSpawnOffsetTimer

@export var spawn_count = 0
var rng = RandomNumberGenerator.new()
var random_path = rng.randi_range(0, 2)

func _ready():
	var player = player1.instantiate()
	player.global_position = player_spawn_pos.global_position
	add_child(player)

func _spawn_popcorn_enemies():
	if random_path == 0:
		var new_popcorn_enemy = PopcornEnemies.instantiate()
		new_popcorn_enemy.global_position = popcorn_enemies_spawn1.global_position
		popcorn_enemies_spawn1.add_child(new_popcorn_enemy)
		spawn_count += 1
	if random_path == 1:
		var new_popcorn_enemy = PopcornEnemies.instantiate()
		new_popcorn_enemy.global_position = popcorn_enemies_spawn2.global_position
		popcorn_enemies_spawn2.add_child(new_popcorn_enemy)
		spawn_count += 1
	if random_path == 2:
		var new_popcorn_enemy = PopcornEnemies.instantiate()
		new_popcorn_enemy.global_position = popcorn_enemies_spawn3.global_position
		popcorn_enemies_spawn3.add_child(new_popcorn_enemy)
		spawn_count += 1
	
	if spawn_count >= 5:
		spawn_offset_timer.stop()
		spawn_count = 0
		random_path = rng.randi_range(0, 2)
	
	$PopcornEnemySpawnTimer.wait_time = 8

func _on_enemy_spawn_timer_timeout():
	spawn_offset_timer.start()

func _on_spawn_offset_timer_timeout():
	_spawn_popcorn_enemies()

#Change to when game over display score
#func _process(delta):
	#if Input.get_action_strength("move_down"):
		#hud.score = Global.score

func _on_shooter_enemy_spawn_timer_timeout():
	var shooter_enemy = ShooterEnemies.instantiate()
	shooter_enemy.global_position = Vector2(randf_range(50, 500), -50)
	enemy_container.add_child(shooter_enemy)

func _on_bomber_enemy_spawn_timer_timeout():
	var bomber_enemy = BomberEnemies.instantiate()
	bomber_enemy.global_position = Vector2(randf_range(50, 500), -50)
	enemy_container.add_child(bomber_enemy)
