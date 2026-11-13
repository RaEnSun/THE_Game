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

# --- Ресурсы ---
var gold: int = 30   # стартовое золото (решено: 30)
var energy: int = 100
const MAX_ENERGY: int = 100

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

func spend_energy(amount: int) -> bool:
	if energy < amount:
		return false
	energy -= amount
	energy_changed.emit(energy)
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
func advance_time(hours: int) -> void:
	for i in hours:
		hour += 1
		add_energy(-ENERGY_PER_HOUR)
		time_changed.emit(day, hour)
		if hour >= DAY_END_HOUR:
			day_ended.emit()
			return

# Заглушка смены до мини-игры.
func work_shift() -> bool:
	if not can_work():
		return false
	advance_time(WORK_END_HOUR - WORK_START_HOUR)
	add_gold(WORK_PAY)
	return true

# Сон: новый день.
func sleep() -> void:
	day += 1
	hour = DAY_START_HOUR
	energy = MAX_ENERGY
	energy_changed.emit(energy)
	day_changed.emit(day)
	time_changed.emit(day, hour)
