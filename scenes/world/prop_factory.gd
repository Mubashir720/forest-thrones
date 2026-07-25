extends RefCounted

static func build_tree(tree_type: String = "pine") -> Node3D:
	var group := StaticBody3D.new()
	group.name = "Tree_" + tree_type
	group.collision_layer = 1
	group.collision_mask = 3
	
	# Materials matching HTML prototype colors with PBR enhancements
	var trunk_mat := StandardMaterial3D.new()
	trunk_mat.albedo_color = Color(0.35, 0.24, 0.16) # #5b3f2b
	trunk_mat.roughness = 0.9
	
	var leaves_mat := StandardMaterial3D.new()
	leaves_mat.albedo_color = Color(0.16, 0.36, 0.23) # #2a5c3c / #2f6b45
	leaves_mat.roughness = 0.85
	
	# Trunk Mesh (Cylinder)
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.18
	trunk_mesh.bottom_radius = 0.24
	trunk_mesh.height = 1.3
	trunk_mesh.radial_segments = 8
	trunk.mesh = trunk_mesh
	trunk.material_override = trunk_mat
	trunk.position.y = 0.65
	trunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	group.add_child(trunk)
	
	# 3-Tier Layered Canopy
	var canopy_count = 3 if tree_type == "pine" else 2
	for i in range(canopy_count):
		var leaves := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		var scale_factor = 1.0 - (i * 0.22)
		cone.top_radius = 0.0
		cone.bottom_radius = 0.95 * scale_factor
		cone.height = 1.4 * scale_factor
		cone.radial_segments = 8
		leaves.mesh = cone
		leaves.material_override = leaves_mat
		leaves.position.y = 1.5 + (i * 0.7)
		leaves.rotation.y = deg_to_rad(i * 35.0)
		leaves.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		group.add_child(leaves)
		
	# Solid Physics Trunk Collision
	var col := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.32
	cyl.height = 2.0
	col.shape = cyl
	col.position.y = 1.0
	group.add_child(col)
		
	return group

static func build_rock(rock_type: String = "boulder") -> Node3D:
	var group := StaticBody3D.new()
	group.name = "Rock_" + rock_type
	group.collision_layer = 1
	group.collision_mask = 3
	
	var rock_mat := StandardMaterial3D.new()
	rock_mat.albedo_color = Color(0.38, 0.38, 0.35)
	rock_mat.roughness = 0.95
	
	var count = 3 if rock_type == "cluster" else 1
	for i in range(count):
		var rock := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radial_segments = 6
		sphere.rings = 4
		sphere.radius = 0.45 * (1.0 - i * 0.2)
		sphere.height = 0.9 * (1.0 - i * 0.2)
		rock.mesh = sphere
		rock.material_override = rock_mat
		var offset_x = (i * 0.3) - 0.3 if count > 1 else 0.0
		var offset_z = (i * 0.2) - 0.1 if count > 1 else 0.0
		rock.position = Vector3(offset_x, sphere.radius * 0.8, offset_z)
		rock.rotation = Vector3(deg_to_rad(15 * i), deg_to_rad(45 * i), 0)
		rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		group.add_child(rock)
		
	# Solid Physics Rock Collision
	var col := CollisionShape3D.new()
	var sphere_col := SphereShape3D.new()
	sphere_col.radius = 0.55
	col.shape = sphere_col
	col.position.y = 0.45
	group.add_child(col)
		
	return group

static func build_crate() -> Node3D:
	var group := StaticBody3D.new()
	group.name = "Crate"
	group.collision_layer = 1
	group.collision_mask = 3
	
	var crate_mat := StandardMaterial3D.new()
	crate_mat.albedo_color = Color(0.54, 0.41, 0.22)
	crate_mat.roughness = 0.80
	
	var box := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = Vector3(1.0, 0.9, 1.0)
	box.mesh = box_mesh
	box.material_override = crate_mat
	box.position.y = 0.45
	box.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	group.add_child(box)
	
	# Solid Physics Crate Collision
	var col := CollisionShape3D.new()
	var box_col := BoxShape3D.new()
	box_col.size = Vector3(1.0, 0.9, 1.0)
	col.shape = box_col
	col.position.y = 0.45
	group.add_child(col)
	
	return group

static func build_berry_bush() -> Node3D:
	var group := StaticBody3D.new()
	var bush_mat := StandardMaterial3D.new()
	bush_mat.albedo_color = Color(0.20, 0.45, 0.22)
	bush_mat.roughness = 0.85
	
	var bush := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.55
	sphere.height = 0.9
	sphere.radial_segments = 8
	sphere.rings = 6
	bush.mesh = sphere
	bush.material_override = bush_mat
	bush.position.y = 0.45
	bush.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	group.add_child(bush)
	
	# Solid Physics Bush Collision
	var col := CollisionShape3D.new()
	var sphere_col := SphereShape3D.new()
	sphere_col.radius = 0.55
	col.shape = sphere_col
	col.position.y = 0.45
	group.add_child(col)
	
	return group
