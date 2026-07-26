extends RefCounted

# ═══════════════════════════════════════════════════════════════════════════════
#  MAP GENERATOR — Seamless Integrated 200x200 World Generator
#  Features: Multi-octave Simplex noise elevation, organic biome blending,
#  lush ground scatter (3D grass, flowers, gravel), flowing river channels,
#  8 squad drop zones, and landmark placement.
# ═══════════════════════════════════════════════════════════════════════════════

const TileMeshFactory = preload("res://scenes/world/tile_mesh_factory.gd")
const PropFactory = preload("res://scenes/world/prop_factory.gd")

var _elev_noise := FastNoiseLite.new()
var _detail_noise := FastNoiseLite.new()
var _biome_noise := FastNoiseLite.new()

func _init() -> void:
	_elev_noise.seed = 1337
	_elev_noise.frequency = 0.008
	_elev_noise.fractal_octaves = 4
	_elev_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX

	_detail_noise.seed = 4242
	_detail_noise.frequency = 0.04
	_detail_noise.fractal_octaves = 2

	_biome_noise.seed = 9999
	_biome_noise.frequency = 0.012

func generate(world_node: Node3D) -> void:
	var grid_size = Constants.GRID_SIZE
	var tile_dim = Constants.TILE_SIZE

	var ground_container := Node3D.new()
	ground_container.name = "GroundTiles"
	world_node.add_child(ground_container)

	var scatter_container := Node3D.new()
	scatter_container.name = "GroundScatter"
	world_node.add_child(scatter_container)

	var props_container := Node3D.new()
	props_container.name = "Props"
	world_node.add_child(props_container)

	var center_grid = grid_size / 2

	# Pre-create shared materials per zone
	var zone_materials := {}
	for z in [
		Constants.ZoneType.DROP_ZONE,
		Constants.ZoneType.DENSE_FOREST,
		Constants.ZoneType.OPEN_CLEARING,
		Constants.ZoneType.RIVERBED,
		Constants.ZoneType.ROCKY_HIGHLANDS,
		Constants.ZoneType.SWAMP,
		Constants.ZoneType.CURSED_THRONE
	]:
		zone_materials[z] = TileMeshFactory.create_zone_material(z)

	var shared_tile_mesh = TileMeshFactory.create_tile_mesh(tile_dim)

	# Shared materials for ground scatter
	var grass_mat := StandardMaterial3D.new()
	grass_mat.albedo_color = Color(0.25, 0.55, 0.22)
	grass_mat.roughness = 0.85

	var flower_colors = [
		Color(0.92, 0.82, 0.20), # Yellow
		Color(0.95, 0.95, 0.92), # White
		Color(0.75, 0.30, 0.85), # Purple
		Color(0.90, 0.35, 0.25), # Red
	]

	var pebble_mat := StandardMaterial3D.new()
	pebble_mat.albedo_color = Color(0.48, 0.46, 0.42)
	pebble_mat.roughness = 0.90

	# 1. Generate Seamless Grid Terrain
	for y in range(grid_size.y):
		for x in range(grid_size.x):
			var grid_pos := Vector2i(x, y)
			var zone = determine_zone(grid_pos, grid_size)

			# Convert grid coordinates to 3D world space (Center origin)
			var world_x = (x - center_grid.x) * tile_dim.x
			var world_z = (y - center_grid.y) * tile_dim.y

			# Seamless height calculation with smooth elevation curves
			var world_y = _calculate_height(x, y, zone, center_grid)

			# Instantiate ground tile
			var tile_inst = MeshInstance3D.new()
			tile_inst.mesh = shared_tile_mesh
			tile_inst.material_override = zone_materials[zone]
			tile_inst.position = Vector3(world_x, world_y, world_z)
			ground_container.add_child(tile_inst)

			# 2. Add Ground Scatter (3D grass tufts, flowers, gravel) for seamless atmosphere
			_spawn_ground_scatter(scatter_container, zone, Vector3(world_x, world_y, world_z), grass_mat, flower_colors, pebble_mat)

			# 3. Spawn Props & Landmarks based on Zone
			if zone == Constants.ZoneType.CURSED_THRONE:
				if x == center_grid.x and y == center_grid.y:
					var throne = PropFactory.build_cursed_throne()
					throne.position = Vector3(world_x, world_y, world_z)
					props_container.add_child(throne)

			elif zone != Constants.ZoneType.DROP_ZONE and zone != Constants.ZoneType.RIVERBED:
				if randf() < 0.06: # 6% prop density
					var prop_node: Node3D = null
					var r = randf()

					match zone:
						Constants.ZoneType.DENSE_FOREST:
							if r < 0.55: prop_node = PropFactory.build_tree("pine")
							elif r < 0.85: prop_node = PropFactory.build_tree("oak")
							else: prop_node = PropFactory.build_rock("boulder")

						Constants.ZoneType.OPEN_CLEARING:
							if r < 0.40: prop_node = PropFactory.build_berry_bush()
							elif r < 0.70: prop_node = PropFactory.build_tree("oak")
							elif r < 0.85: prop_node = PropFactory.build_crate()
							else: prop_node = PropFactory.build_rock("cluster")

						Constants.ZoneType.ROCKY_HIGHLANDS:
							if r < 0.45: prop_node = PropFactory.build_rock("boulder")
							elif r < 0.75: prop_node = PropFactory.build_rock("ore_vein")
							else: prop_node = PropFactory.build_rock("cluster")

						Constants.ZoneType.SWAMP:
							if r < 0.35: prop_node = PropFactory.build_tree("dead")
							elif r < 0.60: prop_node = PropFactory.build_herb_plant()
							elif r < 0.85: prop_node = PropFactory.build_mushroom_cluster()
							else: prop_node = PropFactory.build_fallen_log()

					if prop_node:
						prop_node.position = Vector3(world_x, world_y, world_z)
						props_container.add_child(prop_node)

	# Spawn 2 NPC Vendor Stalls (mid-map locations per GDD §3)
	var vendor1 = PropFactory.build_vendor_stall(false)
	vendor1.position = Vector3((-40) * tile_dim.x, 0.0, 0.0)
	props_container.add_child(vendor1)

	var vendor2 = PropFactory.build_vendor_stall(false)
	vendor2.position = Vector3((40) * tile_dim.x, 0.0, 0.0)
	props_container.add_child(vendor2)


