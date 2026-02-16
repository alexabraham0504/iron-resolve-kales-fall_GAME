## SkillTreeManager.gd
## Singleton managing skill unlocks and progression

extends Node

var all_skills: Dictionary = {} # skill_id -> SkillData
var unlocked_skills: Array[String] = []
var available_xp: int = 0

signal skill_unlocked(skill_id: String)
signal xp_changed(new_xp: int)
signal skill_tree_loaded

func _ready() -> void:
	_load_skill_tree()

func _load_skill_tree() -> void:
	# Load all skill resources from Skills folder
	var skills_path: String = "res://Skills/Definitions/"
	var dir: DirAccess = DirAccess.open(skills_path)
	
	if dir == null:
		push_warning("Skills directory not found: " + skills_path)
		return
	
	dir.list_dir_begin()
	var file_name: String = dir.get_next()
	
	while file_name != "":
		if file_name.ends_with(".tres") or file_name.ends_with(".res"):
			var skill: SkillData = load(skills_path + file_name)
			if skill:
				all_skills[skill.id] = skill
		file_name = dir.get_next()
	
	dir.list_dir_end()
	skill_tree_loaded.emit()
	print("Loaded " + str(all_skills.size()) + " skills")

func add_xp(amount: int) -> void:
	available_xp += amount
	xp_changed.emit(available_xp)

func spend_xp(amount: int) -> bool:
	if available_xp < amount:
		return false
	
	available_xp -= amount
	xp_changed.emit(available_xp)
	return true

func can_unlock_skill(skill_id: String) -> bool:
	if not all_skills.has(skill_id):
		return false
	
	if unlocked_skills.has(skill_id):
		return false # Already unlocked
	
	var skill: SkillData = all_skills[skill_id]
	return skill.can_unlock(unlocked_skills, available_xp)

func unlock_skill(skill_id: String) -> bool:
	if not can_unlock_skill(skill_id):
		return false
	
	var skill: SkillData = all_skills[skill_id]
	
	# Spend XP
	if not spend_xp(skill.xp_cost):
		return false
	
	# Unlock skill
	unlocked_skills.append(skill_id)
	
	# Apply to player
	var player: Node = GameStateManager.get_player()
	if player:
		skill.apply_to_player(player)
	
	skill_unlocked.emit(skill_id)
	return true

func is_skill_unlocked(skill_id: String) -> bool:
	return unlocked_skills.has(skill_id)

func get_skill(skill_id: String) -> SkillData:
	return all_skills.get(skill_id, null)

func get_all_skills() -> Array[SkillData]:
	var skills: Array[SkillData] = []
	for skill in all_skills.values():
		skills.append(skill)
	return skills

func get_unlockable_skills() -> Array[SkillData]:
	var skills: Array[SkillData] = []
	for skill_id in all_skills.keys():
		if can_unlock_skill(skill_id):
			skills.append(all_skills[skill_id])
	return skills

func reset_skills() -> void:
	# Refund all XP
	for skill_id in unlocked_skills:
		var skill: SkillData = all_skills.get(skill_id, null)
		if skill:
			available_xp += skill.xp_cost
	
	unlocked_skills.clear()
	xp_changed.emit(available_xp)

func save_progression() -> Dictionary:
	return {
		"unlocked_skills": unlocked_skills,
		"available_xp": available_xp
	}

func load_progression(data: Dictionary) -> void:
	unlocked_skills = data.get("unlocked_skills", [])
	available_xp = data.get("available_xp", 0)
	
	# Reapply all unlocked skills to player
	var player: Node = GameStateManager.get_player()
	if player:
		for skill_id in unlocked_skills:
			var skill: SkillData = all_skills.get(skill_id, null)
			if skill:
				skill.apply_to_player(player)
	
	xp_changed.emit(available_xp)
