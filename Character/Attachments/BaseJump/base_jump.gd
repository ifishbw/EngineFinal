extends PlayerAttachmentButton
@export var jump_states: Array[String]
var jumping = false

@export var jump_mag : float = 700


#reminder -100 is up 

func _ready() -> void:
	parent.connect("_left_ground",_left_ground)
	parent.connect("_landed_on_ground",_landed_on_ground)

func _process(_delta:float):
	if jumping and parent.speed.y>0:
		jumping = false

func _unhandled_input(event):
	if event.is_action_pressed(input):
		if can_jump():
			$BufferTimer.stop()
			jump()
			return
		else:
			$BufferTimer.start()
			return
	if event.is_action_released(input):
		if jumping:
			jump_stop()
			return

func can_jump()->bool:
	if jump_states.has(parent.state) and (parent.grounded or not $CoyoteTimer.is_stopped()) and not jumping:
		return true
	return false

func jump():
	
	var jump_magnitude := jump_mag
	if bus != null:
		jump_magnitude = float(bus.apply(&"jump_mag", jump_magnitude))
	parent.speed.y = jump_magnitude * -1.0
	jumping = true

func jump_stop():
	# set vertical velocity to 0
	print("jump_stop")
	parent.speed.y = 0

func _landed_on_ground():
	jumping = false
	$CoyoteTimer.stop()
	if not $BufferTimer.is_stopped() and can_jump():
		jump()
		$BufferTimer.stop()

func _left_ground():
	if jump_states.has(parent.state) and not jumping:
		$CoyoteTimer.start()
