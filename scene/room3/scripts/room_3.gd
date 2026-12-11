extends Node2D

@onready var key_found_audio: AudioStreamPlayer = $KeyFoundAudio
@onready var fail_audio: AudioStreamPlayer = $FailAudio

func _ready() -> void:
	add_to_group("key_spawner")
	await get_tree().process_frame
	spawn_random_key()

func spawn_random_key() -> void:
	var zones = get_tree().get_nodes_in_group("search_zones")

	for z in zones:
		z.contains_key = false
		z.contains_fake_key = false

	zones.shuffle()

	if zones.size() > 0:
		zones[0].contains_key = true

	if zones.size() > 1:
		zones[1].contains_fake_key = true

func play_key_found() -> void:
	if key_found_audio.stream != null:
		key_found_audio.play()

func play_fail() -> void:
	if fail_audio.stream != null:
		fail_audio.pitch_scale = randf_range(0.95, 1.05)
		fail_audio.play()
