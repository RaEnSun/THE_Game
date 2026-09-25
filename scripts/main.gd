extends Node2D

# @onready — взять узел, когда сцена готова. $ — короткая запись «найти узел по пути».
@onready var debug_label: Label = $CanvasLayer/DebugLabel

func _ready() -> void:
 update_debug()
 # Подписываемся на сигналы: любое изменение → перерисовать текст.
 GameState.gold_changed.connect(func(_v): update_debug())
 GameState.energy_changed.connect(func(_v): update_debug())
 GameState.day_changed.connect(func(_v): update_debug())
 GameState.affinity_changed.connect(func(_id, _v): update_debug())

func update_debug() -> void:
 debug_label.text = "Day %d  %02d:00\nGold: %d\nEnergy: %d\nchar_1: %d" % [
  GameState.day, GameState.hour, GameState.gold, GameState.energy,
  GameState.affinity["char_1"]
 ]

# Временные клавиши для теста. Удалим, когда появится настоящий геймплей.
func _unhandled_input(event: InputEvent) -> void:
 if event is InputEventKey and event.pressed and not event.echo:
  match event.keycode:
   KEY_G: GameState.add_gold(5)
   KEY_E: GameState.spend_energy(10)
   KEY_S: GameState.sleep()
   KEY_A: GameState.change_affinity("char_1", 3)
   KEY_X: GameState.change_affinity("nobody", 3)  # проверка ошибки
