extends Node2D

const GAME_TITLE: String = "LUCHA: Camino a la Gloria"
const STUDIO_NAME: String = "Luístico Game Studios"

@export var player_data: FighterData
@export var rival_data: FighterData
@onready var player_fighter: Fighter = $PlayerFighter
@onready var rival_fighter: Fighter = $RivalFighter


func _ready() -> void:
	print("%s de %s se inició correctamente." % [GAME_TITLE, STUDIO_NAME])

	if player_data == null or rival_data == null:
		push_error("Main: assign player_data and rival_data in the Inspector.")
		return

	player_fighter.setup(player_data)
	rival_fighter.setup(rival_data)
	_run_quick_test()


func _run_quick_test() -> void:
	var chop: MoveData = player_data.moves[0]
	print(player_fighter.get_status())
	print(rival_fighter.get_status())

	if player_fighter.can_use(chop):
		player_fighter.spend_stamina(chop.stamina_cost)
		rival_fighter.take_damage(chop.base_damage)

	print("--- After %s ---" % chop.move_name)
	print(player_fighter.get_status())
	print(rival_fighter.get_status())


func _print_fighter(data: FighterData) -> void:
	print(data.get_summary())
	if data.moves.is_empty():
		push_warning("%s has no moves assigned." % data.fighter_name)
		return
	for move in data.moves:
		print("  - %s" % move.get_summary())
