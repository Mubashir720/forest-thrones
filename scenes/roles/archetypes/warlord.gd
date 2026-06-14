# ═══════════════════════════════════════════════════════════════════════════════
# KING ARCHETYPES
# ═══════════════════════════════════════════════════════════════════════════════

## warlord.gd — King Archetype 1
## Active : Rally Cry — squad within 10 tiles +20% speed+dmg for 8s (45s CD)
## Passive: War Banner — place flag, +15% squad dmg within 8 tiles

extends AbilityBase

const RALLY_RADIUS_TILES := 10
const RALLY_SPEED_BONUS := 0.20
const RALLY_DAMAGE_BONUS := 0.20
const RALLY_DURATION := 8.0
const BANNER_RADIUS_TILES := 8
const BANNER_DAMAGE_BONUS := 0.15

func _ready() -> void:
	name = "Warlord"
	cooldown = 45.0

func _execute(_params: Dictionary) -> void:
	# Apply Rally Cry buff to all nearby squad members
	var world = owner_player.get_tree().current_scene.find_child("World", true, false)
	if not world:
		return
	var tile_size = float(Constants.TILE_SIZE.x)
	var radius_px = RALLY_RADIUS_TILES * tile_size

	var entities = world.find_child("Entities", true, false)
	if not entities:
		return
	for child in entities.get_children():
		if child == owner_player:
			continue
		if child.global_position.distance_to(owner_player.global_position) <= radius_px:
			_apply_rally_buff(child)
	_apply_rally_buff(owner_player)

func _apply_rally_buff(player: CharacterBody2D) -> void:
	# Temporary speed and damage multipliers
	if not player.has_meta("rally_buff"):
		player.set_meta("rally_buff", true)
		player.base_speed *= (1.0 + RALLY_SPEED_BONUS)
		await player.get_tree().create_timer(RALLY_DURATION).timeout
		player.base_speed /= (1.0 + RALLY_SPEED_BONUS)
		player.remove_meta("rally_buff")
