extends CanvasLayer
# Отладочная панель (autoload DebugHud). Живёт поверх всех локаций.
# Спрятана по умолчанию: F1 — показать/спрятать. Отладочные клавиши работают, только пока панель видна.
# Сообщения внизу экрана ("+20 gold", "Game saved") теперь показывает Hud (scripts/hud.gd).

const NOTICE_SECONDS: float = 3.5

@onready var label: Label = $Label

var shown: bool = false   # F1

func _ready() -> void:
	update_debug()
	GameState.gold_changed.connect(func(_v): update_debug())
	GameState.energy_changed.connect(func(_v): update_debug())
	GameState.day_changed.connect(func(_v): update_debug())
	GameState.affinity_changed.connect(func(_id, _v): update_debug())
	GameState.time_changed.connect(func(_d, _h): update_debug())
	GameState.flag_changed.connect(func(_f, _v): update_debug())
	# Обновить панель после перехода: в конце кадра, когда новая локация уже записала свой id.
	get_tree().node_added.connect(func(_n): update_debug.call_deferred())

func update_debug() -> void:
	if label == null:
		return
	label.visible = shown and SceneManager.current_location != ""   # на титульном экране панели нет
	var wd: String = "weekend" if GameState.is_weekend() else "workday"
	var work: String = "  [W: work]" if GameState.can_work() else ""
	var flags: PackedStringArray = []
	for f in GameState.flags:
		if GameState.flags[f]:
			flags.append(f)
	label.text = "%s\nDay %d/%d %s (%s)  %02d:00 %s%s\nGold: %d\nEnergy: %d\nrein %d  zlat %d  witch %d\nflags: %s" % [
		SceneManager.current_location,
		GameState.day, GameState.DAYS_TOTAL, GameState.weekday_name(), wd, GameState.hour, GameState.time_of_day(), work,
		GameState.gold, GameState.energy,
		GameState.affinity["rein"], GameState.affinity["zlat"], GameState.affinity["witch"],
		", ".join(flags) if not flags.is_empty() else "-"
	]

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1:
		shown = not shown
		update_debug()
		return
	if not shown:
		return
	if DialogueBridge.is_active or DayCycle.is_ending_day or SceneManager.current_location == "":
		return   # во время диалога, сна и на титульном экране отладочные клавиши молчат
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_G: GameState.add_gold(5)
			KEY_R: GameState.spend_energy(10)
			KEY_S: DayCycle.go_to_bed()   # сразу спать (с автосохранением)
			KEY_A: GameState.change_affinity("rein", 3)
			KEY_T: GameState.advance_time(1)
			KEY_W: DialogueBridge.run_command("work")
