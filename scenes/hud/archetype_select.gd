extends CanvasLayer

# ─── Archetype data registry (GDD §4) ─────────────────────────────────────────
const ARCHETYPE_MAP := {
	Constants.Role.KING: [
		{
			"name": "Warlord",
			"active": "Rally Cry: squad within 10 tiles +20% speed+dmg for 8s (45s CD)",
			"passive": "War Banner: place flag — +15% squad damage within 8 tiles",
			"color": Color(0.9, 0.7, 0.1),
			"script": "res://scenes/roles/archetypes/warlord.gd"
		},
		{
			"name": "Regent",
			"active": "Tax Edict: all coin sources +50% for 20 seconds (90s CD)",
			"passive": "Stockpile: carry 50% more resources",
			"color": Color(0.8, 0.6, 0.2),
			"script": "res://scenes/roles/archetypes/regent.gd"
		},
		{
			"name": "Beastlord",
			"active": "Tame wild animals. Tamed beast stats +30%",
			"passive": "Pack Leader: +15% move speed while companion lives",
			"color": Color(0.5, 0.3, 0.1),
			"script": "res://scenes/roles/archetypes/beastlord.gd"
		}
	],
	Constants.Role.QUEEN: [
		{
			"name": "Engineer",
			"active": "Overclock: squad builds 50% time for 15s (60s CD)",
			"passive": "Trap Master: traps +40% dmg, build 2x faster",
			"color": Color(0.2, 0.6, 0.9),
			"script": "res://scenes/roles/archetypes/engineer.gd"
		},
		{
			"name": "Witch",
			"active": "Hex: target −30% speed −20% dmg for 10s (30s CD)",
			"passive": "Curse Ward: once per match auto-removes Forest Curse",
			"color": Color(0.6, 0.1, 0.8),
			"script": "res://scenes/roles/archetypes/witch.gd"
		},
		{
			"name": "Herbalist",
			"active": "Brew: potion from 2 herbs instead of 3, restores 35 HP",
			"passive": "Mend: squadmates within 5 tiles of base regen +2 HP/s",
			"color": Color(0.2, 0.75, 0.35),
			"script": "res://scenes/roles/archetypes/herbalist.gd"
		}
	],
	Constants.Role.SOLDIER_A: [
		{
			"name": "Guardian",
			"active": "Shield Wall: hold to block 60% incoming melee, cannot attack",
			"passive": "Taunt: every 40s force nearest enemy to attack you for 5s",
			"color": Color(0.2, 0.4, 0.85),
			"script": "res://scenes/roles/archetypes/guardian.gd"
		},
		{
			"name": "Berserker",
			"active": "Frenzy: 6s double attack speed, knockback-immune (2 min CD)",
			"passive": "Bloodlust: +5% dmg per kill, stacks to +40%",
			"color": Color(0.85, 0.15, 0.15),
			"script": "res://scenes/roles/archetypes/berserker.gd"
		},
		{
			"name": "Sapper",
			"active": "Demolish: destroy any structure in 3 seconds (20s CD)",
			"passive": "Trap Disarm: safely remove enemy bear traps",
			"color": Color(0.55, 0.55, 0.55),
			"script": "res://scenes/roles/archetypes/sapper.gd"
		}
	],
	Constants.Role.SOLDIER_B: [
		{
			"name": "Scout",
			"active": "Flare: reveal all enemies within 20 tiles on minimap for 30s",
			"passive": "Stealth: invisible on enemy minimap when not attacking",
			"color": Color(0.15, 0.75, 0.42),
			"script": "res://scenes/roles/archetypes/scout.gd"
		},
		{
			"name": "Archer",
			"active": "Volley: fire 3 arrows simultaneously in a spread (4s CD)",
			"passive": "Eagle Eye: +50% ranged damage at 6+ tile range",
			"color": Color(0.75, 0.55, 0.15),
			"script": "res://scenes/roles/archetypes/archer.gd"
		},
		{
			"name": "Builder",
			"active": "Rapid Build: all structures 3x faster, can build while moving",
			"passive": "Blueprint: copy enemy structure, build for 50% cost",
			"color": Color(0.45, 0.32, 0.15),
			"script": "res://scenes/roles/archetypes/builder.gd"
		}
	]
}

