extends PlayerAttachmentNoinput

func _enter_tree() -> void:
	super._enter_tree()
	# Run before the player so [member CharacterBody2D.up_direction] is set for [method CharacterBody2D.move_and_slide].
	process_physics_priority = -10

@export var grav_states: Array[String]
## Acceleration in mechanics space (same space as [member Player.speed]; see VelocityFrame).
@export var gravity: Vector2
@export var terminal_velocity: float = 10000.0


func _physics_process(delta: float) -> void:
	if parent is CharacterBody2D:
		var frame: Transform2D = bus.apply(&"VelocityFrame", Transform2D.IDENTITY)
		var world_pull: Vector2 = frame.basis_xform(gravity)
		if world_pull.length_squared() > 0.0:
			parent.up_direction = -world_pull.normalized()
		else:
			parent.up_direction = Vector2.UP

	if grav_states.has(parent.state) and gravity.length_squared() > 0.0:
		var g_dir: Vector2 = gravity.normalized()
		if terminal_velocity > absf(parent.speed.dot(g_dir)):
			parent.speed += gravity * delta
