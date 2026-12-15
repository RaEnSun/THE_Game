extends Area2D
# Дверь: невидимая зона. Герой вошёл — переходим в другую локацию.
# target_location — id из SceneManager.LOCATIONS, target_spawn — имя Marker2D в папке Spawns той локации.

@export var target_location: String = "square"
@export var target_spawn: String = "default"

var _active: bool = false   # защита: не срабатывать в первые доли секунды после загрузки (герой может появиться рядом с дверью)

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	$Label.text = SceneManager.location_name(target_location)
	# Временный вид двери: тёмный проём с рамкой вместо жёлтого квадрата.
	$Visual.color = Color(0.12, 0.08, 0.06, 0.85)
	var frame: ReferenceRect = ReferenceRect.new()
	frame.editor_only = false
	frame.border_color = Color(0.95, 0.75, 0.4, 0.9)
	frame.border_width = 2.0
	frame.position = $Visual.position
	frame.size = $Visual.size
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	$Label.add_theme_color_override("font_outline_color", Color.BLACK)
	$Label.add_theme_constant_override("outline_size", 3)
	await get_tree().create_timer(0.4).timeout
	_active = true

func _on_body_entered(body: Node2D) -> void:
	if _active and body.is_in_group("player"):
		_active = false
		SceneManager.go_to(target_location, target_spawn)
