extends Node2D
class_name BuildPreview

var active_data: StructureData = null
var is_valid_position := false
var grid_position := Vector2i.ZERO

func _process(_delta: float) -> void:
	if not active_data:
		visible = false
		return
		
	visible = true
	
	# Snap to grid
	var world = get_tree().current_scene.find_child("World", true, false)
	if world and world.has_method("world_to_grid") and world.has_method("grid_to_world"):
		var mouse_pos = get_global_mouse_position()
		grid_position = world.world_to_grid(mouse_pos)
		global_position = world.grid_to_world(grid_position)
		
		# Query build system to check if placement is valid
		var build_sys = get_node_or_null("/root/BuildSystem")
		if build_sys:
			is_valid_position = build_sys.can_build_at(grid_position, active_data)
			
	queue_redraw()

func _draw() -> void:
	if not active_data:
		return
		
	var ghost_color = Color(0.2, 0.9, 0.2, 0.45) if is_valid_position else Color(0.9, 0.2, 0.2, 0.45)
	
	# Draw footprint grid squares
	var world = get_tree().current_scene.find_child("World", true, false)
	if world:
		var size = active_data.grid_footprint
		for dx in range(size.x):
			for dy in range(size.y):
				var cell = grid_position + Vector2i(dx, dy)
				var cell_world = world.grid_to_world(cell) - global_position
				# Draw diamond tile boundary
				var pts = PackedVector2Array([
					cell_world + Vector2(0, -Constants.TILE_SIZE.y/2),
					cell_world + Vector2(Constants.TILE_SIZE.x/2, 0),
					cell_world + Vector2(0, Constants.TILE_SIZE.y/2),
					cell_world + Vector2(-Constants.TILE_SIZE.x/2, 0)
				])
				draw_polygon(pts, [Color(ghost_color.r, ghost_color.g, ghost_color.b, 0.2)])
				draw_polyline(pts, ghost_color, 1.5, true)
				
	# Render the structure visual programmatically using its script class draw if loaded
	_draw_procedural_ghost(ghost_color)

func _draw_procedural_ghost(color: Color) -> void:
	# Drawing a simple themed silhouette for each building type in preview
	var name_lower = active_data.structure_name.to_lower()
	if "wall" in name_lower:
		draw_rect(Rect2(-12, -24, 24, 44), color)
		draw_rect(Rect2(-12, -24, 24, 44), color.lightened(0.2), false, 1.5)
	elif "hut" in name_lower:
		draw_rect(Rect2(-18, -10, 36, 24), color)
		var roof_pts = PackedVector2Array([Vector2(-22, -10), Vector2(0, -32), Vector2(22, -10)])
		draw_polygon(roof_pts, [color, color, color])
	elif "cage" in name_lower:
		draw_rect(Rect2(-18, -22, 36, 28), color)
		for i in range(-12, 13, 6):
			draw_line(Vector2(i, -22), Vector2(i, 6), color, 2.0)
	elif "mint" in name_lower:
		draw_rect(Rect2(-16, -10, 32, 24), color)
		draw_rect(Rect2(-6, -22, 12, 12), color)
	elif "watchtower" in name_lower:
		draw_line(Vector2(-12, 12), Vector2(-6, -12), color, 3.0)
		draw_line(Vector2(12, 12), Vector2(6, -12), color, 3.0)
		draw_rect(Rect2(-14, -20, 28, 8), color)
	elif "workshop" in name_lower:
		draw_rect(Rect2(-18, -4, 36, 8), color)
		draw_rect(Rect2(-14, 4, 4, 10), color)
		draw_rect(Rect2(10, 4, 4, 10), color)
	elif "trap" in name_lower:
		draw_arc(Vector2.ZERO, 12, 0, TAU, 12, color, 2.0)
	elif "pit" in name_lower:
		for i in range(6):
			var angle = (float(i) / 6.0) * TAU
			draw_circle(Vector2(cos(angle) * 12.0, sin(angle) * 8.0), 3.0, color)
