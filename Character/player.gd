extends CharacterBody2D
class_name Player

## State holds the movement state as string. 
## Uses Pascal case and related states have same pre-fix.
## Emmits [signal _state_changed] on change setting as same will not emit
@export var state = "BaseGround":
	set(value):
		var old = state
		state = value
		print("state changed to: ", state)
		if old != state:
			_state_changed.emit(old,state)

@export var bus :PlayerAttachmentBus

var grounded = false

## emmited when [member state] is changed
signal _state_changed(old_state, new_state)

## a dictionary for defining what [member state]s the player will calculate velocity 
@export var calculate_velocity: Dictionary = {"BaseGround": true, "BaseAir": true} 

var axis_x_pos = "gp_x_pos"
var axis_x_neg = "gp_x_neg"
var axis_y_pos = "gp_y_pos"
var axis_y_neg = "gp_y_neg"

var movement_axis = Vector2():
	get():
		var x_temp = Input.get_axis(axis_x_neg,axis_x_pos)
		var y_temp = Input.get_axis(axis_y_neg,axis_y_pos)
		return Vector2(x_temp, y_temp)

# Mechanics use this to modify player speed; chain "VelocityFrame" on [member bus].
# [member CharacterBody2D.up_direction] is set from mechanics-frame gravity via the same frame (gravity attachment).

var speed: Vector2:
	get():
		var frame: Transform2D = bus.apply("VelocityFrame", Transform2D.IDENTITY)
		return frame.basis_xform_inv(velocity)
	set(value):
		var frame: Transform2D = bus.apply("VelocityFrame", Transform2D.IDENTITY)
		velocity = frame.basis_xform(value)

signal _landed_on_ground()
signal _left_ground()

@warning_ignore("unused_parameter")
func _physics_process(delta: float) -> void:
	up_direction = -bus.apply(&"VelocityFrame", Transform2D.IDENTITY).basis_xform(Vector2.DOWN).normalized()
	if calculate_velocity[state] :
		move_and_slide()
		if is_on_floor() and not grounded:
			grounded = true
			emit_signal("_landed_on_ground")
		elif not is_on_floor() and grounded:
			grounded = false
			emit_signal("_left_ground")
	if state == "BaseAir" and grounded:
		state = "BaseGround"
	elif state == "BaseGround" and not grounded:
		state = "BaseAir"
		
