extends Node2D
class_name BlackMarket

var active_duration := 180.0 # 3 minutes in seconds
var _timer := 0.0
var _anim_phase := 0.0
var label_node: Label = null

func _ready() -> void:
	add_to_group("black_market")
	
	# Programmatic Area2D for Interaction (Layer 4)
	var interact_area_node := Area2D.new()
	interact_area_node.name = "InteractArea"
	interact_area_node.collision_layer = 4
	interact_area_node.collision_mask = 0
	interact_area_node.monitoring = false
	var interact_col := CollisionShape2D.new()
	var interact_shape := CircleShape2D.new()
	interact_shape.radius = 64.0
	interact_col.shape = interact_shape
	interact_area_node.add_child(interact_col)
	add_child(interact_area_node)

	# Floating text
	label_node = Label.new()
	label_node.text = "BLACK MARKET\n(3m Remaining)"
	label_node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_node.position = Vector2(-60, -58)
	label_node.size = Vector2(120, 30)
	label_node.add_theme_font_size_override("font_size", 10)
	label_node.add_theme_color_override("font_color", Color(0.8, 0.3, 1.0))
	add_child(label_node)
	
	# Play spawn bounce
	scale = Vector2.ZERO
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.25)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.15)
	
	# Notify ticker
	EventBus.legendary_moment.emit("black_market_spawned", [])

func try_interact(player: CharacterBody2D) -> bool:
	var shop_ui_scene = load("res://scenes/economy/vendor_shop_ui.tscn")
	if shop_ui_scene:
		var shop_ui = shop_ui_scene.instantiate()
		get_tree().current_scene.add_child(shop_ui)
		shop_ui.open_for_player(player, true) # Open in black market mode
		return true
	return false

func _process(delta: float) -> void:
	_timer += delta
	_anim_phase += delta
	
	var remaining = max(0.0, active_duration - _timer)
	if is_instance_valid(label_node):
		label_node.text = "BLACK MARKET\n(%ds)" % int(remaining)
		
	if _timer >= active_duration:
		despawn()
	else:
		queue_redraw()

func despawn() -> void:
	set_process(false)
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2.ZERO, 0.3)
	tween.tween_callback(queue_free)
	print("Black Market despawned.")

func _draw() -> void:
	# Shady dark merchant stall
	var wood_color = Color(0.18, 0.12, 0.2) # Shady purple wood
	var roof_color = Color(0.35, 0.15, 0.45) # Glowing purple drape
	
	# Counter Table
	draw_rect(Rect2(-24, -12, 48, 24), wood_color)
	draw_rect(Rect2(-24, -12, 48, 24), Color.BLACK, false, 2.0)
	
	# Tent posts
	draw_line(Vector2(-20, -10), Vector2(-20, -40), Color.BLACK, 3.0)
	draw_line(Vector2(20, -10), Vector2(20, -40), Color.BLACK, 3.0)
	
	# Purple canopy roof
	var canopy_y := -40.0
	var pts = PackedVector2Array([
		Vector2(-24, canopy_y),
		Vector2(24, canopy_y),
		Vector2(24, canopy_y + 8),
		Vector2(-24, canopy_y + 8)
	])
	draw_polygon(pts, [roof_color, roof_color, roof_color, roof_color])
	draw_line(Vector2(-24, canopy_y), Vector2(24, canopy_y), Color.BLACK, 2.0)
	draw_line(Vector2(-24, canopy_y + 8), Vector2(24, canopy_y + 8), Color.BLACK, 2.0)
	
	# Glow particles drawing
	var rng = RandomNumberGenerator.new()
	rng.seed = 42
	for i in range(5):
		var offset_x = rng.randf_range(-20, 20)
		var offset_y = rng.randf_range(-30, 10)
		var size = rng.randf_range(2.0, 4.0)
		var phase = _anim_phase * rng.randf_range(1.5, 3.0)
		var pulse = sin(phase + i) * size
		if pulse > 0.0:
			draw_circle(Vector2(offset_x, offset_y), pulse, Color(0.8, 0.3, 1.0, 0.6))
