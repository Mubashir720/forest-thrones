extends CharacterBody2D

# ─── Configuration ────────────────────────────────────────────────────────────
@export var role: Constants.Role = Constants.Role.SOLDIER_A
var archetype: String = ""
var base_speed := 200.0
var player_name_str := "Player"

# ─── Sub-systems ──────────────────────────────────────────────────────────────
var stats: RefCounted        # PlayerStats instance
var state_machine: RefCounted # PlayerStateMachine instance

# ─── Inventory ────────────────────────────────────────────────────────────────
var inventory: Dictionary = {
	Constants.ResourceType.WOOD: 0,
	Constants.ResourceType.STONE: 0,
	Constants.ResourceType.FOOD: 0,
	Constants.ResourceType.WATER: 0,
	Constants.ResourceType.METAL: 0,
	Constants.ResourceType.HERBS: 0,
}
var coins := 0
var max_carry := 30

# ─── Traitor ──────────────────────────────────────────────────────────────────
var is_traitor := false
var is_rogue := false

# ─── Visual State ─────────────────────────────────────────────────────────────
var _face_direction := Vector2.DOWN
var _current_hp_state: int = 0  # Mirrors PlayerStats.HPState
var carrying_hut_data: StructureData = null
var is_harvesting := false
var _swing_angle := 0.0
var _walk_cycle_timer := 0.0
var _last_level := 1

# ─── Weapons & Combat ─────────────────────────────────────────────────────────
var equipped_weapon: Node = null   # WeaponBase or BowBase
var _capture_hold_timer := 0.0
var _is_bow_drawn := false
const CAPTURE_HOLD_REQUIRED := 2.0  # Hold R for 2s to handcuff

# Role colours for 2.5D sprite rendering
const ROLE_COLORS := {
	Constants.Role.KING:     Color(0.85, 0.72, 0.15),   # Gold
	Constants.Role.QUEEN:    Color(0.72, 0.15, 0.75),   # Purple
	Constants.Role.SOLDIER_A: Color(0.20, 0.52, 0.90),  # Blue
	Constants.Role.SOLDIER_B: Color(0.15, 0.75, 0.42),  # Green
}

@onready var interact_area: Area2D = $InteractArea

# ─── Initialise ───────────────────────────────────────────────────────────────
func _ready() -> void:
	# Build stats sub-system
	stats = load("res://scenes/player/player_stats.gd").new()
	stats.initialize(role)
	stats.hp_changed.connect(_on_hp_changed)
	stats.state_changed.connect(_on_stat_state_changed)
	stats.xp_changed.connect(_on_xp_changed)

	# Role-based speed modifiers (GDD §4)
	match role:
		Constants.Role.KING:     base_speed = 190.0
		Constants.Role.QUEEN:    base_speed = 200.0
		Constants.Role.SOLDIER_A: base_speed = 180.0
		Constants.Role.SOLDIER_B: base_speed = 230.0

	# Build state machine
	state_machine = load("res://scenes/player/states/player_state_machine.gd").new()
	state_machine.init_states(self)

	# Register with minimap
	var minimap = get_tree().current_scene.find_child("Minimap", true, false)
	if minimap and minimap.has_method("set_player"):
		minimap.set_player(self)

	# Register with HUD
	var hud = get_tree().current_scene.find_child("HUD", true, false)
	if hud and hud.has_method("set_player"):
		hud.set_player(self)

	# ─── Phase 4: Hurtbox Setup ───────────────────────────────────────────────
	_setup_hurtbox()

	# ─── Phase 4: Default weapon (Sword) ─────────────────────────────────────
	equip_weapon(load("res://scenes/combat/weapons/sword.gd").new())

# ─── Main Loop ────────────────────────────────────────────────────────────────
func _process(delta: float) -> void:
	state_machine.update(delta)
	stats.update_decay(delta)
	
	if state_machine.current_state == state_machine.states.get("walk") or state_machine.current_state == state_machine.states.get("downed"):
		var speed_factor = 12.0 if state_machine.current_state == state_machine.states.get("walk") else 4.0
		_walk_cycle_timer += delta * speed_factor
		queue_redraw()
	else:
		if _walk_cycle_timer != 0.0:
			_walk_cycle_timer = 0.0
			queue_redraw()

