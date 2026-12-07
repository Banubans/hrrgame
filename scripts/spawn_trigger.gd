extends Area2D

@export var monster: CharacterBody2D
@export var scare_ui: CanvasLayer
@export var text_duration: float = 2.5

var triggered: bool = false

func _on_body_entered(body: Node2D) -> void:
	if triggered:
		return
		
	if body.is_in_group("player"):
		triggered = true
		start_event()

func start_event() -> void:
	if scare_ui != null:
		scare_ui.visible = true
	
	await get_tree().create_timer(text_duration).timeout
	
	if scare_ui != null:
		scare_ui.visible = false
		
	if monster != null:
		monster.spawn()
	
	queue_free()
