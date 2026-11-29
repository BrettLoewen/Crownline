class_name UnitActionSelector
extends PanelContainer

signal movePressed
signal attackPressed
signal cancelPressed

@export var moveButton: Button
@export var attackButton: Button
@export var cancelButton: Button

func _on_move_button_pressed() -> void:
	movePressed.emit()


func _on_attack_button_pressed() -> void:
	attackPressed.emit()


func _on_cancel_button_pressed() -> void:
	cancelPressed.emit()
