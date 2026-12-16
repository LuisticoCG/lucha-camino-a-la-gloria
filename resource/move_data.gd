class_name MoveData
extends Resource
## Un movimiento que un luchador puede ejecutar en su turno.

enum MoveType { STRIKE, GRAPPLE, POWER, AERIAL, SUBMISSION }

@export var move_name: String = "Move"
@export var move_type: MoveType = MoveType.STRIKE
@export_range(0, 100) var base_damage: int = 10
@export_range(0, 100) var stamina_cost: int = 5
@export_range(0.0, 1.0, 0.05) var base_accuracy: float = 0.9
@export_multiline var description: String = ""



func get_summary() -> String:
	var type_name: String = MoveType.keys()[move_type]
	return "%s [%s] DMG %d | COST %d | ACC %d%%" % [
		move_name, type_name, base_damage, stamina_cost, int(base_accuracy * 100)
	]
