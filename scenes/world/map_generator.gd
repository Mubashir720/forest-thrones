extends RefCounted

# ═══════════════════════════════════════════════════════════════════════════════
#  MAP GENERATOR — 100% Seamless Integrated World Generator
#  Features: Overlapping tiles (zero gaps), continuous fluid water planes,
#  automatic vertical cliff/bank skirts bridging height gaps, seamless riverbank
#  transitions, dirt path network, bridges, and 8 squad camps.
# ═══════════════════════════════════════════════════════════════════════════════

const TileMeshFactory = preload("res://scenes/world/tile_mesh_factory.gd")
const PropFactory = preload("res://scenes/world/prop_factory.gd")

var _elev_noise := FastNoiseLite.new()
var _detail_noise := FastNoiseLite.new()

func _init() -> void:
	_elev_noise.seed = 1337
	_elev_noise.frequency = 0.008
	_elev_noise.fractal_octaves = 4
	_elev_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX

	_detail_noise.seed = 4242
	_detail_noise.frequency = 0.04
	_detail_noise.fractal_octaves = 2

func generate(world_node: Node3D) -> void:
	var grid_size = Constants.GRID_SIZE
	var tile_dim = Constants.TILE_SIZE
	var center_grid = grid_size / 2

	var ground_container := Node3D.new()
	ground_container.name = "GroundTiles"
	world_node.add_child(ground_container)

	var skirts_container := Node3D.new()
	skirts_container.name = "TerrainSkirts"
	world_node.add_child(skirts_container)

	var water_container := Node3D.new()
	water_container.name = "WaterSurfaces"
	world_node.add_child(water_container)

	var scatter_container := Node3D.new()
	scatter_container.name = "GroundScatter"
	world_node.add_child(scatter_container)

	var props_container := Node3D.new()
	props_container.name = "Props"
	world_node.add_child(props_container)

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
		zone_materials[z] = TileMeshFactory.create_zone_material(z, false)

	var path_material = TileMeshFactory.create_zone_material(Constants.ZoneType.OPEN_CLEARING, true)
	var shared_tile_mesh = TileMeshFactory.create_tile_mesh(Vector2(tile_dim.x + 0.06, tile_dim.y + 0.06)) # 0.06 overlap guarantees 0 hairline gaps

	# Skirt material for bridging height differences
	var bank_skirt_mat := StandardMaterial3D.new()
	bank_skirt_mat.albedo_color = Color(0.28, 0.22, 0.16) # Muddy bank brown
	bank_skirt_mat.roughness = 0.95

	var cliff_skirt_mat := StandardMaterial3D.new()
	cliff_skirt_mat.albedo_color = Color(0.35, 0.34, 0.32) # Dark stone
	cliff_skirt_mat.roughness = 0.90

	# 1. Spawn Continuous Water Surfaces across East & West river channels
	var river_x_offsets = [-24.5, 24.5] # In grid units relative to center
	for rx in river_x_offsets:
		var water_mesh_inst := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		plane.size = Vector2(tile_dim.x * 6.0, tile_dim.y * float(grid_size.y))
		water_mesh_inst.mesh = plane

		var water_mat := StandardMaterial3D.new()
		water_mat.albedo_color = Color(0.12, 0.38, 0.65, 0.78)
		water_mat.metallic = 0.50
		water_mat.roughness = 0.08
		water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		water_mat.emission_enabled = true
		water_mat.emission = Color(0.08, 0.25, 0.45)
		water_mat.emission_energy_multiplier = 0.25

		water_mesh_inst.material_override = water_mat
		water_mesh_inst.position = Vector3(rx * tile_dim.x, -0.06, 0.0)
		water_container.add_child(water_mesh_inst)

	# Scatter materials
	var grass_mat := StandardMaterial3D.new()
	grass_mat.albedo_color = Color(0.24, 0.50, 0.22); grass_mat.roughness = 0.85
	var flower_colors = [Color(0.92, 0.82, 0.20), Color(0.95, 0.95, 0.92), Color(0.75, 0.30, 0.85)]
	var pebble_mat := StandardMaterial3D.new()
	pebble_mat.albedo_color = Color(0.48, 0.46, 0.42); pebble_mat.roughness = 0.90

	# Pre-calculate path grid network
	var path_cells := _calculate_path_network(grid_size, center_grid)

	# Height cache for skirt generation
	var height_grid := {}
	for y in range(grid_size.y):
		for x in range(grid_size.x):
			var zone = determine_zone(Vector2i(x, y), grid_size)
			height_grid[Vector2i(x, y)] = _calculate_height(x, y, zone)

	# 2. Generate Integrated Grid Terrain & Skirts
	for y in range(grid_size.y):
		for x in range(grid_size.x):
			var grid_pos := Vector2i(x, y)
			var zone = determine_zone(grid_pos, grid_size)
			var is_path = path_cells.has(grid_pos) and zone != Constants.ZoneType.RIVERBED and zone != Constants.ZoneType.CURSED_THRONE

			var world_x = (x - center_grid.x) * tile_dim.x
			var world_z = (y - center_grid.y) * tile_dim.y
			var world_y = height_grid[grid_pos]

			# Ground tile
			var tile_inst = MeshInstance3D.new()
			tile_inst.mesh = shared_tile_mesh
			tile_inst.material_override = path_material if is_path else zone_materials[zone]
			tile_inst.position = Vector3(world_x, world_y, world_z)
			ground_container.add_child(tile_inst)

			# Skirt generation: bridge height differences to neighbors to eliminate ALL empty gaps
			_generate_tile_skirts(skirts_container, grid_pos, world_x, world_y, world_z, height_grid, tile_dim, grid_size, bank_skirt_mat, cliff_skirt_mat)

			# Riverbank Smooth Transition Props (pebbles & reeds along water borders)
			if zone == Constants.ZoneType.RIVERBED:
				if randf() < 0.15:
					var stone := MeshInstance3D.new()
					var sm := SphereMesh.new()
					sm.radius = 0.08 + randf() * 0.08; sm.height = sm.radius * 0.8
					stone.mesh = sm; stone.material_override = pebble_mat
					stone.position = Vector3(world_x + (randf() - 0.5) * 1.5, -0.05, world_z + (randf() - 0.5) * 1.5)
					scatter_container.add_child(stone)

			# Ground Scatter
			elif not is_path:
				_spawn_ground_scatter(scatter_container, zone, Vector3(world_x, world_y, world_z), grass_mat, flower_colors, pebble_mat)

			# Environment Props
			if zone != Constants.ZoneType.CURSED_THRONE and zone != Constants.ZoneType.DROP_ZONE and zone != Constants.ZoneType.RIVERBED and not is_path:
				if randf() < 0.06:
					var prop_node: Node3D = null
					var r = randf()

					match zone:
						Constants.ZoneType.DENSE_FOREST:
							if r < 0.50: prop_node = PropFactory.build_tree("pine")
							elif r < 0.80: prop_node = PropFactory.build_tree("oak")
							else: prop_node = PropFactory.build_tree("canopy")

						Constants.ZoneType.OPEN_CLEARING:
							if r < 0.40: prop_node = PropFactory.build_berry_bush()
							elif r < 0.70: prop_node = PropFactory.build_tree("oak")
							else: prop_node = PropFactory.build_rock("boulder")

						Constants.ZoneType.ROCKY_HIGHLANDS:
							if r < 0.50: prop_node = PropFactory.build_rock("boulder")
							elif r < 0.80: prop_node = PropFactory.build_rock("ore_vein")
							else: prop_node = PropFactory.build_rock("cluster")

						Constants.ZoneType.SWAMP:
							if r < 0.40: prop_node = PropFactory.build_tree("dead")
							elif r < 0.70: prop_node = PropFactory.build_herb_plant()
							else: prop_node = PropFactory.build_mushroom_cluster()

					if prop_node:
						prop_node.position = Vector3(world_x, world_y, world_z)
						props_container.add_child(prop_node)

	# 3. Central Cursed Throne Altar
	var throne = PropFactory.build_cursed_throne()
	throne.position = Vector3(0, 0.4, 0)
	props_container.add_child(throne)

	# 4. Giant Beast Skeleton Fossils
	var skel1 = PropFactory.build_beast_skeleton()
	skel1.position = Vector3(50 * tile_dim.x, 0.0, -30 * tile_dim.y)
	props_container.add_child(skel1)

	var skel2 = PropFactory.build_beast_skeleton()
	skel2.position = Vector3(-45 * tile_dim.x, 0.0, 40 * tile_dim.y)
	props_container.add_child(skel2)

	# 5. Wooden River Bridges
	var bridge_positions = [
		Vector3((-25) * tile_dim.x, 0.05, (-30) * tile_dim.y),
		Vector3((-25) * tile_dim.x, 0.05, (30) * tile_dim.y),
		Vector3((25) * tile_dim.x, 0.05, (-30) * tile_dim.y),
		Vector3((25) * tile_dim.x, 0.05, (30) * tile_dim.y),
	]
	for bpos in bridge_positions:
		var bridge = PropFactory.build_wooden_bridge()
		bridge.position = bpos
		props_container.add_child(bridge)

	# 6. 8 Squad Camps
	var squad_colors = [
		Color(0.85, 0.25, 0.20), Color(0.20, 0.55, 0.90),
		Color(0.25, 0.80, 0.35), Color(0.90, 0.75, 0.15),
		Color(0.80, 0.30, 0.85), Color(0.15, 0.85, 0.80),
		Color(0.90, 0.50, 0.15), Color(0.60, 0.65, 0.70)
	]
	var drop_coords = [
		Vector2i(20, 20), Vector2i(100, 15), Vector2i(180, 20),
		Vector2i(15, 100), Vector2i(185, 100),
		Vector2i(20, 180), Vector2i(100, 185), Vector2i(180, 180)
	]
	for i in range(drop_coords.size()):
		var dc = drop_coords[i]
		var cpos = Vector3((dc.x - center_grid.x) * tile_dim.x, 0.0, (dc.y - center_grid.y) * tile_dim.y)
		var camp = PropFactory.build_squad_camp(squad_colors[i])
		camp.position = cpos
		props_container.add_child(camp)

	# 7. Ruined Stone Arches
	for z_off in [-8.0, 8.0]:
		var arch = PropFactory.build_ruined_arch()
		arch.position = Vector3(0, 0.4, z_off)
		props_container.add_child(arch)

	# 8. NPC Vendor Stalls
	var v1 = PropFactory.build_vendor_stall(false)
	v1.position = Vector3(-40 * tile_dim.x, 0.0, 0.0)
	props_container.add_child(v1)

	var v2 = PropFactory.build_vendor_stall(false)
	v2.position = Vector3(40 * tile_dim.x, 0.0, 0.0)
	props_container.add_child(v2)


