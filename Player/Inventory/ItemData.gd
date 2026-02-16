## ItemData.gd
## Resource representing an item definition

extends Resource
class_name ItemData

@export var id: String
@export var display_name: String
@export var description: String
@export var icon: Texture2D
@export var max_stack := 1
@export var consumable := false
@export var heal_amount := 0
@export var stamina_amount := 0

