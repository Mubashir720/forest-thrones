extends RefCounted

static func create_zone_material(zone: Constants.ZoneType) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.roughness = 0.85
	
	match zone:
		Constants.ZoneType.DROP_ZONE:
			mat.albedo_color = Color(0.38, 0.16, 0.16) # Scorched crimson-brown
			mat.roughness = 0.90
		Constants.ZoneType.DENSE_FOREST:
			mat.albedo_color = Color(0.12, 0.32, 0.15) # Dark forest green (matching HTML: #2a5c3c)
			mat.roughness = 0.95
		Constants.ZoneType.OPEN_CLEARING:
			mat.albedo_color = Color(0.24, 0.48, 0.22) # Vibrant grass green
			mat.roughness = 0.80
		Constants.ZoneType.RIVERBED:
			mat.albedo_color = Color(0.15, 0.42, 0.72) # Deep river teal-blue
			mat.roughness = 0.20
			mat.metallic = 0.40
		Constants.ZoneType.ROCKY_HIGHLANDS:
			mat.albedo_color = Color(0.42, 0.42, 0.45) # Mountain rock grey (matching HTML: #63635b)
			mat.roughness = 0.90
		Constants.ZoneType.SWAMP:
			mat.albedo_color = Color(0.20, 0.25, 0.16) # Muddy swamp green
			mat.roughness = 1.0
		Constants.ZoneType.CURSED_THRONE:
			mat.albedo_color = Color(0.28, 0.10, 0.38) # Dark purple obsidian
			mat.emission_enabled = true
			mat.emission = Color(0.45, 0.12, 0.65)
			mat.emission_energy_multiplier = 0.25
			
	return mat

static func create_tile_mesh(size: Vector2 = Vector2(2.0, 2.0)) -> Mesh:
	var plane := PlaneMesh.new()
	plane.size = size
	plane.subdivide_width = 1
	plane.subdivide_depth = 1
	return plane
