extends Control
## Final de la carrera: el Último Rey es campeón.


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	AudioManager.play_music("victory")
	AudioManager.play_sfx("cheer", 0.0)
	var arena := ArenaView.new()
	arena.arena_id = "metropoli"
	add_child(arena)

	var hero := WrestlerSprite.new()
	hero.look = GameState.player_look()
	hero.pose = "victory"
	hero.position = Vector2(320, 246)
	hero.scale = Vector2(1.6, 1.6)
	add_child(hero)
	var belt := BeltView.new()
	belt.position = Vector2(320, 246 - 36 * 1.6)
	add_child(belt)

	var title := UITheme.label("¡CAMPEÓN NACIONAL!", UITheme.FONT_HUGE, UITheme.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	title.add_theme_constant_override("outline_size", 10)
	title.position = Vector2(0, 12)
	title.size = Vector2(640, 44)
	add_child(title)

	var panel := PanelContainer.new()
	panel.position = Vector2(60, 250)
	panel.size = Vector2(520, 100)
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)
	var text := UITheme.label("%s venció a Doctor Bisturí y ganó el %s en la Arena Metrópoli. La corona de Don Chuy regresó a casa." % [GameState.player_name, Career.TITLE_NAME], UITheme.FONT_SMALL, UITheme.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size = Vector2(500, 28)
	box.add_child(text)
	box.add_child(UITheme.label("Récord: %d victorias · %d derrotas" % [GameState.wins, GameState.losses], UITheme.FONT_SMALL, UITheme.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(UITheme.label("Un juego de Luis Castro · Luístico Game Studios", UITheme.FONT_SMALL, UITheme.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	var back := UITheme.button("Volver al título", GameState.go_to.bind(GameState.TITLE_SCENE))
	box.add_child(back)
	back.grab_focus()
