extends Node2D
## A node attached as a child of a player attachement
## Helps attachments hold standard features
## example movement_core gravity_core
class_name AttachmentComponent

## reference to the player attached to
var parent: Player
var bus: PlayerAttachmentBus

func _ready() -> void:
	var tree_parent := get_parent()
	if tree_parent is PlayerAttachment:
		parent = get_parent().parent
		bus = parent.bus
	else:
		push_error("attachment component not attached to component")
