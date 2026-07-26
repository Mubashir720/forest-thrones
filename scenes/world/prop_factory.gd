extends RefCounted

# ═══════════════════════════════════════════════════════════════════════════════
#  PROP FACTORY — Production-Quality 3D Environment Props
#  Multi-part detailed geometry, PBR materials, procedural variation.
# ═══════════════════════════════════════════════════════════════════════════════

static func build_tree(tree_type: String = "pine") -> Node3D:
	match tree_type.to_lower():
		"pine": return _build_pine_tree()
		"oak":  return _build_oak_tree()
		"dead": return _build_dead_tree()
		_:      return _build_pine_tree()

static func build_rock(rock_type: String = "boulder") -> Node3D:
	match rock_type.to_lower():
		"boulder":  return _build_boulder()
		"cluster":  return _build_rock_cluster()
		"ore_vein": return _build_ore_vein()
		_:          return _build_boulder()

static func build_berry_bush() -> Node3D:
	return _build_berry_bush()

static func build_herb_plant() -> Node3D:
	return _build_herb_plant()

static func build_mushroom_cluster() -> Node3D:
	return _build_mushroom_cluster()

static func build_fallen_log() -> Node3D:
	return _build_fallen_log()

static func build_crate() -> Node3D:
	return _build_shipment_crate()

static func build_cursed_throne() -> Node3D:
	return _build_cursed_throne_landmark()

static func build_vendor_stall(is_black_market: bool = false) -> Node3D:
	return _build_vendor_stall(is_black_market)


# ═══════════════════════════════════════════════════════════════════════════════
#  1. TREES
# ═══════════════════════════════════════════════════════════════════════════════

# PINE TREE — Multi-stage trunk + 4-tier layered cone canopy + bark ridges + root flares
static func _build_pine_tree() -> Node3D:
	var group := StaticBody3D.new()
	group.name = "Prop_PineTree"
	group.collision_layer = 1
	group.collision_mask = 3

	var trunk_mat := StandardMaterial3D.new()
	trunk_mat.albedo_color = Color(0.30, 0.20, 0.14)
	trunk_mat.roughness = 0.92

	var bark_dark := StandardMaterial3D.new()
	bark_dark.albedo_color = Color(0.22, 0.15, 0.10)
	bark_dark.roughness = 1.0

	var root_mat := StandardMaterial3D.new()
	root_mat.albedo_color = Color(0.25, 0.16, 0.11)
	root_mat.roughness = 0.95

	# Multi-stage tapered trunk
	var t1 := MeshInstance3D.new()
	var tm1 := CylinderMesh.new()
	tm1.top_radius = 0.18; tm1.bottom_radius = 0.28; tm1.height = 0.6
	t1.mesh = tm1; t1.material_override = trunk_mat; t1.position.y = 0.30
	t1.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	group.add_child(t1)

	var t2 := MeshInstance3D.new()
	var tm2 := CylinderMesh.new()
	tm2.top_radius = 0.12; tm2.bottom_radius = 0.18; tm2.height = 0.8
	t2.mesh = tm2; t2.material_override = trunk_mat; t2.position.y = 0.90
	t2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	group.add_child(t2)

	var t3 := MeshInstance3D.new()
	var tm3 := CylinderMesh.new()
	tm3.top_radius = 0.06; tm3.bottom_radius = 0.12; tm3.height = 0.6
	t3.mesh = tm3; t3.material_override = trunk_mat; t3.position.y = 1.50
	group.add_child(t3)

	# Bark ridge details
	for i in range(4):
		var ang = (i / 4.0) * TAU
		var ridge := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = Vector3(0.04, 0.6, 0.02)
		ridge.mesh = rm; ridge.material_override = bark_dark
		ridge.position = Vector3(cos(ang) * 0.20, 0.40, sin(ang) * 0.20)
		ridge.rotation.y = ang
		group.add_child(ridge)

	# Root flares
	for i in range(3):
		var ang = (i / 3.0) * TAU + 0.2
		var root := MeshInstance3D.new()
		var rm := CylinderMesh.new()
		rm.top_radius = 0.03; rm.bottom_radius = 0.08; rm.height = 0.25
		root.mesh = rm; root.material_override = root_mat
		root.position = Vector3(cos(ang) * 0.26, 0.08, sin(ang) * 0.26)
		root.rotation.z = deg_to_rad(40.0)
		root.rotation.y = ang
		group.add_child(root)

	# 4-tier layered cone canopy with color gradient
	var tier_colors = [
		Color(0.14, 0.34, 0.18),
		Color(0.16, 0.38, 0.20),
		Color(0.18, 0.42, 0.22),
		Color(0.20, 0.46, 0.24)
	]
	var tier_params = [
		{"bot": 1.15, "h": 1.2, "y": 1.50},
		{"bot": 0.90, "h": 1.0, "y": 2.10},
		{"bot": 0.68, "h": 0.85, "y": 2.65},
		{"bot": 0.42, "h": 0.60, "y": 3.10}
	]

	for i in range(4):
		var leaves := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = tier_params[i]["bot"]
		cone.height = tier_params[i]["h"]
		cone.radial_segments = 8
		leaves.mesh = cone
		var lmat := StandardMaterial3D.new()
		lmat.albedo_color = tier_colors[i]
		lmat.roughness = 0.88
		leaves.material_override = lmat
		leaves.position.y = tier_params[i]["y"]
		leaves.rotation.y = deg_to_rad(i * 35.0)
		leaves.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		group.add_child(leaves)

	# Physics collision shape
	var col := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.32; cyl.height = 2.2
	col.shape = cyl; col.position.y = 1.1
	group.add_child(col)

	return group


