class_name UnitControlUI
extends MarginContainer

signal closeClicked
signal unitUpdated

@export var unitNameLabel: RichTextLabel
@export var unitInventoryParent: Control
@export var empireInventoryParent: Control
@export var itemButtonScene: PackedScene

@export var itemNameLabel: RichTextLabel
@export var equipButton: Button
@export var unequipButton: Button
@export var giveButton: Button
@export var takeButton: Button
@export var cancelButton: Button

var selectedItemId: int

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
		itemButton.clicked.connect(_on_item_button_clicked)
		unitInventoryParent.add_child(itemButton)
	
	for empireItemId: int in SaveDataManager.instance.GetItemsOfEmpire("Player"):
		var itemData: ItemData = SaveDataManager.instance.GetItemById(empireItemId)
		
		# Don't show items for the selected unit as the empire's items
		if itemData.unitId == unitData.name:
			continue
		
		var itemButton: ItemButton = itemButtonScene.instantiate()
		itemButton.Setup(itemData)
		itemButton.clicked.connect(_on_item_button_clicked)
		empireInventoryParent.add_child(itemButton)
	
	SetupSelectedItemDetails()

func Refresh() -> void:
	Setup(unitData)


func SetupSelectedItemDetails() -> void:
	itemNameLabel.visible = false
	equipButton.visible = false
	unequipButton.visible = false
	giveButton.visible = false
	takeButton.visible = false
	cancelButton.visible = false
	
	if selectedItemId > 0:
		var itemData: ItemData = SaveDataManager.instance.GetItemById(selectedItemId)
		
		itemNameLabel.visible = true
		itemNameLabel.text = itemData.GetItemName()
		
		cancelButton.visible = true
		
		if itemData.unitId == unitData.name:
			equipButton.visible = true
			unequipButton.visible = true
			giveButton.visible = true
		else:
			takeButton.visible = true


func _on_close_button_pressed() -> void:
	selectedItemId = 0
	closeClicked.emit()


func _on_item_button_clicked(itemId: int) -> void:
	selectedItemId = itemId
	SetupSelectedItemDetails()


func _on_equip_button_pressed() -> void:
	print("Equip")


func _on_unequip_button_pressed() -> void:
	print("Unequip")


func _on_give_button_pressed() -> void:
	SaveDataManager.instance.AssignItemToEmpire(selectedItemId, unitData.empire)
	Refresh()


func _on_take_button_pressed() -> void:
	SaveDataManager.instance.AssignItemToUnit(selectedItemId, unitData.name)
	Refresh()


func _on_cancel_button_pressed() -> void:
	selectedItemId = 0
	SetupSelectedItemDetails()
