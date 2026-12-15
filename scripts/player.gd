extends CharacterBody2D
# Герой. Ходит по стрелкам. Камера — дочерний узел Camera2D.

@export var speed: float = 80.0      # пикселей в секунду
const ISO_Y_SCALE: float = 1        # в изометрии по вертикали идём медленнее, чтобы не «ускоряться» на наклонной карте

func _ready() -> void:
	# Пока нет спрайта героя: прячем серую заглушку и рисуем фигурку.
	if $Sprite2D.texture is PlaceholderTexture2D:
		$Sprite2D.hide()
		var fig: Node2D = preload("res://scripts/figure_drawer.gd").new()
		fig.body_color = Color(0.82, 0.38, 0.27)
		fig.hair_color = Color(0.36, 0.22, 0.14)
		add_child(fig)

func _physics_process(_delta: float) -> void:
	if DialogueBridge.is_active or SceneManager.is_changing or get_tree().paused:   # во время диалога и перехода стоим
		velocity = Vector2.ZERO
		return
	var direction: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = Vector2(direction.x, direction.y * ISO_Y_SCALE) * speed
	move_and_slide()
