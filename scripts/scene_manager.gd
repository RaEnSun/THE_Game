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

var current_location: String = ""   # где мы сейчас (заполняет сама локация при загрузке)
var pending_spawn: String = "default"   # у какой точки появиться в следующей локации

func go_to(location_id: String, spawn: String = "default") -> void:
	if not LOCATIONS.has(location_id):
		push_error("Нет локации с id: " + location_id)
		return
	pending_spawn = spawn
	# Смена сцены из физического сигнала (дверь) должна быть отложенной, иначе Godot ругается.
	get_tree().call_deferred("change_scene_to_file", LOCATIONS[location_id])
