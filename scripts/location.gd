extends Node2D
# Общий скрипт всех локаций. Ставит героя на нужную точку появления и ограничивает камеру размером фона.
# Структура сцены: Background (ColorRect или Sprite2D), Walls (StaticBody2D), Doors, Spawns (Marker2D), Player.

@export var location_id: String = ""
@export var display_name: String = ""
@export var indoor: bool = false   # для временного пола: рисовать стену сверху (комнаты, таверна)

@onready var player: CharacterBody2D = $Player

const INDOOR_IDS: Array = ["room", "tavern_hall"]

func _ready() -> void:
	SceneManager.current_location = location_id
	# Точка появления: та, что просила дверь, иначе default.
	var spawn: Node2D = get_node_or_null("Spawns/" + SceneManager.pending_spawn)
	if spawn == null:
		spawn = get_node_or_null("Spawns/default")
	if spawn != null:
		player.global_position = spawn.global_position
	# Камера не выезжает за край локации.
	var bg: Control = $Background
	var cam: Camera2D = player.get_node("Camera2D")
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = int(bg.size.x)
	cam.limit_bottom = int(bg.size.y)
	cam.reset_smoothing()
	_add_placeholder_floor(bg)
	# Большая подпись с названием посередине локации — больше не нужна, название показывает HUD.
	var old_label: Node = get_node_or_null("NameLabel")
	if old_label != null:
		old_label.hide()
	Hud.show_location(SceneManager.location_name(location_id))

# Пока нет настоящих фонов: рисуем плитку поверх цветного прямоугольника Background.
func _add_placeholder_floor(bg: Control) -> void:
	if not (bg is ColorRect):
		return   # настоящий фон — ничего не рисуем
	var floor_node: Node2D = preload("res://scripts/placeholder_floor.gd").new()
	floor_node.area_size = bg.size
	floor_node.base_color = (bg as ColorRect).color
	floor_node.indoor = indoor or location_id in INDOOR_IDS
	add_child(floor_node)
	move_child(floor_node, bg.get_index() + 1)
