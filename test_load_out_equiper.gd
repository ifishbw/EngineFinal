extends Node

@export var player : Player
@export var kit : LoadOutData

func _ready():
	kit.attach_to_player(player)
