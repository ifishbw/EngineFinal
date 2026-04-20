extends Button
class_name AttachmentSwitcher

@export var loadOutHolder : Node
@onready var loadOut = loadOutHolder.loadOut
var subMenu : PackedScene = preload("res://UI/Menus/attachment_selector.tscn")
var attachment_selected: AttachmentInfo
@export var slot : LoadOutData.equiped_status


func _ready():
	refresh_attachment()

func refresh_attachment():
	# get the attachment assigned
	attachment_selected = loadOut._get_single_attachment_by_status(slot)
	
	# apply the text and icon to the button
	if attachment_selected != null:
		text = attachment_selected.paname
	else:
		text = "Nothing Equiped"

func _on_pressed():
	var selector = UiManager.push_menu(subMenu)
	selector.setup(loadOut, LoadOutData._type_by_status(slot))
	selector.connect("_selected_attachment", self.selected)

func selected(attachment : AttachmentInfo):
	if attachment == null: # This mean unequip current attachment
		loadOut.modify_attachment_status(attachment_selected,LoadOutData.equiped_status.UNEQUIPED)
	else:
		print("selected", attachment)
		var existing = loadOut._get_single_attachment_by_status(slot)
		if existing != null:
			loadOut.modify_attachment_status(existing,LoadOutData.equiped_status.UNEQUIPED)
		loadOut.modify_attachment_status(attachment,slot)
	refresh_attachment()
