extends AttachmentComponent

@export var speed_basic: float = 250.0

@export var accel: Dictionary[String,float] = {"BaseAir":350, "BaseGround":500}
@export var decel: Dictionary[String,float] = {"BaseAir":250, "BaseGround":500}
@export var friction: Dictionary[String,float] = {"BaseAir":0, "BaseGround":150}
## The turn around acceleration factor example 2 means changing 
## direction will accelerate to twice speed
@export var turn: Dictionary[String,float] = {"BaseAir":1.5, "BaseGround":2} 

@export var move_states: Array[String]


func _process(delta: float) -> void:
	# ensure valid State
	if not move_states.has(parent.state):
		return
	
	var spd: Vector2 = parent.speed
	var cur_speed: float = spd.x
	var target_speed: float = parent.movement_axis.x * speed_basic
	
	# Mechanics +X only; Player.speed maps through VelocityFrame (e.g. galaxy).
	if target_speed == 0:
		var tar_decel = decel[parent.state]
		spd.x = util.interpf(0, cur_speed, tar_decel, delta)
		parent.speed = spd

	elif sign(cur_speed) != sign(target_speed):
		var tar_turn = turn[parent.state] * accel[parent.state]
		spd.x = util.interpf(target_speed, cur_speed, tar_turn, delta)
		parent.speed = spd

	elif absf(cur_speed) < absf(target_speed):
		var tar_accel = accel[parent.state]
		spd.x = util.interpf(target_speed, cur_speed, tar_accel, delta)
		parent.speed = spd

	elif absf(cur_speed) > absf(target_speed):
		var tar_friction = decel[parent.state]
		spd.x = util.interpf(target_speed, cur_speed, tar_friction, delta)
		parent.speed = spd
