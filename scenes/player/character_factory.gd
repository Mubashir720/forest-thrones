extends RefCounted

static func create_character_by_archetype(archetype_id: String) -> Node3D:
	match archetype_id.to_lower():
		"warlord":   return create_warlord()
		"regent":    return create_regent()
		"beastlord": return create_beastlord()
		"engineer":  return create_engineer()
		"witch":     return create_witch()
		"herbalist": return create_herbalist()
		"guardian":  return create_guardian()
		"berserker": return create_berserker()
		"sapper":    return create_sapper()
		"scout":     return create_scout()
		"archer":    return create_archer()
		"builder":   return create_builder()
		_:          return create_warlord()

static func create_character(role: Constants.Role) -> Node3D:
	match role:
		Constants.Role.KING:      return create_warlord()
		Constants.Role.QUEEN:     return create_engineer()
		Constants.Role.SOLDIER_A: return create_guardian()
		Constants.Role.SOLDIER_B: return create_scout()
	return create_warlord()

# ─── Base Rig ─────────────────────────────────────────────────────────────────
static func _make_base_rig(tunic_color: Color, skin_color: Color = Color(0.86, 0.68, 0.49)) -> Dictionary:
	var group := Node3D.new()
	
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tunic_color
	mat.roughness = 0.75
	
	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = skin_color
	skin_mat.roughness = 0.60
	
	var dark_mat := StandardMaterial3D.new()
	dark_mat.albedo_color = Color(0.14, 0.15, 0.17)
	
	# Torso
	var torso := MeshInstance3D.new()
	var torso_mesh := BoxMesh.new()
	torso_mesh.size = Vector3(0.85, 1.0, 0.5)
	torso.mesh = torso_mesh
	torso.material_override = mat
	torso.position.y = 1.35
	group.add_child(torso)
	
	# Head
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.34
	head_mesh.height = 0.68
	head.mesh = head_mesh
	head.material_override = skin_mat
	head.position.y = 2.15
	group.add_child(head)
	
	# Eyes
	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color.BLACK
	for eye_dir in [-1, 1]:
		var eye := MeshInstance3D.new()
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.04
		eye_mesh.height = 0.08
		eye.mesh = eye_mesh
		eye.material_override = eye_mat
		eye.position = Vector3(eye_dir * 0.12, 2.18, 0.30)
		group.add_child(eye)
		
	# Limbs
	var left_arm = _make_limb(0.75, 0.14, mat, Vector3(-0.55, 1.78, 0))
	left_arm.name = "LimbPivot_LA"
	var right_arm = _make_limb(0.75, 0.14, mat, Vector3(0.55, 1.78, 0))
	right_arm.name = "LimbPivot_RA"
	var left_leg = _make_limb(0.9, 0.17, dark_mat, Vector3(-0.22, 0.9, 0))
	left_leg.name = "LimbPivot_LL"
	var right_leg = _make_limb(0.9, 0.17, dark_mat, Vector3(0.22, 0.9, 0))
	right_leg.name = "LimbPivot_RL"
	group.add_child(left_arm)
	group.add_child(right_arm)
	group.add_child(left_leg)
	group.add_child(right_leg)
	
	# Contact Shadow
	var shadow := MeshInstance3D.new()
	var shadow_mesh := PlaneMesh.new()
	shadow_mesh.size = Vector2(1.15, 1.15)
	shadow.mesh = shadow_mesh
	var shadow_mat := StandardMaterial3D.new()
	shadow_mat.albedo_color = Color(0, 0, 0, 0.4)
	shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow.material_override = shadow_mat
	shadow.position.y = 0.02
	group.add_child(shadow)
	
	return {
		"root": group,
		"head": head,
		"torso": torso,
		"left_arm": left_arm,
		"right_arm": right_arm
	}

