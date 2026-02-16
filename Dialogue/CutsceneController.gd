## CutsceneController.gd
## Handles camera transitions and animation triggers during dialogue/cutscenes

extends Node

@export var camera_transition_speed: float = 2.0
@export var default_camera: Camera3D

var cutscene_cameras: Dictionary = {} # camera_name -> Camera3D
var active_camera: Camera3D = null
var is_in_cutscene: bool = false
var original_camera: Camera3D = null

signal cutscene_started
signal cutscene_ended
signal camera_changed(camera_name: String)

func _ready() -> void:
	# Connect to dialogue events
	DialogueManager.dialogue_event.connect(_on_dialogue_event)
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)

func register_camera(camera_name: String, camera: Camera3D) -> void:
	cutscene_cameras[camera_name] = camera
	camera.enabled = false

func unregister_camera(camera_name: String) -> void:
	cutscene_cameras.erase(camera_name)

func switch_to_camera(camera_name: String, instant: bool = false) -> void:
	if not cutscene_cameras.has(camera_name):
		push_warning("Cutscene camera not found: " + camera_name)
		return
	
	var target_camera: Camera3D = cutscene_cameras[camera_name]
	
	# Disable current camera
	if active_camera:
		active_camera.enabled = false
	
	# Enable new camera
	target_camera.enabled = true
	active_camera = target_camera
	
	camera_changed.emit(camera_name)

func return_to_gameplay_camera() -> void:
	if active_camera:
		active_camera.enabled = false
		active_camera = null
	
	if original_camera:
		original_camera.enabled = true
	elif default_camera:
		default_camera.enabled = true

func trigger_animation(animation_name: String, target_node_path: String = "") -> void:
	# Find the target node and play animation
	if target_node_path == "":
		push_warning("No target node specified for animation: " + animation_name)
		return
	
	var target: Node = get_node_or_null(target_node_path)
	if target == null:
		push_warning("Animation target not found: " + target_node_path)
		return
	
	if target.has_method("play"):
		target.play(animation_name)
	elif target.has_node("AnimationPlayer"):
		var anim_player: AnimationPlayer = target.get_node("AnimationPlayer")
		if anim_player.has_animation(animation_name):
			anim_player.play(animation_name)

func _on_dialogue_started(dialogue_name: String) -> void:
	is_in_cutscene = true
	
	# Store original camera
	var viewport: Viewport = get_viewport()
	if viewport:
		original_camera = viewport.get_camera_3d()
	
	cutscene_started.emit()

func _on_dialogue_ended() -> void:
	is_in_cutscene = false
	return_to_gameplay_camera()
	cutscene_ended.emit()

func _on_dialogue_event(event_name: String) -> void:
	# Parse event format: "type:value"
	var parts: PackedStringArray = event_name.split(":", false, 1)
	if parts.size() < 2:
		# Custom event without type prefix
		_handle_custom_event(event_name)
		return
	
	var event_type: String = parts[0]
	var event_value: String = parts[1]
	
	match event_type:
		"camera":
			switch_to_camera(event_value)
		"animation":
			# Format: "animation:target_path|animation_name"
			var anim_parts: PackedStringArray = event_value.split("|", false, 1)
			if anim_parts.size() == 2:
				trigger_animation(anim_parts[1], anim_parts[0])
			else:
				push_warning("Invalid animation event format: " + event_value)
		_:
			_handle_custom_event(event_name)

func _handle_custom_event(event_name: String) -> void:
	# Override this in extended classes or connect to this signal
	# to handle custom cutscene events
	print("Custom cutscene event: " + event_name)
