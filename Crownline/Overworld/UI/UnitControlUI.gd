class_name UnitControlUI
extends MarginContainer

signal closeClicked
signal unitUpdated

@export var unitNameLabel: RichTextLabel
@export var unitInventoryParent: Control
@export var empireInventoryParent: Control
@export var itemButtonScene: PackedScene

var unitData: UnitData

func Setup(newUnitData: UnitData) -> void:
	unitData = newUnitData
	unitNameLabel.text = unitData.name
	
	# Detach as well as free so the old buttons are gone from the layout immediately
	for child: Node in unitInventoryParent.get_children():
		unitInventoryParent.remove_child(child)
		child.queue_free()
	for child: Node in empireInventoryParent.get_children():
		empireInventoryParent.remove_child(child)
		child.queue_free()
	
	for unitItemId: int in SaveDataManager.instance.GetItemsOfUnit(unitData.name):
		var itemButton: ItemButton = itemButtonScene.instantiate()
		itemButton.Setup(SaveDataManager.instance.GetItemById(unitItemId))
		unitInventoryParent.add_child(itemButton)
	
	for empireItemId: int in SaveDataManager.instance.GetItemsOfEmpire("Player"):
		var itemButton: ItemButton = itemButtonScene.instantiate()
		itemButton.Setup(SaveDataManager.instance.GetItemById(empireItemId))
		empireInventoryParent.add_child(itemButton)

func Refresh() -> void:
	Setup(unitData)
	pass


func _on_close_button_pressed() -> void:
	closeClicked.emit()


func _on_equip_button_pressed() -> void:
	pass # Replace with function body.


func _on_unequip_button_pressed() -> void:
	pass # Replace with function body.


func _on_give_button_pressed() -> void:
	pass # Replace with function body.


func _on_take_button_pressed() -> void:
	pass # Replace with function body.


func _on_cancel_button_pressed() -> void:
	pass # Replace with function body.
