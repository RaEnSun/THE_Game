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
var day: int = 1          # игровой месяц = 30 дней
var hour: int = 8         # текущий час, от 6 до 24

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

# Сон: новый день, энергия полная. Логику часов доделаем в шаге 5.
func sleep() -> void:
 day += 1
 hour = 8
 energy = MAX_ENERGY
 energy_changed.emit(energy)
 day_changed.emit(day)
