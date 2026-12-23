@tool
class_name ArenaView
extends Node2D
## Dibuja la arena completa (fondo, público y ring) solo con código.
## Cada arena de la carrera tiene su propio ambiente.

const REDRAW_FPS := 8.0
const FONT_SIZE := 14

@export_enum("gym", "plaza", "puerto", "coliseo", "metropoli") var arena_id: String = "gym":
	set(value):
		arena_id = value
		queue_redraw()

## Oscurece el fondo (útil detrás de menús).
@export_range(0.0, 1.0) var dim: float = 0.0:
	set(value):
		dim = value
		queue_redraw()

@export var show_ring: bool = true

var _time: float = 0.0
var _accum: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	_accum += delta
	if _accum >= 1.0 / REDRAW_FPS:
		_accum = 0.0
		queue_redraw()


func _draw() -> void:
	match arena_id:
		"plaza":
			_draw_plaza()
		"puerto":
			_draw_puerto()
		"coliseo":
			_draw_coliseo()
		"metropoli":
			_draw_metropoli()
		_:
			_draw_gym()
	if show_ring:
		_draw_ring()
	if dim > 0.0:
		draw_rect(Rect2(0, 0, 640, 360), Color(0, 0, 0, dim))


# --- Fondos -----------------------------------------------------------------

func _draw_gym() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color("#5a2f22"))
	var mortar := Color("#3e1f16")
	for row in range(0, 240, 8):
		draw_rect(Rect2(0, row, 640, 1), mortar)
		var offset := 0 if (row / 8) % 2 == 0 else 8
		for x in range(offset, 640, 16):
			draw_rect(Rect2(x, row, 1, 8), mortar)
	# Lámpara.
	draw_rect(Rect2(250, 8, 140, 4), Color("#e8f4ff"))
	draw_colored_polygon(PackedVector2Array([Vector2(250, 12), Vector2(390, 12), Vector2(460, 170), Vector2(180, 170)]), Color(1, 1, 0.9, 0.06))
	# Ventana.
	draw_rect(Rect2(470, 34, 92, 62), Color("#2a2a2a"))
	draw_rect(Rect2(474, 38, 84, 54), Color("#7fb3d5"))
	draw_rect(Rect2(515, 38, 2, 54), Color("#2a2a2a"))
	draw_rect(Rect2(474, 64, 84, 2), Color("#2a2a2a"))
	# Póster de lucha.
	draw_rect(Rect2(84, 30, 64, 88), Color("#f2e6c8"))
	draw_rect(Rect2(88, 34, 56, 18), Color("#b3121b"))
	_text("LUCHA", Vector2(88, 47), 56, 11, Color("#f2f2f2"))
	_text("LIBRE", Vector2(88, 108), 56, 11, Color("#111111"))
	draw_rect(Rect2(104, 58, 24, 30), Color("#111111"))
	draw_rect(Rect2(110, 64, 12, 6), Color("#d4a017"))
	# Costal.
	draw_rect(Rect2(205, 0, 2, 52), Color("#888888"))
	var swing := sin(_time * 1.5) * 2.0
	draw_rect(Rect2(194 + swing, 52, 24, 64), Color("#8a1c1c"))
	draw_rect(Rect2(194 + swing, 62, 24, 3), Color("#5a0f0f"))
	draw_rect(Rect2(194 + swing, 100, 24, 3), Color("#5a0f0f"))
	# Piso.
	draw_rect(Rect2(0, 236, 640, 124), Color("#2b2520"))
	_crowd(196, 1, 8, ["#2e86de", "#b3121b", "#f2f2f2", "#1e8a3a", "#555555"], 7, 0.35)


