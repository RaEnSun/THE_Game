extends Node
# Глобальное состояние игры. Живёт с запуска до выхода.

# --- Сигналы ---
signal gold_changed(new_value: int)
signal energy_changed(new_value: int)
signal day_changed(new_day: int)
signal affinity_changed(character_id: String, new_value: int)
signal time_changed(day: int, hour: int)
signal day_ended()
signal flag_changed(flag_name: String, value: bool)
signal exhausted()                 # энергия упала до 0 — герой падает без сил (ловит DayCycle)
signal notice(text: String)        # короткое сообщение игроку внизу экрана ("+20 gold", "Game saved")

# --- Ресурсы ---
const START_GOLD: int = 30   # стартовое золото (решено: 30)
const MAX_ENERGY: int = 100
var gold: int = START_GOLD
var energy: int = MAX_ENERGY

# --- Время ---
const DAYS_TOTAL: int = 28
const DAY_START_HOUR: int = 8
const DAY_END_HOUR: int = 24
const ENERGY_PER_HOUR: int = 2
const WEEKEND_DAYS: Array = [3, 6, 0]   # среда, суббота, воскресенье

const WORK_START_HOUR: int = 8
const WORK_END_HOUR: int = 14
const WORK_PAY: int = 20   # черновик экономики

var day: int = 1
var hour: int = DAY_START_HOUR

# --- Близость (0..100). id фаворитов. ---
const CHARACTERS: Array = ["rein", "zlat", "witch"]
var affinity: Dictionary = {
	"rein": 0, "zlat": 0, "witch": 0,
}

# --- Флаги сюжета: имя -> true/false. Например "zlat_covered". ---
var flags: Dictionary = {}

# --- Ресурсы: меняем ТОЛЬКО через эти функции ---

func add_gold(amount: int) -> void:
	gold += amount
	gold_changed.emit(gold)

func spend_gold(amount: int) -> bool:
	if gold < amount:
		return false
	gold -= amount
	gold_changed.emit(gold)
	return true

func add_energy(amount: int) -> void:
	energy = clamp(energy + amount, 0, MAX_ENERGY)
	energy_changed.emit(energy)
	if energy == 0 and amount < 0:
		exhausted.emit()

func spend_energy(amount: int) -> bool:
	if energy < amount:
		return false
	energy -= amount
	energy_changed.emit(energy)
	if energy == 0 and amount > 0:
		exhausted.emit()
	return true

func change_affinity(character_id: String, amount: int) -> void:
	if not affinity.has(character_id):
		push_error("Нет персонажа с id: " + character_id)
		return
	affinity[character_id] = clamp(affinity[character_id] + amount, 0, 100)
	affinity_changed.emit(character_id, affinity[character_id])

func set_flag(flag_name: String, value: bool = true) -> void:
	flags[flag_name] = value
	flag_changed.emit(flag_name, value)

func has_flag(flag_name: String) -> bool:
	return flags.get(flag_name, false)

# --- Время ---

# День недели: 1 = понедельник … 6 = суббота, 0 = воскресенье. День 1 — понедельник.
func weekday() -> int:
	return day % 7

const WEEKDAY_NAMES: Array = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]

func weekday_name() -> String:
	return WEEKDAY_NAMES[weekday()]

func is_weekend() -> bool:
	return weekday() in WEEKEND_DAYS

# Можно ли сейчас выйти на смену: рабочий день и утро.
func can_work() -> bool:
	return not is_weekend() and hour == WORK_START_HOUR

func time_of_day() -> String:
	if hour < 12: return "morning"
	if hour < 18: return "day"
	if hour < 22: return "evening"
	return "night"

# Время двигается ТОЛЬКО через эту функцию.
# Останавливается на полуночи (day_ended) или когда энергия кончилась (exhausted).
func advance_time(hours: int) -> void:
	var start_day: int = day
	for i in hours:
		if day != start_day or hour >= DAY_END_HOUR or energy == 0:
			return   # день уже кончился (или вот-вот кончится), дальше не считаем
		hour += 1
		time_changed.emit(day, hour)
		add_energy(-ENERGY_PER_HOUR)   # на 0 сам пошлёт exhausted
		if day == start_day and hour >= DAY_END_HOUR:
			day_ended.emit()
			return

