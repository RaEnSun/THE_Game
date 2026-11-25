extends Node
# Конец дня (autoload DayCycle). Три способа закончить день, итог у всех один:
#   1) лечь в кровать (DayCycle.go_to_bed() — кровать в комнате, команда sleep в диалоге, клавиша S);
#   2) наступила полночь (GameState.day_ended);
#   3) энергия упала до 0 (GameState.exhausted).
# Итог: новый день → автосохранение → просыпаемся в комнате у кровати.

const WAKE_LOCATION: String = "room"
const WAKE_SPAWN: String = "bed"

var is_ending_day: bool = false   # пока true, другие переходы между локациями не выполняются

func _ready() -> void:
	GameState.day_ended.connect(func(): _end_day("midnight"))
	GameState.exhausted.connect(func(): _end_day("exhausted"))

func go_to_bed() -> void:
	_end_day("bed")

func _end_day(reason: String) -> void:
	if is_ending_day:
		return
	is_ending_day = true
	if DialogueBridge.is_active:
		await DialogueBridge.dialogue_finished   # сначала дать диалогу закончиться
	var why: String = ""
	match reason:
		"midnight": why = "It's midnight. You fall asleep."
		"exhausted": why = "You collapse from exhaustion."
		_: why = "You go to sleep."
	GameState.sleep()
	var saved: bool = GameState.save_game()
	GameState.notify("%s\nDay %d, %s.%s" % [why, GameState.day, GameState.weekday_name(), "  Game saved." if saved else "  SAVE FAILED!"])
	SceneManager.go_to(WAKE_LOCATION, WAKE_SPAWN)
	# Снимаем флаг в конце кадра, а не сразу: DialogueBridge проверяет его сразу после конца диалога.
	set_deferred("is_ending_day", false)
