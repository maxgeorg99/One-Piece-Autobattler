extends CharacterBody2D

@export var receiver: RowReceiver

var last_position: Vector2
var last_local_input: Vector2
var remote_input: Vector2
var remote_speed: float = 200.0
var remote_rotation: float = 0.0
var target_rotation: float = 0.0
var current_velocity: Vector2 = Vector2.ZERO

const ROTATION_SPEED = 5.0
const SMOOTHING = 10.0
const LOCAL_SPEED = 200.0  # Speed for local player movement

func _ready() -> void:
	receiver.insert.connect(_initialize_ship_on_insert)
	receiver.update.connect(_update_ship_on_row_update)

	set_process(get_meta("is_local"))
	set_process_input(get_meta("is_local"))

func _initialize_ship_on_insert(user_data: PirateShipsUserData):
	if get_meta("id") != user_data.identity:
		return

	print("Initializing ship for: ", user_data.name)
	print("Ship type raw value: ", user_data.ship_type)
	print("Ship type typeof: ", typeof(user_data.ship_type))

	# SpacetimeDB enums are sent as integers (0-4)
	var ship_index = int(user_data.ship_type)
	ship_index = clamp(ship_index, 0, 4)

	print("Using ship index: ", ship_index)

	# Load correct ship sprite
	var ship_path = GameState.SHIP_SPRITES[ship_index]
	print("Loading ship sprite: ", ship_path)
	var ship_texture = load(ship_path)

	if ship_texture:
		$ShipSprite.texture = ship_texture
		print("Ship sprite loaded successfully!")
	else:
		print("ERROR: Failed to load ship sprite!")

	# Set name label
	$NameLabel.text = user_data.name
	print("Set name label to: ", user_data.name)
	print("NameLabel actual text: ", $NameLabel.text)

	# Initialize position and rotation
	last_position = Vector2(user_data.last_position.x, user_data.last_position.y)
	global_position = last_position
	remote_rotation = user_data.rotation
	rotation = remote_rotation

	print("Ship spawned at position: ", global_position)

	remote_input = user_data.direction
	remote_speed = user_data.player_speed

func _update_ship_on_row_update(prev_value: PirateShipsUserData, user_data: PirateShipsUserData):
	if get_meta("id") != user_data.identity:
		return

	# Update name if it changed
	if prev_value.name != user_data.name:
		$NameLabel.text = user_data.name

	last_position = Vector2(user_data.last_position.x, user_data.last_position.y)
	remote_input = user_data.direction
	remote_speed = user_data.player_speed
	remote_rotation = user_data.rotation

func _process(delta: float) -> void:
	# Only local player sends input
	var input_dir: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	if last_local_input != input_dir:
		last_local_input = input_dir

		# Send to server
		var pos3d = Vector3(global_position.x, global_position.y, 0)
		SpacetimeModule.PirateShips.move_user(input_dir, pos3d, rotation)

func _physics_process(delta: float) -> void:
	if get_meta("is_local"):
		# Local player: Immediate input response with smoothing
		var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

		if input_dir.length() > 0.1:
			# Smooth rotation toward movement direction
			target_rotation = input_dir.angle()
			rotation = lerp_angle(rotation, target_rotation, ROTATION_SPEED * delta)

			# Move in input direction using local speed
			velocity = input_dir * LOCAL_SPEED
		else:
			velocity = velocity.lerp(Vector2.ZERO, SMOOTHING * delta)

		move_and_slide()
	else:
		# Remote player: Interpolate to server position
		global_position = global_position.lerp(last_position, SMOOTHING * delta)
		rotation = lerp_angle(rotation, remote_rotation, ROTATION_SPEED * delta)

		# Visual movement based on server direction
		if remote_input.length() > 0.1:
			velocity = remote_input * remote_speed
			move_and_slide()
