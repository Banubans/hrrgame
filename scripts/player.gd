extends CharacterBody2D

enum {
	DOWN,
	UP,
	LEFT,
	RIGHT
}

@onready var anim = $AnimatedSprite2D
var speed = 300
var idle_dir = DOWN
var speed_multiplier: float = 1.0
var is_confused: bool = false # Флаг инверсии управления

func _physics_process(delta: float) -> void:
	# Определяем, какие кнопки отвечают за направления прямо сейчас
	var up_action = "down" if is_confused else "up"
	var down_action = "up" if is_confused else "down"
	var left_action = "right" if is_confused else "left"
	var right_action = "left" if is_confused else "right"

	if Input.is_action_pressed(up_action):
		up_move()
	elif Input.is_action_pressed(down_action):
		down_move()
	elif Input.is_action_pressed(left_action):
		left_move()
	elif Input.is_action_pressed(right_action):
		right_move()
	else:
		idle()
	move_and_slide()

func up_move():
	anim.play("Up")
	velocity.x = 0
	velocity.y = -speed * speed_multiplier
	idle_dir = UP
	
func down_move():
	anim.play("Down")
	velocity.x = 0
	velocity.y = speed * speed_multiplier
	idle_dir = DOWN
	
func left_move():
	anim.flip_h = true
	anim.play("Front")
	velocity.x = -speed * speed_multiplier
	velocity.y = 0
	idle_dir = LEFT
	
func right_move():
	anim.flip_h = false
	anim.play("Front")
	velocity.x = speed * speed_multiplier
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

func apply_fear_slow(multiplier: float, duration: float) -> void:
	speed_multiplier = multiplier
	is_confused = true # Включаем инверсию управления
	modulate = Color(0.6, 0.6, 1.0)
	
	await get_tree().create_timer(duration).timeout
	
	if is_instance_valid(self):
		speed_multiplier = 1.0
		is_confused = false # Возвращаем обычное управление
		modulate = Color.WHITE
