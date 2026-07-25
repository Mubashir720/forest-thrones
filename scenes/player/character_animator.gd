extends Node

enum AnimState { IDLE, WALK, ATTACK, HARVEST, BLOCK, ABILITY, DOWNED, DEAD }

var current_state: AnimState = AnimState.IDLE
var anim_t: float = 0.0

func animate_character(character_node: Node3D, role: Constants.Role, delta: float) -> void:
	if not is_instance_valid(character_node) or character_node.get_child_count() < 8:
		return
		
	var right_arm: Node3D = character_node.get_child(5)
	var left_arm: Node3D = character_node.get_child(4)
	var torso: Node3D = character_node.get_child(0)
	var head: Node3D = character_node.get_child(1)
	
	match current_state:
		AnimState.ATTACK:
			anim_t += delta * 12.0
			_play_role_attack(right_arm, left_arm, torso, role)
			if anim_t >= PI:
				current_state = AnimState.IDLE
				anim_t = 0.0
				
		AnimState.HARVEST:
			anim_t += delta * 9.0
			# Chop / Mine swing animation
			var swing = sin(anim_t) * 1.4
			right_arm.rotation.x = -swing
			left_arm.rotation.x = -swing * 0.5
			torso.rotation.x = swing * 0.15
			if anim_t >= TAU:
				current_state = AnimState.IDLE
				anim_t = 0.0
				
		AnimState.BLOCK:
			# Shield / Guard stance
			right_arm.rotation.x = deg_to_rad(-45.0)
			left_arm.rotation.x = deg_to_rad(-60.0)
			left_arm.rotation.y = deg_to_rad(30.0)
			
		AnimState.ABILITY:
			anim_t += delta * 6.0
			# Raise arms high overhead (Rally Cry / Hex / Overclock)
			right_arm.rotation.x = deg_to_rad(-160.0)
			left_arm.rotation.x = deg_to_rad(-160.0)
			head.rotation.x = deg_to_rad(-20.0)
			if anim_t >= PI:
				current_state = AnimState.IDLE
				anim_t = 0.0

func trigger_attack() -> void:
	current_state = AnimState.ATTACK
	anim_t = 0.0

func trigger_harvest() -> void:
	current_state = AnimState.HARVEST
	anim_t = 0.0

func trigger_ability() -> void:
	current_state = AnimState.ABILITY
	anim_t = 0.0

func set_blocking(blocking: bool) -> void:
	current_state = AnimState.BLOCK if blocking else AnimState.IDLE

func _play_role_attack(right_arm: Node3D, left_arm: Node3D, torso: Node3D, role: Constants.Role) -> void:
	match role:
		Constants.Role.KING:
			# Overhead Broadsword Slash
			var slash = sin(anim_t) * 1.8
			right_arm.rotation.x = -slash
			torso.rotation.y = sin(anim_t) * 0.25
		Constants.Role.QUEEN:
			# Rapid Rapier Thrust
			var thrust = sin(anim_t * 2.0) * 0.4
			right_arm.position.z = thrust
			right_arm.rotation.x = deg_to_rad(-80.0)
		Constants.Role.SOLDIER_A:
			# Heavy Shield Bash / Sword Chop
			var bash = sin(anim_t) * 1.2
			left_arm.rotation.x = -bash
			right_arm.rotation.x = -bash * 0.8
		Constants.Role.SOLDIER_B:
			# Rifle Recoil / Bow Draw
			var recoil = sin(anim_t) * 0.3
			right_arm.rotation.x = deg_to_rad(-90.0) + recoil
			left_arm.rotation.x = deg_to_rad(-70.0)
