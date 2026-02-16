## SuspiciousState.gd
## Enemy moves to last known player position and escalates alertness

extends EnemyState
class_name SuspiciousState

func enter(enemy) -> void:
	enemy.state_time = 0.0
	enemy.suspicion_timer = enemy.suspicion_duration
	enemy.current_speed = enemy.patrol_speed * 1.15
	enemy.play_animation("alert")
	if enemy.last_known_position != Vector3.ZERO:
		enemy.set_destination(enemy.last_known_position)

func update(enemy, delta: float) -> void:
	if enemy.detection_level >= enemy.detection_threshold:
		enemy.change_state("attack")
		return
	
	if enemy.has_reached_target(0.5):
		enemy.suspicion_timer -= delta
		if enemy.suspicion_timer <= 0.0:
			enemy.change_state("search")
			return
	else:
		enemy.state_time += delta
	
	if enemy.detection_level <= enemy.suspicion_threshold * 0.25 and enemy.state_time > 1.5:
		enemy.change_state("idle")