# OAK TREE — Thick gnarled trunk + 3-cluster spherical canopy + branch stubs + moss
static func _build_oak_tree() -> Node3D:
	var group := StaticBody3D.new()
	group.name = "Prop_OakTree"
	group.collision_layer = 1
	group.collision_mask = 3

	var trunk_mat := StandardMaterial3D.new()
	trunk_mat.albedo_color = Color(0.32, 0.22, 0.15)
	trunk_mat.roughness = 0.90

	var leaves_mat1 := StandardMaterial3D.new()
	leaves_mat1.albedo_color = Color(0.18, 0.42, 0.22)
	leaves_mat1.roughness = 0.85

	var leaves_mat2 := StandardMaterial3D.new()
	leaves_mat2.albedo_color = Color(0.22, 0.48, 0.26)
	leaves_mat2.roughness = 0.85

	# Thick gnarled trunk
	var trunk := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.24; tm.bottom_radius = 0.38; tm.height = 1.4
	trunk.mesh = tm; trunk.material_override = trunk_mat
	trunk.position.y = 0.70
	trunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	group.add_child(trunk)

	# Trunk knots
	for i in range(2):
		var knot := MeshInstance3D.new()
		var km := SphereMesh.new()
		km.radius = 0.07; km.height = 0.08
		knot.mesh = km; knot.material_override = trunk_mat
		knot.position = Vector3(0.22, 0.6 + i * 0.3, 0.1)
		group.add_child(knot)

	# Moss patch on trunk
	var moss := MeshInstance3D.new()
	var mm := BoxMesh.new()
	mm.size = Vector3(0.14, 0.22, 0.02)
	moss.mesh = mm
	var moss_mat := StandardMaterial3D.new()
	moss_mat.albedo_color = Color(0.15, 0.40, 0.20)
	moss_mat.roughness = 1.0
	moss.material_override = moss_mat
	moss.position = Vector3(-0.24, 0.55, 0.05)
	group.add_child(moss)

	# 3-cluster spherical canopy
	var clusters = [
		{"pos": Vector3(0, 1.85, 0), "r": 0.90, "h": 1.1, "mat": leaves_mat1},
		{"pos": Vector3(0.42, 2.10, 0.2), "r": 0.68, "h": 0.85, "mat": leaves_mat2},
		{"pos": Vector3(-0.38, 2.05, -0.25), "r": 0.65, "h": 0.80, "mat": leaves_mat1},
	]
	for c in clusters:
		var leaves := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = c["r"]; sm.height = c["h"]
		sm.radial_segments = 10; sm.rings = 7
		leaves.mesh = sm; leaves.material_override = c["mat"]
		leaves.position = c["pos"]
		leaves.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		group.add_child(leaves)

	# Branches connecting trunk to canopy
	for side in [-1, 1]:
		var branch := MeshInstance3D.new()
		var bm := CylinderMesh.new()
		bm.top_radius = 0.03; bm.bottom_radius = 0.06; bm.height = 0.55
		branch.mesh = bm; branch.material_override = trunk_mat
		branch.position = Vector3(side * 0.25, 1.35, side * 0.1)
		branch.rotation.z = side * deg_to_rad(-35.0)
		group.add_child(branch)

	# Collision
	var col := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.38; cyl.height = 2.2
	col.shape = cyl; col.position.y = 1.1
	group.add_child(col)

	return group


