extends CanvasLayer
# HUD игры (autoload Hud). Временный, «чистый» вариант до пиксельного HUD Кати.
# Слева сверху: день, время, энергия. Справа сверху: текущая цель.
# Посередине сверху: название локации при входе. Внизу: короткие сообщения (+20 gold, Game saved).
# Esc: пауза-меню. В диалогах и на титульном экране HUD спрятан.
# Тут же общая тема интерфейса (цвета кнопок и панелей) — она ставится на всё окно игры.

const NOTICE_SECONDS: float = 3.5

const C_PANEL: Color = Color(0.13, 0.09, 0.08, 0.82)
const C_BORDER: Color = Color(0.78, 0.52, 0.27)
const C_TEXT: Color = Color(0.98, 0.92, 0.82)
const C_ACCENT: Color = Color(0.98, 0.72, 0.35)
const C_ENERGY: Color = Color(0.55, 0.8, 0.4)

var theme_main: Theme

var _root: Control
var _day_label: Label
var _time_label: Label
var _energy_bar: ProgressBar
var _goal_label: Label
var _banner: Label
var _banner_tween: Tween
var _notice_label: Label
var _notices: Array = []   # [текст, когда исчезнуть (мс)]
var _last_gold: int = 0
var _hint: Label

var _pause: Control
var _pause_controls: Label
var _end_card: Control

func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme_main = _make_theme()
	get_tree().root.theme = theme_main   # для обычных сцен (титульный экран)
	_build()
	_last_gold = GameState.gold
	GameState.gold_changed.connect(_on_gold_changed)
	GameState.energy_changed.connect(func(_v): _refresh())
	GameState.time_changed.connect(func(_d, _h): _refresh())
	GameState.day_changed.connect(_on_day_changed)
	GameState.flag_changed.connect(func(_f, _v): _refresh())
	GameState.affinity_changed.connect(_on_affinity_changed)
	GameState.notice.connect(show_notice)
	_refresh()

# --- Цель (короткий сценарий первого дня) ---
# Флаги ставят диалоги: met_innkeeper (innkeeper day1), met_rein (rein day1); shift_day_N ставит смена.
func current_goal() -> String:
	if GameState.day == 1:
		if not GameState.has_flag("met_innkeeper"):
			return "Go downstairs and talk to the innkeeper."
		if not GameState.has_flag("shift_day_1") and GameState.hour <= GameState.WORK_START_HOUR:
			return "Work your first shift at the counter."
		if not GameState.has_flag("met_rein"):
			return "Go out to the town square."
		return "Go back to your room and sleep."
	return "Explore the town. Talk to people."

# --- Обновление ---

func _process(_delta: float) -> void:
	var on_location: bool = SceneManager.current_location != ""
	_root.visible = on_location and not DialogueBridge.is_active
	if not _notices.is_empty():
		var now: int = Time.get_ticks_msec()
		var before: int = _notices.size()
		_notices = _notices.filter(func(n): return n[1] > now)
		if _notices.size() != before:
			_refresh_notices()

func _refresh() -> void:
	if _day_label == null:
		return
	var tag: String = "day off" if GameState.is_weekend() else "workday"
	_day_label.text = "Day %d  ·  %s" % [GameState.day, GameState.weekday_name()]
	_time_label.text = "%02d:00  ·  %s  ·  %s" % [GameState.hour, GameState.time_of_day().capitalize(), tag]
	_energy_bar.value = GameState.energy
	_goal_label.text = current_goal()

func show_location(text: String) -> void:
	_refresh()
	_banner.text = text
	if _banner_tween != null:
		_banner_tween.kill()
	_banner.modulate.a = 0.0
	_banner_tween = create_tween()
	_banner_tween.tween_property(_banner, "modulate:a", 1.0, 0.35)
	_banner_tween.tween_interval(1.4)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.6)

func show_notice(text: String) -> void:
	_notices.append([text, Time.get_ticks_msec() + int(NOTICE_SECONDS * 1000)])
	_refresh_notices()

func _refresh_notices() -> void:
	var lines: PackedStringArray = []
	for n in _notices:
		lines.append(n[0])
	_notice_label.text = "\n".join(lines)

