## ItemPickup.gd
## Attach to: pickup scene root (Area3D)

extends Area3D
class_name ItemPickup

@export var item_data: ItemData
@export var amount := 1

signal picked_up(player: Node)

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if body == GameStateManager.get_player():
		var inventory: InventoryManager = body.get_node_or_null("Inventory")
		if inventory == null:
			return
		var leftover := inventory.add_item(item_data, amount)
		if leftover < amount:
			picked_up.emit(body)
			queue_free()

