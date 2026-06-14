extends Area2D

@export var resource_type: Constants.ResourceType = Constants.ResourceType.WOOD
@export var amount := 3
@export var max_hits := 5
@export var respawn_time := 60.0

var current_hits := 0
enum NodeState { AVAILABLE, DEPLETED, RESPAWNING }
var state: NodeState = NodeState.AVAILABLE

@onready var respawn_timer: Timer = $RespawnTimer

func _ready() -> void:
    current_hits = max_hits
    respawn_timer.wait_time = respawn_time
    respawn_timer.one_shot = true
    respawn_timer.timeout.connect(_on_respawn_timeout)

func try_harvest(player) -> bool:
    if state != NodeState.AVAILABLE:
        return false
        
    current_hits -= 1
    _play_hit_effect()
    
    if current_hits <= 0:
        _deplete(player)
    return true

func _play_hit_effect() -> void:
    var tween = create_tween()
    tween.tween_property(self, "scale", Vector2(1.15, 1.15), 0.08)
    tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.08)

func _deplete(player) -> void:
    state = NodeState.DEPLETED
    
    # Add resource to player inventory
    if player and player.has_method("add_resource"):
        player.add_resource(resource_type, amount)
    
    # Emit harvest signal
    EventBus.resource_harvested.emit(resource_type, amount, global_position)
    
    # Redraw to hide
    queue_redraw()
    
    # Trigger respawn countdown
    respawn_timer.start()

func _on_respawn_timeout() -> void:
    state = NodeState.AVAILABLE
    current_hits = max_hits
    queue_redraw()
    
    # Grow-back visual effect
    scale = Vector2(0.1, 0.1)
    var tween = create_tween()
    tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.25)

func _draw() -> void:
    if state == NodeState.DEPLETED:
        return
        
    # Procedural vector shapes matching GDD resource specifications
    match resource_type:
        Constants.ResourceType.WOOD:
            # Tree: trunk & canopy
            draw_rect(Rect2(-8, -4, 16, 24), Color(0.45, 0.25, 0.1))
            draw_circle(Vector2(0, -16), 22, Color(0.15, 0.45, 0.15))
        Constants.ResourceType.STONE:
            # Rock: grey clusters
            draw_circle(Vector2(0, 4), 18, Color(0.5, 0.5, 0.5))
            draw_circle(Vector2(8, 8), 12, Color(0.58, 0.58, 0.58))
        Constants.ResourceType.FOOD:
            # Bush: green base with red berries
            draw_circle(Vector2(0, 4), 16, Color(0.2, 0.55, 0.2))
            draw_circle(Vector2(-6, -2), 4, Color(0.8, 0.1, 0.1))
            draw_circle(Vector2(6, 6), 4, Color(0.8, 0.1, 0.1))
        Constants.ResourceType.WATER:
            # Well: grey border, blue water center
            draw_circle(Vector2(0, 6), 20, Color(0.35, 0.35, 0.35))
            draw_circle(Vector2(0, 6), 14, Color(0.1, 0.5, 0.9))
        Constants.ResourceType.METAL:
            # Ore vein: dark rock, gold veins
            draw_circle(Vector2(0, 4), 18, Color(0.25, 0.25, 0.25))
            draw_rect(Rect2(-6, -2, 12, 6), Color(0.95, 0.75, 0.1))
        Constants.ResourceType.HERBS:
            # Herb plant: green leaves, purple flower head
            draw_circle(Vector2(-6, 6), 8, Color(0.1, 0.6, 0.3))
            draw_circle(Vector2(6, 6), 8, Color(0.1, 0.6, 0.3))
            draw_circle(Vector2(0, 0), 10, Color(0.65, 0.2, 0.75))
