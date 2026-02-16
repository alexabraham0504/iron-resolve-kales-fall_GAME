## Enemy.gd
## Attach to: CharacterBody3D root of Enemy.tscn
## Purpose: Handles perception, locomotion, combat, and state orchestration

extends CharacterBody3D
class_name Enemy

@export var patrol_speed := 2.8
@export var chase_speed := 5.2
@export var rotation_speed := 6.0
@export var detection_threshold := 1.5
@export var suspicion_threshold := 0.8
@export var detection_increase_rate := 1.0
@export var detection_decay_rate := 0.35
@export var attack_range := 1.8
@export var attack_cooldown := 1.1
@export var damage := 20.0
@export var search_duration := 6.0
@export var suspicion_duration := 3.0
@export var lose_player_time := 4.0
@export var eye_height := 1.6
@export var patrol_points: Array[NodePath] = []
@export var max_health := 60.0
@export var xp_reward := 25

var patrol_positions: Array[Vector3] = []
var patrol_index := 0
var detection_level := 0.0
var state_time := 0.0
var suspicion_timer := 0.0
var search_timer := 0.0
var time_without_sight := 0.0
var current_speed := 0.0
var current_target := Vector3.ZERO
var attack_cooldown_timer := 0.0
var last_known_position := Vector3.ZERO
var health := 0.0
var is_dead := false

var states := {}
var current_state: EnemyState
var player: CharacterBody3D

var _player_in_vision := false

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var vision_area: Area3D = $VisionArea
@onready var hearing_area: Area3D = $HearingArea
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var weapon_range: Area3D = $WeaponRange

signal state_changed(new_state: String)
signal player_spotted(enemy: Node)
signal player_lost(enemy: Node)
signal attack_landed(enemy: Node, damage: float)
signal enemy_killed(enemy: Node)

func _ready() -> void:
	player = GameStateManager.get_player()
	randomize()
	health = max_health
	states = {
		"idle": preload("res://Enemies/States/IdleState.gd").new(),
		"suspicious": preload("res://Enemies/States/SuspiciousState.gd").new(),
		"search": preload("res://Enemies/States/SearchState.gd").new(),
		"attack": preload("res://Enemies/States/AttackState.gd").new()
	}
	
	nav_agent.path_desired_distance = 0.3
	nav_agent.target_desired_distance = 0.2
	nav_agent.max_speed = chase_speed
	_cache_patrol_points()
	
	vision_area.body_entered.connect(_on_vision_area_body_entered)
	vision_area.body_exited.connect(_on_vision_area_body_exited)
	hearing_area.body_entered.connect(_on_hearing_area_body_entered)
	weapon_range.body_entered.connect(_on_weapon_range_body_entered)
	
	change_state("idle")

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not GameStateManager.is_state(GameStateManager.GameState.PLAYING):
		return
	
	state_time += delta
	attack_cooldown_timer = max(0.0, attack_cooldown_timer - delta)
	_update_detection(delta)
	
	if current_state:
		current_state.update(self, delta)
	
	_move_with_navigation(delta)

func change_state(name: String) -> void:
	if not states.has(name):
		push_warning("Unknown state: %s" % name)
		return
	
	if current_state:
		current_state.exit(self)
	
	current_state = states[name]
	state_time = 0.0
	current_state.enter(self)
	state_changed.emit(name)

func _cache_patrol_points() -> void:
	patrol_positions.clear()
	for path in patrol_points:
		var marker = get_node_or_null(path)
		if marker:
			patrol_positions.append(marker.global_position)
	if patrol_positions.is_empty():
		patrol_positions.append(global_position)
	current_target = patrol_positions[patrol_index]

func ensure_patrol_target() -> void:
	if nav_agent.is_navigation_finished():
		set_destination(patrol_positions[patrol_index])

func advance_patrol_point() -> void:
	patrol_index = (patrol_index + 1) % patrol_positions.size()
	set_destination(patrol_positions[patrol_index])

func set_destination(target: Vector3) -> void:
	current_target = target
	nav_agent.target_position = target

func clear_destination() -> void:
	current_target = global_position
	nav_agent.set_velocity(Vector3.ZERO)

func has_reached_target(threshold := 0.5) -> bool:
	return global_position.distance_to(current_target) <= threshold

