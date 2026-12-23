class_name MoveLibrary
extends RefCounted
## Catálogo de movimientos del juego.
## Cada movimiento se define una sola vez aquí y se construye como MoveData
## cuando un luchador lo necesita. Así los rivales comparten el mismo catálogo.

const T := MoveData.MoveType

# id: [nombre, tipo, daño base, costo de stamina, precisión, descripción]
const MOVES := {
	"chop": ["Chop", T.STRIKE, 8, 3, 0.95, "Golpe de mano abierta al pecho. Barato y seguro."],
	"patada": ["Patada giratoria", T.STRIKE, 10, 5, 0.90, "Patada con giro a la cabeza."],
	"codazo": ["Codazo", T.STRIKE, 9, 4, 0.92, "Codazo seco y directo."],
	"dropkick": ["Patada voladora", T.AERIAL, 11, 6, 0.85, "Salto con las dos piernas al pecho."],
	"plancha": ["Plancha", T.AERIAL, 16, 13, 0.65, "Desde la tercera cuerda, cuerpo completo."],
	"tope": ["Tope suicida", T.AERIAL, 20, 16, 0.60, "Entre las cuerdas, a toda velocidad."],
	"hurracarrana": ["Hurracarrana", T.GRAPPLE, 13, 9, 0.80, "Tijera con las piernas y giro hacia atrás."],
	"candado": ["Candado", T.GRAPPLE, 10, 7, 0.85, "Candado a la cabeza para desgastar."],
	"tijeras": ["Tijeras", T.GRAPPLE, 12, 8, 0.82, "Tijeras al cuello desde las cuerdas."],
	"suplex": ["Suplex", T.POWER, 18, 15, 0.70, "Levanta y deja caer de espaldas."],
	"bomba": ["Bomba", T.POWER, 22, 18, 0.65, "Lo levanta sobre los hombros y lo azota."],
	"lazo": ["Lazo", T.POWER, 15, 10, 0.78, "Brazo extendido a toda carrera."],
	"llave_brazo": ["Llave al brazo", T.SUBMISSION, 6, 10, 0.75, "Torcer el brazo hasta que se rinda."],
	"cruceta": ["Cruceta", T.SUBMISSION, 7, 11, 0.72, "Brazos cruzados detrás de la espalda."],
	"tapatia": ["Tapatía", T.SUBMISSION, 8, 12, 0.70, "La llave clásica de la escuela mexicana."],
}


static func build(id: String) -> MoveData:
	if not MOVES.has(id):
		push_error("MoveLibrary: no existe el movimiento '%s'." % id)
		return null
	var row: Array = MOVES[id]
	return make(row[0], row[1], row[2], row[3], row[4], row[5])


static func build_list(ids: Array) -> Array[MoveData]:
	var result: Array[MoveData] = []
	for id in ids:
		var move := build(id)
		if move != null:
			result.append(move)
	return result


static func make(move_name: String, type: int, damage: int, cost: int, accuracy: float, description: String = "") -> MoveData:
	var move := MoveData.new()
	move.move_name = move_name
	move.move_type = type
	move.base_damage = damage
	move.stamina_cost = cost
	move.base_accuracy = accuracy
	move.description = description
	return move
