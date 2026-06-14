extends RefCounted

const RESOURCE_NODE_SCENE = preload("res://scenes/resources/resource_node.tscn")

func spawn_resources(world: Node2D, ground_layer: TileMapLayer) -> void:
    var size = Constants.GRID_SIZE
    var rng = RandomNumberGenerator.new()
    rng.randomize()
    
    # Locate or create ResourceNodes container node
    var resource_parent = world.get_node_or_null("ResourceNodes")
    if not resource_parent:
        resource_parent = Node2D.new()
        resource_parent.name = "ResourceNodes"
        world.add_child(resource_parent)

    for y in range(size.y):
        for x in range(size.x):
            var pos = Vector2i(x, y)
            var zone = world.get_zone_at(pos)
            
            # Skip zones that should remain clear
            if zone == Constants.ZoneType.RIVERBED or zone == Constants.ZoneType.DROP_ZONE or zone == Constants.ZoneType.CURSED_THRONE:
                continue
                
            var resource_to_spawn = -1
            var roll = rng.randf()
            
            match zone:
                Constants.ZoneType.DENSE_FOREST:
                    if roll < 0.08: # 8% tree chance
                        resource_to_spawn = Constants.ResourceType.WOOD
                    elif roll < 0.095: # 1.5% herb chance
                        resource_to_spawn = Constants.ResourceType.HERBS
                    elif roll < 0.105: # 1% food chance
                        resource_to_spawn = Constants.ResourceType.FOOD
                Constants.ZoneType.OPEN_CLEARING:
                    if roll < 0.12: # 12% food chance
                        resource_to_spawn = Constants.ResourceType.FOOD
                    elif roll < 0.15: # 3% wood chance
                        resource_to_spawn = Constants.ResourceType.WOOD
                Constants.ZoneType.ROCKY_HIGHLANDS:
                    if roll < 0.08: # 8% stone chance
                        resource_to_spawn = Constants.ResourceType.STONE
                    elif roll < 0.095: # 1.5% metal chance
                        resource_to_spawn = Constants.ResourceType.METAL
                Constants.ZoneType.SWAMP:
                    if roll < 0.10: # 10% herb chance
                        resource_to_spawn = Constants.ResourceType.HERBS
                    elif roll < 0.13: # 3% food chance
                        resource_to_spawn = Constants.ResourceType.FOOD
            
            if resource_to_spawn != -1:
                _spawn_node(resource_parent, ground_layer.map_to_local(pos), resource_to_spawn)

func _spawn_node(parent: Node2D, world_pos: Vector2, type: Constants.ResourceType) -> void:
    var node = RESOURCE_NODE_SCENE.instantiate()
    node.resource_type = type
    node.global_position = world_pos
    
    # Configure stats based on GDD definitions
    match type:
        Constants.ResourceType.WOOD:
            node.amount = 3
            node.max_hits = 5
            node.respawn_time = 60.0
        Constants.ResourceType.STONE:
            node.amount = 2
            node.max_hits = 4
            node.respawn_time = 90.0
        Constants.ResourceType.FOOD:
            node.amount = 1
            node.max_hits = 2
            node.respawn_time = 45.0
        Constants.ResourceType.METAL:
            node.amount = 1
            node.max_hits = 6
            node.respawn_time = 120.0
        Constants.ResourceType.HERBS:
            node.amount = 1
            node.max_hits = 2
            node.respawn_time = 80.0
            
    parent.add_child(node)
