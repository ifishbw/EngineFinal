extends Control
class_name Menu

## This Menu is being popped from the menu stack this object needs to free it's self
func pop():
	queue_free()
