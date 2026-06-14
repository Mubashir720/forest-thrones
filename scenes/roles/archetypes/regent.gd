## regent.gd — King Archetype 2
## Active : Tax Edict — all coin sources +50% for 20s (90s CD)
## Passive: Stockpile — carry 50% more resources

extends AbilityBase

const TAX_BONUS := 0.50
const TAX_DURATION := 20.0
const CARRY_BONUS := 0.50

func _ready() -> void:
	name = "Regent"
	cooldown = 90.0

func _execute(_params: Dictionary) -> void:
	# Activate global tax multiplier via GameManager meta
	GameManager.set_meta("tax_edict_active", true)
	GameManager.set_meta("tax_edict_squad", owner_player.get_meta("squad_id", -1))
	await get_tree().create_timer(TAX_DURATION).timeout
	GameManager.remove_meta("tax_edict_active")

# Passive — called on archetype assignment
func apply_passive() -> void:
	owner_player.max_carry = int(owner_player.max_carry * (1.0 + CARRY_BONUS))
