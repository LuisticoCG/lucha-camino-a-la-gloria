@tool
class_name WrestlerSprite
extends Node2D
## Dibuja a un luchador en pixel art usando solo código (sin imágenes).
## El origen (0, 0) está en los pies y el luchador mira a la derecha.
## Cambia "look" con un diccionario (ver Roster) para darle otra máscara o traje.

const OUTLINE := Color(0.04, 0.04, 0.05)

var look: Dictionary = {}:
	set(value):
		look = value
		queue_redraw()

## Pose actual: "idle", "attack", "victory" o "hurt".
var pose: String = "idle":
	set(value):
		pose = value
		queue_redraw()

var _parts: Array = []


func _c(key: String, fallback: String) -> Color:
	return Color(str(look.get(key, fallback)))


func _draw() -> void:
	_parts.clear()
	var build: String = look.get("build", "normal")
	var scale_by := {"slim": Vector2(0.92, 1.0), "big": Vector2(1.22, 1.08), "small": Vector2(0.86, 0.84)}
	var s: Vector2 = scale_by.get(build, Vector2.ONE)

	# Sombra en el piso.
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(s.x, 1.0))
	draw_rect(Rect2(-14, -2, 28, 4), Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO, 0.0, s)

	var skin := _c("skin", "#b07a4e")
	var skin_dark := skin.darkened(0.22)
	var tights := _c("tights", "#111111")
	var tights_accent := _c("tights_accent", "#d4a017")
	var boots := _c("boots", "#111111")
	var boot_lines := _c("boot_lines", str(look.get("tights_accent", "#d4a017")))
	var tape := _c("mask_lines", "#f2f2f2") if look.get("mask", false) else Color("#f2f2f2")
	var extra: String = look.get("extra", "none")

	if extra == "capa":
		_part(-15, -62, 9, 54, _c("cape", "#3a0a0e"))

	# Brazo de atrás.
	_part(-14, -60, 5, 17, skin_dark)
	_part(-14, -45, 5, 2, tape.darkened(0.2))
	_part(-14, -43, 5, 4, skin_dark)

	# Piernas y botas.
	_part(-8, -33, 7, 22, tights.darkened(0.25))
	_part(1, -33, 7, 22, tights)
	_part(6, -33, 2, 22, tights_accent)
	_part(-9, -12, 8, 12, boots.darkened(0.25))
	_part(0, -12, 9, 12, boots)
	_part(0, -12, 9, 2, boot_lines)
	_part(0, -6, 9, 1, boot_lines)

	# Torso.
	_part(-10, -60, 20, 23, skin)
	_part(-6, -52, 5, 1, skin_dark)
	_part(1, -52, 5, 1, skin_dark)
	_part(-1, -48, 2, 8, skin_dark)
	_part(-10, -38, 20, 6, tights)
	_part(-10, -38, 20, 2, tights_accent)

	# Cuello y cabeza.
	_part(-3, -64, 7, 5, skin_dark)
	var has_mask: bool = look.get("mask", false)
	var head_color := _c("mask_main", "#111111") if has_mask else skin
	if look.get("hair", "") == "long":
		_part(-9, -78, 5, 20, _c("hair_color", "#111111"))
	_part(-6, -78, 13, 15, head_color)

	# Brazo de enfrente según la pose.
	match pose:
		"attack":
			_part(8, -59, 16, 5, skin)
			_part(20, -59, 2, 5, tape)
			_part(22, -60, 5, 7, skin)
		"victory":
			_part(9, -82, 5, 22, skin)
			_part(9, -84, 5, 2, tape)
			_part(9, -88, 6, 5, skin)
		_:
			_part(9, -59, 5, 16, skin)
			_part(9, -44, 5, 2, tape)
			_part(9, -42, 6, 4, skin)

	# Primero todos los contornos y luego los rellenos: así se ve como pixel art.
	for p in _parts:
		var rect: Rect2 = p[0]
		draw_rect(rect.grow(1), OUTLINE)
	for p in _parts:
		draw_rect(p[0], p[1])

	_draw_face(has_mask, skin, skin_dark)
	_draw_extra(extra)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _part(x: float, y: float, w: float, h: float, color: Color) -> void:
	_parts.append([Rect2(x, y, w, h), color])


func _r(x: float, y: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)


