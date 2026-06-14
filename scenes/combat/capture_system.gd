extends Node
## CaptureSystem — Autoload. Manages the 5-step capture and carriage flow (GDD §10).
##
## Step 1: Attacker downs target (HP → 0 → Downed state)
## Step 2: Attacker stands next to Downed player and holds E → Handcuff (2s)
## Step 3: Captive follows captor (CarriageState), movement speed penalty
## Step 4: Captor deposits captive in Cage → Imprisoned
## Step 5: Squad chooses: Ransom | Labor | Execute | Interrogate

signal capture_step_changed(captor: Node, captive: Node, step: int)

# Active carriage pairs: { captive_id → { captor, captive, step } }
var _carries: Dictionary = {}

# Ransom bids — { captive_id → { bid: int, bidder_squad: int } }
var _ransom_bids: Dictionary = {}

const HANDCUFF_RANGE  := 80.0
const HANDCUFF_TIME   := 2.0   # Hold E for 2 seconds
const CARRIAGE_SPEED_FACTOR := 0.65  # 65% of normal speed while carrying

func _ready() -> void:
	EventBus.player_downed.connect(_on_player_downed)
	EventBus.player_killed.connect(_on_player_killed)

# ─── Step 1/2 — Initiate Handcuff ─────────────────────────────────────────────
func try_handcuff(captor: CharacterBody2D, captive: CharacterBody2D) -> void:
	if not _can_handcuff(captor, captive):
		return
	if _carries.has(captive.get_instance_id()):
		return  # Already captured

	# Start handcuff progress
	_carries[captive.get_instance_id()] = {
		"captor":   captor,
		"captive":  captive,
		"step":     1,
		"progress": 0.0
	}
	capture_step_changed.emit(captor, captive, 1)

func _can_handcuff(captor: Node, captive: Node) -> bool:
	if not is_instance_valid(captive):
		return false
	# Captive must be Downed
	var stats = captive.get("stats")
	if not stats:
		return false
	if stats.state != stats.HPState.DOWNED:
		return false
	# Must be in range
	if captor.global_position.distance_to(captive.global_position) > HANDCUFF_RANGE:
		return false
	return true

func advance_handcuff(captor: Node, delta: float) -> void:
	## Called every frame by captor player while holding capture key
	for cid in _carries.keys():
		var data = _carries[cid]
		if data.captor != captor:
			continue
		if data.step != 1:
			continue
		data.progress = min(data.progress + delta / HANDCUFF_TIME, 1.0)
		if data.progress >= 1.0:
			_complete_handcuff(cid)
		return

func cancel_handcuff(captor: Node) -> void:
	for cid in _carries.keys():
		var data = _carries[cid]
		if data.captor == captor and data.step == 1:
			_carries.erase(cid)
			return

func get_handcuff_progress(captor: Node) -> float:
	for data in _carries.values():
		if data.captor == captor and data.step == 1:
			return data.get("progress", 0.0)
	return 0.0

func _complete_handcuff(captive_id: int) -> void:
	var data = _carries[captive_id]
	data.step = 2  # Now in Carriage
	EventBus.player_handcuffed.emit(data.captor, data.captive)
	capture_step_changed.emit(data.captor, data.captive, 2)

# ─── Step 3 — Carriage (captive follows captor) ───────────────────────────────
func get_captive_of(captor: Node) -> Node:
	for data in _carries.values():
		if data.captor == captor and data.step == 2:
			return data.captive
	return null

func get_captor_of(captive: Node) -> Node:
	for data in _carries.values():
		if data.captive == captive:
			return data.captor
	return null

func is_being_carried(captive: Node) -> bool:
	var id: int = captive.get_instance_id()
	return _carries.has(id) and _carries[id].step == 2

## Call from PhysicsProcess of captive to follow captor
func update_carriage_follow(captive: CharacterBody2D, delta: float) -> void:
	var captor = get_captor_of(captive) as Node2D
	if not captor:
		return
	var to_captor: Vector2 = captor.global_position - captive.global_position
	if to_captor.length() > 24.0:
		var dir: Vector2 = to_captor.normalized()
		captive.velocity = dir * captive.base_speed * CARRIAGE_SPEED_FACTOR
		captive.move_and_slide()

# ─── Step 4 — Imprison in Cage ────────────────────────────────────────────────
func try_imprison(captor: Node, captive: Node, cage: Node) -> bool:
	if not is_instance_valid(cage) or not cage.has_method("imprison"):
		return false
	var id: int = captive.get_instance_id()
	if not _carries.has(id) or _carries[id].step != 2:
		return false
	cage.imprison(captive)
	_carries[id].step = 3
	EventBus.player_imprisoned.emit(captor, captive, cage)
	capture_step_changed.emit(captor, captive, 3)
	return true

# ─── Step 5 — Prison Options ──────────────────────────────────────────────────
func post_ransom(captor_squad: int, captive: Node, amount: int) -> void:
	var id: int = captive.get_instance_id()
	_ransom_bids[id] = {"bid": amount, "captor_squad": captor_squad}
	EventBus.ransom_posted.emit(captor_squad, captive, amount)

func pay_ransom(payer_squad: int, captive: Node) -> bool:
	var id: int = captive.get_instance_id()
	if not _ransom_bids.has(id):
		return false
	var bid: int = _ransom_bids[id].bid
	EventBus.ransom_paid.emit(payer_squad, captive, bid)
	_free_prisoner(captive)
	_ransom_bids.erase(id)
	return true

func execute_prisoner(executor: Node, captive: Node) -> void:
	EventBus.prisoner_executed.emit(executor, captive)
	if captive.has_method("take_damage"):
		captive.take_damage(9999.0)
	_free_prisoner(captive)

func free_prisoner(captive: Node) -> void:
	_free_prisoner(captive)
	EventBus.prisoner_escaped.emit(captive, "freed")

func _free_prisoner(captive: Node) -> void:
	var id: int = captive.get_instance_id()
	_carries.erase(id)
	# Heal to downed threshold to crawl away
	if captive.has_method("heal"):
		captive.heal(10.0)

# ─── Cleanup on death ─────────────────────────────────────────────────────────
func _on_player_downed(_player: Node) -> void:
	pass  # Handled by attacker calling try_handcuff

func _on_player_killed(player: Node, _killer: Node) -> void:
	_free_prisoner(player)
