extends Camera2D

@export var target: Node2D = null

@export var smooth_speed := 5.0
@export var min_zoom := 0.75
@export var max_zoom := 2.5
@export var zoom_speed := 0.1

# Shake parameters
var _shake_intensity := 0.0
var _shake_timer := 0.0
var _original_offset := Vector2.ZERO

func _ready() -> void:
    _original_offset = offset

func _process(delta: float) -> void:
    # 1. Smooth Follow Target
    if is_instance_valid(target):
        global_position = global_position.lerp(target.global_position, smooth_speed * delta)
        
    # 2. Camera Shake Effect
    if _shake_timer > 0.0:
        _shake_timer -= delta
        var offset_x = randf_range(-_shake_intensity, _shake_intensity)
        var offset_y = randf_range(-_shake_intensity, _shake_intensity)
        offset = _original_offset + Vector2(offset_x, offset_y)
        if _shake_timer <= 0.0:
            offset = _original_offset

func shake(intensity: float, duration: float) -> void:
    _shake_intensity = intensity
    _shake_timer = duration

func _unhandled_input(event: InputEvent) -> void:
    # Desktop scroll wheel zoom support
    if event is InputEventMouseButton:
        if event.is_pressed():
            if event.button_index == MOUSE_BUTTON_WHEEL_UP:
                zoom = (zoom + Vector2(zoom_speed, zoom_speed)).clamp(Vector2(min_zoom, min_zoom), Vector2(max_zoom, max_zoom))
            elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
                zoom = (zoom - Vector2(zoom_speed, zoom_speed)).clamp(Vector2(min_zoom, min_zoom), Vector2(max_zoom, max_zoom))
