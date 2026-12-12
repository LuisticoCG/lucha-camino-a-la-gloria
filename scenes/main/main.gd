extends Node2D

const GAME_TITLE: String = "LUCHA: Camino a la Gloria"
const STUDIO_NAME: String = "Luístico Game Studios"

@export var player_data: FighterData
@export var rival_data: FighterData
@onready var player_fighter: Fighter = $PlayerFighter
@onready var rival_fighter: Fighter = $RivalFighter
@onready var player_hud: FighterHUD = $PlayerHUD
@onready var rival_hud: FighterHUD = $RivalHUD


func _ready() -> void:
	print("%s de %s se inició correctamente." % [GAME_TITLE, STUDIO_NAME])

	if player_data == null or rival_data == null:
		push_error("Main: assign player_data and rival_data in the Inspector.")
		return

	player_fighter.setup(player_data)
	rival_fighter.setup(rival_data)
	player_hud.bind_fighter(player_fighter)
	rival_hud.bind_fighter(rival_fighter)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_debug_hit()


# Temporary: lets us test the bars until the turn system exists.
func _debug_hit() -> void:
	var chop: MoveData = player_data.moves[0]
	if not player_fighter.can_use(chop):
		print("Not enough stamina for %s." % chop.move_name)
		return
	player_fighter.spend_stamina(chop.stamina_cost)
	rival_fighter.take_damage(chop.base_damage)