func _calculate_height(x: int, y: int, zone: Constants.ZoneType, center: Vector2i) -> float:
	var base_n = _elev_noise.get_noise_2d(float(x), float(y))
	var det_n = _detail_noise.get_noise_2d(float(x), float(y)) * 0.12

	match zone:
		Constants.ZoneType.ROCKY_HIGHLANDS:
			return 0.5 + abs(base_n) * 1.4 + det_n
		Constants.ZoneType.CURSED_THRONE:
			return 0.4
		Constants.ZoneType.RIVERBED:
			return -0.18 + det_n * 0.5
		Constants.ZoneType.SWAMP:
			return -0.06 + base_n * 0.12
		Constants.ZoneType.DENSE_FOREST:
			return abs(base_n) * 0.38 + det_n
		Constants.ZoneType.OPEN_CLEARING:
			return abs(det_n * 0.5)
		Constants.ZoneType.DROP_ZONE:
			return 0.0
		_:
			return 0.0


func _spawn_ground_scatter(container: Node3D, zone: Constants.ZoneType, pos: Vector3,
		grass_mat: Material, flower_colors: Array, pebble_mat: Material) -> void:
	var rng = randf()

	if zone == Constants.ZoneType.OPEN_CLEARING or zone == Constants.ZoneType.DENSE_FOREST:
		if rng < 0.25: # Grass tuft
			var tuft := Node3D.new()
			for i in range(4):
				var blade := MeshInstance3D.new()
				var bm := BoxMesh.new()
				bm.size = Vector3(0.02, 0.16 + randf() * 0.08, 0.01)
				blade.mesh = bm; blade.material_override = grass_mat
				var ang = (i / 4.0) * TAU
				blade.position = Vector3(cos(ang) * 0.04, bm.size.y * 0.5, sin(ang) * 0.04)
				blade.rotation.z = deg_to_rad(-10.0 + randf() * 20.0)
				tuft.add_child(blade)
			var off_x = (randf() - 0.5) * 1.4
			var off_z = (randf() - 0.5) * 1.4
			tuft.position = pos + Vector3(off_x, 0, off_z)
			container.add_child(tuft)

		elif rng < 0.32 and zone == Constants.ZoneType.OPEN_CLEARING: # Wildflower
			var flower := MeshInstance3D.new()
			var fm := SphereMesh.new()
			fm.radius = 0.035; fm.height = 0.04
			flower.mesh = fm
			var fmat := StandardMaterial3D.new()
			fmat.albedo_color = flower_colors[randi() % flower_colors.size()]
			flower.material_override = fmat
			var off_x = (randf() - 0.5) * 1.4
			var off_z = (randf() - 0.5) * 1.4
			flower.position = pos + Vector3(off_x, 0.08, off_z)
			container.add_child(flower)

	elif zone == Constants.ZoneType.ROCKY_HIGHLANDS:
		if rng < 0.20: # Pebble / gravel
			var pebble := MeshInstance3D.new()
			var pm := SphereMesh.new()
			pm.radius = 0.04 + randf() * 0.04; pm.height = pm.radius * 1.4
			pebble.mesh = pm; pebble.material_override = pebble_mat
			var off_x = (randf() - 0.5) * 1.4
			var off_z = (randf() - 0.5) * 1.4
			pebble.position = pos + Vector3(off_x, pm.radius * 0.5, off_z)
			container.add_child(pebble)


func determine_zone(pos: Vector2i, size: Vector2i) -> Constants.ZoneType:
	var center = size / 2

	# 1. Cursed Throne (Center 5x5)
	if abs(pos.x - center.x) <= 2 and abs(pos.y - center.y) <= 2:
		return Constants.ZoneType.CURSED_THRONE

	# 2. 8 Drop Zones (Map Edges / Corners — 14x14 area)
	var margin := 10
	if (pos.x < margin or pos.x >= size.x - margin) and (pos.y < margin or pos.y >= size.y - margin):
		return Constants.ZoneType.DROP_ZONE

	# 3. Riverbed (East & West margins)
	if (pos.x >= 22 and pos.x <= 26) or (pos.x >= size.x - 27 and pos.x <= size.x - 23):
		return Constants.ZoneType.RIVERBED

	# 4. Rocky Highlands (NW & SE quadrants)
	if (pos.x < 55 and pos.y < 55) or (pos.x > size.x - 56 and pos.y > size.y - 56):
		return Constants.ZoneType.ROCKY_HIGHLANDS

	# 5. Swamp (NE quadrant)
	if pos.x > size.x - 60 and pos.y < 60:
		return Constants.ZoneType.SWAMP

	# 6. Open Clearings (Mid-map 4 regions)
	if (abs(pos.x - 70) <= 14 and abs(pos.y - 70) <= 14) or \
	   (abs(pos.x - 130) <= 14 and abs(pos.y - 70) <= 14) or \
	   (abs(pos.x - 70) <= 14 and abs(pos.y - 130) <= 14) or \
	   (abs(pos.x - 130) <= 14 and abs(pos.y - 130) <= 14):
		return Constants.ZoneType.OPEN_CLEARING

	# Default: Dense Forest
	return Constants.ZoneType.DENSE_FOREST
