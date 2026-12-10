extends Node2D

func _ready() -> void:
	# Ждем один кадр, чтобы все дочерние SearchZone успели выполнить свой _ready()
	await get_tree().process_frame
	spawn_random_key()

func spawn_random_key() -> void:
	var zones = get_tree().get_nodes_in_group("search_zones")
	
	# Сбрасываем всё перед розыгрышем
	for z in zones:
		z.contains_key = false
		z.contains_fake_key = false
		
	# Перемешиваем список шкафов случайным образом
	zones.shuffle()
	
	if zones.size() > 0:
		zones[0].contains_key = true # В первый случайный шкаф кладем настоящий ключ
		
	if zones.size() > 1:
		zones[1].contains_fake_key = true # Во второй случайный шкаф кладем фейк
