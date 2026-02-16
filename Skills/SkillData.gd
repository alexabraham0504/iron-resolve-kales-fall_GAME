## SkillData.gd
## Resource defining a single skill/ability

extends Resource
class_name SkillData

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var icon: Texture2D = null
@export var xp_cost: int = 100
@export var required_skills: Array[String] = [] # IDs of prerequisite skills
@export var skill_type: SkillType = SkillType.PASSIVE

enum SkillType {
	PASSIVE,    # Permanent stat boost
	ACTIVE,     # Unlocks new ability
	UPGRADE     # Improves existing ability
}

## Stat modifications (for passive skills)
@export_group("Stat Modifiers")
@export var health_bonus: float = 0.0
@export var stamina_bonus: float = 0.0
@export var damage_multiplier: float = 1.0
@export var speed_multiplier: float = 1.0
@export var stealth_bonus: float = 0.0

## Active ability properties
@export_group("Active Ability")
@export var ability_scene: PackedScene = null
@export var cooldown: float = 0.0
@export var stamina_cost: float = 0.0

func can_unlock(unlocked_skills: Array[String], current_xp: int) -> bool:
	# Check XP requirement
	if current_xp < xp_cost:
		return false
	
	# Check prerequisites
	for req_id in required_skills:
		if not unlocked_skills.has(req_id):
			return false
	
	return true

func apply_to_player(player: Node) -> void:
	if player == null:
		return
	
	match skill_type:
		SkillType.PASSIVE:
			_apply_passive_bonuses(player)
		SkillType.ACTIVE:
			_unlock_active_ability(player)
		SkillType.UPGRADE:
			_apply_upgrade(player)

func _apply_passive_bonuses(player: Node) -> void:
	if health_bonus > 0:
		player.max_health += health_bonus
		player.health = min(player.health + health_bonus, player.max_health)
	
	if stamina_bonus > 0:
		player.max_stamina += stamina_bonus
		player.stamina = min(player.stamina + stamina_bonus, player.max_stamina)
	
	if damage_multiplier != 1.0:
		if player.has_method("add_damage_multiplier"):
			player.add_damage_multiplier(damage_multiplier)
	
	if speed_multiplier != 1.0:
		if player.has_method("add_speed_multiplier"):
			player.add_speed_multiplier(speed_multiplier)

func _unlock_active_ability(player: Node) -> void:
	if ability_scene == null:
		return
	
	if player.has_method("unlock_ability"):
		player.unlock_ability(id, ability_scene, cooldown, stamina_cost)

func _apply_upgrade(player: Node) -> void:
	if player.has_method("upgrade_ability"):
		player.upgrade_ability(id)
