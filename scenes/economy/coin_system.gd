extends Node

const BASE_RATE := 20.0      # 1 coin every 20 seconds
const MINT_RATE := 10.0       # 1 coin every 10 seconds (with Mint)
const TAX_EDICT_MULT := 1.5   # Regent ability: +50%

# Track queen mint timers per squad ID: squad_id -> float
var squad_mint_timers: Dictionary = {}

func _process(delta: float) -> void:
	var game_manager = get_node_or_null("/root/GameManager")
	if not game_manager or game_manager.game_state != Constants.GameState.PLAYING:
		return
		
	for squad in game_manager.squads:
		if not is_instance_valid(squad) or squad.is_eliminated:
			continue
			
		# Check if queen is alive and at base
		if squad.is_queen_alive_at_base():
			var squad_id = squad.squad_id
			var current_time = squad_mint_timers.get(squad_id, 0.0)
			current_time += delta
			
			# Calculate rate: Mint active?
			var has_mint = false
			# Check structures group or squad structures
			for struct in squad.structures:
				if is_instance_valid(struct) and struct.data and struct.data.structure_name == "Mint" and struct.state == struct.StructureState.ACTIVE:
					has_mint = true
					break
			
			var rate = MINT_RATE if has_mint else BASE_RATE
			
			# Check for Tax Edict
			var is_tax_active = false
			var king = squad.get_king()
			if is_instance_valid(king) and king.has_meta("tax_edict_active") and king.get_meta("tax_edict_active") == true:
				is_tax_active = true
				
			if is_tax_active:
				rate /= TAX_EDICT_MULT
				
			if current_time >= rate:
				current_time = 0.0
				earn_coins(squad, 1, "queen_mint")
				
			squad_mint_timers[squad_id] = current_time

func earn_coins(squad: Squad, amount: int, source: String) -> void:
	if not is_instance_valid(squad):
		return
	if is_instance_valid(squad.treasury):
		squad.treasury.deposit(amount)
	else:
		# Fallback if no treasury is registered yet, track in metadata
		var fallback_bal = squad.get_meta("fallback_balance", 0)
		squad.set_meta("fallback_balance", fallback_bal + amount)
	EventBus.coins_earned.emit(squad, amount, source)

func spend_coins(squad: Squad, amount: int, target: String) -> bool:
	if not is_instance_valid(squad):
		return false
	if is_instance_valid(squad.treasury):
		if squad.treasury.balance < amount:
			return false
		squad.treasury.withdraw(amount)
		EventBus.coins_spent.emit(squad, amount, target)
		return true
	else:
		var fallback_bal = squad.get_meta("fallback_balance", 0)
		if fallback_bal < amount:
			return false
		squad.set_meta("fallback_balance", fallback_bal - amount)
		EventBus.coins_spent.emit(squad, amount, target)
		return true
