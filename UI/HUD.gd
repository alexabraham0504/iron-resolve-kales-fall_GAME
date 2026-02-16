## HUD.gd
## Attach to: Control node (HUD scene root)
## Purpose: Display player health, stamina, XP, and other UI elements

extends Control

## UI element references
@onready var health_bar: ProgressBar = $HealthBar
@onready var stamina_bar: ProgressBar = $StaminaBar
@onready var xp_label: Label = $XPLabel
@onready var crosshair: Control = $Crosshair

## Player reference
var player: Node = null

func _ready() -> void:
	# Connect to game state manager signals
	GameStateManager.state_changed.connect(_on_state_changed)
	
	# Wait for player to be set
	await get_tree().process_frame
	player = GameStateManager.get_player()
	
	if player:
		# Connect to player signals
		player.health_changed.connect(_on_health_changed)
		player.stamina_changed.connect(_on_stamina_changed)
		player.xp_gained.connect(_on_xp_gained)
		
		# Initialize UI
		_on_health_changed(player.max_health, player.max_health)
		_on_stamina_changed(player.max_stamina, player.max_stamina)

## Handle game state changes
func _on_state_changed(new_state: GameStateManager.GameState) -> void:
	match new_state:
		GameStateManager.GameState.PLAYING:
			visible = true
		GameStateManager.GameState.PAUSED:
			visible = true
		GameStateManager.GameState.CUTSCENE:
			visible = false
		GameStateManager.GameState.DIALOGUE:
			visible = false
		_:
			visible = true

## Update health bar
func _on_health_changed(new_health: float, max_health: float) -> void:
	if health_bar:
		health_bar.max_value = max_health
		health_bar.value = new_health
		health_bar.get_node("Label").text = str(int(new_health)) + " / " + str(int(max_health))

## Update stamina bar
func _on_stamina_changed(new_stamina: float, max_stamina: float) -> void:
	if stamina_bar:
		stamina_bar.max_value = max_stamina
		stamina_bar.value = new_stamina

## Update XP display
func _on_xp_gained(amount: int) -> void:
	if player and xp_label:
		xp_label.text = "XP: " + str(player.xp)
