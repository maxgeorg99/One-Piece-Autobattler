extends Node2D

@onready var return_button = $CenterContainer/VBoxContainer/ReturnButton
@onready var ship_name_label = $CenterContainer/VBoxContainer/ShipNameLabel
@onready var ship_sprite = $CenterContainer/VBoxContainer/ShipSprite

func _ready():
	# Set up return button
	if return_button:
		return_button.pressed.connect(_on_return_pressed)

	# Display current ship info
	if ship_name_label:
		var ship_index = GameState.selected_ship
		ship_name_label.text = GameState.SHIP_NAMES[ship_index]

	# Display ship sprite
	if ship_sprite:
		var ship_index = GameState.selected_ship
		ship_sprite.texture = load(GameState.SHIP_SPRITES[ship_index])
		ship_sprite.scale = Vector2(2.0, 2.0)  # Make it bigger for viewing

	print("Entered My Ship scene")

func _on_return_pressed():
	SceneTransition.transition_to_scene("res://main.tscn")
