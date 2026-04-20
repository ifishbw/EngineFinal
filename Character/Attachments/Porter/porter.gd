extends PlayerAttachmentButton
## Short horizontal “port” blink with collision-safe placement and cooldown.

@export var blink_distance: float = 120.0
@export var min_blink_distance: float = 6.0
@export var allowed_states: Array[String] = ["BaseGround", "BaseAir"]
@export var cooldown_sec: float = 0.45
## Multiplies [member Player.speed] after a successful port (1 = unchanged).
@export var velocity_scale_after_port: float = 1.0

@onready var _cooldown_timer: Timer = $CooldownTimer
@onready var _teleport_preview: Sprite2D = $TeleportPreview


func _ready() -> void:
	_cooldown_timer.wait_time = cooldown_sec
	_update_teleport_preview()


func reset() -> void:
	if is_instance_valid(_cooldown_timer):
		_cooldown_timer.stop()
	if is_instance_valid(_teleport_preview):
		_teleport_preview.visible = false


func _physics_process(_delta: float) -> void:
	_update_teleport_preview()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(input):
		return
	if not allowed_states.has(parent.state):
		return
	if not _cooldown_timer.is_stopped():
		return

	var dest := _best_teleport_global_pos()
	var min_sq := min_blink_distance * min_blink_distance
	if dest.distance_squared_to(parent.global_position) < min_sq:
		return

	parent.global_position = dest
	parent.speed *= velocity_scale_after_port
	_cooldown_timer.start()
	get_viewport().set_input_as_handled()
	_update_teleport_preview()


func _update_teleport_preview() -> void:
	if not is_instance_valid(_teleport_preview):
		return
	if not allowed_states.has(parent.state):
		_teleport_preview.visible = false
		return
	if not _cooldown_timer.is_stopped():
		_teleport_preview.visible = false
		return
	var dest := _best_teleport_global_pos()
	var min_sq := min_blink_distance * min_blink_distance
	if dest.distance_squared_to(parent.global_position) < min_sq:
		_teleport_preview.visible = false
		return
	_teleport_preview.visible = true
	_teleport_preview.global_position = dest


func _porter_direction() -> Vector2:
	var axis: Vector2 = parent.movement_axis
	if absf(axis.x) >= absf(axis.y) and absf(axis.x) > 0.2:
		return Vector2(signf(axis.x), 0.0)
	if absf(axis.y) > absf(axis.x) and absf(axis.y) > 0.2:
		# Input maps W to positive axis Y, but world +Y is down — negate so “up” aims screen-up.
		return Vector2(0.0, -signf(axis.y))
	if absf(parent.speed.x) > 10.0:
		return Vector2(signf(parent.speed.x), 0.0)
	return Vector2.RIGHT


func _is_body_origin_valid(origin: Vector2) -> bool:
	var cs := parent.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs == null or cs.shape == null:
		return true
	var space := parent.get_world_2d().direct_space_state
	var pq := PhysicsShapeQueryParameters2D.new()
	pq.shape = cs.shape
	pq.transform = Transform2D(parent.global_rotation, origin) * cs.transform
	pq.collision_mask = parent.collision_mask
	pq.exclude = [parent.get_rid()]
	return space.intersect_shape(pq, 1).is_empty()


func _best_teleport_global_pos() -> Vector2:
	var dir := _porter_direction()
	var start := parent.global_position
	var lo := 0.0
	var hi := blink_distance
	var best := start
	for _i in range(10):
		var mid := (lo + hi) * 0.5
		var test_pos := start + dir * mid
		if _is_body_origin_valid(test_pos):
			best = test_pos
			lo = mid
		else:
			hi = mid
	return best
