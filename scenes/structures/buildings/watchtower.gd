extends StructureBase

func _draw() -> void:
	if state == StructureState.CONSTRUCTING:
		super._draw()
		return
		
	var wood_color = Color(0.45, 0.28, 0.12)
	var flag_color = Color(0.2, 0.5, 0.8) # Blue squad flag
	
	# Draw legs (scaffolding lines)
	draw_line(Vector2(-14, 16), Vector2(-6, -18), wood_color, 4.0)
	draw_line(Vector2(-14, 16), Vector2(-6, -18), Color.BLACK, 1.0)
	draw_line(Vector2(14, 16), Vector2(6, -18), wood_color, 4.0)
	draw_line(Vector2(14, 16), Vector2(6, -18), Color.BLACK, 1.0)
	
	# Cross beams
	draw_line(Vector2(-12, 6), Vector2(12, 6), wood_color, 2.5)
	draw_line(Vector2(-10, -6), Vector2(10, -6), wood_color, 2.5)
	
	# Ladder lines
	draw_line(Vector2(0, 16), Vector2(0, -18), Color(0.3, 0.2, 0.1), 1.5)
	for i in range(-12, 16, 6):
		draw_line(Vector2(-3, i), Vector2(3, i), Color(0.3, 0.2, 0.1), 1.5)
		
	# Platform floor
	draw_rect(Rect2(-16, -24, 32, 6), wood_color)
	draw_rect(Rect2(-16, -24, 32, 6), Color.BLACK, false, 1.5)
	
	# Platform rails
	draw_rect(Rect2(-14, -36, 28, 12), wood_color, false, 2.0)
	
	# Flag pole & Flag
	draw_line(Vector2(10, -36), Vector2(10, -56), Color.BLACK, 1.5)
	var flag_pts = PackedVector2Array([
		Vector2(10, -56),
		Vector2(22, -51),
		Vector2(10, -46)
	])
	draw_polygon(flag_pts, [flag_color, flag_color, flag_color])

	if state == StructureState.BURNING:
		super._draw()
