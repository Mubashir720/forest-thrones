extends CanvasLayer
class_name RansomBoard

# Dictionary of active ransoms: prisoner_node -> { amount, timer, captor_squad_id }
static var active_ransoms: Dictionary = {}

var panel: PanelContainer
var list_vbox: VBoxContainer
var _local_player: CharacterBody2D = null

func _ready() -> void:
	# Register with EventBus
	EventBus.ransom_posted.connect(_on_ransom_posted)
	EventBus.ransom_paid.connect(_on_ransom_paid)
	EventBus.ransom_outbid.connect(_on_ransom_outbid)
	
	# Programmatic UI Setup
	var control := Control.new()
	control.layout_mode = 3
	control.anchors_preset = 15
	control.anchor_right = 1.0
	control.anchor_bottom = 1.0
	add_child(control)
	
	# Dimmed BG
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.4)
	bg.anchors_preset = 15
	bg.anchor_right = 1.0
	bg.anchor_bottom = 1.0
	control.add_child(bg)
	
	# Center Notice Board Panel
	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(460, 360)
	panel.anchors_preset = 8
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.grow_horizontal = 2
	panel.grow_vertical = 2
	control.add_child(panel)
	
	var sb_board = StyleBoxFlat.new()
	sb_board.bg_color = Color(0.24, 0.18, 0.12) # Aged wood background
	sb_board.border_color = Color(0.12, 0.12, 0.15) # Iron frame
	sb_board.border_width_left = 5
	sb_board.border_width_top = 5
	sb_board.border_width_right = 5
	sb_board.border_width_bottom = 5
	sb_board.corner_radius_all = 4
	sb_board.content_margin_left = 16
	sb_board.content_margin_top = 16
	sb_board.content_margin_right = 16
	sb_board.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", sb_board)
	
	var vbox = VBoxContainer.new()
	vbox.theme_override_constants.separation = 12
	panel.add_child(vbox)
	
	# Header
	var title = Label.new()
	title.text = "Ransom Notice Board"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(1.0, 0.9, 0.6))
	vbox.add_child(title)
	
	# Scroll area
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)
	
	var sb_content = StyleBoxFlat.new()
	sb_content.bg_color = Color(0.15, 0.10, 0.06)
	var content_panel = PanelContainer.new()
	content_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_panel.add_theme_stylebox_override("panel", sb_content)
	scroll.add_child(content_panel)
	
	list_vbox = VBoxContainer.new()
	list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_panel.add_child(list_vbox)
	
	# Footer HBox
	var footer = HBoxContainer.new()
	vbox.add_child(footer)
	
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)
	
	var close_btn = Button.new()
	close_btn.text = "Close"
	close_btn.custom_minimum_size = Vector2(100, 30)
	close_btn.pressed.connect(queue_free)
	footer.add_child(close_btn)
	
	# Find local player
	_local_player = get_tree().current_scene.find_child("Player", true, false)
	
	rebuild_list()

func _process(delta: float) -> void:
	# Tick down all active ransoms
	var completed_keys = []
	for prisoner in active_ransoms.keys():
		var data = active_ransoms[prisoner]
		data.timer -= delta
		if data.timer <= 0.0:
			completed_keys.append(prisoner)
			
	for k in completed_keys:
		# Expiry logic: Release prisoner automatically as fallback
		active_ransoms.erase(k)
		if is_instance_valid(k):
			print("Ransom for ", k.name, " expired. Released.")
			if k.has_method("heal"):
				k.stats.reset_stats()
				
	if not completed_keys.is_empty():
		rebuild_list()
		
	# Update timer labels in the UI
	for child in list_vbox.get_children():
		var timer_lbl = child.get_node_or_null("TimerLabel")
		if timer_lbl and child.has_meta("prisoner_ref"):
			var p = child.get_meta("prisoner_ref")
			if active_ransoms.has(p):
				timer_lbl.text = "%ds" % int(active_ransoms[p].timer)

func rebuild_list() -> void:
	for c in list_vbox.get_children():
		c.queue_free()
		
	if active_ransoms.is_empty():
		var empty_lbl = Label.new()
		empty_lbl.text = "\nNo active ransoms posted."
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
		list_vbox.add_child(empty_lbl)
		return
		
	for p in active_ransoms.keys():
		if not is_instance_valid(p):
			continue
		var r_data = active_ransoms[p]
		
		var row = HBoxContainer.new()
		row.custom_minimum_size = Vector2(0, 42)
		row.set_meta("prisoner_ref", p)
		list_vbox.add_child(row)
		
		var name_lbl = Label.new()
		name_lbl.text = "  " + p.name
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_lbl)
		
		var cost_lbl = Label.new()
		cost_lbl.text = "%d Gold  " % r_data.amount
		cost_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
		row.add_child(cost_lbl)
		
		var timer_lbl = Label.new()
		timer_lbl.name = "TimerLabel"
		timer_lbl.text = "%ds  " % int(r_data.timer)
		timer_lbl.custom_minimum_size = Vector2(40, 0)
		row.add_child(timer_lbl)
		
		# Buttons based on relation
		var local_squad_id = _local_player.get_meta("squad_id", -1) if is_instance_valid(_local_player) else -1
		var prisoner_squad_id = p.get_meta("squad_id", -1)
		
		if local_squad_id == prisoner_squad_id:
			# Prisoner is our teammate, we can pay ransom
			var pay_btn = Button.new()
			pay_btn.text = "Pay"
			pay_btn.custom_minimum_size = Vector2(60, 26)
			pay_btn.pressed.connect(func(): pay_ransom_action(p))
			row.add_child(pay_btn)
		elif local_squad_id != r_data.captor_squad_id:
			# Not the captor, not teammate, can outbid at 50% cost to steal
			var outbid_btn = Button.new()
			outbid_btn.text = "Steal"
			outbid_btn.custom_minimum_size = Vector2(60, 26)
			outbid_btn.pressed.connect(func(): outbid_ransom_action(p))
			row.add_child(outbid_btn)
		else:
			# We are the captor
			var captor_lbl = Label.new()
			captor_lbl.text = "(Captor)  "
			captor_lbl.add_theme_color_override("font_color", Color(0.5, 0.7, 0.9))
			row.add_child(captor_lbl)

