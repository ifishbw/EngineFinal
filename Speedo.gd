extends Label
@export var player : Player
# Called every frame. 'delta' is the elapsed time since the previous frame.
@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	text = str(roundf(player.velocity.x))+"  "+str(roundf(player.velocity.y))
