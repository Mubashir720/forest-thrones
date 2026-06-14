extends Node
class_name TraitorToken

# ─── GDD System 1 — The Traitor Token ─────────────────────────────────────────
# Server assigns exactly 1 Traitor Token per squad at match start.
# Token holder sees it privately. Others see nothing until 30s after activation.

signal rogue_activated(player: CharacterBody2D)
signal icon_revealed(player: CharacterBody2D)

const ICON_REVEAL_DELAY := 30.0   # 30s after activation before squadmates see red icon

var owner_player: CharacterBody2D = null
var is_rogue := false
var _rogue_timer := 0.0
var _icon_revealed := false

func _process(delta: float) -> void:
	if not is_rogue:
		return
	if _icon_revealed:
		return
	_rogue_timer += delta
	if _rogue_timer >= ICON_REVEAL_DELAY:
		_icon_revealed = true
		if is_instance_valid(owner_player):
			owner_player.is_rogue = true      # Triggers red aura in _draw()
			owner_player.queue_redraw()
		icon_revealed.emit(owner_player)

func activate_rogue_state() -> void:
	if is_rogue:
		return
	is_rogue = true
	_rogue_timer = 0.0
	_icon_revealed = false
	# Unlock rogue abilities on the player
	if is_instance_valid(owner_player):
		owner_player.set_meta("rogue_state", true)
	EventBus.traitor_activated.emit(owner_player)
	rogue_activated.emit(owner_player)

# ─── Rogue Ability: Steal Treasury (3s interaction) ──────────────────────────
func steal_treasury(treasury) -> void:
	if not is_rogue or not is_instance_valid(treasury):
		return
	# PhaseV implementation: treasury.steal(owner_player)
	treasury.steal_by_traitor(owner_player)

# ─── Rogue Ability: Defect to new squad ──────────────────────────────────────
func defect(new_squad) -> void:
	if not is_rogue:
		return
	var old_squad_id = owner_player.get_meta("squad_id", -1)
	owner_player.set_meta("squad_id", new_squad.squad_id)
	EventBus.traitor_defected.emit(owner_player, new_squad)
	print("Traitor defected from squad ", old_squad_id, " to squad ", new_squad.squad_id)
