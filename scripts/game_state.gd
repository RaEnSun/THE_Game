extends Node
# Глобальное состояние игры. Живёт с запуска до выхода.

# --- Сигналы: сообщаем остальным, что значение изменилось (HUD подпишется позже) ---
signal gold_changed(new_value: int)
signal energy_changed(new_value: int)
signal day_changed(new_day: int)
signal affinity_changed(character_id: String, new_value: int)

# --- Ресурсы ---
var gold: int = 20
var energy: int = 100
const MAX_ENERGY: int = 100

# --- Время ---
signal time_changed(day: int, hour: int)   # любое движение часов
signal day_ended()                          # полночь: пора спать

const DAYS_TOTAL: int = 28          # длина игры
const DAY_START_HOUR: int = 8       # подъём
const DAY_END_HOUR: int = 24        # полночь: принудительный сон
const ENERGY_PER_HOUR: int = 2      # уходит за каждый час бодрствования
const WEEKEND_DAYS: Array = [3, 6, 0]   # 3 = среда, 6 = суббота, 0 = воскресенье

const WORK_START_HOUR: int = 8      # смена в таверне
const WORK_END_HOUR: int = 14
const WORK_PAY: int = 20            # черновик экономики; мини-игра будет давать 15–25

var day: int = 1
var hour: int = DAY_START_HOUR

# День недели: 1 = понедельник … 6 = суббота, 0 = воскресенье. День 1 — понедельник.
func weekday() -> int:
 return day % 7

func is_weekend() -> bool:
 return weekday() in WEEKEND_DAYS

# Можно ли сейчас выйти на смену: рабочий день и ещё утро.
func can_work() -> bool:
 return not is_weekend() and hour == WORK_START_HOUR

# Часть суток — для HUD, освещения и музыки.
func time_of_day() -> String:
 if hour < 12: return "morning"
 if hour < 18: return "day"
 if hour < 22: return "evening"
 return "night"

# Главная функция: любое действие в игре двигает время ТОЛЬКО через неё.
func advance_time(hours: int) -> void:
 for i in hours:
  hour += 1
  add_energy(-ENERGY_PER_HOUR)
  time_changed.emit(day, hour)
  if hour >= DAY_END_HOUR:
   day_ended.emit()   # сцена уложит героя спать
   return

# Заглушка смены: до мини-игры просто отрабатываем 6 часов за фиксированную плату.
# Возвращает false, если сейчас работать нельзя.
func work_shift() -> bool:
 if not can_work():
  return false
 advance_time(WORK_END_HOUR - WORK_START_HOUR)
 add_gold(WORK_PAY)
 return true

# --- Близость. Ключ — id персонажа, значение — число от 0 до 100.
# Имена-заглушки, потом замените на настоящие id из ваших данных персонажей.
var affinity: Dictionary = {
 "char_1": 0, "char_2": 0, "char_3": 0,
 "char_4": 0, "char_5": 0, "char_6": 0,
}

# --- Функции изменения. Меняем значения ТОЛЬКО через них, чтобы сигналы всегда срабатывали.

func add_gold(amount: int) -> void:
 gold += amount
 gold_changed.emit(gold)

# Возвращает true, если хватило денег, иначе false и ничего не тратит.
func spend_gold(amount: int) -> bool:
 if gold < amount:
  return false
 gold -= amount
 gold_changed.emit(gold)
 return true

func add_energy(amount: int) -> void:
 # clamp — «зажать» число между минимумом и максимумом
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
  push_error("Нет персонажа с id: " + character_id)  # красная строка в Output
  return
 affinity[character_id] = clamp(affinity[character_id] + amount, 0, 100)
 affinity_changed.emit(character_id, affinity[character_id])


# Сон: новый день, часы и энергия сбрасываются.
func sleep() -> void:
 day += 1
 hour = DAY_START_HOUR
 energy = MAX_ENERGY
 energy_changed.emit(energy)
 day_changed.emit(day)
 time_changed.emit(day, hour)
