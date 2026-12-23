class_name Career
extends RefCounted
## La historia del modo carrera: arenas, orden de las luchas y narrativa.

const ARENAS := {
	"gym": {
		"name": "Gimnasio Don Chuy",
		"subtitle": "Donde todo empieza",
		"ropes": ["#b3121b", "#f2f2f2", "#b3121b"],
		"apron": "#7a0f16",
	},
	"plaza": {
		"name": "Estacionamiento Plaza Las Palmas",
		"subtitle": "Función de barrio, sábado en la noche",
		"ropes": ["#1f4fbf", "#f2f2f2", "#1f4fbf"],
		"apron": "#13306e",
	},
	"puerto": {
		"name": "Arena del Puerto",
		"subtitle": "Lona salada y afición brava",
		"ropes": ["#1aa6a6", "#f2f2f2", "#1aa6a6"],
		"apron": "#0d3b66",
	},
	"coliseo": {
		"name": "Coliseo de la Ciudad",
		"subtitle": "Aquí se separan los buenos de los grandes",
		"ropes": ["#6a1b9a", "#d4a017", "#6a1b9a"],
		"apron": "#2a0a3a",
	},
	"metropoli": {
		"name": "Arena Metrópoli",
		"subtitle": "La Catedral de la Lucha Libre",
		"ropes": ["#1e8a3a", "#f2f2f2", "#b3121b"],
		"apron": "#111111",
	},
}

# Orden de la carrera. Cada lucha: arena, rival e historia previa.
const FIGHTS := [
	{"arena": "gym", "rival": "galan",
		"story": "Don Chuy te entrega una máscara negra con una corona dorada. \"Fue mía cuando me decían El Rey. Tú vas a ser el último.\" Primera prueba: el Galán Tropical, que vino a entrenar... y a lucirse."},
	{"arena": "gym", "rival": "maquinaria",
		"story": "Corre la voz en el barrio. Maquinaria Pesada quiere ver si el nuevo aguanta un golpe de verdad."},
	{"arena": "plaza", "rival": "jefe",
		"story": "Tu primera función pagada: sillas plegables, luces del estacionamiento y El Jefe del Barrio, que no deja entrar a nadie sin pagar piso."},
	{"arena": "plaza", "rival": "colibri",
		"story": "La gente pidió más vuelo. Colibrí te reta a ver quién vuela más alto."},
	{"arena": "puerto", "rival": "marea",
		"story": "Un promotor del puerto te vio en video. Te espera Marea Profunda, el técnico más limpio de la costa."},
	{"arena": "puerto", "rival": "nahual",
		"story": "Antes de la función, alguien dejó una pluma de jaguar en tu vestidor. El Nahual te está cazando."},
	{"arena": "coliseo", "rival": "conde",
		"story": "La gran ciudad. El Conde Nocturno dice que en su coliseo los héroes no ven el amanecer."},
	{"arena": "coliseo", "rival": "profeta",
		"story": "El Profeta Oscuro predijo tu caída en la conferencia de prensa. Toca desmentirlo en el ring."},
	{"arena": "coliseo", "rival": "catrin",
		"story": "El Catrín Mortal te invita a bailar. Nadie ha terminado de pie su último baile."},
	{"arena": "metropoli", "rival": "arcangel",
		"story": "La Catedral de la Lucha. Para llegar al campeonato tienes que vencer al ídolo de la afición: el Arcángel Azul."},
	{"arena": "metropoli", "rival": "obsidiana",
		"story": "El Guerrero de Obsidiana dice que el campeón no merece un retador tan verde. Si lo vences, la oportunidad es tuya."},
	{"arena": "metropoli", "rival": "bisturi",
		"story": "Don Chuy por fin te cuenta: hace veinte años, Doctor Bisturí le quitó el título con trampa. Esta noche la corona regresa a casa. Campeonato Nacional de Peso Completo."},
]

const POINTS_PER_WIN := 4
const HEALTH_PER_WIN := 4
const STAMINA_PER_WIN := 3
const TITLE_NAME := "Campeonato Nacional de Peso Completo"


static func fight_count() -> int:
	return FIGHTS.size()


static func get_fight(index: int) -> Dictionary:
	if index < 0 or index >= FIGHTS.size():
		return {}
	return FIGHTS[index]


static func get_arena(id: String) -> Dictionary:
	return ARENAS.get(id, ARENAS["gym"])
