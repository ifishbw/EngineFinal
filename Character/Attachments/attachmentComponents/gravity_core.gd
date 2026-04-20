extends AttachmentComponent
class_name GravityCore

@export var grav_states: Array[String]
## Acceleration in mechanics space (same space as [member Player.speed]; see VelocityFrame).
@export var gravity: Vector2
@export var terminal_velocity: float = 10000.0


func _physics_process(delta: float) -> void:
	if grav_states.has(parent.state) and gravity.length_squared() > 0.0:
		# aqpply Gravity to the player 
		var g_dir: Vector2 = gravity.normalized()
		if terminal_velocity > absf(parent.speed.dot(g_dir)):
			parent.speed += gravity * delta
