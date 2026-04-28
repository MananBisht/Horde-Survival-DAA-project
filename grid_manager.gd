extends Node2D

@export var medkit: PackedScene
@export var ammo: PackedScene
@export var zombie_scene: PackedScene
@export var dijkstra_zombie_scene: PackedScene
@export var zombie_count: int = 20


@onready var mazeF = $"ground"

@export var grid_width : int = 27
@export var grid_height : int = 27
@export var cell_size : int = 64

const WALL    = Vector2i(9 , 2)
const PATH    = Vector2i(0,0)#Vector2i(7, 7)
const BARRIER = Vector2i(12 , 1)

const WALL_VAL    = 1
const PATH_VAL    = 0
const BARRIER_VAL = 2

var maze = []
var weight = []

func _ready():
	generate_maze()
	init_weight()
	spawn_zombies()
	spawn_items()

func spawn_items():
	spawn_type(medkit, 5)
	spawn_type(ammo, 8)
	

func reset_maze():
	maze = []
	for r in range(grid_height):
		var row = []
		for c in range(grid_width):
			row.append(WALL_VAL)
		maze.append(row)

func generate_maze():
	reset_maze()
	
	var start_row = 1
	var start_col = 1
	
	maze[start_row][start_col] = PATH_VAL
	carve_passage(start_row, start_col)
	add_loops(0.1)

	draw_maze()

func carve_passage(row, col):
	var dir = [
		[-2, 0],
		[0, 2],
		[2, 0],
		[0, -2]
	]
	dir.shuffle()

	for d in dir:
		var dr = d[0]
		var dc = d[1]

		var n_row = row + dr
		var n_col = col + dc

		if (n_row > 0 and n_col > 0 and 
			n_row < grid_height - 1 and n_col < grid_width - 1 and 
			maze[n_row][n_col] == WALL_VAL):

			maze[n_row][n_col] = PATH_VAL
			maze[row + dr / 2][col + dc / 2] = PATH_VAL

			carve_passage(n_row, n_col)

func add_loops(loop = 0.1):
	for r in range(1, grid_height - 1):
		for c in range(1, grid_width - 1):
			if maze[r][c] == WALL_VAL:
				if randf() < loop:
					maze[r][c] = PATH_VAL

func init_weight():
	weight = []
	for i in range(grid_height):
		var row = []
		for j in range(grid_width):
			if maze[i][j] == WALL_VAL:
				row.append(INF)
			elif maze[i][j] == BARRIER_VAL:
				row.append(INF)  
			else:
				row.append(1)
		weight.append(row)

func draw_maze():
	mazeF.clear()

	for r in range(grid_height):
		for c in range(grid_width):
			var tile_type

			if maze[r][c] == WALL_VAL:
				tile_type = WALL
				mazeF.set_cell(Vector2i(c, r), 0, tile_type)
			elif maze[r][c] == BARRIER_VAL:
				tile_type = BARRIER
				mazeF.set_cell(Vector2i(c, r), 0, tile_type)
			else:
				tile_type = PATH
				mazeF.set_cell(Vector2i(c,r),8, tile_type) 


func place_barrier(cell: Vector2i):
	if cell.x < 0 or cell.y < 0 or cell.x >= grid_width or cell.y >= grid_height:
		return
	if maze[cell.y][cell.x] == PATH_VAL:
		maze[cell.y][cell.x] = BARRIER_VAL
		
		init_weight()  
		draw_maze()

func dijkstra(start: Vector2i, goal: Vector2i):
	var dist = {}
	var parent = {}
	var pq = []

	for r in range(grid_height):
		for c in range(grid_width):
			dist[Vector2i(c, r)] = INF

	dist[start] = 0
	parent[start] = null
	pq.append(start)

	var dirs = [
		Vector2i(1, 0),
		Vector2i(-1, 0),
		Vector2i(0, 1),
		Vector2i(0, -1)
	]

	while pq.size() > 0:
		pq.sort_custom(func(a, b): return dist[a] < dist[b])
		var current = pq.pop_front()

		if current == goal:
			break

		for d in dirs:
			var next = current + d

			if next.x < 0 or next.y < 0 or next.x >= grid_width or next.y >= grid_height:
				continue

			if maze[next.y][next.x] == WALL_VAL:
				continue

			var cost = weight[next.y][next.x]   # 🔥 key change
			var new_dist = dist[current] + cost

			if new_dist < dist[next]:
				dist[next] = new_dist
				parent[next] = current

				if not pq.has(next):
					pq.append(next)

	# reconstruct path
	var path = []
	var curr = goal

	if not parent.has(curr):
		return []

	while curr != start:
		path.append(curr)
		curr = parent[curr]

	path.append(start)
	path.reverse()

	return path


	#
func bfs(start: Vector2i, goal: Vector2i):
	var q: Array = []
	var vis := {}
	var p := {}

	q.append(start)
	vis[start] = true
	p[start] = null
	var dirs = [
		Vector2i(1, 0),
		Vector2i(-1, 0),
		Vector2i(0, 1),
		Vector2i(0, -1)
	]
	
	while q.size() >0 :
		var node = q.pop_front()
		
		if(node == goal):
			break
		
		for d in dirs :
			var next = node + d ;
			if next.x < 0 or next.y < 0 or next.x >= grid_width or next.y >= grid_height:
				continue
			if maze[next.y][next.x] == 1:
				continue
			if not vis.has(next) :
				q.push_back(next)
				vis[next] = true
				p[next] = node
			
	var path = []
	var curr = goal
	
	if not p.has(curr):
		return []  
	
	while curr != start:
		path.append(curr)
		curr = p[curr]
	
	path.append(start)
	path.reverse()
	
	return path

func world_to_grid(pos: Vector2) -> Vector2i:
	return Vector2i(
		int(pos.x / cell_size),
		int(pos.y / cell_size)
	)

func grid_to_world(cell: Vector2i) -> Vector2:
	return Vector2(
		cell.x * cell_size + cell_size / 2,
		cell.y * cell_size + cell_size / 2
	)
func spawn_type(scene: PackedScene, count: int):
	var used = []

	for i in range(count):
		var tries = 0
		
		while tries < 50:
			var cell = get_random_path_cell()
			
			if used.has(cell):
				tries += 1
				continue
			
			var item = scene.instantiate()
			item.global_position = grid_to_world(cell)
			
			add_child(item)
			used.append(cell)
			break
	
func spawn_zombies():
	for i in range(zombie_count):
		var cell = get_random_path_cell()
		var pos = grid_to_world(cell)

		var zombie
		
		if i % 2 == 0:
			zombie = zombie_scene.instantiate()
		else:
			#zombie = zombie_scene.instantiate()
			zombie = dijkstra_zombie_scene.instantiate()

		zombie.global_position = pos
		zombie.grid = self

		add_child(zombie)

func get_random_path_cell():
	var player = get_tree().get_first_node_in_group("player")
	var player_cell = world_to_grid(player.global_position)
	
	while true:
		var r = randi() % grid_height
		var c = randi() % grid_width
		var cell = Vector2i(c, r)
		if maze[r][c] == 0 and cell.distance_to(player_cell) > 10 :
			return cell
			
