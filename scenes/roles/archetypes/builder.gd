## builder.gd — Soldier B Archetype 3
## Active : Rapid Build — all structures 3x faster, can build while moving
## Passive: Blueprint — copy any seen enemy structure, build for 50% cost

extends AbilityBase

const RAPID_BUILD_MULT := 3.0   # 3x speed
const RAPID_BUILD_DURATION := 0.0  # Active while ability is toggled
const BLUEPRINT_COST_MULT := 0.50

var rapid_active := false

func _ready() -> void:
	name = "Builder"
	cooldown = 0.0  # Toggle ability
	apply_passive()

func _execute(_params: Dictionary) -> void:
	rapid_active = not rapid_active
	if rapid_active:
		owner_player.set_meta("rapid_build_mult", RAPID_BUILD_MULT)
		owner_player.set_meta("can_build_moving", true)
	else:
		owner_player.remove_meta("rapid_build_mult")
		owner_player.remove_meta("can_build_moving")
	# Reset so it can be toggled again immediately
	is_ready = true

func apply_passive() -> void:
	owner_player.set_meta("blueprint_cost_mult", BLUEPRINT_COST_MULT)

# Called when player targets an enemy structure
func observe_structure(structure_type: String) -> void:
	var known: Array = owner_player.get_meta("known_blueprints", [])
	if structure_type not in known:
		known.append(structure_type)
		owner_player.set_meta("known_blueprints", known)