func _on_gold_changed(value: int) -> void:
	var diff: int = value - _last_gold
	_last_gold = value
	if diff != 0 and SceneManager.current_location != "":
		show_notice("%+d gold" % diff)

func _on_affinity_changed(id: String, _value: int) -> void:
	_refresh()

func _on_day_changed(day: int) -> void:
	_refresh()
	# Конец первого дня = конец показываемой части. Карточку показываем один раз.
	if day == 2 and not GameState.has_flag("prototype_end_seen"):
		GameState.set_flag("prototype_end_seen")
		_show_end_card.call_deferred()

# --- Клавиши ---

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and SceneManager.current_location != "":
		if _end_card.visible:
			return
		if _pause.visible:
			_close_pause()
		elif not DialogueBridge.is_active and not DayCycle.is_ending_day:
			_open_pause()
		get_viewport().set_input_as_handled()

func _open_pause() -> void:
	_pause_controls.hide()
	_pause.show()
	get_tree().paused = true
	(_pause.find_child("Resume", true, false) as Button).grab_focus()

func _close_pause() -> void:
	_pause.hide()
	get_tree().paused = false

func _to_title() -> void:
	_pause.hide()
	_end_card.hide()
	get_tree().paused = false
	SceneManager.current_location = ""
	SceneManager.change_scene("res://scenes/title.tscn")

func _show_end_card() -> void:
	_end_card.show()
	get_tree().paused = true
	(_end_card.find_child("Continue", true, false) as Button).grab_focus()

# --- Сборка интерфейса в коде (потом заменим на сцену с артом Кати) ---

func _build() -> void:
	_root = Control.new()
	_root.theme = theme_main   # CanvasLayer не передаёт тему окна дальше, ставим сами
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	# Слева сверху: день, время, энергия.
	var status: PanelContainer = _panel()
	status.position = Vector2(6, 6)
	_root.add_child(status)
	var sv: VBoxContainer = VBoxContainer.new()
	sv.add_theme_constant_override("separation", 1)
	status.add_child(sv)
	_day_label = _label("", 11, C_ACCENT)
	sv.add_child(_day_label)
	_time_label = _label("", 9, C_TEXT)
	sv.add_child(_time_label)
	var er: HBoxContainer = HBoxContainer.new()
	er.add_theme_constant_override("separation", 4)
	sv.add_child(er)
	er.add_child(_label("Energy", 9, C_TEXT))
	_energy_bar = ProgressBar.new()
	_energy_bar.max_value = GameState.MAX_ENERGY
	_energy_bar.show_percentage = false
	_energy_bar.custom_minimum_size = Vector2(90, 8)
	_energy_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var bg: StyleBoxFlat = _box(Color(0.05, 0.04, 0.03), 0, Color.BLACK, 2)
	var fill: StyleBoxFlat = _box(C_ENERGY, 0, Color.BLACK, 2)
	_energy_bar.add_theme_stylebox_override("background", bg)
	_energy_bar.add_theme_stylebox_override("fill", fill)
	er.add_child(_energy_bar)

	# Справа сверху: цель.
	var goal: PanelContainer = _panel()
	goal.anchor_left = 1.0
	goal.anchor_right = 1.0
	goal.offset_left = -196
	goal.offset_right = -6
	goal.offset_top = 6
	goal.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_root.add_child(goal)
	var gv: VBoxContainer = VBoxContainer.new()
	gv.add_theme_constant_override("separation", 1)
	goal.add_child(gv)
	gv.add_child(_label("GOAL", 8, C_ACCENT))
	_goal_label = _label("", 9, C_TEXT)
	_goal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_goal_label.custom_minimum_size = Vector2(176, 0)
	gv.add_child(_goal_label)

	# Название локации.
	_banner = _label("", 18, C_TEXT)
	_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_banner.offset_left = -200
	_banner.offset_right = 200
	_banner.offset_top = 64
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.add_theme_constant_override("outline_size", 6)
	_banner.modulate.a = 0.0
	_root.add_child(_banner)

	# Подсказка по клавишам.
	_hint = _label("Arrows: move    E: interact    Esc: menu", 8, C_TEXT)
	_hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_hint.offset_left = 8
	_hint.offset_top = -16
	_hint.modulate.a = 0.75
	_root.add_child(_hint)

	# Сообщения внизу.
	_notice_label = _label("", 10, C_TEXT)
	_notice_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_notice_label.offset_left = -200
	_notice_label.offset_right = 200
	_notice_label.offset_top = -90
	_notice_label.offset_bottom = -22
	_notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_root.add_child(_notice_label)

	_build_pause()
	_build_end_card()

