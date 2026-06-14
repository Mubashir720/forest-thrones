## scout.gd — Soldier B Archetype 1
## Active : Flare — reveal all enemies within 20 tiles on minimap for 30s
## Passive: Stealth — invisible on enemy minimap when not attacking

extends AbilityBase

const FLARE_RADIUS_TILES := 20
const FLARE_DURATION := 30.0

func _ready() -> void:
	name = "Scout"
	cooldown = 0.0  # Per GDD: no cooldown listed explicitly — single-use per activation
	apply_passive()

func _execute(_params: Dictionary) -> void:
	# Mark all enemies in range as visible on minimap temporarily
	var world = owner_player.get_tree().current_scene.find_child("World", true, false)
	if not world:
		return
	var radius_px = FLARE_RADIUS_TILES * float(Constants.TILE_SIZE.x)
	var entities = world.find_child("Entities", true, false)
	if not entities:
		return
	var my_squad = owner_player.get_meta("squad_id", -1)
	for child in entities.get_children():
		if child.get_meta("squad_id", -2) != my_squad:
			if child.global_position.distance_to(owner_player.global_position) <= radius_px:
				child.set_meta("flare_revealed", true)
	await get_tree().create_timer(FLARE_DURATION).timeout
	for child in entities.get_children():
		if child.has_meta("flare_revealed"):
			child.remove_meta("flare_revealed")

func apply_passive() -> void:
	owner_player.set_meta("stealth_passive", true)
