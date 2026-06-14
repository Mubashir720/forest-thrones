extends StructureBase

var balance: int = 0
var label_node: Label = null
var _is_stealing := false
var _steal_timer := 0.0
var _stealing_player = null

func _ready() -> void:
	# For Treasury chest, we pre-assign a default data if not set
	if not data:
		var t_data = load("res://scenes/structures/structure_data.gd").new()
		t_data.structure_name = "Treasury"
		t_data.cost = {}
		t_data.max_hp = 200.0
		t_data.is_flammable = false
		t_data.is_moveable = false
		t_data.grid_footprint = Vector2i(1, 1)
		t_data.scene_path = "res://scenes/economy/treasury.gd"
		data = t_data

	super._ready()
	state = StructureState.ACTIVE
	hp = max_hp
	
	# Register with the squad
	var game_manager = get_node_or_null("/root/GameManager")
	if game_manager and squad_id >= 0 and squad_id < game_manager.squads.size():
		var squad = game_manager.squads[squad_id]
		if squad:
			squad.treasury = self
			# Grab fallback balance
			if squad.has_meta("fallback_balance"):
				balance = squad.get_meta("fallback_balance")
				squad.remove_meta("fallback_balance")

	# Add floating coin label
	label_node = Label.new()
	label_node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_node.position = Vector2(-40, -42)
	label_node.size = Vector2(80, 20)
	label_node.add_theme_font_size_override("font_size", 12)
	label_node.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2)) # Gold
	add_child(label_node)
	
	set_process(true)

func _process(delta: float) -> void:
	super._process(delta)
	if is_instance_valid(label_node):
		label_node.text = "GOLD: %d" % balance
		
	if _is_stealing:
		_process_stealing(delta)

func deposit(amount: int) -> void:
	balance += amount
	_play_shimmer_effect()
	queue_redraw()

func withdraw(amount: int) -> bool:
	if balance < amount:
		return false
	balance -= amount
	queue_redraw()
	return true

func try_interact(player: CharacterBody2D) -> bool:
	if state == StructureState.DESTROYED:
		return false
		
	# Check if player is a rogue traitor
	if player.has_meta("rogue_state") and player.get_meta("rogue_state") == true:
		# Traitor starts stealing
		start_stealing(player)
		return true
		
	# Check if player is on the same squad
	var p_squad_id = player.get_meta("squad_id", -1)
	if p_squad_id == squad_id:
		if player.coins > 0:
			var deposited = player.coins
			deposit(deposited)
			player.coins = 0
			print("Deposited ", deposited, " coins. Treasury Balance: ", balance)
			_spawn_floating_text("+%d Gold" % deposited, Color(1, 0.8, 0.2))
		else:
			# Withdraw some coins (e.g. 10) if treasury has it
			var amount = min(10, balance)
			if amount > 0:
				if withdraw(amount):
					player.coins += amount
					print("Withdrew ", amount, " coins. Player Wallet: ", player.coins)
					_spawn_floating_text("-%d Gold" % amount, Color(1, 0.5, 0.1))
			else:
				print("Treasury is empty!")
				_spawn_floating_text("Empty!", Color(0.7, 0.7, 0.7))
		return true
	else:
		print("This is an enemy Treasury! You cannot access it.")
		_spawn_floating_text("Locked!", Color(0.9, 0.2, 0.2))
		return false

func start_stealing(player: CharacterBody2D) -> void:
	if _is_stealing:
		return
	_is_stealing = true
	_steal_timer = 0.0
	_stealing_player = player
	print("Traitor is stealing from Treasury...")
	
	# Show stealing progress bar using the structure build_bar
	build_bar.visible = true
	build_bar.max_value = 3.0
	build_bar.value = 0.0

func _process_stealing(delta: float) -> void:
	if not is_instance_valid(_stealing_player) or _stealing_player.global_position.distance_to(global_position) > 100.0:
		cancel_stealing()
		return
		
	_steal_timer += delta
	build_bar.value = _steal_timer
	
	if _steal_timer >= 3.0:
		complete_stealing()

func cancel_stealing() -> void:
	_is_stealing = false
	_stealing_player = null
	build_bar.visible = false
	print("Stealing cancelled.")

