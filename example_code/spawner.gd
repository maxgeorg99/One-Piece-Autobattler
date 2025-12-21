extends Node2D

@export var receiver:RowReceiver
@export var player_scene:PackedScene
var players:Dictionary[PackedByteArray, Node2D]

func _ready() -> void:
	receiver.insert.connect(receive_user)
	receiver.delete.connect(on_user_offline)
	
func on_user_offline(user_row:PirateShipsUserData):
	var player = players.get(user_row.identity)
	if player == null:return;
	print("Remove player: ", user_row.name)
	player.queue_free()
	players.erase(user_row.identity)

func receive_user(user_row:PirateShipsUserData):
	print("Spawner: Spawning ship for player: ", user_row.name)
	print("Spawner: Identity: ", user_row.identity.hex_encode())
	print("Spawner: Ship type: ", user_row.ship_type)
	print("Spawner: Position: ", user_row.last_position)

	var new_player := player_scene.instantiate()
	new_player.set_meta("id", user_row.identity)

	var is_local = user_row.identity == SpacetimeDB.get_local_identity().identity
	new_player.set_meta("is_local", is_local)
	print("Spawner: Is local player: ", is_local)

	add_child(new_player)
	print("Spawner: Ship added to scene tree")

	# Position will be set by ship.gd from user_data.last_position
	players[user_row.identity] = new_player
