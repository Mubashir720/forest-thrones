extends StructureBase

func _draw() -> void:
	if state == StructureState.CONSTRUCTING:
		super._draw()
		return
		
	var stone_color = Color(0.55, 0.55, 0.58)
	# Draw solid stone block
	draw_rect(Rect2(-14, -28, 28, 48), stone_color)
	# Draw brick seams
	draw_line(Vector2(-14, -12), Vector2(14, -12), Color(0.35, 0.35, 0.35), 2.0)
	draw_line(Vector2(-14, 4), Vector2(14, 4), Color(0.35, 0.35, 0.35), 2.0)
	# Vertical brick seams
	draw_line(Vector2(-2, -28), Vector2(-2, -12), Color(0.35, 0.35, 0.35), 2.0)
	draw_line(Vector2(6, -12), Vector2(6, 4), Color(0.35, 0.35, 0.35), 2.0)
	draw_line(Vector2(-6, 4), Vector2(-6, 20), Color(0.35, 0.35, 0.35), 2.0)
	# Outline
	draw_rect(Rect2(-14, -28, 28, 48), Color.BLACK, false, 2.0)
