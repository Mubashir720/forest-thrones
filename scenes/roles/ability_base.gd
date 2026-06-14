extends Node
class_name AbilityBase

@export var cooldown: float = 30.0
var is_ready := true
var owner_player: CharacterBody2D = null

signal ability_used(ability_name: String)
signal cooldown_finished()

func activate(params: Dictionary = {}) -> bool:
	if not is_ready:
		return false
	if not _can_activate(params):
		return false
	_execute(params)
	ability_used.emit(name)
	is_ready = false
	_start_cooldown()
	return true

func _can_activate(_params: Dictionary) -> bool:
	return true

func _execute(_params: Dictionary) -> void:
	pass  # Override in subclass

func _start_cooldown() -> void:
	await get_tree().create_timer(cooldown).timeout
	is_ready = true
	cooldown_finished.emit()

func get_cooldown_remaining() -> float:
	return cooldown if not is_ready else 0.0
