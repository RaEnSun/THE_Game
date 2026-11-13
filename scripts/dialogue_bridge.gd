extends Node
# Мост между Dialogic и игрой (autoload DialogueBridge, стоит ПОСЛЕ Dialogic).
# 1) Запускает разговор с NPC: DialogueBridge.talk("zlat").
# 2) Слушает событие Signal в таймлайнах и меняет игру ТОЛЬКО через GameState / SceneManager.
#
# Команды для события Signal (поле argument), регистр не важен:
#   affinity:zlat:5     близость +5 (или -5)
#   gold:15 / gold:-15  дать / забрать золото (если не хватает — не забираем, предупреждение в Output)
#   energy:-10          энергия +/- (не уходит ниже 0 и выше 100)
#   time:2              прошло 2 часа
#   goto:square:from_tavern   перейти в локацию ПОСЛЕ конца диалога
#   work                смена в таверне (если сейчас можно работать)
#   flag:zlat_covered   поставить флаг (flag:zlat_covered:false — снять)
#
# Какой таймлайн играть: dialogues/<npc_id>/day<N>.dtl, если такой файл есть, иначе dialogues/<npc_id>/default.dtl.

signal dialogue_started()
signal dialogue_finished()

const DIALOGUES_DIR: String = "res://dialogues/"
const TALK_COOLDOWN_MS: int = 300   # чтобы последнее нажатие в диалоге не открыло его заново

var is_active: bool = false
var _pending_goto: Array = []   # [location_id, spawn] — выполняем, когда диалог закончился
var _ended_at_ms: int = -10000

func _ready() -> void:
	Dialogic.signal_event.connect(_on_dialogic_signal)
	Dialogic.timeline_ended.connect(_on_timeline_ended)

# Можно ли сейчас начать разговор.
func can_talk() -> bool:
	return not is_active and Time.get_ticks_msec() - _ended_at_ms > TALK_COOLDOWN_MS

# Поговорить с NPC. timeline_path — если хотим конкретный файл, иначе выбираем по дню.
func talk(npc_id: String, timeline_path: String = "") -> void:
	var path: String = timeline_path if timeline_path != "" else find_timeline(npc_id)
	if path == "":
		push_warning("Нет диалога для %s: создай %s%s/default.dtl" % [npc_id, DIALOGUES_DIR, npc_id])
		return
	start(path)

func find_timeline(npc_id: String) -> String:
	var by_day: String = "%s%s/day%d.dtl" % [DIALOGUES_DIR, npc_id, GameState.day]
	if ResourceLoader.exists(by_day):
		return by_day
	var fallback: String = "%s%s/default.dtl" % [DIALOGUES_DIR, npc_id]
	if ResourceLoader.exists(fallback):
		return fallback
	return ""

func start(path: String) -> void:
	if is_active:
		return
	is_active = true
	_pending_goto = []
	dialogue_started.emit()
	Dialogic.start(path)

func _on_timeline_ended() -> void:
	if not is_active:
		return
	is_active = false
	_ended_at_ms = Time.get_ticks_msec()
	dialogue_finished.emit()
	if not _pending_goto.is_empty():
		SceneManager.go_to(_pending_goto[0], _pending_goto[1])
		_pending_goto = []

# --- Команды из таймлайна ---

func _on_dialogic_signal(argument: Variant) -> void:
	if typeof(argument) != TYPE_STRING and typeof(argument) != TYPE_STRING_NAME:
		return   # словари и прочее — не наши
	var parts: PackedStringArray = String(argument).strip_edges().split(":")
	var cmd: String = parts[0].to_lower()
	match cmd:
		"affinity":
			if parts.size() == 3 and parts[2].is_valid_int():
				GameState.change_affinity(parts[1], parts[2].to_int())
			else:
				_bad(argument, "affinity:id:N")
		"gold":
			if parts.size() == 2 and parts[1].is_valid_int():
				var n: int = parts[1].to_int()
				if n >= 0:
					GameState.add_gold(n)
				elif not GameState.spend_gold(-n):
					push_warning("Не хватает золота для: " + String(argument))
			else:
				_bad(argument, "gold:N")
		"energy":
			if parts.size() == 2 and parts[1].is_valid_int():
				GameState.add_energy(parts[1].to_int())
			else:
				_bad(argument, "energy:N")
		"time":
			if parts.size() == 2 and parts[1].is_valid_int() and parts[1].to_int() > 0:
				GameState.advance_time(parts[1].to_int())
			else:
				_bad(argument, "time:N")
		"goto":
			if parts.size() >= 2 and SceneManager.LOCATIONS.has(parts[1]):
				var spawn: String = parts[2] if parts.size() >= 3 else "default"
				_pending_goto = [parts[1], spawn]
			else:
				_bad(argument, "goto:location:spawn")
		"work":
			if not GameState.work_shift():
				push_warning("Сейчас работать нельзя (не рабочий день или не 8:00).")
		"flag":
			if parts.size() == 2:
				GameState.set_flag(parts[1], true)
			elif parts.size() == 3:
				GameState.set_flag(parts[1], parts[2].to_lower() != "false")
			else:
				_bad(argument, "flag:name")
		_:
			push_warning("Неизвестная команда в диалоге: " + String(argument))

func _bad(argument: Variant, expected: String) -> void:
	push_warning("Неверная команда в диалоге: \"%s\". Ожидалось: %s" % [String(argument), expected])
