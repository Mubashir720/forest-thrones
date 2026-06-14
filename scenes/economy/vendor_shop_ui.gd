extends CanvasLayer

var _player: CharacterBody2D = null
var _is_black_market := false

# UI Nodes
var panel: PanelContainer
var tab_buy: ScrollContainer
var tab_sell: ScrollContainer
var buy_btn: Button
var sell_btn: Button
var coin_lbl: Label
var title_lbl: Label

func open_for_player(player: CharacterBody2D, is_black_market: bool = false) -> void:
	_player = player
	_is_black_market = is_black_market
	visible = true
	
	if is_instance_valid(_player):
		_player.velocity = Vector2.ZERO
		if _player.state_machine:
			_player.state_machine.transition_to("idle")
			
	# Rebuild the grids dynamically based on merchant type
	_rebuild_shop()
	update_ui()

func _ready() -> void:
	# UI container hierarchy will be created dynamically in _rebuild_shop
	pass

func _rebuild_shop() -> void:
	# Clear existing children if any
	for c in get_children():
		c.queue_free()
		
	var control := Control.new()
	control.layout_mode = 3
	control.anchors_preset = 15
	control.anchor_right = 1.0
	control.anchor_bottom = 1.0
	add_child(control)
	
	# Dimmed background
	var bg_dim = ColorRect.new()
	bg_dim.color = Color(0, 0, 0, 0.45)
	bg_dim.anchors_preset = 15
	bg_dim.anchor_right = 1.0
	bg_dim.anchor_bottom = 1.0
	control.add_child(bg_dim)
	
	# Main Dialog Panel
	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(480, 380)
	panel.anchors_preset = 8
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.grow_horizontal = 2
	panel.grow_vertical = 2
	control.add_child(panel)
	
	# Style panel
	var sb_panel = StyleBoxFlat.new()
	if _is_black_market:
		sb_panel.bg_color = Color(0.1, 0.08, 0.12) # Shady purple-grey
		sb_panel.border_color = Color(0.4, 0.15, 0.4) # Glowing purple border
	else:
		sb_panel.bg_color = Color(0.18, 0.12, 0.08) # Aged wood
		sb_panel.border_color = Color(0.32, 0.32, 0.35) # Iron frame
		
	sb_panel.border_width_left = 4
	sb_panel.border_width_top = 4
	sb_panel.border_width_right = 4
	sb_panel.border_width_bottom = 4
	sb_panel.corner_radius_all = 8
	sb_panel.content_margin_left = 12
	sb_panel.content_margin_top = 12
	sb_panel.content_margin_right = 12
	sb_panel.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", sb_panel)
	
	var vbox := VBoxContainer.new()
	vbox.theme_override_constants.separation = 10
	panel.add_child(vbox)
	
	# Title
	title_lbl = Label.new()
	title_lbl.text = "Black Market Wares" if _is_black_market else "Merchant's Wares"
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 20)
	title_lbl.add_theme_color_override("font_color", Color(0.8, 0.4, 1.0) if _is_black_market else Color(1.0, 0.9, 0.6))
	vbox.add_child(title_lbl)
	
	# Tabs
	var tabs_hbox = HBoxContainer.new()
	tabs_hbox.alignment = HBoxContainer.ALIGNMENT_CENTER
	vbox.add_child(tabs_hbox)
	
	buy_btn = Button.new()
	buy_btn.text = "Buy Premium Items" if _is_black_market else "Buy Wares"
	buy_btn.custom_minimum_size = Vector2(160, 30)
	buy_btn.pressed.connect(_on_buy_tab_selected)
	tabs_hbox.add_child(buy_btn)
	
	if not _is_black_market:
		sell_btn = Button.new()
		sell_btn.text = "Sell Resources"
		sell_btn.custom_minimum_size = Vector2(160, 30)
		sell_btn.pressed.connect(_on_sell_tab_selected)
		tabs_hbox.add_child(sell_btn)
	
	# Content area
	var content_panel = PanelContainer.new()
	content_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sb_content = StyleBoxFlat.new()
	sb_content.bg_color = Color(0.06, 0.05, 0.08) if _is_black_market else Color(0.12, 0.08, 0.05)
	content_panel.add_theme_stylebox_override("panel", sb_content)
	vbox.add_child(content_panel)
	
	# Buy Grid
	tab_buy = ScrollContainer.new()
	tab_buy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_buy.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_panel.add_child(tab_buy)
	
	var buy_vbox = VBoxContainer.new()
	buy_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_buy.add_child(buy_vbox)
	
	if _is_black_market:
		# Black Market wares
		_add_buy_item(buy_vbox, "Metal (Rare resource)", 15, func(): _buy_resource(Constants.ResourceType.METAL, 1, 15))
		_add_buy_item(buy_vbox, "Beast Bait (Taming helper)", 25, func(): _buy_beast_bait(25))
		_add_buy_item(buy_vbox, "Advanced Sword (+22 Dmg, Knockback)", 45, func(): _buy_weapon("res://scenes/combat/weapons/sword.gd", 45, true))
		_add_buy_item(buy_vbox, "Advanced Bow (Pierces targets)", 40, func(): _buy_weapon("res://scenes/combat/weapons/bow.gd", 40, true))
	else:
		# Standard wares
		_add_buy_item(buy_vbox, "Food (Restores 40 Hunger)", 5, func(): _buy_stat("hunger", 40, 5))
		_add_buy_item(buy_vbox, "Water (Restores 40 Thirst)", 3, func(): _buy_stat("thirst", 40, 3))
		_add_buy_item(buy_vbox, "Bandage (Heals 25 HP)", 8, func(): _buy_stat("heal", 25, 8))
		_add_buy_item(buy_vbox, "Basic Sword", 20, func(): _buy_weapon("res://scenes/combat/weapons/sword.gd", 20, false))
		_add_buy_item(buy_vbox, "Arrows x10", 10, func(): _buy_resource(Constants.ResourceType.HERBS, 10, 10)) # map to herbs/ammo for simplicity
		
	# Sell Grid (vendors only)
	if not _is_black_market:
		tab_sell = ScrollContainer.new()
		tab_sell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab_sell.size_flags_vertical = Control.SIZE_EXPAND_FILL
		tab_sell.visible = false
		content_panel.add_child(tab_sell)
		
		var sell_vbox = VBoxContainer.new()
		sell_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab_sell.add_child(sell_vbox)
		
		_add_sell_item(sell_vbox, "Wood", Constants.ResourceType.WOOD, 1)
		_add_sell_item(sell_vbox, "Stone", Constants.ResourceType.STONE, 1)
		_add_sell_item(sell_vbox, "Food", Constants.ResourceType.FOOD, 2)
		_add_sell_item(sell_vbox, "Herbs", Constants.ResourceType.HERBS, 3)
		_add_sell_item(sell_vbox, "Metal", Constants.ResourceType.METAL, 5)
		
	# Footer
	var footer_hbox = HBoxContainer.new()
	vbox.add_child(footer_hbox)
	
	coin_lbl = Label.new()
	coin_lbl.text = "Your Gold: 0"
	coin_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coin_lbl.add_theme_font_size_override("font_size", 14)
	coin_lbl.add_theme_color_override("font_color", Color(1.0, 0.84, 0.0))
	footer_hbox.add_child(coin_lbl)
	
	var close_btn = Button.new()
	close_btn.text = "Close"
	close_btn.custom_minimum_size = Vector2(100, 30)
	close_btn.pressed.connect(queue_free)
	footer_hbox.add_child(close_btn)
	
	_on_buy_tab_selected()

