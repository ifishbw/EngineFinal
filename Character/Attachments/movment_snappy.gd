extends PlayerAttachmentAxis

@export var speed_basic: float = 250.0
@export var move_states: Array[String]


func _process(_delta: float) -> void:
	# ensure valid State
	if not move_states.has(parent.state):
		return
	
	
	var spd: Vector2 = parent.speed
	var cur_speed: float = spd.x
	var target_speed: float = parent.movement_axis.x * speed_basic
	if sign(cur_speed) != sign(target_speed) or absf(cur_speed) < absf(target_speed):
		spd.x = target_speed
		parent.speed = spd
