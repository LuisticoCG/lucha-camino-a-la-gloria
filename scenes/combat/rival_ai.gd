class_name RivalAI
extends RefCounted
## Decide qué movimiento usa un luchador controlado por la computadora.

const LOW_STAMINA_RATIO: float = 0.3


func choose_move(self_fighter: Fighter, opponent: Fighter) -> MoveData:
	var affordable: Array[MoveData] = _get_affordable_moves(self_fighter)
	if affordable.is_empty():
		return null

	var finisher := _get_best_finisher(affordable, self_fighter, opponent)
	if finisher != null:
		return finisher

	var stamina_ratio: float = float(self_fighter.current_stamina) / self_fighter.data.max_stamina
	if stamina_ratio < LOW_STAMINA_RATIO:
		return _get_cheapest(affordable)

	return affordable.pick_random()


func _get_affordable_moves(fighter: Fighter) -> Array[MoveData]:
	var result: Array[MoveData] = []
	for move in fighter.data.moves:
		if fighter.can_use(move):
			result.append(move)
	return result


func _get_best_finisher(moves: Array[MoveData], attacker: Fighter, target: Fighter) -> MoveData:
	var best: MoveData = null
	for move in moves:
		var damage := CombatFormulas.calculate_damage(attacker.data, target.data, move)
		if damage < target.current_health:
			continue
		if best == null or move.base_accuracy > best.base_accuracy:
			best = move
	return best


func _get_cheapest(moves: Array[MoveData]) -> MoveData:
	var cheapest: MoveData = moves[0]
	for move in moves:
		if move.stamina_cost < cheapest.stamina_cost:
			cheapest = move
	return cheapest
	
	
const PIN_HEALTH_RATIO: float = 0.25


func should_pin(opponent: Fighter) -> bool:
	var health_ratio: float = float(opponent.current_health) / opponent.data.max_health
	return health_ratio <= PIN_HEALTH_RATIO
