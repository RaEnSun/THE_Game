extends Node2D
# Временный «пол» для локаций, пока нет настоящих фонов от Жени.
# Рисует плитку 16×16 в цвет фона локации, тёмную стену сверху и рамку по краям.
# Когда на локации появится настоящий фон (Sprite2D), этот узел можно просто удалить.

const TILE: int = 16
const WALL_HEIGHT: int = 48

var area_size: Vector2 = Vector2(640, 360)
var base_color: Color = Color(0.4, 0.3, 0.2)
var indoor: bool = true

func _draw() -> void:
	var w: int = int(area_size.x)
	var h: int = int(area_size.y)
	# Плитка: шахматка из двух близких оттенков + лёгкие «шумные» пятна.
	var a: Color = base_color
	var b: Color = base_color.darkened(0.07)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	for y in range(0, h, TILE):
		for x in range(0, w, TILE):
			var c: Color = a if ((x / TILE + y / TILE) % 2 == 0) else b
			draw_rect(Rect2(x, y, TILE, TILE), c)
			if rng.randf() < 0.08:
				draw_rect(Rect2(x + rng.randi_range(2, 10), y + rng.randi_range(2, 10), 3, 2), base_color.lightened(0.12))
	if indoor:
		# Стена сверху с плинтусом.
		draw_rect(Rect2(0, 0, w, WALL_HEIGHT), base_color.darkened(0.45))
		for x in range(0, w, 32):
			draw_rect(Rect2(x, 0, 1, WALL_HEIGHT), base_color.darkened(0.55))
		draw_rect(Rect2(0, WALL_HEIGHT - 4, w, 4), base_color.darkened(0.6))
	# Рамка по краям.
	var edge: Color = base_color.darkened(0.6)
	draw_rect(Rect2(0, 0, w, 8), edge)
	draw_rect(Rect2(0, h - 8, w, 8), edge)
	draw_rect(Rect2(0, 0, 8, h), edge)
	draw_rect(Rect2(w - 8, 0, 8, h), edge)
