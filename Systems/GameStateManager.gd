## GameStateManager.gd
## Attach to: Autoload (Project Settings > Autoload)
## Purpose: Central game state management

extends Node

## Game states
enum GameState {
	MENU,
	PLAYING,
	PAUSED,
	CUTSCENE,
	DIALOGUE,
	GAME_OVER
}

## Current game state
var current_state: GameState = GameState.MENU

## Player reference (set when player spawns)
var player: Node = null

## Signal emitted when state changes
signal state_changed(new_state: GameState)

## Change game state
func change_state(new_state: GameState) -> void:
	if current_state == new_state:
		return
	
	var old_state = current_state
	current_state = new_state
	
	# Handle state transitions
	_handle_state_exit(old_state)
	_handle_state_enter(new_state)
	
	state_changed.emit(new_state)
	print("GameState: ", GameState.keys()[old_state], " -> ", GameState.keys()[new_state])

## Handle exiting a state
func _handle_state_exit(old_state: GameState) -> void:
	match old_state:
		GameState.PLAYING:
			# Cleanup gameplay
			pass
		GameState.PAUSED:
			# Resume gameplay
			get_tree().paused = false
		_:
			pass

## Handle entering a state
func _handle_state_enter(new_state: GameState) -> void:
	match new_state:
		GameState.MENU:
			# Show main menu
			get_tree().paused = false
		GameState.PLAYING:
			# Start gameplay
			get_tree().paused = false
		GameState.PAUSED:
			# Pause gameplay
			get_tree().paused = true
		GameState.CUTSCENE:
			# Disable player input
			get_tree().paused = false
		GameState.DIALOGUE:
			# Show dialogue UI
			get_tree().paused = false
		GameState.GAME_OVER:
			# Show game over screen
			get_tree().paused = true
		_:
			pass

## Check if game is in a specific state
func is_state(state: GameState) -> bool:
	return current_state == state

## Check if player can move
func can_player_move() -> bool:
	return current_state == GameState.PLAYING

## Check if player can fight
func can_player_fight() -> bool:
	return current_state == GameState.PLAYING

## Set player reference
func set_player(player_node: Node) -> void:
	player = player_node

## Get player reference
func get_player() -> Node:
	return player

