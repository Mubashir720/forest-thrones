extends Node

var match_time := 0.0
var game_state: Constants.GameState = Constants.GameState.LOADING
var current_day_time := 0.33 # Start in morning (0.0 = midnight, 0.5 = midday)
var squads: Array = []

var _last_emitted_tick := -1

func _ready() -> void:
	# Auto-start match for local play/testing when main scene loads
	call_deferred("start_match")
	
	# Instantiate Mutation Wave controller
	var wave_ctrl = load("res://scenes/beasts/mutation_wave.gd").new()
	wave_ctrl.name = "MutationWaveController"
	add_child(wave_ctrl)
	
	# Instantiate Forest Curse controller
	var curse_ctrl = load("res://scenes/curse/forest_curse.gd").new()
	curse_ctrl.name = "ForestCurseController"
	add_child(curse_ctrl)
	
	# Instantiate Zone Shrink controller
	var shrink_ctrl = load("res://scenes/zone_shrink/zone_shrink.gd").new()
	shrink_ctrl.name = "ZoneShrinkController"
	add_child(shrink_ctrl)
	
	# Instantiate Moments Engine controller
	var moments_ctrl = load("res://scenes/moments/moments_engine.gd").new()
	moments_ctrl.name = "MomentsEngineController"
	add_child(moments_ctrl)





func start_match() -> void:
	game_state = Constants.GameState.PLAYING
	match_time = 0.0
	_last_emitted_tick = -1
	EventBus.match_started.emit()

func _process(delta: float) -> void:
	if game_state != Constants.GameState.PLAYING:
		return
		
	# Advance match time
	match_time += delta
	
	# Emit match tick every second
	var current_tick = int(match_time)
	if current_tick > _last_emitted_tick:
		_last_emitted_tick = current_tick
		EventBus.match_tick.emit(current_tick)
		_check_timeline_events(current_tick)
		
	# Day/Night time progression (720 seconds full cycle)
	var cycle_speed = 1.0 / Constants.FULL_CYCLE
	current_day_time = fmod(current_day_time + delta * cycle_speed, 1.0)

func _check_timeline_events(tick: int) -> void:
	# GDD Timeline triggers (tick in seconds)
	
	# Mutation Wave 1: Min 8:00 (480s)
	if tick == 480:
		EventBus.mutation_wave_started.emit(1)
		spawn_black_market()
		
	# Mutation Wave 2: Min 16:00 (960s)
	elif tick == 960:
		EventBus.mutation_wave_started.emit(2)
		spawn_black_market()
		
	# Shipment Crate Drop 1: Min 10:00 (600s)
	elif tick == 600:
		spawn_shipment_crate()
		
	# Shipment Crate Drop 2: Min 20:00 (1200s)
	elif tick == 1200:
		spawn_shipment_crate()
		
	# Zone Shrink Starts: Min 17:00 (1020s)
	elif tick == int(Constants.ZONE_SHRINK_START):
		EventBus.zone_shrink_started.emit()
		
	# Win condition check when match duration is reached
	if match_time >= Constants.MATCH_DURATION:
		end_match()

func end_match() -> void:
	game_state = Constants.GameState.POST_MATCH
	var winning_squad = _evaluate_winning_squad()
	EventBus.match_ended.emit(winning_squad)

func _evaluate_winning_squad():
	var best_squad = null
	var best_coins = -1
	for squad in squads:
		if not squad.is_eliminated:
			var coins = squad.treasury.balance if (squad.has_method("treasury") and squad.treasury) else 0
			if coins > best_coins:
				best_coins = coins
				best_squad = squad
	return best_squad

func spawn_black_market() -> void:
	# Random mid-map positions (grid coordinates)
	var positions = [
		Vector2i(32, 20),
		Vector2i(20, 32),
		Vector2i(44, 32),
		Vector2i(32, 44)
	]
	var pos = positions[randi() % positions.size()]
	
	var bm_scene = load("res://scenes/economy/black_market.tscn")
	if bm_scene:
		var bm = bm_scene.instantiate()
		var world = get_tree().current_scene.find_child("World", true, false)
		if world:
			bm.global_position = world.grid_to_world(pos)
			var entities = world.get_node_or_null("Entities")
			if entities:
				entities.add_child(bm)
			else:
				world.add_child(bm)
			print("Black Market spawned at grid ", pos)

func spawn_shipment_crate() -> void:
	# Spawn in one of the clearings
	var clearings = [
		Vector2i(20, 20),
		Vector2i(44, 20),
		Vector2i(20, 44),
		Vector2i(44, 44)
	]
	var pos = clearings[randi() % clearings.size()]
	
	var crate_scene = load("res://scenes/economy/shipment_crate.tscn")
	if crate_scene:
		var crate = crate_scene.instantiate()
		var world = get_tree().current_scene.find_child("World", true, false)
		if world:
			crate.global_position = world.grid_to_world(pos)
			var structures = world.get_node_or_null("Structures")
			if structures:
				structures.add_child(crate)
			else:
				world.add_child(crate)
			print("Shipment Crate dropped at grid ", pos)
