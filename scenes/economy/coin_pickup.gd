extends Area2D
class_name CoinPickup

var value: int = 1
var _velocity: Vector2 = Vector2.ZERO
var _despawn_timer := 60.0
var _anim_timer := 0.0
var _is_collected := false
var _collector: CharacterBody2D = null
var _collect_speed := 400.0

# Bouncing effect variables
var _bounce_offset_y := 0.0
var _bounce_time := 0.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1 # Collide with player physics layer (layer 1)
	
	# Programmatic collision shape setup
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 16.0
	col.shape = shape
	add_child(col)
	
	body_entered.connect(_on_body_entered)
	_anim_timer = randf() * TAU # Random start phase for spin

func start_scatter(velocity: Vector2) -> void:
	_velocity = velocity
	_bounce_time = 0.0

func _process(delta: float) -> void:
	if _is_collected:
		_process_collection(delta)
		return
		
	# Physics friction / slowing down on ground
	if _velocity.length() > 5.0:
		global_position += _velocity * delta
		_velocity = _velocity.lerp(Vector2.ZERO, delta * 3.0)
		
	# Bouncing height simulation (sine wave decaying)
	_bounce_time += delta * 6.0
	_bounce_offset_y = -abs(sin(_bounce_time)) * max(0.0, 30.0 - _bounce_time * 5.0)
	
	# Despawn timer
	_despawn_timer -= delta
	if _despawn_timer <= 0.0:
		queue_free()
		
	# Animate spin
	_anim_timer += delta * 5.0
	queue_redraw()

func _process_collection(delta: float) -> void:
	if not is_instance_valid(_collector):
		queue_free()
		return
		
	# Fly towards the player and scale down
	var dir = (_collector.global_position - global_position).normalized()
	global_position += dir * _collect_speed * delta
	_collect_speed += delta * 500.0
	
	scale = scale.lerp(Vector2.ZERO, delta * 8.0)
	if global_position.distance_to(_collector.global_position) < 15.0:
		_collector.coins += value
		# Trigger event
		var p_squad_id = _collector.get_meta("squad_id", -1)
		var game_manager = get_node_or_null("/root/GameManager")
		if game_manager and p_squad_id >= 0 and p_squad_id < game_manager.squads.size():
			var squad = game_manager.squads[p_squad_id]
			if squad:
				EventBus.coins_earned.emit(squad, value, "pickup")
		
		# Short floating log
		_collector.call_deferred("queue_redraw")
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if _is_collected:
		return
		
	# Check if body is player (has coins variable)
	if "coins" in body:
		_is_collected = true
		_collector = body
		_collect_speed = 300.0
		# Disable collision
		set_deferred("monitoring", false)
		set_deferred("monitorable", false)

func _draw() -> void:
	# Gold coin drawing
	var scale_x = cos(_anim_timer)
	# Prevent negative scaling drawing errors
	var rx = max(1.0, 8.0 * abs(scale_x))
	var ry = 8.0
	
	var pos = Vector2(0, _bounce_offset_y)
	
	var gold_color = Color(1.0, 0.84, 0.0) # Gold
	var border_color = Color(0.72, 0.52, 0.04) # Bronze/Dark gold
	
	# Draw shadow on ground (pos.y = 0)
	var shadow_width = max(1.0, 10.0 * (1.0 + _bounce_offset_y / 60.0))
	draw_ellipse(Vector2.ZERO, shadow_width, 4.0, Color(0, 0, 0, 0.25))
	
	# Draw coin face
	draw_ellipse(pos, rx, ry, gold_color)
	draw_ellipse(pos, rx, ry, border_color, false, 1.5)

func draw_ellipse(pos: Vector2, rx: float, ry: float, color: Color, fill: bool = true, width: float = 1.0) -> void:
	var pts = PackedVector2Array()
	var steps = 12
	for i in range(steps):
		var angle = (float(i) / steps) * TAU
		pts.append(pos + Vector2(cos(angle) * rx, sin(angle) * ry))
	if fill:
		draw_polygon(pts, [color])
	else:
		for i in range(steps):
			draw_line(pts[i], pts[(i + 1) % steps], color, width)
