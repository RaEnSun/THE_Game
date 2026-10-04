extends CharacterBody2D
# Герой. Ходит по стрелкам. Камера — дочерний узел Camera2D.

@export var speed: float = 80.0      # пикселей в секунду
const ISO_Y_SCALE: float = 0.5        # в изометрии по вертикали идём медленнее, чтобы не «ускоряться» на наклонной карте

func _physics_process(_delta: float) -> void:
	var direction: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = Vector2(direction.x, direction.y * ISO_Y_SCALE) * speed
	move_and_slide()
