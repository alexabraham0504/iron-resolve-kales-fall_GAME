## PlayerAnimationController.gd
## Attach to: AnimationController node under Player
## Purpose: Centralizes animation playback and action locks

class_name PlayerAnimationController
extends Node

@export var animation_player_path: NodePath = "../AnimationPlayer"
@export var model_path: NodePath = "../Model"

@onready var animation_player: AnimationPlayer = get_node_or_null(animation_player_path)
@onready var model: Node3D = get_node_or_null(model_path)

var _is_action_locked := false

func _ready() -> void:
	if animation_player:
		animation_player.animation_finished.connect(_on_animation_finished)
		_ensure_placeholder_animations()

func play_movement(speed_ratio: float, is_crouching: bool, is_sprinting: bool) -> void:
	if _is_action_locked or not animation_player:
		return
	var target := "idle"
	if speed_ratio > 0.05:
		if is_crouching:
			target = "crouch"
		elif is_sprinting:
			target = "sprint"
		else:
			target = "run"
	_play(target)

func play_attack(anim_name: String) -> void:
	_is_action_locked = true
	_play(anim_name)

func play_dodge() -> void:
	_is_action_locked = true
	_play("dodge")

func play_counter() -> void:
	_is_action_locked = true
	_play("counter")

func play_death() -> void:
	_is_action_locked = true
	_play("death")

func clear_action_lock() -> void:
	_is_action_locked = false

func _play(anim_name: String) -> void:
	if not animation_player or not animation_player.has_animation(anim_name):
		return
	if animation_player.current_animation == anim_name:
		return
	animation_player.play(anim_name)

func _on_animation_finished(anim_name: String) -> void:
	if anim_name in ["light_attack", "heavy_attack", "counter", "dodge"]:
		_is_action_locked = false

func _ensure_placeholder_animations() -> void:
	var defaults := [
		{"name": "idle", "length": 1.5, "loop": true},
		{"name": "run", "length": 0.8, "loop": true},
		{"name": "sprint", "length": 0.6, "loop": true},
		{"name": "crouch", "length": 1.2, "loop": true},
		{"name": "light_attack", "length": 0.5, "loop": false},
		{"name": "heavy_attack", "length": 0.9, "loop": false},
		{"name": "counter", "length": 0.4, "loop": false},
		{"name": "dodge", "length": 0.6, "loop": false},
		{"name": "stealth_takedown", "length": 1.0, "loop": false},
		{"name": "death", "length": 1.8, "loop": false}
	]
	var library: AnimationLibrary = animation_player.get_animation_library("")
	if library == null:
		library = AnimationLibrary.new()
		animation_player.add_animation_library("", library)
	for entry in defaults:
		if animation_player.has_animation(entry.name):
			continue
		var anim: Animation = Animation.new()
		anim.length = entry.length
		if entry.loop:
			anim.loop_mode = Animation.LOOP_LINEAR
		else:
			anim.loop_mode = Animation.LOOP_NONE
		library.add_animation(entry.name, anim)
