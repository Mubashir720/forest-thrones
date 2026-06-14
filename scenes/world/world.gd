extends Node2D

@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var object_layer: TileMapLayer = $ObjectLayer
@onready var canopy_layer: TileMapLayer = $CanopyLayer

# Grids stored for fast lookup
var _zone_grid: Dictionary = {} # Vector2i -> Constants.ZoneType
var _walkable_grid: Dictionary = {} # Vector2i -> bool
var _elevation_grid: Dictionary = {} # Vector2i -> int
var _movement_modifier_grid: Dictionary = {} # Vector2i -> float

var astar: AStarGrid2D = null

func _ready() -> void:
	# Setup generation
	var map_gen = load("res://scripts/data/map_generator.gd").new()
	map_gen.generate(self)
	
	# Initialize AStar Pathfinding
	_init_astar()

func _init_astar() -> void:
	astar = AStarGrid2D.new()
	astar.region = Rect2i(0, 0, Constants.GRID_SIZE.x, Constants.GRID_SIZE.y)
	astar.cell_size = Vector2(1, 1)
	astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	astar.update()
	
	# Mark solid blocks
	for y in range(Constants.GRID_SIZE.y):
		for x in range(Constants.GRID_SIZE.x):
			var cell = Vector2i(x, y)
			if not is_walkable(cell):
				astar.set_point_solid(cell, true)
	print("AStarGrid2D initialized. Bounds: ", Constants.GRID_SIZE)

func get_grid_path(from_grid: Vector2i, to_grid: Vector2i) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	if not astar:
		return path
		
	# Clamp grid positions inside bounds
	var bound_rect = Rect2i(0, 0, Constants.GRID_SIZE.x, Constants.GRID_SIZE.y)
	if not bound_rect.has_point(from_grid) or not bound_rect.has_point(to_grid):
		return path
		
	var points = astar.get_id_path(from_grid, to_grid)
	for p in points:
		path.append(Vector2i(p.x, p.y))
	return path

func register_cell(grid_pos: Vector2i, zone: Constants.ZoneType, walkable: bool, elevation: int, speed_modifier: float) -> void:
	_zone_grid[grid_pos] = zone
	_walkable_grid[grid_pos] = walkable
	_elevation_grid[grid_pos] = elevation
	_movement_modifier_grid[grid_pos] = speed_modifier

func get_zone_at(grid_pos: Vector2i) -> Constants.ZoneType:
	return _zone_grid.get(grid_pos, Constants.ZoneType.DENSE_FOREST)

func set_walkable(grid_pos: Vector2i, walkable: bool) -> void:
	_walkable_grid[grid_pos] = walkable
	if astar:
		# AStar solid = not walkable
		astar.set_point_solid(grid_pos, not walkable)

func is_walkable(grid_pos: Vector2i) -> bool:
	# Check bounds first
	if grid_pos.x < 0 or grid_pos.x >= Constants.GRID_SIZE.x or grid_pos.y < 0 or grid_pos.y >= Constants.GRID_SIZE.y:
		return false
	return _walkable_grid.get(grid_pos, false)

func get_elevation_at(grid_pos: Vector2i) -> int:
	return _elevation_grid.get(grid_pos, 0)

func get_movement_modifier(grid_pos: Vector2i) -> float:
	return _movement_modifier_grid.get(grid_pos, 1.0)

func grid_to_world(grid_pos: Vector2i) -> Vector2:
	return ground_layer.map_to_local(grid_pos)

func world_to_grid(world_pos: Vector2) -> Vector2i:
	return ground_layer.local_to_map(world_pos)
