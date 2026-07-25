extends RefCounted

static func build_structure(structure_type: String) -> Node3D:
	var group := Node3D.new()
	group.name = "Structure_" + structure_type
	
	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.35, 0.24, 0.16) # #5b3f2b
	wood_mat.roughness = 0.90
	
	var iron_mat := StandardMaterial3D.new()
	iron_mat.albedo_color = Color(0.17, 0.18, 0.19) # #2b2d31
	iron_mat.metallic = 0.60
	iron_mat.roughness = 0.40
	
	var stone_mat := StandardMaterial3D.new()
	stone_mat.albedo_color = Color(0.38, 0.38, 0.35) # #63635b
	stone_mat.roughness = 0.95
	
	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(0.83, 0.69, 0.22) # #c9a13a
	gold_mat.metallic = 0.85
	gold_mat.roughness = 0.25

	match structure_type:
		"cage", "cage_basic", "cage_full":
			# EXACT CONSTRUCTION FROM HTML PROTOTYPE `makeCage()`
			var base := MeshInstance3D.new()
			var b_box := BoxMesh.new()
			b_box.size = Vector3(2.2, 0.15, 2.2)
			base.mesh = b_box
			base.material_override = wood_mat
			base.position.y = 0.08
			group.add_child(base)
			
			var roof := MeshInstance3D.new()
			var r_box := BoxMesh.new()
			r_box.size = Vector3(2.3, 0.12, 2.3)
			roof.mesh = r_box
			roof.material_override = wood_mat
			roof.position.y = 2.2
			roof.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			group.add_child(roof)
			
			# 4 Corner Posts
			var corners = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
			for c in corners:
				var post := MeshInstance3D.new()
				var post_cyl := CylinderMesh.new()
				post_cyl.top_radius = 0.08
				post_cyl.bottom_radius = 0.08
				post_cyl.height = 2.2
				post.mesh = post_cyl
				post.material_override = iron_mat
				post.position = Vector3(c.x * 1.0, 1.15, c.y * 1.0)
				post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				group.add_child(post)
				
			# 7 Vertical Bars per side
			for i in range(7):
				var t = -1.0 + (i / 6.0) * 2.0
				var bar1 := MeshInstance3D.new()
				var bar_cyl := CylinderMesh.new()
				bar_cyl.top_radius = 0.03
				bar_cyl.bottom_radius = 0.03
				bar_cyl.height = 2.15
				bar1.mesh = bar_cyl
				bar1.material_override = iron_mat
				bar1.position = Vector3(t * 1.0, 1.15, -1.0)
				group.add_child(bar1)
				
				var bar2 = bar1.duplicate()
				bar2.position.z = 1.0
				group.add_child(bar2)
				
		"hut":
			# Hut (GDD §6: 8 Wood)
			var base := MeshInstance3D.new()
			var bbox := BoxMesh.new()
			bbox.size = Vector3(2.5, 1.5, 2.5)
			base.mesh = bbox
			base.material_override = wood_mat
			base.position.y = 0.75
			base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			group.add_child(base)
			
			var roof := MeshInstance3D.new()
			var rcone := PrismMesh.new() # A-frame thatched roof
			rcone.size = Vector3(2.8, 1.2, 2.8)
			roof.mesh = rcone
			var roof_mat := StandardMaterial3D.new()
			roof_mat.albedo_color = Color(0.48, 0.38, 0.22)
			roof_mat.roughness = 0.95
			roof.material_override = roof_mat
			roof.position.y = 2.1
			roof.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			group.add_child(roof)
			
		"wood_wall":
			var wall := MeshInstance3D.new()
			var wbox := BoxMesh.new()
			wbox.size = Vector3(2.0, 1.4, 0.3)
			wall.mesh = wbox
			wall.material_override = wood_mat
			wall.position.y = 0.70
			wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			group.add_child(wall)
			
		"stone_wall":
			var wall := MeshInstance3D.new()
			var wbox := BoxMesh.new()
			wbox.size = Vector3(2.0, 1.6, 0.4)
			wall.mesh = wbox
			wall.material_override = stone_mat
			wall.position.y = 0.80
			wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			group.add_child(wall)
			
		"fire_pit":
			var ring := MeshInstance3D.new()
			var torus := TorusMesh.new()
			torus.inner_radius = 0.35
			torus.outer_radius = 0.55
			ring.mesh = torus
			ring.material_override = stone_mat
			ring.position.y = 0.10
			group.add_child(ring)
			
			var fire_light := OmniLight3D.new()
			fire_light.light_color = Color(1.0, 0.55, 0.20)
			fire_light.light_energy = 2.0
			fire_light.omni_range = 6.0
			fire_light.position.y = 0.40
			group.add_child(fire_light)
			
		"mint":
			var base := MeshInstance3D.new()
			var bbox := BoxMesh.new()
			bbox.size = Vector3(2.2, 1.8, 2.2)
			base.mesh = bbox
			base.material_override = stone_mat
			base.position.y = 0.90
			base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			group.add_child(base)
			
			var gold_trim := MeshInstance3D.new()
			var gbox := BoxMesh.new()
			gbox.size = Vector3(2.3, 0.2, 2.3)
			gold_trim.mesh = gbox
			gold_trim.material_override = gold_mat
			gold_trim.position.y = 1.70
			group.add_child(gold_trim)
			
		_:
			# Default structure fallback
			var def := MeshInstance3D.new()
			var dbox := BoxMesh.new()
			dbox.size = Vector3(1.5, 1.0, 1.5)
			def.mesh = dbox
			def.material_override = wood_mat
			def.position.y = 0.50
			group.add_child(def)

	return group