func _physics_process(delta: float) -> void:
	state_machine.physics_update(delta)
	# Harvest interaction
	if Input.is_action_just_pressed("interact"):
		_try_harvest_nearest_node()
		
	# Verification runner for Phase 5, 6, 7 & 8 (press T)
	if Input.is_key_pressed(KEY_T):
		if not has_meta("testing_economy"):
			set_meta("testing_economy", true)
			
			var test_script = load("res://scripts/test_economy.gd")
			if test_script:
				test_script.run_tests(self)
				
			var test_lw = load("res://scripts/test_living_world.gd")
			if test_lw:
				test_lw.run_tests(self)
				
			var test_moments = load("res://scripts/test_moments.gd")
			if test_moments:
				test_moments.run_tests(self)
				
			var test_polish = load("res://scripts/test_polish.gd")
			if test_polish:
				test_polish.run_tests(self)




	# Build mode toggle (press B)
	if Input.is_action_just_pressed("build_mode"):
		var build_sys = get_node_or_null("/root/BuildSystem")
		if build_sys:
			if build_sys.is_building:
				build_sys.exit_build_mode()
			else:
				# Give player resources for testing if they have none
				var total_res = 0
				for v in inventory.values():
					total_res += v
				if total_res == 0:
					for r in inventory.keys():
						inventory[r] = 50
				build_sys.start_build_mode("Wood Wall", self)

	# ─── Phase 4: Attack input ────────────────────────────────────────────────
	_handle_combat_input()

# ─── Movement helpers ─────────────────────────────────────────────────────────
func set_face_direction(dir: Vector2) -> void:
	_face_direction = dir
	queue_redraw()

func get_terrain_speed_mod() -> float:
	var world = get_tree().current_scene.find_child("World", true, false)
	if world and world.has_method("world_to_grid"):
		var grid_pos = world.world_to_grid(global_position)
		return world.get_movement_modifier(grid_pos)
	return 1.0

# ─── Inventory ────────────────────────────────────────────────────────────────
func add_resource(type: Constants.ResourceType, amount: int) -> void:
	var total = 0
	for v in inventory.values():
		total += v
	if total + amount > max_carry:
		amount = max_carry - total
	if amount > 0:
		inventory[type] = inventory.get(type, 0) + amount

func consume_item(type: Constants.ResourceType, amount: int) -> bool:
	if inventory.get(type, 0) < amount:
		return false
	inventory[type] -= amount
	return true

# ─── Harvesting & Interactions ────────────────────────────────────────────────
func _try_harvest_nearest_node() -> void:
	if _current_hp_state in [stats.HPState.DOWNED, stats.HPState.DEAD]:
		return
	var overlapping = interact_area.get_overlapping_areas()
	var closest = null
	var closest_type = "" # "node" or "structure"
	var min_dist = 99999.0
	for area in overlapping:
		if area.has_method("try_harvest") and area.state == area.NodeState.AVAILABLE:
			var d = global_position.distance_to(area.global_position)
			if d < min_dist:
				min_dist = d
				closest = area
				closest_type = "node"
		elif area.name == "InteractArea" and area.get_parent() and area.get_parent().has_method("try_interact"):
			var parent = area.get_parent()
			var d = global_position.distance_to(parent.global_position)
			if d < min_dist:
				min_dist = d
				closest = parent
				closest_type = "structure"
				
	if closest:
		if closest_type == "node":
			state_machine.transition_to("harvest", {"node": closest})
		elif closest_type == "structure":
			closest.try_interact(self)

