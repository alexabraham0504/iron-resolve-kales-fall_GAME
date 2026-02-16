## NoiseEmitter.gd
## Attach to: Node (e.g. res://Player/Player.tscn -> Stealth/NoiseEmitter)
## Purpose: Broadcasts noise events to all registered NoiseListeners

class_name NoiseEmitter
extends Node3D

@export var walk_radius := 6.0
@export var sprint_radius := 12.0
@export var crouch_radius := 3.0
@export var landing_radius := 8.0
@export var attack_radius := 9.0
@export var step_interval := 0.4

var _step_timer := 0.0

func emit_noise(radius: float, custom_position: Vector3 = Vector3.INF) -> void:
	var origin := custom_position
	if origin == Vector3.INF:
		origin = global_position
	for listener in get_tree().get_nodes_in_group("noise_listeners"):
		if listener.has_method("on_noise_emitted"):
			listener.on_noise_emitted(origin, radius)

func update_movement_noise(is_moving: bool, is_sprinting: bool, is_crouching: bool, delta: float) -> void:
	if not is_moving:
		_step_timer = 0.0
		return
	_step_timer -= delta
	if _step_timer <= 0.0:
		var radius := walk_radius
		if is_sprinting:
			radius = sprint_radius
		elif is_crouching:
			radius = crouch_radius
		emit_noise(radius)
		_step_timer = step_interval

func emit_landing_noise() -> void:
	emit_noise(landing_radius)

func emit_attack_noise() -> void:
	emit_noise(attack_radius)

