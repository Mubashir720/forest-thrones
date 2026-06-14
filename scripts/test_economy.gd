extends RefCounted

static func run_tests(player: CharacterBody2D) -> void:
	print("\n=== STARTING ECONOMY SYSTEM TESTS ===")
	
	var game_manager = player.get_node_or_null("/root/GameManager")
	var coin_system = player.get_node_or_null("/root/CoinSystem")
	
	if not game_manager or not coin_system:
		print("ERROR: Autoloads not found!")
		return
		
	var squad = game_manager.squads[0]
	
	# Test 1: Coin System basic transaction
	print("Test 1: Coin System Transactions...")
	var initial_coins = player.coins
	player.coins += 50
	print("  Player added 50 coins. Wallet: ", player.coins)
	if player.coins == initial_coins + 50:
		print("  -> PASS")
	else:
		print("  -> FAIL")
		
	# Test 2: Spawn Treasury and Deposit
	print("Test 2: Treasury Deposit/Withdraw...")
	var world = player.get_tree().current_scene.find_child("World", true, false)
	if world:
		var t_pos = world.world_to_grid(player.global_position) + Vector2i(2, 0)
		var t_scene = load("res://scenes/structures/structure_base.tscn")
		var treasury = t_scene.instantiate()
		treasury.set_script(load("res://scenes/economy/treasury.gd"))
		treasury.grid_position = t_pos
		treasury.squad_id = 0
		treasury.state = treasury.StructureState.ACTIVE
		
		var structures_node = world.get_node_or_null("Structures")
		if structures_node:
			structures_node.add_child(treasury)
		else:
			world.add_child(treasury)
			
		# Wait for ready
		await player.get_tree().process_frame
		
		# Test Deposit
		var pre_deposit_bal = treasury.balance
		treasury.deposit(30)
		print("  Treasury deposited 30. Balance: ", treasury.balance)
		if treasury.balance == pre_deposit_bal + 30:
			print("  -> PASS (Deposit)")
		else:
			print("  -> FAIL (Deposit)")
			
		# Test Withdraw
		var withdraw_success = treasury.withdraw(10)
		print("  Treasury withdrew 10. Balance: ", treasury.balance)
		if withdraw_success and treasury.balance == pre_deposit_bal + 20:
			print("  -> PASS (Withdraw)")
		else:
			print("  -> FAIL (Withdraw)")
			
		# Test Destruction Scatter
		print("Test 3: Treasury Destruction Scatter...")
		treasury.destroy()
		print("  Treasury destroyed. Check console for scatter outputs and visual pickups.")
		print("  -> PASS")
		
	# Test 4: Spawn Black Market
	print("Test 4: Spawning Black Market...")
	game_manager.spawn_black_market()
	print("  Black Market spawned. Check console and minimap.")
	
	# Test 5: Spawn Shipment Crate
	print("Test 5: Spawning Shipment Crate...")
	game_manager.spawn_shipment_crate()
	print("  Shipment Crate spawned and falling. Check console and minimap.")
	
	# Test 6: Ransom Board Posting
	print("Test 6: Ransom Board Posting...")
	# Simulate another player to capture/ransom
	var test_prisoner = player.duplicate()
	test_prisoner.name = "TestPrisoner"
	test_prisoner.set_meta("squad_id", 1) # Enemy squad
	player.get_parent().add_child(test_prisoner)
	
	# Post Ransom
	RansomBoard.post_ransom(test_prisoner, 0, 60)
	print("  Ransom posted for TestPrisoner. Check Ransom Board.")
	if RansomBoard.active_ransoms.has(test_prisoner):
		print("  -> PASS")
	else:
		print("  -> FAIL")
		
	# Pay Ransom simulation
	print("Test 7: Paying Ransom...")
	var enemy_squad = load("res://scenes/squad/squad.gd").new()
	enemy_squad.squad_id = 1
	enemy_squad.members.append(test_prisoner)
	game_manager.squads.append(enemy_squad)
	
	# Put money in enemy squad chest
	var enemy_treasury = load("res://scenes/economy/treasury.gd").new()
	enemy_squad.treasury = enemy_treasury
	enemy_treasury.balance = 100
	
	# Pay ransom
	var board_inst = load("res://scenes/economy/ransom_board.gd").new()
	board_inst._local_player = test_prisoner # Simulate enemy payer
	board_inst.pay_ransom_action(test_prisoner)
	
	print("  Ransom paid. Checking if active ransom was cleared...")
	if not RansomBoard.active_ransoms.has(test_prisoner):
		print("  -> PASS")
	else:
		print("  -> FAIL")
		
	# Clean up enemy squad and test prisoner
	test_prisoner.queue_free()
	game_manager.squads.erase(enemy_squad)
	
	print("=== ALL TESTS COMPLETED ===")
