extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
@onready var catch_audio: AudioStreamPlayer = get_node_or_null("CatchAudio")
@onready var scream_audio: AudioStreamPlayer = get_node_or_null("ScreamAudio")
@onready var growl_audio: AudioStreamPlayer = get_node_or_null("GrowlAudio")

@export var max_speed: float = 80.0
@export var spawn_points_container: Node2D
@export var phantom_points_container: Node2D

# --- Способность: Фальшивые фантомы ---
@export_group("Ability: Phantoms")
@export var phantom_speed: float = 250.0
@export var phantom_count: int = 2
@export var phantom_cooldown: float = 7.0
@export var phantom_lifetime: float = 8.0

# --- Способность: Крик ужаса ---
@export_group("Ability: Terror Scream")
@export var scream_range: float = 180.0
@export var scream_cooldown: float = 7.0
@export var scream_sound_lead: float = 1.0
@export var slow_duration: float = 2.0
@export var slow_multiplier: float = 0.5
@export var invert_duration: float = 2.0

# --- Рык по дистанции ---
@export_group("Audio: Growl")
@export var growl_sounds: Array[AudioStream] = []
@export var growl_range: float = 280.0
@export var growl_stop_margin: float = 30.0

var is_spawned: bool = false
var is_growling: bool = false
var last_growl_index: int = -1
var phantom_timer: float = 2.5
var scream_timer: float = 2.0
var active_phantoms: Array[Area2D] = []
var last_dir: String = "down"

var default_layer: int
var default_mask: int

func _ready() -> void:
	default_layer = collision_layer
	default_mask = collision_mask

	if nav_agent != null:
		nav_agent.velocity_computed.connect(_on_velocity_computed)

	if growl_audio != null:
		growl_audio.finished.connect(_on_growl_finished)

	hide_monster()

func hide_monster() -> void:
	visible = false
	is_spawned = false
	velocity = Vector2.ZERO
	modulate = Color.WHITE
	set_physics_process(false)
	collision_layer = 0
	collision_mask = 0
	clear_phantoms()
	if scream_audio != null:
		scream_audio.stop()
	stop_growl()
	if anim != null:
		anim.stop()

func spawn() -> void:
	teleport_to_random_point()

	visible = true
	is_spawned = true
	phantom_timer = 2.5
	scream_timer = 2.0
	last_dir = "down"
	modulate = Color.WHITE

	if anim != null and anim.sprite_frames != null and anim.sprite_frames.has_animation("Idle_down"):
		anim.play("Idle_down")

	set_physics_process(true)
	collision_layer = default_layer
	collision_mask = default_mask

	if has_node("Hitbox"):
		for body in $Hitbox.get_overlapping_bodies():
			_on_hitbox_body_entered(body)

func teleport_to_random_point() -> void:
	if spawn_points_container == null:
		return
	var points = spawn_points_container.get_children()
	if points.size() > 0:
		var random_marker = points.pick_random() as Node2D
		global_position = random_marker.global_position

func _physics_process(delta: float) -> void:
	if not is_spawned:
		return

	if nav_agent != null and NavigationServer2D.map_get_iteration_id(nav_agent.get_navigation_map()) == 0:
		return

	var player = get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		stop_growl()
		return

	update_phantoms(delta, player.global_position)

	phantom_timer -= delta
	if phantom_timer <= 0.0:
		spawn_phantoms()
		phantom_timer = phantom_cooldown

	var distance = global_position.distance_to(player.global_position)
	update_growl(distance)

	scream_timer -= delta
	if scream_timer <= 0.0 and distance <= scream_range:
		trigger_scream(player)
		scream_timer = scream_cooldown + scream_sound_lead

	if nav_agent != null:
		nav_agent.target_position = player.global_position

		if nav_agent.is_navigation_finished() or distance < 10.0:
			_on_velocity_computed(Vector2.ZERO)
			return

		var next_path_pos: Vector2 = nav_agent.get_next_path_position()
		var new_velocity: Vector2 = global_position.direction_to(next_path_pos) * max_speed

		if nav_agent.avoidance_enabled:
			nav_agent.set_velocity(new_velocity)
		else:
			_on_velocity_computed(new_velocity)

func update_growl(distance: float) -> void:
	if not is_growling and distance <= growl_range:
		is_growling = true
		if growl_audio != null and not growl_audio.playing:
			play_random_growl()
	elif is_growling and distance > growl_range + growl_stop_margin:
		is_growling = false

func play_random_growl() -> void:
	if growl_audio == null:
		return

	var valid_indices: Array[int] = []
	for i in range(growl_sounds.size()):
		if growl_sounds[i] != null:
			valid_indices.append(i)

	if valid_indices.is_empty():
		return

	if valid_indices.size() > 1 and last_growl_index in valid_indices:
		valid_indices.erase(last_growl_index)

	var chosen_index: int = valid_indices.pick_random()
	last_growl_index = chosen_index
	growl_audio.stream = growl_sounds[chosen_index]
	growl_audio.pitch_scale = randf_range(0.95, 1.05)
	growl_audio.play()

