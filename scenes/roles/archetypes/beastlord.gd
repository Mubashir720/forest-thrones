## beastlord.gd — King Archetype 3
## Active : Tame wild animals. Tamed beast stats +30%
## Passive: Pack Leader — while companion lives, King gets +15% move speed

extends AbilityBase

const BEAST_STAT_BONUS := 0.30
const PACK_SPEED_BONUS := 0.15

var companion_alive := false

func _ready() -> void:
	name = "Beastlord"
	cooldown = 0.0  # Taming is triggered contextually, not on a cooldown

func _execute(_params: Dictionary) -> void:
	# Flag owner player as able to tame (Phase 6 beast system reads this)
	owner_player.set_meta("can_tame", true)
	owner_player.set_meta("beast_stat_bonus", BEAST_STAT_BONUS)

# Passive — called when a companion is tamed
func on_companion_tamed() -> void:
	companion_alive = true
	owner_player.base_speed *= (1.0 + PACK_SPEED_BONUS)

# Called from beast death signal
func on_companion_died() -> void:
	if companion_alive:
		companion_alive = false
		owner_player.base_speed /= (1.0 + PACK_SPEED_BONUS)
