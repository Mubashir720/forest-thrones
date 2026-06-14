extends Node

# Active curses: squad_id -> remaining_time (float)
var active_curses: Dictionary = {}

func _ready() -> void:
	# Listen to curse triggers
	EventBus.prisoner_executed.connect(_on_prisoner_executed)
	# EventBus.forest_curse_triggered can be manually emitted or called
	EventBus.forest_curse_triggered.connect(_on_curse_triggered)

func trigger_curse(squad_id: int) -> void:
	var game_manager = get_node_or_null("/root/GameManager")
	if not game_manager or squad_id < 0 or squad_id >= game_manager.squads.size():
		return
		
	var squad = game_manager.squads[squad_id]
	if not squad:
		return
		
	squad.set_meta("is_cursed", true)
	active_curses[squad_id] = 90.0 # 90 seconds duration
	
	EventBus.forest_curse_triggered.emit(squad, 1) # Type 1: Generic/Execution
	print("Forest Curse activated for squad ", squad_id)

func _process(delta: float) -> void:
	var expired_squads = []
	for squad_id in active_curses.keys():
		active_curses[squad_id] -= delta
		if active_curses[squad_id] <= 0.0:
			expired_squads.append(squad_id)
			
	for id in expired_squads:
		active_curses.erase(id)
		var game_manager = get_node_or_null("/root/GameManager")
		if game_manager and id < game_manager.squads.size():
			var squad = game_manager.squads[id]
			if squad:
				squad.set_meta("is_cursed", false)
				EventBus.forest_curse_ended.emit(squad)
				print("Forest Curse ended for squad ", id)

func _on_prisoner_executed(executor, _prisoner) -> void:
	# Triggers Forest Curse on executor's squad
	if is_instance_valid(executor):
		var exec_squad_id = executor.get_meta("squad_id", -1)
		if exec_squad_id != -1:
			trigger_curse(exec_squad_id)

func _on_curse_triggered(squad, _trigger_type: int) -> void:
	# Redraw all members of squad
	if is_instance_valid(squad):
		for member in squad.members:
			if is_instance_valid(member):
				member.call_deferred("queue_redraw")
				# Spawn floating text alert
				var label := Label.new()
				label.text = "CURSED!"
				label.add_theme_font_size_override("font_size", 16)
				label.add_theme_color_override("font_color", Color(0.9, 0.1, 0.1))
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				label.global_position = member.global_position + Vector2(0, -70)
				get_tree().current_scene.add_child(label)
				
				var tween := create_tween()
				tween.tween_property(label, "position:y", label.position.y - 45.0, 1.0)
				tween.tween_property(label, "modulate:a", 0.0, 0.5).set_delay(0.5)
				tween.tween_callback(label.queue_free).set_delay(1.0)