# DEAD TREE — Bare twisted trunk + hanging moss + fungus shelves (Swamp)
static func _build_dead_tree() -> Node3D:
	var group := StaticBody3D.new()
	group.name = "Prop_DeadTree"
	group.collision_layer = 1
	group.collision_mask = 3

	var bark_mat := StandardMaterial3D.new()
	bark_mat.albedo_color = Color(0.18, 0.14, 0.12)
	bark_mat.roughness = 1.0

	var moss_mat := StandardMaterial3D.new()
	moss_mat.albedo_color = Color(0.25, 0.35, 0.18)
	moss_mat.roughness = 1.0

	var fungus_mat := StandardMaterial3D.new()
	fungus_mat.albedo_color = Color(0.50, 0.38, 0.25)
	fungus_mat.roughness = 0.8

	# Twisted leaning trunk
	var trunk := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.10; tm.bottom_radius = 0.25; tm.height = 1.8
	trunk.mesh = tm; trunk.material_override = bark_mat
	trunk.position = Vector3(0.08, 0.90, 0)
	trunk.rotation.z = deg_to_rad(10.0)
	trunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	group.add_child(trunk)

	# Jagged broken top
	var top := MeshInstance3D.new()
	var top_m := CylinderMesh.new()
	top_m.top_radius = 0.0; top_m.bottom_radius = 0.10; top_m.height = 0.35
	top.mesh = top_m; top.material_override = bark_mat
	top.position = Vector3(0.24, 1.90, 0)
	group.add_child(top)

	# Bare branches (gapped, angled)
	var branch_data = [
		{"pos": Vector3(-0.10, 1.4, 0.1), "rot_z": 45.0, "h": 0.50},
		{"pos": Vector3(0.25, 1.5, -0.1), "rot_z": -35.0, "h": 0.42},
		{"pos": Vector3(0.0, 1.1, -0.2), "rot_x": 40.0, "h": 0.38},
	]
	for b in branch_data:
		var branch := MeshInstance3D.new()
		var bm := CylinderMesh.new()
		bm.top_radius = 0.01; bm.bottom_radius = 0.035; bm.height = b["h"]
		branch.mesh = bm; branch.material_override = bark_mat
		branch.position = b["pos"]
		if "rot_z" in b: branch.rotation.z = deg_to_rad(b["rot_z"])
		if "rot_x" in b: branch.rotation.x = deg_to_rad(b["rot_x"])
		group.add_child(branch)

	# Hanging moss strands
	for i in range(4):
		var moss_strand := MeshInstance3D.new()
		var mm := BoxMesh.new()
		mm.size = Vector3(0.008, 0.25, 0.006)
		moss_strand.mesh = mm; moss_strand.material_override = moss_mat
		var offset_x = -0.15 + i * 0.10
		moss_strand.position = Vector3(offset_x, 1.25, 0.08)
		group.add_child(moss_strand)

	# Fungus shelves on trunk
	for i in range(2):
		var fungus := MeshInstance3D.new()
		var fm := CylinderMesh.new()
		fm.top_radius = 0.06; fm.bottom_radius = 0.06; fm.height = 0.015
		fungus.mesh = fm; fungus.material_override = fungus_mat
		fungus.position = Vector3(-0.06, 0.6 + i * 0.35, 0.18)
		group.add_child(fungus)

	# Collision
	var col := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.28; cyl.height = 2.0
	col.shape = cyl; col.position.y = 1.0
	group.add_child(col)

	return group


# ═══════════════════════════════════════════════════════════════════════════════
#  2. ROCKS & ORE
# ═══════════════════════════════════════════════════════════════════════════════

# BOULDER — Multi-part angular rock + moss cap + lichen patches + crack lines
static func _build_boulder() -> Node3D:
	var group := StaticBody3D.new()
	group.name = "Prop_Boulder"
	group.collision_layer = 1
	group.collision_mask = 3

	var rock_mat1 := StandardMaterial3D.new()
	rock_mat1.albedo_color = Color(0.50, 0.48, 0.44)
	rock_mat1.roughness = 0.92

	var rock_mat2 := StandardMaterial3D.new()
	rock_mat2.albedo_color = Color(0.42, 0.40, 0.38)
	rock_mat2.roughness = 0.90

	var moss_mat := StandardMaterial3D.new()
	moss_mat.albedo_color = Color(0.22, 0.45, 0.25)
	moss_mat.roughness = 1.0

	var crack_mat := StandardMaterial3D.new()
	crack_mat.albedo_color = Color(0.20, 0.18, 0.16)

	# Main rock body
	var main_rock := MeshInstance3D.new()
	var sm1 := SphereMesh.new()
	sm1.radius = 0.55; sm1.height = 0.80
	sm1.radial_segments = 6; sm1.rings = 4
	main_rock.mesh = sm1; main_rock.material_override = rock_mat1
	main_rock.position.y = 0.40
	main_rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	group.add_child(main_rock)

	# Secondary leaning rock
	var sec_rock := MeshInstance3D.new()
	var sm2 := SphereMesh.new()
	sm2.radius = 0.35; sm2.height = 0.55
	sm2.radial_segments = 5; sm2.rings = 4
	sec_rock.mesh = sm2; sec_rock.material_override = rock_mat2
	sec_rock.position = Vector3(0.35, 0.28, 0.15)
	sec_rock.rotation = Vector3(deg_to_rad(15), deg_to_rad(45), 0)
	sec_rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	group.add_child(sec_rock)

	# Moss cap on top
	var moss := MeshInstance3D.new()
	var mm := SphereMesh.new()
	mm.radius = 0.30; mm.height = 0.08
	moss.mesh = mm; moss.material_override = moss_mat
	moss.position = Vector3(-0.05, 0.76, 0)
	group.add_child(moss)

	# Crack lines
	for i in range(2):
		var crack := MeshInstance3D.new()
		var cm := BoxMesh.new()
		cm.size = Vector3(0.18, 0.004, 0.015)
		crack.mesh = cm; crack.material_override = crack_mat
		crack.position = Vector3(-0.15 + i * 0.2, 0.45, 0.42)
		crack.rotation.z = deg_to_rad(20 * (1 if i == 0 else -1))
		group.add_child(crack)

	# Collision
	var col := CollisionShape3D.new()
	var sc := SphereShape3D.new()
	sc.radius = 0.55
	col.shape = sc; col.position.y = 0.40
	group.add_child(col)

	return group


