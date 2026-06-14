extends RefCounted

static func run_tests(player: CharacterBody2D) -> void:
	print("\n=== STARTING LIVING WORLD SYSTEM TESTS ===")
	
	var world = player.get_tree().current_scene.find_child("World", true, false)
	var game_manager = player.get_node_or_null("/root/GameManager")
	
	if not world or not game_manager:
		print("ERROR: World or GameManager not found!")
		return
		
	# Test 1: AStar Pathfinding Grid test
	print("Test 1: AStar pathfinding test...")
	var my_grid = world.world_to_grid(player.global_position)
	var target_grid = my_grid + Vector2i(3, 3)
	var path = world.get_grid_path(my_grid, target_grid)
	print("  Calculated path from ", my_grid, " to ", target_grid, ". Path size: ", path.size())
	if not path.is_empty():
		print("  -> PASS")
	else:
		print("  -> FAIL")
		
	# Test 2: Spawning and Taming a Wolf companion
	print("Test 2: Spawning and Taming a Wolf companion...")
	var wolf_scene = load("res://scenes/beasts/beast_base.tscn")
	var wolf = wolf_scene.instantiate()
	wolf.set_script(load("res://scenes/beasts/types/wolf.gd"))
	wolf.global_position = player.global_position + Vector2(60, 0)
	
	var entities = world.get_node_or_null("Entities")
	if entities:
		entities.add_child(wolf)
	else:
		world.add_child(wolf)
		
	# Wait one frame for ready
	await player.get_tree().process_frame
	
	# Give player food to tame
	player.inventory[Constants.ResourceType.FOOD] += 5
	print("  Player carrying food. Feeding wolf to complete taming...")
	wolf.complete_taming(player)
	
	if player.get_meta("companion_beast") == wolf:
		print("  -> PASS")
	else:
		print("  -> FAIL")
		
	# Test 3: Wolf Sacrifice Fatal Block
	print("Test 3: Wolf Sacrifice Fatal blow test...")
	# Simulate taking fatal damage
	player.take_damage(200.0) # Fatal damage
	print("  Player received fatal hit. Checking if wolf sacrificed itself and player survived with 1 HP...")
	if player.stats.hp == 1.0 and not player.has_meta("companion_beast"):
		print("  -> PASS")
	else:
		print("  -> FAIL")
		
	# Test 4: Spawning Boar and Stag
	print("Test 4: Spawning Boar and Stag...")
	var boar = wolf_scene.instantiate()
	boar.set_script(load("res://scenes/beasts/types/boar.gd"))
	boar.global_position = player.global_position + Vector2(-60, 40)
	
	var stag = wolf_scene.instantiate()
	stag.set_script(load("res://scenes/beasts/types/stag.gd"))
	stag.global_position = player.global_position + Vector2(0, 60)
	
	if entities:
		entities.add_child(boar)
		entities.add_child(stag)
	else:
		world.add_child(boar)
		world.add_child(stag)
		
	await player.get_tree().process_frame
	
	# Test Stag Carry Weight Buff
	print("  Taming Stag. Checking player max carry weight increase...")
	var original_carry = player.max_carry
	stag.complete_taming(player)
	print("  Stag tamed. Max Carry: ", player.max_carry)
	if player.max_carry == 50:
		print("  -> PASS")
	else:
		print("  -> FAIL")
		
	# Test 5: Mutation Wave Trigger
	print("Test 5: Triggering Mutation Wave...")
	EventBus.mutation_wave_started.emit(1)
	print("  Mutation wave triggered. Check for mutated beasts aggroed on player.")
	
	# Test 6: Forest Curse Trigger
	print("Test 6: Triggering Forest Curse...")
	var curse_ctrl = game_manager.get_node_or_null("ForestCurseController")
	if curse_ctrl:
		curse_ctrl.trigger_curse(0) # Curse squad 0
		print("  Curse triggered. Check red aura surrounding player.")
		
	# Test 7: Zone Shrink Simulation
	print("Test 7: Ticking Zone Shrink...")
	var shrink_ctrl = game_manager.get_node_or_null("ZoneShrinkController")
	if shrink_ctrl:
		shrink_ctrl._on_zone_shrink_started()
		shrink_ctrl.current_radius = 2.0 # Force tiny radius to trigger outside damage
		print("  Zone shrink forced to tiny radius. Check screen red edge vignette and damage ticks.")
		
	print("=== LIVING WORLD SYSTEM TESTS COMPLETED ===")
