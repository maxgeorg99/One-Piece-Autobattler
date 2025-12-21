extends Node2D

var selected_ship_index: int = 0
var ship_buttons: Array[TextureButton] = []

@onready var name_input = $CenterContainer/VBoxContainer/NameInput
@onready var join_button = $CenterContainer/VBoxContainer/JoinButton
@onready var ship_label = $CenterContainer/VBoxContainer/ShipLabel
@onready var error_label = $ErrorLabel

func _ready():
	# Gather ship buttons (they're now inside VBoxContainers)
	var ship_container = $CenterContainer/VBoxContainer/ShipSelector
	var ship_count = ship_container.get_child_count()

	for i in ship_count:
		var ship_vbox = ship_container.get_child(i)
		var btn = ship_vbox.get_node("Button") as TextureButton
		ship_buttons.append(btn)
		btn.pressed.connect(_on_ship_selected.bind(i))

	join_button.pressed.connect(_on_join_pressed)

	# Highlight first ship by default
	_highlight_ship(0)

	# Focus on name input
	name_input.grab_focus()

func _highlight_ship(index: int):
	selected_ship_index = index

	# Update ship label to show selected ship name
	ship_label.text = "Choose Your Ship: " + GameState.SHIP_NAMES[index]

	# Update button states
	var button_count = ship_buttons.size()
	for i in button_count:
		if i == index:
			ship_buttons[i].modulate = Color.WHITE
		else:
			ship_buttons[i].modulate = Color(0.5, 0.5, 0.5)

func _on_ship_selected(index: int):
	_highlight_ship(index)

func _on_join_pressed():
	var player_name = name_input.text.strip_edges()

	# Validation
	if player_name.length() < 2:
		error_label.text = "Name must be at least 2 characters"
		error_label.visible = true
		return

	# Store choices in GameState
	GameState.player_name = player_name
	GameState.selected_ship = selected_ship_index

	# Switch to main game scene
	get_tree().change_scene_to_file("res://main.tscn")
