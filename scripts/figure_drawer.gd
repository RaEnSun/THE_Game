extends Node2D
# Временная фигурка персонажа (пока нет спрайтов): тень, тело, голова.
# Используют герой и NPC. Размер примерно 16×24, как будет у настоящего спрайта.

var body_color: Color = Color(0.8, 0.8, 0.8)
var skin_color: Color = Color(0.96, 0.82, 0.68)
var hair_color: Color = Color(0.3, 0.2, 0.15)
var outline: Color = Color(0.1, 0.07, 0.06)

func _draw() -> void:
	# Тень
	draw_set_transform(Vector2(0, 11), 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 8.0, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Тело
	draw_rect(Rect2(-7, -3, 14, 14), outline)
	draw_rect(Rect2(-6, -2, 12, 12), body_color)
	draw_rect(Rect2(-6, 6, 12, 4), body_color.darkened(0.2))
	# Голова
	draw_circle(Vector2(0, -7), 6.5, outline)
	draw_circle(Vector2(0, -7), 5.5, skin_color)
	# Волосы / шлем
	draw_rect(Rect2(-5.5, -12.5, 11, 4), hair_color)
	# Глаза
	draw_rect(Rect2(-3, -7, 1.5, 2), outline)
	draw_rect(Rect2(1.5, -7, 1.5, 2), outline)
