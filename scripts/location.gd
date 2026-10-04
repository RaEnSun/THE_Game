extends Node2D
# Общий скрипт всех локаций. Ставит героя на нужную точку появления и ограничивает камеру размером фона.
# Структура сцены: Background (ColorRect или Sprite2D), Walls (StaticBody2D), Doors, Spawns (Marker2D), Player.

@export var location_id: String = ""
@export var display_name: String = ""

@onready var player: CharacterBody2D = $Player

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
