extends BeastBase

func _ready() -> void:
	beast_type = "Wolf"
	speed = 130.0
	damage = 11.0
	max_hp = 60.0
	taming_required = 3.0 # Needs 3 feeds
	super._ready()

func check_taming_requirements(player: CharacterBody2D) -> bool:
	# Requires 3 food in inventory
	return player.inventory.get(Constants.ResourceType.FOOD, 0) >= 3

func deduct_taming_requirements(player: CharacterBody2D) -> void:
	player.inventory[Constants.ResourceType.FOOD] -= 3
	player.call_deferred("queue_redraw")
	player.set_meta("companion_beast", self)

func _process(delta: float) -> void:
	super._process(delta)

func _draw() -> void:
	# Draw a beautiful wild wolf
	var fur_color = Color(0.4, 0.42, 0.45) if not is_tamed else Color(0.55, 0.52, 0.48)
	if has_meta("is_mutated"):
		fur_color = Color(0.15, 0.1, 0.2) #Mutated dark purple
		
	# Tail bobbing
	var tail_y = sin(_anim_timer) * 3.0
	draw_line(Vector2(-12, -4), Vector2(-20, tail_y), fur_color, 4.0)
	
	# Legs
	var leg_offset = sin(_anim_timer) * 4.0
	draw_line(Vector2(-8, 4), Vector2(-8 + leg_offset, 14), fur_color, 3.0)
	draw_line(Vector2(4, 4), Vector2(4 - leg_offset, 14), fur_color, 3.0)
	
	# Body
	draw_rect(Rect2(-12, -8, 22, 14), fur_color)
	draw_rect(Rect2(-12, -8, 22, 14), Color.BLACK, false, 1.5)
	
	# Head & snout
	draw_circle(Vector2(12, -8), 6.0, fur_color)
	draw_rect(Rect2(12, -10, 8, 5), fur_color) # snout
	
	# Glowing red eyes if mutated
	if has_meta("is_mutated"):
		draw_circle(Vector2(14, -10), 1.5, Color.RED)
	else:
		draw_circle(Vector2(14, -10), 1.0, Color.YELLOW)
