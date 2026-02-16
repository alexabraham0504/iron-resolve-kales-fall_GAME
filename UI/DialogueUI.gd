## DialogueUI.gd
## UI for displaying dialogue text, portraits, and choices

extends Control

@onready var dialogue_panel: Panel = $DialoguePanel
@onready var speaker_label: Label = $DialoguePanel/VBox/SpeakerLabel
@onready var text_label: RichTextLabel = $DialoguePanel/VBox/TextLabel
@onready var portrait: TextureRect = $DialoguePanel/Portrait
@onready var continue_indicator: Label = $DialoguePanel/ContinueIndicator
@onready var choices_container: VBoxContainer = $DialoguePanel/VBox/ChoicesContainer

var portraits: Dictionary = {} # speaker_name -> texture_path
var is_text_revealing: bool = false
var reveal_speed: float = 30.0 # characters per second
var current_full_text: String = ""
var revealed_chars: int = 0

func _ready() -> void:
	visible = false
	
	# Connect to DialogueManager signals
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	DialogueManager.line_displayed.connect(_on_line_displayed)
	DialogueManager.choices_presented.connect(_on_choices_presented)
	
	# Load portrait mappings (you can expand this)
	portraits = {
		"player": "res://Assets/UI/Portraits/player.png",
		"npc": "res://Assets/UI/Portraits/npc.png",
	}

func _process(delta: float) -> void:
	if is_text_revealing:
		revealed_chars += int(reveal_speed * delta)
		if revealed_chars >= current_full_text.length():
			revealed_chars = current_full_text.length()
			is_text_revealing = false
			continue_indicator.visible = true
		text_label.visible_characters = revealed_chars

func _input(event: InputEvent) -> void:
	if not visible:
		return
	
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("interact"):
		if is_text_revealing:
			# Skip text reveal
			revealed_chars = current_full_text.length()
			text_label.visible_characters = revealed_chars
			is_text_revealing = false
			continue_indicator.visible = true
		elif choices_container.get_child_count() == 0:
			# No choices, advance dialogue
			DialogueManager.advance()
	
	if event.is_action_pressed("ui_cancel"):
		DialogueManager.skip_dialogue()

func _on_dialogue_started(dialogue_name: String) -> void:
	visible = true
	choices_container.visible = false
	continue_indicator.visible = false

func _on_dialogue_ended() -> void:
	visible = false
	_clear_choices()

func _on_line_displayed(speaker: String, text: String, portrait_key: String) -> void:
	speaker_label.text = speaker
	current_full_text = text
	revealed_chars = 0
	is_text_revealing = true
	continue_indicator.visible = false
	
	# Set text to reveal character by character
	text_label.text = current_full_text
	text_label.visible_characters = 0
	
	# Load portrait if available
	if portrait_key != "" and portraits.has(portrait_key):
		var texture: Texture2D = load(portraits[portrait_key])
		if texture:
			portrait.texture = texture
			portrait.visible = true
	else:
		portrait.visible = false
	
	# Clear any existing choices
	_clear_choices()

func _on_choices_presented(choices: Array) -> void:
	_clear_choices()
	
	if choices.size() == 0:
		return
	
	choices_container.visible = true
	continue_indicator.visible = false
	
	for i in range(choices.size()):
		var button: Button = Button.new()
		button.text = choices[i]
		button.pressed.connect(_on_choice_selected.bind(i))
		choices_container.add_child(button)
	
	# Focus first choice
	if choices_container.get_child_count() > 0:
		var first_button: Button = choices_container.get_child(0) as Button
		first_button.grab_focus()

func _on_choice_selected(choice_index: int) -> void:
	DialogueManager.select_choice(choice_index)

func _clear_choices() -> void:
	for child in choices_container.get_children():
		child.queue_free()
	choices_container.visible = false