# ROCK CLUSTER — 4-5 scattered rocks of varying sizes
static func _build_rock_cluster() -> Node3D:
	var group := StaticBody3D.new()
	group.name = "Prop_RockCluster"
	group.collision_layer = 1
	group.collision_mask = 3

	var rock_mat := StandardMaterial3D.new()
	rock_mat.albedo_color = Color(0.45, 0.44, 0.42)
	rock_mat.roughness = 0.90

	var positions = [
		Vector3(-0.25, 0.30, -0.15),
		Vector3(0.20, 0.25, 0.20),
		Vector3(-0.10, 0.18, 0.30),
		Vector3(0.30, 0.15, -0.25)
	]
	var radii = [0.38, 0.30, 0.22, 0.18]

	for i in range(4):
		var rock := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = radii[i]; sm.height = radii[i] * 1.5
		sm.radial_segments = 5; sm.rings = 4
		rock.mesh = sm; rock.material_override = rock_mat
		rock.position = positions[i]
		rock.rotation = Vector3(deg_to_rad(10 * i), deg_to_rad(30 * i), 0)
		rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		group.add_child(rock)

	var col := CollisionShape3D.new()
	var sc := SphereShape3D.new()
	sc.radius = 0.55
	col.shape = sc; col.position.y = 0.35
	group.add_child(col)

	return group


# ORE VEIN — Dark highland rock + metallic gold vein streaks + crystal protrusions
static func _build_ore_vein() -> Node3D:
	var group := StaticBody3D.new()
	group.name = "Prop_OreVein"
	group.collision_layer = 1
	group.collision_mask = 3

	var rock_mat := StandardMaterial3D.new()
	rock_mat.albedo_color = Color(0.28, 0.28, 0.28)
	rock_mat.roughness = 0.92

	var vein_mat := StandardMaterial3D.new()
	vein_mat.albedo_color = Color(0.88, 0.72, 0.15)
	vein_mat.metallic = 0.88
	vein_mat.roughness = 0.20
	vein_mat.emission_enabled = true
	vein_mat.emission = Color(0.70, 0.55, 0.10)
	vein_mat.emission_energy_multiplier = 0.6

	# Main rock body
	var rock := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.50; sm.height = 0.75
	sm.radial_segments = 6; sm.rings = 4
	rock.mesh = sm; rock.material_override = rock_mat
	rock.position.y = 0.38
	rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	group.add_child(rock)

	# Metallic vein streaks (×3)
	for i in range(3):
		var vein := MeshInstance3D.new()
		var vm := BoxMesh.new()
		vm.size = Vector3(0.22, 0.02, 0.04)
		vein.mesh = vm; vein.material_override = vein_mat
		vein.position = Vector3(-0.10 + i * 0.10, 0.35 + i * 0.08, 0.38 - i * 0.05)
		vein.rotation.z = deg_to_rad(25.0 * (1 if i % 2 == 0 else -1))
		group.add_child(vein)

	# Crystal protrusions (×2)
	for i in range(2):
		var crystal := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0; cm.bottom_radius = 0.03; cm.height = 0.12
		crystal.mesh = cm; crystal.material_override = vein_mat
		crystal.position = Vector3(-0.15 + i * 0.30, 0.55, 0.20)
		crystal.rotation.z = deg_to_rad(30.0 * (1 if i == 0 else -1))
		group.add_child(crystal)

	var col := CollisionShape3D.new()
	var sc := SphereShape3D.new()
	sc.radius = 0.52
	col.shape = sc; col.position.y = 0.38
	group.add_child(col)

	return group


