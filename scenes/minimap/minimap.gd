extends PanelContainer

@onready var map_texture_rect: TextureRect = $MapTextureRect
@onready var fog_texture_rect: TextureRect = $FogTextureRect
@onready var player_marker: ColorRect = $MarkerContainer/PlayerMarker

var _map_image: Image
var _fog_image: Image
var _map_texture: ImageTexture
var _fog_texture: ImageTexture
var _player_ref: Node3D = null
var _world_node = null

func _ready() -> void:
	call_deferred("_initialize_minimap")

func _initialize_minimap() -> void:
	var size := Constants.GRID_SIZE
	
	# Find 3D world node
	_world_node = get_tree().current_scene.find_child("World", true, false)
	
	# 1. Generate static zone colour map
	_map_image = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var colors := {
		Constants.ZoneType.OPEN_CLEARING:   Color(0.28, 0.62, 0.22),
		Constants.ZoneType.DENSE_FOREST:    Color(0.08, 0.35, 0.12),
		Constants.ZoneType.RIVERBED:        Color(0.12, 0.42, 0.78),
		Constants.ZoneType.ROCKY_HIGHLANDS: Color(0.48, 0.48, 0.52),
		Constants.ZoneType.SWAMP:           Color(0.22, 0.25, 0.16),
		Constants.ZoneType.CURSED_THRONE:   Color(0.38, 0.12, 0.52),
		Constants.ZoneType.DROP_ZONE:       Color(0.68, 0.16, 0.16)
	}
	for y in range(size.y):
		for x in range(size.x):
			var pos := Vector2i(x, y)
			var zone := Constants.ZoneType.DENSE_FOREST
			if _world_node and _world_node.has_method("get_zone_at"):
				zone = _world_node.get_zone_at(pos)
			_map_image.set_pixel(pos.x, pos.y, colors.get(zone, Color.BLACK))
	
	_map_texture = ImageTexture.create_from_image(_map_image)
	if map_texture_rect:
		map_texture_rect.texture = _map_texture
	
	# 2. Fog of war (black = unexplored, semi = explored, transparent = visible)
	_fog_image = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	_fog_image.fill(Color(0, 0, 0, 1.0))
	_fog_texture = ImageTexture.create_from_image(_fog_image)
	if fog_texture_rect:
		fog_texture_rect.texture = _fog_texture

## Set the 3D player node to track
func set_player(player: Node3D) -> void:
	_player_ref = player

func _process(_delta: float) -> void:
	if not is_instance_valid(_player_ref):
		return
	if not _world_node or not _world_node.has_method("world_to_grid"):
		return
	
	# Convert 3D world position to grid coordinates
	var player_grid: Vector2i = _world_node.world_to_grid(_player_ref.global_position)
	
	_update_fog(player_grid)
	_update_player_marker(player_grid)

func _update_player_marker(player_grid: Vector2i) -> void:
	if not player_marker or not map_texture_rect:
		return
	var panel_size := map_texture_rect.size
	var marker_x := (float(player_grid.x) / Constants.GRID_SIZE.x) * panel_size.x
	var marker_y := (float(player_grid.y) / Constants.GRID_SIZE.y) * panel_size.y
	player_marker.position = Vector2(marker_x - 3.0, marker_y - 3.0)

func _update_fog(player_pos: Vector2i) -> void:
	var size := Constants.GRID_SIZE
	# Night = smaller vision radius (GDD §3 day/night)
	var radius := 15
	var gm = get_node_or_null("/root/GameManager")
	if gm:
		var day_t: float = gm.current_day_time
		if day_t > 0.70 or day_t < 0.10:
			radius = 8
	
	# Shift previously visible to explored tint
	for y in range(size.y):
		for x in range(size.x):
			var c := _fog_image.get_pixel(x, y)
			if c.a < 0.15:
				_fog_image.set_pixel(x, y, Color(0, 0, 0, 0.52))
	
	# Reveal around player
	for dy in range(-radius, radius + 1):
		for dx in range(-radius, radius + 1):
			var tp := player_pos + Vector2i(dx, dy)
			if tp.x >= 0 and tp.x < size.x and tp.y >= 0 and tp.y < size.y:
				if player_pos.distance_to(tp) <= radius:
					_fog_image.set_pixel(tp.x, tp.y, Color(0, 0, 0, 0.0))
	
	if _fog_texture:
		_fog_texture.update(_fog_image)