func _build_pause() -> void:
	_pause = _overlay()
	var box: VBoxContainer = _overlay_box(_pause, "Paused")
	box.add_child(_button("Resume", _close_pause))
	box.add_child(_button("Controls", func(): _pause_controls.visible = not _pause_controls.visible))
	box.add_child(_button("Back to title", _to_title))
	box.add_child(_button("Quit game", func(): get_tree().quit()))
	_pause_controls = _label("Arrows — move\nE — talk / use\nEnter, Space, click — next line\nEsc — this menu\nThe game saves when you sleep.", 9, C_TEXT)
	_pause_controls.hide()
	box.add_child(_pause_controls)

func _build_end_card() -> void:
	_end_card = _overlay()
	var box: VBoxContainer = _overlay_box(_end_card, "End of the prototype")
	var text: Label = _label("You lived through your first day at The Hearth.\n\nComing in the demo (April 2027): the market and Zlat,\na day off with the witch, the guild, and a choice in the forest.\n\nThank you for playing!", 9, C_TEXT)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(text)
	var cont: Button = _button("Keep exploring", func():
		_end_card.hide()
		get_tree().paused = false)
	cont.name = "Continue"
	box.add_child(cont)
	box.add_child(_button("Back to title", _to_title))

func _overlay() -> Control:
	var o: ColorRect = ColorRect.new()
	o.color = Color(0, 0, 0, 0.6)
	o.theme = theme_main
	o.set_anchors_preset(Control.PRESET_FULL_RECT)
	o.hide()
	add_child(o)
	return o

func _overlay_box(parent: Control, title: String) -> VBoxContainer:
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(center)
	var p: PanelContainer = _panel()
	center.add_child(p)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	box.custom_minimum_size = Vector2(180, 0)
	p.add_child(box)
	var t: Label = _label(title, 16, C_ACCENT)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	return box

func _panel() -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

func _label(text: String, size: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	l.add_theme_constant_override("outline_size", 3)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _button(text: String, on_press: Callable) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.name = text.replace(" ", "")
	b.pressed.connect(on_press)
	return b

func _box(bg: Color, border: int, border_color: Color, radius: int) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = bg
	s.set_border_width_all(border)
	s.border_color = border_color
	s.set_corner_radius_all(radius)
	return s

# Общая тема: тёплые «деревянные» кнопки и панели. Временно, до арта.
func _make_theme() -> Theme:
	var t: Theme = Theme.new()
	var panel: StyleBoxFlat = _box(C_PANEL, 1, C_BORDER, 3)
	panel.set_content_margin_all(6)
	t.set_stylebox("panel", "PanelContainer", panel)
	var normal: StyleBoxFlat = _box(Color(0.32, 0.2, 0.13), 1, C_BORDER, 3)
	normal.set_content_margin_all(4)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	var hover: StyleBoxFlat = normal.duplicate()
	hover.bg_color = Color(0.45, 0.29, 0.17)
	var pressed: StyleBoxFlat = normal.duplicate()
	pressed.bg_color = Color(0.22, 0.14, 0.09)
	var focus: StyleBoxFlat = _box(Color(0, 0, 0, 0), 1, C_ACCENT, 3)
	var disabled: StyleBoxFlat = normal.duplicate()
	disabled.bg_color = Color(0.2, 0.16, 0.14)
	disabled.border_color = Color(0.4, 0.32, 0.26)
	t.set_stylebox("normal", "Button", normal)
	t.set_stylebox("hover", "Button", hover)
	t.set_stylebox("pressed", "Button", pressed)
	t.set_stylebox("focus", "Button", focus)
	t.set_stylebox("disabled", "Button", disabled)
	t.set_color("font_color", "Button", C_TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_focus_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color(0.6, 0.55, 0.5))
	t.set_font_size("font_size", "Button", 12)
	return t