# ═══════════════════════════════════════════════════════════════════════════════
#  3. FLORA & FOOD
# ═══════════════════════════════════════════════════════════════════════════════

# BERRY BUSH — Multi-sphere canopy + visible red berry clusters + stem
static func _build_berry_bush() -> Node3D:
	var group := StaticBody3D.new()
	group.name = "Prop_BerryBush"
	group.collision_layer = 1
	group.collision_mask = 3

	var bush_mat := StandardMaterial3D.new()
	bush_mat.albedo_color = Color(0.20, 0.45, 0.22)
	bush_mat.roughness = 0.85

	var berry_mat := StandardMaterial3D.new()
	berry_mat.albedo_color = Color(0.85, 0.15, 0.18)
	berry_mat.roughness = 0.4

	var stem_mat := StandardMaterial3D.new()
	stem_mat.albedo_color = Color(0.30, 0.22, 0.14)

	# Central stem
	var stem := MeshInstance3D.new()
	var stm := CylinderMesh.new()
	stm.top_radius = 0.04; stm.bottom_radius = 0.06; stm.height = 0.35
	stem.mesh = stm; stem.material_override = stem_mat
	stem.position.y = 0.18
	group.add_child(stem)

	# Multi-sphere canopy (3 overlapping spheres)
	var spheres = [
		{"pos": Vector3(0, 0.48, 0), "r": 0.50},
		{"pos": Vector3(0.20, 0.42, 0.15), "r": 0.38},
		{"pos": Vector3(-0.18, 0.44, -0.12), "r": 0.35},
	]
	for s in spheres:
		var bush := MeshInstance3D.new()
		var bmesh := SphereMesh.new()
		bmesh.radius = s["r"]; bmesh.height = s["r"] * 1.6
		bmesh.radial_segments = 8; bmesh.rings = 6
		bush.mesh = bmesh; bush.material_override = bush_mat
		bush.position = s["pos"]
		bush.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		group.add_child(bush)

	# Red berries scattered on surface (×6)
	for i in range(6):
		var berry := MeshInstance3D.new()
		var bm := SphereMesh.new()
		bm.radius = 0.04; bm.height = 0.07
		berry.mesh = bm; berry.material_override = berry_mat
		var ang = (i / 6.0) * TAU
		berry.position = Vector3(cos(ang) * 0.42, 0.45 + sin(i * 2.0) * 0.10, sin(ang) * 0.42)
		group.add_child(berry)

	var col := CollisionShape3D.new()
	var sc := SphereShape3D.new()
	sc.radius = 0.52
	col.shape = sc; col.position.y = 0.45
	group.add_child(col)

	return group


# HERB PLANT — Stems + leaves + glowing purple/blue flower tops (Swamp)
static func _build_herb_plant() -> Node3D:
	var group := StaticBody3D.new()
	group.name = "Prop_HerbPlant"

	var stem_mat := StandardMaterial3D.new()
	stem_mat.albedo_color = Color(0.12, 0.62, 0.32)
	stem_mat.roughness = 0.85

	var flower_mat := StandardMaterial3D.new()
	flower_mat.albedo_color = Color(0.65, 0.22, 0.75)
	flower_mat.emission_enabled = true
	flower_mat.emission = Color(0.50, 0.15, 0.65)
	flower_mat.emission_energy_multiplier = 0.6

	# 3 angled stems
	for i in range(3):
		var ang = (i / 3.0) * TAU
		var stem := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.015; cm.bottom_radius = 0.025; cm.height = 0.50
		stem.mesh = cm; stem.material_override = stem_mat
		stem.position = Vector3(cos(ang) * 0.08, 0.25, sin(ang) * 0.08)
		stem.rotation.z = cos(ang) * deg_to_rad(15.0)
		group.add_child(stem)

		# Flower top on each stem
		var flower := MeshInstance3D.new()
		var fm := SphereMesh.new()
		fm.radius = 0.08; fm.height = 0.14
		flower.mesh = fm; flower.material_override = flower_mat
		flower.position = Vector3(cos(ang) * 0.12, 0.52, sin(ang) * 0.12)
		group.add_child(flower)

	var col := CollisionShape3D.new()
	var cc := CapsuleShape3D.new()
	cc.radius = 0.18; cc.height = 0.60
	col.shape = cc; col.position.y = 0.30
	group.add_child(col)

	return group


