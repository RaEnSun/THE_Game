extends Control
# Титульный экран: Continue / New Game / Quit.
# Continue есть, только если есть автосохранение. Настоящий арт меню нарисуем позже.

@onready var continue_button: Button = $Center/Box/Continue
@onready var new_button: Button = $Center/Box/NewGame
@onready var quit_button: Button = $Center/Box/Quit

func _ready() -> void:
	SceneManager.current_location = ""   # мы не на локации: HUD и отладочная панель спрячутся
	_add_embers()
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

# Искры очага, летящие снизу вверх. Временное украшение до арта меню.
func _add_embers() -> void:
	var glow: ColorRect = ColorRect.new()
	glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(0.55, 0.22, 0.08, 0.0))
	grad.set_color(1, Color(0.75, 0.32, 0.1, 0.45))
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0.5, 0.0)
	tex.fill_to = Vector2(0.5, 1.0)
	var rect: TextureRect = TextureRect.new()
	rect.texture = tex
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)
	move_child(rect, 1)
	var p: CPUParticles2D = CPUParticles2D.new()
	p.amount = 40
	p.lifetime = 6.0
	p.preprocess = 6.0
	p.position = Vector2(320, 370)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(330, 4)
	p.direction = Vector2(0, -1)
	p.spread = 15.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 15.0
	p.initial_velocity_max = 40.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.0
	p.color = Color(1.0, 0.65, 0.3, 0.9)
	var fade: Gradient = Gradient.new()
	fade.set_color(0, Color(1, 0.8, 0.4, 1))
	fade.set_color(1, Color(1, 0.4, 0.1, 0))
	p.color_ramp = fade
	add_child(p)
	move_child(p, 2)
