class_name CombatFormulas
extends RefCounted
## Fórmulas de combate puras: reciben datos y devuelven números.
## No guardan estado ni tocan nodos, por eso son estáticas.

const MIN_DAMAGE := 1
const MIN_HIT_CHANCE := 0.10
const MAX_HIT_CHANCE := 0.98
const AERIAL_CRASH_RATIO := 0.5
const MAX_SUBMISSION_CHANCE := 0.9
const BASE_COUNTER_CHANCE := 0.15
const MAX_COUNTER_CHANCE := 0.35
const COUNTER_DAMAGE_RATIO := 0.5
const COUNTERABLE_TYPES := [MoveData.MoveType.GRAPPLE, MoveData.MoveType.POWER, MoveData.MoveType.SUBMISSION]
const MOMENTUM_GAIN_MULTIPLIER := 1.5

static func calculate_damage(attacker: FighterData, defender: FighterData, move: MoveData) -> int:
	# Fuerza: cada punto suma 1 % de daño (STR 30 => x1.30).
	var offense := get_offense_stat(attacker, move)
	var attack_multiplier := 1.0 + offense / 100.0
	# Durabilidad: cada punto quita 0.5 % (DUR 100 => x0.50).
	var defense_multiplier := 1.0 - defender.durability / 200.0
	var damage := move.base_damage * attack_multiplier * defense_multiplier * attacker.damage_multiplier
	return maxi(MIN_DAMAGE, roundi(damage))


static func calculate_hit_chance(attacker: FighterData, defender: FighterData, move: MoveData) -> float:
	# Técnica del atacante contra agilidad del defensor.
	var modifier := (attacker.technique - defender.agility) / 200.0
	return clampf(move.base_accuracy + modifier, MIN_HIT_CHANCE, MAX_HIT_CHANCE)

static func get_offense_stat(attacker: FighterData, move: MoveData) -> int:
	match move.move_type:
		MoveData.MoveType.GRAPPLE:
			return attacker.technique
		MoveData.MoveType.POWER:
			return roundi(attacker.strength * 1.5)
		MoveData.MoveType.AERIAL:
			return attacker.agility
		MoveData.MoveType.SUBMISSION:
			return attacker.technique
	return attacker.strength


static func calculate_crash_damage(move: MoveData) -> int:
	return maxi(MIN_DAMAGE, roundi(move.base_damage * AERIAL_CRASH_RATIO))
	
static func calculate_submission_chance(attacker: FighterData, defender: FighterData, defender_health_ratio: float) -> float:
	# Mientras menos salud, más fácil rendirse (igual que el conteo de tres).
	var base_chance := pow(1.0 - defender_health_ratio, 2)
	var modifier := (attacker.technique - defender.endurance) / 200.0
	return clampf(base_chance + modifier, 0.0, MAX_SUBMISSION_CHANCE)

static func can_be_countered(move: MoveData) -> bool:
	return move.move_type in COUNTERABLE_TYPES


static func calculate_counter_chance(attacker: FighterData, defender: FighterData) -> float:
	var modifier := (defender.agility - attacker.technique) / 200.0
	return clampf(BASE_COUNTER_CHANCE + modifier, 0.0, MAX_COUNTER_CHANCE)


static func calculate_counter_damage(move: MoveData) -> int:
	return maxi(MIN_DAMAGE, roundi(move.base_damage * COUNTER_DAMAGE_RATIO))
	
static func calculate_momentum_gain(attacker: FighterData, damage: int) -> int:
	# El carisma prende más al público.
	
	return roundi((damage + attacker.charisma / 10.0) * MOMENTUM_GAIN_MULTIPLIER * attacker.momentum_multiplier)