static func _make_limb(length: float, radius: float, material: Material, pos: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pos
	var mesh_inst := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius * 0.85
	cyl.height = length
	mesh_inst.mesh = cyl
	mesh_inst.material_override = material
	mesh_inst.position.y = -length / 2.0
	pivot.add_child(mesh_inst)
	return pivot

# ─── KING ARCHETYPES ──────────────────────────────────────────────────────────

# 1. WARLORD (King - Heavy Spiky Crown, Crimson Cape, Broadsword)
static func create_warlord() -> Node3D:
	var rig = _make_base_rig(Color(0.29, 0.18, 0.45)) # King Purple #4b2e73
	rig.root.name = "Warlord"
	rig.root.add_child(_make_crown(Color(0.83, 0.69, 0.22), true))
	rig.root.add_child(_make_cape(Color(0.48, 0.12, 0.17))) # Crimson Cape
	rig.right_arm.add_child(_make_sword())
	return rig.root

# 2. REGENT (King - Gold Laurel Wreath, Emerald Green Cape, Scepter)
static func create_regent() -> Node3D:
	var rig = _make_base_rig(Color(0.54, 0.41, 0.16)) # Royal Gold Tunic #8a6a2a
	rig.root.name = "Regent"
	rig.root.add_child(_make_laurel_wreath())
	rig.root.add_child(_make_cape(Color(0.12, 0.36, 0.22))) # Emerald Cape
	rig.right_arm.add_child(_make_scepter())
	return rig.root

# 3. BEASTLORD (King - Horned Crown, Fur Collar, Spear)
static func create_beastlord() -> Node3D:
	var rig = _make_base_rig(Color(0.24, 0.17, 0.12)) # Dark Beast Brown #3d2b1f
	rig.root.name = "Beastlord"
	rig.root.add_child(_make_horned_crown())
	rig.root.add_child(_make_fur_collar())
	rig.right_arm.add_child(_make_spear())
	return rig.root

# ─── QUEEN ARCHETYPES ─────────────────────────────────────────────────────────

# 4. ENGINEER (Queen - Brass Goggles, Skirt, Heavy Wrench)
static func create_engineer() -> Node3D:
	var rig = _make_base_rig(Color(0.54, 0.31, 0.68)) # Queen Violet #8a4fae
	rig.root.name = "Engineer"
	rig.root.add_child(_make_skirt(Color(0.48, 0.24, 0.56)))
	rig.root.add_child(_make_goggles())
	rig.right_arm.add_child(_make_wrench())
	return rig.root

# 5. WITCH (Queen - Pointed Witch Hat, Dark Purple Cloak, Magic Staff)
static func create_witch() -> Node3D:
	var rig = _make_base_rig(Color(0.23, 0.08, 0.30)) # Dark Witch Violet #3b164c
	rig.root.name = "Witch"
	rig.root.add_child(_make_witch_hat())
	rig.root.add_child(_make_cape(Color(0.16, 0.07, 0.21)))
	rig.right_arm.add_child(_make_magic_staff())
	return rig.root

# 6. HERBALIST (Queen - Flower Crown, Herb Belt, Medical Flask)
static func create_herbalist() -> Node3D:
	var rig = _make_base_rig(Color(0.15, 0.32, 0.19)) # Forest Green #265231
	rig.root.name = "Herbalist"
	rig.root.add_child(_make_flower_crown())
	rig.root.add_child(_make_skirt(Color(0.18, 0.38, 0.23)))
	rig.right_arm.add_child(_make_flask())
	return rig.root

# ─── SOLDIER A ARCHETYPES ──────────────────────────────────────────────────────

# 7. GUARDIAN (Soldier A - Full Steel Helmet, Pauldrons, Tower Shield & Mace)
static func create_guardian() -> Node3D:
	var rig = _make_base_rig(Color(0.37, 0.48, 0.29)) # Soldier A Olive
	rig.root.name = "Guardian"
	rig.root.add_child(_make_helmet())
	rig.root.add_child(_make_pauldron(-1, Color(0.37, 0.48, 0.29)))
	rig.root.add_child(_make_pauldron(1, Color(0.37, 0.48, 0.29)))
	rig.left_arm.add_child(_make_tower_shield())
	rig.right_arm.add_child(_make_mace())
	return rig.root

# 8. BERSERKER (Soldier A - Viking Horned Helmet, Spiked Armor, Dual Axes)
static func create_berserker() -> Node3D:
	var rig = _make_base_rig(Color(0.43, 0.11, 0.11)) # Crimson Blood #6e1d1d
	rig.root.name = "Berserker"
	rig.root.add_child(_make_viking_helmet())
	rig.left_arm.add_child(_make_axe())
	rig.right_arm.add_child(_make_axe())
	return rig.root

# 9. SAPPER (Soldier A - Demolition Visor, Bomb Backpack, Pickaxe)
static func create_sapper() -> Node3D:
	var rig = _make_base_rig(Color(0.35, 0.28, 0.17)) # Ochre Heavy #59482b
	rig.root.name = "Sapper"
	rig.root.add_child(_make_sapper_visor())
	rig.root.add_child(_make_bomb_pack())
	rig.right_arm.add_child(_make_pickaxe())
	return rig.root

# ─── SOLDIER B ARCHETYPES ──────────────────────────────────────────────────────

# 10. SCOUT (Soldier B - Recon Hood, Dagger)
static func create_scout() -> Node3D:
	var rig = _make_base_rig(Color(0.26, 0.28, 0.19)) # Recon Leather #424731
	rig.root.name = "Scout"
	rig.root.add_child(_make_scout_hood())
	rig.right_arm.add_child(_make_dagger())
	return rig.root

# 11. ARCHER (Soldier B - Feathered Ranger Cap, Quiver, Longbow)
static func create_archer() -> Node3D:
	var rig = _make_base_rig(Color(0.16, 0.31, 0.20)) # Hunter Green #2a4f32
	rig.root.name = "Archer"
	rig.root.add_child(_make_ranger_cap())
	rig.root.add_child(_make_quiver())
	rig.right_arm.add_child(_make_longbow())
	return rig.root

# 12. BUILDER (Soldier B - Hard Cap, Blueprint Roll, Construction Hammer)
static func create_builder() -> Node3D:
	var rig = _make_base_rig(Color(0.43, 0.35, 0.24)) # Builder Tan #6e593d
	rig.root.name = "Builder"
	rig.root.add_child(_make_builder_cap())
	rig.root.add_child(_make_blueprint_roll())
	rig.right_arm.add_child(_make_construction_hammer())
	return rig.root

# ─── 3D ACCESSORY HELPER FUNCTIONS ────────────────────────────────────────────

static func _make_crown(color: Color, spiky: bool) -> Node3D:
	var group := Node3D.new()
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = color
	cmat.metallic = 0.75
	
	var band := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.30
	cyl.bottom_radius = 0.32
	cyl.height = 0.13
	band.mesh = cyl
	band.material_override = cmat
	group.add_child(band)
	
	if spiky:
		for i in range(6):
			var ang = (i / 6.0) * TAU
			var spike := MeshInstance3D.new()
			var cone := CylinderMesh.new()
			cone.top_radius = 0.0
			cone.bottom_radius = 0.055
			cone.height = 0.20
			spike.mesh = cone
			spike.material_override = cmat
			spike.position = Vector3(cos(ang) * 0.28, 0.15, sin(ang) * 0.28)
			group.add_child(spike)
	group.position.y = 2.42
	return group

static func _make_laurel_wreath() -> Node3D:
	var group := Node3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.83, 0.69, 0.22)
	mat.metallic = 0.85
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.30
	torus.outer_radius = 0.36
	ring.mesh = torus
	ring.material_override = mat
	ring.position.y = 2.38
	group.add_child(ring)
	return group