func _add_buy_item(parent: Control, item_name: String, cost: int, buy_action: Callable) -> void:
	var item_hbox = HBoxContainer.new()
	item_hbox.custom_minimum_size = Vector2(0, 40)
	parent.add_child(item_hbox)
	
	var lbl = Label.new()
	lbl.text = "  " + item_name
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item_hbox.add_child(lbl)
	
	var price_lbl = Label.new()
	price_lbl.text = "%d Gold  " % cost
	price_lbl.add_theme_color_override("font_color", Color(1, 0.8, 0.2))
	item_hbox.add_child(price_lbl)
	
	var btn = Button.new()
	btn.text = "Buy"
	btn.custom_minimum_size = Vector2(60, 26)
	btn.pressed.connect(buy_action)
	item_hbox.add_child(btn)

func _add_sell_item(parent: Control, res_name: String, type: Constants.ResourceType, payout: int) -> void:
	var item_hbox = HBoxContainer.new()
	item_hbox.custom_minimum_size = Vector2(0, 40)
	parent.add_child(item_hbox)
	
	var lbl = Label.new()
	lbl.text = "  " + res_name
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item_hbox.add_child(lbl)
	
	var payout_lbl = Label.new()
	payout_lbl.text = "+%d Gold  " % payout
	payout_lbl.add_theme_color_override("font_color", Color(0.2, 0.8, 0.2))
	item_hbox.add_child(payout_lbl)
	
	var btn = Button.new()
	btn.text = "Sell"
	btn.custom_minimum_size = Vector2(60, 26)
	btn.pressed.connect(func(): _sell_resource(type, payout))
	item_hbox.add_child(btn)

