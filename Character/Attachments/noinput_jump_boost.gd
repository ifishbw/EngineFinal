extends PlayerAttachmentNoinput
@export var extra_jump_magnitude: float = 150.0

func _add_modifiers()-> void:
	bus.add_modifier(&"jump_mag", self, _modify_jump_magnitude, 0)

@warning_ignore("unused_parameter")
func _modify_jump_magnitude(current_value, context) -> float:
	return current_value + extra_jump_magnitude
