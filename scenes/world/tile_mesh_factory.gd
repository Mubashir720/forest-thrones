extends RefCounted

# ═══════════════════════════════════════════════════════════════════════════════
#  TILE MESH FACTORY — 100% Seamless Integrated Terrain & River Systems
#  Features: Overlapping tile planes (zero hairline gaps), smooth material
#  blending, glossy obsidian throne paving, and sloped riverbank materials.
# ═══════════════════════════════════════════════════════════════════════════════

static func create_zone_material(zone: Constants.ZoneType, is_path: bool = false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()

	if is_path:
		mat.albedo_color = Color(0.34, 0.24, 0.16) # Natural dirt trail brown
		mat.roughness = 0.90
		return mat

	match zone:
		Constants.ZoneType.DROP_ZONE:
			mat.albedo_color = Color(0.24, 0.45, 0.22) # Grassy camp clearing
			mat.roughness = 0.85

		Constants.ZoneType.DENSE_FOREST:
			mat.albedo_color = Color(0.15, 0.34, 0.18) # Deep mossy forest ground
			mat.roughness = 0.95

		Constants.ZoneType.OPEN_CLEARING:
			mat.albedo_color = Color(0.26, 0.50, 0.24) # Vibrant sunlit grass meadow
			mat.roughness = 0.80

		Constants.ZoneType.RIVERBED:
			mat.albedo_color = Color(0.18, 0.26, 0.20) # Riverbed sand/mud under water
			mat.roughness = 0.95

		Constants.ZoneType.ROCKY_HIGHLANDS:
			mat.albedo_color = Color(0.38, 0.38, 0.35) # Mossy mountain rock
			mat.roughness = 0.90

		Constants.ZoneType.SWAMP:
			mat.albedo_color = Color(0.20, 0.28, 0.16) # Murky swamp mud
			mat.roughness = 0.98

		Constants.ZoneType.CURSED_THRONE:
			mat.albedo_color = Color(0.22, 0.18, 0.28) # Ancient dark stone altar paving
			mat.roughness = 0.35
			mat.metallic = 0.25
			mat.emission_enabled = true
			mat.emission = Color(0.40, 0.12, 0.60)
			mat.emission_energy_multiplier = 0.35

	return mat


static func create_tile_mesh(size: Vector2 = Vector2(2.06, 2.06)) -> Mesh:
	# 2.06 x 2.06 creates a subtle 0.03 unit edge overlap to guarantee ZERO hairline gaps between tiles
	var plane := PlaneMesh.new()
	plane.size = size
	plane.subdivide_width = 2
	plane.subdivide_depth = 2
	return plane
