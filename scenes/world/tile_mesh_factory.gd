extends RefCounted

# ═══════════════════════════════════════════════════════════════════════════════
#  TILE MESH FACTORY — Production-Quality Terrain Tile Meshes & Materials
# ═══════════════════════════════════════════════════════════════════════════════

static func create_zone_material(zone: Constants.ZoneType) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()

	match zone:
		Constants.ZoneType.DROP_ZONE:
			mat.albedo_color = Color(0.32, 0.14, 0.14) # Scorched earth crimson-brown
			mat.roughness = 0.90

		Constants.ZoneType.DENSE_FOREST:
			mat.albedo_color = Color(0.12, 0.30, 0.14) # Deep forest floor green
			mat.roughness = 0.95

		Constants.ZoneType.OPEN_CLEARING:
			mat.albedo_color = Color(0.28, 0.52, 0.24) # Vibrant sunlit grass
			mat.roughness = 0.78

		Constants.ZoneType.RIVERBED:
			mat.albedo_color = Color(0.12, 0.38, 0.62, 0.85) # Reflective river water
			mat.roughness = 0.08
			mat.metallic = 0.50
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

		Constants.ZoneType.ROCKY_HIGHLANDS:
			mat.albedo_color = Color(0.48, 0.46, 0.42) # Mountain rock grey
			mat.roughness = 0.92

		Constants.ZoneType.SWAMP:
			mat.albedo_color = Color(0.18, 0.22, 0.14) # Murky swamp green-brown
			mat.roughness = 1.0

		Constants.ZoneType.CURSED_THRONE:
			mat.albedo_color = Color(0.18, 0.08, 0.28) # Glossy dark purple obsidian
			mat.roughness = 0.25
			mat.metallic = 0.35
			mat.emission_enabled = true
			mat.emission = Color(0.45, 0.12, 0.65)
			mat.emission_energy_multiplier = 0.4

	return mat


static func create_tile_mesh(size: Vector2 = Vector2(2.0, 2.0)) -> Mesh:
	var plane := PlaneMesh.new()
	plane.size = size
	plane.subdivide_width = 2
	plane.subdivide_depth = 2
	return plane
