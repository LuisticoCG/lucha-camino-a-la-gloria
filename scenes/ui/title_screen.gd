extends Control
## Pantalla de título: Nueva partida, Continuar y Salir.

var _continue_button: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	AudioManager.play_music("menu")

	var arena := ArenaView.new()
	arena.arena_id = "metropoli"
	arena.dim = 0.45
	add_child(arena)

	var hero := WrestlerSprite.new()
	hero.look = Roster.player_look(Roster.DEFAULT_COLORS, "aereo")
	hero.position = Vector2(150, 250)
	hero.scale = Vector2(1.6, 1.6)
	hero.pose = "victory"
	add_child(hero)

	var champ := WrestlerSprite.new()
	champ.look = Roster.RIVALS["bisturi"]["look"]
	champ.position = Vector2(490, 250)
	champ.scale = Vector2(-1.6, 1.6)
	add_child(champ)

	var title := UITheme.label("LUCHA", 64, UITheme.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	title.add_theme_constant_override("outline_size", 10)
	title.position = Vector2(0, 52)
	title.size = Vector2(640, 70)
	add_child(title)

	var subtitle := UITheme.label("CAMINO A LA GLORIA", UITheme.FONT_BIG, UITheme.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	subtitle.add_theme_color_override("font_outline_color", Color.BLACK)
	subtitle.add_theme_constant_override("outline_size", 6)
	subtitle.position = Vector2(0, 122)
	subtitle.size = Vector2(640, 26)
	add_child(subtitle)

	var menu := VBoxContainer.new()
	menu.position = Vector2(250, 168)
	menu.custom_minimum_size = Vector2(140, 0)
	menu.add_theme_constant_override("separation", 6)
	add_child(menu)

	var new_game := UITheme.button("Nueva partida", _on_new_game_pressed)
	_continue_button = UITheme.button("Continuar", _on_continue_pressed)
	var quit := UITheme.button("Salir", get_tree().quit)
	for b in [new_game, _continue_button, quit]:
		b.custom_minimum_size = Vector2(140, 26)
		menu.add_child(b)
	_continue_button.disabled = not GameState.has_save()

	var studio := UITheme.label("Luístico Game Studios · 2026   ·   M: silenciar", UITheme.FONT_SMALL, UITheme.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	studio.position = Vector2(0, 336)
	studio.size = Vector2(640, 16)
	add_child(studio)

	if _continue_button.disabled:
		new_game.grab_focus()
	else:
		_continue_button.grab_focus()


func _on_new_game_pressed() -> void:
	GameState.go_to(GameState.CREATION_SCENE)


func _on_continue_pressed() -> void:
	if not GameState.load_game():
		_continue_button.disabled = true
		return
	GameState.go_to(GameState.ENDING_SCENE if GameState.is_champion() else GameState.HUB_SCENE)
