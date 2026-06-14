extends RefCounted

static func run_tests(player: CharacterBody2D) -> void:
	print("\n=== STARTING PHASE 8 POLISH & LAUNCH PREP TESTS ===")
	
	var scene_tree = player.get_tree()
	
	# Test 1: XP progression and rewards
	print("Test 1: XP progression levels and rewards...")
	var initial_level = player.stats.level
	var initial_coins = player.coins
	var initial_wood = player.inventory.get(Constants.ResourceType.WOOD, 0)
	var initial_stone = player.inventory.get(Constants.ResourceType.STONE, 0)
	
	# Force an XP increase to trigger a level up
	print("  Gaining 150 XP (Level up threshold)...")
	player.gain_xp(150.0)
	
	print("  New Level: ", player.stats.level, " (was ", initial_level, ")")
	print("  Coins: ", player.coins, " (was ", initial_coins, ")")
	print("  Wood: ", player.inventory.get(Constants.ResourceType.WOOD, 0), " (was ", initial_wood, ")")
	print("  Stone: ", player.inventory.get(Constants.ResourceType.STONE, 0), " (was ", initial_stone, ")")
	
	if player.stats.level > initial_level and player.coins == initial_coins + 25 and player.inventory.get(Constants.ResourceType.WOOD, 0) == initial_wood + 10 and player.inventory.get(Constants.ResourceType.STONE, 0) == initial_stone + 10:
		print("  -> PASS (XP Progression rewards successfully added)")
	else:
		print("  -> FAIL (XP rewards mismatch)")

	# Test 2: Battle Pass UI instantiation
	print("Test 2: Battle Pass UI instantiation and reward tracks...")
	var bp_scene = load("res://scenes/progression/battle_pass_ui.tscn")
	if bp_scene:
		var bp = bp_scene.instantiate()
		scene_tree.current_scene.add_child(bp)
		print("  Battle Pass UI instance successfully created. Current BP Tier: ", bp.current_tier)
		
		# Test claiming a reward
		var pre_claim_coins = player.coins
		bp.claim_free_reward(1)
		print("  Claimed Free Reward Tier 1. Coins now: ", player.coins)
		
		if player.coins > pre_claim_coins:
			print("  -> PASS")
		else:
			print("  -> FAIL (Claiming did not award coins)")
			
		bp.queue_free()
	else:
		print("  -> FAIL (Could not load battle_pass_ui.tscn)")

	# Test 3: Matchmaking Lobby custom room codes & MMR
	print("Test 3: Matchmaking Lobby custom codes & MMR displays...")
	var lobby_scene = load("res://scenes/matchmaking/matchmaking_lobby.tscn")
	if lobby_scene:
		var lobby = lobby_scene.instantiate()
		scene_tree.current_scene.add_child(lobby)
		print("  Lobby instance created. Displaying MMR: ", lobby.mmr_rating)
		
		lobby.room_input.text = "TEST-42"
		print("  Room code set to: ", lobby.room_input.text)
		
		# Simulate clicking search
		lobby._on_search_pressed()
		print("  Search pressed. Is searching: ", lobby._is_searching)
		
		if lobby._is_searching:
			print("  -> PASS")
		else:
			print("  -> FAIL (Search state not active)")
			
		lobby.queue_free()
	else:
		print("  -> FAIL (Could not load matchmaking_lobby.tscn)")

	# Test 4: Practice Island Tutorial 10-step manager
	print("Test 4: Practice Island Tutorial 10-step manager...")
	var tutorial_scene = load("res://scenes/tutorial/tutorial_manager.tscn")
	if tutorial_scene:
		var tm = tutorial_scene.instantiate()
		scene_tree.current_scene.add_child(tm)
		tm.start_tutorial()
		print("  Tutorial started at Step: ", tm.current_step)
		
		# Advance a step manually
		tm.advance_step()
		print("  Advanced. Now Step: ", tm.current_step)
		
		if tm.current_step == 2:
			print("  -> PASS")
		else:
			print("  -> FAIL (Step did not advance correctly)")
			
		tm.queue_free()
	else:
		print("  -> FAIL (Could not load tutorial_manager.tscn)")

	# Test 5: Post-Match Summary Scoreboard
	print("Test 5: Post-Match Summary Scoreboard...")
	var summary_scene = load("res://scenes/hud/post_match_summary.tscn")
	if summary_scene:
		var summary = summary_scene.instantiate()
		scene_tree.current_scene.add_child(summary)
		print("  Post-Match Scoreboard instantiated.")
		
		# Verify winner text is populated
		print("  Winner header text: ", summary.title_lbl.text)
		
		# Verify list_vbox got populated with squads
		var children_count = summary.list_vbox.get_child_count()
		print("  Number of squad records displayed in scoreboard: ", children_count)
		
		if children_count > 0:
			print("  -> PASS")
		else:
			print("  -> FAIL (No squad records populated in scoreboard)")
			
		summary.queue_free()
	else:
		print("  -> FAIL (Could not load post_match_summary.tscn)")
		
	print("=== PHASE 8 POLISH & LAUNCH PREP TESTS COMPLETED ===\n")
