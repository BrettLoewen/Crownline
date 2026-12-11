class_name ItemButton
extends PanelContainer


signal clicked(itemId: int)


@export var iconTexture: TextureRect
@export var nameLabel: RichTextLabel

var itemData: ItemData


func Setup(newItemData: ItemData) -> void:
	itemData = newItemData
	
	nameLabel.text = itemData.GetItemName()
	iconTexture.texture = itemData.GetItemIcon()


func _on_button_pressed() -> void:
	clicked.emit(itemData.id)
