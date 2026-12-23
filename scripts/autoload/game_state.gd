extends Node
## Estado global de la partida (autoload "GameState").
## Vive en todas las escenas: guarda a tu luchador y tu avance en la carrera.

const SAVE_PATH := "user://lucha_save.json"
const SAVE_VERSION := 1

const TITLE_SCENE := "res://scenes/ui/title_screen.tscn"
const CREATION_SCENE := "res://scenes/ui/creation_screen.tscn"
const HUB_SCENE := "res://scenes/ui/career_hub.tscn"
const COMBAT_SCENE := "res://scenes/main/main.tscn"
const ENDING_SCENE := "res://scenes/ui/ending_screen.tscn"

var player_name: String = "Último Rey"
var style: String = "aereo"
var alignment: String = "tecnico"
var colors: Dictionary = Roster.DEFAULT_COLORS.duplicate()
var attributes: Dictionary = {}
var max_health: int = 100
var max_stamina: int = 100
var unspent_points: int = 0
var career_index: int = 0
var wins: int = 0
var losses: int = 0
var has_game: bool = false
## Resultado de la última lucha para mostrarlo en la carrera: "", "win" o "loss".
var last_result: String = ""


func _ready() -> void:
	get_tree().root.theme = UITheme.build()


func new_game(new_name: String, new_style: String, new_colors: Dictionary, new_attributes: Dictionary, new_alignment: String = "tecnico") -> void:
	player_name = new_name.strip_edges() if not new_name.strip_edges().is_empty() else "Último Rey"
	style = new_style
	alignment = new_alignment
	colors = new_colors.duplicate()
	attributes = new_attributes.duplicate()
	max_health = 100
	max_stamina = 100
	unspent_points = 0
	career_index = 0
	wins = 0
	losses = 0
	last_result = ""
	has_game = true
	save_game()


func build_player_data() -> FighterData:
	var data := FighterData.new()
	data.fighter_name = player_name
	data.max_health = max_health
	data.max_stamina = max_stamina
	for key in attributes:
		data.set(key, attributes[key])
	data.moves = MoveLibrary.build_list(Roster.STYLES[style]["moves"])
	data.finisher = Roster.build_player_finisher(style)
	Roster.apply_alignment(data, alignment)
	return data


func player_look() -> Dictionary:
	return Roster.player_look(colors, style)


func is_champion() -> bool:
	return has_game and career_index >= Career.fight_count()


func current_fight() -> Dictionary:
	return Career.get_fight(career_index)


func current_rival_id() -> String:
	return current_fight().get("rival", "galan")


func current_arena_id() -> String:
	return current_fight().get("arena", "gym")


func register_win() -> void:
	wins += 1
	career_index += 1
	unspent_points += Career.POINTS_PER_WIN
	max_health += Career.HEALTH_PER_WIN
	max_stamina += Career.STAMINA_PER_WIN
	last_result = "win"
	save_game()


func register_loss() -> void:
	losses += 1
	last_result = "loss"
	save_game()


func spend_point(attribute: String) -> bool:
	if unspent_points <= 0 or not attributes.has(attribute):
		return false
	if attributes[attribute] >= 100:
		return false
	attributes[attribute] += 1
	unspent_points -= 1
	return true


func go_to(scene_path: String) -> void:
	get_tree().change_scene_to_file(scene_path)


# --- Guardado ---------------------------------------------------------------

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> void:
	var payload := {
		"version": SAVE_VERSION,
		"player_name": player_name,
		"style": style,
		"alignment": alignment,
		"colors": colors,
		"attributes": attributes,
		"max_health": max_health,
		"max_stamina": max_stamina,
		"unspent_points": unspent_points,
		"career_index": career_index,
		"wins": wins,
		"losses": losses,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("No se pudo guardar: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(payload, "\t"))


func load_game() -> bool:
	if not has_save():
		return false
	var text := FileAccess.get_file_as_string(SAVE_PATH)
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("El archivo de guardado está dañado.")
		return false
	var data: Dictionary = parsed
	player_name = str(data.get("player_name", "Último Rey"))
	style = str(data.get("style", "aereo"))
	if style == "rudo":
		style = "brawler"
	if not Roster.STYLES.has(style):
		style = "aereo"
	alignment = str(data.get("alignment", "tecnico"))
	if not Roster.ALIGNMENTS.has(alignment):
		alignment = "tecnico"
	colors = Roster.DEFAULT_COLORS.duplicate()
	var saved_colors: Dictionary = data.get("colors", {})
	for key in colors:
		if saved_colors.has(key):
			colors[key] = str(saved_colors[key])
	attributes = Roster.STYLES[style]["attributes"].duplicate()
	var saved_attributes: Dictionary = data.get("attributes", {})
	for key in attributes:
		if saved_attributes.has(key):
			attributes[key] = clampi(int(saved_attributes[key]), 1, 100)
	# JSON guarda todos los números como float: por eso int().
	max_health = int(data.get("max_health", 100))
	max_stamina = int(data.get("max_stamina", 100))
	unspent_points = int(data.get("unspent_points", 0))
	career_index = clampi(int(data.get("career_index", 0)), 0, Career.fight_count())
	wins = int(data.get("wins", 0))
	losses = int(data.get("losses", 0))
	last_result = ""
	has_game = true
	return true
