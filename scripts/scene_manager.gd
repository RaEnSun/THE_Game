extends Node
# Менеджер локаций (autoload SceneManager).
# Единственный способ перейти между локациями: SceneManager.go_to("square", "from_tavern").

# id локации -> файл сцены. Новую локацию добавляем сюда и в папку scenes/locations.
const LOCATIONS: Dictionary = {
	"room": "res://scenes/locations/room.tscn",
	"tavern_hall": "res://scenes/locations/tavern_hall.tscn",
	"square": "res://scenes/locations/square.tscn",
	"market": "res://scenes/locations/market.tscn",
	"corridor": "res://scenes/locations/corridor.tscn",
	"suburb": "res://scenes/locations/suburb.tscn",
	"forest": "res://scenes/locations/forest.tscn",
	"cave_road": "res://scenes/locations/cave_road.tscn",
}

# Красивые названия для подписей на дверях и баннера при входе.
const LOCATION_NAMES: Dictionary = {
	"room": "Your Room",
	"tavern_hall": "The Hearth",
	"square": "Town Square",
	"market": "Market",
	"corridor": "Road",
	"suburb": "Outskirts",
	"forest": "Forest",
	"cave_road": "Road to the Cave",
}

const FADE_SECONDS: float = 0.18

var current_location: String = ""   # где мы сейчас (заполняет сама локация при загрузке)
var pending_spawn: String = "default"   # у какой точки появиться в следующей локации

var is_changing: bool = false   # идёт затемнение / смена сцены — новые переходы игнорируем

var _queued: String = ""        # переход, который попросили во время смены (например, сон) — выполним следом
var _fade_layer: CanvasLayer
var _fade: ColorRect

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 90
	add_child(_fade_layer)
	_fade = ColorRect.new()
	_fade.color = Color(0.05, 0.03, 0.03, 0.0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_layer.add_child(_fade)

func location_name(location_id: String) -> String:
	return LOCATION_NAMES.get(location_id, location_id)

func go_to(location_id: String, spawn: String = "default") -> void:
	if not LOCATIONS.has(location_id):
		push_error("Нет локации с id: " + location_id)
		return
	pending_spawn = spawn
	_change_scene(LOCATIONS[location_id])

# Сменить сцену с коротким затемнением. Для титульного экрана тоже.
func change_scene(path: String) -> void:
	_change_scene(path)

func _change_scene(path: String) -> void:
	if is_changing:
		_queued = path
		return
	is_changing = true
	var t: Tween = create_tween()
	t.tween_property(_fade, "color:a", 1.0, FADE_SECONDS)
	await t.finished
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	is_changing = false
	if _queued != "":
		var next: String = _queued
		_queued = ""
		_change_scene(next)
		return
	var t2: Tween = create_tween()
	t2.tween_property(_fade, "color:a", 0.0, FADE_SECONDS)
