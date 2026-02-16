## SkillTreeUI.gd
## UI for displaying and unlocking skills

extends Control

@onready var skill_grid: GridContainer = $Panel/Scroll/SkillGrid
@onready var xp_label: Label = $Panel/Header/XPLabel
@onready var detail_panel: Panel = $DetailPanel
@onready var detail_name: Label = $DetailPanel/VBox/NameLabel
@onready var detail_description: RichTextLabel = $DetailPanel/VBox/DescriptionLabel
@onready var detail_cost: Label = $DetailPanel/VBox/CostLabel
@onready var detail_requirements: Label = $DetailPanel/VBox/RequirementsLabel
@onready var unlock_button: Button = $DetailPanel/VBox/UnlockButton

var skill_buttons: Dictionary = {} # skill_id -> SkillButton
var selected_skill: SkillData = null

func _ready() -> void:
	visible = false
	detail_panel.visible = false
	
	# Connect to SkillTreeManager
	SkillTreeManager.skill_tree_loaded.connect(_on_skill_tree_loaded)
	SkillTreeManager.skill_unlocked.connect(_on_skill_unlocked)
	SkillTreeManager.xp_changed.connect(_on_xp_changed)
	
	unlock_button.pressed.connect(_on_unlock_button_pressed)
	
	# Initial load
	if SkillTreeManager.all_skills.size() > 0:
		_populate_skill_tree()
	
	_update_xp_display()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("skill_tree"):
		toggle_visibility()

func toggle_visibility() -> void:
	visible = not visible
	
	if visible:
		GameStateManager.change_state(GameStateManager.GameState.PAUSED)
		_refresh_all_skills()
	else:
		GameStateManager.change_state(GameStateManager.GameState.PLAYING)
		detail_panel.visible = false

func _on_skill_tree_loaded() -> void:
	_populate_skill_tree()

func _populate_skill_tree() -> void:
	# Clear existing buttons
	for child in skill_grid.get_children():
		child.queue_free()
	skill_buttons.clear()
	
	# Create button for each skill
	var skills: Array[SkillData] = SkillTreeManager.get_all_skills()
	for skill in skills:
		var button: Button = Button.new()
		button.custom_minimum_size = Vector2(100, 100)
		button.text = skill.display_name
		button.pressed.connect(_on_skill_button_pressed.bind(skill))
		
		# Visual styling based on state
		_update_skill_button_state(button, skill)
		
		skill_grid.add_child(button)
		skill_buttons[skill.id] = button

func _on_skill_button_pressed(skill: SkillData) -> void:
	selected_skill = skill
	_show_skill_details(skill)

func _show_skill_details(skill: SkillData) -> void:
	detail_panel.visible = true
	detail_name.text = skill.display_name
	detail_description.text = skill.description
	detail_cost.text = "Cost: " + str(skill.xp_cost) + " XP"
	
	# Show requirements
	if skill.required_skills.size() > 0:
		var req_text: String = "Requires: "
		for i in range(skill.required_skills.size()):
			var req_skill: SkillData = SkillTreeManager.get_skill(skill.required_skills[i])
			if req_skill:
				req_text += req_skill.display_name
				if i < skill.required_skills.size() - 1:
					req_text += ", "
		detail_requirements.text = req_text
		detail_requirements.visible = true
	else:
		detail_requirements.visible = false
	
	# Update unlock button
	var can_unlock: bool = SkillTreeManager.can_unlock_skill(skill.id)
	var is_unlocked: bool = SkillTreeManager.is_skill_unlocked(skill.id)
	
	if is_unlocked:
		unlock_button.text = "UNLOCKED"
		unlock_button.disabled = true
	elif can_unlock:
		unlock_button.text = "UNLOCK"
		unlock_button.disabled = false
	else:
		unlock_button.text = "LOCKED"
		unlock_button.disabled = true

func _on_unlock_button_pressed() -> void:
	if selected_skill == null:
		return
	
	if SkillTreeManager.unlock_skill(selected_skill.id):
		_show_skill_details(selected_skill) # Refresh details
		print("Unlocked skill: " + selected_skill.display_name)

func _on_skill_unlocked(skill_id: String) -> void:
	_refresh_all_skills()

func _on_xp_changed(new_xp: int) -> void:
	_update_xp_display()
	_refresh_all_skills()

func _update_xp_display() -> void:
	xp_label.text = "XP: " + str(SkillTreeManager.available_xp)

func _refresh_all_skills() -> void:
	for skill_id in skill_buttons.keys():
		var button: Button = skill_buttons[skill_id]
		var skill: SkillData = SkillTreeManager.get_skill(skill_id)
		if skill:
			_update_skill_button_state(button, skill)

func _update_skill_button_state(button: Button, skill: SkillData) -> void:
	var is_unlocked: bool = SkillTreeManager.is_skill_unlocked(skill.id)
	var can_unlock: bool = SkillTreeManager.can_unlock_skill(skill.id)
	
	if is_unlocked:
		button.modulate = Color(0.5, 1.0, 0.5) # Green tint
	elif can_unlock:
		button.modulate = Color(1.0, 1.0, 0.5) # Yellow tint
	else:
		button.modulate = Color(0.5, 0.5, 0.5) # Gray tint
