## DialogueManager.gd
## Singleton for managing dialogue playback and events

extends Node

var current_dialogue: DialogueData = null
var current_node: DialogueData.DialogueNode = null
var current_line_index: int = 0
var is_playing: bool = false

signal dialogue_started(dialogue_name: String)
signal dialogue_ended
signal line_displayed(speaker: String, text: String, portrait: String)
signal choices_presented(choices: Array)
signal dialogue_event(event_name: String)

func play_dialogue(dialogue_path: String, start_node: String = "start") -> bool:
	if is_playing:
		push_warning("Dialogue already playing")
		return false
	
	current_dialogue = DialogueData.new()
	if not current_dialogue.load_from_json(dialogue_path):
		current_dialogue = null
		return false
	
	current_node = current_dialogue.get_node(start_node)
	if current_node == null:
		push_error("Start node not found: " + start_node)
		current_dialogue = null
		return false
	
	is_playing = true
	current_line_index = 0
	
	# Trigger start event
	if current_node.on_start_event != "":
		dialogue_event.emit(current_node.on_start_event)
	
	dialogue_started.emit(current_dialogue.dialogue_name)
	GameStateManager.change_state(GameStateManager.GameState.DIALOGUE)
	
	_display_current_line()
	return true

func advance() -> void:
	if not is_playing or current_node == null:
		return
	
	# Check if current line has choices
	var current_line: DialogueData.DialogueLine = current_node.lines[current_line_index]
	if current_line.choices.size() > 0:
		# Wait for choice selection
		return
	
	current_line_index += 1
	
	# Check if we've finished all lines in this node
	if current_line_index >= current_node.lines.size():
		_finish_node()
	else:
		_display_current_line()

func select_choice(choice_index: int) -> void:
	if not is_playing or current_node == null:
		return
	
	var current_line: DialogueData.DialogueLine = current_node.lines[current_line_index]
	if choice_index < 0 or choice_index >= current_line.choices.size():
		return
	
	var choice: DialogueData.DialogueChoice = current_line.choices[choice_index]
	
	# Move to next node based on choice
	if choice.next_node != "":
		_goto_node(choice.next_node)
	else:
		# No next node specified, end dialogue
		end_dialogue()

func skip_dialogue() -> void:
	if is_playing:
		end_dialogue()

func end_dialogue() -> void:
	if not is_playing:
		return
	
	# Trigger end event
	if current_node and current_node.on_end_event != "":
		dialogue_event.emit(current_node.on_end_event)
	
	is_playing = false
	current_dialogue = null
	current_node = null
	current_line_index = 0
	
	dialogue_ended.emit()
	GameStateManager.change_state(GameStateManager.GameState.PLAYING)

func _display_current_line() -> void:
	if current_node == null or current_line_index >= current_node.lines.size():
		return
	
	var line: DialogueData.DialogueLine = current_node.lines[current_line_index]
	
	# Emit line for UI to display
	line_displayed.emit(line.speaker, line.text, line.portrait)
	
	# Trigger animation if specified
	if line.animation != "":
		dialogue_event.emit("animation:" + line.animation)
	
	# Trigger camera change if specified
	if line.camera_target != "":
		dialogue_event.emit("camera:" + line.camera_target)
	
	# Present choices if any
	if line.choices.size() > 0:
		var choice_texts: Array = []
		for choice in line.choices:
			choice_texts.append(choice.text)
		choices_presented.emit(choice_texts)

func _finish_node() -> void:
	if current_node == null:
		return
	
	# Trigger end event for this node
	if current_node.on_end_event != "":
		dialogue_event.emit(current_node.on_end_event)
	
	# Check if there's a next node
	if current_node.next_node != "":
		_goto_node(current_node.next_node)
	else:
		# No next node, end dialogue
		end_dialogue()

func _goto_node(node_id: String) -> void:
	if current_dialogue == null:
		return
	
	var next_node: DialogueData.DialogueNode = current_dialogue.get_node(node_id)
	if next_node == null:
		push_error("Node not found: " + node_id)
		end_dialogue()
		return
	
	current_node = next_node
	current_line_index = 0
	
	# Trigger start event for new node
	if current_node.on_start_event != "":
		dialogue_event.emit(current_node.on_start_event)
	
	_display_current_line()