# MUSHROOM CLUSTER — Bioluminescent swamp mushrooms (cluster of 4)
static func _build_mushroom_cluster() -> Node3D:
	var group := Node3D.new()
	group.name = "Prop_MushroomCluster"

	var stem_mat := StandardMaterial3D.new()
	stem_mat.albedo_color = Color(0.85, 0.82, 0.72)
	stem_mat.roughness = 0.6

	var cap_mat := StandardMaterial3D.new()
	cap_mat.albedo_color = Color(0.72, 0.18, 0.15)
	cap_mat.roughness = 0.5

	var glow_mat := StandardMaterial3D.new()
	glow_mat.albedo_color = Color(0.3, 0.8, 0.3, 0.5)
	glow_mat.emission_enabled = true
	glow_mat.emission = Color(0.3, 0.8, 0.3)
	glow_mat.emission_energy_multiplier = 0.8
	glow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	var positions = [
		Vector3(0, 0, 0),
		Vector3(0.12, 0, 0.10),
		Vector3(-0.10, 0, 0.08),
		Vector3(0.05, 0, -0.12)
	]
	var heights = [0.18, 0.14, 0.12, 0.10]
	var radii = [0.10, 0.08, 0.07, 0.05]

	for i in range(4):
		# Stem
		var stem := MeshInstance3D.new()
		var sm := CylinderMesh.new()
		sm.top_radius = radii[i] * 0.3; sm.bottom_radius = radii[i] * 0.4
		sm.height = heights[i]
		stem.mesh = sm; stem.material_override = stem_mat
		stem.position = positions[i] + Vector3(0, heights[i] * 0.5, 0)
		group.add_child(stem)

		# Cap
		var cap := MeshInstance3D.new()
		var cm := SphereMesh.new()
		cm.radius = radii[i]; cm.height = radii[i] * 0.8
		cap.mesh = cm; cap.material_override = cap_mat
		cap.position = positions[i] + Vector3(0, heights[i], 0)
		group.add_child(cap)

		# Under-cap glow ring
		var glow := MeshInstance3D.new()
		var gm := TorusMesh.new()
		gm.inner_radius = radii[i] * 0.4; gm.outer_radius = radii[i] * 0.7
		glow.mesh = gm; glow.material_override = glow_mat
		glow.position = positions[i] + Vector3(0, heights[i] - 0.02, 0)
		group.add_child(glow)

	return group


# FALLEN LOG — Horizontal hollow trunk + moss + peeling bark + mushroom shelf
static func _build_fallen_log() -> Node3D:
	var group := StaticBody3D.new()
	group.name = "Prop_FallenLog"
	group.collision_layer = 1
	group.collision_mask = 3

	var log_mat := StandardMaterial3D.new()
	log_mat.albedo_color = Color(0.28, 0.20, 0.14)
	log_mat.roughness = 0.95

	var hollow_mat := StandardMaterial3D.new()
	hollow_mat.albedo_color = Color(0.14, 0.10, 0.08)

	var moss_mat := StandardMaterial3D.new()
	moss_mat.albedo_color = Color(0.18, 0.42, 0.22)
	moss_mat.roughness = 1.0

	# Main log (horizontal)
	var log_mesh_inst := MeshInstance3D.new()
	var lm := CylinderMesh.new()
	lm.top_radius = 0.18; lm.bottom_radius = 0.22; lm.height = 1.8
	log_mesh_inst.mesh = lm; log_mesh_inst.material_override = log_mat
	log_mesh_inst.position.y = 0.20
	log_mesh_inst.rotation.z = deg_to_rad(90.0)
	log_mesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	group.add_child(log_mesh_inst)

	# Hollow ends (×2)
	for side in [-1, 1]:
		var hollow := MeshInstance3D.new()
		var hm := CylinderMesh.new()
		hm.top_radius = 0.12; hm.bottom_radius = 0.14; hm.height = 0.04
		hollow.mesh = hm; hollow.material_override = hollow_mat
		hollow.position = Vector3(side * 0.90, 0.20, 0)
		hollow.rotation.z = deg_to_rad(90.0)
		group.add_child(hollow)

	# Moss covering
	var moss := MeshInstance3D.new()
	var mm := BoxMesh.new()
	mm.size = Vector3(0.80, 0.03, 0.25)
	moss.mesh = mm; moss.material_override = moss_mat
	moss.position = Vector3(0, 0.38, 0)
	group.add_child(moss)

	# Collision
	var col := CollisionShape3D.new()
	var box_col := BoxShape3D.new()
	box_col.size = Vector3(1.8, 0.40, 0.44)
	col.shape = box_col; col.position.y = 0.20
	group.add_child(col)

	return group


# ═══════════════════════════════════════════════════════════════════════════════
#  4. LANDMARKS & SPECIAL STRUCTURES
# ═══════════════════════════════════════════════════════════════════════════════

