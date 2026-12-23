extends Node2D
## Escena de combate. Conecta el CombatManager con la pantalla:
## animaciones, botones, comentarios y el resultado de la carrera.

const GAME_TITLE: String = "LUCHA: Camino a la Gloria"
const STUDIO_NAME: String = "Luístico Game Studios"
const RIVAL_THINK_TIME: float = 1.1

## Se usan solo si abres esta escena directamente (sin modo carrera).
@export var player_data: FighterData
@export var rival_data: FighterData

@onready var arena: ArenaView = $Arena
@onready var player_fighter: Fighter = $PlayerFighter
@onready var rival_fighter: Fighter = $RivalFighter
@onready var player_hud: FighterHUD = $PlayerHUD
@onready var rival_hud: FighterHUD = $RivalHUD
@onready var combat: CombatManager = $CombatManager

@onready var log_label: Label = $LogPanel/LogLabel
@onready var move_buttons: GridContainer = $MoveButtons
@onready var result_label: Label = $ResultPanel/Box/ResultLabel
@onready var result_detail: Label = $ResultPanel/Box/ResultDetail
@onready var result_panel: PanelContainer = $ResultPanel
@onready var result_buttons: HBoxContainer = $ResultPanel/Box/Buttons
@onready var banner: Label = $Banner

var stats: Dictionary = {"remates": 0, "reversiones": 0, "rendiciones": 0}
var move_button_map: Dictionary = {}
var turn_count: int = 0
var finisher_button: Button
var rival_ai: RivalAI = RivalAI.new()
var career_mode: bool = false


func _ready() -> void:
	print("%s de %s se inició correctamente." % [GAME_TITLE, STUDIO_NAME])
	result_panel.hide()
	banner.hide()

	career_mode = GameState.has_game and not GameState.is_champion()
	if career_mode:
		player_data = GameState.build_player_data()
		rival_data = Roster.build_rival(GameState.current_rival_id())
		arena.arena_id = GameState.current_arena_id()
		player_fighter.setup(player_data)
		rival_fighter.setup(rival_data)
		player_fighter.set_look(GameState.player_look(), true)
		rival_fighter.set_look(Roster.RIVALS[GameState.current_rival_id()]["look"], false)
	else:
		if player_data == null or rival_data == null:
			push_error("Main: assign player_data and rival_data in the Inspector.")
			return
		player_fighter.setup(player_data)
		rival_fighter.setup(rival_data)
		player_fighter.set_look(Roster.player_look(Roster.DEFAULT_COLORS, "aereo"), true)
		rival_fighter.set_look(Roster.RIVALS["catrin"]["look"], false)

	player_hud.bind_fighter(player_fighter)
	rival_hud.bind_fighter(rival_fighter)
	player_hud.name_label.text += "  ·  %s" % Roster.alignment_label(player_data.alignment)
	rival_hud.name_label.text = "%s  ·  %s" % [Roster.alignment_label(rival_data.alignment), rival_data.fighter_name]
	rival_hud.alignment = BoxContainer.ALIGNMENT_BEGIN
	rival_hud.name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	combat.turn_started.connect(_on_turn_started)
	combat.move_resolved.connect(_on_move_resolved)
	combat.pin_attempted.connect(_on_pin_attempted)
	combat.rest_performed.connect(_on_rest_performed)
	combat.combat_ended.connect(_on_combat_ended)
	combat.move_crashed.connect(_on_move_crashed)
	combat.submission_attempted.connect(_on_submission_attempted)
	combat.move_countered.connect(_on_move_countered)
	_build_move_buttons()

	log_label.text = "¡Bienvenidos a %s!" % Career.get_arena(arena.arena_id)["name"]
	_set_buttons_enabled(false)
	AudioManager.stop_music()
	AudioManager.play_sfx("cheer", 0.0, -4.0)
	await _show_banner("%s  vs  %s" % [player_data.fighter_name.to_upper(), rival_data.fighter_name.to_upper()], 1.6)
	AudioManager.play_sfx("bell", 0.0)
	AudioManager.play_music("combat")
	combat.start_combat(player_fighter, rival_fighter)


