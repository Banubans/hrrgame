extends Area2D

@export var message_text: String = "Вы подобрали ключ!"

@onready var hint_label: Label = $HintLabel
@onready var message_label: Label = $CanvasLayer/MessageLabel

var player_in_range: bool = false
var is_collected: bool = false # Защита, чтобы нельзя было нажать E дважды, пока висит текст

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	hint_label.visible = false
	message_label.visible = false

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not is_collected:
		player_in_range = true
		hint_label.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		hint_label.visible = false

func _process(_delta: float) -> void:
	if player_in_range and not is_collected and Input.is_action_just_pressed("interact"):
		collect_key()

func collect_key() -> void:
	is_collected = true
	GameState.has_key = true # Сохраняем ключ в ваш глобальный GameState
	
	# Прячем сам спрайт ключа и подсказку [E], но НЕ удаляем узел сразу!
	if has_node("Sprite2D"):
		$Sprite2D.visible = false
	hint_label.visible = false
	
	# Показываем надпись на экране
	message_label.text = message_text
	message_label.visible = true
	
	# Ждём 2 секунды, пока игрок прочитает текст
	await get_tree().create_timer(2.0).timeout
	
	# Теперь текст можно скрыть, а сам ключ окончательно удалить со сцены
	message_label.visible = false
	queue_free()
