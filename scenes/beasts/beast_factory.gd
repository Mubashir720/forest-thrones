extends RefCounted

static func build_beast(beast_type: String = "wolf", is_evolved: bool = false) -> Node3D:
	var group := Node3D.new()
	group.name = "Beast_" + beast_type
	
	var body_mat := StandardMaterial3D.new()
	body_mat.roughness = 0.90
	
	match beast_type:
		"wolf", "dire_wolf":
			# 3D Geometric Wolf (GDD §11 & Plan specs)
			body_mat.albedo_color = Color(0.28, 0.28, 0.26) if is_evolved else Color(0.42, 0.36, 0.29)
			if is_evolved:
				body_mat.emission_enabled = true
				body_mat.emission = Color(0.6, 0.1, 0.1)
				body_mat.emission_energy_multiplier = 0.3
				
			var body := MeshInstance3D.new()
			var bbox := BoxMesh.new()
			var scale_factor = 1.3 if is_evolved else 1.0
			bbox.size = Vector3(0.5 * scale_factor, 0.5 * scale_factor, 1.2 * scale_factor)
			body.mesh = bbox
			body.material_override = body_mat
			body.position.y = 0.45 * scale_factor
			body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			group.add_child(body)
			
			var head := MeshInstance3D.new()
			var hbox := BoxMesh.new()
			hbox.size = Vector3(0.35 * scale_factor, 0.30 * scale_factor, 0.40 * scale_factor)
			head.mesh = hbox
			head.material_override = body_mat
			head.position = Vector3(0, 0.60 * scale_factor, 0.55 * scale_factor)
			group.add_child(head)
			
			# Amber/Red Eyes
			var eye_mat := StandardMaterial3D.new()
			eye_mat.albedo_color = Color(1.0, 0.2, 0.2) if is_evolved else Color(1.0, 0.7, 0.2)
			eye_mat.emission_enabled = true
			eye_mat.emission = eye_mat.albedo_color
			for eye_dir in [-1, 1]:
				var eye := MeshInstance3D.new()
				var emesh := SphereMesh.new()
				emesh.radius = 0.04
				emesh.height = 0.08
				eye.mesh = emesh
				eye.material_override = eye_mat
				eye.position = Vector3(eye_dir * 0.12 * scale_factor, 0.65 * scale_factor, 0.72 * scale_factor)
				group.add_child(eye)
				
		"raven", "storm_raven":
			# 3D Geometric Raven
			body_mat.albedo_color = Color(0.08, 0.08, 0.10)
			body_mat.metallic = 0.3
			
			var body := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = 0.22
			sphere.height = 0.45
			body.mesh = sphere
			body.material_override = body_mat
			body.position.y = 0.8
			group.add_child(body)
			
		"boar", "war_boar":
			# 3D Geometric Boar
			body_mat.albedo_color = Color(0.32, 0.24, 0.18)
			var body := MeshInstance3D.new()
			var bbox := BoxMesh.new()
			bbox.size = Vector3(0.7, 0.6, 0.9)
			body.mesh = bbox
			body.material_override = body_mat
			body.position.y = 0.40
			group.add_child(body)
			
		"stag", "great_stag":
			# 3D Geometric Stag with Antlers
			body_mat.albedo_color = Color(0.55, 0.42, 0.30)
			var body := MeshInstance3D.new()
			var bbox := BoxMesh.new()
			bbox.size = Vector3(0.55, 0.60, 1.1)
			body.mesh = bbox
			body.material_override = body_mat
			body.position.y = 0.55
			group.add_child(body)

	return group
