extends Control
## Creación de personaje: nombre, estilo, colores y reparto de puntos.

const COLOR_SLOTS := {"main": "Base", "accent": "Detalles", "lines": "Líneas"}

var _style: String = "aereo"
var _alignment: String = "tecnico"
var _alignment_buttons: Dictionary = {}
var _alignment_description: Label
var _colors: Dictionary = Roster.DEFAULT_COLORS.duplicate()
var _attributes: Dictionary = {}
var _points: int = Roster.STARTING_POINTS

var _preview: WrestlerSprite
var _name_edit: LineEdit
var _style_buttons: Dictionary = {}
var _style_description: Label
var _swatches: Dictionary = {}
var _value_labels: Dictionary = {}
var _points_label: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	AudioManager.play_music("menu")
	var arena := ArenaView.new()
	arena.arena_id = "gym"
	arena.dim = 0.55
	add_child(arena)

	var title := UITheme.label("CREA A TU LUCHADOR", UITheme.FONT_BIG, UITheme.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER)
	title.position = Vector2(0, 8)
	title.size = Vector2(640, 26)
	add_child(title)

	_preview = WrestlerSprite.new()
	_preview.position = Vector2(112, 300)
	_preview.scale = Vector2(2.4, 2.4)
	add_child(_preview)

	var panel := PanelContainer.new()
	panel.position = Vector2(222, 34)
	panel.size = Vector2(408, 320)
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	panel.add_child(box)

	# Nombre.
	var name_row := HBoxContainer.new()
	name_row.add_child(_caption("Nombre"))
	_name_edit = LineEdit.new()
	_name_edit.text = "Último Rey"
	_name_edit.max_length = 18
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_row.add_child(_name_edit)
	box.add_child(name_row)

	# Estilo.
	var style_row := HBoxContainer.new()
	style_row.add_child(_caption("Estilo"))
	for id in Roster.STYLES:
		var b := UITheme.button(Roster.STYLES[id]["label"], _select_style.bind(id))
		b.toggle_mode = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_buttons[id] = b
		style_row.add_child(b)
	box.add_child(style_row)
	_style_description = UITheme.label("", UITheme.FONT_SMALL, UITheme.MUTED)
	_style_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_style_description.custom_minimum_size = Vector2(390, 0)
	box.add_child(_style_description)

	# Bando.
	var alignment_row := HBoxContainer.new()
	alignment_row.add_child(_caption("Bando"))
	for id in Roster.ALIGNMENTS:
		var b := UITheme.button(Roster.ALIGNMENTS[id]["label"], _select_alignment.bind(id))
		b.toggle_mode = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_alignment_buttons[id] = b
		alignment_row.add_child(b)
	box.add_child(alignment_row)
	_alignment_description = UITheme.label("", UITheme.FONT_SMALL, UITheme.MUTED)
	_alignment_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_alignment_description.custom_minimum_size = Vector2(390, 0)
	box.add_child(_alignment_description)

	# Colores.
	for slot in COLOR_SLOTS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 3)
		row.add_child(_caption(COLOR_SLOTS[slot]))
		_swatches[slot] = []
		for hex in Roster.PALETTE:
			var sw := Button.new()
			sw.custom_minimum_size = Vector2(26, 16)
			sw.focus_mode = Control.FOCUS_NONE
			sw.pressed.connect(_select_color.bind(slot, hex))
			sw.set_meta("hex", hex)
			row.add_child(sw)
			_swatches[slot].append(sw)
		box.add_child(row)

	# Atributos.
	var stats_title := HBoxContainer.new()
	stats_title.add_child(UITheme.label("Atributos", UITheme.FONT_NORMAL, UITheme.GOLD))
	_points_label = UITheme.label("", UITheme.FONT_NORMAL, UITheme.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	_points_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_title.add_child(_points_label)
	box.add_child(stats_title)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 2)
	for key in Roster.ATTRIBUTE_NAMES:
		grid.add_child(_attribute_row(key))
	box.add_child(grid)

	var start := UITheme.button("¡Subir al ring!", _on_start_pressed)
	start.custom_minimum_size = Vector2(0, 26)
	start.add_theme_color_override("font_color", UITheme.GOLD_LIGHT)
	box.add_child(start)

	var back := UITheme.button("Volver", GameState.go_to.bind(GameState.TITLE_SCENE))
	back.position = Vector2(12, 328)
	back.size = Vector2(70, 22)
	add_child(back)

	_select_style("aereo")
	_select_alignment("tecnico")
	_refresh_swatches()
	_name_edit.grab_focus()


func _caption(text: String) -> Label:
	var l := UITheme.label(text, UITheme.FONT_SMALL, UITheme.GOLD)
	l.custom_minimum_size = Vector2(56, 0)
	return l


func _attribute_row(key: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	var name_label := UITheme.label(Roster.ATTRIBUTE_NAMES[key], UITheme.FONT_SMALL)
	name_label.custom_minimum_size = Vector2(78, 0)
	row.add_child(name_label)
	var minus := UITheme.button("-", _change_attribute.bind(key, -1))
	minus.custom_minimum_size = Vector2(22, 18)
	minus.focus_mode = Control.FOCUS_NONE
	row.add_child(minus)
	var value := UITheme.label("0", UITheme.FONT_NORMAL, UITheme.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	value.custom_minimum_size = Vector2(28, 0)
	row.add_child(value)
	_value_labels[key] = value
	var plus := UITheme.button("+", _change_attribute.bind(key, 1))
	plus.custom_minimum_size = Vector2(22, 18)
	plus.focus_mode = Control.FOCUS_NONE
	row.add_child(plus)
	return row


func _select_style(id: String) -> void:
	_style = id
	_attributes = Roster.STYLES[id]["attributes"].duplicate()
	_points = Roster.STARTING_POINTS
	for key in _style_buttons:
		_style_buttons[key].button_pressed = key == id
	_style_description.text = Roster.STYLES[id]["description"]
	_refresh()


func _select_alignment(id: String) -> void:
	_alignment = id
	for key in _alignment_buttons:
		_alignment_buttons[key].button_pressed = key == id
	_alignment_description.text = Roster.ALIGNMENTS[id]["description"]


func _select_color(slot: String, hex: String) -> void:
	_colors[slot] = hex
	_refresh_swatches()
	_refresh()


func _change_attribute(key: String, delta: int) -> void:
	var base: int = Roster.STYLES[_style]["attributes"][key]
	var next: int = _attributes[key] + delta
	if delta > 0 and _points <= 0:
		return
	if next < base:
		return
	_attributes[key] = next
	_points -= delta
	_refresh()


func _refresh() -> void:
	_preview.look = Roster.player_look(_colors, _style)
	for key in _value_labels:
		_value_labels[key].text = str(_attributes[key])
	_points_label.text = "Puntos libres: %d" % _points


func _refresh_swatches() -> void:
	for slot in _swatches:
		for sw in _swatches[slot]:
			var hex: String = sw.get_meta("hex")
			var selected: bool = _colors[slot] == hex
			var box := StyleBoxFlat.new()
			box.bg_color = Color(hex)
			box.border_color = UITheme.GOLD_LIGHT if selected else Color("#2c2c34")
			box.set_border_width_all(2 if selected else 1)
			for state in ["normal", "hover", "pressed"]:
				sw.add_theme_stylebox_override(state, box)


func _on_start_pressed() -> void:
	GameState.new_game(_name_edit.text, _style, _colors, _attributes, _alignment)
	GameState.go_to(GameState.HUB_SCENE)
