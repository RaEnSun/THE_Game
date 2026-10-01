extends Node2D
 
@onready var debug_label: Label = $CanvasLayer/DebugLabel
 
func _ready() -> void:
	update_debug()
	GameState.gold_changed.connect(func(_v): update_debug())
	GameState.energy_changed.connect(func(_v): update_debug())
	GameState.day_changed.connect(func(_v): update_debug())
	GameState.affinity_changed.connect(func(_id, _v): update_debug())
	GameState.time_changed.connect(func(_d, _h): update_debug())
	GameState.day_ended.connect(_on_day_ended)
 
func update_debug() -> void:
	var wd: String = "weekend" if GameState.is_weekend() else "workday"
	var work: String = "  [W: work]" if GameState.can_work() else ""
	debug_label.text = "Day %d/%d (%s)  %02d:00 %s%s\nGold: %d\nEnergy: %d\nchar_1: %d" % [
		GameState.day, GameState.DAYS_TOTAL, wd, GameState.hour, GameState.time_of_day(), work,
		GameState.gold, GameState.energy, GameState.affinity["char_1"]
	]
 
# Временные клавиши для теста.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_G: GameState.add_gold(5)
			KEY_E: GameState.spend_energy(10)
			KEY_S: GameState.sleep()
			KEY_A: GameState.change_affinity("char_1", 3)
			KEY_X: GameState.change_affinity("nobody", 3)
			KEY_T: GameState.advance_time(1)
			KEY_W:
				if not GameState.work_shift():
					print("Сейчас работать нельзя.")
 
# Полночь: пока просто засыпаем.
func _on_day_ended() -> void:
	print("Полночь. Герой засыпает.")
	GameState.sleep()
 
