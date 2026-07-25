extends StaticBody3D

@export var resource_type: Constants.ResourceType = Constants.ResourceType.WOOD
@export var amount := 3
@export var max_hits := 5
@export var respawn_time := 60.0

var current_hits := 0
enum NodeState { AVAILABLE, DEPLETED, RESPAWNING }
var state: NodeState = NodeState.AVAILABLE

var _visual: Node3D = null
var _respawn_timer: float = 0.0

func _ready() -> void:
	current_hits = max_hits
	collision_layer = 1
	collision_mask = 3
	add_to_group("resource_nodes")
	_build_3d_visual()

func _build_3d_visual() -> void:
	_visual = Node3D.new()
	add_child(_visual)
	
	var mat := StandardMaterial3D.new()
	mat.roughness = 0.85
	
	match resource_type:
		Constants.ResourceType.WOOD:
			# Trunk
			mat.albedo_color = Color(0.35, 0.24, 0.16)
			var trunk := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.18; cm.bottom_radius = 0.24; cm.height = 1.3
			trunk.mesh = cm; trunk.material_override = mat
			trunk.position.y = 0.65
			_visual.add_child(trunk)
			# Canopy
			var leaf_mat := StandardMaterial3D.new()
			leaf_mat.albedo_color = Color(0.16, 0.40, 0.23)
			for i in range(3):
				var leaves := MeshInstance3D.new()
				var cone := CylinderMesh.new()
				cone.top_radius = 0.0; cone.bottom_radius = 0.9 * (1.0 - i * 0.22); cone.height = 1.3 * (1.0 - i * 0.22)
				leaves.mesh = cone; leaves.material_override = leaf_mat
				leaves.position.y = 1.5 + i * 0.65
				_visual.add_child(leaves)
			# Collision trunk
			var col := CollisionShape3D.new()
			var cyl := CylinderShape3D.new(); cyl.radius = 0.28; cyl.height = 2.0
			col.shape = cyl; col.position.y = 1.0
			add_child(col)
			
		Constants.ResourceType.STONE:
			mat.albedo_color = Color(0.42, 0.42, 0.40)
			var rock := MeshInstance3D.new()
			var sm := SphereMesh.new(); sm.radius = 0.55; sm.height = 0.80; sm.radial_segments = 6; sm.rings = 4
			rock.mesh = sm; rock.material_override = mat; rock.position.y = 0.42
			_visual.add_child(rock)
			var col := CollisionShape3D.new()
			var sc := SphereShape3D.new(); sc.radius = 0.55
			col.shape = sc; col.position.y = 0.42
			add_child(col)
			
		Constants.ResourceType.FOOD:
			mat.albedo_color = Color(0.20, 0.50, 0.22)
			var bush := MeshInstance3D.new()
			var sm := SphereMesh.new(); sm.radius = 0.50; sm.height = 0.85
			bush.mesh = sm; bush.material_override = mat; bush.position.y = 0.42
			_visual.add_child(bush)
			# Berries
			var berry_mat := StandardMaterial3D.new(); berry_mat.albedo_color = Color(0.85, 0.15, 0.18)
			for i in range(5):
				var berry := MeshInstance3D.new()
				var bm := SphereMesh.new(); bm.radius = 0.07; bm.height = 0.14
				berry.mesh = bm; berry.material_override = berry_mat
				var ang = (i / 5.0) * TAU
				berry.position = Vector3(cos(ang) * 0.40, 0.45 + sin(i) * 0.12, sin(ang) * 0.40)
				_visual.add_child(berry)
			var col := CollisionShape3D.new()
			var sc := SphereShape3D.new(); sc.radius = 0.52
			col.shape = sc; col.position.y = 0.42
			add_child(col)
			
		Constants.ResourceType.METAL:
			mat.albedo_color = Color(0.28, 0.28, 0.28)
			var ore := MeshInstance3D.new()
			var sm := SphereMesh.new(); sm.radius = 0.50; sm.height = 0.75; sm.radial_segments = 5; sm.rings = 3
			ore.mesh = sm; ore.material_override = mat; ore.position.y = 0.38
			_visual.add_child(ore)
			# Gold vein stripe
			var vein_mat := StandardMaterial3D.new(); vein_mat.albedo_color = Color(0.90, 0.72, 0.12); vein_mat.metallic = 0.85
			var vein := MeshInstance3D.new()
			var vbox := BoxMesh.new(); vbox.size = Vector3(0.55, 0.08, 0.22)
			vein.mesh = vbox; vein.material_override = vein_mat; vein.position.y = 0.55
			_visual.add_child(vein)
			var col := CollisionShape3D.new()
			var sc := SphereShape3D.new(); sc.radius = 0.52
			col.shape = sc; col.position.y = 0.38
			add_child(col)
			
		Constants.ResourceType.HERBS:
			mat.albedo_color = Color(0.12, 0.62, 0.32)
			var stem := MeshInstance3D.new()
			var cm := CylinderMesh.new(); cm.top_radius = 0.03; cm.bottom_radius = 0.03; cm.height = 0.55
			stem.mesh = cm; stem.material_override = mat; stem.position.y = 0.28
			_visual.add_child(stem)
			var flower_mat := StandardMaterial3D.new(); flower_mat.albedo_color = Color(0.65, 0.22, 0.75)
			var flower := MeshInstance3D.new()
			var sm := SphereMesh.new(); sm.radius = 0.14; sm.height = 0.28
			flower.mesh = sm; flower.material_override = flower_mat; flower.position.y = 0.62
			_visual.add_child(flower)
			var col := CollisionShape3D.new()
			var cc := CapsuleShape3D.new(); cc.radius = 0.18; cc.height = 0.65
			col.shape = cc; col.position.y = 0.32
			add_child(col)

func _process(delta: float) -> void:
	if state == NodeState.RESPAWNING:
		_respawn_timer -= delta
		if _respawn_timer <= 0.0:
			_respawn()

func try_harvest(player: Node3D) -> bool:
	if state != NodeState.AVAILABLE:
		return false
	current_hits -= 1
	_play_hit_effect()
	if current_hits <= 0:
		_deplete(player)
	return true

func _play_hit_effect() -> void:
	var tween = create_tween()
	tween.tween_property(_visual, "scale", Vector3(1.12, 0.90, 1.12), 0.07)
	tween.tween_property(_visual, "scale", Vector3(1.0, 1.0, 1.0), 0.09)

func _deplete(player: Node3D) -> void:
	state = NodeState.DEPLETED
	if player and player.has_method("add_resource"):
		player.add_resource(resource_type, amount)
	EventBus.resource_harvested.emit(resource_type, amount, global_position)
	_visual.visible = false
	state = NodeState.RESPAWNING
	_respawn_timer = respawn_time

func _respawn() -> void:
	state = NodeState.AVAILABLE
	current_hits = max_hits
	_visual.visible = true
	_visual.scale = Vector3(0.05, 0.05, 0.05)
	var tween = create_tween()
	tween.tween_property(_visual, "scale", Vector3(1.0, 1.0, 1.0), 0.35)
