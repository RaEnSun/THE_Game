extends StaticBody2D
# NPC на локации. Герой подходит, жмёт E — начинается диалог.
# npc_id — id персонажа (rein, zlat, witch, nt_innkeeper...). По нему ищется папка dialogues/<npc_id>/.

@export var npc_id: String = "npc"
@export var display_name: String = ""        # подпись над головой (пока заглушка)
@export var color: Color = Color(0.8, 0.8, 0.8, 1)   # цвет квадрата-заглушки, пока нет спрайта
@export_file("*.dtl") var timeline_override: String = ""   # если задан — всегда играть этот таймлайн

@onready var talk_zone: Area2D = $TalkZone
@onready var prompt: Label = $Prompt

var _player_near: bool = false

func _ready() -> void:
	$Visual.color = color
	# Пока нет спрайта: вместо квадрата рисуем фигурку того же цвета.
	$Visual.hide()
	var fig: Node2D = preload("res://scripts/figure_drawer.gd").new()
	fig.body_color = color
	fig.hair_color = color.darkened(0.45)
	add_child(fig)
	$NameLabel.text = display_name if display_name != "" else npc_id
	prompt.hide()
	talk_zone.body_entered.connect(_on_body_entered)
	talk_zone.body_exited.connect(_on_body_exited)
	DialogueBridge.dialogue_started.connect(_update_prompt)
	DialogueBridge.dialogue_finished.connect(_update_prompt)

func _unhandled_input(event: InputEvent) -> void:
	if _player_near and event.is_action_pressed("interact") and DialogueBridge.can_talk() and not DayCycle.is_ending_day:
		get_viewport().set_input_as_handled()
		DialogueBridge.talk(npc_id, timeline_override)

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
