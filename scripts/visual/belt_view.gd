@tool
class_name BeltView
extends Node2D
## El cinturón de campeón, dibujado con código.


func _draw() -> void:
	var gold := Color("#d4a017")
	var light := Color("#ffd75e")
	var dark := Color("#7a5a0a")
	draw_rect(Rect2(-60, -6, 120, 12), Color("#111111"))
	draw_rect(Rect2(-60, -5, 120, 1), Color("#333333"))
	for x in [-50, -38, 30, 42]:
		draw_rect(Rect2(x, -5, 8, 10), gold)
		draw_rect(Rect2(x + 2, -3, 4, 6), dark)
	draw_colored_polygon(PackedVector2Array([Vector2(-26, -14), Vector2(26, -14), Vector2(22, 14), Vector2(-22, 14)]), gold)
	draw_colored_polygon(PackedVector2Array([Vector2(-22, -11), Vector2(22, -11), Vector2(19, 11), Vector2(-19, 11)]), dark)
	draw_circle(Vector2(0, 0), 9, light)
	draw_circle(Vector2(0, 0), 6, Color("#b3121b"))
	draw_rect(Rect2(-5, -20, 10, 6), gold)
	draw_rect(Rect2(-4, -24, 2, 4), light)
	draw_rect(Rect2(-1, -25, 2, 5), light)
	draw_rect(Rect2(2, -24, 2, 4), light)
