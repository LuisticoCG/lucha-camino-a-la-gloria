class_name FighterData
extends Resource
## Datos base de un luchador. No cambian durante un combate.

@export var fighter_name: String = "Fighter"
@export_range(1, 999) var max_health: int = 100
@export_range(1, 999) var max_stamina: int = 100
@export var moves: Array[MoveData] = []
@export var finisher: MoveData

@export_group("Alignment")
## "tecnico" o "rudo". Cambia cómo reacciona el público.
@export_enum("tecnico", "rudo") var alignment: String = "tecnico"
@export_range(0.5, 2.0, 0.05) var damage_multiplier: float = 1.0
@export_range(0.5, 2.0, 0.05) var momentum_multiplier: float = 1.0

@export_group("Attributes")
@export_range(1, 100) var strength: int = 10
@export_range(1, 100) var technique: int = 10
@export_range(1, 100) var agility: int = 10
@export_range(1, 100) var endurance: int = 10
@export_range(1, 100) var durability: int = 10
@export_range(1, 100) var charisma: int = 10


func get_summary() -> String:
	return "%s | HP %d | STA %d | STR %d" % [fighter_name, max_health, max_stamina, strength]
