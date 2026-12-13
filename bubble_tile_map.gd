extends TileMapLayer

var ROOT_ROW: int = 0
var cur_y: float = 0

const LEFT_LIMIT: int = 0
const RIGHT_LIMIT: int = 19
const RESPAWN_DIST: int = 16

func _enter_tree() -> void:
	EventBus.bubble_hit.connect(handle_bubble_hit_event)
	

func handle_bubble_hit_event(pos: Vector2, button_p_or_k: Enums.BUTTON_P_OR_K, button_strength: Enums.BUTTON_TYPE) -> void:
	# 1. spawn bubble
	# 2. calculate longest bubble chain
	# 		a. BFS, only add same bubbles to queue, add all to set
	#		b. if length(set) > 3, remove all nodes at that coordinate set
	#		c. add to score or w/e
	# 3. find any isolated bubbles
	# 		a. BFS from the TOP ROW NODES (which will change) as we spawn in
	# 		b. for cell in get_used_cells():
	#				if cell not in get_used_cells(): cell.remove_bubble()
	#		c. add to score or w/e
	pass
	
func spawn_bubble(coords: Vector2i, button_p_or_k: Enums.BUTTON_P_OR_K, button_strength: Enums.BUTTON_TYPE) -> void:
	pass

func despawn_bubble(coords: Array[Vector2i]) -> void:
	pass

func get_bubble_chain(starting_coord: Vector2i, button_types: Array[Enums.BUTTON_P_OR_K], button_strengths: Array[Enums.BUTTON_TYPE]) -> Array[Vector2i]:
	return []

func _physics_process(delta: float) -> void:
	# move "Bubbles" map down
	# if cur_y > SPAWN_NEW_ROW:
	# 	spawn new row
	pass 

func spawn_new_row():
	# for coord in home row - 1 (like the row on top of the home row)
	# 		spawn new bubbles at random
	pass
