extends CharacterBody2D

@export var normal_speed: float = 200
@export var dash_speed: float = 450.0 

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
@onready var path_timer: Timer = $PathTimer
@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D

var is_dashing: bool = false
var noise_target: Vector2 = Vector2.ZERO
var last_direction_name: String = "Down"

func _ready() -> void:
	add_to_group("sound_monsters")
	path_timer.timeout.connect(_on_path_timer_timeout)
	await get_tree().physics_frame
	update_target_position()

func _physics_process(delta: float) -> void:
	if is_dashing:
		if nav_agent.is_navigation_finished() or global_position.distance_to(noise_target) < 15.0:
			is_dashing = false 
			update_target_position()

	if nav_agent.is_navigation_finished():
		velocity = Vector2.ZERO
		anim_sprite.play("Idle_" + last_direction_name)
		return

	var current_speed: float = get_current_speed()

	var next_path_pos: Vector2 = nav_agent.get_next_path_position()
	var direction: Vector2 = global_position.direction_to(next_path_pos)
	
	velocity = direction * current_speed
	move_and_slide()
	
	update_animation(direction)

func get_current_speed() -> float:
	if is_dashing:
		return dash_speed
		
	var player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	if player != null:
		if player.velocity.length() < 5.0:
			return normal_speed * 0.5 
			
	return normal_speed

func update_animation(direction: Vector2) -> void:
	var prefix: String = "Dash_" if is_dashing else "Move_"
	
	if abs(direction.x) > abs(direction.y):
		last_direction_name = "Side"
		anim_sprite.flip_h = direction.x < 0
	else:
		anim_sprite.flip_h = false
		if direction.y > 0:
			last_direction_name = "Down"
		else:
			last_direction_name = "Up"
			
	anim_sprite.play(prefix + last_direction_name)

func hear_noise(noise_pos: Vector2) -> void:
	is_dashing = true
	noise_target = noise_pos
	nav_agent.target_position = noise_target

func _on_path_timer_timeout() -> void:
	if not is_dashing:
		update_target_position()

func update_target_position() -> void:
	var player = get_tree().get_first_node_in_group("player") as Node2D
	if player != null:
		nav_agent.target_position = player.global_position



func _on_hit_box_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var game_over_ui = get_tree().get_first_node_in_group("game_over") as CanvasLayer
		if game_over_ui != null:
			game_over_ui.visible = true
		body.queue_free()


func _on_flicker_zone_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.set_light_state("flicker")


func _on_flicker_zone_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.set_light_state("normal")


func _on_black_out_zone_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.set_light_state("off")


func _on_black_out_zone_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.set_light_state("flicker")
