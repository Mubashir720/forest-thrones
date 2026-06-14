extends PlayerState

var target_node: Area2D = null
var hit_timer := 0.0
const HIT_INTERVAL := 0.5 # 0.5s per hit GDD

func enter(params: Dictionary = {}) -> void:
	target_node = params.get("node")
	hit_timer = 0.0
	player.velocity = Vector2.ZERO
	# Trigger swinging visual flag
	player.is_harvesting = true
	player.queue_redraw()

func exit() -> void:
	player.is_harvesting = false
	player.queue_redraw()

func update(delta: float) -> void:
	# Check if target node is still valid and harvestable
	if not is_instance_valid(target_node) or not target_node.has_method("try_harvest") or target_node.state != target_node.NodeState.AVAILABLE:
		player.state_machine.transition_to("idle")
		return
		
	# Check distance to target node
	var dist = player.global_position.distance_to(target_node.global_position)
	if dist > 64.0: # Too far away, cancel harvest
		player.state_machine.transition_to("idle")
		return

	# Channel timer
	hit_timer += delta
	if hit_timer >= HIT_INTERVAL:
		hit_timer = 0.0
		# Perform hit on resource node
		var success = target_node.try_harvest(player)
		# Trigger visual animation tick (draw tool hit)
		player.harvest_hit_tick()
		if not success or target_node.state != target_node.NodeState.AVAILABLE:
			player.state_machine.transition_to("idle")

func physics_update(_delta: float) -> void:
	# If player presses direction keys, cancel harvesting and walk
	var input_dir = Vector2.ZERO
	if Input.is_action_pressed("move_right"): input_dir.x += 1
	if Input.is_action_pressed("move_left"):  input_dir.x -= 1
	if Input.is_action_pressed("move_down"):  input_dir.y += 1
	if Input.is_action_pressed("move_up"):    input_dir.y -= 1
	if input_dir != Vector2.ZERO:
		player.state_machine.transition_to("walk")
