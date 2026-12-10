extends CharacterBody2D

enum {
	DOWN,
	UP,
	LEFT,
	RIGHT
}

@onready var anim = $AnimatedSprite2D
var speed: float = 300.0
var idle_dir = DOWN
@onready var flashlight: PointLight2D = $PointLight2D
var light_state: String = "normal"
var normal_energy: float = 1.0
var has_key: bool = false

# Переменные для эффектов от монстра
var invert_timer: float = 0.0
var slow_timer: float = 0.0
var current_speed_multiplier: float = 1.0

func _physics_process(delta: float) -> void:
	# Обновляем таймер инверсии
	if invert_timer > 0.0:
		invert_timer -= delta

	# Обновляем таймер замедления
	if slow_timer > 0.0:
		slow_timer -= delta
		if slow_timer <= 0.0:
			current_speed_multiplier = 1.0

	var up = Input.is_action_pressed("up")
	var down = Input.is_action_pressed("down")
	var left = Input.is_action_pressed("left")
	var right = Input.is_action_pressed("right")

	# Если активна инверсия — меняем кнопки местами
	if invert_timer > 0.0:
		var temp_up = up
		up = down
		down = temp_up

		var temp_left = left
		left = right
		right = temp_left

	if up:
		up_move()
	elif down:
		down_move()
	elif left:
		left_move()
	elif right:
		right_move()
	else:
		idle()
		
	move_and_slide()
	update_flashlight()

func apply_invert_controls(duration: float) -> void:
	invert_timer = duration

func apply_fear_slow(multiplier: float, duration: float) -> void:
	current_speed_multiplier = multiplier
	slow_timer = duration

func up_move():
	anim.play("Up")
	velocity.x = 0
	velocity.y = -speed * current_speed_multiplier
	idle_dir = UP
	
func down_move():
	anim.play("Down")
	velocity.x = 0
	velocity.y = speed * current_speed_multiplier
	idle_dir = DOWN
	
func left_move():
	anim.flip_h = true
	anim.play("Front")
	velocity.x = -speed * current_speed_multiplier
	velocity.y = 0
	idle_dir = LEFT
	
func right_move():
	anim.flip_h = false
	anim.play("Front")
	velocity.x = speed * current_speed_multiplier
	velocity.y = 0
	idle_dir = RIGHT

func idle():
	velocity.x = 0
	velocity.y = 0
	if velocity.x == 0 and velocity.y == 0:
		match idle_dir:
			DOWN:
				anim.play("Idle_down")
			UP:
				anim.play("Idle_up")
			LEFT:
				anim.flip_h = false
				anim.play("Idle_front")
			RIGHT:
				anim.flip_h = true
				anim.play("Idle_front")

func update_flashlight() -> void:
	match light_state:
		"normal":
			flashlight.energy = normal_energy
		"flicker":
			if randf() > 0.7:
				flashlight.energy = randf_range(0.0, normal_energy * 0.4)
			else:
				flashlight.energy = normal_energy
		"off":
			flashlight.energy = 0.0

func set_light_state(new_state: String) -> void:
	light_state = new_state
