extends PlayerAttachmentButton
var upside_down = false

func _ready() ->void:
	bus.add_modifier("VelocityFrame", self, _invert_frame, 0)

func _unhandled_input(event):
	if event.is_action_pressed(input):
		upside_down = !upside_down

@warning_ignore("unused_parameter")
func _invert_frame(frame :Transform2D, context):
	if upside_down :
		frame.y *= -1
	return frame
