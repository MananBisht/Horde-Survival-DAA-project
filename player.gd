extends CharacterBody2D

@onready var arrow = $direction
@export var speed : float = 50.0
@export var bullet_scene: PackedScene
@export var max_health : float = 100.0
@export var fire_rate = 0.15
@onready var mag_bar = get_node("../UI/MagzineBar")
@onready var ammo_bar = get_node("../UI/AmmoBar")
var can_fire = true
var is_relodin = false 
var mag_size = 25
var current_mag = 25
var total_ammo = 100
var health : float = 100.0
var blood_timer = 0.0
var blood_interval = 0.5
var idle_directions = "down"
var shake_strength = 2.0
var shake_time = 0.1
var shake_timer = 0.0
var kills = 0 ;
var door = null
@export var bleed_rate : float = 3.0 

var maxSt = 100 
var st = 100
var drainSt = 5
var gainSt = 8
var speedSt =  120
var speedBs = 50

func _ready():
	add_to_group("player")
	health = max_health

func update_arrow():
	arrow.z_index = 5
	if door == null:
		arrow.visible = false
		return
	
	arrow.visible = true
	
	var dir = (door.global_position - global_position).normalized()
	arrow.rotation = dir.angle()
	
func _physics_process(delta):
	movement()
	update_animation_direction()
	update_animation()
	update_gun_dir()
	update_gun_animation()
	shooting()
	if Input.is_action_just_pressed("build"):
		place_barrier()
	update_ammo_ui()
	#bleed(delta)
	#drop_blood(delta)
func update_ammo_ui():
	if mag_bar == null or ammo_bar == null:
		return
	
	mag_bar.max_value = mag_size
	mag_bar.value = current_mag
	
	ammo_bar.max_value = 100
	ammo_bar.value = total_ammo

func shooting():
	if is_relodin:
		return
	if current_mag == 0 and total_ammo > 0:
		reload()
	if Input.is_action_pressed("shoot") and can_fire :
		if current_mag >0:
			shoot()
		else:
			reload()

func reload():
	if is_relodin:
		return
	
	if total_ammo <= 0:
		return
	
	is_relodin = true
	can_fire = false
	
	$Gun/AnimatedSprite2D.play("reloadin")
	await $Gun/AnimatedSprite2D.animation_finished
	
	var needed = mag_size - current_mag
	var to_load = min(needed, total_ammo)
	
	current_mag += to_load
	total_ammo -= to_load
	
	is_relodin = false
	can_fire = true
	
func shoot():
	can_fire = false
	current_mag -= 1
	shake_timer = shake_time
	
	var bullet = bullet_scene.instantiate()
	bullet.global_position = $Gun/Muzzle.global_position
	bullet.direction = $Gun/Muzzle.global_transform.x.normalized()
	get_tree().current_scene.add_child(bullet)
	await get_tree().create_timer(fire_rate).timeout
	can_fire = true

func update_gun_dir():
	var mouse_dir = get_global_mouse_position() - global_position
	$Gun.rotation = mouse_dir.angle() 
	
func update_gun_animation():
	if is_relodin:
		return 
	var dir = (get_global_mouse_position() - global_position).normalized()
	if dir.x < 0:
		$Gun.scale.y = -1
	else:
		$Gun.scale.y = 1
	if abs(dir.x) > abs(dir.y) :
		$Gun/AnimatedSprite2D.play("idle_horizontal_r")


func movement():
	var dir = Vector2.ZERO
	dir.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	dir.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	
	
	var can_run = st > 0 
	var is_running = Input.is_action_pressed("run") and can_run and dir != Vector2.ZERO
	
	if is_running:
		st -= drainSt * get_physics_process_delta_time()
	else :
		st += gainSt * get_physics_process_delta_time()
	
	st = clamp(st, 0,maxSt)
	
	if is_running:
		speed = speedSt
	else :
		speed = speedBs
	
	velocity = dir.normalized() * speed 
	move_and_slide()
	
func _process(delta):
	update_arrow()
	if shake_timer >0 : 
		shake_timer -= delta
		
		var offset = Vector2(randf_range(-shake_strength, shake_strength),randf_range(-shake_strength,shake_strength))
		
		$Camera2D.offset = offset
	else:
		$Camera2D.offset = Vector2.ZERO

func heal(amount):
	health += amount
	health = clamp(health, 0, max_health)
	
func die():
	var game_over = preload("res://game_over.tscn").instantiate()
	game_over.final_score = kills*10
	
	get_tree().root.add_child(game_over)
	get_tree().current_scene.queue_free()
	
func update_animation_direction():
	if velocity.x > 0 :
		idle_directions = "right"
		$Gun/AnimatedSprite2D.z_index = 1
	elif velocity.x < 0 :
		idle_directions = "left"
		$Gun/AnimatedSprite2D.z_index = 1
	elif velocity.y > 0 :
		idle_directions = "down"
		$Gun/AnimatedSprite2D.z_index = 1
	elif velocity.y < 0 :
		idle_directions = "up"
		$Gun/AnimatedSprite2D.z_index = -1 

func update_animation():
	if velocity.length() == 0:
		match idle_directions :
			"down" :
				$Sprite2D.play("idle_d")
			"up" :
				$Sprite2D.play("idle_u")
			"right" :
				$Sprite2D.play("idle_r")
			"left" :
				$Sprite2D.play("idle_l")
	if Input.is_action_pressed("run") and st > 0:
		$Sprite2D.speed_scale = 1.5
	else:
		$Sprite2D.speed_scale = 1.0
	if velocity.length() > 0:
		match idle_directions :
			"down" :
				$Sprite2D.play("walk_d")
			"up" :
				$Sprite2D.play("walk_u")
			"right" :
				$Sprite2D.play("walk_r")
			"left" :
				$Sprite2D.play("walk_l")

func take_damage(dmg):
	health -= dmg
	
	modulate = Color(1,0.5,0.5)
	await get_tree().create_timer(0.1).timeout
	modulate = Color(1,1,1)

	if health <= 0:
		die()

func place_barrier():
	var grid = get_node("../GridManager")
	var cell = grid.world_to_grid(get_global_mouse_position())
	grid.place_barrier(cell)
