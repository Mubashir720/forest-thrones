extends PlayerState

var _respawn_timer := 0.0
var _respawn_duration := 15.0

func enter(_params: Dictionary = {}) -> void:
	player.velocity = Vector2.ZERO
	player.visible = false
	
	# Temporarily disable physical collisions
	player.collision_layer = 0
	player.collision_mask = 0
	
	# GDD Section 9: Base 15s (King: 30s)
	_respawn_duration = 15.0
	if player.role == Constants.Role.KING:
		_respawn_duration = 30.0
		
	_respawn_timer = _respawn_duration
	print("Player died! Respawning in ", _respawn_duration, " seconds...")

func exit() -> void:
	player.visible = true
	player.collision_layer = 2
	player.collision_mask = 1

func update(delta: float) -> void:
	if _respawn_timer > 0.0:
		_respawn_timer -= delta
		if _respawn_timer <= 0.0:
			_respawn()

func _respawn() -> void:
	# Teleport to starting point (or squad base Hut in Phase 3)
	var world = player.get_tree().current_scene.find_child("World", true, false)
	if world and world.has_method("grid_to_world"):
		player.global_position = world.grid_to_world(Vector2i(3, 3))
		
	player.stats.reset_stats()
	
	player.state_machine.transition_to("idle")
	EventBus.player_respawned.emit(player)
