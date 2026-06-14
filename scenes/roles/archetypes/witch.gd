## witch.gd — Queen Archetype 2
## Active : Hex — target -30% speed -20% dmg for 10s (30s CD)
## Passive: Curse Ward — once per match auto-removes Forest Curse from squad

extends AbilityBase

const HEX_SPEED_PENALTY := 0.30
const HEX_DAMAGE_PENALTY := 0.20
const HEX_DURATION := 10.0

var curse_ward_used := false

func _ready() -> void:
	name = "Witch"
	cooldown = 30.0
	# Connect to curse signal for passive
	EventBus.forest_curse_triggered.connect(_on_curse_triggered)

func _execute(params: Dictionary) -> void:
	var target = params.get("target", null)
	if not is_instance_valid(target):
		return
	_apply_hex(target)

func _apply_hex(target: CharacterBody2D) -> void:
	if target.has_meta("hexed"):
		return
	target.set_meta("hexed", true)
	target.base_speed *= (1.0 - HEX_SPEED_PENALTY)
	await get_tree().create_timer(HEX_DURATION).timeout
	target.base_speed /= (1.0 - HEX_SPEED_PENALTY)
	target.remove_meta("hexed")

# Passive: auto-remove curse once per match
func _on_curse_triggered(squad, _trigger_type: int) -> void:
	if curse_ward_used:
		return
	var my_squad_id = owner_player.get_meta("squad_id", -1)
	if squad.squad_id == my_squad_id:
		curse_ward_used = true
		# Signal the curse system to cancel immediately
		EventBus.forest_curse_ended.emit(squad)
