class_name Item
extends Resource


enum ITEM_TYPE {CONSUMABLE, WEAPON}


@export var name: String
@export var type: ITEM_TYPE
@export var icon: Texture2D
