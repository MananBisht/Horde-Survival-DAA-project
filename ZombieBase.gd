extends CharacterBody2D

@export var speed: float = 120.0
@export var repath_interval: float = 0.5

var player
var grid

var path: Array = []
var current_index := 0
var repath_timer := 0.0

func _ready():
	player = get_tree().get_first_node_in_group("player")
	grid = get_node("../GridManager")

func _physics_process(delta):
	if player == null:
		return

	repath_timer -= delta

	if repath_timer <= 0:
		calculate_path()
		repath_timer = repath_interval

	follow_path(delta)

# CHILD CLASSES OVERRIDE THIS
func calculate_path():
	pass

func follow_path(delta):
	if current_index >= path.size():
		velocity = Vector2.ZERO
		return

	var target_grid = path[current_index]
	var target_world = grid.grid_to_world(target_grid)

	var direction = target_world - global_position

	if direction.length() < 4:
		current_index += 1
	else:
		velocity = direction.normalized() * speed
		move_and_slide()
