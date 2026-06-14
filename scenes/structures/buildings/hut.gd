extends StructureBase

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
		
	# Spawn treasury chest next to the hut
	var treasury_scene = load("res://scenes/structures/structure_base.tscn")
	var treasury = treasury_scene.instantiate()
	treasury.set_script(load("res://scenes/economy/treasury.gd"))
	
	# Set script metadata and place at grid_position + Vector2i(1, 0)
	treasury.grid_position = grid_position + Vector2i(1, 0)
	treasury.squad_id = squad_id
	treasury.state = StructureState.ACTIVE # Instantly active
	
	var world = get_tree().current_scene.find_child("World", true, false)
	var structures_node = world.get_node_or_null("Structures")
	if structures_node:
		structures_node.add_child(treasury)
	else:
		world.add_child(treasury)


func _draw() -> void:
	if state == StructureState.CONSTRUCTING:
		super._draw()
		return
		
	var base_color = Color(0.45, 0.25, 0.1) # Brown walls
	var roof_color = Color(0.85, 0.72, 0.2) # Gold thatch
	
	# Draw base walls
	draw_rect(Rect2(-18, -10, 36, 26), base_color)
	draw_rect(Rect2(-18, -10, 36, 26), base_color.darkened(0.2), false, 2.0)
	
	# Draw door
	draw_rect(Rect2(-6, 2, 12, 14), Color(0.25, 0.15, 0.05))
	
	# Draw triangular roof
	var roof_pts = PackedVector2Array([
		Vector2(-22, -10),
		Vector2(0, -32),
		Vector2(22, -10)
	])
	draw_polygon(roof_pts, [roof_color, roof_color, roof_color])
	
	# Draw roof border
	draw_line(Vector2(-22, -10), Vector2(0, -32), Color.BLACK, 2.0)
	draw_line(Vector2(22, -10), Vector2(0, -32), Color.BLACK, 2.0)
	
	if state == StructureState.BURNING:
		super._draw()
