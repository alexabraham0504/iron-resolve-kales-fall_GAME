# Skill Tree System

## Overview
A flexible skill tree and progression system allowing players to unlock passive bonuses, active abilities, and upgrades using XP.

## Components

### 1. SkillData.gd
Resource defining individual skills.

**Properties:**
- `id` - Unique identifier
- `display_name` - Name shown in UI
- `description` - Skill description
- `icon` - Skill icon texture
- `xp_cost` - XP required to unlock
- `required_skills` - Array of prerequisite skill IDs
- `skill_type` - PASSIVE, ACTIVE, or UPGRADE

**Stat Modifiers (Passive):**
- `health_bonus`
- `stamina_bonus`
- `damage_multiplier`
- `speed_multiplier`
- `stealth_bonus`

**Active Ability:**
- `ability_scene` - PackedScene to instantiate
- `cooldown` - Ability cooldown in seconds
- `stamina_cost` - Stamina cost to use

### 2. SkillTreeManager.gd (Autoload)
Manages skill unlocking and XP.

**Key Methods:**
- `add_xp(amount)` - Award XP to player
- `unlock_skill(skill_id)` - Unlock a skill
- `can_unlock_skill(skill_id)` - Check if skill can be unlocked
- `is_skill_unlocked(skill_id)` - Check if skill is unlocked
- `reset_skills()` - Refund all skills
- `save_progression()` / `load_progression()` - Persistence

**Signals:**
- `skill_unlocked(skill_id)`
- `xp_changed(new_xp)`
- `skill_tree_loaded`

### 3. SkillTreeUI.gd
UI for browsing and unlocking skills.

**Features:**
- Grid-based skill display
- Color-coded skill states (locked/unlockable/unlocked)
- Detail panel with description and requirements
- One-click unlock

## Setup Instructions

### 1. Add Autoload
In **Project Settings > Autoload**, add:
- `SkillTreeManager` → `res://Skills/SkillTreeManager.gd`

### 2. Create Skill Definitions Directory
Create folder: `res://Skills/Definitions/`

### 3. Create Skill Resources
1. In Godot, create new Resource
2. Set resource type to `SkillData`
3. Fill in properties
4. Save as `.tres` in `res://Skills/Definitions/`

### 4. Create SkillTreeUI Scene
Create a scene with this structure:
```
Control (SkillTreeUI.gd)
├─ Panel
│  ├─ Header (HBoxContainer)
│  │  └─ XPLabel (Label)
│  └─ Scroll (ScrollContainer)
│     └─ SkillGrid (GridContainer)
└─ DetailPanel (Panel)
   └─ VBox (VBoxContainer)
      ├─ NameLabel (Label)
      ├─ DescriptionLabel (RichTextLabel)
      ├─ CostLabel (Label)
      ├─ RequirementsLabel (Label)
      └─ UnlockButton (Button)
```

### 5. Add Input Action
In **Project Settings > Input Map**, add:
- `skill_tree` - Key to open skill tree (e.g., K or Tab)

### 6. Connect XP Gain
In your Player script:
```gdscript
func gain_xp(amount: int) -> void:
    xp += amount
    SkillTreeManager.add_xp(amount)
    xp_gained.emit(amount)
```

## Example Skill Definitions

### Passive Skill - Health Boost
```gdscript
# Create as SkillData resource
id = "health_boost_1"
display_name = "Vitality I"
description = "Increases maximum health by 25"
xp_cost = 100
skill_type = SkillType.PASSIVE
health_bonus = 25.0
```

### Passive Skill - Damage Boost (with prerequisite)
```gdscript
id = "damage_boost_1"
display_name = "Warrior's Strength"
description = "Increases damage by 20%"
xp_cost = 150
required_skills = ["health_boost_1"]
skill_type = SkillType.PASSIVE
damage_multiplier = 1.2
```

### Active Skill - Dash Ability
```gdscript
id = "dash_ability"
display_name = "Shadow Dash"
description = "Quickly dash forward, becoming briefly invulnerable"
xp_cost = 200
skill_type = SkillType.ACTIVE
ability_scene = preload("res://Abilities/DashAbility.tscn")
cooldown = 5.0
stamina_cost = 20.0
```

## Skill Tree Structure Example

```
Tier 1 (No Prerequisites):
├─ Health Boost I (100 XP)
├─ Stamina Boost I (100 XP)
└─ Stealth Training (100 XP)

Tier 2 (Requires Tier 1):
├─ Health Boost II (150 XP) - Requires: Health Boost I
├─ Damage Boost (150 XP) - Requires: Health Boost I
├─ Sprint Speed (150 XP) - Requires: Stamina Boost I
└─ Silent Takedown (150 XP) - Requires: Stealth Training

Tier 3 (Requires Tier 2):
├─ Berserker Mode (250 XP) - Requires: Damage Boost
├─ Shadow Dash (200 XP) - Requires: Sprint Speed
└─ Assassin's Mark (250 XP) - Requires: Silent Takedown
```

## Extending Player for Skills

Add these methods to your Player script:

```gdscript
# Multipliers for skills
var damage_multipliers: Array[float] = []
var speed_multipliers: Array[float] = []
var unlocked_abilities: Dictionary = {} # ability_id -> ability_data

func add_damage_multiplier(multiplier: float) -> void:
    damage_multipliers.append(multiplier)

func add_speed_multiplier(multiplier: float) -> void:
    speed_multipliers.append(multiplier)
    _recalculate_speeds()

func unlock_ability(ability_id: String, ability_scene: PackedScene, cooldown: float, stamina_cost: float) -> void:
    unlocked_abilities[ability_id] = {
        "scene": ability_scene,
        "cooldown": cooldown,
        "stamina_cost": stamina_cost,
        "current_cooldown": 0.0
    }

func get_total_damage_multiplier() -> float:
    var total: float = 1.0
    for mult in damage_multipliers:
        total *= mult
    return total

func _recalculate_speeds() -> void:
    var base_speed: float = 5.0
    var total_mult: float = 1.0
    for mult in speed_multipliers:
        total_mult *= mult
    move_speed = base_speed * total_mult
```

## Saving/Loading

The SkillTreeManager provides save/load methods:

```gdscript
# In SaveLoadManager
func save_game():
    var save_data = {
        # ... other data
        "skills": SkillTreeManager.save_progression()
    }
    # Save to file

func load_game(save_data: Dictionary):
    # ... load other data
    if save_data.has("skills"):
        SkillTreeManager.load_progression(save_data.skills)
```

## Tips

1. **Balance XP Costs**: Early skills should cost 100-150 XP, mid-tier 150-250 XP, late-game 250-500 XP
2. **Create Meaningful Choices**: Branch the tree so players must choose between different playstyles
3. **Visual Feedback**: Use icons and colors to make the tree visually appealing
4. **Test Prerequisites**: Ensure skill chains make logical sense
5. **Refund Option**: Consider adding a "reset skills" button for experimentation
