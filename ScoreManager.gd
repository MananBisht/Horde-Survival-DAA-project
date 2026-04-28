extends Node

var scores = []
const SAVE_PATH = "user://scores.save"

func _ready():
	load_scores()

func add_score(name, score):
	scores.append({"name": name, "score": score})
	
	scores.sort_custom(func(a, b): return a["score"] > b["score"])
	
	if scores.size() > 10:
		scores = scores.slice(0, 10)
	
	save_scores()

func save_scores():
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_var(scores)

func load_scores():
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		scores = file.get_var()
	else:
		scores = []
