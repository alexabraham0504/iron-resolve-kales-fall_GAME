extends Control

@export var slot_scene: PackedScene

@onready var grid: GridContainer = $Panel/Margin/Grid
var inventory: InventoryManager

func _ready() -> void:
	visible = false
	var player: CharacterBody3D = GameStateManager.get_player()
	if player:
		inventory = player.get_node_or_null("Inventory")
	if inventory:
		inventory.inventory_changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	if inventory == null:
		return
	for child in grid.get_children():
		child.queue_free()
	for slot in inventory.slots:
		var button: Button = Button.new()
		button.text = slot.data.display_name + " x" + str(slot.quantity) if (slot != null and slot.data != null) else "-"
		button.disabled = true
		grid.add_child(button)
