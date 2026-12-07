extends Control

func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/room_3.tscn")

func _on_quit_button_pressed() -> void:
	get_tree().quit()
