extends Node2D

const LEVELS = 5
const LEVEL_HEIGHT = 200.0
const NODE_SPACING = 150.0
const START_Y = 100.0  # Start at top
const LINE_COLOR = Color(0.6, 0.4, 0.2)  # Brown
const MOVE_SPEED = 150.0  # Pixels per second
const SHIP_CLICK_RADIUS = 50.0  # Click radius for player ship

const MapNodeScene = preload("res://scenes/map_node.tscn")

const ISLAND_TEXTURES = [
	"res://assets/island_map_0001_l.png",
	"res://assets/island_map_0026_l.png",
	"res://assets/island_map_0044_l.png",
	"res://assets/kizunabattle_bounties.png"
]

const ISLAND_LABELS = {
	"res://assets/island_map_0001_l.png": "Recruit New Units",
	"res://assets/island_map_0026_l.png": "PVE Battle",
	"res://assets/island_map_0044_l.png": "Treasure Island (Items)",
	"res://assets/kizunabattle_bounties.png": "PVP Battle"
}

var map_nodes = []  # Array of MapNode instances
var node_positions = []  # Array of Vector2 positions
var connections = []  # Array of [from_index, to_index]
var path_lines = []  # Array of Line2D nodes

var current_node_index = 0  # Player starts at first node
var target_node_index = 0
var is_moving = false
var reachable_nodes = []  # Nodes that can be reached from current position

@onready var player_ship = $PlayerShip
@onready var nodes_container = $NodesContainer
@onready var paths_container = $PathsContainer

func _ready():
	generate_map()
	create_visual_nodes()
	create_path_lines()

	# Set the ship sprite from GameState
	var selected_ship_index = GameState.selected_ship
	var ship_texture_path = GameState.SHIP_SPRITES[selected_ship_index]
	player_ship.texture = load(ship_texture_path)

	# Check if returning from island
	if GameState.current_island_node > 0:
		# Resume from last visited node
		current_node_index = GameState.current_island_node
		player_ship.position = node_positions[current_node_index]
	else:
		# First time - start at node 0
		player_ship.position = node_positions[0]
		current_node_index = 0
		GameState.mark_node_visited(0)

	update_reachable_nodes()

	# Reset camera zoom after scene loads
	await get_tree().create_timer(0.1).timeout
	var camera = get_node_or_null("../Camera2D")
	if camera and camera.has_method("reset_zoom"):
		camera.reset_zoom(0.5)

func generate_map():
	node_positions.clear()
	connections.clear()

	# Generate nodes level by level
	var nodes_per_level = [1, 3, 4, 3, 2]  # Pattern for 5 levels
	var node_index = 0
	var previous_level_start = 0
	var previous_level_count = 0

	for level in range(LEVELS):
		var num_nodes = nodes_per_level[level]
		var y_pos = START_Y + (level * LEVEL_HEIGHT)  # Changed to go down from top
		var total_width = (num_nodes - 1) * NODE_SPACING
		var start_x = -total_width / 2.0

		var current_level_start = node_index

		# Create nodes for this level
		for i in range(num_nodes):
			var x_pos = start_x + (i * NODE_SPACING)
			node_positions.append(Vector2(x_pos, y_pos))

			# Connect to previous level
			if level > 0:
				# Each node connects to 1-2 nodes from previous level
				var connections_made = 0
				for prev_i in range(previous_level_count):
					var prev_index = previous_level_start + prev_i

					# Connect based on proximity
					var horizontal_distance = abs(i - (prev_i * num_nodes / float(previous_level_count)))
					if horizontal_distance < 1.5 and connections_made < 2:
						connections.append([prev_index, node_index])
						connections_made += 1

				# Ensure at least one connection
				if connections_made == 0 and previous_level_count > 0:
					var closest_prev = previous_level_start + (i * previous_level_count / num_nodes)
					if closest_prev >= previous_level_start + previous_level_count:
						closest_prev = previous_level_start + previous_level_count - 1
					connections.append([closest_prev, node_index])

			node_index += 1

		previous_level_start = current_level_start
		previous_level_count = num_nodes

func create_visual_nodes():
	# Create actual MapNode instances
	for i in range(node_positions.size()):
		var map_node = MapNodeScene.instantiate()
		map_node.position = node_positions[i]
		map_node.node_index = i
		map_node.clicked.connect(_on_node_clicked)
		nodes_container.add_child(map_node)
		map_nodes.append(map_node)

		# Assign a random island texture
		var random_texture_index = randi() % ISLAND_TEXTURES.size()
		var texture_path = ISLAND_TEXTURES[random_texture_index]
		var texture = load(texture_path)
		map_node.set_island_texture(texture)

		# Set the corresponding label
		var label_text = ISLAND_LABELS[texture_path]
		map_node.set_label_text(label_text)

		# Store node type for transition logic
		map_node.node_type = label_text
		map_node.texture_path = texture_path

		# If it's a PVP node, add a random ship sprite and scale down the bounties asset
		if texture_path == "res://assets/kizunabattle_bounties.png":
			var random_ship_index = randi() % GameState.SHIP_SPRITES.size()
			var ship_texture = load(GameState.SHIP_SPRITES[random_ship_index])
			map_node.set_ship_texture(ship_texture)
			# Scale down the bounties asset to half the default size
			map_node.set_island_scale(Vector2(0.15, 0.15))

