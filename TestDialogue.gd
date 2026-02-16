## TestDialogue.gd
## Simple script to test dialogue system
## Attach to any Node in your scene

extends Node

func _ready() -> void:
	print("=== Dialogue Test Script Ready ===")
	print("Press 'T' to start test dialogue")
	print("Press 'K' to open skill tree")

func _input(event: InputEvent) -> void:
	# Press T to test dialogue
	if event is InputEventKey and event.pressed and event.keycode == KEY_T:
		print("Starting test dialogue...")
		var success: bool = DialogueManager.play_dialogue("res://Dialogue/Examples/tutorial_intro.json")
		if success:
			print("Dialogue started successfully!")
		else:
			print("Failed to start dialogue. Check console for errors.")
	
	# Press G to give XP (for testing skill tree)
	if event is InputEventKey and event.pressed and event.keycode == KEY_G:
		print("Giving 100 XP...")
		SkillTreeManager.add_xp(100)
		print("Total XP: ", SkillTreeManager.available_xp)
