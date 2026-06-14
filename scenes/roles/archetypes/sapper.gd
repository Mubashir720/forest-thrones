## sapper.gd — Soldier A Archetype 3
## Active : Demolish — destroy any structure in 3s (20s CD)
## Passive: Trap Disarm — safely remove enemy bear traps without triggering

extends AbilityBase

const DEMOLISH_TIME := 3.0

func _ready() -> void:
	name = "Sapper"
	cooldown = 20.0
	# Apply passive flag on ready
	owner_player.set_meta("can_disarm_traps", true)

func _execute(params: Dictionary) -> void:
	var target_structure = params.get("target_structure", null)
	if not is_instance_valid(target_structure):
		return
	if target_structure.has_method("demolish"):
		# 3-second demolish interaction
		owner_player.set_meta("demolishing", true)
		await get_tree().create_timer(DEMOLISH_TIME).timeout
		owner_player.remove_meta("demolishing")
		target_structure.demolish()
