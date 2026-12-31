extends TileMapLayer

@export var ROWS_TO_SPAWN: int = 5

@export var BUBBLE_MAP_SPEED: float = .5
var LEVEL_NUMBER: int = 1

var game_over: bool = false

var current_score: int = 0

var ROOT_ROW: int = 0
var root_row_bubbles: Array[Vector2i]
var cur_y: float = 0

const LEFT_LIMIT: int = 0
const RIGHT_LIMIT: int = 19

const RESPAWN_DIST: int = 16
const BUBBLE_CHAIN_LENGTH: int = 3
const BUBBLES_SOURCE_ID = 1

func _ready() -> void:
	EventBus.game_over.connect(handle_game_over_event)
	EventBus.bubble_hit.connect(handle_bubble_hit_event)
	level_start()
	refresh_root_row_bubbles()

func level_start() -> void:
	for column in range(LEFT_LIMIT, RIGHT_LIMIT + 1):
		for row in range(ROOT_ROW, ROOT_ROW + ROWS_TO_SPAWN):
			var random_button = randi_range(0, 1)
			var random_strength = randi_range(0, 2)
			spawn_bubble(Vector2i(column, row), random_button, random_strength)

func handle_bubble_hit_event(pos: Vector2, button_p_or_k: Enums.BUTTON_P_OR_K, button_strength: Enums.BUTTON_TYPE, perfect: bool) -> void:
	# 1. spawn bubble
	var local_pos: Vector2 = self.to_local(pos)
	var grid_pos: Vector2i = local_to_map(local_pos)
	if grid_pos[1] < ROOT_ROW: grid_pos[1] = ROOT_ROW
	spawn_bubble(grid_pos, button_p_or_k, button_strength)
	

	# 2. calculate longest bubble chain
	# 		a. BFS, only add same bubbles to queue, add all to set
	#		b. if length(set) > 3, remove all nodes at that coordinate set
	#		c. add to score or w/e
	var bubble_chain: Array[Vector2i]= get_bubble_chain(grid_pos, [button_p_or_k], [button_strength])
	if len(bubble_chain) > BUBBLE_CHAIN_LENGTH:
		despawn_bubbles(bubble_chain)
		add_score(len(bubble_chain), perfect, false)
		

	# 3. find any isolated bubbles
	# 		a. BFS from the TOP ROW NODES (which will change) as we spawn in -> non_isolated_cells
	# 		b. for cell in get_used_cells():
	#				if cell not in non_islated_cells: cell.remove_bubble()
	#		c. add to score or w/e
	refresh_root_row_bubbles()
	var non_isolated_bubbles: Array[Vector2i] = []
	for bubble: Vector2i in root_row_bubbles:
		var root_chain = get_bubble_chain(bubble, [Enums.BUTTON_P_OR_K.PUNCH, Enums.BUTTON_P_OR_K.KICK], [Enums.BUTTON_TYPE.LIGHT, Enums.BUTTON_TYPE.MEDIUM, Enums.BUTTON_TYPE.HEAVY])
		for root_chain_bubble: Vector2i in root_chain:
			if root_chain_bubble in non_isolated_bubbles: continue
			non_isolated_bubbles.append(root_chain_bubble)
	
	var despawn_isolated_bubble_list: Array[Vector2i]
	for cell in get_used_cells():
		if cell not in non_isolated_bubbles:
			despawn_isolated_bubble_list.append(cell)
	despawn_bubbles(despawn_isolated_bubble_list)
	add_score(len(despawn_isolated_bubble_list), perfect, true)
	
func refresh_root_row_bubbles() -> void:
	root_row_bubbles.clear()
	for bubble: Vector2i in get_used_cells():
		# get bubbles on ROOT_ROW using y coord
		if bubble[1] == ROOT_ROW:
			root_row_bubbles.append(bubble)
	
func spawn_bubble(coords: Vector2i, button_p_or_k: Enums.BUTTON_P_OR_K, button_strength: Enums.BUTTON_TYPE) -> void:
	match button_strength:
		Enums.BUTTON_TYPE.LIGHT:
			match button_p_or_k:
				Enums.BUTTON_P_OR_K.PUNCH:
					self.set_cell(coords, BUBBLES_SOURCE_ID, Vector2i(0, 1))
				Enums.BUTTON_P_OR_K.KICK:
					self.set_cell(coords, BUBBLES_SOURCE_ID, Vector2i(1, 0))
		Enums.BUTTON_TYPE.MEDIUM:
			match button_p_or_k:
				Enums.BUTTON_P_OR_K.PUNCH:
					self.set_cell(coords, BUBBLES_SOURCE_ID, Vector2i(1, 1))
				Enums.BUTTON_P_OR_K.KICK:
					self.set_cell(coords, BUBBLES_SOURCE_ID, Vector2i(2, 0))
		Enums.BUTTON_TYPE.HEAVY:
			match button_p_or_k:
				Enums.BUTTON_P_OR_K.PUNCH:
					self.set_cell(coords, BUBBLES_SOURCE_ID, Vector2i(2, 1))
				Enums.BUTTON_P_OR_K.KICK:
					self.set_cell(coords, BUBBLES_SOURCE_ID, Vector2i(3, 0))

