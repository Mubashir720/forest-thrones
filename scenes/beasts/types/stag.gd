extends BeastBase

var _close_tame_timer := 0.0

func _ready() -> void:
	beast_type = "Stag"
	speed = 110.0
	damage = 0.0 # Non-combat beast
	max_hp = 40.0
	taming_required = 5.0
	super._ready()
	
	# Stags flee if attacked (non-combat AI override)
	damage = 0.0

func try_interact(player: CharacterBody2D) -> bool:
	if is_tamed:
		return false
	_spawn_floating_text("Stand close for 5s!", Color(0.3, 0.8, 0.9))
	return false

func _process(delta: float) -> void:
	if not is_tamed and state == BeastState.WANDER:
		_process_wild_proximity_taming(delta)
	super._process(delta)

func _process_wild_proximity_taming(delta: float) -> void:
	# Check if player is close and standing still
	var player = get_tree().current_scene.find_child("Player", true, false)
	if is_instance_valid(player) and player.global_position.distance_to(global_position) < 80.0:
		if player.velocity.length() < 5.0:
			_close_tame_timer += delta
			taming_bar.visible = true
			taming_bar.max_value = taming_required
			taming_bar.value = _close_tame_timer
			
			if _close_tame_timer >= taming_required:
				_close_tame_timer = 0.0
				complete_taming(player)
			return
			
	# If player moves away or walks, reset progress
	_close_tame_timer = max(0.0, _close_tame_timer - delta * 2.0)
	taming_bar.value = _close_tame_timer
	if _close_tame_timer == 0.0:
		taming_bar.visible = false

func complete_taming(player: CharacterBody2D) -> void:
	super.complete_taming(player)
	# Apply inventory carry weight buff: increase player max_carry from 30 to 50
	player.max_carry = 50
	player.set_meta("companion_beast", self)
	print("Stag tamed. Player max carry limit set to 50.")

func die() -> void:
	if is_tamed and is_instance_valid(owner_player):
		owner_player.max_carry = 30
		print("Stag companion died. Player max carry restored to 30.")
	super.die()

func _draw() -> void:
	# Draw a brown deer with prominent golden antlers
	var body_color = Color(0.68, 0.45, 0.28)
	
	# Legs (lean)
	var leg_offset = sin(_anim_timer) * 3.0
	draw_line(Vector2(-10, 4), Vector2(-10 + leg_offset, 16), body_color, 2.0)
	draw_line(Vector2(6, 4), Vector2(6 - leg_offset, 16), body_color, 2.0)
	
	# Body
	draw_rect(Rect2(-14, -8, 24, 13), body_color)
	draw_rect(Rect2(-14, -8, 24, 13), Color.BLACK, false, 1.5)
	
	# Neck & Head
	draw_line(Vector2(10, -2), Vector2(14, -14), body_color, 4.0)
	draw_circle(Vector2(15, -16), 5.0, body_color)
	
	# Golden Antlers (branched lines)
	var antler_color = Color(1.0, 0.82, 0.3)
	draw_line(Vector2(14, -18), Vector2(10, -26), antler_color, 2.0)
	draw_line(Vector2(10, -26), Vector2(6, -28), antler_color, 1.5)
	draw_line(Vector2(10, -26), Vector2(12, -32), antler_color, 1.5)
	
	draw_line(Vector2(16, -18), Vector2(20, -26), antler_color, 2.0)
	draw_line(Vector2(20, -26), Vector2(24, -28), antler_color, 1.5)
	draw_line(Vector2(20, -26), Vector2(18, -32), antler_color, 1.5)
	
	draw_circle(Vector2(16, -16), 1.0, Color.BLACK)
