extends Area2D

@export var slow_speed: float = 100.0 # Скорость игрока в луже (в 3 раза меньше стандартных 300)
@export var normal_speed: float = 300.0 # Обычная скорость игрока
@export var lifetime: float = 8.0 # Время жизни лужи в секундах

var player_inside: Node2D = null

func _ready() -> void:
	# Запускаем таймер удаления лужи
	await get_tree().create_timer(lifetime).timeout
	
	# Если игрок всё ещё стоит в луже в момент её исчезновения, возвращаем ему скорость
	if is_instance_valid(player_inside):
		player_inside.speed = normal_speed
		
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and "speed" in body:
		player_inside = body
		body.speed = slow_speed

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") and "speed" in body:
		body.speed = normal_speed
		player_inside = null