func _draw_face(has_mask: bool, skin: Color, skin_dark: Color) -> void:
	var white := Color("#f2f2f2")
	var black := OUTLINE
	if not has_mask:
		var hair := _c("hair_color", "#111111")
		match look.get("hair", "none"):
			"slick", "long":
				_r(-6, -80, 13, 4, hair)
				_r(-7, -78, 3, 6, hair)
			"bandana":
				_r(-6, -80, 13, 5, hair)
				_r(-9, -77, 4, 3, hair)
				_r(-2, -79, 1, 1, white)
				_r(3, -79, 1, 1, white)
		if look.get("facepaint", false):
			_r(0, -73, 3, 3, black)
			_r(4, -73, 3, 3, black)
			_r(1, -70, 1, 4, black)
			_r(5, -70, 1, 4, black)
			_r(2, -67, 4, 1, Color("#7a0f16"))
		else:
			_r(1, -73, 2, 1, skin_dark.darkened(0.4))
			_r(5, -73, 2, 1, skin_dark.darkened(0.4))
			_r(1, -72, 1, 1, black)
			_r(5, -72, 1, 1, black)
			_r(3, -67, 3, 1, skin_dark.darkened(0.2))
		return

	var main := _c("mask_main", "#111111")
	var accent := _c("mask_accent", "#d4a017")
	var lines := _c("mask_lines", "#f2f2f2")
	var pattern: String = look.get("pattern", "plain")

	# Diseño de la máscara (frente y parte de arriba).
	match pattern:
		"corona":
			_r(0, -78, 1, 5, lines)
			_r(-5, -79, 11, 2, accent)
			_r(-5, -82, 2, 3, accent)
			_r(-1, -84, 3, 5, accent)
			_r(4, -82, 2, 3, accent)
			_r(0, -83, 1, 1, lines)
			_r(-6, -66, 13, 1, accent)
		"alas":
			_r(-6, -75, 6, 2, accent)
			_r(-6, -73, 5, 2, accent)
			_r(-6, -71, 3, 1, lines)
			_r(0, -78, 1, 4, lines)
		"calavera":
			_r(-3, -79, 3, 2, accent.lightened(0.2) if accent != OUTLINE else lines)
			_r(-2, -80, 1, 1, lines)
		"rayas":
			_r(-5, -78, 2, 5, accent)
			_r(-1, -78, 2, 5, accent)
			_r(3, -78, 2, 5, accent)
		"ondas":
			_r(-5, -77, 3, 1, lines)
			_r(-2, -78, 3, 1, lines)
			_r(1, -77, 3, 1, lines)
			_r(4, -78, 3, 1, lines)
			_r(-6, -65, 13, 2, accent)
		"jaguar":
			_r(-5, -80, 3, 2, main)
			_r(3, -80, 3, 2, main)
			for spot in [Vector2(-4, -77), Vector2(0, -78), Vector2(3, -76), Vector2(-5, -70), Vector2(-2, -66)]:
				_r(spot.x, spot.y, 2, 2, accent)
		"cruz":
			_r(0, -79, 2, 7, lines)
			_r(-2, -77, 6, 2, lines)
		"penacho":
			_r(-5, -86, 2, 8, accent)
			_r(-2, -89, 2, 11, lines)
			_r(1, -88, 2, 10, accent)
			_r(4, -85, 2, 7, lines)
			_r(-6, -79, 13, 2, Color("#d4a017"))
		"doctor":
			_r(-6, -76, 2, 9, accent)
			_r(-6, -76, 13, 1, accent)

	# Ojos y boca.
	if pattern == "calavera":
		_r(0, -74, 3, 3, black)
		_r(4, -74, 3, 3, black)
		_r(3, -70, 1, 2, black)
		_r(1, -67, 6, 2, white)
		for x in [2, 4, 6]:
			_r(x, -67, 1, 2, black)
		return

	var patch := accent if pattern != "doctor" else Color("#111111")
	_r(-1, -75, 9, 6, lines)
	_r(0, -74, 7, 4, patch)
	_r(1, -73, 2, 2, white)
	_r(4, -73, 2, 2, white)
	_r(2, -72, 1, 1, black)
	_r(5, -72, 1, 1, black)
	_r(2, -68, 5, 3, lines)
	_r(3, -67, 3, 1, skin_dark)


func _draw_extra(extra: String) -> void:
	match extra:
		"lentes":
			_r(0, -74, 8, 3, OUTLINE)
			_r(1, -73, 2, 1, Color("#4a6a8a"))
		"sombrero":
			_r(-9, -80, 19, 2, OUTLINE)
			_r(-5, -90, 11, 10, OUTLINE)
			_r(-5, -83, 11, 2, _c("mask_lines", "#6a1b9a"))
