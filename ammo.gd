extends Area2D

@export var ammo_amount := 30

func _ready():
	add_to_group("pickup")

func _on_body_entered(body):
	if body.is_in_group("player"):
		body.total_ammo += ammo_amount
		queue_free()
