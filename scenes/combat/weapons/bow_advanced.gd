extends BowBase
## AdvancedBow — Composite recurve bow. Higher damage, faster fire, multi-shot unlock (GDD §9)

func _ready() -> void:
	weapon_name  = "Advanced Bow"
	arrow_damage = 28.0
	draw_time    = 0.40
	arrow_speed  = 550.0
	super._ready()

func _draw() -> void:
	var bow_color := Color(0.3, 0.55, 0.18)   # Green recurve theme
	var accent    := Color(0.9, 0.75, 0.1)
	# Outer recurve arc
	draw_arc(Vector2.ZERO, 18.0, -PI * 0.65, PI * 0.65, 20, bow_color, 4.0)
	# Inner accent arc
	draw_arc(Vector2.ZERO, 12.0, -PI * 0.4,  PI * 0.4,  12, accent, 2.0)
	var tension_x := draw_progress * 12.0
	# Bowstring
	draw_line(Vector2(0, -18), Vector2(-tension_x, 0), bow_color, 2.0)
	draw_line(Vector2(0,  18), Vector2(-tension_x, 0), bow_color, 2.0)
	if is_drawing and draw_progress > 0.05:
		# Arrow nocked
		draw_line(Vector2(-tension_x, 0), Vector2(-tension_x + 26.0, 0),
			Color(0.55, 0.38, 0.12), 2.5)
		draw_circle(Vector2(-tension_x + 26.0, 0), 3.5, Color(0.8, 0.8, 0.85))
		# Charge glow on tip
		if draw_progress > 0.7:
			draw_circle(Vector2(-tension_x + 26.0, 0), 5.5 * draw_progress,
				Color(0.2, 0.8, 1.0, draw_progress * 0.55))
