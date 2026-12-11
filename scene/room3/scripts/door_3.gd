extends Area2D

@export var move_offset = Vector2(0, -64)
@export var anim_time = 0.5
@export_file("*.tscn") var next_level_path: String

@export_group("Audio")
@export var open_sfx: AudioStream
@export var locked_sfx: AudioStream
@export var fake_key_sfx: AudioStream

var is_open = false
var start_pos: Vector2
var player_in_range = false
var is_showing_message = false

@onready var sprite = $DoorSprite
@onready var block_shape = $DoorBlock/BlockShape
@onready var message_label = $MessageLabel
@onready var door_audio = $DoorAudio

func _ready():
	start_pos = sprite.position
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.is_in_group("player"):
		player_in_range = true

func _on_body_exited(body):
	if body.is_in_group("player"):
		player_in_range = false

func _process(_delta):
	if player_in_range and not is_open and Input.is_action_just_pressed("interact") and not is_showing_message:
		try_open_door()

func play_sfx(stream: AudioStream, base_pitch: float = 1.0):
	if stream == null:
		return
	door_audio.stream = stream
	door_audio.pitch_scale = base_pitch * randf_range(0.96, 1.04)
	door_audio.play()

func try_open_door():
	if GameState.has_key:
		open_door()
		var wait_time = anim_time
		if open_sfx != null:
			wait_time = max(anim_time, open_sfx.get_length())
		await get_tree().create_timer(wait_time).timeout
		if next_level_path != "":
			GameState.has_key = false
			GameState.has_fake_key = false
			get_tree().change_scene_to_file(next_level_path)
	elif GameState.has_fake_key:
		GameState.has_fake_key = false
		play_sfx(fake_key_sfx, 0.85)
		show_message("Ключ не подходит к замку...")
	else:
		play_sfx(locked_sfx, 1.0)
		show_message("Дверь заперта, нужен ключ")

func show_message(text_to_show: String):
	is_showing_message = true
	message_label.text = text_to_show
	message_label.modulate.a = 0.0

	var tween = create_tween()
	tween.tween_property(message_label, "modulate:a", 1.0, 0.2)
	tween.tween_interval(1.5)
	tween.tween_property(message_label, "modulate:a", 0.0, 0.5)

	await tween.finished
	is_showing_message = false

func open_door():
	is_open = true
	block_shape.set_deferred("disabled", true)
	message_label.modulate.a = 0
	play_sfx(open_sfx)

	var tween = create_tween().set_parallel(true)
	tween.tween_property(sprite, "position", start_pos + move_offset, anim_time)
	tween.tween_property(sprite, "modulate:a", 0.0, anim_time)
