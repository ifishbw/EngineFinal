extends Node2D
class_name VelocityFrameDebug

## Visualizes [method PlayerAttachmentBus.apply] `"VelocityFrame"` for the parent [Player].
## Add as a child of the player (any [Node2D] offset is fine). Red = mechanics +X, green = mechanics +Y in world velocity space.

@export var enabled: bool = true
@export var line_length: float = 72.0
@export var line_width: float = 2.0
@export var color_mechanics_x: Color = Color(1.0, 0.35, 0.35, 0.95)
@export var color_mechanics_y: Color = Color(0.35, 1.0, 0.45, 0.95)
@export var draw_origin_marker: bool = true
@export var z_overlay: int = 100

var _player: Player

func _ready() -> void:
	z_index = z_overlay
	var p := get_parent()
	if p is Player:
		_player = p
	else:
		push_warning("VelocityFrameDebug: parent should be Player, got %s" % p)


func _process(_delta: float) -> void:
	if enabled and is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	if not enabled or _player == null or _player.bus == null:
		return
	var frame: Transform2D = _player.bus.apply(&"VelocityFrame", Transform2D.IDENTITY)
	var x_world: Vector2 = frame.x.normalized() * line_length
	var y_world: Vector2 = frame.y.normalized() * line_length
	var x_local: Vector2 = get_global_transform().basis_xform_inv(x_world)
	var y_local: Vector2 = get_global_transform().basis_xform_inv(y_world)
	if draw_origin_marker:
		draw_arc(Vector2.ZERO, 3.0, 0.0, TAU, 16, Color(1, 1, 1, 0.55), 1.0, true)
	draw_line(Vector2.ZERO, x_local, color_mechanics_x, line_width)
	draw_line(Vector2.ZERO, y_local, color_mechanics_y, line_width)
	draw_circle(x_local, 4.0, color_mechanics_x)
	draw_circle(y_local, 4.0, color_mechanics_y)
	var font := ThemeDB.fallback_font
	var fs := 11
	draw_string(font, x_local + Vector2(5, -2), "spd +X", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color_mechanics_x)
	draw_string(font, y_local + Vector2(5, -2), "spd +Y", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color_mechanics_y)
