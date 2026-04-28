extends CanvasLayer

@onready var hBar = $HealthBar
@onready var sBar = $StaminaBar

var player

func _ready():
	player = get_tree().get_first_node_in_group("player")
	
func _process(delta):
	if player == null :
		return 
	
	hBar.value = player.health
	sBar.value = player.st
