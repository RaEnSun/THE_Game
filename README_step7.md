# Шаг 7 — NPC и диалоги (Dialogic). Как установить

1. Закрой Godot.
2. В GitHub Desktop: Current branch → claude/project-thread-th3p2f (если ветки нет в списке — Fetch origin).
3. Открой Godot. Если спросит про перезагрузку проекта — Reload.
4. Проверь Project → Project Settings → Globals (Autoload), порядок сверху вниз:
   GameState, SceneManager, DebugHud, Dialogic, DialogueBridge.
   DialogueBridge должен быть ПОСЛЕ Dialogic (стрелками справа).
5. F5.

# Что проверить
- Зал таверны: коричневый квадрат «Innkeeper (TEST)». Подойди — под ним «[E] Talk». Нажми E.
- Откроется тестовое меню. Пройди все пункты и смотри на панель слева вверху:
  - Gold +5 → золото +5.
  - Gold -100 → золото не меняется, в Output (внизу Godot) жёлтое предупреждение.
  - Energy -10, Affinity Zlat +5, Two hours pass, Set flag → всё видно на панели.
  - Work a shift → сработает только в рабочий день в 8:00 (день 1 подходит, если ничего не трогала).
  - Go to the market → после конца разговора окажешься на рынке.
- Во время диалога герой не ходит, клавиши отладки не работают.
- После диалога E сразу снова не открывает разговор (маленькая пауза), можно уйти.
- Рынок: Zlat и Merchant. Площадь: Rein. Пригород: Witch. У всех одна строка-заглушка.
- Rein в день 1 говорит про day 1, со дня 2 (клавиша S) — default.

# Клавиши отладки (изменились)
- R — энергия −10 (было E; E теперь «поговорить»).
- A — близость rein +3 (было char_1).

# Как писать диалоги
- Файлы лежат в dialogues/<id персонажа>/. default.dtl играет всегда, dayN.dtl — только в день N.
- Новый файл: Dialogic → Timeline → New, сохранить в нужную папку с таким именем.
- Команды для игры — событие Signal (Logic → Signal), в поле пишешь:
  affinity:zlat:5   gold:15   gold:-15   energy:-10   time:2
  goto:square:from_tavern   work   flag:zlat_covered   flag:zlat_covered:false
- Новый NPC: перетащи scenes/npc.tscn в узел NPCs локации, в Inspector задай Npc Id, Display Name, Color.

# Что поменялось в коде
- Новое: scripts/dialogue_bridge.gd (autoload), scripts/npc.gd, scenes/npc.tscn, папка dialogues/.
- game_state.gd: стартовое золото 30, близость rein/zlat/witch вместо char_1..4, флаги (set_flag/has_flag).
- player.gd: стоит во время диалога. debug_hud.gd: показывает близость всех троих и флаги.
- project.godot: действие interact (E), автозагрузка DialogueBridge.
