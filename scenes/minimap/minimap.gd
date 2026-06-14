extends PanelContainer

@onready var map_texture_rect: TextureRect = $MapTextureRect
@onready var fog_texture_rect: TextureRect = $FogTextureRect
@onready var player_marker: ColorRect = $MarkerContainer/PlayerMarker

var _map_image: Image
var _fog_image: Image

var _map_texture: ImageTexture
var _fog_texture: ImageTexture

var _player_ref: Node2D = null

func _ready() -> void:
    # Setup textures after map generation completes
    call_deferred("_initialize_minimap")

func _initialize_minimap() -> void:
    var size = Constants.GRID_SIZE
    
    # 1. Generate Static Map Image
    _map_image = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
    var colors = {
        Constants.ZoneType.OPEN_CLEARING: Color(0.28, 0.62, 0.22),
        Constants.ZoneType.DENSE_FOREST: Color(0.08, 0.35, 0.12),
        Constants.ZoneType.RIVERBED: Color(0.12, 0.42, 0.78),
        Constants.ZoneType.ROCKY_HIGHLANDS: Color(0.48, 0.48, 0.52),
        Constants.ZoneType.SWAMP: Color(0.22, 0.25, 0.16),
        Constants.ZoneType.CURSED_THRONE: Color(0.38, 0.12, 0.52),
        Constants.ZoneType.DROP_ZONE: Color(0.68, 0.16, 0.16)
    }

    # Find the World node
    var world = get_tree().current_scene.find_child("World", true, false)
    for y in range(size.y):
        for x in range(size.x):
            var pos = Vector2i(x, y)
            var zone = Constants.ZoneType.DENSE_FOREST
            if world and world.has_method("get_zone_at"):
                zone = world.get_zone_at(pos)
            _map_image.set_pixel(pos.x, pos.y, colors.get(zone, Color.BLACK))

    _map_texture = ImageTexture.create_from_image(_map_image)
    map_texture_rect.texture = _map_texture

    # 2. Setup Fog of War Image (R channel: 0.0 = unexplored, 0.5 = explored, 1.0 = visible)
    _fog_image = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
    # Fill initially with full unexplored black
    _fog_image.fill(Color(0, 0, 0, 1.0))
    _fog_texture = ImageTexture.create_from_image(_fog_image)
    fog_texture_rect.texture = _fog_texture

func set_player(player: Node2D) -> void:
    _player_ref = player

func _process(_delta: float) -> void:
    if not is_instance_valid(_player_ref):
        return
        
    var world = get_tree().current_scene.find_child("World", true, false)
    if not world or not world.has_method("world_to_grid"):
        return
        
    # Get player position in grid coordinates
    var player_grid = world.world_to_grid(_player_ref.global_position)
    
    # 1. Update Fog of War
    _update_fog(player_grid)
    
    # 2. Position player dot marker (mapping 64x64 grid to Panel size)
    var panel_size = map_texture_rect.size
    var marker_x = (float(player_grid.x) / Constants.GRID_SIZE.x) * panel_size.x
    var marker_y = (float(player_grid.y) / Constants.GRID_SIZE.y) * panel_size.y
    player_marker.position = Vector2(marker_x - 3, marker_y - 3) # Center 6x6 marker

func _update_fog(player_pos: Vector2i) -> void:
    var size = Constants.GRID_SIZE
    
    # Sight radius: 15 tiles (day) / 8 tiles (night)
    var radius = 15
    var game_manager = get_node_or_null("/root/GameManager")
    if game_manager and game_manager.current_day_time > 0.8 or game_manager.current_day_time < 0.2:
        radius = 8 # Night vision penalty
        
    # Step A: Shift previously visible cells (alpha < 0.2) to explored states (alpha = 0.5)
    for y in range(size.y):
        for x in range(size.x):
            var current_color = _fog_image.get_pixel(x, y)
            if current_color.a < 0.2: # Visible (fully transparent)
                _fog_image.set_pixel(x, y, Color(0, 0, 0, 0.55)) # Explored (semi-dark overlay)

    # Step B: Reveal cells around player
    for dy in range(-radius, radius + 1):
        for dx in range(-radius, radius + 1):
            var target_pos = player_pos + Vector2i(dx, dy)
            if target_pos.x >= 0 and target_pos.x < size.x and target_pos.y >= 0 and target_pos.y < size.y:
                var dist = player_pos.distance_to(target_pos)
                if dist <= radius:
                    # Fully visible (transparent overlay)
                    _fog_image.set_pixel(target_pos.x, target_pos.y, Color(0, 0, 0, 0))

    # Update dynamic fog texture
    _fog_texture.update(_fog_image)
