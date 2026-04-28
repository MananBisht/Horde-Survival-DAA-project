extends Area2D

@export var heal_amount := 20

func _ready():
	add_to_group("pickup")

func _on_body_entered(body):
	if body.is_in_group("player"):
		body.heal(heal_amount)
		queue_free()
