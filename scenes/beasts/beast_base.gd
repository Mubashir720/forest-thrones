extends CharacterBody2D
class_name BeastBase

enum BeastState { WANDER, AGGRO, ATTACK, TAMING, COMPANION }

# Stats
@export var max_hp := 50.0
@export var hp := 50.0
@export var speed := 120.0
@export var damage := 8.0
@export var beast_type := "Beast"

# Taming
var is_tamed := false
var taming_progress := 0.0
var taming_required := 3.0 # e.g. item count or seconds
var owner_player: CharacterBody2D = null
var name_str := "Wild Beast"

# AI
var state: int = BeastState.WANDER
var home_position: Vector2
var target_entity: Node2D = null
var current_path: Array[Vector2i] = []
var path_index := 0
var _ai_timer := 0.0
var _attack_cooldown := 0.0
var _anim_timer := 0.0

# Sub-nodes
var name_label: Label = null
var hp_bar: ProgressBar = null
var taming_bar: ProgressBar = null
var interact_area: Area2D = null

func _ready() -> void:
	home_position = global_position
	hp = max_hp
	add_to_group("beasts")
	
	# Programmatic CollisionShape2D
	var body_col := CollisionShape2D.new()
	var body_shape := CircleShape2D.new()
	body_shape.radius = 16.0
	body_col.shape = body_shape
	add_child(body_col)
	
	# Programmatic InteractArea (Layer 4)
	interact_area = Area2D.new()
	interact_area.name = "InteractArea"
	interact_area.collision_layer = 4
	interact_area.collision_mask = 0
	interact_area.monitoring = false
	var interact_col := CollisionShape2D.new()
	var interact_shape := CircleShape2D.new()
	interact_shape.radius = 42.0
	interact_col.shape = interact_shape
	interact_area.add_child(interact_col)
	add_child(interact_area)
	
	# Floating name label
	name_label = Label.new()
	name_label.text = name_str
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.position = Vector2(-50, -42)
	name_label.size = Vector2(100, 16)
	name_label.add_theme_font_size_override("font_size", 9)
	add_child(name_label)
	
	# Health bar
	hp_bar = ProgressBar.new()
	hp_bar.show_percentage = false
	hp_bar.custom_minimum_size = Vector2(30, 4)
	hp_bar.position = Vector2(-15, -24)
	var sb_fill = StyleBoxFlat.new()
	sb_fill.bg_color = Color(0.8, 0.2, 0.2)
	hp_bar.add_theme_stylebox_override("fill", sb_fill)
	add_child(hp_bar)
	
	# Taming progress bar
	taming_bar = ProgressBar.new()
	taming_bar.show_percentage = false
	taming_bar.custom_minimum_size = Vector2(30, 4)
	taming_bar.position = Vector2(-15, -18)
	taming_bar.visible = false
	var sb_tame = StyleBoxFlat.new()
	sb_tame.bg_color = Color(0.8, 0.3, 0.8) # Purple
	taming_bar.add_theme_stylebox_override("fill", sb_tame)
	add_child(taming_bar)

func try_interact(player: CharacterBody2D) -> bool:
	if is_tamed:
		print("This beast is already tamed! Owner: ", owner_player.name)
		return false
		
	# Check if player has the taming item needed
	var can_tame = check_taming_requirements(player)
	if can_tame:
		start_taming(player)
		return true
	else:
		print("You do not have the resources to tame this ", beast_type)
		_spawn_floating_text("Needs Bait!", Color(0.9, 0.2, 0.2))
		return false

func check_taming_requirements(player: CharacterBody2D) -> bool:
	# Default: needs at least 1 Food to trigger
	return player.inventory.get(Constants.ResourceType.FOOD, 0) > 0

func deduct_taming_requirements(player: CharacterBody2D) -> void:
	player.inventory[Constants.ResourceType.FOOD] -= 1
	player.call_deferred("queue_redraw")

func start_taming(player: CharacterBody2D) -> void:
	state = BeastState.TAMING
	taming_progress = 0.0
	target_entity = player
	taming_bar.visible = true
	taming_bar.max_value = taming_required
	taming_bar.value = 0.0
	print("Taming started...")