func _draw_plaza() -> void:
	_gradient(0, 160, Color("#0b0f2a"), Color("#3a1d5c"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in 40:
		var twinkle := 0.5 + 0.5 * sin(_time * 2.0 + i)
		draw_rect(Rect2(rng.randi_range(0, 640), rng.randi_range(0, 60), 1, 1), Color(1, 1, 1, twinkle))
	# Plaza comercial.
	draw_rect(Rect2(70, 58, 500, 110), Color("#2a2a36"))
	draw_rect(Rect2(70, 58, 500, 6), Color("#3c3c4a"))
	for x in range(90, 560, 60):
		draw_rect(Rect2(x, 96, 40, 50), Color("#f5d76e", 0.75))
		draw_rect(Rect2(x, 96, 40, 4), Color("#b3121b"))
	var neon := Color("#ff4fa3") if fmod(_time, 2.0) < 1.8 else Color("#7a2550")
	draw_rect(Rect2(220, 68, 200, 20), Color("#15151d"))
	_text("PLAZA LAS PALMAS", Vector2(220, 83), 200, 13, neon)
	# Postes de luz.
	for x in [24, 610]:
		draw_rect(Rect2(x, 40, 4, 200), Color("#555555"))
		draw_rect(Rect2(x - 8, 36, 20, 6), Color("#777777"))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 6, 42), Vector2(x + 10, 42), Vector2(x + 60, 236), Vector2(x - 56, 236)]), Color(1, 0.95, 0.6, 0.08))
	# Coches.
	for car in [[96, "#b3121b"], [430, "#1f4fbf"], [520, "#dddddd"]]:
		draw_rect(Rect2(car[0], 160, 60, 16), Color(car[1]).darkened(0.4))
		draw_rect(Rect2(car[0] + 12, 150, 34, 12), Color(car[1]).darkened(0.5))
		draw_rect(Rect2(car[0] + 6, 174, 10, 6), Color("#111111"))
		draw_rect(Rect2(car[0] + 44, 174, 10, 6), Color("#111111"))
	draw_rect(Rect2(0, 176, 640, 184), Color("#2c2c30"))
	for x in range(0, 640, 40):
		draw_rect(Rect2(x, 180, 20, 2), Color("#d4c24a", 0.5))
	_crowd(196, 2, 9, ["#f2f2f2", "#b3121b", "#1f4fbf", "#e8a33d", "#333333", "#1e8a3a"], 11, 0.0)


func _draw_puerto() -> void:
	_gradient(0, 130, Color("#ff9a3c"), Color("#7a2f6b"))
	draw_circle(Vector2(320, 128), 34, Color("#ffd27a"))
	draw_rect(Rect2(0, 126, 640, 30), Color("#1d4e89"))
	for i in 12:
		var wave_x := fmod(i * 61.0 + _time * 12.0, 660.0) - 20.0
		draw_rect(Rect2(wave_x, 132 + (i % 3) * 7, 14, 1), Color("#8fc1e3"))
	# Grúas del puerto.
	for x in [60, 540]:
		draw_rect(Rect2(x, 40, 6, 100), Color("#3a1d2c"))
		draw_rect(Rect2(x - 30, 40, 80, 5), Color("#3a1d2c"))
		draw_rect(Rect2(x + 40, 45, 1, 30), Color("#3a1d2c"))
	_papel_picado(14, ["#ff4fa3", "#ffd23f", "#1aa6a6", "#ff7a1a", "#6a1b9a"])
	# Gradas de madera.
	for row in 5:
		draw_rect(Rect2(0, 152 + row * 16, 640, 4), Color("#6b4a2b"))
	draw_rect(Rect2(0, 232, 640, 128), Color("#3b2a1c"))
	_crowd(150, 4, 9, ["#f2f2f2", "#ffd23f", "#1aa6a6", "#b3121b", "#333333", "#ff7a1a"], 19, 0.0)


func _draw_coliseo() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color("#120d18"))
	# Reflectores.
	for i in 3:
		var sway := sin(_time * 0.7 + i * 2.0) * 60.0
		var x := 160.0 + i * 160.0
		draw_colored_polygon(PackedVector2Array([Vector2(x - 6, 0), Vector2(x + 6, 0), Vector2(x + 70 + sway, 240), Vector2(x - 70 + sway, 240)]), Color(0.8, 0.6, 1.0, 0.07))
	draw_rect(Rect2(200, 58, 240, 22), Color("#2a0a3a"))
	draw_rect(Rect2(200, 58, 240, 2), Color("#d4a017"))
	draw_rect(Rect2(200, 78, 240, 2), Color("#d4a017"))
	_text("COLISEO DE LA CIUDAD", Vector2(200, 74), 240, 13, Color("#d4a017"))
	_crowd(86, 7, 8, ["#f2f2f2", "#6a1b9a", "#d4a017", "#b3121b", "#2a2a2a", "#1f4fbf"], 23, 0.25)
	draw_rect(Rect2(0, 236, 640, 124), Color("#0c0910"))


