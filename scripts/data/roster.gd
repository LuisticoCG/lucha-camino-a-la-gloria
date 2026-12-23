class_name Roster
extends RefCounted
## Estilos de lucha del jugador y los 12 rivales de la carrera.
## Todos los personajes son originales: se inspiran en arquetipos clásicos
## de la lucha libre mexicana, nunca en una persona real.

const STARTING_POINTS := 10

# Estilos que el jugador elige al crear su luchador.
const STYLES := {
	"aereo": {
		"label": "Aéreo",
		"description": "Vuela desde las cuerdas. Mucha agilidad, pero si fallas te estrellas.",
		"attributes": {"strength": 10, "technique": 12, "agility": 22, "endurance": 12, "durability": 10, "charisma": 16},
		"moves": ["chop", "dropkick", "hurracarrana", "plancha", "tope", "llave_brazo"],
		"finisher": ["Corona del Rey", MoveData.MoveType.AERIAL, 30, 15, 0.88],
	},
	"tecnico": {
		"label": "Técnico",
		"description": "Llaves y control. Gana por rendición y revierte ataques.",
		"attributes": {"strength": 10, "technique": 22, "agility": 14, "endurance": 14, "durability": 12, "charisma": 10},
		"moves": ["chop", "candado", "tijeras", "suplex", "cruceta", "tapatia"],
		"finisher": ["Llave Real", MoveData.MoveType.SUBMISSION, 26, 15, 0.85],
	},
	"brawler": {
		"label": "Brawler",
		"description": "Fuerza bruta y castigo. Golpes que duelen hasta en la última fila.",
		"attributes": {"strength": 24, "technique": 12, "agility": 10, "endurance": 16, "durability": 18, "charisma": 10},
		"moves": ["chop", "codazo", "lazo", "suplex", "bomba", "llave_brazo"],
		"finisher": ["Caída del Trono", MoveData.MoveType.POWER, 32, 16, 0.85],
	},
}

# Bando: quién eres frente a la afición. Es independiente del estilo de combate.
const ALIGNMENTS := {
	"tecnico": {
		"label": "Técnico",
		"description": "El favorito de la afición. El público te empuja: +25 % de momentum.",
		"damage": 1.0, "momentum": 1.25, "color": "#5fb4ff",
	},
	"rudo": {
		"label": "Rudo",
		"description": "Juegas sucio y la gente te abuchea. Tus golpes pegan 10 % más.",
		"damage": 1.1, "momentum": 1.0, "color": "#ff5a4f",
	},
}

const ATTRIBUTE_NAMES := {
	"strength": "Fuerza",
	"technique": "Técnica",
	"agility": "Agilidad",
	"endurance": "Resistencia",
	"durability": "Durabilidad",
	"charisma": "Carisma",
}

# Paletas para la máscara y el traje del jugador.
const PALETTE := [
	"#111111", "#d4a017", "#f2f2f2", "#b3121b", "#1f4fbf",
	"#1e8a3a", "#6a1b9a", "#ff7a1a", "#8a8f98", "#e85d9e",
]

const DEFAULT_COLORS := {"main": "#111111", "accent": "#d4a017", "lines": "#f2f2f2"}