func _move_with_navigation(delta: float) -> void:
	if nav_agent.is_navigation_finished():
		velocity.x = move_toward(velocity.x, 0, 6 * delta)
		velocity.z = move_toward(velocity.z, 0, 6 * delta)
	else:
		var next_position = nav_agent.get_next_path_position()
		var direction = (next_position - global_position)
		direction.y = 0
		if direction.length() > 0.05:
			direction = direction.normalized()
			var desired_velocity = direction * current_speed
			velocity.x = desired_velocity.x
			velocity.z = desired_velocity.z
			_rotate_toward(direction, delta)
	
	velocity.y -= ProjectSettings.get_setting("physics/3d/default_gravity") * delta
	move_and_slide()

func _rotate_toward(direction: Vector3, delta: float) -> void:
	var desired_yaw = atan2(direction.x, direction.z)
	rotation.y = lerp_angle(rotation.y, desired_yaw, rotation_speed * delta)

func _update_detection(delta: float) -> void:
	if not player:
		return
	
	if _player_in_vision and has_line_of_sight_to_player():
		detection_level = clamp(detection_level + detection_increase_rate * delta, 0.0, detection_threshold)
		last_known_position = player.global_position
		if detection_level >= detection_threshold and current_state != states["attack"]:
			player_spotted.emit(self)
			change_state("attack")
	elif detection_level > 0.0:
		detection_level = max(0.0, detection_level - detection_decay_rate * delta)
		if detection_level == 0.0 and current_state == states["attack"]:
			player_lost.emit(self)

func has_line_of_sight_to_player() -> bool:
	if not player:
		return false
	var start = global_position + Vector3.UP * eye_height
	var end = player.global_position + Vector3.UP * 1.4
	var params: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.new()
	params.from = start
	params.to = end
	params.exclude = [self]
	var result = get_world_3d().direct_space_state.intersect_ray(params)
	return result.is_empty() or result.get("collider") == player

func on_noise_heard(source_position: Vector3, strength: float) -> void:
	if global_position.distance_to(source_position) <= strength:
		last_known_position = source_position
		detection_level = max(detection_level, suspicion_threshold * 0.75)
		if current_state != states["attack"]:
			change_state("suspicious")

func start_search_scan() -> void:
	var offset = Vector3(randf_range(-4, 4), 0, randf_range(-4, 4))
	set_destination(last_known_position + offset)

func perform_search_scan(delta: float) -> void:
	if has_reached_target(0.7):
		start_search_scan()

func chase_player() -> void:
	if player:
		last_known_position = player.global_position
		set_destination(last_known_position)
		current_speed = chase_speed

func try_attack() -> void:
	if not player:
		return
	if is_dead:
		return
	if attack_cooldown_timer > 0.0:
		return
	if global_position.distance_to(player.global_position) <= attack_range:
		attack_cooldown_timer = attack_cooldown
		play_animation("attack")
		player.take_damage(damage)
		attack_landed.emit(self, damage)

func play_animation(name: String) -> void:
	if animation_player and animation_player.has_animation(name):
		animation_player.play(name)

func apply_damage(amount: float, hit_position: Vector3, instigator: Node) -> void:
	if is_dead:
		return
	health -= amount
	if health <= 0:
		_die(instigator)
		return
	detection_level = detection_threshold
	change_state("attack")
	play_animation("hit")

func _on_vision_area_body_entered(body: Node) -> void:
	if body == player:
		_player_in_vision = true

func _on_vision_area_body_exited(body: Node) -> void:
	if body == player:
		_player_in_vision = false

func _on_hearing_area_body_entered(body: Node) -> void:
	if body == player:
		last_known_position = player.global_position
		change_state("suspicious")

func _on_weapon_range_body_entered(body: Node) -> void:
	if body == player:
		try_attack()

func _die(instigator: Node = null) -> void:
	is_dead = true
	current_speed = 0.0
	nav_agent.set_velocity(Vector3.ZERO)
	nav_agent.enabled = false
	vision_area.monitoring = false
	hearing_area.monitoring = false
	weapon_range.monitoring = false
	play_animation("death")
	enemy_killed.emit(self)
	if instigator and instigator.has_method("gain_xp"):
		instigator.gain_xp(xp_reward)
	await get_tree().create_timer(2.0).timeout
	queue_free()

