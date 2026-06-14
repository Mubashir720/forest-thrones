extends Node

var structures_registry: Dictionary = {}
var active_player: CharacterBody2D = null
var is_building := false
var selected_structure: StructureData = null
var preview_instance: BuildPreview = null

func _ready() -> void:
	_register_all_structures()
	
	# Instantiate build preview
	preview_instance = load("res://scenes/structures/build_preview.gd").new()
	preview_instance.name = "BuildPreview"
	preview_instance.visible = false
	call_deferred("_add_preview_to_scene")

func _add_preview_to_scene() -> void:
	get_tree().current_scene.add_child(preview_instance)

func _register_all_structures() -> void:
	# Define all 10 structures programmatically
	_create_structure("Hut", {Constants.ResourceType.WOOD: 8}, 100.0, 3.0, true, true, "res://scenes/structures/buildings/hut.gd")
	_create_structure("Upgraded Hut", {Constants.ResourceType.WOOD: 6, Constants.ResourceType.STONE: 3}, 150.0, 5.0, true, false, "res://scenes/structures/buildings/hut_upgraded.gd")
	_create_structure("Wood Wall", {Constants.ResourceType.WOOD: 4}, 50.0, 1.5, true, false, "res://scenes/structures/buildings/wood_wall.gd")
	_create_structure("Stone Wall", {Constants.ResourceType.STONE: 6}, 150.0, 2.5, false, false, "res://scenes/structures/buildings/stone_wall.gd")
	_create_structure("Basic Cage", {Constants.ResourceType.WOOD: 10}, 80.0, 3.5, true, false, "res://scenes/structures/buildings/cage_basic.gd")
	_create_structure("Full Cage", {Constants.ResourceType.WOOD: 8, Constants.ResourceType.METAL: 4}, 120.0, 5.0, true, false, "res://scenes/structures/buildings/cage_full.gd")
	_create_structure("Mint", {Constants.ResourceType.WOOD: 12, Constants.ResourceType.STONE: 8, Constants.ResourceType.METAL: 4}, 100.0, 6.0, true, false, "res://scenes/structures/buildings/mint.gd")
	_create_structure("Watchtower", {Constants.ResourceType.WOOD: 10, Constants.ResourceType.STONE: 4}, 80.0, 4.0, true, false, "res://scenes/structures/buildings/watchtower.gd")
	_create_structure("Workshop", {Constants.ResourceType.WOOD: 10, Constants.ResourceType.STONE: 6}, 100.0, 4.0, true, false, "res://scenes/structures/buildings/workshop.gd")
	_create_structure("Bear Trap", {Constants.ResourceType.METAL: 4, Constants.ResourceType.WOOD: 2}, 10.0, 1.0, false, false, "res://scenes/structures/buildings/bear_trap.gd")
	_create_structure("Fire Pit", {Constants.ResourceType.WOOD: 4}, 60.0, 2.0, false, false, "res://scenes/structures/buildings/fire_pit.gd")

func _create_structure(struct_name: String, cost: Dictionary, hp: float, build_time: float, flammable: bool, moveable: bool, script_path: String) -> void:
	var data = StructureData.new()
	data.structure_name = struct_name
	data.cost = cost
	data.max_hp = hp
	data.build_time = build_time
	data.is_flammable = flammable
	data.is_moveable = moveable
	data.scene_path = script_path
	data.grid_footprint = Vector2i(1, 1) # Standard 1x1 footprint
	structures_registry[struct_name] = data

# ─── Public API ───────────────────────────────────────────────────────────────
func start_build_mode(struct_name: String, player: CharacterBody2D) -> void:
	if not structures_registry.has(struct_name):
		print("BuildSystem: Structure ", struct_name, " not found in registry.")
		return
		
	active_player = player
	selected_structure = structures_registry[struct_name]
	is_building = true
	
	if preview_instance:
		preview_instance.active_data = selected_structure
		preview_instance.visible = true
	print("Build mode entered for: ", struct_name)

func exit_build_mode() -> void:
	is_building = false
	selected_structure = null
	if preview_instance:
		preview_instance.active_data = null
		preview_instance.visible = false
	print("Build mode exited.")

func can_build_at(grid_pos: Vector2i, data: StructureData) -> bool:
	if not is_instance_valid(active_player):
		return false
		
	# 1. Check resource cost
	for r_type in data.cost.keys():
		var required_amount = data.cost[r_type]
		if active_player.inventory.get(r_type, 0) < required_amount:
			return false
			
	# 2. Check distance from player
	var world = get_tree().current_scene.find_child("World", true, false)
	if not world:
		return false
	var cell_world_pos = world.grid_to_world(grid_pos)
	if active_player.global_position.distance_to(cell_world_pos) > 200.0: # Range check
		return false
		
	# 3. Check footprint cells are inside grid and walkable
	var size = data.grid_footprint
	for dx in range(size.x):
		for dy in range(size.y):
			var cell = grid_pos + Vector2i(dx, dy)
			# Cell must be inside bounds
			if cell.x < 0 or cell.x >= Constants.GRID_SIZE.x or cell.y < 0 or cell.y >= Constants.GRID_SIZE.y:
				return false
			# Cell must be walkable (no blocking obstacles/water)
			if not world.is_walkable(cell):
				return false
				
	return true

func _unhandled_input(event: InputEvent) -> void:
	if not is_building or not selected_structure or not is_instance_valid(active_player):
		return
		
	if event.is_action_pressed("cancel"):
		exit_build_mode()
		get_viewport().set_input_as_handled()
		return
		
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var world = get_tree().current_scene.find_child("World", true, false)
		if world and world.has_method("world_to_grid"):
			var grid_pos = world.world_to_grid(active_player.get_global_mouse_position())
			if can_build_at(grid_pos, selected_structure):
				_place_structure(grid_pos)
				get_viewport().set_input_as_handled()

func _place_structure(grid_pos: Vector2i) -> void:
	# Deduct costs
	for r_type in selected_structure.cost.keys():
		active_player.inventory[r_type] -= selected_structure.cost[r_type]
		
	# Instantiate structure base
	var structure_scene = load("res://scenes/structures/structure_base.tscn")
	var structure = structure_scene.instantiate()
	
	# Set script dynamically to subclass script
	structure.set_script(load(selected_structure.scene_path))
	
	# Initialise variables
	structure.data = selected_structure
	structure.grid_position = grid_pos
	structure.squad_id = active_player.get_meta("squad_id", 0)
	structure.state = StructureBase.StructureState.CONSTRUCTING
	
	# Add to scene
	var world = get_tree().current_scene.find_child("World", true, false)
	var structures_node = world.get_node_or_null("Structures")
	if structures_node:
		structures_node.add_child(structure)
	else:
		world.add_child(structure)
		
	# Trigger build progress in player state machine
	active_player.state_machine.transition_to("build", {"structure": structure})
	
	exit_build_mode()
