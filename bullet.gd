extends Area2D

@export var speed = 500
var direction = Vector2.ZERO

func _physics_process(delta):
	position += direction * speed * delta

func _on_body_entered(body):
	print("HIT:", body)
	if body.is_in_group("enemy"):
		
		body.take_damage(20)
		queue_free()

func _ready():
	rotation = direction.angle()
