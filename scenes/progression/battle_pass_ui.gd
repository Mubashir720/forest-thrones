extends CanvasLayer

var current_tier := 1
var unlocked_free_tiers: Dictionary = {}
var unlocked_premium_tiers: Dictionary = {}
var list_vbox: VBoxContainer
var status_lbl: Label
var _player: CharacterBody2D = null

func _ready() -> void:
	_player = get_tree().current_scene.find_child("Player", true, false)
	
	# Programmatic UI
	var control := Control.new()
	control.layout_mode = 3
	control.anchors_preset = 15
	control.anchor_right = 1.0
	control.anchor_bottom = 1.0
	add_child(control)
	
	# Dark BG
	var bg = ColorRect.new()
	bg.color = Color(0.06, 0.05, 0.08, 0.96)
	bg.anchors_preset = 15
	bg.anchor_right = 1.0
	bg.anchor_bottom = 1.0
	control.add_child(bg)
	
	# Center Panel
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(520, 420)
	panel.anchors_preset = 8
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.grow_horizontal = 2
	panel.grow_vertical = 2
	control.add_child(panel)
	
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.12, 0.08, 0.14) # Royal dark purple
	sb.border_color = Color(0.8, 0.5, 0.9) # Light purple highlight
	sb.border_width_left = 4
	sb.border_width_top = 4
	sb.border_width_right = 4
	sb.border_width_bottom = 4
	sb.corner_radius_all = 6
	sb.content_margin_left = 16
	sb.content_margin_top = 16
	sb.content_margin_right = 16
	sb.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", sb)
	
	var vbox = VBoxContainer.new()
	vbox.theme_override_constants.separation = 10
	panel.add_child(vbox)
	
	# Header
	var title = Label.new()
	title.text = "FOREST SURVIVAL BATTLE PASS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	vbox.add_child(title)
	
	# Subtitle/tier tracker
	status_lbl = Label.new()
	status_lbl.text = "Your Battle Pass Tier: %d" % current_tier
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_lbl.add_theme_font_size_override("font_size", 12)
	vbox.add_child(status_lbl)
	
	# Earn XP cheat button
	var cheat_btn = Button.new()
	cheat_btn.text = "Earn BP XP (+1 Tier level)"
	cheat_btn.pressed.connect(_on_cheat_pressed)
	vbox.add_child(cheat_btn)
	
	# Scrollable grid list
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)
	
	var sb_scroll = StyleBoxFlat.new()
	sb_scroll.bg_color = Color(0.06, 0.04, 0.07)
	var content_panel = PanelContainer.new()
	content_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_panel.add_theme_stylebox_override("panel", sb_scroll)
	scroll.add_child(content_panel)
	
	list_vbox = VBoxContainer.new()
	list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_panel.add_child(list_vbox)
	
	# Close button
	var close_btn = Button.new()
	close_btn.text = "Close"
	close_btn.pressed.connect(queue_free)
	vbox.add_child(close_btn)
	
	# Generate 50 tiers list
	rebuild_tiers_list()

