## IdleState.gd
## Enemy patrols or stands guard until suspicion rises

extends EnemyState
class_name IdleState

func enter(enemy) -> void:
	enemy.current_speed = enemy.patrol_speed
	enemy.state_time = 0.0
	enemy.play_animation("idle")
	if enemy.patrol_positions.is_empty():
		enemy.clear_destination()
	else:
		enemy.ensure_patrol_target()

func update(enemy, delta: float) -> void:
	if enemy.patrol_positions.size() > 0 and enemy.has_reached_target(0.6):
		enemy.advance_patrol_point()
	
	if enemy.detection_level >= enemy.suspicion_threshold:
		enemy.change_state("suspicious")

