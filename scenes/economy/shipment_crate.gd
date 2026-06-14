extends StaticBody2D
class_name ShipmentCrate

var _target_y := 0.0
var _is_falling := true
var _fall_speed := 160.0
var _parachute_alpha := 1.0

var _is_looting := false
var _loot_timer := 0.0
var _looting_player = null

var label_node: Label = null
var progress_bar: ProgressBar = null

func _ready() -> void:
	add_to_group("crates")
	_target_y = global_position.y
	# Start falling from high above
	global_position.y -= 400.0
	
	# Programmatic CollisionShape2D for crate block
	var col_shape := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 24.0
	col_shape.shape = shape
	add_child(col_shape)
	
	# Programmatic Interaction Area2D (Layer 4)
	var interact_area := Area2D.new()
	interact_area.name = "InteractArea"
	interact_area.collision_layer = 4
	interact_area.collision_mask = 0
	interact_area.monitoring = false
	var interact_col := CollisionShape2D.new()
	var interact_shape := CircleShape2D.new()
	interact_shape.radius = 48.0
	interact_col.shape = interact_shape
	interact_area.add_child(interact_col)
	add_child(interact_area)
	
	# Programmatic progress bar
	progress_bar = ProgressBar.new()
	progress_bar.show_percentage = false
	progress_bar.custom_minimum_size = Vector2(50, 6)
	progress_bar.position = Vector2(-25, -45)
	progress_bar.visible = false
	add_child(progress_bar)
	
	# Floating label
	label_node = Label.new()
	label_node.text = "FALLING CRATE"
	label_node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_node.position = Vector2(-50, -62)
	label_node.size = Vector2(100, 20)
	label_node.add_theme_font_size_override("font_size", 9)
	label_node.add_theme_color_override("font_color", Color(1.0, 0.5, 0.1))
	add_child(label_node)
	
	# Event notify
	EventBus.legendary_moment.emit("shipment_dropped", [])

func _process(delta: float) -> void:
	if _is_falling:
		_process_falling(delta)
	else:
		if _parachute_alpha > 0.0:
			_parachute_alpha = max(0.0, _parachute_alpha - delta * 2.0)
			queue_redraw()
			
		if _is_looting:
			_process_looting(delta)
			
	# Slow bobbing for beacon
	queue_redraw()

func _process_falling(delta: float) -> void:
	global_position.y += _fall_speed * delta
	if global_position.y >= _target_y:
		global_position.y = _target_y
		_is_falling = false
		_play_landing_juice()

func _play_landing_juice() -> void:
	if is_instance_valid(label_node):
		label_node.text = "SHIPMENT CRATE"
		label_node.add_theme_color_override("font_color", Color(0.2, 0.9, 0.3))
	
	# Spawn landing smoke particles
	var world = get_tree().current_scene.find_child("World", true, false)
	var combat_manager = get_node_or_null("/root/CombatManager")
	if combat_manager and combat_manager.has_method("_spawn_dust"):
		combat_manager._spawn_dust(global_position)
		combat_manager._spawn_dust(global_position + Vector2(15, 5))
		combat_manager._spawn_dust(global_position + Vector2(-15, -5))
		
	# Cam shake
	if combat_manager and combat_manager.has_method("_trigger_camera_shake"):
		combat_manager._trigger_camera_shake(0.2, 3.0)
		
	# Scale bounce
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.2, 0.8), 0.08)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.12)

func try_interact(player: CharacterBody2D) -> bool:
	if _is_falling or _is_looting:
		return false
		
	_is_looting = true
	_loot_timer = 0.0
	_looting_player = player
	
	if progress_bar:
		progress_bar.visible = true
		progress_bar.max_value = 3.0
		progress_bar.value = 0.0
		
	print(player.name, " started looting shipment crate...")
	return true

func _process_looting(delta: float) -> void:
	if not is_instance_valid(_looting_player) or _looting_player.global_position.distance_to(global_position) > 80.0:
		cancel_looting()
		return
		
	_loot_timer += delta
	if progress_bar:
		progress_bar.value = _loot_timer
		
	if _loot_timer >= 3.0:
		complete_looting()

func cancel_looting() -> void:
	_is_looting = false
	_looting_player = null
	if progress_bar:
		progress_bar.visible = false
	print("Looting cancelled.")

