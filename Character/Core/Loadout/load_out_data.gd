
## holds the state information of a loadout that could be applied to the player doesn't mean it actually is applied to the player
## holds only one for each input button and 
class_name LoadOutData
extends Node # is node so I can save presets to hold the data

## staus mean what is the attachement currently doing 
enum equiped_status {
	FACE_BOTTOM,
	FACE_TOP,
	FACE_RIGHT,
	FACE_LEFT,
	ALT_RIGHT,
	ALT_LEFT,
	AXIS,
	NOINPUT,
	UNEQUIPED
}

var status_input_names : Dictionary[equiped_status, String] = {
	equiped_status.FACE_BOTTOM: "gp_face_bottom",
	equiped_status.FACE_TOP: "gp_face_top",
	equiped_status.FACE_RIGHT: "gp_face_right",
	equiped_status.FACE_LEFT: "gp_face_left",
	equiped_status.ALT_RIGHT: "gp_alt_right",
	equiped_status.ALT_LEFT: "gp_alt_left"
}

# statuses that can only be used once
var non_duplicate_statuses : Array[equiped_status] = [equiped_status.FACE_BOTTOM, equiped_status.FACE_TOP, equiped_status.FACE_RIGHT, equiped_status.FACE_LEFT , equiped_status.ALT_RIGHT, equiped_status.ALT_LEFT, equiped_status.AXIS]

var button_statuses : Array[equiped_status] = [equiped_status.FACE_BOTTOM, equiped_status.FACE_TOP, equiped_status.FACE_RIGHT, equiped_status.FACE_LEFT , equiped_status.ALT_RIGHT, equiped_status.ALT_LEFT]

@export var attachments : Dictionary[AttachmentInfo, equiped_status]


func _ready() -> void:
	# validate the loadout data
	for attachment in attachments.keys():
		if not validate_status(attachment, attachments[attachment]):
			push_error("Invalid status for attachment: " + str(attachment) + " with status: " + str(attachments[attachment]))


# modifies the status of an attachment if the attachment is in the loadout and the status change is valid
func modify_attachment_status(attachment : AttachmentInfo, new_status : equiped_status) -> void:
	if not attachments.has(attachment):
		push_error("Attachment not found: " + str(attachment))
		return
	if validate_status(attachment, new_status):
		attachments[attachment] = new_status
	else:
		push_error("Invalid status change for attachment: " + str(attachment) + " to status: " + str(new_status))

# adds an attachment to the loadout with the default status of unequiped
func add_attachment(attachment : AttachmentInfo) -> void:
	attachments[attachment] = equiped_status.UNEQUIPED


# checks if the status is valid for the given attachment if it where to be change to status
func validate_status( attachment : AttachmentInfo , status : equiped_status )-> bool:
	if status == equiped_status.UNEQUIPED:
		return true
	
	# check for duplicates in non duplicate statuses
	if status in non_duplicate_statuses:
		for other_attachment in attachments.keys():
			if attachments[other_attachment] == status and other_attachment != attachment:
				return false
	
	if attachment.patype == util.attachment_types.BUTTON:
		return status in button_statuses

	if attachment.patype == util.attachment_types.AXIS:
		return status == equiped_status.AXIS

	if attachment.patype == util.attachment_types.NOINPUT:
		return status == equiped_status.NOINPUT
	
	push_error(" Un Accounted equiped_status")
	return false


func attach_to_player(player : Player) -> void:
	# Loadout is the only gameplay-time mutator of attachments.
	# Clear the bus so old attachment delegates can't leak between loadouts.
	var bus := player.get_node_or_null("PlayerAttachmentBus") as PlayerAttachmentBus
	if bus != null:
		bus.clear()

	# remove all existing attachments that are childeren of the player
	for child in player.get_children():
		if child is PlayerAttachment:
			child.queue_free()
	
	# add attachments that are not unequiped
	for attachment in attachments.keys():
		if attachments[attachment] != equiped_status.UNEQUIPED:
			var attachment_instance = attachment.patree.instantiate()

			# for buttons give the instance the input name
			if attachment.patype == util.attachment_types.BUTTON:
				attachment_instance.input = status_input_names[attachments[attachment]]
			player.add_child(attachment_instance)

func _get_attachment_by_status(status : equiped_status) -> Array[AttachmentInfo]:
	var result : Array[AttachmentInfo] = []
	for attachment in attachments.keys():
		if attachments[attachment] == status:
			result.append(attachment)
	return result

# get single attachment by status only for non duplicate statuses
func _get_single_attachment_by_status(status : equiped_status) -> AttachmentInfo:
	for attachment in attachments.keys():
		if attachments[attachment] == status:
			return attachment
	return null

# get the util.attachment_types of the attachment in a status if there is one
# throws error and returns NOINPUT for ones it is unequiped type
static func _type_by_status(status : equiped_status) -> util.attachment_types:
	match status:
		equiped_status.FACE_BOTTOM, equiped_status.FACE_TOP, equiped_status.FACE_RIGHT, equiped_status.FACE_LEFT , equiped_status.ALT_RIGHT, equiped_status.ALT_LEFT:
			return util.attachment_types.BUTTON
		equiped_status.AXIS:
			return util.attachment_types.AXIS
		equiped_status.NOINPUT:
			return util.attachment_types.NOINPUT
	push_error("Cannot get type of unequiped status")
	return util.attachment_types.NOINPUT
