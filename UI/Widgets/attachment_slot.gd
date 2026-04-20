extends Control

@export var loadOut : LoadOutData
## don't do unequiped or no input
@export var slot : LoadOutData.equiped_status
@onready var attachment : AttachmentInfo
var view : PackedScene = preload("res://UI/Widgets/attachment_view.tscn")


func _ready() -> void:
	apply_attachment()

func apply_attachment():
	# get the attachment info from the loadout data based on the slot status
	var temp = loadOut._get_attachment_by_status(slot)
	if temp.size() > 0:
		attachment = temp[0]
	else:
		attachment = null
	var view_instance = view.instantiate()
	view_instance.attachmentInfo = attachment
	add_child(view_instance)


func _on_pressed():
	pass
