extends Node
## CombatManager — Autoload. Mediates all combat interactions.
## Processes Hitbox -> Hurtbox collision, applies damage, spawns VFX,
## hit-freeze frames, damage number popups, and dust particles.

# ─── Hit Freeze ───────────────────────────────────────────────────────────────
const HIT_FREEZE_DURATION  := 0.07   # seconds
const HIT_FREEZE_TIMESCALE := 0.05   # near-pause

# ─── Damage Number Pool ───────────────────────────────────────────────────────
var _damage_label_scene: PackedScene  = null
var _label_pool: Array[Label]         = []
const POOL_SIZE := 10

func _ready() -> void:
	# Pre-build damage number pool
	for _i in range(POOL_SIZE):
		var lbl := _make_damage_label()
		lbl.visible = false
		add_child(lbl)
		_label_pool.append(lbl)

# ─── Public API ───────────────────────────────────────────────────────────────
## Called when a Hitbox confirms a hit on a Hurtbox.
func process_hit(attacker: Node, hurtbox: Hurtbox, damage: float, knockback: Vector2) -> void:
	if not is_instance_valid(hurtbox.owner_entity):
		return

	var target: Node = hurtbox.owner_entity
	
	# Safe zone validation
	if attacker.has_meta("in_safe_zone") and attacker.get_meta("in_safe_zone") == true:
		print("Combat blocked: Attacker is in a safe zone!")
		return
	if target.has_meta("in_safe_zone") and target.get_meta("in_safe_zone") == true:
		print("Combat blocked: Target is in a safe zone!")
		return

	# Apply Forest Curse 20% extra damage taken
	var target_squad_id = target.get_meta("squad_id") if target.has_meta("squad_id") else -1
	var game_manager = get_node_or_null("/root/GameManager")
	if game_manager and target_squad_id >= 0 and target_squad_id < game_manager.squads.size():
		var target_squad = game_manager.squads[target_squad_id]
		if target_squad and target_squad.has_meta("is_cursed") and target_squad.get_meta("is_cursed") == true:
			damage *= 1.2
			print("Damage boosted 20% by Forest Curse on ", target.name)

	# 1. Apply damage
	if target.has_method("take_damage"):
		target.take_damage(damage)


	# 2. Apply knockback
	if target is CharacterBody2D:
		target.velocity += knockback
		target.move_and_slide()

	# 3. Emit global event
	EventBus.player_damaged.emit(attacker, target, damage)

	# 4. Spawn VFX
	_spawn_dust(hurtbox.global_position)
	_spawn_damage_number(hurtbox.global_position, damage, target)

	# 5. Screen shake / hit freeze
	_trigger_hit_freeze()
	_trigger_camera_shake(0.18, 4.0)

# ─── Hit Freeze ───────────────────────────────────────────────────────────────
func _trigger_hit_freeze() -> void:
	Engine.time_scale = HIT_FREEZE_TIMESCALE
	await get_tree().create_timer(HIT_FREEZE_DURATION * HIT_FREEZE_TIMESCALE).timeout
	Engine.time_scale = 1.0

# ─── Camera Shake ─────────────────────────────────────────────────────────────
func _trigger_camera_shake(duration: float, magnitude: float) -> void:
	var cam: Camera2D = get_viewport().get_camera_2d()
	if not cam or not cam.has_method("shake"):
		return
	cam.shake(duration, magnitude)

# ─── Dust VFX ─────────────────────────────────────────────────────────────────
func _spawn_dust(world_pos: Vector2) -> void:
	var canvas := _get_canvas()
	if not canvas:
		return
	for _i in range(6):
		var particle := _DustParticle.new()
		particle.global_position = world_pos
		canvas.add_child(particle)

# ─── Damage Number Popup ──────────────────────────────────────────────────────
func _spawn_damage_number(world_pos: Vector2, damage: float, target: Node) -> void:
	var canvas := _get_canvas()
	if not canvas:
		return
	# Find a free label from pool
	var lbl: Label = null
	for l in _label_pool:
		if not l.visible:
			lbl = l
			break
	if not lbl:
		lbl = _make_damage_label()
		add_child(lbl)
		_label_pool.append(lbl)

	lbl.text  = str(int(damage))
	lbl.visible = true
	lbl.global_position = world_pos + Vector2(randf_range(-12.0, 12.0), -20.0)
	# Colour: red for enemy, yellow for friendly fire
	lbl.add_theme_color_override("font_color", Color(1.0, 0.22, 0.1) if damage > 0 else Color(0.1, 0.9, 0.3))

	# Animate float-up & fade
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(lbl, "position:y", lbl.position.y - 38.0, 0.7)
	tween.tween_property(lbl, "modulate:a", 0.0, 0.6).set_delay(0.15)
	tween.tween_callback(func(): lbl.visible = false; lbl.modulate.a = 1.0).set_delay(0.7)

func _make_damage_label() -> Label:
	var lbl := Label.new()
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.z_index = 100
	return lbl

func _get_canvas() -> CanvasLayer:
	return get_tree().current_scene.find_child("VFXLayer", true, false)

# ─── Inner Dust Particle ──────────────────────────────────────────────────────
class _DustParticle extends Node2D:
	var _vel: Vector2
	var _life: float = 0.35
	var _age: float  = 0.0
	var _radius: float

	func _init() -> void:
		var angle := randf() * TAU
		var speed  := randf_range(30.0, 90.0)
		_vel   = Vector2(cos(angle), sin(angle)) * speed
		_radius = randf_range(3.0, 7.0)
		z_index = 90

	func _process(delta: float) -> void:
		_age += delta
		if _age >= _life:
			queue_free()
			return
		position += _vel * delta
		_vel = _vel.lerp(Vector2.ZERO, delta * 4.0)
		queue_redraw()

	func _draw() -> void:
		var t := _age / _life
		var alpha := 1.0 - t
		draw_circle(Vector2.ZERO, _radius * (1.0 - t * 0.5), Color(0.9, 0.8, 0.5, alpha))
