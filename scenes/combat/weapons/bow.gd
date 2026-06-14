extends Node2D
class_name BowBase
## BowBase — Ranged weapon with arrow projectile (GDD §9)
## Handles draw-back charge, arrow spawn, and procedural draw.

signal arrow_fired(arrow: Arrow)
signal attack_completed

@export var weapon_name   := "Bow"
@export var arrow_damage  := 18.0
@export var draw_time     := 0.55   # charge duration for full power
@export var arrow_speed   := 420.0  # px/s

var is_drawing    := false
var draw_progress := 0.0
var wielder: CharacterBody2D = null

const ARROW_SCENE_PATH := "res://scenes/combat/weapons/arrow.gd"

func _ready() -> void:
	set_process(true)

func set_wielder(player: CharacterBody2D) -> void:
	wielder = player

func start_draw() -> void:
	if is_drawing:
		return
	is_drawing    = true
	draw_progress = 0.0

func release() -> void:
	if not is_drawing:
		return
	is_drawing = false
	_fire_arrow()
	draw_progress = 0.0
	queue_redraw()
	attack_completed.emit()

func _process(delta: float) -> void:
	if is_drawing:
		draw_progress = min(draw_progress + delta / draw_time, 1.0)
		queue_redraw()

func _fire_arrow() -> void:
	if not wielder:
		return
	var arrow := Arrow.new()
	arrow.global_position = wielder.global_position
	arrow.direction = wielder.get("_face_direction") if wielder else Vector2.DOWN
	arrow.speed     = arrow_speed
	arrow.damage    = arrow_damage * (0.5 + draw_progress * 0.5) # damage scales with draw
	arrow.shooter   = wielder
	get_tree().current_scene.add_child(arrow)
	arrow_fired.emit(arrow)

func _draw() -> void:
	var bow_color := Color(0.55, 0.38, 0.12)
	# Draw bow arc
	draw_arc(Vector2.ZERO, 16.0, -PI * 0.6, PI * 0.6, 16, bow_color, 3.0)
	# Draw string
	var tension_x := draw_progress * 10.0
	draw_line(Vector2(0, -16), Vector2(-tension_x, 0), bow_color, 1.5)
	draw_line(Vector2(0,  16), Vector2(-tension_x, 0), bow_color, 1.5)
	# Draw arrow on string when drawing
	if is_drawing and draw_progress > 0.05:
		var arrow_length := 22.0
		draw_line(Vector2(-tension_x, 0), Vector2(-tension_x + arrow_length, 0),
			Color(0.6, 0.45, 0.15), 2.0)
		draw_circle(Vector2(-tension_x + arrow_length, 0), 3.0, Color(0.75, 0.75, 0.8))
