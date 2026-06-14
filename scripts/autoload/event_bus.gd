extends Node

# World
signal resource_harvested(resource_type: Constants.ResourceType, amount: int, position: Vector2)
signal zone_entered(player, zone_type: Constants.ZoneType)
signal day_phase_changed(phase: Constants.DayPhase)

# Combat
signal player_damaged(attacker, target, damage: float)
signal player_downed(player)
signal player_killed(player, killer)
signal player_respawned(player)

# Capture
signal player_handcuffed(captor, captive)
signal player_imprisoned(captor, captive, cage)
signal prisoner_escaped(prisoner, method: String)
signal ransom_posted(captor_squad, prisoner, amount: int)
signal ransom_paid(payer_squad, prisoner, amount: int)
signal ransom_outbid(bidder_squad, prisoner, amount: int)
signal prisoner_executed(executor, prisoner)

# Economy
signal coins_earned(squad, amount: int, source: String)
signal coins_spent(squad, amount: int, target: String)
signal treasury_destroyed(squad, scatter_amount: int)
signal treasury_stolen(thief, squad, amount: int)

# Traitor
signal traitor_activated(player)
signal traitor_revealed(player)
signal traitor_defected(player, new_squad)

# Beasts
signal beast_tamed(player, beast_type: String)
signal beast_died(beast, cause: String)
signal beast_sacrifice(beast, saved_player)
signal mutation_wave_started(wave_number: int)

# Curse
signal forest_curse_triggered(squad, trigger_type: int)
signal forest_curse_ended(squad)

# Moments
signal legendary_moment(moment_type: String, involved_players: Array)

# Progression
signal xp_awarded(player, amount: int, reason: String)
signal level_up(player, new_level: int)

# Match
signal match_tick(time_seconds: float)
signal match_started()
signal match_ended(winning_squad)
signal zone_shrink_started()
signal zone_shrink_tick(new_boundary_radius: float)