func start_pickup_structure(structure, duration: float) -> void:
	state_machine.transition_to("idle")
	var timer = get_tree().create_timer(duration)
	is_harvesting = true
	queue_redraw()
	await timer.timeout
	is_harvesting = false
	queue_redraw()
	
	if is_instance_valid(structure) and global_position.distance_to(structure.global_position) <= 100.0:
		carrying_hut_data = structure.data
		if "storage" in structure:
			for r in structure.storage.keys():
				structure.storage[r] = int(structure.storage[r] * 0.7)
		print("Picked up structure: ", structure.data.structure_name)
		structure.destroy()

# ─── Phase 4: Weapon & Hurtbox ────────────────────────────────────────────────
func _setup_hurtbox() -> void:
	var hb_script = load("res://scenes/combat/hurtbox.gd")
	var hurtbox := Area2D.new()
	hurtbox.set_script(hb_script)
	hurtbox.name = "Hurtbox"
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 20.0
	col.shape = shape
	hurtbox.add_child(col)
	add_child(hurtbox)
	# Set owner_entity after the node is ready (deferred)
	hurtbox.owner_entity = self
	hurtbox.damage_received.connect(_on_damage_received)

func equip_weapon(weapon: Node) -> void:
	if equipped_weapon and is_instance_valid(equipped_weapon):
		equipped_weapon.queue_free()
	equipped_weapon = weapon
	add_child(weapon)
	if weapon.has_method("set_wielder"):
		weapon.set_wielder(self)

func _handle_combat_input() -> void:
	var current_state = state_machine.current_state
	var is_free = (current_state == state_machine.states.get("idle") or
				   current_state == state_machine.states.get("walk"))
	if not is_free:
		return
	
	var hpst = stats.state
	if hpst in [stats.HPState.DOWNED, stats.HPState.DEAD]:
		return
	
	# Melee attack: Left click
	if Input.is_action_just_pressed("attack"):
		if equipped_weapon and equipped_weapon.has_method("try_attack"):
			state_machine.transition_to("attack", {"weapon": equipped_weapon})
	
	# Bow draw / release: Right click hold
	if equipped_weapon and equipped_weapon.has_method("start_draw"):
		if Input.is_action_just_pressed("block"):
			equipped_weapon.start_draw()
			_is_bow_drawn = true
		if Input.is_action_just_released("block") and _is_bow_drawn:
			equipped_weapon.release()
			_is_bow_drawn = false
	
	# Capture initiation: Hold R near downed player
	if Input.is_action_pressed("capture"):
		_try_advance_capture()
	else:
		if _capture_hold_timer > 0.0:
			var cap_sys = get_node_or_null("/root/CaptureSystem")
			if cap_sys:
				cap_sys.cancel_handcuff(self)
		_capture_hold_timer = 0.0

func _try_advance_capture() -> void:
	var cap_sys = get_node_or_null("/root/CaptureSystem")
	if not cap_sys:
		return
	# Find nearest downed player in interact range
	for area in interact_area.get_overlapping_areas():
		if area.name == "Hurtbox":
			var target: Node = area.owner_entity
			if target and target != self:
				cap_sys.try_handcuff(self, target)
				cap_sys.advance_handcuff(self, get_process_delta_time())
				_capture_hold_timer += get_process_delta_time()
				return

func _on_damage_received(amount: float, _knockback: Vector2, _attacker: Node) -> void:
	# Flash red tint
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color(1.5, 0.3, 0.3), 0.05)
	tween.tween_property(self, "modulate", Color.WHITE, 0.15)
	# Damage is already applied by CombatManager via take_damage()

func harvest_hit_tick() -> void:
	# Snap tool backwards, then tween forwards to simulate a chop/swing
	_swing_angle = -55.0
	var tween = create_tween()
	tween.tween_property(self, "_swing_angle", 45.0, 0.12)
	tween.tween_property(self, "_swing_angle", 0.0, 0.08)
	queue_redraw()

