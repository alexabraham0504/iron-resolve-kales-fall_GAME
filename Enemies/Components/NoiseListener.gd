## NoiseListener.gd
## Attach to: Node (e.g. Enemy root or child)
## Purpose: Receives noise events and forwards them to the owning enemy

class_name NoiseListener
extends Node3D

@export var enemy_path: NodePath = ".."

@onready var enemy: Enemy = get_node_or_null(enemy_path)

func _ready() -> void:
	add_to_group("noise_listeners")

func _exit_tree() -> void:
	remove_from_group("noise_listeners")

func on_noise_emitted(source_position: Vector3, radius: float) -> void:
	if enemy and not enemy.is_dead:
		if global_position.distance_to(source_position) <= radius:
			enemy.on_noise_heard(source_position, radius)

