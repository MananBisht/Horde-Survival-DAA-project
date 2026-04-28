extends Control

@onready var player_name = $LineEdit
@onready var btn = $Button

var final_score = 0 

func _ready():
	btn.pressed.connect(_on_submit)
	
func _on_submit():
	var pname = player_name.text.strip_edges()
	
	if pname == "" :
		pname = "AAA"
	
	ScoreManager.add_score(pname, final_score)
	get_tree().change_scene_to_file("res://scores.tscn")
