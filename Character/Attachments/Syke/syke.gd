extends PlayerAttachmentNoinput

## Walk on slopes/walls: rotates VelocityFrame so mechanics +Y aligns with -surface normal under the probe ray.
## Requires a child RayCast2D; pairs with Player.speed / gravity in mechanics space.

@export var rotation_rate: float = TAU
@export var probe_distance: float = 96.0
@export var probe_offset_parent: Vector2 = Vector2.ZERO

## Smoothed angle (rad); shared by CharacterBody2D.rotation and the VelocityFrame modifier.
var _frame_rotation: float = 0.0

@onready var _ground_ray: RayCast2D = $RayCast2D


func _enter_tree() -> void:
	super._enter_tree()

	# Run before gravity (-10) so VelocityFrame is up to date when the bus applies it there.
	process_physics_priority = -15


func _ready() -> void:
	if _ground_ray == null:
		push_error("Syke: add a RayCast2D child named RayCast2D")
	else:
		_ground_ray.add_exception(parent)
		_ground_ray.collide_with_areas = false
		_ground_ray.enabled = true

	_frame_rotation = parent.rotation

	bus.add_modifier(&"VelocityFrame", self, _syke_grav, 2)


func _physics_process(delta: float) -> void:
	if _ground_ray == null or parent == null:
		return

	# Cast along current "down" (opposite physics up), same axis gravity uses last tick.
	var down_world: Vector2 = (-parent.up_direction).normalized()

	_ground_ray.global_position = (
		parent.global_position + parent.global_transform.basis_xform(probe_offset_parent)
	)

	var cast_world: Vector2 = down_world * probe_distance
	_ground_ray.target_position = _ground_ray.global_transform.basis_xform_inv(cast_world)

	_ground_ray.force_raycast_update()

	# Surface normal points out of the ground; mechanics "down" is the opposite direction.
	var target_rot: float = 0.0

	if _ground_ray.is_colliding():
		var n: Vector2 = _ground_ray.get_collision_normal()

		if n.length_squared() > 0.0001:
			var into_ground: Vector2 = (-n).normalized()

			# Same basis as Galaxy: rotated frame's +Y matches into_ground.
			target_rot = atan2(-into_ground.x, into_ground.y)

	_frame_rotation = util.interp_anglef(target_rot, _frame_rotation, rotation_rate, delta)

	parent.rotation = _frame_rotation

@warning_ignore("unused_parameter")
func _syke_grav(frame: Transform2D, _context) -> Transform2D:
	return frame.rotated(_frame_rotation)
