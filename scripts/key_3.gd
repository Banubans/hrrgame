extends Area2D

var player_in_range: bool = false
var is_collected: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not is_collected:
		player_in_range = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false

func _process(_delta: float) -> void:
	if player_in_range and not is_collected and Input.is_action_just_pressed("interact"):
		collect_key()

func collect_key() -> void:
	is_collected = true
	GameState.has_key = true
	
	if has_node("Sprite2D"):
		$Sprite2D.visible = false
		
	queue_free()
