extends Node2D
class_name WeaponBase
## WeaponBase — Parent class for all melee and ranged weapons.
## Handles swing animation, hitbox activation, and attack rate.

signal attack_completed

@export var weapon_name   := "Weapon"
@export var damage        := 20.0
@export var attack_speed  := 0.55   # seconds per swing
@export var knockback     := 100.0  # pixels/s

var is_attacking   := false
var _attack_timer  := 0.0
var _swing_angle   := 0.0          # For procedural draw

# Owner player reference
var wielder: CharacterBody2D = null

# Child hitbox
var hitbox: Hitbox = null

func _ready() -> void:
	hitbox = get_node_or_null("Hitbox")
	if not hitbox:
		hitbox = Hitbox.new()
		add_child(hitbox)
	hitbox.owner_entity = wielder
	hitbox.hit_landed.connect(_on_hit_landed)

func set_wielder(player: CharacterBody2D) -> void:
	wielder = player
	if hitbox:
		hitbox.owner_entity = wielder

func try_attack() -> void:
	if is_attacking or not wielder:
		return
	is_attacking = true
	_swing_angle  = 0.0
	_attack_timer = 0.0
	_do_swing()

func _do_swing() -> void:
	# Tween swing arc: -70° → +70° → 0°
	var tween := create_tween()
	tween.tween_method(_set_swing, -70.0, 70.0, attack_speed * 0.6)
	tween.tween_method(_set_swing,  70.0,  0.0, attack_speed * 0.4)
	tween.tween_callback(_finish_attack)

	# Activate hitbox at mid-swing (35% into duration)
	await get_tree().create_timer(attack_speed * 0.35).timeout
	if is_attacking and hitbox:
		var dir: Vector2 = wielder.get("_face_direction") if wielder else Vector2.DOWN
		hitbox.activate(damage, dir * knockback)

func _set_swing(angle: float) -> void:
	_swing_angle = angle
	queue_redraw()

func _finish_attack() -> void:
	is_attacking = false
	_swing_angle  = 0.0
	queue_redraw()
	attack_completed.emit()

func _on_hit_landed(hurtbox: Hurtbox, dmg: float, kb: Vector2) -> void:
	var combat_mgr = get_node_or_null("/root/CombatManager")
	if combat_mgr:
		combat_mgr.process_hit(wielder, hurtbox, dmg, kb)

# ─── Default procedural draw (overridden by subclasses) ───────────────────────
func _draw() -> void:
	pass
