## AttackState.gd
## Enemy chases and strikes the player

extends EnemyState
class_name AttackState

func enter(enemy) -> void:
	enemy.state_time = 0.0
	enemy.time_without_sight = 0.0
	enemy.current_speed = enemy.chase_speed
	enemy.play_animation("run")

func update(enemy, delta: float) -> void:
	if not enemy.player:
		enemy.change_state("search")
		return
	
	enemy.chase_player()
	enemy.try_attack()
	
	if enemy.has_line_of_sight_to_player():
		enemy.time_without_sight = 0.0
	else:
		enemy.time_without_sight += delta
		if enemy.time_without_sight >= enemy.lose_player_time:
			enemy.last_known_position = enemy.player.global_position
			enemy.change_state("search")

