extends CanvasLayer
# Отладочная панель (autoload DebugHud). Живёт поверх всех локаций. Удалим, когда появится настоящий HUD.
# Внизу экрана — короткие сообщения (GameState.notify): "+20 gold", "Game saved" и т.п.
# Их потом заберёт настоящий HUD (золото по дизайну показываем именно всплывашками).

const NOTICE_SECONDS: float = 3.5

@onready var label: Label = $Label

var _notice_label: Label
var _notices: Array = []   # [текст, когда исчезнуть (мс)]
var _last_gold: int = 0

func _ready() -> void:
	_make_notice_label()
	_last_gold = GameState.gold
	update_debug()
	GameState.gold_changed.connect(_on_gold_changed)
	GameState.energy_changed.connect(func(_v): update_debug())
	GameState.day_changed.connect(func(_v): update_debug())
	GameState.affinity_changed.connect(func(_id, _v): update_debug())
	GameState.time_changed.connect(func(_d, _h): update_debug())
	GameState.flag_changed.connect(func(_f, _v): update_debug())
	GameState.notice.connect(show_notice)
	# Обновить панель после перехода: в конце кадра, когда новая локация уже записала свой id.
	get_tree().node_added.connect(func(_n): update_debug.call_deferred())

func update_debug() -> void:
	if label == null:
		return
	label.visible = SceneManager.current_location != ""   # на титульном экране панели нет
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

# --- Сообщения внизу экрана ---

func _on_gold_changed(value: int) -> void:
	var diff: int = value - _last_gold
	_last_gold = value
	update_debug()
	if diff != 0 and SceneManager.current_location != "":
		show_notice("%+d gold" % diff)

func show_notice(text: String) -> void:
	_notices.append([text, Time.get_ticks_msec() + int(NOTICE_SECONDS * 1000)])
	_refresh_notices()

func _process(_delta: float) -> void:
	if _notices.is_empty():
		return
	var now: int = Time.get_ticks_msec()
	var before: int = _notices.size()
	_notices = _notices.filter(func(n): return n[1] > now)
	if _notices.size() != before:
		_refresh_notices()

func _refresh_notices() -> void:
	var lines: PackedStringArray = []
	for n in _notices:
		lines.append(n[0])
	_notice_label.text = "\n".join(lines)

func _make_notice_label() -> void:
	_notice_label = Label.new()
	_notice_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_notice_label.offset_left = -200
	_notice_label.offset_right = 200
	_notice_label.offset_top = -80
	_notice_label.offset_bottom = -8
	_notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_notice_label.add_theme_font_size_override("font_size", 10)
	_notice_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_notice_label.add_theme_constant_override("outline_size", 4)
	_notice_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_notice_label)
