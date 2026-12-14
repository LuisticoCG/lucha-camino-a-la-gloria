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
@onready var result_label: Label = $ResultLabel
var rival_ai: RivalAI = RivalAI.new()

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
	
	combat.pin_attempted.connect(_on_pin_attempted)
	combat.combat_ended.connect(_on_combat_ended)
	combat.start_combat(player_fighter, rival_fighter)


func _build_move_buttons() -> void:
	for move in player_data.moves:
		var button: Button = Button.new()
		button.text = move.move_name
		button.pressed.connect(_on_move_button_pressed.bind(move))
		move_buttons.add_child(button)
		
	var pin_button: Button = Button.new()
	pin_button.text = "Cubrir"
	pin_button.pressed.connect(combat.perform_pin)
	move_buttons.add_child(pin_button)	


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
		var move: MoveData = rival_ai.choose_move(rival_fighter, player_fighter)
		if move == null:
			log_label.text = "%s está agotado..." % rival_data.fighter_name
			return
		combat.perform_move(move)
		if rival_ai.should_pin(player_fighter):
			combat.perform_pin()
			return



func _on_move_resolved(attacker: Fighter, move: MoveData, hit: bool) -> void:
	var result: String = "¡acierta!" if hit else "¡falla!"
	log_label.text = "%s usa %s... %s" % [attacker.data.fighter_name, move.move_name, result]

func _on_pin_attempted(attacker: Fighter, count: int) -> void:
	var counting: String = ""
	for i in range(1, count + 1):
		counting += "%d... " % i
	var ending: String = "¡se acabó!" if count == 3 else "¡se levanta!"
	log_label.text = "%s cubre... %s%s" % [attacker.data.fighter_name, counting, ending]


func _on_combat_ended(winner: Fighter) -> void:
	_set_buttons_enabled(false)
	result_label.text = "¡GANASTE!" if winner == player_fighter else "PERDISTE"