func _build_move_buttons() -> void:
	for move in player_data.moves:
		var button := _add_action_button(move.move_name, combat.perform_move.bind(move))
		button.tooltip_text = "%s\nDaño %d · Stamina %d · Precisión %d%%" % [
			move.description, move.base_damage, move.stamina_cost, int(move.base_accuracy * 100)
		]
		move_button_map[button] = move
	var pin := _add_action_button("Cubrir", combat.perform_pin)
	pin.tooltip_text = "Intenta el conteo de tres. Funciona mejor si el rival tiene poca salud."
	var rest := _add_action_button("Descansar", combat.perform_rest)
	rest.tooltip_text = "Recupera stamina. Pierdes el turno."
	finisher_button = _add_action_button("¡%s!" % player_data.finisher.move_name.to_upper(), combat.perform_finisher)
	finisher_button.tooltip_text = "Tu remate. Necesita el momentum lleno."
	finisher_button.add_theme_color_override("font_color", UITheme.GOLD_LIGHT)


func _add_action_button(text: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(122, 26)
	button.add_theme_font_size_override("font_size", UITheme.FONT_SMALL)
	button.pressed.connect(action)
	move_buttons.add_child(button)
	return button


func _set_buttons_enabled(enabled: bool) -> void:
	for button in move_buttons.get_children():
		button.disabled = not enabled


func _update_player_buttons() -> void:
	for button in move_button_map:
		var move: MoveData = move_button_map[button]
		button.disabled = not player_fighter.can_use(move)
	var finisher := player_fighter.data.finisher
	finisher_button.disabled = not (player_fighter.has_full_momentum() and player_fighter.can_use(finisher))


# --- Turnos -------------------------------------------------------------------

func _on_turn_started(fighter: Fighter) -> void:
	turn_count += 1
	var is_player_turn: bool = fighter == player_fighter
	_set_buttons_enabled(false)
	if is_player_turn:
		await get_tree().create_timer(0.6).timeout
		if combat.is_over:
			return
		_set_buttons_enabled(true)
		_update_player_buttons()
		return

	await get_tree().create_timer(RIVAL_THINK_TIME).timeout
	if combat.is_over:
		return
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


# --- Reacciones a lo que pasa en el ring -----------------------------------------

func _other(fighter: Fighter) -> Fighter:
	return rival_fighter if fighter == player_fighter else player_fighter


func _on_move_resolved(attacker: Fighter, move: MoveData, hit: bool, damage: int) -> void:
	var defender := _other(attacker)
	var is_finisher := move == attacker.data.finisher
	attacker.play_attack(defender, move)
	AudioManager.play_sfx("swing")
	if is_finisher:
		stats["remates"] += 1
		AudioManager.play_sfx("finisher", 0.0)
		_show_banner("¡%s!" % move.move_name.to_upper(), 1.0)
	if hit:
		log_label.text = "%s aplica %s... ¡conecta! (%d de daño)" % [attacker.data.fighter_name, move.move_name, damage]
		await get_tree().create_timer(0.3).timeout
		defender.play_hit()
		defender.show_popup("-%d" % damage, Color("#ff5a4f") if not is_finisher else UITheme.GOLD_LIGHT)
		var heavy := is_finisher or move.move_type == MoveData.MoveType.POWER or damage >= 18
		AudioManager.play_sfx("heavy_hit" if heavy else "hit")
		if is_finisher or randf() < 0.25:
			_crowd_reacts(attacker)
	else:
		log_label.text = "%s intenta %s... ¡falla!" % [attacker.data.fighter_name, move.move_name]
		await get_tree().create_timer(0.3).timeout
		defender.show_popup("¡ESQUIVA!", UITheme.WHITE)


func _on_move_crashed(attacker: Fighter, damage: int) -> void:
	log_label.text += " ¡Se estrella contra la lona! (%d)" % damage
	await get_tree().create_timer(0.45).timeout
	AudioManager.play_sfx("crash")
	attacker.play_crash()
	attacker.show_popup("-%d" % damage, Color("#ff5a4f"))


func _on_pin_attempted(attacker: Fighter, count: int) -> void:
	var defender := _other(attacker)
	var counting: String = ""
	for i in range(1, count + 1):
		counting += "%d... " % i
	var ending: String = "¡SE ACABÓ!" if count == 3 else "¡se levanta!"
	log_label.text = "%s cubre... %s%s" % [attacker.data.fighter_name, counting, ending]
	defender.show_popup("%d" % count, UITheme.WHITE if count < 3 else UITheme.GOLD_LIGHT)
	for i in count:
		AudioManager.play_sfx("count", 0.02)
		await get_tree().create_timer(0.4).timeout
	if count < 3:
		AudioManager.play_sfx("cheer", 0.05, -6.0)


func _on_rest_performed(fighter: Fighter, amount: int) -> void:
	log_label.text = "%s toma aire y recupera %d de stamina." % [fighter.data.fighter_name, amount]
	fighter.play_rest()
	AudioManager.play_sfx("rest")
	fighter.show_popup("+%d STA" % amount, Color("#2fb7d8"))


func _on_submission_attempted(_attacker: Fighter, defender: Fighter, gave_up: bool) -> void:
	stats["rendiciones"] += 1
	if gave_up:
		log_label.text += " ¡%s se rinde!" % defender.data.fighter_name
	else:
		log_label.text += " ¡%s aguanta!" % defender.data.fighter_name


func _on_move_countered(attacker: Fighter, defender: Fighter, move: MoveData, damage: int) -> void:
	stats["reversiones"] += 1
	log_label.text = "%s intenta %s... ¡%s lo revierte! (%d de daño)" % [attacker.data.fighter_name, move.move_name, defender.data.fighter_name, damage]
	defender.play_attack(attacker, move)
	AudioManager.play_sfx("swing")
	await get_tree().create_timer(0.3).timeout
	AudioManager.play_sfx("hit")
	_crowd_reacts(defender)
	attacker.play_hit()
	attacker.show_popup("¡REVERSIÓN! -%d" % damage, Color("#ff5a4f"))


# --- Final -------------------------------------------------------------------------

func _on_combat_ended(winner: Fighter) -> void:
	print("Lucha terminada en %d turnos | %s" % [turn_count, stats])
	_set_buttons_enabled(false)
	var player_won := winner == player_fighter
	await get_tree().create_timer(0.8).timeout
	AudioManager.stop_music()
	AudioManager.play_sfx("bell", 0.0)
	AudioManager.play_music("victory" if player_won else "defeat")
	_crowd_reacts(winner)
	_other(winner).play_down()
	winner.play_victory()

	for child in result_buttons.get_children():
		child.queue_free()

	if player_won:
		result_label.text = "¡GANASTE!"
		result_label.add_theme_color_override("font_color", UITheme.GOLD_LIGHT)
	else:
		result_label.text = "PERDISTE"
		result_label.add_theme_color_override("font_color", Color("#ff5a4f"))
	result_detail.text = "%d turnos · %d remates · %d reversiones" % [turn_count, stats["remates"], stats["reversiones"]]

	if career_mode:
		if player_won:
			GameState.register_win()
			var next := GameState.ENDING_SCENE if GameState.is_champion() else GameState.HUB_SCENE
			result_buttons.add_child(UITheme.button("Continuar", GameState.go_to.bind(next)))
		else:
			GameState.register_loss()
			result_buttons.add_child(UITheme.button("Revancha", _on_restart_pressed))
			result_buttons.add_child(UITheme.button("Volver a la carrera", GameState.go_to.bind(GameState.HUB_SCENE)))
	else:
		result_buttons.add_child(UITheme.button("Revancha", _on_restart_pressed))
		result_buttons.add_child(UITheme.button("Menú", GameState.go_to.bind(GameState.TITLE_SCENE)))

	await get_tree().create_timer(0.8).timeout
	result_panel.show()
	(result_buttons.get_child(0) as Button).grab_focus()


## Los técnicos se llevan aplausos; los rudos, abucheos.
func _crowd_reacts(fighter: Fighter) -> void:
	if fighter.data.alignment == "rudo":
		AudioManager.play_sfx("boo", 0.05, -3.0)
	else:
		AudioManager.play_sfx("cheer", 0.05, -3.0)


func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()


func _show_banner(text: String, seconds: float) -> void:
	banner.text = text
	banner.show()
	banner.scale = Vector2(1.4, 1.4)
	banner.modulate.a = 0.0
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(banner, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(banner, "modulate:a", 1.0, 0.2)
	await get_tree().create_timer(seconds).timeout
	var out := create_tween()
	out.tween_property(banner, "modulate:a", 0.0, 0.25)
	await out.finished
	banner.hide()
