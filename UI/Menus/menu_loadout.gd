extends Menu
@onready var player = get_tree().get_nodes_in_group("Player")[0]
var loadOut: LoadOutData:
	get(): 
		return GameMode.loadOut

func _on_equip_pressed():
	#get reference to the player in the group "Player"
	loadOut.attach_to_player(player)