func pay_ransom_action(prisoner: Node2D) -> void:
	if not active_ransoms.has(prisoner) or not is_instance_valid(_local_player):
		return
	var r_data = active_ransoms[prisoner]
	
	# Attempt to pay
	var game_manager = get_node_or_null("/root/GameManager")
	var local_squad = game_manager.squads[_local_player.get_meta("squad_id", 0)] if game_manager else null
	if not local_squad:
		return
		
	var coin_sys = get_node_or_null("/root/CoinSystem")
	if coin_sys:
		if coin_sys.spend_coins(local_squad, r_data.amount, "ransom"):
			# Transfer money to captor squad
			var captor_squad = game_manager.squads[r_data.captor_squad_id] if game_manager else null
			if captor_squad:
				coin_sys.earn_coins(captor_squad, r_data.amount, "ransom_paid")
			
			EventBus.ransom_paid.emit(local_squad, prisoner, r_data.amount)
			print("Ransom paid successfully!")

func outbid_ransom_action(prisoner: Node2D) -> void:
	if not active_ransoms.has(prisoner) or not is_instance_valid(_local_player):
		return
	var r_data = active_ransoms[prisoner]
	var outbid_cost = int(r_data.amount * 0.5)
	
	var game_manager = get_node_or_null("/root/GameManager")
	var local_squad = game_manager.squads[_local_player.get_meta("squad_id", 0)] if game_manager else null
	if not local_squad:
		return
		
	var coin_sys = get_node_or_null("/root/CoinSystem")
	if coin_sys:
		if coin_sys.spend_coins(local_squad, outbid_cost, "ransom_outbid"):
			EventBus.ransom_outbid.emit(local_squad, prisoner, outbid_cost)
			print("Prisoner stolen outbid successfully!")

# Static API to post a ransom
static func post_ransom(prisoner: Node2D, captor_squad_id: int, amount: int) -> void:
	active_ransoms[prisoner] = {
		"amount": amount,
		"timer": 90.0,
		"captor_squad_id": captor_squad_id
	}
	EventBus.ransom_posted.emit(captor_squad_id, prisoner, amount)

# Event signals
func _on_ransom_posted(_captor_squad_id, _prisoner, _amount: int) -> void:
	rebuild_list()

func _on_ransom_paid(_payer_squad, prisoner, _amount: int) -> void:
	active_ransoms.erase(prisoner)
	# Release prisoner: teleport to their own Hut base
	if is_instance_valid(prisoner):
		var p_squad_id = prisoner.get_meta("squad_id", 0)
		var game_manager = get_node_or_null("/root/GameManager")
		if game_manager:
			var squad = game_manager.squads[p_squad_id]
			if squad and is_instance_valid(squad.hut):
				prisoner.global_position = squad.hut.global_position
			else:
				# Teleport to standard drop zone if no hut
				var world = get_tree().current_scene.find_child("World", true, false)
				if world:
					prisoner.global_position = world.grid_to_world(Vector2i(3,3))
		# Reset HP state to healthy
		if prisoner.stats:
			prisoner.stats.reset_stats()
	rebuild_list()

func _on_ransom_outbid(bidder_squad, prisoner, _amount: int) -> void:
	# Steal prisoner: move captive to bidder squad's cage
	if active_ransoms.has(prisoner):
		var old_data = active_ransoms[prisoner]
		# Find cage in bidder squad structures
		var cage = null
		for struct in bidder_squad.structures:
			if is_instance_valid(struct) and (struct.data.structure_name == "Basic Cage" or struct.data.structure_name == "Full Cage") and struct.state == struct.StructureState.ACTIVE:
				cage = struct
				break
		
		# Update ransom data captor to bidder squad
		active_ransoms[prisoner] = {
			"amount": old_data.amount,
			"timer": old_data.timer, # Keep existing countdown
			"captor_squad_id": bidder_squad.squad_id
		}
		
		if cage and is_instance_valid(prisoner):
			prisoner.global_position = cage.global_position
			print("Prisoner stolen and relocated to squad ", bidder_squad.squad_id, " cage.")
	rebuild_list()