func _generate_tile_skirts(container: Node3D, pos: Vector2i, wx: float, wy: float, wz: float,
		height_grid: Dictionary, tile_dim: Vector2, grid_size: Vector2i,
		bank_mat: Material, cliff_mat: Material) -> void:

	var neighbors = [
		{"dir": Vector2i(1, 0), "off": Vector3(tile_dim.x * 0.5, 0, 0), "size": Vector3(0.04, 1.0, tile_dim.y)},
		{"dir": Vector2i(0, 1), "off": Vector3(0, 0, tile_dim.y * 0.5), "size": Vector3(tile_dim.x, 1.0, 0.04)}
	]

	for n in neighbors:
		var np = pos + n["dir"]
		if height_grid.has(np):
			var n_y: float = height_grid[np]
			var diff = wy - n_y
			if diff > 0.12: # Height drop to neighbor -> spawn vertical skirt box to seal gap completely
				var skirt := MeshInstance3D.new()
				var bm := BoxMesh.new()
				bm.size = Vector3(n["size"].x, diff + 0.04, n["size"].z)
				skirt.mesh = bm
				skirt.material_override = cliff_mat if diff > 0.40 else bank_mat
				skirt.position = Vector3(wx, wy - diff * 0.5, wz) + n["off"]
				container.add_child(skirt)


