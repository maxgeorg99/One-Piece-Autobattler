
static func change_color_random(cb: Callable = func(_t: TransactionUpdateData): pass) -> void:
	var __id__: int = SpacetimeDB.call_reducer('change_color_random', [], [])
	var __result__ = await SpacetimeDB.wait_for_reducer_response(__id__)
	cb.call(__result__)

## 0. player_name: String [br]
## 1. ship_type_index: int [br]
static func join_game(player_name: String, ship_type_index: int, cb: Callable = func(_t: TransactionUpdateData): pass) -> void:
	var __id__: int = SpacetimeDB.call_reducer('join_game', [player_name, ship_type_index], [&'string', &'u8'])
	var __result__ = await SpacetimeDB.wait_for_reducer_response(__id__)
	cb.call(__result__)

## 0. new_input: Vector2 [br]
## 1. global_position: Vector3 [br]
## 2. rotation: float [br]
static func move_user(new_input: Vector2, global_position: Vector3, rotation: float, cb: Callable = func(_t: TransactionUpdateData): pass) -> void:
	var __id__: int = SpacetimeDB.call_reducer('move_user', [new_input, global_position, rotation], [&'Vector2', &'Vector3', &'f32'])
	var __result__ = await SpacetimeDB.wait_for_reducer_response(__id__)
	cb.call(__result__)

## 0. bytes: Array of int [br]
static func save_my_bytes(bytes: Array[int], cb: Callable = func(_t: TransactionUpdateData): pass) -> void:
	var __id__: int = SpacetimeDB.call_reducer('save_my_bytes', [bytes], [&'u8'])
	var __result__ = await SpacetimeDB.wait_for_reducer_response(__id__)
	cb.call(__result__)

## 0. option: Option of String [br]
static func test_option_single(option: Option, cb: Callable = func(_t: TransactionUpdateData): pass) -> void:
	var __id__: int = SpacetimeDB.call_reducer('test_option_single', [option], [&'string'])
	var __result__ = await SpacetimeDB.wait_for_reducer_response(__id__)
	cb.call(__result__)

## 0. option: Option of Array of String [br]
static func test_option_vec(option: Option, cb: Callable = func(_t: TransactionUpdateData): pass) -> void:
	var __id__: int = SpacetimeDB.call_reducer('test_option_vec', [option], [&'vec_string'])
	var __result__ = await SpacetimeDB.wait_for_reducer_response(__id__)
	cb.call(__result__)

## 0. message: PirateShipsMessage [br]
static func test_struct(message: PirateShipsMessage, cb: Callable = func(_t: TransactionUpdateData): pass) -> void:
	var __id__: int = SpacetimeDB.call_reducer('test_struct', [message], [&'PirateShipsMessage'])
	var __result__ = await SpacetimeDB.wait_for_reducer_response(__id__)
	cb.call(__result__)