## Player.gd
## Attach to: CharacterBody3D node (Player scene root)
## Purpose: 3rd person player controller with movement, combat, stealth

extends CharacterBody3D

## Movement properties
@export var move_speed := 5.0
@export var sprint_speed := 8.0
@export var crouch_speed := 2.0
@export var acceleration := 10.0
@export var friction := 15.0

## Jump properties
@export var jump_velocity := 4.5
@export var gravity := 9.8

## Combat properties
@export var light_attack_damage := 10.0
@export var heavy_attack_damage := 25.0
@export var counter_window := 0.3

## Health/Stamina/XP
@export var max_health := 100.0
@export var max_stamina := 100.0
@export var stamina_regen_rate := 20.0
@export var stamina_drain_sprint := 15.0

var health: float
var stamina: float
var xp: int = 0

## State flags
var is_sprinting := false
var is_crouching := false
var is_attacking := false
var is_dodging := false
var can_move := true

## Camera reference (set in editor)
@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D

## Animation / weapon references
@onready var model: Node3D = $Model
@onready var animation_controller: PlayerAnimationController = $AnimationController
@onready var melee_weapon: MeleeWeapon = $Model/WeaponPivot/MeleeWeapon
@onready var noise_emitter: NoiseEmitter = $Stealth/NoiseEmitter
@onready var takedown_area: TakedownController = $Stealth/TakedownArea

var _movement_input_strength := 0.0
var _was_on_floor := false

## Signals
signal health_changed(new_health: float, max_health: float)
signal stamina_changed(new_stamina: float, max_stamina: float)
signal xp_gained(amount: int)
signal player_died

@onready var inventory: InventoryManager = $Inventory

func _ready() -> void:
	health = max_health
	stamina = max_stamina
	
	# Connect to game state manager
	GameStateManager.set_player(self)
	
	# Initialize camera
	if camera_pivot:
		camera_pivot.rotation.y = 0.0
	_was_on_floor = is_on_floor()

func _physics_process(delta: float) -> void:
	# Check if player can move
	if not GameStateManager.can_player_move():
		velocity.x = 0
		velocity.z = 0
		move_and_slide()
		return
	
	# Apply gravity
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_velocity
	
	# Handle movement
	if can_move and not is_attacking and not is_dodging:
		_handle_movement(delta)
	else:
		# Apply friction when not moving
		velocity.x = move_toward(velocity.x, 0, friction * delta)
		velocity.z = move_toward(velocity.z, 0, friction * delta)
	
	# Handle stamina regeneration
	_handle_stamina(delta)
	
	# Handle combat input
	_handle_combat_input()

	# Landing noise check
	var now_on_floor: bool = is_on_floor()
	if noise_emitter and now_on_floor and not _was_on_floor and abs(velocity.y) > 2.5:
		noise_emitter.emit_landing_noise()
	_was_on_floor = now_on_floor

	if noise_emitter:
		noise_emitter.update_movement_noise(_movement_input_strength > 0.1 and now_on_floor, is_sprinting, is_crouching, delta)

	# Update locomotion animation when free to move
	var planar_speed: float = Vector2(velocity.x, velocity.z).length()
	if animation_controller and not is_attacking and not is_dodging:
		var speed_ratio: float = clamp(planar_speed / sprint_speed, 0.0, 1.0)
		animation_controller.play_movement(speed_ratio, is_crouching, is_sprinting)
	
	# Move the character
	move_and_slide()
	
	# Rotate model to face movement direction
	_rotate_model_to_movement()

## Handle player movement
func _handle_movement(delta: float) -> void:
	# Get input direction
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := Vector3.ZERO
	
	if camera:
		# Get camera forward and right vectors
		var forward := -camera.global_transform.basis.z
		var right := camera.global_transform.basis.x
		
		# Project onto horizontal plane
		forward.y = 0
		right.y = 0
		forward = forward.normalized()
		right = right.normalized()
		
		# Calculate movement direction
		direction = (forward * input_dir.y + right * input_dir.x).normalized()
	
	# Handle sprinting and crouching
	var current_speed := move_speed
	is_sprinting = false
	is_crouching = false
	
	if Input.is_action_pressed("sprint") and stamina > 0 and input_dir.length() > 0:
		is_sprinting = true
		current_speed = sprint_speed
		stamina -= stamina_drain_sprint * delta
		stamina = max(0, stamina)
		stamina_changed.emit(stamina, max_stamina)
	elif Input.is_action_pressed("crouch"):
		is_crouching = true
		current_speed = crouch_speed
	else:
		current_speed = move_speed
	
	# Apply movement
	if direction.length() > 0:
		_movement_input_strength = direction.length()
		velocity.x = move_toward(velocity.x, direction.x * current_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * current_speed, acceleration * delta)
	else:
		_movement_input_strength = 0.0
		# Apply friction
		velocity.x = move_toward(velocity.x, 0, friction * delta)
		velocity.z = move_toward(velocity.z, 0, friction * delta)

