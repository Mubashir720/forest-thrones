extends RefCounted
class_name PlayerStateMachine

var states: Dictionary = {}
var current_state: PlayerState = null
var player_ref: CharacterBody2D = null

func init_states(player: CharacterBody2D) -> void:
    player_ref = player
    
    # Preload and instantiate all states for Phase 2-4 FSM
    _register_state("idle", load("res://scenes/player/states/idle_state.gd").new())
    _register_state("walk", load("res://scenes/player/states/walk_state.gd").new())
    _register_state("downed", load("res://scenes/player/states/downed_state.gd").new())
    _register_state("dead", load("res://scenes/player/states/dead_state.gd").new())
    _register_state("harvest", load("res://scenes/player/states/harvest_state.gd").new())
    _register_state("build", load("res://scenes/player/states/build_state.gd").new())
    _register_state("attack", load("res://scenes/player/states/attack_state.gd").new())
    _register_state("carriage", load("res://scenes/player/states/carriage_state.gd").new())
    
    transition_to("idle")

func _register_state(state_name: String, state_obj: PlayerState) -> void:
    state_obj.player = player_ref
    states[state_name] = state_obj

func transition_to(state_name: String, params: Dictionary = {}) -> void:
    if not states.has(state_name):
        return
        
    if current_state:
        current_state.exit()
        
    current_state = states[state_name]
    current_state.enter(params)

func update(delta: float) -> void:
    if current_state:
        current_state.update(delta)

func physics_update(delta: float) -> void:
    if current_state:
        current_state.physics_update(delta)
