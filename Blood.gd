extends Node

var grid_size = 40

# Dictionary: tile(Vector2i) → freshness (float)
var blood := {}

var blood_time = 8.0  
func add_blood(world_pos: Vector2):
	var tile = Vector2i(
		floor(world_pos.x / grid_size),
		floor(world_pos.y / grid_size)
	)

	blood[tile] = blood_time


func _process(delta):
	# decay blood
	var to_remove = []

	for tile in blood.keys():
		blood[tile] -= delta
		if blood[tile] <= 0:
			to_remove.append(tile)

	for tile in to_remove:
		blood.erase(tile)