## Handle stamina regeneration and drain
func _handle_stamina(delta: float) -> void:
	if not is_sprinting and stamina < max_stamina:
		stamina += stamina_regen_rate * delta
		stamina = min(stamina, max_stamina)
		stamina_changed.emit(stamina, max_stamina)

## Handle combat input
func _handle_combat_input() -> void:
	if is_attacking or is_dodging:
		return
	
	if Input.is_action_just_pressed("interact"):
		if await _attempt_takedown():
			return
	
	if Input.is_action_just_pressed("light_attack"):
		_light_attack()
	elif Input.is_action_just_pressed("heavy_attack"):
		_heavy_attack()
	elif Input.is_action_just_pressed("dodge"):
		_dodge()
	elif Input.is_action_just_pressed("counter"):
		_counter()
	elif Input.is_action_just_pressed("use_item"):
		if inventory:
			inventory.use_item("medkit")

## Light attack
func _light_attack() -> void:
	if stamina < 10:
		return
	
	is_attacking = true
	stamina -= 10
	stamina_changed.emit(stamina, max_stamina)
	
	if animation_controller:
		animation_controller.play_attack("light_attack")
	if noise_emitter:
		noise_emitter.emit_attack_noise()
	
	if melee_weapon:
		await melee_weapon.execute_attack(light_attack_damage, 0.45)
	else:
		await get_tree().create_timer(0.45).timeout
	if animation_controller:
		animation_controller.clear_action_lock()
	is_attacking = false

## Heavy attack
func _heavy_attack() -> void:
	if stamina < 25:
		return
	
	is_attacking = true
	stamina -= 25
	stamina_changed.emit(stamina, max_stamina)
	
	if animation_controller:
		animation_controller.play_attack("heavy_attack")
	if noise_emitter:
		noise_emitter.emit_attack_noise()
	
	if melee_weapon:
		await melee_weapon.execute_attack(heavy_attack_damage, 0.8)
	else:
		await get_tree().create_timer(0.8).timeout
	if animation_controller:
		animation_controller.clear_action_lock()
	is_attacking = false

## Dodge
func _dodge() -> void:
	if stamina < 20:
		return
	
	is_dodging = true
	stamina -= 20
	stamina_changed.emit(stamina, max_stamina)
	
	# Get dodge direction
	var dodge_dir := Vector3.ZERO
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	
	if camera:
		var forward := -camera.global_transform.basis.z
		var right := camera.global_transform.basis.x
		forward.y = 0
		right.y = 0
		forward = forward.normalized()
		right = right.normalized()
		dodge_dir = (forward * input_dir.y + right * input_dir.x).normalized()
	
	if dodge_dir.length() == 0:
		dodge_dir = -transform.basis.z
	
	# Apply dodge velocity
	velocity += dodge_dir * 10.0
	
	if animation_controller:
		animation_controller.play_dodge()
	
	await get_tree().create_timer(0.6).timeout
	if animation_controller:
		animation_controller.clear_action_lock()
	is_dodging = false

## Counter attack
func _counter() -> void:
	if stamina < 15:
		return
	
	is_attacking = true
	stamina -= 15
	stamina_changed.emit(stamina, max_stamina)
	
	if animation_controller:
		animation_controller.play_counter()
	if noise_emitter:
		noise_emitter.emit_attack_noise()
	
	if melee_weapon:
		await melee_weapon.execute_attack(light_attack_damage * 0.8, counter_window)
	else:
		await get_tree().create_timer(counter_window).timeout
	if animation_controller:
		animation_controller.clear_action_lock()
	is_attacking = false

## Rotate model to face movement direction
func _rotate_model_to_movement() -> void:
	if model and velocity.length() > 0.1:
		var look_dir: Vector3 = Vector3(velocity.x, 0, velocity.z).normalized()
		if look_dir.length() > 0:
			model.rotation.y = lerp_angle(model.rotation.y, atan2(look_dir.x, look_dir.z), 0.2)

## Take damage
func take_damage(amount: float) -> void:
	health -= amount
	health = max(0, health)
	health_changed.emit(health, max_health)
	
	if health <= 0:
		_die()

## Heal
func heal(amount: float) -> void:
	health += amount
	health = min(health, max_health)
	health_changed.emit(health, max_health)

## Gain XP
func gain_xp(amount: int) -> void:
	xp += amount
	SkillTreeManager.add_xp(amount)
	xp_gained.emit(amount)

## Die
func _die() -> void:
	player_died.emit()
	GameStateManager.change_state(GameStateManager.GameState.GAME_OVER)
	if animation_controller:
		animation_controller.play_death()
	print("Player died")

func _attempt_takedown() -> bool:
	if not takedown_area or not animation_controller:
		return false
	var target: Enemy = takedown_area.get_valid_target(-global_transform.basis.z)
	if target == null:
		return false
	is_attacking = true
	can_move = false
	animation_controller.play_attack("stealth_takedown")
	target.apply_damage(target.max_health * 2.0, target.global_position, self)
	await get_tree().create_timer(0.9).timeout
	is_attacking = false
	can_move = true
	if noise_emitter:
		noise_emitter.emit_noise(noise_emitter.crouch_radius)
	return true
