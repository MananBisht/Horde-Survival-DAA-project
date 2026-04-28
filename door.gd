extends Area2D

var range = false 

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		range = true 


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		range = false
	
func _process(delta: float):
	if range and Input.is_action_just_pressed("interact"):
		get_tree().current_scene.next_level()