func _process(delta: float) -> void:
	_anim_timer += delta * (speed / 30.0 if velocity.length() > 5.0 else 2.0)
	
	if is_instance_valid(name_label):
		name_label.text = "%s (%s)" % [name_str, beast_type] if is_tamed else "Wild %s" % beast_type
		
	if is_instance_valid(hp_bar):
		hp_bar.max_value = max_hp
		hp_bar.value = hp
		hp_bar.visible = hp < max_hp
		
	if state == BeastState.TAMING:
		_process_taming(delta)
		
	_attack_cooldown = max(0.0, _attack_cooldown - delta)
	queue_redraw()

func _process_taming(delta: float) -> void:
	if not is_instance_valid(target_entity) or target_entity.global_position.distance_to(global_position) > 100.0:
		cancel_taming()
		return
		
	taming_progress += delta
	taming_bar.value = taming_progress
	
	if taming_progress >= taming_required:
		complete_taming(target_entity)

func cancel_taming() -> void:
	state = BeastState.WANDER
	taming_bar.visible = false
	target_entity = null
	print("Taming cancelled.")

func complete_taming(player: CharacterBody2D) -> void:
	state = BeastState.COMPANION
	taming_bar.visible = false
	is_tamed = true
	owner_player = player
	
	deduct_taming_requirements(player)
	
	# Random name assignment
	var names = ["Shadow", "Fangs", "Hunter", "Stalker", "Goldie", "Bozo"]
	name_str = names[randi() % names.size()]
	
	# Taming burst VFX
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.3, 1.3), 0.1)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.1)
	
	_spawn_floating_text("Tamed! " + name_str, Color(1, 0.4, 0.8))
	EventBus.beast_tamed.emit(player, beast_type)
	print("Beast tamed successfully: ", name_str)

func _physics_process(delta: float) -> void:
	if state == BeastState.TAMING:
		velocity = Vector2.ZERO
		move_and_slide()
		return
		
	_ai_timer += delta
	
	match state:
		BeastState.WANDER:
			_process_wander_ai(delta)
		BeastState.COMPANION:
			_process_companion_ai(delta)
		BeastState.ATTACK:
			_process_attack_ai(delta)
			
	move_and_slide()

func _process_wander_ai(delta: float) -> void:
	# Check for nearby players to aggro (within 120 pixels) if not tamed
	var world = get_tree().current_scene.find_child("World", true, false)
	if world:
		var players = get_tree().get_nodes_in_group("players")
		# Also check the local player manually
		var local_player = get_tree().current_scene.find_child("Player", true, false)
		if is_instance_valid(local_player) and local_player.global_position.distance_to(global_position) < 120.0:
			if local_player.stats.state != local_player.stats.HPState.DEAD:
				state = BeastState.ATTACK
				target_entity = local_player
				current_path.clear()
				print("Beast aggro on: ", local_player.name)
				return
				
	# Wandering path choice
	if _ai_timer >= 6.0:
		_ai_timer = 0.0
		# Pick random position around home
		var rand_offset = Vector2i(randi_range(-3, 3), randi_range(-3, 3))
		var world_ref = get_tree().current_scene.find_child("World", true, false)
		if world_ref:
			var home_grid = world_ref.world_to_grid(home_position)
			var target_grid = home_grid + rand_offset
			if world_ref.is_walkable(target_grid):
				_navigate_to(target_grid)
				
	_follow_path()

func _process_companion_ai(delta: float) -> void:
	if not is_instance_valid(owner_player):
		state = BeastState.WANDER
		is_tamed = false
		owner_player = null
		return
		
	# Follow owner
	var dist = global_position.distance_to(owner_player.global_position)
	if dist > 300.0:
		# Teleport if too far
		global_position = owner_player.global_position + Vector2(randf_range(-30, 30), randf_range(-30, 30))
		current_path.clear()
	elif dist > 80.0:
		# Navigate towards owner's grid cell
		if _ai_timer >= 0.5:
			_ai_timer = 0.0
			var world = get_tree().current_scene.find_child("World", true, false)
			if world:
				var owner_grid = world.world_to_grid(owner_player.global_position)
				_navigate_to(owner_grid)
		_follow_path()
	else:
		velocity = velocity.lerp(Vector2.ZERO, delta * 5.0)

