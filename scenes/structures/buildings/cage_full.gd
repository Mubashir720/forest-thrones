extends StructureBase

var prisoners: Array = []

func _draw() -> void:
	if state == StructureState.CONSTRUCTING:
		super._draw()
		return
		
	var frame_color = Color(0.3, 0.35, 0.4) # Dark iron frame
	var bar_color = Color(0.45, 0.5, 0.55) # Light iron bars
	
	# Draw iron floor/base
	draw_rect(Rect2(-20, 4, 40, 8), frame_color)
	draw_rect(Rect2(-20, 4, 40, 8), Color.BLACK, false, 2.0)
	
	# Draw iron bars
	for i in range(-14, 15, 7):
		draw_line(Vector2(i, -24), Vector2(i, 4), bar_color, 2.5)
		draw_line(Vector2(i, -24), Vector2(i, 4), Color.BLACK, 1.0)
		
	# Draw iron top frame
	draw_rect(Rect2(-22, -28, 44, 6), frame_color)
	draw_rect(Rect2(-22, -28, 44, 6), Color.BLACK, false, 2.0)
	
	# Draw lock emblem in center
	draw_circle(Vector2(0, -10), 5.0, Color(0.85, 0.72, 0.2))
	draw_circle(Vector2(0, -10), 2.0, Color.BLACK)

	if state == StructureState.BURNING:
		super._draw()
