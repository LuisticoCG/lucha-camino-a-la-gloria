class_name CombatManager
extends Node
## Controla el flujo del combate: turnos y ejecución de movimientos.

signal turn_started(fighter: Fighter)
signal move_resolved(attacker: Fighter, move: MoveData, hit: bool, damage: int)
signal pin_attempted(attacker: Fighter, count: int)
signal combat_ended(winner: Fighter)

enum Turn { PLAYER, RIVAL }

var player: Fighter
var rival: Fighter
var current_turn: Turn = Turn.PLAYER
var is_over: bool = false

signal rest_performed(fighter: Fighter, amount: int)
signal move_crashed(attacker: Fighter, damage: int)
signal submission_attempted(attacker: Fighter, defender: Fighter, gave_up: bool)
signal move_countered(attacker: Fighter, defender: Fighter, move: MoveData, damage: int)

const REST_BASE_RECOVERY: int = 20


func perform_rest() -> void:
	if is_over or player == null:
		return
	var fighter: Fighter = _get_active_fighter()
	var amount: int = REST_BASE_RECOVERY + int(fighter.data.endurance / 2.0)
	fighter.recover_stamina(amount)
	rest_performed.emit(fighter, amount)
	_end_turn()

func start_combat(player_fighter: Fighter, rival_fighter: Fighter) -> void:
	player = player_fighter
	rival = rival_fighter
	current_turn = Turn.PLAYER
	if is_over:
		return
		
	turn_started.emit(player)


func perform_move(move: MoveData) -> void:
	if is_over or player == null:
		return
	var attacker: Fighter = _get_active_fighter()
	var defender: Fighter = _get_inactive_fighter()
	if not attacker.can_use(move):
		push_warning("%s no tiene stamina para %s" % [attacker.data.fighter_name, move.move_name])
		return

	attacker.spend_stamina(move.stamina_cost)
	if CombatFormulas.can_be_countered(move):
		var counter_chance := CombatFormulas.calculate_counter_chance(attacker.data, defender.data)
		if randf() < counter_chance:
			var counter_damage := CombatFormulas.calculate_counter_damage(move)
			attacker.take_damage(counter_damage)
			move_countered.emit(attacker, defender, move, counter_damage)
			_end_turn()
			return
	var hit_chance := CombatFormulas.calculate_hit_chance(attacker.data, defender.data, move)
	var hit := randf() < hit_chance
	var damage := 0
	if hit:
		damage = CombatFormulas.calculate_damage(attacker.data, defender.data, move)
		defender.take_damage(damage)
		attacker.gain_momentum(CombatFormulas.calculate_momentum_gain(attacker.data, damage))
	move_resolved.emit(attacker, move, hit, damage)
	if not hit and move.move_type == MoveData.MoveType.AERIAL:
		var crash := CombatFormulas.calculate_crash_damage(move)
		attacker.take_damage(crash)
		move_crashed.emit(attacker, crash)
		
	if hit and move.move_type == MoveData.MoveType.SUBMISSION:
		var health_ratio := float(defender.current_health) / defender.data.max_health
		var chance := CombatFormulas.calculate_submission_chance(attacker.data, defender.data, health_ratio)
		var gave_up := randf() < chance
		submission_attempted.emit(attacker, defender, gave_up)
		if gave_up:
			is_over = true
			combat_ended.emit(attacker)
			return
	_end_turn()
func perform_finisher() -> void:
	if is_over or player == null:
		return
	var attacker: Fighter = _get_active_fighter()
	if not attacker.has_full_momentum():
		push_warning("%s no tiene el momentum lleno" % attacker.data.fighter_name)
		return
	if not attacker.can_use(attacker.data.finisher):
		push_warning("%s no tiene stamina para su remate" % attacker.data.fighter_name)
		return
	attacker.reset_momentum()
	perform_move(attacker.data.finisher)	
	

func perform_pin() -> void:
	if is_over or player == null:
		return
	var attacker: Fighter = _get_active_fighter()
	var defender: Fighter = _get_inactive_fighter()
	var count: int = _roll_pin_count(defender)
	pin_attempted.emit(attacker, count)

	if count == 3:
		is_over = true
		combat_ended.emit(attacker)
		return
	_end_turn()


func _roll_pin_count(defender: Fighter) -> int:
	var health_ratio: float = float(defender.current_health) / defender.data.max_health
	var pin_chance: float = pow(1.0 - health_ratio, 2)
	if randf() < pin_chance:
		return 3
	return randi_range(1, 2)	


func _end_turn() -> void:
	current_turn = Turn.RIVAL if current_turn == Turn.PLAYER else Turn.PLAYER
	turn_started.emit(_get_active_fighter())


func _get_active_fighter() -> Fighter:
	return player if current_turn == Turn.PLAYER else rival


func _get_inactive_fighter() -> Fighter:
	return rival if current_turn == Turn.PLAYER else player