static func _make_horned_crown() -> Node3D:
	var group := _make_crown(Color(0.35, 0.24, 0.16), false)
	var horn_mat := StandardMaterial3D.new()
	horn_mat.albedo_color = Color(0.9, 0.85, 0.75)
	for side in [-1, 1]:
		var horn := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 0.06
		cone.height = 0.35
		horn.mesh = cone
		horn.material_override = horn_mat
		horn.position = Vector3(side * 0.30, 2.5, 0)
		horn.rotation.z = side * deg_to_rad(-30.0)
		group.add_child(horn)
	return group

static func _make_cape(color: Color) -> Node3D:
	var group := Node3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(0.83, 0.69, 0.22)
	
	var clasp := MeshInstance3D.new()
	var cbox := BoxMesh.new()
	cbox.size = Vector3(0.92, 0.08, 0.16)
	clasp.mesh = cbox
	clasp.material_override = gold_mat
	clasp.position = Vector3(0, 1.82, -0.15)
	group.add_child(clasp)
	
	var drape := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(0.88, 1.35)
	plane.orientation = PlaneMesh.FACE_Z
	drape.mesh = plane
	drape.material_override = mat
	drape.position = Vector3(0, 1.15, -0.28)
	drape.rotation.x = deg_to_rad(-12.0)
	group.add_child(drape)
	return group

static func _make_fur_collar() -> Node3D:
	var mesh_inst := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.35
	torus.outer_radius = 0.55
	mesh_inst.mesh = torus
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.45, 0.38, 0.30)
	mat.roughness = 1.0
	mesh_inst.material_override = mat
	mesh_inst.position.y = 1.82
	return mesh_inst

