## EnemyState.gd
## Base class for modular enemy AI states

class_name EnemyState
extends RefCounted

func enter(enemy) -> void:
	## Called when the state becomes active
	pass

func exit(enemy) -> void:
	## Called when the state is about to be replaced
	pass

func update(enemy, delta: float) -> void:
	## Called every physics frame
	pass
