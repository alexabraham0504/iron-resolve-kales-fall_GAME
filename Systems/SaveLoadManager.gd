## SaveLoadManager.gd
## Attach to: Autoload (Project Settings > Autoload)
## Purpose: Handle game save/load functionality

extends Node

## Save file path
const SAVE_PATH := "user://save_game.save"

## Save game data
func save_game() -> bool:
	var save_data := {
		"player_position": {},
		"player_health": 100,
		"player_stamina": 100,
		"player_xp": 0,
		"level": 1,
		"inventory": [],
		"skills": {},
		"timestamp": Time.get_unix_time_from_system()
	}
	
	# Get player data if exists
	if GameStateManager.player:
		var player_pos = GameStateManager.player.global_position
		save_data["player_position"] = {
			"x": player_pos.x,
			"y": player_pos.y,
			"z": player_pos.z
		}
		# Add more player data as needed
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		print("Error: Could not open save file for writing")
		return false
	
	file.store_string(JSON.stringify(save_data))
	file.close()
	
	print("Game saved successfully")
	return true

## Load game data
func load_game() -> Dictionary:
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		print("Error: No save file found")
		return {}
	
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	
	if parse_result != OK:
		print("Error: Failed to parse save file")
		return {}
	
	var save_data = json.data
	print("Game loaded successfully")
	return save_data

## Check if save file exists
func has_save_file() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

## Delete save file
func delete_save() -> bool:
	if not has_save_file():
		return false
	
	DirAccess.remove_absolute(SAVE_PATH)
	print("Save file deleted")
	return true

