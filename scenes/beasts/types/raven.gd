extends BeastBase

var _is_scouting := false
var _scout_timer := 0.0
var _cooldown_timer := 0.0
var _scout_dir := Vector2.ZERO
var _scout_origin := Vector2.ZERO

func _ready() -> void:
	beast_type = "Raven"
	speed = 150.0
	damage = 4.0
	max_hp = 30.0
	taming_required = 1.0 # Needs 1 Metal
	super._ready()

func check_taming_requirements(player: CharacterBody2D) -> bool:
	return player.inventory.get(Constants.ResourceType.METAL, 0) >= 1

func deduct_taming_requirements(player: CharacterBody2D) -> void:
	player.inventory[Constants.ResourceType.METAL] -= 1
	player.call_deferred("queue_redraw")
	player.set_meta("companion_beast", self)

func try_interact(player: CharacterBody2D) -> bool:
	if is_tamed:
		if player == owner_player and _cooldown_timer <= 0.0 and not _is_scouting:
			_launch_scout(player)
			return true
		elif _cooldown_timer > 0.0:
			_spawn_floating_text("Cooldown!", Color(0.7, 0.7, 0.7))
			return false
	return super.try_interact(player)

func _launch_scout(player: CharacterBody2D) -> void:
	_is_scouting = true
	_scout_timer = 3.0
	_scout_dir = player._face_direction
	_scout_origin = global_position
	print("Raven launched as aerial scout!")
	_spawn_floating_text("Scouting!", Color(0.3, 0.8, 1.0))

func _physics_process(delta: float) -> void:
	if _is_scouting:
		_scout_timer -= delta
		velocity = _scout_dir * 380.0
		move_and_slide()
		
		# Reveal Fog of War
		_reveal_fog_of_war()
		
		if _scout_timer <= 0.0:
			_is_scouting = false
			_cooldown_timer = 45.0 # 45s cooldown
			print("Raven finished scouting, returning...")
		return
		
	if _cooldown_timer > 0.0:
		_cooldown_timer -= delta
		
	super._physics_process(delta)

func _reveal_fog_of_war() -> void:
	# Update minimap Fog of War dynamically
	var minimap = get_tree().current_scene.find_child("Minimap", true, false)
	# Check if minimap or fog has a method to reveal at position
	var world = get_tree().current_scene.find_child("World", true, false)
	if world and world.has_method("world_to_grid"):
		var my_grid = world.world_to_grid(global_position)
		# Reveal 4-tile radius around raven
		var mini = get_tree().current_scene.find_child("Minimap", true, false)
		if mini and mini.has_method("reveal_fog"):
			mini.reveal_fog(my_grid, 4)

func _draw() -> void:
	# Draw a black raven bird
	var color = Color(0.1, 0.1, 0.12)
	
	# Wing flapping animation in flight
	var wing_flap = sin(_anim_timer * 1.5) * 12.0
	
	# Left Wing
	draw_line(Vector2(0, -4), Vector2(-10, -8 - wing_flap), color, 3.0)
	# Right Wing
	draw_line(Vector2(0, -4), Vector2(10, -8 - wing_flap), color, 3.0)
	
	# Body
	draw_ellipse(Vector2(0, -2), 6.0, 4.0, color)
	
	# Beak (yellow)
	draw_line(Vector2(6, -3), Vector2(10, -3), Color.YELLOW, 1.5)
