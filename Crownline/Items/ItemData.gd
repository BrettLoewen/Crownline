class_name ItemData
extends RefCounted


var id: int
var item: Item


func _init(newId: int, newItem: Item) -> void:
	id = newId
	item = newItem


func GetItemName() -> String:
	return item.name


func GetItemType() -> Item.ITEM_TYPE:
	return item.type