# Rivales. "tier" escala sus atributos (ver build_rival).
const RIVALS := {
	"galan": {
		"alignment": "tecnico",
		"name": "Galán Tropical", "tier": 1,
		"tagline": "El galán de telenovela que lucha frente al espejo.",
		"stats": {"strength": 10, "technique": 10, "agility": 12, "endurance": 9, "durability": 9, "charisma": 24},
		"moves": ["chop", "patada", "candado", "llave_brazo"],
		"finisher": ["Beso de Despedida", MoveData.MoveType.STRIKE, 24, 14, 0.85],
		"look": {"mask": false, "skin": "#c68a5a", "hair": "slick", "hair_color": "#2b1a10", "tights": "#e85d9e", "tights_accent": "#f2f2f2", "boots": "#f2f2f2", "build": "normal", "extra": "none"},
	},
	"maquinaria": {
		"alignment": "rudo",
		"name": "Maquinaria Pesada", "tier": 1,
		"tagline": "Trabajó en la obra veinte años. Ahora derrumba luchadores.",
		"stats": {"strength": 18, "technique": 6, "agility": 5, "endurance": 12, "durability": 16, "charisma": 8},
		"moves": ["chop", "codazo", "lazo", "suplex"],
		"finisher": ["Demolición", MoveData.MoveType.POWER, 28, 16, 0.8],
		"look": {"mask": true, "skin": "#b07a4e", "mask_main": "#f2c014", "mask_accent": "#111111", "mask_lines": "#111111", "pattern": "rayas", "tights": "#111111", "tights_accent": "#f2c014", "boots": "#f2c014", "build": "big", "extra": "none"},
	},
	"jefe": {
		"alignment": "rudo",
		"name": "El Jefe del Barrio", "tier": 2,
		"tagline": "Rapero, callejero y dueño del estacionamiento. Aquí manda él.",
		"stats": {"strength": 16, "technique": 12, "agility": 10, "endurance": 14, "durability": 14, "charisma": 18},
		"moves": ["chop", "codazo", "lazo", "bomba", "llave_brazo"],
		"finisher": ["Ley de la Calle", MoveData.MoveType.POWER, 28, 15, 0.82],
		"look": {"mask": false, "skin": "#8d5a3b", "hair": "bandana", "hair_color": "#1f4fbf", "tights": "#2b2b2b", "tights_accent": "#1f4fbf", "boots": "#111111", "build": "normal", "extra": "lentes"},
	},
	"colibri": {
		"alignment": "tecnico",
		"name": "Colibrí", "tier": 2,
		"tagline": "Pequeño, rapidísimo y con alas bordadas en la máscara.",
		"stats": {"strength": 8, "technique": 14, "agility": 26, "endurance": 12, "durability": 8, "charisma": 18},
		"moves": ["patada", "dropkick", "hurracarrana", "tope", "plancha"],
		"finisher": ["Vuelo del Colibrí", MoveData.MoveType.AERIAL, 28, 14, 0.85],
		"look": {"mask": true, "skin": "#c68a5a", "mask_main": "#1e8a3a", "mask_accent": "#f2f2f2", "mask_lines": "#b3121b", "pattern": "alas", "tights": "#1e8a3a", "tights_accent": "#f2f2f2", "boots": "#f2f2f2", "build": "small", "extra": "none"},
	},
	"marea": {
		"alignment": "tecnico",
		"name": "Marea Profunda", "tier": 3,
		"tagline": "Llegó del mar con la calma del océano y la fuerza de una ola.",
		"stats": {"strength": 14, "technique": 22, "agility": 18, "endurance": 16, "durability": 12, "charisma": 16},
		"moves": ["chop", "tijeras", "hurracarrana", "cruceta", "tapatia"],
		"finisher": ["Remolino", MoveData.MoveType.SUBMISSION, 26, 15, 0.82],
		"look": {"mask": true, "skin": "#c68a5a", "mask_main": "#1aa6a6", "mask_accent": "#0d3b66", "mask_lines": "#f2f2f2", "pattern": "ondas", "tights": "#0d3b66", "tights_accent": "#1aa6a6", "boots": "#1aa6a6", "build": "normal", "extra": "none"},
	},
	"nahual": {
		"alignment": "rudo",
		"name": "El Nahual", "tier": 3,
		"tagline": "Dicen que de noche se vuelve jaguar. En el ring, también.",
		"stats": {"strength": 16, "technique": 16, "agility": 22, "endurance": 14, "durability": 12, "charisma": 12},
		"moves": ["patada", "dropkick", "candado", "plancha", "llave_brazo"],
		"finisher": ["Zarpazo", MoveData.MoveType.AERIAL, 30, 15, 0.82],
		"look": {"mask": true, "skin": "#9a6440", "mask_main": "#d98c1a", "mask_accent": "#111111", "mask_lines": "#f2f2f2", "pattern": "jaguar", "tights": "#d98c1a", "tights_accent": "#111111", "boots": "#111111", "build": "normal", "extra": "none"},
	},
	"conde": {
		"alignment": "rudo",
		"name": "Conde Nocturno", "tier": 4,
		"tagline": "Pálido, de cabello largo y botas negras. Vive de noche y de gritos.",
		"stats": {"strength": 20, "technique": 14, "agility": 14, "endurance": 18, "durability": 18, "charisma": 22},
		"moves": ["chop", "codazo", "lazo", "suplex", "llave_brazo"],
		"finisher": ["Mordida Eterna", MoveData.MoveType.POWER, 32, 16, 0.82],
		"look": {"mask": false, "skin": "#e8e2dc", "facepaint": true, "hair": "long", "hair_color": "#111111", "tights": "#111111", "tights_accent": "#7a0f16", "boots": "#111111", "build": "normal", "extra": "none"},
	},
	"profeta": {
		"alignment": "rudo",
		"name": "Profeta Oscuro", "tier": 4,
		"tagline": "Predica el fin de los héroes. Su sermón termina con tres palmadas.",
		"stats": {"strength": 22, "technique": 16, "agility": 12, "endurance": 18, "durability": 20, "charisma": 18},
		"moves": ["codazo", "lazo", "suplex", "bomba", "cruceta"],
		"finisher": ["Juicio Final", MoveData.MoveType.POWER, 34, 17, 0.8],
		"look": {"mask": true, "skin": "#b07a4e", "mask_main": "#111111", "mask_accent": "#7a0f16", "mask_lines": "#d4a017", "pattern": "cruz", "tights": "#111111", "tights_accent": "#7a0f16", "boots": "#111111", "build": "big", "extra": "capa", "cape": "#3a0a0e"},
	},
	"catrin": {
		"alignment": "rudo",
		"name": "El Catrín Mortal", "tier": 4,
		"tagline": "Elegante como la Catrina, frío como el panteón.",
		"stats": {"strength": 16, "technique": 22, "agility": 16, "endurance": 18, "durability": 16, "charisma": 20},
		"moves": ["chop", "candado", "tijeras", "suplex", "tapatia"],
		"finisher": ["Último Baile", MoveData.MoveType.SUBMISSION, 28, 15, 0.82],
		"look": {"mask": true, "skin": "#b07a4e", "mask_main": "#f2f2f2", "mask_accent": "#111111", "mask_lines": "#6a1b9a", "pattern": "calavera", "tights": "#111111", "tights_accent": "#6a1b9a", "boots": "#111111", "build": "slim", "extra": "sombrero"},
	},
	"arcangel": {
		"alignment": "tecnico",
		"name": "Arcángel Azul", "tier": 5,
		"tagline": "El ídolo de la afición. Vuela como si la gravedad no existiera.",
		"stats": {"strength": 16, "technique": 24, "agility": 28, "endurance": 20, "durability": 16, "charisma": 26},
		"moves": ["patada", "dropkick", "hurracarrana", "tope", "tapatia"],
		"finisher": ["La Ascensión", MoveData.MoveType.SUBMISSION, 30, 15, 0.85],
		"look": {"mask": true, "skin": "#c68a5a", "mask_main": "#1f4fbf", "mask_accent": "#c0c4cc", "mask_lines": "#d4a017", "pattern": "alas", "tights": "#1f4fbf", "tights_accent": "#d4a017", "boots": "#c0c4cc", "build": "slim", "extra": "none"},
	},
	"obsidiana": {
		"alignment": "rudo",
		"name": "Guerrero de Obsidiana", "tier": 5,
		"tagline": "Líder de los rudos. Filo de piedra volcánica y cero piedad.",
		"stats": {"strength": 26, "technique": 22, "agility": 16, "endurance": 22, "durability": 22, "charisma": 18},
		"moves": ["codazo", "lazo", "suplex", "bomba", "cruceta"],
		"finisher": ["Filo de Obsidiana", MoveData.MoveType.POWER, 34, 16, 0.84],
		"look": {"mask": true, "skin": "#9a6440", "mask_main": "#111111", "mask_accent": "#b3121b", "mask_lines": "#8a8f98", "pattern": "penacho", "tights": "#111111", "tights_accent": "#b3121b", "boots": "#b3121b", "build": "normal", "extra": "none"},
	},
	"bisturi": {
		"alignment": "rudo",
		"name": "Doctor Bisturí", "tier": 6,
		"tagline": "El campeón. Máscara plateada, veinte años operando rivales.",
		"stats": {"strength": 26, "technique": 28, "agility": 20, "endurance": 26, "durability": 24, "charisma": 24},
		"moves": ["chop", "candado", "suplex", "bomba", "tapatia"],
		"finisher": ["Cirugía Mayor", MoveData.MoveType.POWER, 36, 17, 0.85],
		"look": {"mask": true, "skin": "#b07a4e", "mask_main": "#c0c4cc", "mask_accent": "#111111", "mask_lines": "#111111", "pattern": "doctor", "tights": "#c0c4cc", "tights_accent": "#111111", "boots": "#111111", "build": "normal", "extra": "none"},
	},
}


