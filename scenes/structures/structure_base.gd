extends StaticBody2D
class_name StructureBase

enum StructureState { CONSTRUCTING, ACTIVE, BURNING, DESTROYED }

@export var data: StructureData
@export var squad_id: int = -1
@export var grid_position: Vector2i

var state = StructureState.CONSTRUCTING
var hp := 0.0
var max_hp := 100.0
var build_progress := 0.0
var is_flammable := true

# Node references
var hp_bar: ProgressBar
var build_bar: ProgressBar
var collision_shape: CollisionShape2D
var timer_node: Timer

# Fire variables
var fire_damage_timer := 0.0

func _ready() -> void:
	if not data:
		push_error("StructureBase: No data assigned!")
		return

	max_hp = data.max_hp
	is_flammable = data.is_flammable
	
	# Create sub-nodes programmatically to avoid scene file corruption and simplify pipeline
	_setup_nodes()
	
	# Snap to isometric grid position
	var world = get_tree().current_scene.find_child("World", true, false)
	if world and world.has_method("grid_to_world"):
		global_position = world.grid_to_world(grid_position)
		
	# Disable walkability in footprint
	register_footprint(false)
	add_to_group("structures")
	
	# Register with squad structures list
	var game_manager = get_node_or_null("/root/GameManager")
	if game_manager and squad_id >= 0 and squad_id < game_manager.squads.size():
		var squad = game_manager.squads[squad_id]
		if squad and not squad.structures.has(self):
			squad.structures.append(self)
	
	if state == StructureState.CONSTRUCTING:
		hp = 1.0
		build_bar.visible = true
		hp_bar.visible = false
	else:
		hp = max_hp
		build_bar.visible = false
		hp_bar.visible = true

func _setup_nodes() -> void:
	# Add a collision shape if not already defined
	collision_shape = get_node_or_null("CollisionShape2D")
	if not collision_shape:
		collision_shape = CollisionShape2D.new()
		var shape = CircleShape2D.new()
		shape.radius = 24.0
		collision_shape.shape = shape
		add_child(collision_shape)
		
	# HP Bar
	hp_bar = ProgressBar.new()
	hp_bar.show_percentage = false
	hp_bar.custom_minimum_size = Vector2(40, 6)
	hp_bar.position = Vector2(-20, -50)
	var sb_fill = StyleBoxFlat.new()
	sb_fill.bg_color = Color(0.8, 0.2, 0.2)
	sb_fill.set_corner_radius_all(2)
	hp_bar.add_theme_stylebox_override("fill", sb_fill)
	add_child(hp_bar)
	
	# Build Progress Bar
	build_bar = ProgressBar.new()
	build_bar.show_percentage = false
	build_bar.custom_minimum_size = Vector2(40, 6)
	build_bar.position = Vector2(-20, -42)
	var sb_build_fill = StyleBoxFlat.new()
	sb_build_fill.bg_color = Color(0.2, 0.6, 0.8)
	sb_build_fill.set_corner_radius_all(2)
	build_bar.add_theme_stylebox_override("fill", sb_build_fill)
	add_child(build_bar)
	
	# Interact Area (collision layer 4 matches player detection mask)
	var interact_area = Area2D.new()
	interact_area.name = "InteractArea"
	interact_area.collision_layer = 4
	interact_area.collision_mask = 0
	interact_area.monitoring = false
	var interact_col = CollisionShape2D.new()
	var col_shape = CircleShape2D.new()
	col_shape.radius = 48.0
	interact_col.shape = col_shape
	interact_area.add_child(interact_col)
	add_child(interact_area)
	
	# Set update processing
	set_process(true)

func _process(delta: float) -> void:
	# Update UI progress bars
	if is_instance_valid(hp_bar):
		hp_bar.max_value = max_hp
		hp_bar.value = hp
		hp_bar.visible = (hp < max_hp and state != StructureState.CONSTRUCTING)
		
	if is_instance_valid(build_bar):
		build_bar.max_value = 100.0
		build_bar.value = build_progress
		build_bar.visible = (state == StructureState.CONSTRUCTING)

	# Handle burning damage
	if state == StructureState.BURNING:
		fire_damage_timer += delta
		if fire_damage_timer >= 1.0:
			fire_damage_timer = 0.0
			take_damage(5.0, null) # 5 HP/s fire damage (GDD §3.4)

func register_footprint(walkable: bool) -> void:
	var world = get_tree().current_scene.find_child("World", true, false)
	if world and world.has_method("set_walkable"):
		var footprint = data.grid_footprint
		for offset_x in range(footprint.x):
			for offset_y in range(footprint.y):
				var cell = grid_position + Vector2i(offset_x, offset_y)
				world.set_walkable(cell, walkable)