func create_path_lines():
	# Create Line2D for each connection with dotted, wavy appearance
	var rng = RandomNumberGenerator.new()

	for i in range(connections.size()):
		var conn = connections[i]
		var from_pos = node_positions[conn[0]]
		var to_pos = node_positions[conn[1]]

		# Use connection index as seed for consistent randomness
		rng.seed = hash(str(conn[0]) + "_" + str(conn[1]))

		var distance = from_pos.distance_to(to_pos)
		var direction = (to_pos - from_pos).normalized()
		var perpendicular = Vector2(-direction.y, direction.x)

		# Create dotted effect with gaps
		var dot_length = 8.0
		var gap_length = 12.0
		var segment_length = dot_length + gap_length
		var num_segments = int(distance / segment_length)

		for j in range(num_segments + 1):
			var line = Line2D.new()

			# Start and end of this dot segment
			var t_start = (j * segment_length) / distance
			var t_end = min((j * segment_length + dot_length) / distance, 1.0)

			if t_start >= 1.0:
				break

			# Add waviness with multiple points per dot
			var points_per_dot = 3
			for k in range(points_per_dot):
				var t = lerp(t_start, t_end, k / float(points_per_dot - 1))
				var base_pos = from_pos.lerp(to_pos, t)

				# Add random perpendicular offset for waviness
				var wave_offset = rng.randf_range(-3.0, 3.0)
				var wavy_pos = base_pos + perpendicular * wave_offset

				line.add_point(wavy_pos)

			line.width = 3.0
			line.default_color = LINE_COLOR
			line.joint_mode = Line2D.LINE_JOINT_ROUND
			line.begin_cap_mode = Line2D.LINE_CAP_ROUND
			line.end_cap_mode = Line2D.LINE_CAP_ROUND

			paths_container.add_child(line)
			path_lines.append(line)

func _process(delta):
	if is_moving:
		var target_pos = node_positions[target_node_index]
		var direction = (target_pos - player_ship.position).normalized()
		var distance = player_ship.position.distance_to(target_pos)

		if distance < MOVE_SPEED * delta:
			player_ship.position = target_pos
			current_node_index = target_node_index
			is_moving = false

			# Mark visited and start transition sequence
			GameState.mark_node_visited(current_node_index)
			_start_island_transition()
		else:
			player_ship.position += direction * MOVE_SPEED * delta

func _on_node_clicked(node_index: int):
	print("Node clicked: ", node_index, " | Reachable: ", node_index in reachable_nodes)
	if node_index in reachable_nodes:
		print("Moving to node: ", node_index)
		target_node_index = node_index
		is_moving = true

func _input(event):
	# Check if player clicked on their ship
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not is_moving:  # Only allow clicking ship when not moving
			var mouse_pos = get_global_mouse_position()
			var distance_to_ship = player_ship.global_position.distance_to(mouse_pos)

			if distance_to_ship < SHIP_CLICK_RADIUS:
				print("Player ship clicked!")
				_open_ship_scene()
				get_viewport().set_input_as_handled()

func update_reachable_nodes():
	reachable_nodes.clear()

	# Find all nodes connected to current node (ONLY forward connections)
	for conn in connections:
		if conn[0] == current_node_index:
			var next_node = conn[1]
			# Filter out visited nodes
			if not GameState.is_node_visited(next_node):
				reachable_nodes.append(next_node)

	print("Current node: ", current_node_index, " | Reachable nodes: ", reachable_nodes)

	# Update visual state of all nodes
	for i in range(map_nodes.size()):
		map_nodes[i].set_reachable(i in reachable_nodes)
		map_nodes[i].set_visited(GameState.is_node_visited(i))

func _start_island_transition():
	"""Orchestrates zoom → fade → scene change when reaching island"""
	var target_node = map_nodes[current_node_index]
	var node_type = target_node.node_type
	var target_pos = node_positions[current_node_index]

	# Store island data for return trip
	GameState.current_island_node = current_node_index

	# Get camera and zoom to island (2.0x zoom, 0.8s duration)
	var camera = get_node_or_null("../Camera2D")
	if camera and camera.has_method("zoom_to_position"):
		camera.zoom_to_position(target_pos, 2.0, 0.8)

	# Wait 1.1s (zoom + brief pause), then fade + transition
	await get_tree().create_timer(1.1).timeout

	# Get scene path and transition
	var scene_path = GameState.ISLAND_SCENE_PATHS.get(node_type, "")
	if scene_path != "":
		SceneTransition.transition_to_scene(scene_path)
	else:
		printerr("No scene mapped for node type: ", node_type)
		update_reachable_nodes()  # Just continue if no scene found

func _open_ship_scene():
	"""Opens the my ship scene with zoom and transition"""
	var ship_pos = player_ship.global_position

	# Get camera and zoom to ship (2.0x zoom, 0.8s duration)
	var camera = get_node_or_null("../Camera2D")
	if camera and camera.has_method("zoom_to_position"):
		camera.zoom_to_position(ship_pos, 2.0, 0.8)

	# Wait 1.1s (zoom + brief pause), then fade + transition
	await get_tree().create_timer(1.1).timeout

	# Transition to ship scene
	SceneTransition.transition_to_scene("res://scenes/my_ship_scene.tscn")
