extends WeaponBase
## UpgradedSword — Blessed blade, 35 damage, wider arc (GDD §9)

func _ready() -> void:
	weapon_name  = "Upgraded Sword"
	damage       = 35.0
	attack_speed = 0.48
	knockback    = 145.0
	super._ready()

func _draw() -> void:
	if not is_attacking:
		# Sheathed — glowing blade
		draw_line(Vector2(0, 2), Vector2(0, -34), Color(0.9, 0.75, 0.2), 5.0)
		draw_line(Vector2(0, 2), Vector2(0, -34), Color(1.0, 0.95, 0.4, 0.45), 3.0)
		draw_circle(Vector2(0, 2), 5.0, Color(0.55, 0.38, 0.08))
		return

	var rad := deg_to_rad(_swing_angle)
	var tip  := Vector2(sin(rad), -cos(rad)) * 44.0
	var guard := Vector2(sin(rad), -cos(rad)) * 10.0

	# Gold blade body
	draw_line(guard, tip, Color(0.95, 0.82, 0.25), 6.0)
	# Inner glow
	draw_line(guard, tip, Color(1.0, 0.97, 0.65, 0.5), 2.5)
	# Swing trail
	for i in range(5):
		var trail_angle := deg_to_rad(_swing_angle - (i + 1) * 8.0)
		var trail_tip   := Vector2(sin(trail_angle), -cos(trail_angle)) * (44.0 - i * 5.0)
		draw_line(guard, trail_tip, Color(1.0, 0.9, 0.2, 0.12 - i * 0.02), 4.0)
	# Crossguard
	var perp := Vector2(-tip.y, tip.x).normalized() * 10.0
	draw_line(guard - perp, guard + perp, Color(0.8, 0.6, 0.1), 5.0)
	draw_circle(guard, 3.5, Color(1.0, 0.4, 0.1))  # Gem
	draw_line(Vector2.ZERO, guard, Color(0.45, 0.28, 0.08), 4.0)
