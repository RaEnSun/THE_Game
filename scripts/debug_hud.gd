extends CanvasLayer
# Отладочная панель (autoload DebugHud). Живёт поверх всех локаций. Удалим, когда появится настоящий HUD.

@onready var label: Label = $Label

func _ready() -> void:
	update_debug()
	GameState.gold_changed.connect(func(_v): update_debug())
	GameState.energy_changed.connect(func(_v): update_debug())
	GameState.day_changed.connect(func(_v): update_debug())
	GameState.affinity_changed.connect(func(_id, _v): update_debug())
	GameState.time_changed.connect(func(_d, _h): update_debug())
	GameState.day_ended.connect(_on_day_ended)
	get_tree().node_added.connect(func(_n): update_debug())   # обновить название локации после перехода

func update_debug() -> void:
	if label == null:
		return
	var wd: String = "weekend" if GameState.is_weekend() else "workday"
	var work: String = "  [W: work]" if GameState.can_work() else ""
	label.text = "%s\nDay %d/%d (%s)  %02d:00 %s%s\nGold: %d\nEnergy: %d\nchar_1: %d" % [
		SceneManager.current_location,
		GameState.day, GameState.DAYS_TOTAL, wd, GameState.hour, GameState.time_of_day(), work,
		GameState.gold, GameState.energy, GameState.affinity["char_1"]
	]

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_G: GameState.add_gold(5)
			KEY_E: GameState.spend_energy(10)
			KEY_S: GameState.sleep()
			KEY_A: GameState.change_affinity("char_1", 3)
			KEY_T: GameState.advance_time(1)
			KEY_W:
				if not GameState.work_shift():
					print("Сейчас работать нельзя.")

func _on_day_ended() -> void:
	print("Полночь. Герой засыпает.")
	GameState.sleep()
	SceneManager.go_to("room", "default")   # просыпаемся в комнате
