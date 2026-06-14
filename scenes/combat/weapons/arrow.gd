extends Node2D
class_name Arrow
## Arrow — Physical projectile. Moves in direction, damages first Hurtbox hit.

var direction  := Vector2.DOWN
var speed      := 420.0
var damage     := 18.0
var shooter: Node = null

var _age       := 0.0
const MAX_AGE  := 3.5   # Auto-despawn after 3.5s

var _hit := false

# Collision detection via physics query
var _physics_shape: CircleShape2D

func _ready() -> void:
	set_process(true)
	_physics_shape = CircleShape2D.new()
	_physics_shape.radius = 5.0
	z_index = 10

func _process(delta: float) -> void:
	if _hit:
		return
	_age += delta
	if _age >= MAX_AGE:
		queue_free()
		return
	global_position += direction * speed * delta
	_check_hit()
	queue_redraw()

func _check_hit() -> void:
	var space := get_world_2d().direct_space_state
	var params := PhysicsPointQueryParameters2D.new()
	params.position      = global_position
	params.collision_mask = 3  # Hurtbox layer
	params.exclude       = []
	var results := space.intersect_point(params, 4)
	for r in results:
		var col = r.get("collider")
		if col is Hurtbox and col.owner_entity != shooter:
			_hit = true
			var combat_mgr = Engine.get_singleton("CombatManager") if false else \
				(get_node_or_null("/root/CombatManager"))
			if combat_mgr:
				combat_mgr.process_hit(shooter, col, damage, direction * 60.0)
			_impact_effect()
			queue_free()
			return

func _impact_effect() -> void:
	# Spawn a quick spark burst on impact position
	for _i in range(4):
		var spark := _Spark.new()
		spark.global_position = global_position
		get_tree().current_scene.add_child(spark)

func _draw() -> void:
	# Arrow shaft
	draw_line(Vector2.ZERO, -direction * 18.0, Color(0.55, 0.38, 0.12), 2.0)
	# Arrow tip
	draw_circle(direction * 2.0, 3.0, Color(0.75, 0.75, 0.8))
	# Fletching
	var perp := direction.orthogonal() * 4.0
	draw_line(-direction * 14.0, -direction * 18.0 + perp, Color(0.8, 0.2, 0.2), 1.5)
	draw_line(-direction * 14.0, -direction * 18.0 - perp, Color(0.8, 0.2, 0.2), 1.5)

# ─── Inner spark ──────────────────────────────────────────────────────────────
class _Spark extends Node2D:
	var _vel: Vector2
	var _age := 0.0
	const LIFE := 0.25

	func _init() -> void:
		var angle := randf() * TAU
		_vel = Vector2(cos(angle), sin(angle)) * randf_range(20.0, 60.0)
		z_index = 11

	func _process(delta: float) -> void:
		_age += delta
		if _age >= LIFE:
			queue_free()
			return
		position += _vel * delta
		_vel = _vel.lerp(Vector2.ZERO, delta * 5.0)
		queue_redraw()

	func _draw() -> void:
		var t := _age / LIFE
		draw_circle(Vector2.ZERO, 2.5 * (1.0 - t), Color(1.0, 0.7, 0.1, 1.0 - t))
