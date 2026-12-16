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
@onready var move_buttons: GridContainer = $MoveButtons
@onready var result_label: Label = $ResultLabel
@onready var restart_button: Button = $RestartButton


var stats: Dictionary = {"remates": 0, "reversiones": 0, "rendiciones": 0}
var move_button_map: Dictionary = {}
var turn_count: int = 0
var finisher_button: Button
var rival_ai: RivalAI = RivalAI.new()


func _ready() -> void:
	print("%s de %s se inició correctamente." % [GAME_TITLE, STUDIO_NAME])
	restart_button.hide()
	restart_button.pressed.connect(_on_restart_pressed)

	if player_data == null or rival_data == null:
		push_error("Main: assign player_data and rival_data in the Inspector.")
		return

	player_fighter.setup(player_data)
	rival_fighter.setup(rival_data)
	player_hud.bind_fighter(player_fighter)
	rival_hud.bind_fighter(rival_fighter)

	combat.turn_started.connect(_on_turn_started)
	combat.move_resolved.connect(_on_move_resolved)
	combat.pin_attempted.connect(_on_pin_attempted)
	combat.rest_performed.connect(_on_rest_performed)
	combat.combat_ended.connect(_on_combat_ended)
	_build_move_buttons()
	
	combat.move_crashed.connect(_on_move_crashed)
	combat.submission_attempted.connect(_on_submission_attempted)
	combat.move_countered.connect(_on_move_countered)
	combat.start_combat(player_fighter, rival_fighter)


func _build_move_buttons() -> void:
	for move in player_data.moves:
		var button := _add_action_button(move.move_name, combat.perform_move.bind(move))
		button.tooltip_text = "Cuesta %d de stamina" % move.stamina_cost
		move_button_map[button] = move
	_add_action_button("Cubrir", combat.perform_pin)
	_add_action_button("Descansar", combat.perform_rest)
	finisher_button = _add_action_button("¡REMATE!", combat.perform_finisher)

func _add_action_button(text: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.pressed.connect(action)
	move_buttons.add_child(button)
	return button


func _set_buttons_enabled(enabled: bool) -> void:
	for button in move_buttons.get_children():
		button.disabled = not enabled


func _on_turn_started(fighter: Fighter) -> void:
	turn_count += 1
	var is_player_turn: bool = fighter == player_fighter
	_set_buttons_enabled(is_player_turn)
	if is_player_turn:
		_update_player_buttons()
		return

	await get_tree().create_timer(0.8).timeout
	if rival_fighter.has_full_momentum() and rival_fighter.can_use(rival_fighter.data.finisher):
		combat.perform_finisher()
		return
	if rival_ai.should_pin(player_fighter):
		combat.perform_pin()
		return
	var move: MoveData = rival_ai.choose_move(rival_fighter, player_fighter)
	if move == null:
		combat.perform_rest()
		return
	combat.perform_move(move)


func _on_move_resolved(attacker: Fighter, move: MoveData, hit: bool, damage: int) -> void:
	var result := ("¡acierta! (%d de daño)" % damage) if hit else "¡falla!"
	log_label.text = "%s usa %s... %s" % [attacker.data.fighter_name, move.move_name, result]
	if move == attacker.data.finisher:
		stats["remates"] += 1
func _on_move_crashed(attacker: Fighter, damage: int) -> void:
	log_label.text += " ¡%s se estrella! (%d de daño)" % [attacker.data.fighter_name, damage]

func _on_pin_attempted(attacker: Fighter, count: int) -> void:
	var counting: String = ""
	for i in range(1, count + 1):
		counting += "%d... " % i
	var ending: String = "¡se acabó!" if count == 3 else "¡se levanta!"
	log_label.text = "%s cubre... %s%s" % [attacker.data.fighter_name, counting, ending]


func _on_rest_performed(fighter: Fighter, amount: int) -> void:
	log_label.text = "%s descansa y recupera %d de stamina." % [fighter.data.fighter_name, amount]


func _on_combat_ended(winner: Fighter) -> void:
	print("Lucha terminada en %d turnos" % turn_count)
	_set_buttons_enabled(false)
	result_label.text = "¡GANASTE!" if winner == player_fighter else "PERDISTE"
	restart_button.show()
	print("Lucha terminada en %d turnos | %s" % [turn_count, stats])


func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()
func _on_submission_attempted(_attacker: Fighter, defender: Fighter, gave_up: bool) -> void:
	stats["rendiciones"] += 1
	if gave_up:
		log_label.text += " ¡%s se rinde!" % defender.data.fighter_name
	else:
		log_label.text += " ¡%s aguanta!" % defender.data.fighter_name
	
		stats["rendiciones"] += 1	
func _on_move_countered(attacker: Fighter, defender: Fighter, move: MoveData, damage: int) -> void:
	stats["reversiones"] += 1
	log_label.text = "%s intenta %s... ¡%s lo revierte! (%d de daño)" % [attacker.data.fighter_name, move.move_name, defender.data.fighter_name, damage]

func _update_player_buttons() -> void:
	for button in move_button_map:
		var move: MoveData = move_button_map[button]
		button.disabled = not player_fighter.can_use(move)
	var finisher := player_fighter.data.finisher
	finisher_button.disabled = not (player_fighter.has_full_momentum() and player_fighter.can_use(finisher))