func complete_stealing() -> void:
	_is_stealing = false
	build_bar.visible = false
	if is_instance_valid(_stealing_player):
		var stolen_amount = balance
		balance = 0
		_stealing_player.coins += stolen_amount
		EventBus.treasury_stolen.emit(_stealing_player, squad_id, stolen_amount)
		print("Traitor stole ", stolen_amount, " coins from squad ", squad_id)
		_spawn_floating_text("STOLEN! %d Gold" % stolen_amount, Color(1.0, 0.2, 0.2))
	_stealing_player = null
	queue_redraw()

func destroy() -> void:
	if state == StructureState.DESTROYED:
		return
	# Scatter 50% of coins as CoinPickups
	var scatter_amount = int(balance * 0.5)
	if scatter_amount > 0:
		call_deferred("_scatter_coins", scatter_amount)
	
	# Remove registry
	var game_manager = get_node_or_null("/root/GameManager")
	if game_manager and squad_id >= 0 and squad_id < game_manager.squads.size():
		var squad = game_manager.squads[squad_id]
		if squad and squad.treasury == self:
			squad.treasury = null
			
	EventBus.treasury_destroyed.emit(squad_id, scatter_amount)
	super.destroy()

func _scatter_coins(amount: int) -> void:
	var world = get_tree().current_scene.find_child("World", true, false)
	var coin_pickup_scene = load("res://scenes/economy/coin_pickup.tscn")
	if not world or not coin_pickup_scene:
		return
		
	var entities = world.get_node_or_null("Entities")
	var parent_node = entities if entities else world
	
	# Group coins into visual pickups of value e.g. 5, 2, or 1
	var remaining = amount
	while remaining > 0:
		var coin_val = 1
		if remaining >= 10:
			coin_val = 10
		elif remaining >= 5:
			coin_val = 5
		remaining -= coin_val
		
		# Spawn pickup
		var pickup = coin_pickup_scene.instantiate()
		pickup.value = coin_val
		pickup.global_position = global_position
		parent_node.add_child(pickup)
		
		# Apply scatter velocity
		var angle = randf() * TAU
		var speed = randf_range(50.0, 150.0)
		var velocity = Vector2(cos(angle), sin(angle)) * speed
		pickup.start_scatter(velocity)

func _play_shimmer_effect() -> void:
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.08)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.08)

func _spawn_floating_text(text_str: String, color: Color) -> void:
	var label := Label.new()
	label.text = text_str
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.global_position = global_position + Vector2(randf_range(-15.0, 15.0), -30.0)
	get_tree().current_scene.add_child(label)
	
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 40.0, 0.8)
	tween.tween_property(label, "modulate:a", 0.0, 0.6).set_delay(0.2)
	tween.tween_callback(label.queue_free).set_delay(0.8)

func _draw() -> void:
	if state == StructureState.CONSTRUCTING:
		super._draw()
		return
		
	# Draw Wood Chest with Iron bands
	var wood_color = Color(0.36, 0.20, 0.09)
	var iron_color = Color(0.3, 0.3, 0.35)
	var lock_color = Color(1.0, 0.8, 0.1)
	
	# Base Box
	draw_rect(Rect2(-16, -10, 32, 22), wood_color)
	draw_rect(Rect2(-16, -10, 32, 22), Color.BLACK, false, 2.0)
	
	# Lid curve (draw top ellipse sector)
	var lid_pts = PackedVector2Array()
	var steps = 12
	for i in range(steps + 1):
		var angle = -PI + (float(i) / steps) * PI
		lid_pts.append(Vector2(cos(angle) * 16, sin(angle) * 8 - 10))
	draw_polygon(lid_pts, [wood_color])
	for i in range(steps):
		draw_line(lid_pts[i], lid_pts[i+1], Color.BLACK, 2.0)
		
	# Iron bands (left/right)
	draw_line(Vector2(-10, -14), Vector2(-10, 12), iron_color, 3.0)
	draw_line(Vector2(10, -14), Vector2(10, 12), iron_color, 3.0)
	
	# Lock
	draw_circle(Vector2(0, -5), 3.0, lock_color)
	draw_rect(Rect2(-2, -5, 4, 8), lock_color)
	
	if state == StructureState.BURNING:
		super._draw()
