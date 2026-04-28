extends Control

@onready var fade = $ColorRect

func _ready():
	fade.modulate.a = 1   
	
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(fade, "modulate:a", 0, 2.5)  #

func _input(event):
	if event is InputEventMouse and event.is_pressed():
		start_game()
	elif event is InputEventKey and event.is_pressed():
		start_game()

func start_game():
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(fade, "modulate:a", 1, 2.0)  
	
	await tween.finished
	get_tree().change_scene_to_file("res://main.tscn")