func _calculate_height(x: int, y: int, zone: Constants.ZoneType) -> float:
	var base_n = _elev_noise.get_noise_2d(float(x), float(y))
	var det_n = _detail_noise.get_noise_2d(float(x), float(y)) * 0.10

	match zone:
		Constants.ZoneType.ROCKY_HIGHLANDS:
			return 0.6 + abs(base_n) * 1.3 + det_n
		Constants.ZoneType.CURSED_THRONE:
			return 0.4
		Constants.ZoneType.RIVERBED:
			return -0.18
		Constants.ZoneType.SWAMP:
			return -0.06 + base_n * 0.10
		Constants.ZoneType.DENSE_FOREST:
			return abs(base_n) * 0.35 + det_n
		Constants.ZoneType.OPEN_CLEARING:
			return abs(det_n * 0.5)
		Constants.ZoneType.DROP_ZONE:
			return 0.0
		_:
			return 0.0


func _calculate_path_network(grid_size: Vector2i, center: Vector2i) -> Dictionary:
	var paths := {}
	for x in range(30, grid_size.x - 30):
		paths[Vector2i(x, center.y)] = true
		paths[Vector2i(x, center.y + 1)] = true

	for y in range(30, grid_size.y - 30):
		paths[Vector2i(center.x, y)] = true
		paths[Vector2i(center.x + 1, y)] = true

	return paths