# ─── Construction ─────────────────────────────────────────────────────────────
func advance_build(amount: float) -> void:
	if state != StructureState.CONSTRUCTING:
		return
	build_progress = clamp(build_progress + amount, 0.0, 100.0)
	hp = clamp((build_progress / 100.0) * max_hp, 1.0, max_hp)
	
	if build_progress >= 100.0:
		complete_construction()
	queue_redraw()

func complete_construction() -> void:
	state = StructureState.ACTIVE
	hp = max_hp
	build_bar.visible = false
	hp_bar.visible = true
	queue_redraw()
	
	# Play completion bounce tween
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.1, 1.1), 0.1)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.1)

# ─── Combat & Interactions ───────────────────────────────────────────────────
func take_damage(amount: float, attacker) -> void:
	if state == StructureState.DESTROYED:
		return
	hp = clamp(hp - amount, 0.0, max_hp)
	
	# Play hit shake
	var tween = create_tween()
	tween.tween_property(self, "position:x", position.x + 3.0, 0.05)
	tween.tween_property(self, "position:x", position.x - 3.0, 0.05)
	tween.tween_property(self, "position:x", position.x, 0.05)
	
	if hp <= 0.0:
		destroy()
	else:
		queue_redraw()

func repair(player, resource_cost: Dictionary) -> void:
	if state == StructureState.CONSTRUCTING or state == StructureState.DESTROYED:
		return
		
	# Check if player has resources to repair
	var can_repair = true
	for r_type in resource_cost.keys():
		var amount = resource_cost[r_type]
		if player.inventory.get(r_type, 0) < amount:
			can_repair = false
			break
			
	if can_repair:
		for r_type in resource_cost.keys():
			player.inventory[r_type] -= resource_cost[r_type]
		hp = max_hp
		if state == StructureState.BURNING:
			extinguish()
		queue_redraw()

func try_interact(_player) -> bool:
	return false

func ignite() -> void:
	if not is_flammable or state == StructureState.BURNING or state == StructureState.DESTROYED:
		return
	state = StructureState.BURNING
	fire_damage_timer = 0.0
	queue_redraw()
	var fire_sys = get_node_or_null("/root/FireSystem")
	if fire_sys:
		fire_sys.register_burning(self)

func extinguish() -> void:
	if state != StructureState.BURNING:
		return
	state = StructureState.ACTIVE
	queue_redraw()
	var fire_sys = get_node_or_null("/root/FireSystem")
	if fire_sys:
		fire_sys.unregister_burning(self)

func destroy() -> void:
	if state == StructureState.DESTROYED:
		return
	state = StructureState.DESTROYED
	register_footprint(true) # Restore walkability
	var fire_sys = get_node_or_null("/root/FireSystem")
	if fire_sys:
		fire_sys.unregister_burning(self)
		
	# Remove from squad structures list
	var game_manager = get_node_or_null("/root/GameManager")
	if game_manager and squad_id >= 0 and squad_id < game_manager.squads.size():
		var squad = game_manager.squads[squad_id]
		if squad:
			squad.structures.erase(self)
	
	# Trigger particle explosion/collapse effect or just delete
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	tween.tween_callback(queue_free)
	
	# Scatter resources if applicable (refund 25% of build cost)
	_scatter_refund_resources()

func _scatter_refund_resources() -> void:
	# Spawns physical resource drops around grid_position
	# (Phase 5 implementation will handle actual physical drops; for now print)
	print("Structure ", data.structure_name, " destroyed. Refunding 25% resources.")

# ─── Custom procedural drawing ────────────────────────────────────────────────
func _draw() -> void:
	# Drawing is overridden by subclasses. If constructing, we draw transparency or scaffolding lines
	if state == StructureState.CONSTRUCTING:
		# Scaffolding: draw translucent yellow bounding frame
		draw_rect(Rect2(-24, -24, 48, 48), Color(0.9, 0.7, 0.1, 0.35))
		draw_rect(Rect2(-24, -24, 48, 48), Color(0.9, 0.7, 0.1, 0.8), false, 2.0)
		# Scaffolding cross beams
		draw_line(Vector2(-24, -24), Vector2(24, 24), Color(0.9, 0.7, 0.1, 0.5), 1.5)
		draw_line(Vector2(24, -24), Vector2(-24, 24), Color(0.9, 0.7, 0.1, 0.5), 1.5)
		return
		
	# Draw burning indicator if on fire
	if state == StructureState.BURNING:
		# Draw dynamic flickering fire triangles
		var rng = RandomNumberGenerator.new()
		for i in range(4):
			var size = rng.randf_range(12.0, 24.0)
			var offset_x = rng.randf_range(-16.0, 16.0)
			var offset_y = rng.randf_range(-12.0, 12.0)
			var pts = PackedVector2Array([
				Vector2(offset_x, offset_y),
				Vector2(offset_x - 8, offset_y - size),
				Vector2(offset_x + 8, offset_y)
			])
			var fire_color = Color(1.0, rng.randf_range(0.1, 0.6), 0.0, 0.75)
			draw_polygon(pts, [fire_color, fire_color, fire_color])
