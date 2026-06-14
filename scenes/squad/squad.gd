extends Node
class_name Squad

# GDD §2 — Squad of 4 players
var squad_id: int = 0
var team_color: Color = Color.WHITE
var members: Array = []   # Array[CharacterBody2D]
var traitor_player = null # Set server-side only

var treasury = null       # Treasury node (Phase 5)
var hut = null            # Hut structure node (Phase 3)
var structures: Array = []

var is_eliminated := false

# ─── Traitor Token Assignment (server-authoritative) ──────────────────────────
func assign_traitor_token() -> void:
	if members.is_empty():
		return
	members.shuffle()
	traitor_player = members[0]
	traitor_player.is_traitor = true
	# Create the token component
	var token = load("res://scenes/squad/traitor_token.gd").new()
	token.owner_player = traitor_player
	traitor_player.add_child(token)
	print("Squad ", squad_id, " traitor assigned: ", traitor_player.player_name_str)

# ─── Helpers ──────────────────────────────────────────────────────────────────
func get_king():
	for m in members:
		if m.role == Constants.Role.KING:
			return m
	return null

func get_queen():
	for m in members:
		if m.role == Constants.Role.QUEEN:
			return m
	return null

func get_alive_count() -> int:
	var count = 0
	for m in members:
		if is_instance_valid(m) and m.stats.state != m.stats.HPState.DEAD:
			count += 1
	return count

func has_hut() -> bool:
	return is_instance_valid(hut)

func is_queen_alive_at_base() -> bool:
	var q = get_queen()
	if not is_instance_valid(q):
		return false
	if q.stats.state == q.stats.HPState.DEAD or q.stats.state == q.stats.HPState.DOWNED:
		return false
	# Check queen is near hut (within 10 tiles)
	if has_hut():
		var dist = q.global_position.distance_to(hut.global_position)
		return dist < Constants.TILE_SIZE.x * 10
	return false

func check_elimination() -> void:
	if get_alive_count() == 0:
		is_eliminated = true
		print("Squad ", squad_id, " has been eliminated!")
