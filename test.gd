extends CharacterBody2D

@export var speed: float = 30.0

var is_attacking= false
var player
var grid
var path: Array = []
var current_index: int = 0
@onready var ray = $RayCast2D
var health = 100
var attack_damage = 2
var attack_cooldown = 0.5   
var can_attack = true
var stun = 10
var is_stun = false 
var player_in_range = false 

var light_radius = 75.0

func _process(delta):
	var to_player = player.global_position - global_position
	var dist = to_player.length()

	if dist > light_radius:
		visible = false
		return

	ray.target_position = to_player
	ray.force_raycast_update()

	visible = not ray.is_colliding()

func _ready():
	player = get_tree().get_first_node_in_group("player")
	add_to_group("enemy")
	#grid = get_node("../GridManager")
	var timer = Timer.new()
	timer.wait_time = 0.5  
	timer.autostart = true
	timer.timeout.connect(update_path)
	add_child(timer)

func _physics_process(delta):
	if is_stun:
		return
	try_attack()
	if player == null:
		return
	if is_attacking:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	update_animation()
	follow_path(delta)

func update_path():
	var start = grid.world_to_grid(global_position)
	var goal = grid.world_to_grid(player.global_position)#grid.find_strongest_blood(start)
	var npath = grid.bfs(start, goal)
	if npath.size() > 0:
		npath.remove_at(0)
		path = npath
		current_index = 0
	
func follow_path(delta):
	var player_pos = player.global_position

	if player_in_range:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	if global_position.distance_to(player_pos) < 45 :
		var dir = (player_pos - global_position).normalized()
		velocity = dir * speed 
		move_and_slide()
		return 
		
	if current_index >= path.size():
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var target_grid = path[current_index]
	var target_world = grid.grid_to_world(target_grid)

	var direction = target_world - global_position

	if direction.length() < 10:
		current_index += 1
	else:
		var desired = direction.normalized() * speed
		velocity = velocity.lerp(desired, 0.2)

	move_and_slide()

func update_animation():
	if is_attacking:
		return
	if velocity.x > 0 :
		$Sprite2D.play("walk_r")
	elif velocity.x < 0 :
		$Sprite2D.play("walk_l")
	elif velocity.y > 0 :
		$Sprite2D.play("walk_d")
	elif velocity.y < 0 :
		$Sprite2D.play("walk_up")
		

func take_damage(dmg):
	health -= dmg
	print(health)
	
	if health <= 0:
		die()
		

func die():
	if is_stun :
		return 
	is_stun = true 
	velocity = Vector2.ZERO
	$Sprite2D.play("death_r")
	await $Sprite2D.animation_finished
	await get_tree().create_timer(stun).timeout
	var ch = randi()%2
	if(ch== 0):
		recover()
	else: 
		var player = get_tree().get_first_node_in_group("player")
		if player:
			player.kills += 1
		queue_free()
		


func recover():
	health = 100 
	is_stun = false
	
func try_attack():
	if player == null:
		return

	if player_in_range and can_attack:
		can_attack = false
		is_attacking = true
		velocity = Vector2.ZERO
		var to_player = player.global_position - global_position
		var dir = to_player.normalized()

		if abs(dir.x) > abs(dir.y):
			if dir.x < 0:
				$Sprite2D.play("attack_l")
			else:
				$Sprite2D.play("attack_r")
		else:
			$Sprite2D.play("attack_d")

		player.take_damage(attack_damage)
		is_attacking = false
		await get_tree().create_timer(attack_cooldown).timeout
		can_attack = true

func _on_attack_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true


func _on_attack_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") :
		player_in_range = false
