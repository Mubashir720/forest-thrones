extends BeastBase

var _charge_timer := 0.0
var _is_charging := false
var _charge_dir := Vector2.ZERO

func _ready() -> void:
	beast_type = "Boar"
	speed = 100.0
	damage = 10.0
	max_hp = 80.0
	taming_required = 2.0 # Needs 2 Herbs
	super._ready()

func check_taming_requirements(player: CharacterBody2D) -> bool:
	return player.inventory.get(Constants.ResourceType.HERBS, 0) >= 2

func deduct_taming_requirements(player: CharacterBody2D) -> void:
	player.inventory[Constants.ResourceType.HERBS] -= 2
	player.call_deferred("queue_redraw")
	player.set_meta("companion_beast", self)

func _physics_process(delta: float) -> void:
	if _is_charging:
		_charge_timer -= delta
		velocity = _charge_dir * (speed * 2.5)
		move_and_slide()
		
		# Collision check during charge
		_check_charge_collisions()
		
		if _charge_timer <= 0.0:
			_is_charging = false
			print("Boar charge ended.")
		return
		
	super._physics_process(delta)

func _check_charge_collisions() -> void:
	# Find bodies within 30px
	var world = get_tree().current_scene.find_child("World", true, false)
	if not world:
		return
	var players = get_tree().get_nodes_in_group("players")
	var local_player = get_tree().current_scene.find_child("Player", true, false)
	
	if is_instance_valid(local_player) and local_player.global_position.distance_to(global_position) < 32.0:
		_hit_charge_target(local_player)
		_is_charging = false

func _hit_charge_target(target: Node2D) -> void:
	if target.has_method("take_damage"):
		target.take_damage(20.0)
		_spawn_floating_text("CHARGE! 20", Color(1, 0.3, 0.1))
		print("Boar charged into ", target.name, " dealing 20 damage.")

func _process(delta: float) -> void:
	super._process(delta)
	
	# Handle charge trigger cooldown
	if state == BeastState.ATTACK or state == BeastState.COMPANION:
		if not _is_charging:
			_charge_timer += delta
			if _charge_timer >= 7.0: # Charge every 7s
				_charge_timer = 0.0
				_trigger_charge()

func _trigger_charge() -> void:
	# Select target
	var target = null
	
	if is_tamed and is_instance_valid(owner_player):
		# 10% chance to hit owner (chaotic charge)
		if randf() < 0.1:
			target = owner_player
			print("Boar goes wild! Charging at owner!")
		else:
			# Find nearest beast target or enemy player
			target = target_entity
	else:
		target = target_entity
		
	if is_instance_valid(target):
		_is_charging = true
		_charge_timer = 0.8 # Charge for 0.8s
		_charge_dir = (target.global_position - global_position).normalized()
		print("Boar triggers Chaotic Charge!")

func _draw() -> void:
	# Draw a stubby brown boar with tusks
	var body_color = Color(0.48, 0.35, 0.25)
	if has_meta("is_mutated"):
		body_color = Color(0.25, 0.15, 0.22)
		
	# Legs
	var leg_offset = sin(_anim_timer) * 3.0
	draw_line(Vector2(-8, 4), Vector2(-8 + leg_offset, 12), body_color, 4.0)
	draw_line(Vector2(4, 4), Vector2(4 - leg_offset, 12), body_color, 4.0)
	
	# Stout body
	draw_rect(Rect2(-14, -8, 26, 15), body_color)
	draw_rect(Rect2(-14, -8, 26, 15), Color.BLACK, false, 1.5)
	
	# Head
	draw_circle(Vector2(12, -4), 7.0, body_color)
	
	# Tusks (white lines)
	draw_line(Vector2(14, -2), Vector2(18, -6), Color.WHITE, 2.0)
	
	# Small glowing eyes
	if has_meta("is_mutated"):
		draw_circle(Vector2(12, -6), 1.5, Color.RED)
	else:
		draw_circle(Vector2(12, -6), 1.0, Color.BLACK)