func _on_growl_finished() -> void:
	if is_spawned and is_growling:
		play_random_growl()

func stop_growl() -> void:
	is_growling = false
	if growl_audio != null:
		growl_audio.stop()

func _on_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity
	move_and_slide()
	update_animation()

func update_animation() -> void:
	if anim == null or anim.sprite_frames == null:
		return

	var target_anim: String = "Idle_down"

	if velocity.length() > 0.1:
		if abs(velocity.x) > abs(velocity.y):
			last_dir = "side"
			anim.flip_h = velocity.x < 0
			target_anim = "Side"
		else:
			anim.flip_h = false
			if velocity.y > 0:
				last_dir = "down"
				target_anim = "Idle_down"
			else:
				last_dir = "up"
				target_anim = "Idle_up"
	else:
		match last_dir:
			"side":
				target_anim = "Idle_side"
			"up":
				target_anim = "Idle_up"
			_:
				target_anim = "Idle_down"

	if anim.sprite_frames.has_animation(target_anim):
		if anim.animation != target_anim or not anim.is_playing():
			anim.play(target_anim)

func update_phantoms(delta: float, target_pos: Vector2) -> void:
	for i in range(active_phantoms.size() - 1, -1, -1):
		var p = active_phantoms[i]
		if not is_instance_valid(p):
			active_phantoms.remove_at(i)
			continue
		var dir = p.global_position.direction_to(target_pos)
		p.global_position += dir * phantom_speed * delta

		var p_anim = p.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if p_anim != null and p_anim.sprite_frames != null:
			var p_target = "Idle_down"
			if abs(dir.x) > abs(dir.y):
				p_anim.flip_h = dir.x < 0
				p_target = "Side"
			else:
				p_anim.flip_h = false
				p_target = "Idle_down" if dir.y > 0 else "Idle_up"

			if p_anim.sprite_frames.has_animation(p_target):
				if p_anim.animation != p_target or not p_anim.is_playing():
					p_anim.play(p_target)

func spawn_phantoms() -> void:
	var container = phantom_points_container if phantom_points_container != null else spawn_points_container
	if container == null:
		return

	clear_phantoms()
	var points = container.get_children().duplicate()
	points.shuffle()

	var spawned_now = 0
	for point in points:
		if spawned_now >= phantom_count:
			break
		if point.global_position.distance_to(global_position) < 50.0:
			continue

		var phantom = create_phantom_node(point.global_position)
		get_parent().add_child(phantom)
		active_phantoms.append(phantom)
		spawned_now += 1

func create_phantom_node(pos: Vector2) -> Area2D:
	var phantom = Area2D.new()
	phantom.global_position = pos
	phantom.scale = global_scale
	phantom.z_index = z_index
	phantom.modulate = Color(0.6, 0.8, 1.0, 0.7)

	for node in find_children("*", "Sprite2D", true, false) + find_children("*", "AnimatedSprite2D", true, false):
		var copy = node.duplicate()
		copy.name = node.name
		phantom.add_child(copy)
		if copy is AnimatedSprite2D and copy.sprite_frames != null:
			if copy.sprite_frames.has_animation("Idle_down"):
				copy.play("Idle_down")

	var col = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 20.0
	col.shape = shape
	phantom.add_child(col)

	phantom.body_entered.connect(func(body: Node2D):
		if body.is_in_group("player") and is_instance_valid(phantom):
			phantom.queue_free()
	)

	get_tree().create_timer(phantom_lifetime).timeout.connect(func():
		if is_instance_valid(phantom):
			phantom.queue_free()
	)
	return phantom

func clear_phantoms() -> void:
	for p in active_phantoms:
		if is_instance_valid(p):
			p.queue_free()
	active_phantoms.clear()

func trigger_scream(player: Node2D) -> void:
	if scream_audio != null and scream_audio.stream != null:
		scream_audio.pitch_scale = randf_range(0.94, 1.06)
		scream_audio.play()

	if scream_sound_lead > 0.0:
		await get_tree().create_timer(scream_sound_lead).timeout

	if not is_spawned or not is_instance_valid(player):
		return

	var tween = create_tween()
	tween.tween_property(self, "modulate", Color(2.0, 0.3, 0.3), 0.15)
	tween.tween_property(self, "modulate", Color.WHITE, 0.3)

	if player.has_method("apply_fear_slow"):
		player.apply_fear_slow(slow_multiplier, slow_duration)

	if player.has_method("apply_invert_controls"):
		player.apply_invert_controls(invert_duration)

func _on_hitbox_body_entered(body: Node2D) -> void:
	if not is_spawned:
		return

	if body.is_in_group("player"):
		is_spawned = false
		set_physics_process(false)
		clear_phantoms()

		if scream_audio != null:
			scream_audio.stop()
		stop_growl()

		if catch_audio != null and catch_audio.stream != null:
			catch_audio.play()

		var game_over_ui = get_tree().get_first_node_in_group("game_over") as CanvasLayer
		if game_over_ui != null:
			game_over_ui.visible = true

		body.queue_free()