# SHIPMENT CRATE — Detailed wooden crate with metal corner bands and rope
static func _build_shipment_crate() -> Node3D:
	var group := StaticBody3D.new()
	group.name = "Prop_ShipmentCrate"
	group.collision_layer = 1
	group.collision_mask = 3

	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.54, 0.41, 0.22)
	wood_mat.roughness = 0.80

	var metal_mat := StandardMaterial3D.new()
	metal_mat.albedo_color = Color(0.25, 0.25, 0.28)
	metal_mat.metallic = 0.75; metal_mat.roughness = 0.35

	var rope_mat := StandardMaterial3D.new()
	rope_mat.albedo_color = Color(0.55, 0.45, 0.30)
	rope_mat.roughness = 0.85

	# Main crate box
	var crate := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.0, 0.90, 1.0)
	crate.mesh = bm; crate.material_override = wood_mat
	crate.position.y = 0.45
	crate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	group.add_child(crate)

	# Metal corner bands (×4 corners)
	for i in range(4):
		var ang = (i / 4.0) * TAU + 0.785
		var band := MeshInstance3D.new()
		var bmesh := BoxMesh.new()
		bmesh.size = Vector3(0.08, 0.92, 0.08)
		band.mesh = bmesh; band.material_override = metal_mat
		band.position = Vector3(cos(ang) * 0.50, 0.45, sin(ang) * 0.50)
		group.add_child(band)

	# Cross-rope binding
	for i in range(2):
		var rope := MeshInstance3D.new()
		var rm := CylinderMesh.new()
		rm.top_radius = 0.015; rm.bottom_radius = 0.015; rm.height = 1.05
		rope.mesh = rm; rope.material_override = rope_mat
		rope.position = Vector3(0, 0.45, -0.2 + i * 0.4)
		rope.rotation.z = deg_to_rad(90.0)
		group.add_child(rope)

	var col := CollisionShape3D.new()
	var box_col := BoxShape3D.new()
	box_col.size = Vector3(1.0, 0.90, 1.0)
	col.shape = box_col; col.position.y = 0.45
	group.add_child(col)

	return group


# CURSED THRONE LANDMARK — Obsidian 3-step pyramid + throne + purple emission crystals + runes
static func _build_cursed_throne_landmark() -> Node3D:
	var group := StaticBody3D.new()
	group.name = "Landmark_CursedThrone"
	group.collision_layer = 1
	group.collision_mask = 3

	var obsidian_mat := StandardMaterial3D.new()
	obsidian_mat.albedo_color = Color(0.12, 0.06, 0.18)
	obsidian_mat.roughness = 0.25
	obsidian_mat.metallic = 0.35

	var crystal_mat := StandardMaterial3D.new()
	crystal_mat.albedo_color = Color(0.55, 0.15, 0.75)
	crystal_mat.emission_enabled = true
	crystal_mat.emission = Color(0.55, 0.15, 0.75)
	crystal_mat.emission_energy_multiplier = 1.5

	var rune_mat := StandardMaterial3D.new()
	rune_mat.albedo_color = Color(0.70, 0.20, 0.90)
	rune_mat.emission_enabled = true
	rune_mat.emission = Color(0.70, 0.20, 0.90)
	rune_mat.emission_energy_multiplier = 2.0

	# 3-step obsidian pyramid platform
	var step_sizes = [Vector3(4.0, 0.25, 4.0), Vector3(3.2, 0.25, 3.2), Vector3(2.4, 0.25, 2.4)]
	for i in range(3):
		var step := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = step_sizes[i]
		step.mesh = sm; step.material_override = obsidian_mat
		step.position.y = 0.125 + i * 0.25
		step.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		group.add_child(step)

	# Throne seat
	var seat := MeshInstance3D.new()
	var seat_m := BoxMesh.new()
	seat_m.size = Vector3(0.9, 0.50, 0.8)
	seat.mesh = seat_m; seat.material_override = obsidian_mat
	seat.position = Vector3(0, 1.0, 0)
	group.add_child(seat)

	# Throne back (tall, ornate)
	var back := MeshInstance3D.new()
	var back_m := BoxMesh.new()
	back_m.size = Vector3(0.9, 1.8, 0.15)
	back.mesh = back_m; back.material_override = obsidian_mat
	back.position = Vector3(0, 1.65, -0.32)
	group.add_child(back)

	# Purple crystal pillars at 4 corners of platform
	var corner_offsets = [Vector2(-1.4, -1.4), Vector2(1.4, -1.4), Vector2(-1.4, 1.4), Vector2(1.4, 1.4)]
	for offset in corner_offsets:
		var crystal := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0; cm.bottom_radius = 0.10; cm.height = 1.4
		crystal.mesh = cm; crystal.material_override = crystal_mat
		crystal.position = Vector3(offset.x, 1.1, offset.y)
		crystal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		group.add_child(crystal)

	# Glowing rune strips on platform surface (×4)
	for i in range(4):
		var ang = (i / 4.0) * TAU
		var rune := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = Vector3(0.25, 0.01, 0.05)
		rune.mesh = rm; rune.material_override = rune_mat
		rune.position = Vector3(cos(ang) * 0.9, 0.76, sin(ang) * 0.9)
		rune.rotation.y = ang
		group.add_child(rune)

	# Purple ambient light
	var light := OmniLight3D.new()
	light.light_color = Color(0.55, 0.15, 0.75)
	light.light_energy = 2.5
	light.omni_range = 10.0
	light.position.y = 1.5
	group.add_child(light)

	# Collision
	var col := CollisionShape3D.new()
	var box_col := BoxShape3D.new()
	box_col.size = Vector3(4.0, 2.5, 4.0)
	col.shape = box_col; col.position.y = 1.25
	group.add_child(col)

	return group


