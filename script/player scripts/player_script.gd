extends CharacterBody2D

signal game_over

#Stats sheets using resource
@export var stats : Stats = load("res://resources/player resources/player_stats.tres")

var health = stats.hp

var atk_speed_lvl = 1
var muzzle_lvl = 1
var ally_count = 0

#Load bullet
var Bullet = preload("res://scenes/projectiles/Bullet.tscn")
var can_shoot = true

var AllyShip = preload("res://scenes/player/ally_ship.tscn")

#Get place to spawn bullet
@onready var muzzle = $Muzzle
@onready var muzzle2 = $Muzzle2
@onready var muzzle3 = $Muzzle3

@onready var ally_spawn = $AllyshipSpawn1
@onready var ally_spawn2 = $AllyshipSpawn2

func _physics_process(delta):
	player_movement(delta)
	
func _process(_delta):
	if can_shoot && Input.get_action_strength("shoot"):
		if muzzle_lvl == 1:
			shoot()
			print(Global.score)
		elif muzzle_lvl == 2:
			shoot2()
			shoot3()
		elif muzzle_lvl == 3:
			shoot()
			shoot2()
			shoot3()

#Movement script
func player_movement(delta):
	var input_vector = Vector2.ZERO
	
	#Different movement speed
	var slow_speed = stats.speed / 4
	var half_speed = stats.speed / 2
	var full_speed = stats.speed
	
	var acceleration = 3000
	var deceleration = 3000
	
	#Getting input from both keyboard and controller
	#If is controller => Get movement strength of the joystick from 0 -> 1
	var up_strength = Input.get_action_strength("move_up")
	var down_strength = Input.get_action_strength("move_down")
	var right_strength = Input.get_action_strength("move_right")
	var left_strength = Input.get_action_strength("move_left")
	
	input_vector.x = Input.get_axis("move_left", "move_right")
	input_vector.y = Input.get_axis("move_up", "move_down")
	
	#Normalized the vector so that diagonal movement have the same speed as 1 direction movement
	input_vector.normalized()
	
	#Basic movement script
	#if input_vector != Vector2.ZERO:
		#velocity = velocity.move_toward(input_vector * full_speed, acceleration * delta)
		#print(velocity)
	#else:
		#velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
	
	#Movement script with controller joystick strength
	if input_vector != Vector2.ZERO:
		#print(velocity)
		if (up_strength < 0.25 && down_strength < 0.25 && right_strength < 0.25 && left_strength < 0.25):
			velocity = velocity.move_toward(input_vector * slow_speed, acceleration * delta)
		elif (up_strength < 0.65 && down_strength < 0.65 && right_strength < 0.65 && left_strength < 0.65):
			velocity = velocity.move_toward(input_vector * half_speed, acceleration * delta)
		else:
			velocity = velocity.move_toward(input_vector * full_speed, acceleration * delta)
		##Changing sprites to show left and right
		#if velocity.x < 0:
			#print('left')
		#if velocity.x > 0:
			#print('right')
	else:
		velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
	
	#Move the character
	move_and_collide(velocity * delta)
	
	#Limit the area of that the player can access
	global_position = global_position.clamp(Vector2.ZERO, get_viewport_rect().size)

#Shoot script
func shoot():
	#Innitialize bullet object, set spawn pos, spawn bullet
	var bullet = Bullet.instantiate()
	bullet.position = muzzle.global_position
	get_tree().current_scene.add_child(bullet)
	print($Bullet_Speed.wait_time)
	print(atk_speed_lvl)
	
	#Start the timer for bullet delay
	$Bullet_Speed.start()
	can_shoot = false

func shoot2():
	#Innitialize bullet object, set spawn pos, spawn bullet
	var bullet = Bullet.instantiate()
	bullet.position = muzzle2.global_position
	get_tree().current_scene.add_child(bullet)
	print($Bullet_Speed.wait_time)
	print(atk_speed_lvl)
	
	#Start the timer for bullet delay
	$Bullet_Speed.start()
	can_shoot = false
	
func shoot3():
	#Innitialize bullet object, set spawn pos, spawn bullet
	var bullet = Bullet.instantiate()
	bullet.position = muzzle3.global_position
	get_tree().current_scene.add_child(bullet)
	print($Bullet_Speed.wait_time)
	print(atk_speed_lvl)
	
	#Start the timer for bullet delay
	$Bullet_Speed.start()
	can_shoot = false

func take_damage(damage):
	health -= damage
	
	print(health)
	
	if health <= 0:
		game_over.emit()

#Timer for next bullet
func _on_bullet_speed_timeout():
	can_shoot = true

#Power ups
#Increase attack speed
func increase_bulletspeed_pu():
	if atk_speed_lvl == 1:
		atk_speed_lvl += 1
		update_atk_speed()
	elif atk_speed_lvl == 2:
		atk_speed_lvl += 1
		update_atk_speed()
	elif atk_speed_lvl == 3:
		atk_speed_lvl += 1
		update_atk_speed()
	elif atk_speed_lvl == 4:
		atk_speed_lvl += 1
		update_atk_speed()
	elif atk_speed_lvl == 5:
		update_atk_speed()

func update_atk_speed():
	if atk_speed_lvl == 1:
		stats.firing_speed = 0.5
	elif atk_speed_lvl == 2:
		stats.firing_speed = 0.4
	elif atk_speed_lvl == 3:
		stats.firing_speed = 0.3
	elif atk_speed_lvl == 4:
		stats.firing_speed = 0.2
	elif atk_speed_lvl == 5:
		stats.firing_speed = 0.1
		
	$Bullet_Speed.wait_time = stats.firing_speed

#Adding ally ships
func add_ally_ship():
	if ally_count == 0:
		ally_count += 1
		
		call_deferred("_instantiate_ally_ship", ally_spawn.position)
	elif ally_count == 1:
		ally_count += 1
		
		call_deferred("_instantiate_ally_ship", ally_spawn2.position)
	else:
		pass

# Deferred function to create the ally ship after the physics frame is done
func _instantiate_ally_ship(position: Vector2):
	var allyship = AllyShip.instantiate()
	allyship.position = position
	add_child(allyship)

#Adding muzzle
func muzzle_up_pu():
	if muzzle_lvl == 1:
		muzzle_lvl += 1
	elif muzzle_lvl == 2:
		muzzle_lvl += 1
	else:
		pass
