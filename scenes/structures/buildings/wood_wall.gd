extends StructureBase

func _draw() -> void:
	if state == StructureState.CONSTRUCTING:
		super._draw()
		return
		
	var wood_color = Color(0.45, 0.28, 0.12)
	# Draw a vertical log block
	draw_rect(Rect2(-12, -26, 24, 46), wood_color)
	# Draw diagonal bindings
	draw_line(Vector2(-12, -16), Vector2(12, 10), Color(0.25, 0.15, 0.05), 3.0)
	draw_line(Vector2(12, -16), Vector2(-12, 10), Color(0.25, 0.15, 0.05), 3.0)
	# Outline
	draw_rect(Rect2(-12, -26, 24, 46), Color.BLACK, false, 2.0)
	
	if state == StructureState.BURNING:
		super._draw()
