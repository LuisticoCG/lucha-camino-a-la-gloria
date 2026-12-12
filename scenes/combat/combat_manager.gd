class_name CombatManager
extends Node
## Controla el flujo del combate: turnos y ejecución de movimientos.

signal turn_started(fighter: Fighter)
signal move_resolved(attacker: Fighter, move: MoveData, hit: bool)

enum Turn { PLAYER, RIVAL }

var player: Fighter
var rival: Fighter
var current_turn: Turn = Turn.PLAYER


func start_combat(player_fighter: Fighter, rival_fighter: Fighter) -> void:
	player = player_fighter
	rival = rival_fighter
	current_turn = Turn.PLAYER
	turn_started.emit(player)


func perform_move(move: MoveData) -> void:
	var attacker: Fighter = _get_active_fighter()
	var defender: Fighter = _get_inactive_fighter()

	if not attacker.can_use(move):
		push_warning("%s cannot afford %s." % [attacker.data.fighter_name, move.move_name])
		return

	attacker.spend_stamina(move.stamina_cost)
	var hit: bool = randf() < move.base_accuracy
	if hit:
		defender.take_damage(move.base_damage)

	move_resolved.emit(attacker, move, hit)
	_end_turn()


func _end_turn() -> void:
	current_turn = Turn.RIVAL if current_turn == Turn.PLAYER else Turn.PLAYER
	turn_started.emit(_get_active_fighter())


func _get_active_fighter() -> Fighter:
	return player if current_turn == Turn.PLAYER else rival


func _get_inactive_fighter() -> Fighter:
	return rival if current_turn == Turn.PLAYER else player