static func _make_skirt(color: Color) -> Node3D:
	var mesh_inst := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.58
	cone.height = 0.95
	mesh_inst.mesh = cone
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh_inst.material_override = mat
	mesh_inst.position.y = 0.55
	return mesh_inst

static func _make_goggles() -> Node3D:
	var group := Node3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.72, 0.53, 0.04) # Brass
	mat.metallic = 0.8
	for side in [-1, 1]:
		var lens := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.09
		cyl.bottom_radius = 0.09
		cyl.height = 0.06
		lens.mesh = cyl
		lens.material_override = mat
		lens.position = Vector3(side * 0.14, 2.25, 0.32)
		lens.rotation.x = deg_to_rad(90.0)
		group.add_child(lens)
	return group

static func _make_witch_hat() -> Node3D:
	var group := Node3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.06, 0.16)
	
	var brim := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.55
	cyl.bottom_radius = 0.55
	cyl.height = 0.04
	brim.mesh = cyl
	brim.material_override = mat
	brim.position.y = 2.40
	group.add_child(brim)
	
	var cone := MeshInstance3D.new()
	var cmesh := CylinderMesh.new()
	cmesh.top_radius = 0.0
	cmesh.bottom_radius = 0.30
	cmesh.height = 0.65
	cone.mesh = cmesh
	cone.material_override = mat
	cone.position.y = 2.70
	group.add_child(cone)
	return group

static func _make_flower_crown() -> Node3D:
	var group := Node3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.20, 0.65, 0.25)
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.32
	torus.outer_radius = 0.36
	ring.mesh = torus
	ring.material_override = mat
	ring.position.y = 2.38
	group.add_child(ring)
	return group

static func _make_helmet() -> Node3D:
	var dome := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.37
	sphere.height = 0.45
	dome.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.35, 0.38, 0.42)
	mat.metallic = 0.70
	dome.material_override = mat
	dome.position.y = 2.20
	return dome

static func _make_viking_helmet() -> Node3D:
	var group := _make_helmet()
	var horn_mat := StandardMaterial3D.new()
	horn_mat.albedo_color = Color(0.9, 0.85, 0.75)
	for side in [-1, 1]:
		var horn := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 0.05
		cone.height = 0.30
		horn.mesh = cone
		horn.material_override = horn_mat
		horn.position = Vector3(side * 0.35, 2.35, 0)
		horn.rotation.z = side * deg_to_rad(-40.0)
		group.add_child(horn)
	return group

static func _make_sapper_visor() -> Node3D:
	var group := _make_helmet()
	var visor := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.48, 0.12, 0.08)
	visor.mesh = box
	var vmat := StandardMaterial3D.new()
	vmat.albedo_color = Color(0.85, 0.45, 0.10) # Orange visor
	visor.material_override = vmat
	visor.position = Vector3(0, 2.15, 0.32)
	group.add_child(visor)
	return group

static func _make_bomb_pack() -> Node3D:
	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.6, 0.7, 0.35)
	mesh_inst.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.20, 0.20, 0.20)
	mesh_inst.material_override = mat
	mesh_inst.position = Vector3(0, 1.35, -0.32)
	return mesh_inst

static func _make_scout_hood() -> Node3D:
	var dome := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.38
	sphere.height = 0.48
	dome.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.22, 0.24, 0.18)
	dome.material_override = mat
	dome.position.y = 2.20
	return dome

static func _make_ranger_cap() -> Node3D:
	var group := Node3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.16, 0.31, 0.20)
	var cap := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.0
	cyl.bottom_radius = 0.36
	cyl.height = 0.28
	cap.mesh = cyl
	cap.material_override = mat
	cap.position.y = 2.42
	group.add_child(cap)
	return group

static func _make_quiver() -> Node3D:
	var mesh_inst := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.08
	cyl.bottom_radius = 0.08
	cyl.height = 0.65
	mesh_inst.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.35, 0.24, 0.16)
	mesh_inst.material_override = mat
	mesh_inst.position = Vector3(0.2, 1.45, -0.28)
	mesh_inst.rotation.z = deg_to_rad(-20.0)
	return mesh_inst

static func _make_builder_cap() -> Node3D:
	var cap := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.37
	sphere.height = 0.32
	cap.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 0.65, 0.15) # Yellow Hard Cap
	cap.material_override = mat
	cap.position.y = 2.30
	return cap

