extends StructureBase

var is_armed := true

func _ready() -> void:
	super._ready()
	# Bear traps do not block navigation footprint (players walk over them to trigger them)
	register_footprint(true)
	
	# Connect collision detection to trigger
	# Area2D configuration will be done by the build system

func _draw() -> void:
	if state == StructureState.CONSTRUCTING:
		super._draw()
		return
		
	var trap_color = Color(0.4, 0.4, 0.45)
	
	if is_armed:
		# Draw outer metal ring
		draw_arc(Vector2.ZERO, 14, 0, TAU, 16, trap_color, 2.0)
		# Draw jaw teeth (little spikes pointing in)
		for i in range(8):
			var angle = (float(i) / 8.0) * TAU
			var tip = Vector2.from_angle(angle) * 8.0
			var base1 = Vector2.from_angle(angle - 0.25) * 14.0
			var base2 = Vector2.from_angle(angle + 0.25) * 14.0
			draw_polygon(PackedVector2Array([base1, tip, base2]), [trap_color])
	else:
		# Snapped state (drawn closed: vertical jaw bars)
		draw_line(Vector2(-10, -8), Vector2(10, -8), trap_color, 3.0)
		draw_line(Vector2(-10, 8), Vector2(10, 8), trap_color, 3.0)
		draw_line(Vector2(-10, -8), Vector2(-10, 8), trap_color, 3.0)
		draw_line(Vector2(10, -8), Vector2(10, 8), trap_color, 3.0)

	if state == StructureState.BURNING:
		super._draw()
