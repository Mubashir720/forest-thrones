extends Area2D
class_name Hurtbox
## Hurtbox — Passive receive-damage volume.
## Attached to every damageable entity. Receives signals from Hitbox overlaps.

signal damage_received(amount: float, knockback: Vector2, attacker: Node)

# The entity that owns this hurtbox
var owner_entity: Node = null

func _ready() -> void:
	collision_layer = 3
	collision_mask  = 0
	monitoring = false
	monitorable = true

## Called by Hitbox via CombatManager when a hit is confirmed
func receive_hit(amount: float, knockback: Vector2, attacker: Node) -> void:
	damage_received.emit(amount, knockback, attacker)
