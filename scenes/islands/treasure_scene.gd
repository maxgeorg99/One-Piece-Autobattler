extends Node2D

@onready var return_button = $CenterContainer/VBoxContainer/ReturnButton

func _ready():
	# Set up return button
	if return_button:
		return_button.pressed.connect(_on_return_pressed)

	# Display node data passed from overworld
	print("Entered Treasure Island scene")

func _on_return_pressed():
	SceneTransition.transition_to_scene("res://main.tscn")
