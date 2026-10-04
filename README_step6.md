# Шаг 6 — локации и двери. Как установить

1. Закрой Godot.
2. Распакуй архив в C:\Projects\THE_Game с заменой файлов.
   Появятся: scenes/locations/*.tscn (8 локаций), scenes/door.tscn,
   scenes/debug_hud.tscn, обновлённый scenes/player.tscn,
   scripts/scene_manager.gd, door.gd, location.gd, debug_hud.gd, player.gd, game_state.gd.
3. Удали из проекта scenes/main.tscn и scripts/main.gd — их заменил debug_hud.
4. Открой Godot. Project → Project Settings → Globals (Autoload):
   - Select Script/Scene → scripts/scene_manager.gd. Имя должно быть SceneManager.
   - Select Script/Scene → scenes/debug_hud.tscn. Имя должно быть DebugHud.
   Порядок сверху вниз: GameState, SceneManager, DebugHud (стрелки справа).
5. Project Settings → Application → Run → Main Scene → scenes/locations/room.tscn.
6. F5.

# Что проверить
- Стартуешь в комнате (коричневая). Внизу жёлтый квадрат с подписью tavern_hall — это дверь.
- Войди в неё: зал таверны, появилась у нижней двери. Сверху слева дверь обратно в комнату.
- Зал → площадь (большая, камера едет за героем и не выезжает за край).
- Площадь → рынок (справа), → коридор (снизу). Коридор → пригород, лес, дорога к пещере.
- Из каждой локации можно вернуться тем же путём. Панель слева вверху показывает id локации.
- T до полуночи: герой просыпается в комнате.
- В стены по краям упираешься.

# Где что крутить
- Новая локация: сцена в scenes/locations + строка в scripts/scene_manager.gd (LOCATIONS).
- Положение двери: открой локацию, выдели узел в Doors, двигай. В Inspector у двери: Target Location и Target Spawn.
- Точки появления: узлы в Spawns. Имя точки = Target Spawn у двери, которая сюда ведёт.
- Размер локации: Background → Size. Стены и камера подстраиваются под него (стены — вручную, 4 узла в Walls).
- Когда придёт арт: Background заменим на два Sprite2D (ground и over), всё остальное не меняется.