# Role display names
const ROLE_NAMES := {
	Constants.Role.KING: "KING",
	Constants.Role.QUEEN: "QUEEN",
	Constants.Role.SOLDIER_A: "SOLDIER A",
	Constants.Role.SOLDIER_B: "SOLDIER B",
}

var _player_role: Constants.Role = Constants.Role.SOLDIER_A
var _player_ref: CharacterBody2D = null
var _selected_archetype: Dictionary = {}
var _countdown := 30.0
var _cards: Array = []

signal archetype_selected(archetype_data: Dictionary, player: CharacterBody2D)

# ─── Setup ────────────────────────────────────────────────────────────────────
func show_for_player(player: CharacterBody2D, role: Constants.Role) -> void:
	_player_ref = player
	_player_role = role
	_countdown = 30.0
	visible = true
	_build_ui()

func _build_ui() -> void:
	# Clear existing UI children
	for child in get_children():
		child.queue_free()
	_cards.clear()

	# Dark full-screen background
	var bg = ColorRect.new()
	bg.color = Color(0.06, 0.06, 0.10, 0.92)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Root layout
	var vbox = VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(vbox)

	# Role header
	var role_label = Label.new()
	role_label.text = "YOU ARE THE " + ROLE_NAMES.get(_player_role, "PLAYER")
	role_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	role_label.add_theme_font_size_override("font_size", 36)
	role_label.add_theme_color_override("font_color", Color(0.95, 0.82, 0.2))
	vbox.add_child(role_label)

	# Subtitle
	var subtitle = Label.new()
	subtitle.text = "Choose Your Archetype"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75))
	vbox.add_child(subtitle)

	vbox.add_child(_spacer(24))

	# Cards row
	var hbox = HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 24)
	vbox.add_child(hbox)

	var archetypes = ARCHETYPE_MAP.get(_player_role, [])
	for i in range(archetypes.size()):
		var card = _make_card(archetypes[i], i)
		hbox.add_child(card)
		_cards.append(card)

	vbox.add_child(_spacer(24))

	# Description panel
	var desc_panel = PanelContainer.new()
	desc_panel.custom_minimum_size = Vector2(600, 80)
	vbox.add_child(desc_panel)
	var desc_label = Label.new()
	desc_label.name = "DescLabel"
	desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	desc_label.text = "Hover a card to preview abilities"
	desc_label.add_theme_font_size_override("font_size", 15)
	desc_label.add_theme_color_override("font_color", Color.WHITE)
	desc_panel.add_child(desc_label)

	vbox.add_child(_spacer(20))

	# Confirm button
	var confirm_btn = Button.new()
	confirm_btn.text = "LOCK IN"
	confirm_btn.custom_minimum_size = Vector2(200, 52)
	confirm_btn.add_theme_font_size_override("font_size", 22)
	confirm_btn.add_theme_color_override("font_color", Color.WHITE)
	confirm_btn.pressed.connect(_on_confirm_pressed)
	vbox.add_child(confirm_btn)

	vbox.add_child(_spacer(12))

	# Countdown label
	var timer_label = Label.new()
	timer_label.name = "TimerLabel"
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_label.add_theme_font_size_override("font_size", 18)
	timer_label.add_theme_color_override("font_color", Color(0.9, 0.5, 0.2))
	timer_label.text = "Auto-selects in 30s"
	vbox.add_child(timer_label)

	# Auto-select first by default
	if not _cards.is_empty():
		_select_card(0)

