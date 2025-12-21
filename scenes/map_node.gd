extends Node2D

signal clicked(node_index: int)

var node_index: int = -1
var is_reachable: bool = false
const CLICK_RADIUS = 30.0

# Additional node data
var node_type: String = ""
var texture_path: String = ""
var is_visited: bool = false

@onready var island_sprite = $IslandSprite
@onready var label = $Label
@onready var ship_sprite = $ShipSprite

func set_reachable(reachable: bool):
	is_reachable = reachable
	_update_visual_state()

func set_island_texture(texture: Texture2D):
	if island_sprite:
		island_sprite.texture = texture

func set_island_scale(scale: Vector2):
	if island_sprite:
		island_sprite.scale = scale

func set_label_text(text: String):
	if label:
		label.text = text

func set_ship_texture(texture: Texture2D):
	if ship_sprite:
		ship_sprite.texture = texture
		ship_sprite.visible = true
		# Adjust island sprite position to the right when ship is shown
		island_sprite.position = Vector2(40, 0)

func set_visited(visited: bool):
	is_visited = visited
	_update_visual_state()

func _update_visual_state():
	"""Update visual appearance based on reachable/visited state"""
	if is_visited:
		# Grey out visited nodes
		modulate = Color(0.4, 0.4, 0.4, 0.7)
		if label:
			label.modulate = Color(0.6, 0.6, 0.6, 1.0)
	elif is_reachable:
		# Highlight reachable (slight yellow tint)
		modulate = Color(1.2, 1.2, 1.0, 1.0)
		if label:
			label.modulate = Color(1.0, 1.0, 0.8, 1.0)
	else:
		# Normal unreachable
		modulate = Color(1.0, 1.0, 1.0, 1.0)
		if label:
			label.modulate = Color(1.0, 1.0, 1.0, 1.0)

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if is_reachable and not is_visited:
			var mouse_pos = get_global_mouse_position()
			if global_position.distance_to(mouse_pos) < CLICK_RADIUS:
				clicked.emit(node_index)
				get_viewport().set_input_as_handled()
