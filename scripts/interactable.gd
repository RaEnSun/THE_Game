extends Area2D
# Предмет на локации: кровать, стойка для смены и т.п. Герой подходит, жмёт E.
# Либо играет диалог (timeline, например «Лечь спать?» с выбором),
# либо сразу выполняет команду (action) — те же команды, что в диалогах: work, sleep, gold:5, goto:square...

@export var display_name: String = "Bed"
@export var prompt_text: String = "[E] Use"
@export_file("*.dtl") var timeline: String = ""   # если задан — играем его
@export var action: String = ""                   # иначе выполняем эту команду
@export var color: Color = Color(0.6, 0.6, 0.9, 1)   # цвет прямоугольника-заглушки
@export var size: Vector2 = Vector2(24, 16)

@onready var prompt: Label = $Prompt

var _player_near: bool = false

func _ready() -> void:
	$Visual.color = color
	$Visual.size = size
	$Visual.position = -size / 2
	$NameLabel.text = display_name
	# Временная рамка вокруг прямоугольника-заглушки, чтобы предмет читался на полу.
	var frame: ReferenceRect = ReferenceRect.new()
	frame.editor_only = false
	frame.border_color = color.darkened(0.6)
	frame.border_width = 1.0
	frame.position = -size / 2
	frame.size = size
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	prompt.text = prompt_text
	prompt.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	DialogueBridge.dialogue_started.connect(_update_prompt)
	DialogueBridge.dialogue_finished.connect(_update_prompt)

func _unhandled_input(event: InputEvent) -> void:
	if not _player_near or not event.is_action_pressed("interact"):
		return
	if not DialogueBridge.can_talk() or DayCycle.is_ending_day:
		return
	get_viewport().set_input_as_handled()
	if timeline != "":
		DialogueBridge.start(timeline)
	elif action != "":
		DialogueBridge.run_command(action)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_near = true
		_update_prompt()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_near = false
		_update_prompt()

func _update_prompt() -> void:
	prompt.visible = _player_near and not DialogueBridge.is_active
