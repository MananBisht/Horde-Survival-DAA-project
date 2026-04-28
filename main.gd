extends Node2D
@export var door_scene: PackedScene

var level = 1
var door = null

func _ready() -> void:
	spawn_door()
	var player = get_tree().get_first_node_in_group("player")
	player.door = door

	
func next_level():
	level += 1

	clear_level()

	$GridManager.zombie_count += 5

	$GridManager.generate_maze()
	$GridManager.init_weight()
		
	var player = get_tree().get_first_node_in_group("player")
	var start = Vector2i(1,1) 
	player.global_position = $GridManager.grid_to_world(start)
	
	# respawn everything
	$GridManager.spawn_zombies()
	$GridManager.spawn_items()
	spawn_door()

func spawn_door():
	var grid = $GridManager
	
	var cell = grid.get_random_path_cell()
	door = door_scene.instantiate()
	
	door.global_position = grid.grid_to_world(cell)
	door.add_to_group("door")
	
	add_child(door)
	var player = get_tree().get_first_node_in_group("player")
	player.door = door

func _process(delta):
	queue_redraw()
	
func clear_level():
	for child in get_children():
		if child.is_in_group("enemy") or child.is_in_group("pickup") or child.is_in_group("door"):
			child.queue_free()
