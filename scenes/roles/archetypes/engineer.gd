## engineer.gd — Queen Archetype 1
## Active : Overclock — all squad builds 50% time for 15s (60s CD)
## Passive: Trap Master — traps +40% dmg, build 2x faster

extends AbilityBase

const OVERCLOCK_SPEED_MULT := 0.50   # 50% of normal build time
const OVERCLOCK_DURATION := 15.0
const TRAP_DAMAGE_BONUS := 0.40

func _ready() -> void:
	name = "Engineer"
	cooldown = 60.0

func _execute(_params: Dictionary) -> void:
	# Signal all squad builds to use speed multiplier
	owner_player.set_meta("overclock_active", true)
	await get_tree().create_timer(OVERCLOCK_DURATION).timeout
	owner_player.remove_meta("overclock_active")

func apply_passive() -> void:
	owner_player.set_meta("trap_damage_bonus", TRAP_DAMAGE_BONUS)
	owner_player.set_meta("trap_build_speed_mult", 0.5)  # 2x faster = half time