# NPC VENDOR STALL — Counter table + awning + display goods + lantern
static func _build_vendor_stall(is_black_market: bool = false) -> Node3D:
	var group := StaticBody3D.new()
	group.name = "Vendor_BlackMarket" if is_black_market else "Vendor_Stall"
	group.collision_layer = 1
	group.collision_mask = 3

	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.18, 0.14, 0.12) if is_black_market else Color(0.42, 0.30, 0.18)
	wood_mat.roughness = 0.88

	var awning_mat := StandardMaterial3D.new()
	awning_mat.albedo_color = Color(0.55, 0.10, 0.12) if is_black_market else Color(0.72, 0.55, 0.18)
	awning_mat.roughness = 0.80

	# Counter table
	var counter := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(2.2, 0.85, 0.80)
	counter.mesh = cm; counter.material_override = wood_mat
	counter.position.y = 0.425
	counter.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	group.add_child(counter)

	# Awning posts (×2)
	for side in [-1, 1]:
		var post := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.05; pm.bottom_radius = 0.06; pm.height = 2.4
		post.mesh = pm; post.material_override = wood_mat
		post.position = Vector3(side * 1.0, 1.2, -0.35)
		group.add_child(post)

	# Awning fabric roof
	var awning := MeshInstance3D.new()
	var am := BoxMesh.new()
	am.size = Vector3(2.5, 0.04, 1.4)
	awning.mesh = am; awning.material_override = awning_mat
	awning.position = Vector3(0, 2.35, 0.05)
	awning.rotation.x = deg_to_rad(12.0)
	awning.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	group.add_child(awning)

	# Hanging lantern
	var lantern := MeshInstance3D.new()
	var lm := BoxMesh.new()
	lm.size = Vector3(0.12, 0.15, 0.12)
	lantern.mesh = lm
	var lantern_mat := StandardMaterial3D.new()
	lantern_mat.albedo_color = Color(0.88, 0.48, 0.12)
	lantern_mat.emission_enabled = true
	lantern_mat.emission = Color(0.88, 0.48, 0.12) if is_black_market else Color(1.0, 0.7, 0.2)
	lantern_mat.emission_energy_multiplier = 1.5
	lantern.material_override = lantern_mat
	lantern.position = Vector3(0.8, 2.1, 0.3)
	group.add_child(lantern)

	var light := OmniLight3D.new()
	light.light_color = Color(0.88, 0.48, 0.12) if is_black_market else Color(1.0, 0.7, 0.2)
	light.light_energy = 2.0
	light.omni_range = 6.0
	light.position = Vector3(0.8, 2.1, 0.3)
	group.add_child(light)

	# Neutral zone marker ring (floor torus)
	var ring_radius = 5.0 if is_black_market else 3.0
	var ring := MeshInstance3D.new()
	var rm := TorusMesh.new()
	rm.inner_radius = ring_radius - 0.15; rm.outer_radius = ring_radius
	ring.mesh = rm
	var ring_mat := StandardMaterial3D.new()
	ring_mat.albedo_color = Color(0.85, 0.25, 0.15) if is_black_market else Color(0.2, 0.6, 0.9)
	ring_mat.emission_enabled = true
	ring_mat.emission = ring_mat.albedo_color
	ring_mat.emission_energy_multiplier = 0.8
	ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring.material_override = ring_mat
	ring.position.y = 0.03
	group.add_child(ring)

	var col := CollisionShape3D.new()
	var box_col := BoxShape3D.new()
	box_col.size = Vector3(2.5, 2.4, 1.2)
	col.shape = box_col; col.position.y = 1.2
	group.add_child(col)

	return group