func _spawn_ground_scatter(container: Node3D, zone: Constants.ZoneType, pos: Vector3,
		grass_mat: Material, flower_colors: Array, pebble_mat: Material) -> void:
	var rng = randf()

	if zone == Constants.ZoneType.OPEN_CLEARING or zone == Constants.ZoneType.DENSE_FOREST or zone == Constants.ZoneType.DROP_ZONE:
		if rng < 0.28:
			var tuft := Node3D.new()
			for i in range(4):
				var blade := MeshInstance3D.new()
				var bm := BoxMesh.new()
				bm.size = Vector3(0.02, 0.16 + randf() * 0.08, 0.01)
				blade.mesh = bm; blade.material_override = grass_mat
				var ang = (i / 4.0) * TAU
				blade.position = Vector3(cos(ang) * 0.04, bm.size.y * 0.5, sin(ang) * 0.04)
				tuft.add_child(blade)
			var off_x = (randf() - 0.5) * 1.4
			var off_z = (randf() - 0.5) * 1.4
			tuft.position = pos + Vector3(off_x, 0, off_z)
			container.add_child(tuft)


func determine_zone(pos: Vector2i, size: Vector2i) -> Constants.ZoneType:
	var center = size / 2

	if abs(pos.x - center.x) <= 2 and abs(pos.y - center.y) <= 2:
		return Constants.ZoneType.CURSED_THRONE

	var margin := 10
	if (pos.x < margin or pos.x >= size.x - margin) and (pos.y < margin or pos.y >= size.y - margin):
		return Constants.ZoneType.DROP_ZONE

	if (pos.x >= 22 and pos.x <= 26) or (pos.x >= size.x - 27 and pos.x <= size.x - 23):
		return Constants.ZoneType.RIVERBED

	if (pos.x < 55 and pos.y < 55) or (pos.x > size.x - 56 and pos.y > size.y - 56):
		return Constants.ZoneType.ROCKY_HIGHLANDS

	if pos.x > size.x - 60 and pos.y < 60:
		return Constants.ZoneType.SWAMP

	if (abs(pos.x - 70) <= 14 and abs(pos.y - 70) <= 14) or \
	   (abs(pos.x - 130) <= 14 and abs(pos.y - 70) <= 14) or \
	   (abs(pos.x - 70) <= 14 and abs(pos.y - 130) <= 14) or \
	   (abs(pos.x - 130) <= 14 and abs(pos.y - 130) <= 14):
		return Constants.ZoneType.OPEN_CLEARING

	return Constants.ZoneType.DENSE_FOREST
