extends Node2D

const GAME_TITLE: String = "LUCHA: Camino a la Gloria"
const STUDIO_NAME: String = "Luístico Game Studios"

@export var player_data: FighterData
@export var rival_data: FighterData
@onready var player_fighter: Fighter = $PlayerFighter
@onready var rival_fighter: Fighter = $RivalFighter
@onready var player_hud: FighterHUD = $PlayerHUD
@onready var rival_hud: FighterHUD = $RivalHUD
@onready var combat: CombatManager = $CombatManager
@onready var log_label: Label = $LogLabel
@onready var move_buttons: HBoxContainer = $MoveButtons

func _ready() -> void:
	print("%s de %s se inició correctamente." % [GAME_TITLE, STUDIO_NAME])

	if player_data == null or rival_data == null:
		push_error("Main: assign player_data and rival_data in the Inspector.")
		return

	player_fighter.setup(player_data)
	rival_fighter.setup(rival_data)
	player_hud.bind_fighter(player_fighter)
	rival_hud.bind_fighter(rival_fighter)
	
	combat.turn_started.connect(_on_turn_started)
	combat.move_resolved.connect(_on_move_resolved)
	_build_move_buttons()
	combat.start_combat(player_fighter, rival_fighter)


func _build_move_buttons() -> void:
	for move in player_data.moves:
		var button: Button = Button.new()
		button.text = move.move_name
		button.pressed.connect(_on_move_button_pressed.bind(move))
		move_buttons.add_child(button)


func _set_buttons_enabled(enabled: bool) -> void:
	for button in move_buttons.get_children():
		button.disabled = not enabled


func _on_move_button_pressed(move: MoveData) -> void:
	combat.perform_move(move)


func _on_turn_started(fighter: Fighter) -> void:
	var is_player_turn: bool = fighter == player_fighter
	_set_buttons_enabled(is_player_turn)
	if not is_player_turn:
		await get_tree().create_timer(0.8).timeout
		combat.perform_move(_pick_rival_move())


# Placeholder until the AI task: first move the rival can afford.
func _pick_rival_move() -> MoveData:
	for move in rival_data.moves:
		if rival_fighter.can_use(move):
			return move
	return rival_data.moves[0]


func _on_move_resolved(attacker: Fighter, move: MoveData, hit: bool) -> void:
	var result: String = "¡acierta!" if hit else "¡falla!"
	log_label.text = "%s usa %s... %s" % [attacker.data.fighter_name, move.move_name, result]
