extends Node

var player_name: String = ""
var selected_ship: int = 0

const SHIP_NAMES = [
	"Thousand Sunny",
	"Garp's Battleship",
	"Saber of Xebec",
	"Polar Tang",
	"Red Force"
]

const SHIP_SPRITES = [
	"res://assets/Ships/ship_0013_c.png",
	"res://assets/Ships/ship_0023_c.png",
	"res://assets/Ships/ship_0034_c.png",
	"res://assets/Ships/ship_0024_c.png",
	"res://assets/Ships/ship_0017_c.png"
]

const SHIP_THUMBNAILS = [
	"res://assets/Ships/ship_0013_t2.png",
	"res://assets/Ships/ship_0023_t2.png",
	"res://assets/Ships/ship_0034_t2.png",
	"res://assets/Ships/ship_0024_t2.png",
	"res://assets/Ships/ship_0017_t2.png"
]

# Track visited nodes to prevent backtracking
var visited_nodes: Array[int] = []
var current_island_node: int = 0

# Scene path mapping for each island type
const ISLAND_SCENE_PATHS = {
	"Recruit New Units": "res://scenes/islands/tavern_scene.tscn",
	"PVE Battle": "res://scenes/islands/pve_battle_scene.tscn",
	"Treasure Island (Items)": "res://scenes/islands/treasure_scene.tscn",
	"PVP Battle": "res://scenes/islands/pvp_battle_scene.tscn"
}

# Helper methods
func mark_node_visited(node_index: int):
	if node_index not in visited_nodes:
		visited_nodes.append(node_index)

func is_node_visited(node_index: int) -> bool:
	return node_index in visited_nodes

func reset_visited_nodes():
	visited_nodes.clear()
