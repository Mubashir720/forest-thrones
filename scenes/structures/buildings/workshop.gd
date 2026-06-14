extends StructureBase

func _draw() -> void:
	if state == StructureState.CONSTRUCTING:
		super._draw()
		return
		
	var bench_color = Color(0.5, 0.3, 0.15)
	var metal_color = Color(0.25, 0.25, 0.25)
	
	# Draw table legs
	draw_rect(Rect2(-16, 2, 6, 14), bench_color)
	draw_rect(Rect2(-16, 2, 6, 14), Color.BLACK, false, 1.0)
	draw_rect(Rect2(10, 2, 6, 14), bench_color)
	draw_rect(Rect2(10, 2, 6, 14), Color.BLACK, false, 1.0)
	
	# Draw table top
	draw_rect(Rect2(-20, -6, 40, 8), bench_color)
	draw_rect(Rect2(-20, -6, 40, 8), Color.BLACK, false, 1.5)
	
	# Draw anvil on table (T-shaped polygon)
	var anvil_pts = PackedVector2Array([
		Vector2(-10, -6),
		Vector2(6, -6),
		Vector2(2, -12),
		Vector2(8, -12),
		Vector2(8, -16),
		Vector2(-8, -16),
		Vector2(-8, -12),
		Vector2(-2, -12)
	])
	draw_polygon(anvil_pts, [metal_color, metal_color, metal_color, metal_color, metal_color, metal_color, metal_color, metal_color])
	
	# Anvil outline
	for i in range(anvil_pts.size()):
		draw_line(anvil_pts[i], anvil_pts[(i + 1) % anvil_pts.size()], Color.BLACK, 1.0)

	if state == StructureState.BURNING:
		super._draw()
