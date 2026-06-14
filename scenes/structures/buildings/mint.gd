extends StructureBase

var _coin_timer := 0.0

func _process(delta: float) -> void:
	super._process(delta)
	if state == StructureState.ACTIVE:
		# Spin logic for drawing
		_coin_timer += delta * 4.0
		queue_redraw()

func _draw() -> void:
	if state == StructureState.CONSTRUCTING:
		super._draw()
		return
		
	var brick_color = Color(0.5, 0.2, 0.2) # Red brick
	var gold_color = Color(0.9, 0.8, 0.1)
	
	# Draw brick base
	draw_rect(Rect2(-16, -10, 32, 26), brick_color)
	draw_rect(Rect2(-16, -10, 32, 26), Color.BLACK, false, 2.0)
	
	# Draw fire portal (center black arch)
	var arch_pts = PackedVector2Array([
		Vector2(-6, 16),
		Vector2(-6, 2),
		Vector2(0, -2),
		Vector2(6, 2),
		Vector2(6, 16)
	])
	draw_polygon(arch_pts, [Color.BLACK, Color.BLACK, Color.BLACK, Color.BLACK, Color.BLACK])
	
	# Small orange flame inside arch
	draw_circle(Vector2(0, 10), 3.0, Color.ORANGE)
	
	# Draw chimney stack
	draw_rect(Rect2(-6, -24, 12, 14), Color(0.35, 0.35, 0.35))
	draw_rect(Rect2(-6, -24, 12, 14), Color.BLACK, false, 1.5)
	
	# Draw rotating/spinning Gold Coin floating above chimney
	var scale_x = cos(_coin_timer)
	var coin_w = 12.0 * scale_x
	draw_ellipse(Vector2(0, -32), coin_w, 10.0, gold_color)
	draw_ellipse(Vector2(0, -32), coin_w, 10.0, Color.BLACK, false, 1.5)

	if state == StructureState.BURNING:
		super._draw()

func draw_ellipse(pos: Vector2, rx: float, ry: float, color: Color, fill: bool = true, width: float = 1.0) -> void:
	var pts = PackedVector2Array()
	var steps = 16
	for i in range(steps):
		var angle = (float(i) / steps) * TAU
		pts.append(pos + Vector2(cos(angle) * rx, sin(angle) * ry))
	if fill:
		draw_polygon(pts, [color])
	else:
		for i in range(steps):
			draw_line(pts[i], pts[(i + 1) % steps], color, width)
