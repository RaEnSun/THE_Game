# Шаги 8–9 — автосохранение при сне и один игровой день. Как установить

Эта ветка стоит НА шаге 7 (ветка claude/project-thread-th3p2f). Сначала смёржи шаг 7, потом этот.

1. Закрой Godot.
2. GitHub Desktop: Fetch origin → Current branch → claude/project-thread-iphxoo.
3. Открой Godot. Если спросит про перезагрузку — Reload.
4. Project → Project Settings → Globals (Autoload), порядок сверху вниз:
   GameState, SceneManager, DebugHud, Dialogic, DialogueBridge, DayCycle.
5. F5. Игра теперь стартует с титульного экрана (scenes/title.tscn).

# Что проверить (один день целиком)
1. Титульный экран: Continue серый (сейва ещё нет). Жми New Game.
2. Комната, 8:00, день 1 Monday. Слева вверху синяя кровать, внизу дверь в зал.
3. Зал таверны: рыжая полоска «Counter», подойди — «[E] Work a shift». Нажми E.
   Время 14:00, энергия 88, внизу экрана «+20 gold» и «Shift is over.».
4. E у стойки ещё раз → «The shift starts at 8:00 on workdays.», ничего не меняется.
5. Площадь → рынок, поговори со Златом (E). Вернись в комнату.
6. Кровать → E → «Go to sleep?» → Sleep.
   Внизу: «You go to sleep. Day 2, Tuesday. Game saved.» Стоишь у кровати, 8:00, энергия 100.
7. Закрой игру (крестик). F5 снова: кнопка «Continue (day 2)». Жми — день 2, золото 50, всё как было.
8. Кровать → «Not yet» → ничего не происходит.
9. Полночь: жми T до 24:00 → «It's midnight. You fall asleep.», день +1, сохранено.
10. Без сил: жми R, пока энергия не станет 0 → «You collapse from exhaustion.», утро в комнате, сохранено.
11. Полночь посреди диалога: T до 23:00, потом у Innkeeper пункт «Two hours pass» —
    сон начнётся только когда разговор закончится.
12. New Game при существующем сейве: начинается день 1 с 30 золота. Старый сейв перезапишется при первом сне.

# Где лежит сейв
Godot: Project → Open User Data Folder → save.json (обычный текст, можно открыть Блокнотом).
Чтобы «стереть» сейв — удали этот файл.

# Клавиши отладки
G +5 золота, R −10 энергии, T +1 час, A rein +3, W смена, S сразу спать (с сохранением).
На титульном экране и во время диалога не работают.

# Что поменялось в коде
- Новое: scripts/day_cycle.gd (autoload DayCycle) — все три конца дня (кровать, полночь, 0 энергии)
  → новый день, автосохранение, просыпаемся в комнате у точки bed.
- Новое: scenes/interactable.tscn + scripts/interactable.gd — предмет «подойди и нажми E».
  Либо играет диалог (Timeline), либо выполняет команду (Action) — те же команды, что в диалогах.
- Новое: scenes/title.tscn + scripts/title.gd — титульный экран-заглушка. Главная сцена теперь он.
- Новое: dialogues/bed/sleep.dtl — «Лечь спать?» с выбором.
- game_state.gd: save_game / load_game / read_save / new_game / delete_save, сигналы exhausted и notice,
  weekday_name(). advance_time останавливается на 0 энергии. Если упала без сил посреди смены — без оплаты.
- dialogue_bridge.gd: новая команда sleep, run_command() для предметов, goto не срабатывает, если день кончается.
- debug_hud.gd: сообщения внизу экрана (+20 gold, Game saved), конец дня переехал в DayCycle.
- room.tscn: кровать + точка bed. tavern_hall.tscn: стойка для смены.

# Что сохраняется
day, hour, gold, energy, affinity (rein/zlat/witch), flags. Локация не сохраняется — после загрузки всегда комната.
Имя и пол героя добавим в сейв, когда появится экран выбора.
