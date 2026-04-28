extends Panel

func _ready():
	await get_tree().create_timer(4.0).timeout
	
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.0)
	
	await tween.finished
	queue_free()
