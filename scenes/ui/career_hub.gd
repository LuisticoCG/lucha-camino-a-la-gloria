extends Control
## Pantalla de la carrera: progreso, próxima lucha, historia y entrenamiento.

var _training_panel: PanelContainer
var _train_button: Button
var _points_label: Label
var _value_labels: Dictionary = {}
var _fight_button: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	AudioManager.play_music("menu")
	if not GameState.has_game:
		GameState.go_to(GameState.TITLE_SCENE)
		return

	var fight := GameState.current_fight()
	var arena_info := Career.get_arena(GameState.current_arena_id())
	var rival_info: Dictionary = Roster.RIVALS[GameState.current_rival_id()]

	var arena := ArenaView.new()
	arena.arena_id = GameState.current_arena_id()
	arena.dim = 0.25
	add_child(arena)

	# Encabezado.
	var header := PanelContainer.new()
	header.position = Vector2(8, 6)
	header.size = Vector2(624, 52)
	add_child(header)
	var hbox := HBoxContainer.new()
	header.add_child(hbox)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 0)
	hbox.add_child(left)
	left.add_child(UITheme.label(str(arena_info["name"]).to_upper(), UITheme.FONT_NORMAL + 2, UITheme.GOLD_LIGHT))
	left.add_child(UITheme.label(str(arena_info["subtitle"]), UITheme.FONT_SMALL, UITheme.MUTED))
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 2)
	hbox.add_child(right)
	right.add_child(UITheme.label("Lucha %d de %d   ·   %d G - %d P" % [GameState.career_index + 1, Career.fight_count(), GameState.wins, GameState.losses], UITheme.FONT_SMALL, UITheme.WHITE, HORIZONTAL_ALIGNMENT_RIGHT))
	right.add_child(_progress_track())

	# Luchadores.
	var player := WrestlerSprite.new()
	player.look = GameState.player_look()
	player.position = Vector2(200, 246)
	player.scale = Vector2(1.3, 1.3)
	add_child(player)
	var rival := WrestlerSprite.new()
	rival.look = rival_info["look"]
	rival.position = Vector2(440, 246)
	rival.scale = Vector2(-1.3, 1.3)
	add_child(rival)

	add_child(_name_tag(GameState.player_name, Vector2(110, 66)))
	add_child(_alignment_tag(GameState.alignment, Vector2(110, 84)))
	add_child(_name_tag(str(rival_info["name"]), Vector2(350, 66)))
	add_child(_alignment_tag(str(rival_info["alignment"]), Vector2(350, 84)))
	var vs := UITheme.label("VS", 30, UITheme.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER)
	vs.add_theme_color_override("font_outline_color", Color.BLACK)
	vs.add_theme_constant_override("outline_size", 8)
	vs.position = Vector2(270, 130)
	vs.size = Vector2(100, 40)
	add_child(vs)

	if GameState.last_result != "":
		var message := "¡Victoria! +%d puntos de entrenamiento." % Career.POINTS_PER_WIN if GameState.last_result == "win" else "Perdiste, pero la carrera sigue. Entrena y vuelve a intentarlo."
		var notice := UITheme.label(message, UITheme.FONT_SMALL, UITheme.GOLD_LIGHT if GameState.last_result == "win" else Color("#ff8a7f"), HORIZONTAL_ALIGNMENT_CENTER)
		notice.add_theme_color_override("font_outline_color", Color.BLACK)
		notice.add_theme_constant_override("outline_size", 4)
		notice.position = Vector2(0, 176)
		notice.size = Vector2(640, 16)
		add_child(notice)
		GameState.last_result = ""

	# Historia y acciones.
	var story_panel := PanelContainer.new()
	story_panel.position = Vector2(8, 256)
	story_panel.size = Vector2(624, 98)
	add_child(story_panel)
	var story_box := VBoxContainer.new()
	story_box.add_theme_constant_override("separation", 4)
	story_panel.add_child(story_box)
	var story := UITheme.label(str(fight["story"]), UITheme.FONT_SMALL, UITheme.WHITE)
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story.custom_minimum_size = Vector2(600, 40)
	story_box.add_child(story)
	var tagline := UITheme.label("%s: %s" % [rival_info["name"], rival_info["tagline"]], UITheme.FONT_SMALL, UITheme.MUTED)
	tagline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_box.add_child(tagline)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 6)
	story_box.add_child(actions)
	_fight_button = UITheme.button("¡A LUCHAR!", GameState.go_to.bind(GameState.COMBAT_SCENE))
	_fight_button.add_theme_color_override("font_color", UITheme.GOLD_LIGHT)
	_train_button = UITheme.button("", _open_training)
	var save_quit := UITheme.button("Guardar y salir", _on_save_quit)
	for b in [_fight_button, _train_button, save_quit]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 22)
		actions.add_child(b)

	_build_training_panel()
	_refresh_training()
	_fight_button.grab_focus()


