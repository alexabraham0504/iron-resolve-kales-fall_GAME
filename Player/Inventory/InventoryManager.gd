## InventoryManager.gd
## Attach to Player -> Inventory node

extends Node
class_name InventoryManager

@export var slot_count := 12

var slots: Array[InventoryItem] = []

signal inventory_changed
signal item_used(item_id: String, quantity: int)

func _ready() -> void:
	slots.resize(slot_count)

func add_item(item_data: ItemData, amount := 1) -> int:
	if item_data == null or amount <= 0:
		return amount
	var remaining: int = amount
	# Try to stack
	for i in range(slots.size()):
		var slot: InventoryItem = slots[i]
		if slot != null and slot.data == item_data and slot.quantity < slot.data.max_stack:
			remaining = slot.add(remaining)
			if remaining <= 0:
				inventory_changed.emit()
				return 0
	# Try empty slot
	for i in range(slots.size()):
		if slots[i] == null:
			var new_item: InventoryItem = InventoryItem.new()
			new_item.data = item_data
			var fill: int = min(item_data.max_stack, remaining)
			new_item.quantity = fill
			slots[i] = new_item
			remaining -= fill
			if remaining <= 0:
				inventory_changed.emit()
				return 0
	inventory_changed.emit()
	return remaining

func remove_item(item_id: String, amount := 1) -> int:
	var remaining: int = amount
	for i in range(slots.size()):
		var slot: InventoryItem = slots[i]
		if slot != null and slot.data.id == item_id:
			var removed: int = slot.remove(remaining)
			remaining -= removed
			if slot.quantity <= 0:
				slots[i] = null
			if remaining <= 0:
				inventory_changed.emit()
				return 0
	inventory_changed.emit()
	return remaining

func use_item(item_id: String) -> bool:
	for i in range(slots.size()):
		var slot: InventoryItem = slots[i]
		if slot != null and slot.data.id == item_id:
			_apply_item_effect(slot.data)
			slot.remove(1)
			if slot.quantity <= 0:
				slots[i] = null
			inventory_changed.emit()
			item_used.emit(item_id, 1)
			return true
	return false

func _apply_item_effect(data: ItemData) -> void:
	var player: CharacterBody3D = GameStateManager.get_player()
	if player == null:
		return
	if data.heal_amount > 0:
		player.heal(data.heal_amount)
	if data.stamina_amount > 0:
		player.stamina = min(player.max_stamina, player.stamina + data.stamina_amount)
		player.stamina_changed.emit(player.stamina, player.max_stamina)
