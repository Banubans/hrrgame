extends Area2D

@export var message_text: String = "Не то..."
@export var has_key: bool = false 

@onready var hint_label: Label = $HintLabel
@onready var message_label: Label = $CanvasLayer/MessageLabel

var player_in_range: bool = false

func _ready() -> void:
	hint_label.visible = false
	message_label.visible = false

func _process(_delta: float) -> void:
	if player_in_range and Input.is_action_just_pressed("interact"):
		show_message()

func show_message() -> void:
	message_label.text = message_text
	message_label.visible = true
	
	if has_key:
		message_text = "Здесь уже пусто."
	await get_tree().create_timer(2.0).timeout
	message_label.visible = false

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		hint_label.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		hint_label.visible = false
		message_label.visible = false