func rebuild_tiers_list() -> void:
	for c in list_vbox.get_children():
		c.queue_free()
		
	# Header labels row
	var header_row = HBoxContainer.new()
	list_vbox.add_child(header_row)
	
	var h1 = Label.new()
	h1.text = " Tier"
	h1.custom_minimum_size = Vector2(60, 0)
	header_row.add_child(h1)
	
	var h2 = Label.new()
	h2.text = "Free Rewards Track"
	h2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(h2)
	
	var h3 = Label.new()
	h3.text = "Premium Rewards Track"
	h3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(h3)
	
	# Tiers 1 to 50
	for i in range(1, 51):
		var row = HBoxContainer.new()
		row.custom_minimum_size = Vector2(0, 36)
		list_vbox.add_child(row)
		
		# Tier Number
		var tier_lbl = Label.new()
		tier_lbl.text = " Tier %d" % i
		tier_lbl.custom_minimum_size = Vector2(60, 0)
		if i > current_tier:
			tier_lbl.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
		else:
			tier_lbl.add_theme_color_override("font_color", Color(0.2, 0.8, 0.2))
		row.add_child(tier_lbl)
		
		# Free Item
		var free_btn = Button.new()
		free_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		free_btn.custom_minimum_size = Vector2(0, 26)
		
		var free_name = get_free_item_name(i)
		free_btn.text = free_name
		if i > current_tier:
			free_btn.disabled = true
		elif unlocked_free_tiers.has(i):
			free_btn.text = free_name + " (Claimed)"
			free_btn.disabled = true
			
		free_btn.pressed.connect(func(): claim_free_reward(i))
		row.add_child(free_btn)
		
		# Premium Item
		var prem_btn = Button.new()
		prem_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		prem_btn.custom_minimum_size = Vector2(0, 26)
		
		var prem_name = get_premium_item_name(i)
		prem_btn.text = prem_name
		if i > current_tier:
			prem_btn.disabled = true
		elif unlocked_premium_tiers.has(i):
			prem_btn.text = prem_name + " (Claimed)"
			prem_btn.disabled = true
			
		prem_btn.pressed.connect(func(): claim_premium_reward(i))
		row.add_child(prem_btn)

func get_free_item_name(tier: int) -> String:
	var items = ["+10 Wood", "+5 Gold", "+5 Stone", "+10 Arrows", "+2 Food", "+1 Metal", "Wood Wall Blueprint", "Bandage pack", "Tavern Sign Badge", "Wild Herbs x3"]
	return items[tier % items.size()]

func get_premium_item_name(tier: int) -> String:
	var skins = ["Forest King Skin", "Golden Sword skin", "Vampire Queen Cape", "Shadow Dagger", "Antler Stag companion", "Obsidian Stone wall", "Sapper Dynamite skin", "Royal Crown badge", "Mutant Wolf summon", "Gladiator shield"]
	return skins[tier % skins.size()]

func claim_free_reward(tier: int) -> void:
	if tier > current_tier or unlocked_free_tiers.has(tier):
		return
		
	unlocked_free_tiers[tier] = true
	# Simulate giving reward to player
	if is_instance_valid(_player):
		_player.coins += 10
		_player.add_resource(Constants.ResourceType.WOOD, 10)
		_player.call_deferred("queue_redraw")
		
	print("Claimed Free Reward Tier ", tier)
	_spawn_floating_text("Claimed Free Tier %d!" % tier, Color(0.2, 0.9, 0.3))
	rebuild_tiers_list()

func claim_premium_reward(tier: int) -> void:
	if tier > current_tier or unlocked_premium_tiers.has(tier):
		return
		
	unlocked_premium_tiers[tier] = true
	# Simulate giving reward to player
	if is_instance_valid(_player):
		_player.coins += 25
		_player.call_deferred("queue_redraw")
		
	print("Claimed Premium Reward Tier ", tier)
	_spawn_floating_text("Claimed Premium Tier %d!" % tier, Color(0.8, 0.3, 0.9))
	rebuild_tiers_list()

func _on_cheat_pressed() -> void:
	current_tier = min(50, current_tier + 1)
	status_lbl.text = "Your Battle Pass Tier: %d" % current_tier
	rebuild_tiers_list()

func _spawn_floating_text(text_str: String, color: Color) -> void:
	var label := Label.new()
	label.text = text_str
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.global_position = get_viewport().get_mouse_position() + Vector2(-60, -20)
	get_tree().current_scene.add_child(label)
	
	var tween := create_tween()
	tween.tween_property(label, "position:y", label.position.y - 35.0, 0.8)
	tween.tween_property(label, "modulate:a", 0.0, 0.5).set_delay(0.3)
	tween.tween_callback(label.queue_free).set_delay(0.8)
