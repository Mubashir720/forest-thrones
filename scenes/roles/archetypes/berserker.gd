## berserker.gd — Soldier A Archetype 2
## Active : Frenzy — 6s double attack speed, knockback-immune (2 min CD)
## Passive: Bloodlust — +5% dmg per kill this match, stacks to +40%

extends AbilityBase

const FRENZY_DURATION := 6.0
const FRENZY_ATTACK_SPEED := 2.0
const BLOODLUST_PER_KILL := 0.05
const BLOODLUST_MAX := 0.40

var kill_count := 0
var bloodlust_bonus := 0.0
var frenzy_active := false

func _ready() -> void:
	name = "Berserker"
	cooldown = 120.0  # 2 minutes
	EventBus.player_killed.connect(_on_any_player_killed)

func _execute(_params: Dictionary) -> void:
	frenzy_active = true
	owner_player.set_meta("frenzy_attack_speed", FRENZY_ATTACK_SPEED)
	owner_player.set_meta("knockback_immune", true)
	await get_tree().create_timer(FRENZY_DURATION).timeout
	frenzy_active = false
	owner_player.remove_meta("frenzy_attack_speed")
	owner_player.remove_meta("knockback_immune")

func _on_any_player_killed(killed_player, killer) -> void:
	if killer == owner_player:
		kill_count += 1
		bloodlust_bonus = min(BLOODLUST_MAX, kill_count * BLOODLUST_PER_KILL)
		owner_player.set_meta("damage_bonus", bloodlust_bonus)