func complete_looting() -> void:
	_is_looting = false
	if progress_bar:
		progress_bar.visible = false
		
	if is_instance_valid(_looting_player):
		var gold = randi_range(20, 40)
		_looting_player.coins += gold
		# Add a rare item or resource (e.g. 5 Metal)
		_looting_player.add_resource(Constants.ResourceType.METAL, 5)
		
		# Floating logs
		_spawn_floating_text("+%d Gold" % gold, Color(1, 0.84, 0))
		_spawn_floating_text("+5 Metal", Color(0.6, 0.6, 0.7))
		
		var p_squad_id = _looting_player.get_meta("squad_id", -1)
		var game_manager = get_node_or_null("/root/GameManager")
		if game_manager and p_squad_id >= 0 and p_squad_id < game_manager.squads.size():
			var squad = game_manager.squads[p_squad_id]
			if squad:
				EventBus.coins_earned.emit(squad, gold, "shipment")
				
		_looting_player.call_deferred("queue_redraw")
		print(_looting_player.name, " looted Shipment Crate: ", gold, " Gold, 5 Metal.")
		
	_looting_player = null
	
	# Despawn anim
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2.ZERO, 0.2)
	tween.tween_callback(queue_free)

func _spawn_floating_text(text_str: String, color: Color) -> void:
	var label := Label.new()
	label.text = text_str
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.global_position = global_position + Vector2(randf_range(-15.0, 15.0), -30.0)
	get_tree().current_scene.add_child(label)
	
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 45.0, 0.9)
	tween.tween_property(label, "modulate:a", 0.0, 0.6).set_delay(0.3)
	tween.tween_callback(label.queue_free).set_delay(0.9)

func _draw() -> void:
	# Crate Box
	var wood_color = Color(0.46, 0.28, 0.16)
	var steel_color = Color(0.5, 0.55, 0.6)
	
	# Base
	draw_rect(Rect2(-16, -16, 32, 32), wood_color)
	draw_rect(Rect2(-16, -16, 32, 32), Color.BLACK, false, 2.0)
	
	# Cross wood braces
	draw_line(Vector2(-16, -16), Vector2(16, 16), wood_color.darkened(0.2), 3.0)
	draw_line(Vector2(16, -16), Vector2(-16, 16), wood_color.darkened(0.2), 3.0)
	
	# Metal straps (borders/corners)
	draw_rect(Rect2(-16, -16, 6, 32), steel_color)
	draw_rect(Rect2(10, -16, 6, 32), steel_color)
	
	# Draw parachute (only if falling or detaching)
	if _parachute_alpha > 0.0:
		var para_color := Color(0.9, 0.9, 0.9, _parachute_alpha)
		var rope_color := Color(0.2, 0.2, 0.2, _parachute_alpha * 0.7)
		
		# Draw parachute strings connecting to crate corners
		draw_line(Vector2(-12, -16), Vector2(-20, -50), rope_color, 1.0)
		draw_line(Vector2(-12, -16), Vector2(0, -50), rope_color, 1.0)
		draw_line(Vector2(12, -16), Vector2(0, -50), rope_color, 1.0)
		draw_line(Vector2(12, -16), Vector2(20, -50), rope_color, 1.0)
		
		# Draw large curved parachute dome above
		var dome_pts = PackedVector2Array()
		var steps = 16
		for i in range(steps + 1):
			var angle = -PI + (float(i) / steps) * PI
			dome_pts.append(Vector2(cos(angle) * 32, sin(angle) * 16 - 55))
		# Bottom edge curve scallops
		for i in range(steps, -1, -1):
			var angle = -PI + (float(i) / steps) * PI
			var scalloped_pos = Vector2(cos(angle) * 32, sin(angle) * 16 - 55)
			# Add scallop bobbing offset
			scalloped_pos.y += abs(sin(float(i)/steps * PI * 4)) * 3.0
			dome_pts.append(scalloped_pos)
			
		draw_polygon(dome_pts, [para_color])
		
		# Draw outline for parachute dome
		for i in range(steps):
			var angle_a = -PI + (float(i) / steps) * PI
			var angle_b = -PI + (float(i+1) / steps) * PI
			draw_line(Vector2(cos(angle_a) * 32, sin(angle_a) * 16 - 55), Vector2(cos(angle_b) * 32, sin(angle_b) * 16 - 55), Color.BLACK, 1.5)
			
	# Beacon light: glowing green dot
	var pulse = sin(Time.get_ticks_msec() * 0.005) * 3.0 + 4.0
	draw_circle(Vector2(0, -2), pulse, Color(0.2, 0.9, 0.3, 0.7))
	draw_circle(Vector2(0, -2), 2.0, Color.WHITE)
