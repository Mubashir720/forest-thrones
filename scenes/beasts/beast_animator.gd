extends Node

enum BeastAnimState { IDLE, RUN, ATTACK, HOWL_CHARGE, SPECIAL }

var state: BeastAnimState = BeastAnimState.IDLE
var anim_t: float = 0.0

func animate_beast(beast_node: Node3D, beast_type: String, is_moving: bool, delta: float) -> void:
	if not is_instance_valid(beast_node) or beast_node.get_child_count() < 2:
		return
		
	var body: Node3D = beast_node.get_child(0)
	var head: Node3D = beast_node.get_child(1)
	
	if is_moving:
		anim_t += delta * 10.0
		body.position.y = (0.45 if beast_type == "wolf" else 0.40) + sin(anim_t * 2.0) * 0.05
		head.rotation.x = sin(anim_t) * 0.08
	else:
		body.position.y = move_toward(body.position.y, 0.45, delta * 2.0)
		head.rotation.x = move_toward(head.rotation.x, 0.0, delta * 2.0)
		
	match state:
		BeastAnimState.ATTACK:
			anim_t += delta * 12.0
			_play_beast_attack(body, head, beast_type)
			if anim_t >= PI:
				state = BeastAnimState.IDLE
				anim_t = 0.0
				
		BeastAnimState.HOWL_CHARGE:
			anim_t += delta * 6.0
			if beast_type == "wolf":
				# Wolf Howling Pose (head tilted up)
				head.rotation.x = deg_to_rad(-45.0)
			elif beast_type == "boar":
				# Boar Pawing Ground before charge
				body.rotation.z = sin(anim_t * 3.0) * 0.1
			if anim_t >= PI:
				state = BeastAnimState.IDLE
				anim_t = 0.0

func trigger_beast_attack() -> void:
	state = BeastAnimState.ATTACK
	anim_t = 0.0

func trigger_howl_charge() -> void:
	state = BeastAnimState.HOWL_CHARGE
	anim_t = 0.0

func _play_beast_attack(body: Node3D, head: Node3D, beast_type: String) -> void:
	var lunge = sin(anim_t) * 0.6
	body.position.z = lunge
	if beast_type == "wolf":
		head.rotation.x = sin(anim_t * 2.0) * 0.4 # Bite snap
	elif beast_type == "boar":
		head.rotation.x = deg_to_rad(-30.0) # Tusk gore upward
	elif beast_type == "stag":
		head.rotation.x = deg_to_rad(25.0) # Antler thrust forward