static func _make_blueprint_roll() -> Node3D:
	var mesh_inst := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.06
	cyl.bottom_radius = 0.06
	cyl.height = 0.70
	mesh_inst.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.15, 0.35, 0.75) # Blue blueprint
	mesh_inst.material_override = mat
	mesh_inst.position = Vector3(-0.2, 1.40, -0.28)
	mesh_inst.rotation.z = deg_to_rad(30.0)
	return mesh_inst

static func _make_pauldron(side: float, color: Color) -> Node3D:
	var mesh_inst := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.20
	sphere.height = 0.20
	mesh_inst.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = 0.50
	mesh_inst.material_override = mat
	mesh_inst.position = Vector3(side * 0.6, 1.82, 0)
	return mesh_inst

# ─── WEAPONS ──────────────────────────────────────────────────────────────────

static func _make_sword() -> Node3D:
	var group := Node3D.new()
	var blade := MeshInstance3D.new()
	var bbox := BoxMesh.new()
	bbox.size = Vector3(0.07, 0.7, 0.02)
	blade.mesh = bbox
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.85, 0.87, 0.89)
	bmat.metallic = 0.85
	blade.material_override = bmat
	blade.position.y = -0.42
	group.add_child(blade)
	group.position = Vector3(0.02, -0.1, 0.05)
	return group

static func _make_scepter() -> Node3D:
	var group := Node3D.new()
	var staff := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.03
	cyl.bottom_radius = 0.03
	cyl.height = 0.8
	staff.mesh = cyl
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.83, 0.69, 0.22)
	smat.metallic = 0.85
	staff.material_override = smat
	staff.position.y = -0.4
	
	var orb := MeshInstance3D.new()
	var osphere := SphereMesh.new()
	osphere.radius = 0.09
	osphere.height = 0.18
	orb.mesh = osphere
	var omat := StandardMaterial3D.new()
	omat.albedo_color = Color(0.12, 0.65, 0.45) # Emerald orb
	omat.emission_enabled = true
	omat.emission = Color(0.12, 0.65, 0.45)
	orb.material_override = omat
	orb.position.y = 0.05
	
	group.add_child(staff)
	group.add_child(orb)
	group.position = Vector3(0.02, -0.1, 0.05)
	return group

static func _make_spear() -> Node3D:
	var group := Node3D.new()
	var pole := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.025
	cyl.bottom_radius = 0.025
	cyl.height = 1.4
	pole.mesh = cyl
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.35, 0.24, 0.16)
	pole.material_override = pmat
	pole.position.y = -0.6
	
	var tip := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.05
	cone.height = 0.25
	tip.mesh = cone
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.9, 0.85, 0.75) # Bone tip
	tip.material_override = tmat
	tip.position.y = 0.2
	
	group.add_child(pole)
	group.add_child(tip)
	group.position = Vector3(0.02, -0.1, 0.05)
	return group

static func _make_wrench() -> Node3D:
	var group := Node3D.new()
	var body := MeshInstance3D.new()
	var bbox := BoxMesh.new()
	bbox.size = Vector3(0.08, 0.6, 0.04)
	body.mesh = bbox
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.72, 0.53, 0.04) # Heavy Brass Wrench
	mat.metallic = 0.8
	body.material_override = mat
	body.position.y = -0.3
	group.add_child(body)
	group.position = Vector3(0.02, -0.1, 0.05)
	return group

static func _make_magic_staff() -> Node3D:
	var group := Node3D.new()
	var pole := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.03
	cyl.bottom_radius = 0.03
	cyl.height = 1.3
	pole.mesh = cyl
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.18, 0.12, 0.22)
	pole.material_override = pmat
	pole.position.y = -0.55
	
	var orb := MeshInstance3D.new()
	var osphere := SphereMesh.new()
	osphere.radius = 0.11
	osphere.height = 0.22
	orb.mesh = osphere
	var omat := StandardMaterial3D.new()
	omat.albedo_color = Color(0.65, 0.12, 0.75) # Purple Magic Orb
	omat.emission_enabled = true
	omat.emission = Color(0.65, 0.12, 0.75)
	omat.emission_energy_multiplier = 2.0
	orb.material_override = omat
	orb.position.y = 0.15
	
	group.add_child(pole)
	group.add_child(orb)
	group.position = Vector3(0.02, -0.1, 0.05)
	return group

static func _make_flask() -> Node3D:
	var group := Node3D.new()
	var flask := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.12
	sphere.height = 0.24
	flask.mesh = sphere
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.15, 0.75, 0.35) # Glowing Health Potion
	fmat.emission_enabled = true
	fmat.emission = Color(0.15, 0.75, 0.35)
	flask.material_override = fmat
	flask.position.y = -0.2
	group.add_child(flask)
	group.position = Vector3(0.02, -0.1, 0.05)
	return group

