extends Control

var attachmentInfo : AttachmentInfo:
	set(value):
		attachmentInfo = value
		if value != null:
			$BoxContainer/TextureRect.texture = attachmentInfo.paicon
			$BoxContainer/Label.text = attachmentInfo.paname
