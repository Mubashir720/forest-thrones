## herbalist.gd — Queen Archetype 3
## Active : Brew — craft potion from 2 herbs instead of 3, restores 35 HP
## Passive: Mend — squadmates within 5 tiles of base regen +2 HP/s

extends AbilityBase

const BREW_HERB_COST := 2         # Instead of 3
const BREW_HEAL_AMOUNT := 35.0
const MEND_RADIUS_TILES := 5
const MEND_REGEN_RATE := 2.0      # HP/s
const NORMAL_HERB_COST := 3

var _mend_timer := 0.0

func _ready() -> void:
	name = "Herbalist"
	cooldown = 0.0  # Triggered when crafting, not a button

func _execute(_params: Dictionary) -> void:
	# Brew a potion using only 2 herbs
	if owner_player.consume_item(Constants.ResourceType.HERBS, BREW_HERB_COST):
		owner_player.heal(BREW_HEAL_AMOUNT)
	else:
		# Not enough herbs — no activation
		is_ready = true  # Reset so player can try again

func _can_activate(_params: Dictionary) -> bool:
	return owner_player.inventory.get(Constants.ResourceType.HERBS, 0) >= BREW_HERB_COST

# Called each frame by player (passive tick)
func passive_tick(delta: float) -> void:
	_mend_timer += delta
	if _mend_timer < 1.0:
		return
	_mend_timer = 0.0
	# Heal all squad members within 5 tiles
	var world = owner_player.get_tree().current_scene.find_child("World", true, false)
	if not world:
		return
	var radius_px = MEND_RADIUS_TILES * float(Constants.TILE_SIZE.x)
	var entities = world.find_child("Entities", true, false)
	if not entities:
		return
	var my_squad = owner_player.get_meta("squad_id", -1)
	for child in entities.get_children():
		if child.get_meta("squad_id", -2) == my_squad:
			if child.global_position.distance_to(owner_player.global_position) <= radius_px:
				child.heal(MEND_REGEN_RATE)
