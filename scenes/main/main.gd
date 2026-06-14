extends Node2D

const WORLD_SCENE = preload("res://scenes/world/world.tscn")
const PLAYER_SCENE = preload("res://scenes/player/player.tscn")
const HUD_SCENE = preload("res://scenes/hud/hud.tscn")
const CAMERA_SCENE = preload("res://scenes/camera/game_camera.tscn")
const LIGHT_SCENE = preload("res://scenes/lighting/day_night_cycle.tscn")

func _ready() -> void:
    # 1. Instantiate World Map
    var world = WORLD_SCENE.instantiate()
    world.name = "World"
    add_child(world)
    
    # 2. Instantiate Day/Night cycle
    var lighting = LIGHT_SCENE.instantiate()
    lighting.name = "DayNightCycle"
    add_child(lighting)
    
    # 3. Instantiate Player & spawn inside Drop Zone 1 (grid cell 3,3)
    var player = PLAYER_SCENE.instantiate()
    player.name = "Player"
    player.global_position = world.grid_to_world(Vector2i(3, 3))
    
    # Initialize local player squad
    var squad = load("res://scenes/squad/squad.gd").new()
    squad.squad_id = 0
    squad.members.append(player)
    player.set_meta("squad_id", 0)
    GameManager.squads.append(squad)
    add_child(squad)

    # Add player to Entities sub-node for correct Y-sorting
    var entities_node = world.get_node_or_null("Entities")
    if entities_node:
        entities_node.add_child(player)
    else:
        world.add_child(player)
        
    # Spawn NPC Vendors at fixed mid-map locations
    var vendor_scene = load("res://scenes/economy/npc_vendor.tscn")
    if vendor_scene:
        var vendor1 = vendor_scene.instantiate()
        vendor1.name = "Merchant_Left"
        vendor1.global_position = world.grid_to_world(Vector2i(20, 32))
        if entities_node:
            entities_node.add_child(vendor1)
        else:
            world.add_child(vendor1)
            
        var vendor2 = vendor_scene.instantiate()
        vendor2.name = "Merchant_Right"
        vendor2.global_position = world.grid_to_world(Vector2i(44, 32))
        if entities_node:
            entities_node.add_child(vendor2)
        else:
            world.add_child(vendor2)
        
    # 4. Instantiate Game Camera and assign target
    var camera = CAMERA_SCENE.instantiate()
    camera.name = "GameCamera"
    camera.target = player
    camera.global_position = player.global_position
    add_child(camera)
    
    # 5. Instantiate UI HUD layer
    var hud = HUD_SCENE.instantiate()
    hud.name = "HUD"
    add_child(hud)
    hud.set_player(player)
    
    # 6. Show Archetype Selection Screen (GDD §4 Selection)
    var select_screen = load("res://scenes/hud/archetype_select.gd").new()
    add_child(select_screen)
    select_screen.show_for_player(player, player.role)

