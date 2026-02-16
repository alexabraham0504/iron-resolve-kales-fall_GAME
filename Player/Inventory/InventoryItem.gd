## InventoryItem.gd
## Represents an item stack in the player's inventory

extends Resource
class_name InventoryItem

@export var data: ItemData
@export var quantity := 1

func add(amount: int) -> int:
	if data == null:
		return amount
	var space: int = data.max_stack - quantity
	var to_add: int = min(space, amount)
	quantity += to_add
	return amount - to_add

func remove(amount: int) -> int:
	var to_remove: int = min(quantity, amount)
	quantity -= to_remove
	return to_remove
