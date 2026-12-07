extends CharacterBody2D

var max_speed = 150

func _ready():
	pass

func _process(delta):
	var derection = get_derection_to_player()
	velocity = max_speed * derection
	move_and_slide()

func get_derection_to_player():
	var player = get_tree().get_first_node_in_group("player") as Node2D
	if player != null:
		return (player.global_position - global_position).normalized()
	return Vector2.ZERO


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var game_over_ui = get_tree().get_first_node_in_group("game_over") as CanvasLayer
		if game_over_ui != null:
			game_over_ui.visible = true
		
		body.queue_free()