# Заглушка смены до мини-игры.
func work_shift() -> bool:
	if not can_work():
		return false
	var start_day: int = day
	advance_time(WORK_END_HOUR - WORK_START_HOUR)
	if day != start_day or energy == 0:
		return true   # упала без сил посреди смены — без оплаты
	add_gold(WORK_PAY)
	return true

# Сон: новый день. Сам по себе НЕ сохраняет и никуда не переносит —
# спать укладывает DayCycle.go_to_bed() (он и сохраняет, и будит в комнате).
func sleep() -> void:
	day += 1
	hour = DAY_START_HOUR
	energy = MAX_ENERGY
	_emit_all()

func notify(text: String) -> void:
	notice.emit(text)

# --- Новая игра ---

func new_game() -> void:
	gold = START_GOLD
	energy = MAX_ENERGY
	day = 1
	hour = DAY_START_HOUR
	for id in CHARACTERS:
		affinity[id] = 0
	flags = {}
	_emit_all()

# Разослать все сигналы, чтобы HUD и прочие обновились после загрузки / новой игры / сна.
func _emit_all() -> void:
	gold_changed.emit(gold)
	energy_changed.emit(energy)
	day_changed.emit(day)
	time_changed.emit(day, hour)
	for id in affinity:
		affinity_changed.emit(id, affinity[id])

# --- Сохранение (только автосохранение при сне, один слот) ---
# Файл: user://save.json. На Windows это
# %APPDATA%\Godot\app_userdata\THE_Game\save.json (в Godot: Project → Open User Data Folder).
# Локацию не храним: после загрузки всегда просыпаемся в комнате, потому что сохраняемся только во сне.

const SAVE_PATH: String = "user://save.json"
const SAVE_VERSION: int = 1   # поднимем, если формат поменяется так, что старые сейвы надо чинить

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func save_game() -> bool:
	var data: Dictionary = {
		"version": SAVE_VERSION,
		"saved_at": Time.get_datetime_string_from_system(),
		"day": day,
		"hour": hour,
		"gold": gold,
		"energy": energy,
		"affinity": affinity,
		"flags": flags,
	}
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Не получилось сохранить игру: ошибка %d" % FileAccess.get_open_error())
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	print("Игра сохранена: день %d" % day)
	return true

# Прочитать сейв, ничего не меняя в игре. Пустой словарь — сейва нет или он сломан.
func read_save() -> Dictionary:
	if not has_save():
		return {}
	var text: String = FileAccess.get_file_as_string(SAVE_PATH)
	var data: Variant = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY:
		push_warning("Файл сохранения сломан: " + SAVE_PATH)
		return {}
	return data

func load_game() -> bool:
	var data: Dictionary = read_save()
	if data.is_empty():
		return false
	new_game()   # сначала всё по умолчанию: если в старом сейве чего-то нет, будет значение новой игры
	# JSON хранит числа как float, поэтому везде int().
	day = clampi(int(data.get("day", 1)), 1, DAYS_TOTAL)
	hour = clampi(int(data.get("hour", DAY_START_HOUR)), DAY_START_HOUR, DAY_END_HOUR - 1)
	gold = maxi(int(data.get("gold", START_GOLD)), 0)
	energy = clampi(int(data.get("energy", MAX_ENERGY)), 0, MAX_ENERGY)
	var saved_affinity: Variant = data.get("affinity", {})
	if typeof(saved_affinity) == TYPE_DICTIONARY:
		for id in CHARACTERS:   # только известные персонажи: новый персонаж в старом сейве получит 0
			if saved_affinity.has(id):
				affinity[id] = clampi(int(saved_affinity[id]), 0, 100)
	var saved_flags: Variant = data.get("flags", {})
	if typeof(saved_flags) == TYPE_DICTIONARY:
		for f in saved_flags:
			flags[String(f)] = bool(saved_flags[f])
	_emit_all()
	print("Игра загружена: день %d" % day)
	return true

func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
