extends CharacterBody3D

const CharacterFactory = preload("res://scenes/player/character_factory.gd")

@export var role: Constants.Role = Constants.Role.KING
@export var speed: float = 6.0

var hp: float = Constants.MAX_HP
var hunger: float = Constants.MAX_HUNGER
var thirst: float = Constants.MAX_THIRST

# Inventory (GDD §5 Resources)
var inventory: Dictionary = {
	Constants.ResourceType.WOOD: 0,
	Constants.ResourceType.STONE: 0,
	Constants.ResourceType.FOOD: 0,
	Constants.ResourceType.WATER: 0,
	Constants.ResourceType.METAL: 0,
	Constants.ResourceType.HERBS: 0,
}
var max_carry: int = 20 # GDD §4: Regent Stockpile gives +50%

# HP State (GDD §9)
enum HPState { HEALTHY, WOUNDED, CRITICAL, DOWNED }
var hp_state: HPState = HPState.HEALTHY
var _downed_bleed_timer: float = 0.0

# Walk animation references
var character_visual: Node3D = null
var _walk_t: float = 0.0
var _left_leg: Node3D = null
var _right_leg: Node3D = null
var _left_arm: Node3D = null
var _right_arm: Node3D = null

func _ready() -> void:
	collision_layer = 2
	collision_mask = 255
	character_visual = CharacterFactory.create_character_by_archetype(GameManager.selected_archetype_id)
	add_child(character_visual)
	_setup_limb_references()

func _setup_limb_references() -> void:
	if not character_visual:
		return
	_left_arm  = character_visual.get_node_or_null("LimbPivot_LA")
	_right_arm = character_visual.get_node_or_null("LimbPivot_RA")
	_left_leg  = character_visual.get_node_or_null("LimbPivot_LL")
	_right_leg = character_visual.get_node_or_null("LimbPivot_RL")

func _physics_process(delta: float) -> void:
	if hp_state == HPState.DOWNED:
		_process_downed(delta)
		return

	# GDD §8: Stat decay
	hunger = max(0.0, hunger - Constants.HUNGER_DECAY_RATE * delta)
	thirst = max(0.0, thirst - Constants.THIRST_DECAY_RATE * delta)
	if hunger == 0.0:
		hp = max(0.0, hp - Constants.HUNGER_ZERO_HP_DRAIN * delta)
	if thirst == 0.0:
		hp = max(0.0, hp - Constants.THIRST_ZERO_HP_DRAIN * delta)

	# Movement speed modified by HP state (GDD §9)
	var move_speed := speed
	if hp_state == HPState.WOUNDED:
		move_speed *= 0.80   # −20% speed
	elif hp_state == HPState.CRITICAL:
		move_speed *= 0.60   # −40% speed

	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := Vector3(input_dir.x, 0, input_dir.y).normalized()
	var is_moving := direction.length_squared() > 0.01

	if is_moving:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		var target_angle := atan2(direction.x, direction.z)
		if character_visual:
			character_visual.rotation.y = lerp_angle(character_visual.rotation.y, target_angle, 15.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed)
		velocity.z = move_toward(velocity.z, 0, move_speed)

	move_and_slide()
	_animate_walk(is_moving, delta)

func _process_downed(delta: float) -> void:
	# GDD §9: Downed state — bleed 1 HP per 3s, die in 30s
	_downed_bleed_timer += delta
	if _downed_bleed_timer >= 3.0:
		_downed_bleed_timer = 0.0
		hp = max(0.0, hp - 1.0)
		if hp <= 0.0:
			EventBus.player_killed.emit(self, null)

# ─── Public API ────────────────────────────────────────────────────────────────

func take_damage(amount: float) -> void:
	hp = max(0.0, hp - amount)
	_update_hp_state()

func set_hp_state(state_name: String) -> void:
	match state_name:
		"wounded":  hp_state = HPState.WOUNDED
		"critical": hp_state = HPState.CRITICAL
		"healthy":  hp_state = HPState.HEALTHY

func enter_downed_state() -> void:
	hp_state = HPState.DOWNED
	hp = 0.0
	_downed_bleed_timer = 0.0
	velocity = Vector3.ZERO

func _update_hp_state() -> void:
	if hp <= 0.0:
		enter_downed_state()
	elif hp <= Constants.CRITICAL_HP_THRESHOLD:
		hp_state = HPState.CRITICAL
	elif hp <= Constants.WOUNDED_HP_THRESHOLD:
		hp_state = HPState.WOUNDED
	else:
		hp_state = HPState.HEALTHY

## GDD §5: Add harvested resources to inventory
func add_resource(resource_type: Constants.ResourceType, amount: int) -> void:
	var current: int = inventory.get(resource_type, 0)
	inventory[resource_type] = min(current + amount, max_carry)

## GDD §5: Spend resources (returns false if insufficient)
func spend_resource(resource_type: Constants.ResourceType, amount: int) -> bool:
	var current: int = inventory.get(resource_type, 0)
	if current >= amount:
		inventory[resource_type] = current - amount
		return true
	return false

func get_resource_count(resource_type: Constants.ResourceType) -> int:
	return inventory.get(resource_type, 0)

# ─── Walk Animation ────────────────────────────────────────────────────────────

func _animate_walk(is_moving: bool, delta: float) -> void:
	if not (_left_leg and _right_leg and _left_arm and _right_arm):
		return
	if is_moving:
		_walk_t += delta * 8.0
		var swing := sin(_walk_t) * 0.5
		_left_leg.rotation.x  = swing
		_right_leg.rotation.x = -swing
		_left_arm.rotation.x  = -swing * 0.7
		_right_arm.rotation.x = swing * 0.4
	else:
		_left_leg.rotation.x  = move_toward(_left_leg.rotation.x,  0.0, delta * 5.0)
		_right_leg.rotation.x = move_toward(_right_leg.rotation.x, 0.0, delta * 5.0)
		_left_arm.rotation.x  = move_toward(_left_arm.rotation.x,  0.0, delta * 5.0)
		_right_arm.rotation.x = move_toward(_right_arm.rotation.x, 0.0, delta * 5.0)
