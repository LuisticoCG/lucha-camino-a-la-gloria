class_name UITheme
extends RefCounted
## Tema visual del juego: negro, dorado y blanco, como la máscara del Último Rey.

const GOLD := Color("#d4a017")
const GOLD_LIGHT := Color("#ffd75e")
const INK := Color("#0b0b0f")
const PANEL := Color("#16161d")
const WHITE := Color("#f2f2f2")
const RED := Color("#b3121b")
const GREEN := Color("#1e8a3a")
const MUTED := Color("#8a8f98")

const FONT_SMALL := 10
const FONT_NORMAL := 12
const FONT_BIG := 20
const FONT_HUGE := 34


static func build() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = FONT_NORMAL

	theme.set_stylebox("normal", "Button", _box(PANEL, GOLD.darkened(0.35), 1))
	theme.set_stylebox("hover", "Button", _box(PANEL.lightened(0.08), GOLD, 1))
	theme.set_stylebox("pressed", "Button", _box(GOLD.darkened(0.3), GOLD_LIGHT, 1))
	theme.set_stylebox("focus", "Button", _box(Color(0, 0, 0, 0), GOLD_LIGHT, 1))
	theme.set_stylebox("disabled", "Button", _box(Color("#101014"), Color("#2c2c34"), 1))
	theme.set_color("font_color", "Button", WHITE)
	theme.set_color("font_hover_color", "Button", GOLD_LIGHT)
	theme.set_color("font_pressed_color", "Button", WHITE)
	theme.set_color("font_focus_color", "Button", GOLD_LIGHT)
	theme.set_color("font_disabled_color", "Button", Color("#4a4a55"))
	theme.set_font_size("font_size", "Button", FONT_NORMAL)

	theme.set_stylebox("panel", "PanelContainer", _box(Color(INK, 0.88), GOLD.darkened(0.2), 1, 6))
	theme.set_stylebox("panel", "Panel", _box(Color(INK, 0.88), GOLD.darkened(0.2), 1, 6))

	theme.set_stylebox("normal", "LineEdit", _box(Color("#101014"), GOLD.darkened(0.2), 1))
	theme.set_stylebox("focus", "LineEdit", _box(Color("#101014"), GOLD_LIGHT, 1))
	theme.set_color("font_color", "LineEdit", WHITE)
	theme.set_color("caret_color", "LineEdit", GOLD_LIGHT)

	theme.set_color("font_color", "Label", WHITE)
	theme.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.8))
	theme.set_constant("shadow_offset_x", "Label", 1)
	theme.set_constant("shadow_offset_y", "Label", 1)

	theme.set_color("default_color", "RichTextLabel", WHITE)
	theme.set_font_size("normal_font_size", "RichTextLabel", FONT_NORMAL)

	theme.set_stylebox("background", "ProgressBar", _box(Color("#101014"), Color("#000000"), 1, 0, 0))
	theme.set_stylebox("fill", "ProgressBar", _box(WHITE, Color(0, 0, 0, 0), 0, 0, 0))

	theme.set_stylebox("panel", "TooltipPanel", _box(INK, GOLD, 1))
	theme.set_color("font_color", "TooltipLabel", WHITE)
	theme.set_font_size("font_size", "TooltipLabel", FONT_SMALL)
	return theme


static func _box(bg: Color, border: Color, border_width: int, padding: int = 4, radius: int = 2) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = border
	box.set_border_width_all(border_width)
	box.set_corner_radius_all(radius)
	box.content_margin_left = padding + 2
	box.content_margin_right = padding + 2
	box.content_margin_top = padding
	box.content_margin_bottom = padding
	return box


## Atajo para crear etiquetas con estilo.
static func label(text: String, size: int = FONT_NORMAL, color: Color = WHITE, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	return l


static func button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(action)
	return b


static func bar_color(bar: ProgressBar, color: Color) -> void:
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	bar.add_theme_stylebox_override("fill", fill)
