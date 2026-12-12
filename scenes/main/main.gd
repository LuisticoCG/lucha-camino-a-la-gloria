extends Node2D

const GAME_TITLE: String = "LUCHA: Camino a la Gloria"
const STUDIO_NAME: String = "Luístico Game Studios"

@export var player_data: FighterData
@export var rival_data: FighterData


func _ready() -> void:
	print("%s de %s se inició correctamente." % [GAME_TITLE, STUDIO_NAME])

	if player_data == null or rival_data == null:
		push_error("Main: assign player_data and rival_data in the Inspector.")
		return

	print(player_data.get_summary())
	print(rival_data.get_summary())
