extends CharacterBody2D

@export var max_speed: float = 80.0
@export var spawn_points_container: Node2D         # Точки для настоящего монстра
@export var phantom_points_container: Node2D       # Отдельные точки для фантомов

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
@export var slow_duration: float = 2.0
@export var slow_multiplier: float = 0.5

var is_spawned: bool = false
var phantom_timer: float = 2.5
var scream_timer: float = 2.0
var active_phantoms: Array[Area2D] = []

var default_layer: int
var default_mask: int

func _ready() -> void:
	default_layer = collision_layer
	default_mask = collision_mask
	hide_monster()

func hide_monster() -> void:
	visible = false
	is_spawned = false
	modulate = Color.WHITE
	set_physics_process(false)
	collision_layer = 0
	collision_mask = 0
	clear_phantoms()

func spawn() -> void:
	teleport_to_random_point()
	
	visible = true
	is_spawned = true
	phantom_timer = 2.5
	scream_timer = 2.0
	modulate = Color.WHITE
	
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
		
	var player = get_tree().get_first_node_in_group("player") as Node2D
	if player != null:
		update_phantoms(delta, player.global_position)
		
		phantom_timer -= delta
		if phantom_timer <= 0.0:
			spawn_phantoms()
			phantom_timer = phantom_cooldown
			
		scream_timer -= delta
		var distance = global_position.distance_to(player.global_position)
		if scream_timer <= 0.0 and distance <= scream_range:
			trigger_scream(player)
			scream_timer = scream_cooldown
			
		if distance < 10.0:
			velocity = Vector2.ZERO
		else:
			var direction = (player.global_position - global_position).normalized()
			velocity = max_speed * direction
		move_and_slide()

func update_phantoms(delta: float, target_pos: Vector2) -> void:
	for i in range(active_phantoms.size() - 1, -1, -1):
		var p = active_phantoms[i]
		if not is_instance_valid(p):
			active_phantoms.remove_at(i)
			continue
		var dir = (target_pos - p.global_position).normalized()
		p.global_position += dir * phantom_speed * delta

func spawn_phantoms() -> void:
	# Используем отдельную папку для фантомов (или основную, если вторая не задана)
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
		phantom.add_child(copy)
		if copy is AnimatedSprite2D:
			copy.play()
			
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
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color(2.0, 0.3, 0.3), 0.15)
	tween.tween_property(self, "modulate", Color.WHITE, 0.3)
	
	if player.has_method("apply_fear_slow"):
		player.apply_fear_slow(slow_multiplier, slow_duration)

func _on_hitbox_body_entered(body: Node2D) -> void:
	if not is_spawned:
		return
		
	if body.is_in_group("player"):
		clear_phantoms()
		var game_over_ui = get_tree().get_first_node_in_group("game_over") as CanvasLayer
		if game_over_ui != null:
			game_over_ui.visible = true
		
		body.queue_free()
