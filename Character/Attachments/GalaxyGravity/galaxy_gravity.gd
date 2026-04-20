extends PlayerAttachmentButton
var galaxy := false
var wells: Array[Node] # specifically node2d
var rotation_rate := 2.0 * PI
var target_angle := 0.0

func _add_modifiers() ->void:
	bus.add_modifier("VelocityFrame", self, _shpere_distortion, 1)

func _unhandled_input(event):
	if event.is_action_pressed(input):
		galaxy = !galaxy

func _process(delta):
	if galaxy :
		wells = get_tree().get_nodes_in_group("Lantern")
		var closest: Node2D = util.optimize(wells, func(a,b): \
			return a.global_position.distance_squared_to(parent.global_position) < \
				   b.global_position.distance_squared_to(parent.global_position))
		
		if closest != null:
			target_angle = parent.global_position.angle_to_point(closest.global_position)
			parent.rotation = util.interp_anglef(target_angle - PI * .5,parent.rotation,rotation_rate, delta) 
	else : # rotate back to default
		parent.rotation = util.interp_anglef(0, parent.rotation, rotation_rate, delta)

@warning_ignore("unused_parameter")
func _shpere_distortion(frame :Transform2D, context):
	if galaxy :
		frame = frame.rotated(target_angle -PI * .5)
	return frame