func _on_buy_tab_selected() -> void:
	tab_buy.visible = true
	if tab_sell:
		tab_sell.visible = false
	buy_btn.add_theme_color_override("font_color", Color(1.0, 0.9, 0.6))
	if sell_btn:
		sell_btn.remove_theme_color_override("font_color")

func _on_sell_tab_selected() -> void:
	if tab_sell:
		tab_buy.visible = false
		tab_sell.visible = true
		sell_btn.add_theme_color_override("font_color", Color(1.0, 0.9, 0.6))
		buy_btn.remove_theme_color_override("font_color")

func update_ui() -> void:
	if is_instance_valid(_player):
		coin_lbl.text = "Your Gold: %d" % _player.coins

func _buy_stat(stat_type: String, amount: float, cost: int) -> void:
	if not is_instance_valid(_player) or _player.coins < cost:
		print("Insufficient Gold!")
		return
	_player.coins -= cost
	
	match stat_type:
		"hunger":
			_player.stats.consume_food(amount)
		"thirst":
			_player.stats.consume_water(amount)
		"heal":
			_player.stats.heal(amount)
			
	update_ui()
	print("Bought and consumed ", stat_type, ". Player Gold: ", _player.coins)

func _buy_weapon(weapon_path: String, cost: int, upgraded: bool) -> void:
	if not is_instance_valid(_player) or _player.coins < cost:
		print("Insufficient Gold!")
		return
	_player.coins -= cost
	
	var weapon_script = load(weapon_path)
	if weapon_script:
		var weapon = weapon_script.new()
		if upgraded and "damage" in weapon:
			weapon.damage += 7.0 # Upgrade bonus
		_player.equip_weapon(weapon)
		
	update_ui()
	print("Bought weapon (upgraded:", upgraded, "). Player Gold: ", _player.coins)

func _buy_resource(type: Constants.ResourceType, amount: int, cost: int) -> void:
	if not is_instance_valid(_player) or _player.coins < cost:
		print("Insufficient Gold!")
		return
	_player.coins -= cost
	_player.add_resource(type, amount)
	update_ui()

func _buy_beast_bait(cost: int) -> void:
	if not is_instance_valid(_player) or _player.coins < cost:
		print("Insufficient Gold!")
		return
	_player.coins -= cost
	_player.set_meta("has_beast_bait", true)
	update_ui()
	print("Bought Beast Bait! Useful for taming in Phase 6.")

func _sell_resource(type: Constants.ResourceType, payout: int) -> void:
	if not is_instance_valid(_player) or _player.inventory.get(type, 0) <= 0:
		print("No resource to sell!")
		return
		
	_player.inventory[type] -= 1
	_player.coins += payout
	update_ui()
	print("Sold 1 resource. Player Gold: ", _player.coins)
