extends StructureBase

var _fire_timer := 0.0

func _ready() -> void:
	super._ready()
	# Fire pits do not block navigation footprint (players stand near them)
	register_footprint(true)
	
	# Add a PointLight2D to emit warm light
	var light = PointLight2D.new()
	light.name = "FirePitLight"
	light.color = Color(1.0, 0.65, 0.25)
	light.energy = 1.2
	light.texture = load("res://icon.svg") # Fallback light texture
	light.texture_scale = 3.0
	light.enabled = true
	add_child(light)

func _process(delta: float) -> void:
	super._process(delta)
	if state == StructureState.ACTIVE:
		_fire_timer += delta * 6.0
		# Randomly flicker the light energy
		var light = get_node_or_null("FirePitLight")
		if light:
			light.energy = randf_range(1.0, 1.4)
		queue_redraw()

func _draw() -> void:
	if state == StructureState.CONSTRUCTING:
		super._draw()
		return
		
	var stone_color = Color(0.45, 0.45, 0.45)
	var log_color = Color(0.35, 0.2, 0.1)
	
	# Draw stone ring
	for i in range(8):
		var angle = (float(i) / 8.0) * TAU
		var pos = Vector2(cos(angle) * 16.0, sin(angle) * 10.0)
		draw_circle(pos, 4.0, stone_color)
		draw_circle(pos, 4.0, Color.BLACK, false, 1.0)
		
	# Draw crossed logs in center
	draw_line(Vector2(-10, -3), Vector2(10, 3), log_color, 4.0)
	draw_line(Vector2(10, -3), Vector2(-10, 3), log_color, 4.0)
	
	# Draw flickering fire overlay
	var rng = RandomNumberGenerator.new()
	for i in range(3):
		var size = rng.randf_range(8.0, 18.0)
		var offset_x = rng.randf_range(-8.0, 8.0)
		var offset_y = rng.randf_range(-4.0, 4.0)
		var pts = PackedVector2Array([
			Vector2(offset_x, offset_y),
			Vector2(offset_x - 5, offset_y - size),
			Vector2(offset_x + 5, offset_y)
		])
		var flame_color = Color(1.0, rng.randf_range(0.2, 0.7), 0.0, 0.8)
		draw_polygon(pts, [flame_color, flame_color, flame_color])

	if state == StructureState.BURNING:
		super._draw()
