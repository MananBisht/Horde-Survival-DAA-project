extends Control

@onready var play_btn = $VBoxContainer/Play
@onready var score_btn = $VBoxContainer/Scores
@onready var quit_btn = $VBoxContainer/Quit

func _ready():
	play_btn.pressed.connect(_on_play_pressed)
	score_btn.pressed.connect(_on_score_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)

func _on_play_pressed():
	get_tree().change_scene_to_file("res://transition.tscn")

func _on_score_pressed():
	get_tree().change_scene_to_file("res://scores.tscn")

func _on_quit_pressed():
	get_tree().quit()
