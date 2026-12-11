extends Control
# Титульный экран-заглушка: Continue / New Game / Quit.
# Continue есть, только если есть автосохранение. Настоящее меню нарисуем на этапе 2.

@onready var continue_button: Button = $Center/Box/Continue
@onready var new_button: Button = $Center/Box/NewGame
@onready var quit_button: Button = $Center/Box/Quit

func _ready() -> void:
	SceneManager.current_location = ""   # мы не на локации: отладочная панель спрячется
	var save: Dictionary = GameState.read_save()
	if save.is_empty():
		continue_button.disabled = true
		continue_button.text = "Continue"
		new_button.grab_focus()
	else:
		continue_button.text = "Continue (day %d)" % int(save.get("day", 1))
		continue_button.grab_focus()
	continue_button.pressed.connect(_on_continue)
	new_button.pressed.connect(_on_new_game)
	quit_button.pressed.connect(func(): get_tree().quit())

func _on_continue() -> void:
	if GameState.load_game():
		SceneManager.go_to(DayCycle.WAKE_LOCATION, DayCycle.WAKE_SPAWN)
	else:
		continue_button.disabled = true
		continue_button.text = "Save is broken"

# Старый сейв не стираем сразу: он перезапишется при первом сне.
func _on_new_game() -> void:
	GameState.new_game()
	SceneManager.go_to(DayCycle.WAKE_LOCATION, DayCycle.WAKE_SPAWN)