func _name_tag(text: String, pos: Vector2) -> Label:
	var l := UITheme.label(text.to_upper(), UITheme.FONT_NORMAL + 2, UITheme.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 5)
	l.position = pos
	l.size = Vector2(180, 18)
	return l


func _alignment_tag(alignment: String, pos: Vector2) -> Label:
	var l := UITheme.label(Roster.alignment_label(alignment).to_upper(), UITheme.FONT_SMALL, Roster.alignment_color(alignment), HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 4)
	l.position = pos
	l.size = Vector2(180, 14)
	return l


## Una bolita por lucha: dorada si ya la ganaste, blanca la actual.
func _progress_track() -> HBoxContainer:
	var track := HBoxContainer.new()
	track.alignment = BoxContainer.ALIGNMENT_END
	track.add_theme_constant_override("separation", 3)
	var last_arena := ""
	for i in Career.fight_count():
		var arena_id: String = Career.FIGHTS[i]["arena"]
		if last_arena != "" and arena_id != last_arena:
			var gap := Control.new()
			gap.custom_minimum_size = Vector2(4, 0)
			track.add_child(gap)
		last_arena = arena_id
		var dot := ColorRect.new()
		dot.custom_minimum_size = Vector2(8, 8)
		if i < GameState.career_index:
			dot.color = UITheme.GOLD
		elif i == GameState.career_index:
			dot.color = UITheme.WHITE
		else:
			dot.color = Color("#33333d")
		dot.tooltip_text = Roster.RIVALS[Career.FIGHTS[i]["rival"]]["name"] if i <= GameState.career_index else "???"
		track.add_child(dot)
	return track


# --- Entrenamiento -------------------------------------------------------------

func _build_training_panel() -> void:
	_training_panel = PanelContainer.new()
	_training_panel.position = Vector2(170, 70)
	_training_panel.size = Vector2(300, 200)
	_training_panel.hide()
	add_child(_training_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	_training_panel.add_child(box)
	box.add_child(UITheme.label("ENTRENAMIENTO", UITheme.FONT_NORMAL + 2, UITheme.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER))
	_points_label = UITheme.label("", UITheme.FONT_SMALL, UITheme.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(_points_label)
	for key in Roster.ATTRIBUTE_NAMES:
		var row := HBoxContainer.new()
		var name_label := UITheme.label(Roster.ATTRIBUTE_NAMES[key], UITheme.FONT_SMALL)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)
		var value := UITheme.label("", UITheme.FONT_NORMAL, UITheme.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		value.custom_minimum_size = Vector2(30, 0)
		row.add_child(value)
		_value_labels[key] = value
		var plus := UITheme.button("+", _on_train.bind(key))
		plus.custom_minimum_size = Vector2(24, 18)
		row.add_child(plus)
		box.add_child(row)
	var health := UITheme.label("Salud %d · Stamina %d (suben con cada victoria)" % [GameState.max_health, GameState.max_stamina], UITheme.FONT_SMALL, UITheme.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(health)
	var done := UITheme.button("Listo", _close_training)
	box.add_child(done)


func _open_training() -> void:
	_training_panel.show()


func _close_training() -> void:
	_training_panel.hide()
	GameState.save_game()
	_fight_button.grab_focus()


func _on_train(key: String) -> void:
	if GameState.spend_point(key):
		_refresh_training()


func _refresh_training() -> void:
	_train_button.text = "Entrenar (%d)" % GameState.unspent_points
	_points_label.text = "Puntos disponibles: %d" % GameState.unspent_points
	for key in _value_labels:
		_value_labels[key].text = str(GameState.attributes[key])


func _on_save_quit() -> void:
	GameState.save_game()
	GameState.go_to(GameState.TITLE_SCENE)