func _process_attack_ai(delta: float) -> void:
	if not is_instance_valid(target_entity) or (target_entity.has_method("stats") and target_entity.stats.state == target_entity.stats.HPState.DEAD):
		state = BeastState.WANDER
		target_entity = null
		current_path.clear()
		return
		
	# Chase
	var dist = global_position.distance_to(target_entity.global_position)
	if dist > 250.0:
		# Lose aggro
		state = BeastState.WANDER
		target_entity = null
		current_path.clear()
		return
		
	if dist < 42.0:
		# Attack!
		velocity = Vector2.ZERO
		if _attack_cooldown <= 0.0:
			_attack_cooldown = 1.2
			_perform_attack()
	else:
		# Navigate to target
		if _ai_timer >= 0.4:
			_ai_timer = 0.0
			var world = get_tree().current_scene.find_child("World", true, false)
			if world:
				var target_grid = world.world_to_grid(target_entity.global_position)
				_navigate_to(target_grid)
		_follow_path()

func _perform_attack() -> void:
	if is_instance_valid(target_entity) and target_entity.has_method("take_damage"):
		# Apply damage
		target_entity.take_damage(damage)
		# Trigger visual bite scale twitch
		var tween = create_tween()
		var face_dir = (target_entity.global_position - global_position).normalized()
		tween.tween_property(self, "position", position + face_dir * 12.0, 0.06)
		tween.tween_property(self, "position", position, 0.08)
		print(name_str, " bit ", target_entity.name, " for ", damage, " Dmg.")
		
		# VFX overlay
		var combat_manager = get_node_or_null("/root/CombatManager")
		if combat_manager and combat_manager.has_method("process_hit"):
			# Spawn impact numbers / flash
			combat_manager._spawn_damage_number(target_entity.global_position, damage, target_entity)

func _navigate_to(target_grid: Vector2i) -> void:
	var world = get_tree().current_scene.find_child("World", true, false)
	if world:
		var my_grid = world.world_to_grid(global_position)
		current_path = world.get_grid_path(my_grid, target_grid)
		path_index = 0

func _follow_path() -> void:
	if current_path.is_empty() or path_index >= current_path.size():
		velocity = Vector2.ZERO
		return
		
	var world = get_tree().current_scene.find_child("World", true, false)
	if not world:
		return
		
	var target_world_pos = world.grid_to_world(current_path[path_index])
	var dist = global_position.distance_to(target_world_pos)
	
	if dist < 8.0:
		path_index += 1
		if path_index >= current_path.size():
			velocity = Vector2.ZERO
			current_path.clear()
			return
		target_world_pos = world.grid_to_world(current_path[path_index])
		
	var dir = (target_world_pos - global_position).normalized()
	velocity = dir * speed

func take_damage(amount: float) -> void:
	hp = clamp(hp - amount, 0.0, max_hp)
	
	# Aggro on attacker if wild
	if not is_tamed and state == BeastState.WANDER:
		# Grab attacker
		var local_player = get_tree().current_scene.find_child("Player", true, false)
		if local_player:
			state = BeastState.ATTACK
			target_entity = local_player
			
	# Damage shake
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color(1.5, 0.3, 0.3), 0.05)
	tween.tween_property(self, "modulate", Color.WHITE, 0.15)
	
	if hp <= 0.0:
		die()

func die() -> void:
	# Notify
	EventBus.beast_died.emit(self, "killed")
	
	# Drop resource (mutated wolves drop Metal, regular drop Food)
	var world = get_tree().current_scene.find_child("World", true, false)
	var coin_pickup_scene = load("res://scenes/economy/coin_pickup.tscn") # Re-use Area2D drops
	if world:
		# Spawn resource node pickup or food
		print(name_str, " died. Dropping resources.")
		
	# Scale down and delete
	set_process(false)
	set_physics_process(false)
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2.ZERO, 0.3)
	tween.tween_callback(queue_free)

func _spawn_floating_text(text_str: String, color: Color) -> void:
	var label := Label.new()
	label.text = text_str
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.global_position = global_position + Vector2(randf_range(-10.0, 10.0), -20.0)
	get_tree().current_scene.add_child(label)
	
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 30.0, 0.7)
	tween.tween_property(label, "modulate:a", 0.0, 0.5).set_delay(0.2)
	tween.tween_callback(label.queue_free).set_delay(0.7)
