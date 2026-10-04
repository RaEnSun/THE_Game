extends Area2D
# Дверь: невидимая зона. Герой вошёл — переходим в другую локацию.
# target_location — id из SceneManager.LOCATIONS, target_spawn — имя Marker2D в папке Spawns той локации.

@export var target_location: String = "square"
@export var target_spawn: String = "default"

var _active: bool = false   # защита: не срабатывать в первые доли секунды после загрузки (герой может появиться рядом с дверью)

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	$Label.text = target_location
	await get_tree().create_timer(0.4).timeout
	_active = true

func _on_body_entered(body: Node2D) -> void:
	if _active and body.is_in_group("player"):
		_active = false
		SceneManager.go_to(target_location, target_spawn)
