extends Menu

var filtered_list = []
signal _selected_attachment(info : AttachmentInfo)
@warning_ignore("unused_signal")
signal _unequip_attachment()

func setup(loadOut: LoadOutData, type : util.attachment_types):
	var list = loadOut._get_attachment_by_status(LoadOutData.equiped_status.UNEQUIPED)

	# filter list by type
	for item in list:
		if item.patype == type:
			filtered_list.append(item)
	
	for item in filtered_list:
		$Panel/ItemList.add_item(item.paname, item.paicon)

func _on_item_list_item_selected(index):
	emit_signal("_selected_attachment", filtered_list[index])
	UiManager.pop_menu()


func _on_unequip_pressed():
	emit_signal("_selected_attachment", null)
	UiManager.pop_menu()
