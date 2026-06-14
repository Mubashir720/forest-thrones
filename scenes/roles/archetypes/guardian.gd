## guardian.gd — Soldier A Archetype 1
## Active : Shield Wall — hold to block 60% incoming melee. Cannot attack.
## Passive: Taunt — every 40s force nearest enemy to attack Guardian for 5s

extends AbilityBase

const BLOCK_REDUCTION := 0.60
const TAUNT_INTERVAL := 40.0
const TAUNT_DURATION := 5.0

var is_blocking := false
var _taunt_timer := 0.0

func _ready() -> void:
	name = "Guardian"
	cooldown = 0.0  # Shield Wall is hold-to-activate, not one-shot

func _execute(_params: Dictionary) -> void:
	# Handled per-frame via _process hook below
	pass

func process_shield(delta: float) -> void:
	# Shield Wall: hold block input
	if Input.is_action_pressed("block"):
		is_blocking = true
		owner_player.set_meta("block_reduction", BLOCK_REDUCTION)
	else:
		is_blocking = false
		owner_player.remove_meta("block_reduction")

	# Taunt passive tick
	_taunt_timer += delta
	if _taunt_timer >= TAUNT_INTERVAL:
		_taunt_timer = 0.0
		_apply_taunt()

func _apply_taunt() -> void:
	# Find nearest enemy and flag them to target this player
	var world = owner_player.get_tree().current_scene.find_child("World", true, false)
	if not world:
		return
	var entities = world.find_child("Entities", true, false)
	if not entities:
		return
	var nearest = null
	var min_d = 99999.0
	var my_squad = owner_player.get_meta("squad_id", -1)
	for child in entities.get_children():
		var sq = child.get_meta("squad_id", -2)
		if sq != my_squad and sq != -2:
			var d = child.global_position.distance_to(owner_player.global_position)
			if d < min_d:
				min_d = d
				nearest = child
	if nearest:
		nearest.set_meta("taunted_target", owner_player)
		await get_tree().create_timer(TAUNT_DURATION).timeout
		if is_instance_valid(nearest):
			nearest.remove_meta("taunted_target")