func _draw_metropoli() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color("#07070b"))
	# Estructura de luces.
	draw_rect(Rect2(0, 16, 640, 4), Color("#2a2a2a"))
	for x in range(20, 640, 40):
		var on := 0.6 + 0.4 * sin(_time * 3.0 + x)
		draw_rect(Rect2(x, 20, 8, 6), Color(1, 0.95, 0.8, on))
		draw_colored_polygon(PackedVector2Array([Vector2(x, 26), Vector2(x + 8, 26), Vector2(x + 30, 120), Vector2(x - 22, 120)]), Color(1, 0.95, 0.8, 0.025))
	# Pantalla gigante.
	draw_rect(Rect2(232, 56, 176, 46), Color("#1a1a1a"))
	draw_rect(Rect2(236, 60, 168, 38), Color("#0b0b0f"))
	_text("ARENA METRÓPOLI", Vector2(236, 76), 168, 14, Color("#d4a017"))
	_text("LA CATEDRAL DE LA LUCHA", Vector2(236, 92), 168, 8, Color("#f2f2f2"))
	_papel_picado(106, ["#1e8a3a", "#f2f2f2", "#b3121b"])
	_crowd(120, 12, 8, ["#f2f2f2", "#1e8a3a", "#b3121b", "#d4a017", "#1f4fbf", "#2a2a2a", "#e85d9e"], 31, 0.15)
	# Flashes de cámaras.
	var rng := RandomNumberGenerator.new()
	rng.seed = int(_time * REDRAW_FPS)
	for i in 6:
		var p := Vector2(rng.randi_range(0, 640), rng.randi_range(120, 220))
		draw_rect(Rect2(p, Vector2(2, 2)), Color(1, 1, 1, 0.9))
	draw_rect(Rect2(0, 236, 640, 124), Color("#050507"))


# --- Ring ---------------------------------------------------------------------

func _draw_ring() -> void:
	var arena := Career.get_arena(arena_id)
	var ropes: Array = arena["ropes"]
	var apron := Color(str(arena["apron"]))
	# Lona.
	draw_colored_polygon(PackedVector2Array([Vector2(64, 230), Vector2(576, 230), Vector2(596, 252), Vector2(44, 252)]), Color("#dcdcd2"))
	draw_rect(Rect2(64, 230, 512, 2), Color("#bdbdb2"))
	# Faldón con el nombre de la arena.
	draw_rect(Rect2(44, 252, 552, 40), apron)
	draw_rect(Rect2(44, 252, 552, 2), apron.lightened(0.3))
	_text(str(arena["name"]).to_upper(), Vector2(44, 278), 552, FONT_SIZE, Color("#f2f2f2"))
	# Postes y cuerdas.
	for x in [56, 580]:
		draw_rect(Rect2(x - 1, 160, 6, 94), Color("#1a1a1a"))
		draw_rect(Rect2(x, 160, 4, 94), Color("#8a8f98"))
	for i in ropes.size():
		var y := 178 + i * 20
		var color := Color(str(ropes[i]))
		draw_rect(Rect2(58, y, 524, 3), color.darkened(0.3))
		draw_rect(Rect2(58, y, 524, 2), color)
		for x in [55, 579]:
			draw_rect(Rect2(x, y - 3, 6, 8), color.darkened(0.15))


# --- Ayudantes ------------------------------------------------------------------

func _gradient(from_y: int, to_y: int, top: Color, bottom: Color) -> void:
	var steps := 16
	var h := float(to_y - from_y) / steps
	for i in steps:
		draw_rect(Rect2(0, from_y + i * h, 640, h + 1), top.lerp(bottom, float(i) / steps))


func _crowd(top: int, rows: int, spacing: int, palette: Array, seed_value: int, hype: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var excitement := 1.0 + hype
	for row in rows:
		var y := top + row * 11
		var x := float(rng.randi_range(-4, 4))
		while x < 640:
			var skin := Color(["#c68a5a", "#9a6440", "#e0b48c", "#7a4a2c"][rng.randi_range(0, 3)])
			var shirt := Color(str(palette[rng.randi_range(0, palette.size() - 1)]))
			var phase := rng.randf() * TAU
			var bob := roundf(maxf(0.0, sin(_time * 6.0 * excitement + phase)) * 2.0)
			var depth := 0.55 + 0.45 * float(row) / maxf(1.0, rows - 1)
			draw_rect(Rect2(x - 3, y + 5 - bob, 8, 7), shirt.darkened(1.0 - depth))
			draw_rect(Rect2(x - 1, y - bob, 4, 5), skin.darkened(1.0 - depth))
			if rng.randf() < 0.12:
				draw_rect(Rect2(x + 4, y - 4 - bob * 2, 2, 6), skin.darkened(1.0 - depth))
			x += spacing + rng.randi_range(0, 4)


func _papel_picado(y: int, colors: Array) -> void:
	draw_line(Vector2(0, y), Vector2(640, y), Color("#222222"), 1.0)
	var i := 0
	for x in range(4, 640, 18):
		var color := Color(str(colors[i % colors.size()]))
		var flutter := sin(_time * 4.0 + x) * 1.0
		draw_rect(Rect2(x, y + 1, 14, 10 + flutter), color)
		draw_rect(Rect2(x + 4, y + 4, 2, 2), Color(0, 0, 0, 0.25))
		draw_rect(Rect2(x + 8, y + 6, 2, 2), Color(0, 0, 0, 0.25))
		i += 1


func _text(text: String, pos: Vector2, width: float, size: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, pos, text, HORIZONTAL_ALIGNMENT_CENTER, width, size, color)
