extends Area2D
class_name Hitbox
## Hitbox — Active attack collision volume.
## Attached to a weapon swing pivot. Emits hit_landed when overlapping a Hurtbox.

signal hit_landed(hurtbox: Hurtbox, damage: float, knockback: Vector2)

@export var damage := 20.0
@export var knockback_force := 120.0

# The entity that owns this hitbox (player or NPC)
var owner_entity: Node = null

func _ready() -> void:
	# Hitboxes are on layer 2, monitor layer 3 (Hurtboxes)
	collision_layer = 2
	collision_mask  = 3
	monitoring = true
	monitorable = false
	area_entered.connect(_on_area_entered)

## Called by weapon states to enable the hitbox for one swing frame window
func activate(attack_damage: float, direction: Vector2) -> void:
	damage = attack_damage
	set_deferred("monitoring", true)
	# Auto-disable after one physics frame window (60ms)
	await get_tree().create_timer(0.06).timeout
	set_deferred("monitoring", false)

func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		if area.owner_entity == owner_entity:
			return  # Don't self-hit
		var dir = (area.global_position - global_position).normalized()
		hit_landed.emit(area, damage, dir * knockback_force)
