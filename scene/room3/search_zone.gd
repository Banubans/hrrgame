extends Area2D

@export var contains_key: bool = false
@export var contains_fake_key: bool = false # Новое свойство для фейка
@export var prompt_text: String = "[E] Обыскать"

@onready var hint_label: Label = get_node_or_null("HintLabel")

var player_ref: Node2D = null
var is_looted: bool = false

func _ready() -> void:
	add_to_group("search_zones")
	if hint_label:
		hint_label.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _unhandled_input(event: InputEvent) -> void:
	if player_ref != null and event.is_action_pressed("interact"):
		interact()

func interact() -> void:
	if is_looted:
		set_hint("Пусто")
		return
		
	is_looted = true
	if contains_key:
		set_hint("Вы нашли ключ!")
		GameState.has_key = true
	elif contains_fake_key:
		set_hint("Вы нашли ключ!") # Пишем то же самое, чтобы обмануть игрока
		GameState.has_fake_key = true
	else:
		set_hint("Ничего нет")

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_ref = body
		set_hint("Пусто" if is_looted else prompt_text)
		if hint_label:
			hint_label.show()

func _on_body_exited(body: Node2D) -> void:
	if body == player_ref:
		player_ref = null
		if hint_label:
			hint_label.hide()

func set_hint(new_text: String) -> void:
	if hint_label:
		hint_label.text = new_text
