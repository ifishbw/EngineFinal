@abstract
class_name PlayerAttachment
extends Node2D


var parent: Player
var bus: PlayerAttachmentBus

func _enter_tree() -> void:
	# Attachments may override _ready() without calling super, so do core wiring here.
	parent = get_parent()
	assert(parent != null, "Attachment has no parent")
	assert(parent is Player, "Attachment added to non state holding node")
	# The Player scene guarantees this exists as a child node.
	bus = parent.bus
	assert(bus != null, "Missing PlayerAttachmentBus child on Player")
	_add_modifiers()

## Sets to a more default starting state for when player respawns 
func reset() -> void:
	pass

func _exit_tree() -> void:
	# best-effort cleanup so attachments can register delegates safely
	if bus != null:
		bus.remove_modifiers_by_owner(self)


## function to add modifiers to the player bus bus is already set up
func _add_modifiers()-> void :
	pass
