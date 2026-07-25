extends RefCounted

const TileMeshFactory = preload("res://scenes/world/tile_mesh_factory.gd")
const PropFactory = preload("res://scenes/world/prop_factory.gd")

func generate(world_node: Node3D) -> void:
	var grid_size = Constants.GRID_SIZE
	var tile_dim = Constants.TILE_SIZE
	
	# Create parent nodes for organization
	var ground_container := Node3D.new()
	ground_container.name = "GroundTiles"
	world_node.add_child(ground_container)
	
	var props_container := Node3D.new()
	props_container.name = "Props"
	world_node.add_child(props_container)
	
	var center_grid = grid_size / 2
	
	# Generate 3D Grid Terrain
	for y in range(grid_size.y):
		for x in range(grid_size.x):
			var grid_pos := Vector2i(x, y)
			var zone = determine_zone(grid_pos, grid_size)
			
			# Convert grid coordinates to 3D world space (Center origin)
			var world_x = (x - center_grid.x) * tile_dim.x
			var world_z = (y - center_grid.y) * tile_dim.y
			var world_y = 0.0
			
			if zone == Constants.ZoneType.ROCKY_HIGHLANDS:
				world_y = 0.5 # Elevated terrain
			elif zone == Constants.ZoneType.CURSED_THRONE:
				world_y = 0.3
				
			# Create Tile Mesh
			var tile_mesh = TileMeshFactory.create_tile_mesh(tile_dim)
			var tile_inst = MeshInstance3D.new()
			tile_inst.mesh = tile_mesh
			tile_inst.material_override = TileMeshFactory.create_zone_material(zone)
			tile_inst.position = Vector3(world_x, world_y, world_z)
			ground_container.add_child(tile_inst)
			
			# Spawn Props based on Zone (Center has NO trees and NO stone per GDD §3)
			if zone != Constants.ZoneType.CURSED_THRONE and zone != Constants.ZoneType.RIVERBED and zone != Constants.ZoneType.DROP_ZONE:
				if randf() < 0.06: # 6% prop density
					var prop_node: Node3D = null
					if zone == Constants.ZoneType.DENSE_FOREST:
						prop_node = PropFactory.build_tree("pine" if randf() > 0.3 else "oak")
					elif zone == Constants.ZoneType.ROCKY_HIGHLANDS:
						prop_node = PropFactory.build_rock("cluster" if randf() > 0.4 else "boulder")
					elif zone == Constants.ZoneType.OPEN_CLEARING:
						var r = randf()
						if r < 0.4:
							prop_node = PropFactory.build_berry_bush()
						elif r < 0.7:
							prop_node = PropFactory.build_crate()
						else:
							prop_node = PropFactory.build_tree("oak")
					elif zone == Constants.ZoneType.SWAMP:
						prop_node = PropFactory.build_berry_bush()
						
					if prop_node:
						prop_node.position = Vector3(world_x, world_y, world_z)
						props_container.add_child(prop_node)

func determine_zone(pos: Vector2i, size: Vector2i) -> Constants.ZoneType:
	var center = size / 2
	
	# 1. Cursed Throne (Center 4x4)
	if abs(pos.x - center.x) <= 2 and abs(pos.y - center.y) <= 2:
		return Constants.ZoneType.CURSED_THRONE
		
	# 2. 8 Drop Zones (Map Edges)
	var margin := 8
	if (pos.x < margin or pos.x >= size.x - margin) and (pos.y < margin or pos.y >= size.y - margin):
		return Constants.ZoneType.DROP_ZONE
		
	# 3. Riverbed (East & West margins)
	if (pos.x >= 12 and pos.x <= 14) or (pos.x >= size.x - 15 and pos.x <= size.x - 13):
		return Constants.ZoneType.RIVERBED
		
	# 4. Rocky Highlands (NW & SE quadrants)
	if (pos.x < 45 and pos.y < 45) or (pos.x > size.x - 46 and pos.y > size.y - 46):
		return Constants.ZoneType.ROCKY_HIGHLANDS
		
	# 5. Swamp (NE quadrant)
	if pos.x > size.x - 50 and pos.y < 50:
		return Constants.ZoneType.SWAMP
		
	# 6. Open Clearings (Mid-map 4 regions)
	if (abs(pos.x - 60) <= 12 and abs(pos.y - 60) <= 12) or \
	   (abs(pos.x - 140) <= 12 and abs(pos.y - 60) <= 12) or \
	   (abs(pos.x - 60) <= 12 and abs(pos.y - 140) <= 12) or \
	   (abs(pos.x - 140) <= 12 and abs(pos.y - 140) <= 12):
		return Constants.ZoneType.OPEN_CLEARING
		
	# Default: Dense Forest
	return Constants.ZoneType.DENSE_FOREST
