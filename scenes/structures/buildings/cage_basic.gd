extends StructureBase

var prisoner: CharacterBody2D = null

func _draw() -> void:
	if state == StructureState.CONSTRUCTING:
		super._draw()
		return
		
	var frame_color = Color(0.4, 0.25, 0.1) # Wood frame
	var bar_color = Color(0.3, 0.2, 0.1)
	
	# Draw wood floor/base
	draw_rect(Rect2(-18, 6, 36, 8), frame_color)
	draw_rect(Rect2(-18, 6, 36, 8), Color.BLACK, false, 1.5)
	
	# Draw wooden bars (vertical lines)
	for i in range(-12, 13, 6):
		draw_line(Vector2(i, -22), Vector2(i, 6), bar_color, 3.0)
		draw_line(Vector2(i, -22), Vector2(i, 6), Color.BLACK, 1.0)
		
	# Draw wood top frame
	draw_rect(Rect2(-20, -26, 40, 6), frame_color)
	draw_rect(Rect2(-20, -26, 40, 6), Color.BLACK, false, 1.5)

	if state == StructureState.BURNING:
		super._draw()
