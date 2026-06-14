extends StructureBase

var storage: Dictionary = {
	Constants.ResourceType.WOOD: 0,
	Constants.ResourceType.STONE: 0,
	Constants.ResourceType.FOOD: 0,
	Constants.ResourceType.WATER: 0,
	Constants.ResourceType.METAL: 0,
	Constants.ResourceType.HERBS: 0,
}

func _ready() -> void:
	super._ready()
	# Register with the squad
	var game_manager = get_node_or_null("/root/GameManager")
	if game_manager and squad_id >= 0 and squad_id < game_manager.squads.size():
		var squad = game_manager.squads[squad_id]
		if squad:
			squad.hut = self
			if state == StructureState.ACTIVE:
				spawn_treasury()

func complete_construction() -> void:
	super.complete_construction()
	spawn_treasury()

func spawn_treasury() -> void:
	var game_manager = get_node_or_null("/root/GameManager")
	if not game_manager or squad_id < 0 or squad_id >= game_manager.squads.size():
		return
	var squad = game_manager.squads[squad_id]
	if not squad or is_instance_valid(squad.treasury):
		return
		
	var treasury_scene = load("res://scenes/structures/structure_base.tscn")
	var treasury = treasury_scene.instantiate()
	treasury.set_script(load("res://scenes/economy/treasury.gd"))
	
	treasury.grid_position = grid_position + Vector2i(1, 0)
	treasury.squad_id = squad_id
	treasury.state = StructureState.ACTIVE
	
	var world = get_tree().current_scene.find_child("World", true, false)
	var structures_node = world.get_node_or_null("Structures")
	if structures_node:
		structures_node.add_child(treasury)
	else:
		world.add_child(treasury)


func deposit_resources(player) -> void:
	# Transfers all resources from player to Hut storage
	for r_type in player.inventory.keys():
		var amt = player.inventory[r_type]
		storage[r_type] += amt
		player.inventory[r_type] = 0
	print("Deposited resources into Upgraded Hut storage: ", storage)

func _draw() -> void:
	if state == StructureState.CONSTRUCTING:
		super._draw()
		return
		
	var foundation_color = Color(0.5, 0.5, 0.5) # Stone foundation
	var base_color = Color(0.55, 0.35, 0.2) # Upgraded wood
	var roof_color = Color(0.65, 0.15, 0.65) # Purple roof flag/felt
	
	# Draw stone foundation
	draw_rect(Rect2(-20, 6, 40, 12), foundation_color)
	draw_rect(Rect2(-20, 6, 40, 12), foundation_color.darkened(0.25), false, 2.0)
	
	# Draw base walls
	draw_rect(Rect2(-18, -12, 36, 18), base_color)
	draw_rect(Rect2(-18, -12, 36, 18), base_color.darkened(0.2), false, 2.0)
	
	# Draw upgraded double door
	draw_rect(Rect2(-8, -4, 16, 10), Color(0.2, 0.1, 0.0))
	
	# Draw triangular roof
	var roof_pts = PackedVector2Array([
		Vector2(-24, -12),
		Vector2(0, -38),
		Vector2(24, -12)
	])
	draw_polygon(roof_pts, [roof_color, roof_color, roof_color])
	
	# Draw roof border
	draw_line(Vector2(-24, -12), Vector2(0, -38), Color.BLACK, 2.0)
	draw_line(Vector2(24, -12), Vector2(0, -38), Color.BLACK, 2.0)
	
	# Draw purple flag on top
	draw_line(Vector2(0, -38), Vector2(0, -48), Color.GOLD, 2.0)
	var flag_pts = PackedVector2Array([
		Vector2(0, -48),
		Vector2(12, -44),
		Vector2(0, -40)
	])
	draw_polygon(flag_pts, [Color.PURPLE, Color.PURPLE, Color.PURPLE])

	if state == StructureState.BURNING:
		super._draw()
