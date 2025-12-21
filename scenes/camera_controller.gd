extends Camera2D

var local_player: Node2D = null
const CAMERA_SMOOTHING = 5.0

# Zoom settings
var zoom_level: float = 1.0
const ZOOM_MIN: float = 0.5
const ZOOM_MAX: float = 2.0
const ZOOM_SPEED: float = 0.1

# Pan settings
var is_panning: bool = false
var pan_start_pos: Vector2
var follow_player: bool = true
const PAN_SPEED: float = 500.0

# Auto-zoom state
var is_auto_zooming: bool = false
var zoom_tween: Tween

func _ready():
	# Wait for overworld map to spawn
	await get_tree().create_timer(0.5).timeout
	_find_local_player()

func _find_local_player():
	# Look for the overworld map's player ship
	var overworld_map = get_node_or_null("../OverworldMap")
	print("Camera: Looking for overworld map player ship...")
	if overworld_map:
		local_player = overworld_map.get_node_or_null("PlayerShip")
		if local_player:
			print("Camera: Locked to player ship at position: ", local_player.global_position)
			global_position = local_player.global_position
			return

	# Fallback: try old spawner system
	var spawner = get_node_or_null("../PlayerSpawner")
	if spawner:
		print("Camera: Found spawner with ", spawner.get_child_count(), " children")
		for child in spawner.get_children():
			if child.has_meta("is_local") and child.get_meta("is_local"):
				local_player = child
				print("Camera: Locked to local player at position: ", local_player.global_position)
				global_position = local_player.global_position
				return

	# If not found, try again later
	if not local_player:
		print("Camera: Local player not found, trying again...")
		await get_tree().create_timer(0.5).timeout
		_find_local_player()

func _input(event):
	# Zoom with mouse wheel (disabled during auto-zoom)
	if event is InputEventMouseButton and not is_auto_zooming:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			zoom_level = clamp(zoom_level + ZOOM_SPEED, ZOOM_MIN, ZOOM_MAX)
			zoom = Vector2(zoom_level, zoom_level)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			zoom_level = clamp(zoom_level - ZOOM_SPEED, ZOOM_MIN, ZOOM_MAX)
			zoom = Vector2(zoom_level, zoom_level)
		# Start panning with middle mouse button
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			if event.pressed:
				is_panning = true
				pan_start_pos = get_global_mouse_position()
				follow_player = false
			else:
				is_panning = false

	# Pan with mouse drag
	elif event is InputEventMouseMotion and is_panning:
		var pan_delta = pan_start_pos - get_global_mouse_position()
		global_position += pan_delta

func _process(delta):
	# Arrow key panning
	var pan_direction = Vector2.ZERO
	if Input.is_action_pressed("ui_left"):
		pan_direction.x -= 1
		follow_player = false
	if Input.is_action_pressed("ui_right"):
		pan_direction.x += 1
		follow_player = false
	if Input.is_action_pressed("ui_up"):
		pan_direction.y -= 1
		follow_player = false
	if Input.is_action_pressed("ui_down"):
		pan_direction.y += 1
		follow_player = false

	if pan_direction != Vector2.ZERO:
		global_position += pan_direction.normalized() * PAN_SPEED * delta / zoom_level

	# Toggle follow mode with F key
	if Input.is_action_just_pressed("ui_focus_next"):  # F key by default
		follow_player = !follow_player
		print("Camera: Follow player mode: ", follow_player)

	# Follow player if enabled
	if follow_player and local_player and is_instance_valid(local_player):
		global_position = global_position.lerp(local_player.global_position, CAMERA_SMOOTHING * delta)

func zoom_to_position(target_pos: Vector2, target_zoom: float, duration: float = 0.8) -> void:
	"""Smoothly zoom camera to target position and zoom level"""
	is_auto_zooming = true
	follow_player = false  # Disable follow mode during auto-zoom

	# Kill existing tween if any
	if zoom_tween and zoom_tween.is_valid():
		zoom_tween.kill()

	zoom_tween = create_tween()
	zoom_tween.set_parallel(true)  # Position and zoom simultaneously
	zoom_tween.set_trans(Tween.TRANS_CUBIC)
	zoom_tween.set_ease(Tween.EASE_IN_OUT)

	# Animate position
	zoom_tween.tween_property(self, "global_position", target_pos, duration)

	# Animate zoom
	zoom_tween.tween_property(self, "zoom", Vector2(target_zoom, target_zoom), duration)

	# Update zoom_level variable when done
	zoom_tween.chain().tween_callback(func():
		zoom_level = target_zoom
		is_auto_zooming = false
	)

func reset_zoom(duration: float = 0.5) -> void:
	"""Reset camera to default overworld state"""
	zoom_to_position(global_position, 1.0, duration)
	# Re-enable follow mode after reset
	await get_tree().create_timer(duration).timeout
	follow_player = true
