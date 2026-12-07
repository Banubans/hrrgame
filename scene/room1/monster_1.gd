extends CharacterBody2D

@export var max_speed: float = 250.0
@export var puddle_scene: PackedScene
@export var game_over_sound: AudioStreamPlayer

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
@onready var puddle_timer: Timer = $PuddleTimer
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	if not game_over_sound:
		game_over_sound = get_node_or_null("GameOverSound")
		
	anim.play("default")
	
	puddle_timer.wait_time = 3.0
	puddle_timer.timeout.connect(_on_puddle_timer_timeout)
	puddle_timer.start()
	
	# Подключаем сигнал для плавного обхода других агентов (если включен Avoidance)
	nav_agent.velocity_computed.connect(_on_velocity_computed)

func _physics_process(_delta: float) -> void:
	# 1. Ждем, пока сервер навигации синхронизирует карту при старте сцены
	if NavigationServer2D.map_get_iteration_id(nav_agent.get_navigation_map()) == 0:
		return

	var player = get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	
	nav_agent.target_position = player.global_position
	
	if nav_agent.is_navigation_finished():
		return

	var next_path_pos: Vector2 = nav_agent.get_next_path_position()
	var new_velocity: Vector2 = global_position.direction_to(next_path_pos) * max_speed
	
	# 2. Если в инспекторе NavigationAgent2D включен Avoidance, отдаем расчет ему
	if nav_agent.avoidance_enabled:
		nav_agent.set_velocity(new_velocity)
	else:
		_on_velocity_computed(new_velocity)

func _on_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity
	if abs(velocity.x) > 1.0:
		anim.flip_h = velocity.x > 0
	move_and_slide()

func _on_puddle_timer_timeout() -> void:
	if puddle_scene != null:
		var puddle = puddle_scene.instantiate()
		puddle.global_position = global_position
		get_tree().current_scene.add_child(puddle)

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		# Находим все звуки в группе "ambient" и выключаем их
		for sound in get_tree().get_nodes_in_group("ambient"):
			sound.stop()
			
		var game_over_ui = get_tree().get_first_node_in_group("game_over") as CanvasLayer
		if game_over_ui != null:
			game_over_ui.visible = true
			
		if game_over_sound and not game_over_sound.playing:
			game_over_sound.play()
			
		body.queue_free()
