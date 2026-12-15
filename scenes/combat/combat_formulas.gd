class_name CombatFormulas
extends RefCounted
## Fórmulas de combate puras: reciben datos y devuelven números.
## No guardan estado ni tocan nodos, por eso son estáticas.

const MIN_DAMAGE := 1
const MIN_HIT_CHANCE := 0.10
const MAX_HIT_CHANCE := 0.98


static func calculate_damage(attacker: FighterData, defender: FighterData, move: MoveData) -> int:
	# Fuerza: cada punto suma 1 % de daño (STR 30 => x1.30).
	var attack_multiplier := 1.0 + attacker.strength / 100.0
	# Durabilidad: cada punto quita 0.5 % (DUR 100 => x0.50).
	var defense_multiplier := 1.0 - defender.durability / 200.0
	var damage := move.base_damage * attack_multiplier * defense_multiplier
	return maxi(MIN_DAMAGE, roundi(damage))


static func calculate_hit_chance(attacker: FighterData, defender: FighterData, move: MoveData) -> float:
	# Técnica del atacante contra agilidad del defensor.
	var modifier := (attacker.technique - defender.agility) / 200.0
	return clampf(move.base_accuracy + modifier, MIN_HIT_CHANCE, MAX_HIT_CHANCE)