# ─── Damage / Healing ─────────────────────────────────────────────────────────
func take_damage(amount: float) -> void:
	# Check if fatal and if player has a Wolf companion that can sacrifice itself
	if stats.hp - amount <= 0.0 and stats.state != stats.HPState.DOWNED and stats.state != stats.HPState.DEAD:
		var companion = get_meta("companion_beast") if has_meta("companion_beast") else null
		if is_instance_valid(companion) and companion.beast_type == "Wolf":
			# Prevent death! Set player HP to 1.0, kill Wolf companion
			print("FATAL BLOW PREVENTED! Wolf sacrificed itself!")
			remove_meta("companion_beast")
			companion.die()
			
			stats.hp = 1.0
			stats.hp_changed.emit(stats.hp)
			
			EventBus.beast_sacrifice.emit(companion, self)
			
			# Spawn floating text
			var label := Label.new()
			label.text = "SACRIFICE!"
			label.add_theme_font_size_override("font_size", 16)
			label.add_theme_color_override("font_color", Color(1.0, 0.2, 0.2))
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.global_position = global_position + Vector2(0, -50)
			get_tree().current_scene.add_child(label)
			
			var tween := create_tween()
			tween.tween_property(label, "position:y", label.position.y - 60.0, 1.0)
			tween.tween_property(label, "modulate:a", 0.0, 0.5).set_delay(0.5)
			tween.tween_callback(label.queue_free).set_delay(1.0)
			return
			
	stats.take_damage(amount)


func heal(amount: float) -> void:
	stats.heal(amount)

# ─── Signal Callbacks ─────────────────────────────────────────────────────────
func gain_xp(amount: float) -> void:
	stats.gain_xp(amount)

func _on_hp_changed(_new_hp: float) -> void:
	queue_redraw()

func _on_xp_changed(new_xp: float, max_xp: float, level: int) -> void:
	if level > _last_level:
		_last_level = level
		# Award level-up rewards: +25 Gold, +10 Wood, +10 Stone
		coins += 25
		add_resource(Constants.ResourceType.WOOD, 10)
		add_resource(Constants.ResourceType.STONE, 10)
		EventBus.level_up.emit(self, level)
	EventBus.xp_awarded.emit(self, new_xp, "generic")

func _on_stat_state_changed(new_state: int) -> void:
	_current_hp_state = new_state
	var HPState = stats.HPState
	match new_state:
		HPState.DOWNED:
			state_machine.transition_to("downed")
			EventBus.player_downed.emit(self)
		HPState.DEAD:
			state_machine.transition_to("dead")
			EventBus.player_killed.emit(self, null)
	queue_redraw()

