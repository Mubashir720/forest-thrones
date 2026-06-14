extends StaticBody2D
class_name NPCVendor

@onready var interact_area: Area2D = $InteractArea
@onready var safe_zone: Area2D = $SafeZone

var label_node: Label = null

func _ready() -> void:
	add_to_group("vendors")
	
	# Programmatic CollisionShape2D for vendor body (StaticBody2D blocking movement)
	var body_col := CollisionShape2D.new()
	var body_shape := CircleShape2D.new()
	body_shape.radius = 32.0
	body_col.shape = body_shape
	add_child(body_col)

	# Programmatic Area2D for Interaction (Layer 4 matches player interact mask)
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
	
	# Programmatic Area2D for 3-tile Safe Zone (Radius = 150px)
	var safe_zone_node := Area2D.new()
	safe_zone_node.name = "SafeZone"
	safe_zone_node.collision_layer = 0
	safe_zone_node.collision_mask = 1 # Player layer
	var safe_col := CollisionShape2D.new()
	var safe_shape := CircleShape2D.new()
	safe_shape.radius = 160.0
	safe_col.shape = safe_shape
	safe_zone_node.add_child(safe_col)
	add_child(safe_zone_node)
	
	safe_zone_node.body_entered.connect(_on_safe_zone_entered)
	safe_zone_node.body_exited.connect(_on_safe_zone_exited)

	# Add floating merchant text
	label_node = Label.new()
	label_node.text = "MERCHANT"
	label_node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_node.position = Vector2(-40, -58)
	label_node.size = Vector2(80, 20)
	label_node.add_theme_font_size_override("font_size", 11)
	label_node.add_theme_color_override("font_color", Color(0.9, 0.7, 0.1))
	add_child(label_node)

func try_interact(player: CharacterBody2D) -> bool:
	# Open Shop UI
	var shop_ui_scene = load("res://scenes/economy/vendor_shop_ui.tscn")
	if shop_ui_scene:
		var shop_ui = shop_ui_scene.instantiate()
		get_tree().current_scene.add_child(shop_ui)
		shop_ui.open_for_player(player)
		return true
	return false

func _on_safe_zone_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.set_meta("in_safe_zone", true)
		print(body.name, " entered Merchant safe zone.")

func _on_safe_zone_exited(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.set_meta("in_safe_zone", false)
		print(body.name, " exited Merchant safe zone.")

func _draw() -> void:
	# Draw a beautiful market tent stall
	var wood_color = Color(0.42, 0.26, 0.15)
	var red_strip = Color(0.85, 0.15, 0.15)
	var white_strip = Color(0.95, 0.95, 0.95)
	
	# Counter Table
	draw_rect(Rect2(-24, -12, 48, 24), wood_color)
	draw_rect(Rect2(-24, -12, 48, 24), Color.BLACK, false, 2.0)
	
	# Tent posts
	draw_line(Vector2(-20, -10), Vector2(-20, -40), Color.BLACK, 3.0)
	draw_line(Vector2(20, -10), Vector2(20, -40), Color.BLACK, 3.0)
	
	# Striped canopy roof
	var canopy_y := -40.0
	for i in range(-2, 3):
		var x_start = i * 10 - 5
		var x_end = i * 10 + 5
		var color = red_strip if abs(i) % 2 == 0 else white_strip
		var pts = PackedVector2Array([
			Vector2(x_start, canopy_y),
			Vector2(x_end, canopy_y),
			Vector2(x_end, canopy_y + 8),
			Vector2(x_start, canopy_y + 8)
		])
		draw_polygon(pts, [color, color, color, color])
		draw_line(Vector2(x_start, canopy_y), Vector2(x_end, canopy_y), Color.BLACK, 1.5)
		draw_line(Vector2(x_start, canopy_y + 8), Vector2(x_end, canopy_y + 8), Color.BLACK, 1.5)
		draw_line(Vector2(x_start, canopy_y), Vector2(x_start, canopy_y + 8), Color.BLACK, 1.0)
		draw_line(Vector2(x_end, canopy_y), Vector2(x_end, canopy_y + 8), Color.BLACK, 1.0)
		
	# Draw top triangle for roof tent
	var roof_pts = PackedVector2Array([
		Vector2(-24, canopy_y),
		Vector2(0, canopy_y - 14),
		Vector2(24, canopy_y)
	])
	draw_polygon(roof_pts, [red_strip, red_strip, red_strip])
	draw_line(Vector2(-24, canopy_y), Vector2(0, canopy_y - 14), Color.BLACK, 2.0)
	draw_line(Vector2(24, canopy_y), Vector2(0, canopy_y - 14), Color.BLACK, 2.0)
