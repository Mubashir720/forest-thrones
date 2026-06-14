extends Node
class_name MomentsEngine

# Queue of captured screenshots: array of ImageTextures
var frames: Array = []
const MAX_FRAMES := 60 # 30 seconds at 0.5s interval
var _capture_timer := 0.0

# Saved highlight moment: { title, frames: Array }
var saved_moment: Dictionary = {}

# Escape tracking: prisoner_node -> escape_time
var _escaped_prisoners: Dictionary = {}

func _ready() -> void:
	# Connect to event signals for detection
	EventBus.player_downed.connect(_on_player_downed)
	EventBus.player_killed.connect(_on_player_killed)
	EventBus.prisoner_escaped.connect(_on_prisoner_escaped)
	
	set_process(true)

func _process(delta: float) -> void:
	_capture_timer += delta
	if _capture_timer >= 0.5:
		_capture_timer = 0.0
		_capture_frame()
		
	_check_escapes(delta)

func _capture_frame() -> void:
	var viewport = get_viewport()
	if not viewport:
		return
		
	# Safe capture check: wait until frame rendering is complete
	# In Godot 4, viewport.get_texture() is instantly accessible
	var tex = viewport.get_texture()
	if tex:
		var img = tex.get_image()
		if img and not img.is_empty():
			# Scale down to 256x144 for memory efficiency
			img.resize(256, 144, Image.INTERPOLATE_NEAREST)
			var small_tex = ImageTexture.create_from_image(img)
			frames.append(small_tex)
			
			if frames.size() > MAX_FRAMES:
				frames.pop_front()

func _check_escapes(delta: float) -> void:
	var expired = []
	for p in _escaped_prisoners.keys():
		_escaped_prisoners[p] -= delta
		if _escaped_prisoners[p] <= 0.0:
			expired.append(p)
			continue
			
		# Check if prisoner has returned to their Hut (within 100px)
		if is_instance_valid(p):
			var game_manager = get_node_or_null("/root/GameManager")
			var squad_id = p.get_meta("squad_id", -1)
			if game_manager and squad_id >= 0 and squad_id < game_manager.squads.size():
				var squad = game_manager.squads[squad_id]
				if squad and is_instance_valid(squad.hut):
					if p.global_position.distance_to(squad.hut.global_position) < 120.0:
						# Great Escape succeeded!
						trigger_moment("GREAT ESCAPE", p)
						expired.append(p)
						
	for k in expired:
		_escaped_prisoners.erase(k)

# Trigger Moment presentation
func trigger_moment(title: String, player: Node2D) -> void:
	# Prevent triggers in quick succession
	if not saved_moment.is_empty() and saved_moment.title == title:
		return
		
	# Save current frame buffer clip
	saved_moment = {
		"title": title,
		"frames": frames.duplicate()
	}
	
	print("MOMENT DETECTED: ", title, " involving ", player.name)
	EventBus.legendary_moment.emit(title, [player])
	
	# Show cinematicSlow-motion letterbox overlay
	var cinematic_scene = load("res://scenes/moments/cinematic_cut.tscn")
	if cinematic_scene:
		var cut = cinematic_scene.instantiate()
		get_tree().current_scene.add_child(cut)
		cut.play_moment(title)

# Detectors
func _on_player_downed(target: Node2D) -> void:
	if not is_instance_valid(target):
		return
		
	# Betrayal Check: downing a teammate as a traitor
	# We can examine the combat history or check players' metadata
	var target_squad_id = target.get_meta("squad_id", -1)
	
	# Check who downed this target
	# For local testing, we can assume the local player did it if they are close
	var player = get_tree().current_scene.find_child("Player", true, false)
	if is_instance_valid(player) and player.global_position.distance_to(target.global_position) < 100.0:
		var p_squad_id = player.get_meta("squad_id", -1)
		if p_squad_id == target_squad_id and player.is_traitor:
			trigger_moment("BETRAYAL", player)

func _on_player_killed(target: Node2D, killer: Node2D) -> void:
	# Last Stand Check:
	# Killer is low HP (< 20) and has no alive squadmates
	if is_instance_valid(killer) and killer.has_method("take_damage"):
		if killer.stats.hp < 20.0:
			var squad_id = killer.get_meta("squad_id", -1)
			var game_manager = get_node_or_null("/root/GameManager")
			if game_manager and squad_id >= 0 and squad_id < game_manager.squads.size():
				var squad = game_manager.squads[squad_id]
				if squad and squad.get_alive_count() == 1:
					trigger_moment("LAST STAND", killer)

func _on_prisoner_escaped(prisoner: Node2D, _method: String) -> void:
	if is_instance_valid(prisoner):
		# Starts tracking for 15s escape run
		_escaped_prisoners[prisoner] = 15.0
		print("Tracking ", prisoner.name, " for Great Escape...")
