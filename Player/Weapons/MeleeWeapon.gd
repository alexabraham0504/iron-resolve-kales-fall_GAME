## MeleeWeapon.gd
## Attach to: Player weapon Area3D
## Handles attack windows and damage application

class_name MeleeWeapon
extends Area3D

@export var default_damage := 10.0
@export var owner_node_path: NodePath

var _current_damage := 0.0
var _damaged_bodies := {}
var _attack_active := false
var _owner_cached: Node

signal attack_window_started
signal attack_window_finished
signal target_hit(target: Node, damage: float)

func _ready() -> void:
	set_monitoring(false)
	body_entered.connect(_on_body_entered)
	_owner_cached = get_node_or_null(owner_node_path)

func execute_attack(damage: float, active_time: float) -> void:
	if _attack_active:
		return
	_attack_active = true
	_current_damage = damage if damage > 0 else default_damage
	_damaged_bodies.clear()
	set_monitoring(true)
	attack_window_started.emit()
	await get_tree().create_timer(active_time).timeout
	set_monitoring(false)
	attack_window_finished.emit()
	_attack_active = false

func _on_body_entered(body: Node) -> void:
	if not _attack_active:
		return
	if _damaged_bodies.has(body):
		return
	_damaged_bodies[body] = true
	if body.has_method("apply_damage"):
		body.apply_damage(_current_damage, global_position, _owner_cached)
		target_hit.emit(body, _current_damage)