func _make_card(data: Dictionary, idx: int) -> PanelContainer:
	var card = PanelContainer.new()
	card.custom_minimum_size = Vector2(200, 260)
	card.set_meta("archetype_data", data)
	card.set_meta("card_index", idx)

	var vb = VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(vb)

	# Archetype icon (colored circle placeholder)
	var icon_rect = ColorRect.new()
	icon_rect.color = data.get("color", Color.WHITE)
	icon_rect.custom_minimum_size = Vector2(80, 80)
	vb.add_child(icon_rect)

	vb.add_child(_spacer(8))

	var name_lbl = Label.new()
	name_lbl.text = data.get("name", "?")
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", 20)
	name_lbl.add_theme_color_override("font_color", Color.WHITE)
	vb.add_child(name_lbl)

	vb.add_child(_spacer(8))

	var active_lbl = Label.new()
	active_lbl.text = "⚡ " + data.get("active", "").left(60) + "…"
	active_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	active_lbl.add_theme_font_size_override("font_size", 11)
	active_lbl.add_theme_color_override("font_color", Color(0.9, 0.9, 0.5))
	vb.add_child(active_lbl)

	vb.add_child(_spacer(4))

	var passive_lbl = Label.new()
	passive_lbl.text = "🛡 " + data.get("passive", "").left(60) + "…"
	passive_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	passive_lbl.add_theme_font_size_override("font_size", 11)
	passive_lbl.add_theme_color_override("font_color", Color(0.6, 0.9, 0.6))
	vb.add_child(passive_lbl)

	# Hover-detect button overlay
	var btn = Button.new()
	btn.flat = true
	btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	btn.pressed.connect(_select_card.bind(idx))
	btn.mouse_entered.connect(_on_card_hovered.bind(data))
	card.add_child(btn)

	return card

func _on_card_hovered(data: Dictionary) -> void:
	var desc = find_child("DescLabel", true, false)
	if desc:
		desc.text = "⚡ ACTIVE: " + data.get("active", "") + "\n🛡 PASSIVE: " + data.get("passive", "")

func _select_card(idx: int) -> void:
	var archetypes = ARCHETYPE_MAP.get(_player_role, [])
	if idx >= archetypes.size():
		return
	_selected_archetype = archetypes[idx]

	# Visual highlight
	for i in range(_cards.size()):
		var style = StyleBoxFlat.new()
		if i == idx:
			style.bg_color = Color(0.2, 0.2, 0.35)
			style.border_color = Color(0.95, 0.82, 0.2)
			style.border_width_left = 3
			style.border_width_right = 3
			style.border_width_top = 3
			style.border_width_bottom = 3
		else:
			style.bg_color = Color(0.10, 0.10, 0.14)
			style.border_color = Color(0.3, 0.3, 0.3)
		_cards[i].add_theme_stylebox_override("panel", style)

func _on_confirm_pressed() -> void:
	if _selected_archetype.is_empty():
		return
	_apply_archetype()

func _apply_archetype() -> void:
	if not is_instance_valid(_player_ref):
		return
	var archetype_data = _selected_archetype
	_player_ref.archetype = archetype_data.get("name", "")
	# Instantiate archetype script and attach to player
	var script_path = archetype_data.get("script", "")
	if script_path != "" and ResourceLoader.exists(script_path):
		var ability = load(script_path).new()
		ability.owner_player = _player_ref
		_player_ref.add_child(ability)
		if ability.has_method("apply_passive"):
			ability.apply_passive()
	archetype_selected.emit(archetype_data, _player_ref)
	queue_free()

func _process(delta: float) -> void:
	if not visible:
		return
	_countdown -= delta
	var timer_label = find_child("TimerLabel", true, false)
	if timer_label:
		timer_label.text = "Auto-selects in %d s" % max(0, int(_countdown))
	if _countdown <= 0.0:
		_on_confirm_pressed()

func _spacer(height: int) -> Control:
	var s = Control.new()
	s.custom_minimum_size = Vector2(0, height)
	return s
