extends Control

@onready var list = $ItemList

func _ready():
	$Button.pressed.connect(_on_back)
	show_scores()


func show_scores():
	list.clear()
	var i = 1
	for s in ScoreManager.scores:
		var text = "%12d.                                                %-55s   %3d" % [i, s["name"], s["score"]]
		i = i +1
		list.add_item(text)
		
func _on_back():
	get_tree().change_scene_to_file("res://main_menu.tscn")