static func build_rival(id: String) -> FighterData:
	var info: Dictionary = RIVALS[id]
	var data := FighterData.new()
	data.fighter_name = info["name"]
	var tier: int = info["tier"]
	data.max_health = 72 + tier * 13
	data.max_stamina = 90 + tier * 5
	var stats: Dictionary = info["stats"]
	for key in stats:
		data.set(key, stats[key])
	data.moves = MoveLibrary.build_list(info["moves"])
	var f: Array = info["finisher"]
	data.finisher = MoveLibrary.make(f[0], f[1], f[2], f[3], f[4], "Movimiento final.")
	apply_alignment(data, info["alignment"])
	return data


static func apply_alignment(data: FighterData, alignment: String) -> void:
	var info: Dictionary = ALIGNMENTS.get(alignment, ALIGNMENTS["tecnico"])
	data.alignment = alignment if ALIGNMENTS.has(alignment) else "tecnico"
	data.damage_multiplier = info["damage"]
	data.momentum_multiplier = info["momentum"]


static func alignment_label(alignment: String) -> String:
	return ALIGNMENTS.get(alignment, ALIGNMENTS["tecnico"])["label"]


static func alignment_color(alignment: String) -> Color:
	return Color(str(ALIGNMENTS.get(alignment, ALIGNMENTS["tecnico"])["color"]))


static func build_player_finisher(style: String) -> MoveData:
	var f: Array = STYLES[style]["finisher"]
	return MoveLibrary.make(f[0], f[1], f[2], f[3], f[4], "Tu movimiento final.")


## Apariencia del jugador: máscara de rey con los colores que eligió.
static func player_look(colors: Dictionary, style: String) -> Dictionary:
	var build := "slim" if style == "aereo" else ("big" if style == "brawler" else "normal")
	return {
		"mask": true, "skin": "#b07a4e",
		"mask_main": colors["main"], "mask_accent": colors["accent"], "mask_lines": colors["lines"],
		"pattern": "corona",
		"tights": colors["main"], "tights_accent": colors["accent"], "boots": colors["main"],
		"boot_lines": colors["lines"], "build": build, "extra": "none",
	}
