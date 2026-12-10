extends Area2D

@export_multiline var message_text: String = "Система взломана!"
@export var hack_duration: float = 5.0

@onready var label: Label = $Label
@onready var progress_bar: ProgressBar = $ProgressBar
@onready var hack_loop_sound: AudioStreamPlayer2D = $HackLoopSound
@onready var hack_success_sound: AudioStreamPlayer2D = $HackSuccessSound

var player_in_range: bool = false
var current_hack_time: float = 0.0
var is_hacked: bool = false

func _ready() -> void:
	label.text = message_text
	label.visible = false
	
	progress_bar.max_value = hack_duration
	progress_bar.value = 0.0
	progress_bar.visible = false
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(delta: float) -> void:
	if is_hacked or not player_in_range:
		return

	if Input.is_action_pressed("interact"):
		progress_bar.visible = true
		current_hack_time += delta
		progress_bar.value = current_hack_time
		
		# Запускаем звук процесса, если он ещё не играет
		if not hack_loop_sound.playing:
			hack_loop_sound.play()
			
		# Опционально: слегка повышаем тон звука по мере заполнения шкалы
		hack_loop_sound.pitch_scale = lerp(0.9, 1.3, current_hack_time / hack_duration)
		
		if current_hack_time >= hack_duration:
			_complete_hack()
	else:
		if current_hack_time > 0.0:
			_reset_hack()

func _complete_hack() -> void:
	is_hacked = true
	progress_bar.visible = false
	label.visible = true
	
	# Останавливаем звук процесса и включаем звук успеха
	hack_loop_sound.stop()
	hack_success_sound.play()

func _reset_hack() -> void:
	current_hack_time = 0.0
	progress_bar.value = 0.0
	progress_bar.visible = false
	
	# Останавливаем звук, если взлом прерван
	if hack_loop_sound.playing:
		hack_loop_sound.stop()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		if is_hacked:
			label.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		label.visible = false
		
		if not is_hacked:
			_reset_hack()
