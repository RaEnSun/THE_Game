extends CharacterBody2D
# Этот скрипт управляет узлом CharacterBody2D (нашим героем).

@export var speed: float = 80.0  # скорость, пикселей в секунду; видна в Inspector

# Вызывается Godot ~60 раз в секунду. delta — секунды с прошлого вызова.
func _physics_process(delta: float) -> void:
 # Стрелки → вектор направления. ui_left и т.д. уже настроены в Godot.
 var direction: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
 # velocity — встроенная переменная: куда и как быстро двигаться.
 velocity = direction * speed
 # Двигаемся с учётом столкновений.
 move_and_slide()
