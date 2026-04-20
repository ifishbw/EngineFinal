extends CanvasLayer

class_name UIManager

var menu_stack : Array[Menu] = []


## Move this somewhere else at some point just for pressing tab
func _unhandled_input(event : InputEvent) -> void:
	if event.is_action_pressed("ui_loadout") and menu_stack.is_empty():
		push_menu(preload("res://UI/Menus/menu_loadout.tscn"))


func push_menu(scene : PackedScene, hide_previous := true, pause_game := false) -> Menu:

	if hide_previous and menu_stack.size() > 0:
		menu_stack[-1].hide()

	if pause_game:
		get_tree().paused = true

	var menu = scene.instantiate()
	add_child(menu)

	menu_stack.append(menu)

	return menu


func pop_menu():

	if menu_stack.is_empty():
		return

	var top = menu_stack.pop_back()
	top.pop()

	if menu_stack.is_empty():
		get_tree().paused = false
	else:
		menu_stack[-1].show()


func get_current_menu() -> Menu:

	if menu_stack.is_empty():
		return null
	
	return menu_stack[-1]


func clear_menus():

	while not menu_stack.is_empty():
		var menu = menu_stack.pop_back()
		menu.queue_free()