# ─── Vector Art Drawing (Phase 2 placeholder sprites) ────────────────────────
func _draw() -> void:
	var HPState = stats.HPState
	var base_color: Color = ROLE_COLORS.get(role, Color.WHITE)

	# Wounds tint the body
	if _current_hp_state == HPState.WOUNDED:
		base_color = base_color.lerp(Color.RED, 0.35)
	elif _current_hp_state == HPState.CRITICAL:
		base_color = base_color.lerp(Color.RED, 0.70)
	elif _current_hp_state == HPState.DOWNED:
		# Horizontal downed pose with crawl bobbing
		var crawl_bob = sin(_walk_cycle_timer) * 2.0
		draw_rect(Rect2(-20, -8 + crawl_bob, 40, 16), base_color.darkened(0.3))
		draw_rect(Rect2(-20, -8 + crawl_bob, 40, 16), Color.BLACK, false, 2.0)
		return
	elif _current_hp_state == HPState.DEAD:
		draw_circle(Vector2.ZERO, 14, Color(0.3, 0.3, 0.3))
		return

	# Bobbing walk cycle animation
	var bob_offset = 0.0
	if state_machine.current_state == state_machine.states.get("walk"):
		bob_offset = sin(_walk_cycle_timer) * 3.0

	# Body
	match role:
		Constants.Role.KING:
			# Tall, broad silhouette with crown indicator
			draw_rect(Rect2(-14, -24 + bob_offset, 28, 36), base_color)
			# Crown
			draw_rect(Rect2(-12, -30 + bob_offset, 8, 8), Color.YELLOW)
			draw_rect(Rect2(4, -30 + bob_offset, 8, 8), Color.YELLOW)
		Constants.Role.QUEEN:
			# Robes — wider skirt at bottom
			var pts = PackedVector2Array([
				Vector2(-10, -22 + bob_offset), Vector2(10, -22 + bob_offset),
				Vector2(16, 12 + bob_offset), Vector2(-16, 12 + bob_offset)
			])
			draw_polygon(pts, [base_color, base_color, base_color, base_color])
			# Crown gem
			draw_circle(Vector2(0, -26 + bob_offset), 5, Color.MAGENTA)
		Constants.Role.SOLDIER_A:
			# Stocky tank
			draw_rect(Rect2(-15, -20 + bob_offset, 30, 32), base_color)
			# Shield on left arm
			draw_rect(Rect2(-22, -16 + bob_offset, 8, 22), Color(0.6, 0.6, 0.65))
		Constants.Role.SOLDIER_B:
			# Lean scout
			draw_rect(Rect2(-10, -22 + bob_offset, 20, 34), base_color)
			# Bow on right shoulder
			draw_arc(Vector2(14, -8 + bob_offset), 10, -PI/2, PI/2, 8, Color(0.55, 0.38, 0.12), 3)

	# Head
	draw_circle(Vector2(0, -30 + bob_offset), 10, base_color.lightened(0.2))

	# Role icon (small diamond above head)
	draw_rect(Rect2(-4, -48 + bob_offset, 8, 8), base_color, false, 2.0)
	draw_rect(Rect2(-3, -47 + bob_offset, 6, 6), base_color)

	# Direction indicator
	draw_line(Vector2.ZERO, _face_direction * 18, Color.WHITE, 2.5)

	# Draw harvesting tool if harvesting
	if is_harvesting:
		var tool_color := Color(0.7, 0.7, 0.7)
		var angle_offset = deg_to_rad(_swing_angle)
		var tool_vector = _face_direction.rotated(angle_offset) * 22.0
		var pivot_pos = Vector2(0, -10 + bob_offset)
		# Draw tool handle
		draw_line(pivot_pos, pivot_pos + tool_vector, Color(0.5, 0.3, 0.1), 3.0)
		# Draw tool head
		var head_pos = pivot_pos + tool_vector
		draw_circle(head_pos, 4.0, tool_color)
		# Draw pickaxe wings or axe blade
		var wing_dir = tool_vector.orthogonal().normalized() * 5.0
		draw_line(head_pos - wing_dir, head_pos + wing_dir, tool_color, 2.0)

	# HP Bar above character
	var hp_pct = stats.hp / stats.max_hp
	var bar_w = 32.0
	draw_rect(Rect2(-bar_w / 2, -62 + bob_offset, bar_w, 5), Color(0.15, 0.15, 0.15))
	var bar_color = Color.GREEN if hp_pct > 0.5 else (Color.YELLOW if hp_pct > 0.25 else Color.RED)
	draw_rect(Rect2(-bar_w / 2, -62 + bob_offset, bar_w * hp_pct, 5), bar_color)

	# Traitor red aura indicator (appears 30s after activation)
	if is_rogue:
		draw_arc(Vector2.ZERO, 22, 0, TAU, 32, Color(1, 0, 0, 0.6), 3.0)
		
	# Forest Curse red aura
	var game_manager = get_node_or_null("/root/GameManager")
	var my_squad_id = get_meta("squad_id") if has_meta("squad_id") else -1
	if game_manager and my_squad_id >= 0 and my_squad_id < game_manager.squads.size():
		var my_squad = game_manager.squads[my_squad_id]
		if my_squad and my_squad.has_meta("is_cursed") and my_squad.get_meta("is_cursed") == true:
			var pulse_alpha = 0.35 + 0.15 * sin(Time.get_ticks_msec() * 0.006)
			draw_arc(Vector2.ZERO, 26, 0, TAU, 32, Color(0.9, 0.1, 0.1, pulse_alpha), 4.0)
