extends Area2D

@export var message_text: String = "Вы подобрали ключ!"

@onready var hint_label: Label = $HintLabel
@onready var message_label: Label = $CanvasLayer/MessageLabel
@onready var pickup_audio: AudioStreamPlayer2D = $PickupAudio

var player_in_range: bool = false
var is_collected: bool = false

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
	GameState.has_key = true

	if has_node("Sprite2D"):
		$Sprite2D.visible = false
	hint_label.visible = false

	if pickup_audio.stream != null:
		pickup_audio.play()

	message_label.text = message_text
	message_label.visible = true

	var wait_time: float = 2.0
	if pickup_audio.stream != null:
		wait_time = max(wait_time, pickup_audio.stream.get_length())
	await get_tree().create_timer(wait_time).timeout

	message_label.visible = false
	queue_free()