# later add a scoring thingy
func despawn_bubbles(coords: Array[Vector2i]) -> void:
	for bubble in coords:
		self.erase_cell(bubble)

func get_bubble_chain(starting_coord: Vector2i, button_types: Array[Enums.BUTTON_P_OR_K], button_strengths: Array[Enums.BUTTON_TYPE]) -> Array[Vector2i]:
	var return_list: Array[Vector2i] = [starting_coord]
	var queue = []
	var surrounding_cells: Array[Vector2i] = get_surrounding_cells(starting_coord) 
	var seen: Array[Vector2i] = []
	surrounding_cells = filter_valid_bubbles(surrounding_cells, button_types, button_strengths)
	queue.append_array(surrounding_cells)
	return_list.append_array(surrounding_cells)
	
	while len(queue) > 0:
		var start: Vector2i = queue.pop_front()
		if start in seen: continue
		surrounding_cells = get_surrounding_cells(start)
		surrounding_cells = filter_valid_bubbles(surrounding_cells, button_types, button_strengths)
		for cell in surrounding_cells:
			if cell not in seen:
				queue.append(cell)
				return_list.append(cell)
		seen.append(start)
	return return_list

func filter_valid_bubbles(bubble_list: Array[Vector2i], button_types: Array[Enums.BUTTON_P_OR_K], button_strengths: Array[Enums.BUTTON_TYPE]) -> Array[Vector2i]:
	var return_list: Array[Vector2i] = []
	for cell: Vector2i in bubble_list:
		if get_cell_source_id(cell) == -1: continue
		var cell_data = get_cell_tile_data(cell) # will crash if empty cell passed in
		match cell_data.get_custom_data("Button Strength"):
			"LIGHT":
				if Enums.BUTTON_TYPE.LIGHT in button_strengths:
					match cell_data.get_custom_data("Button P or K"):
						"PUNCH":
							if Enums.BUTTON_P_OR_K.PUNCH in button_types:
								return_list.append(cell)
						"KICK":
							if Enums.BUTTON_P_OR_K.KICK in button_types:
								return_list.append(cell)
			"MEDIUM":
				if Enums.BUTTON_TYPE.MEDIUM in button_strengths:
					match cell_data.get_custom_data("Button P or K"):
						"PUNCH":
							if Enums.BUTTON_P_OR_K.PUNCH in button_types:
								return_list.append(cell)
						"KICK":
							if Enums.BUTTON_P_OR_K.KICK in button_types:
								return_list.append(cell)
			"HEAVY":
				if Enums.BUTTON_TYPE.HEAVY in button_strengths:
					match cell_data.get_custom_data("Button P or K"):
						"PUNCH":
							if Enums.BUTTON_P_OR_K.PUNCH in button_types:
								return_list.append(cell)
						"KICK":
							if Enums.BUTTON_P_OR_K.KICK in button_types:
								return_list.append(cell)
	return return_list

func add_score(chain_length: int, is_perfect: bool, isolated_flag: bool) -> void:
	if game_over: return
	
	var perfect_mult = 1
	if is_perfect: perfect_mult = 2
	
	if isolated_flag:
		current_score += (chain_length * LEVEL_NUMBER * perfect_mult) ^ 3
	else:
		current_score += (chain_length * LEVEL_NUMBER * perfect_mult) ^ 2
		
	LEVEL_NUMBER = 1 + floor(current_score / 500.0)

func _physics_process(delta: float) -> void:
	if game_over: return
	# move "Bubbles" map down
	var level_multiplier: float = LEVEL_NUMBER
	
	position.y += delta * BUBBLE_MAP_SPEED * (sqrt(level_multiplier))
	cur_y += delta * BUBBLE_MAP_SPEED * (sqrt(level_multiplier))
	if cur_y > RESPAWN_DIST:
		cur_y = 0
		spawn_new_row()

func spawn_new_row():
	if game_over: return
	# for coord in home row - 1 (like the row on top of the home row)
	# 		spawn new bubbles at random
	for column in range(LEFT_LIMIT, RIGHT_LIMIT + 1):
		var random_button = randi_range(0, 1)
		var random_strength = randi_range(0, 2)
		spawn_bubble(Vector2i(column, ROOT_ROW - 1), random_button, random_strength)
	ROOT_ROW -= 1
	refresh_root_row_bubbles()
	pass
	
func handle_game_over_event():
	game_over = true
