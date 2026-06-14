extends PlayerState

func enter(_params: Dictionary = {}) -> void:
	player.velocity = Vector2.ZERO

func physics_update(_delta: float) -> void:
	var input_dir = Vector2.ZERO
	if Input.is_action_pressed("move_right"): input_dir.x += 1
	if Input.is_action_pressed("move_left"):  input_dir.x -= 1
	if Input.is_action_pressed("move_down"):  input_dir.y += 1
	if Input.is_action_pressed("move_up"):    input_dir.y -= 1
	if input_dir != Vector2.ZERO:
		player.state_machine.transition_to("walk")