static func _make_tower_shield() -> Node3D:
	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.55, 0.9, 0.08)
	mesh_inst.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.25, 0.28, 0.32)
	mat.metallic = 0.75
	mesh_inst.material_override = mat
	mesh_inst.position = Vector3(0, -0.2, 0.2)
	return mesh_inst

static func _make_mace() -> Node3D:
	var group := Node3D.new()
	var handle := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.03
	cyl.bottom_radius = 0.03
	cyl.height = 0.65
	handle.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.35, 0.38, 0.42)
	mat.metallic = 0.8
	handle.material_override = mat
	handle.position.y = -0.3
	
	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.11
	sphere.height = 0.22
	head.mesh = sphere
	head.material_override = mat
	head.position.y = 0.05
	
	group.add_child(handle)
	group.add_child(head)
	group.position = Vector3(0.02, -0.1, 0.05)
	return group

static func _make_axe() -> Node3D:
	var group := Node3D.new()
	var handle := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.025
	cyl.bottom_radius = 0.025
	cyl.height = 0.6
	handle.mesh = cyl
	var hmat := StandardMaterial3D.new()
	hmat.albedo_color = Color(0.35, 0.24, 0.16)
	handle.material_override = hmat
	handle.position.y = -0.3
	
	var blade := MeshInstance3D.new()
	var bbox := BoxMesh.new()
	bbox.size = Vector3(0.24, 0.25, 0.04)
	blade.mesh = bbox
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.75, 0.78, 0.82)
	bmat.metallic = 0.85
	blade.material_override = bmat
	blade.position = Vector3(0.1, 0.0, 0)
	
	group.add_child(handle)
	group.add_child(blade)
	group.position = Vector3(0.02, -0.1, 0.05)
	return group

static func _make_pickaxe() -> Node3D:
	var group := Node3D.new()
	var handle := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.025
	cyl.bottom_radius = 0.025
	cyl.height = 0.7
	handle.mesh = cyl
	var hmat := StandardMaterial3D.new()
	hmat.albedo_color = Color(0.35, 0.24, 0.16)
	handle.material_override = hmat
	handle.position.y = -0.35
	
	var head := MeshInstance3D.new()
	var bbox := BoxMesh.new()
	bbox.size = Vector3(0.45, 0.08, 0.05)
	head.mesh = bbox
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.4, 0.42, 0.45)
	bmat.metallic = 0.8
	head.material_override = bmat
	head.position.y = 0.0
	
	group.add_child(handle)
	group.add_child(head)
	group.position = Vector3(0.02, -0.1, 0.05)
	return group

static func _make_dagger() -> Node3D:
	var group := Node3D.new()
	var blade := MeshInstance3D.new()
	var bbox := BoxMesh.new()
	bbox.size = Vector3(0.04, 0.35, 0.015)
	blade.mesh = bbox
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.85, 0.87, 0.89)
	bmat.metallic = 0.85
	blade.material_override = bmat
	blade.position.y = -0.20
	group.add_child(blade)
	group.position = Vector3(0.02, -0.1, 0.05)
	return group

static func _make_longbow() -> Node3D:
	var group := Node3D.new()
	var bow := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.35
	torus.outer_radius = 0.38
	bow.mesh = torus
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.35, 0.24, 0.16)
	bow.material_override = bmat
	bow.position.y = -0.2
	bow.rotation.z = deg_to_rad(90.0)
	group.add_child(bow)
	group.position = Vector3(0.02, -0.1, 0.05)
	return group

static func _make_construction_hammer() -> Node3D:
	var group := Node3D.new()
	var handle := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.025
	cyl.bottom_radius = 0.025
	cyl.height = 0.5
	handle.mesh = cyl
	var hmat := StandardMaterial3D.new()
	hmat.albedo_color = Color(0.35, 0.24, 0.16)
	handle.material_override = hmat
	handle.position.y = -0.25
	
	var head := MeshInstance3D.new()
	var bbox := BoxMesh.new()
	bbox.size = Vector3(0.2, 0.12, 0.1)
	head.mesh = bbox
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.25, 0.28, 0.3)
	bmat.metallic = 0.75
	head.material_override = bmat
	head.position.y = 0.0
	
	group.add_child(handle)
	group.add_child(head)
	group.position = Vector3(0.02, -0.1, 0.05)
	return group
