## archer.gd — Soldier B Archetype 2
## Active : Volley — fire 3 arrows simultaneously in a spread (4s CD)
## Passive: Eagle Eye — +50% ranged dmg at 6+ tile range

extends AbilityBase

const VOLLEY_ARROW_COUNT := 3
const VOLLEY_SPREAD_DEG := 15.0
const EAGLE_EYE_RANGE_TILES := 6
const EAGLE_EYE_DAMAGE_BONUS := 0.50

func _ready() -> void:
	name = "Archer"
	cooldown = 4.0
	apply_passive()

func _execute(_params: Dictionary) -> void:
	# Spawn 3 spread arrows — arrow instantiation handled by combat system (Phase 4)
	# For now, store volley request as meta for combat system to pick up
	owner_player.set_meta("volley_requested", true)
	owner_player.set_meta("volley_spread_deg", VOLLEY_SPREAD_DEG)
	owner_player.set_meta("volley_count", VOLLEY_ARROW_COUNT)
	# Combat system clears this meta after firing

func apply_passive() -> void:
	owner_player.set_meta("eagle_eye_active", true)
	owner_player.set_meta("eagle_eye_range_tiles", EAGLE_EYE_RANGE_TILES)
	owner_player.set_meta("eagle_eye_damage_bonus", EAGLE_EYE_DAMAGE_BONUS)
