extends PlayerState
## AttackState — Player melee combat state.
## Entered when player presses "attack" while holding a melee weapon.
## Delegates swing to the equipped WeaponBase and exits on completion.

var _weapon: WeaponBase = null

func enter(params: Dictionary = {}) -> void:
	_weapon = params.get("weapon", null)
	if not _weapon:
		player.state_machine.transition_to("idle")
		return
	_weapon.set_wielder(player)
	_weapon.try_attack()
	_weapon.attack_completed.connect(_on_attack_done, CONNECT_ONE_SHOT)

func _on_attack_done() -> void:
	player.state_machine.transition_to("idle")

func exit() -> void:
	_weapon = null

func update(_delta: float) -> void:
	pass

func physics_update(_delta: float) -> void:
	# Allow slight movement during swing (40% speed)
	var input_dir := Vector2.ZERO
	if Input.is_action_pressed("move_right"): input_dir.x += 1
	if Input.is_action_pressed("move_left"):  input_dir.x -= 1
	if Input.is_action_pressed("move_down"):  input_dir.y += 1
	if Input.is_action_pressed("move_up"):    input_dir.y -= 1
	if input_dir != Vector2.ZERO:
		input_dir = input_dir.normalized()
		var iso_vel := Vector2((input_dir.x - input_dir.y), (input_dir.x + input_dir.y) * 0.5).normalized()
		player.set_face_direction(iso_vel)
		player.velocity = iso_vel * player.base_speed * 0.4
		player.move_and_slide()
	else:
		player.velocity = Vector2.ZERO
