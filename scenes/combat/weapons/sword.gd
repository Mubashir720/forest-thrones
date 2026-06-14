extends WeaponBase
## Sword — Standard melee weapon (GDD §9)
## Procedural draw: a 2.5D isometric diamond sword with blade gradient.

func _ready() -> void:
	weapon_name  = "Sword"
	damage       = 22.0
	attack_speed = 0.50
	knockback    = 110.0
	super._ready()

func _draw() -> void:
	if not is_attacking:
		# Sheathed: short vertical line
		draw_line(Vector2(0, 0), Vector2(0, -28), Color(0.7, 0.7, 0.75), 4.0)
		draw_circle(Vector2(0, 0), 4.0, Color(0.5, 0.35, 0.1))  # Guard
		return

	# Swinging: rotate blade around pivot
	var rad  := deg_to_rad(_swing_angle)
	var tip  := Vector2(sin(rad), -cos(rad)) * 36.0
	var guard := Vector2(sin(rad), -cos(rad)) * 8.0

	# Blade
	draw_line(guard, tip, Color(0.85, 0.88, 0.95), 5.0)
	# Edge highlight
	draw_line(guard + Vector2(-sin(rad), cos(rad)) * 2, tip + Vector2(-sin(rad), cos(rad)) * 2,
		Color(1.0, 1.0, 1.0, 0.55), 1.5)
	# Crossguard
	var perp := Vector2(-tip.y, tip.x).normalized() * 8.0
	draw_line(guard - perp, guard + perp, Color(0.65, 0.5, 0.15), 4.0)
	# Handle
	draw_line(Vector2.ZERO, guard, Color(0.45, 0.28, 0.08), 4.0)
