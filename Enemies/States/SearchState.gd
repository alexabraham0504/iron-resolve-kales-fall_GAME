## SearchState.gd
## Enemy sweeps the area looking for the player

extends EnemyState
class_name SearchState

func enter(enemy) -> void:
	enemy.state_time = 0.0
	enemy.search_timer = enemy.search_duration
	enemy.current_speed = enemy.patrol_speed * 0.9
	enemy.play_animation("search")
	enemy.start_search_scan()

func update(enemy, delta: float) -> void:
	enemy.perform_search_scan(delta)
	enemy.search_timer -= delta
	
	if enemy.detection_level >= enemy.detection_threshold:
		enemy.change_state("attack")
		return
	
	if enemy.search_timer <= 0.0:
		enemy.detection_level = 0.0
		enemy.change_state("idle")

