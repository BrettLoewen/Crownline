class_name UnitActionSelector
extends PanelContainer

# Shared by the overworld and battle scenes. Each scene only shows the actions that make sense for it.

signal movePressed
signal waitPressed
signal attackPressed
signal cancelPressed

@export var moveButton: Button
@export var waitButton: Button
@export var attackButton: Button
@export var cancelButton: Button


# Cancel is always available, the rest depend on the chosen target
func ShowActions(showMove: bool, showWait: bool, showAttack: bool) -> void:
	moveButton.visible = showMove
	waitButton.visible = showWait
	attackButton.visible = showAttack
	cancelButton.visible = true
	visible = true


func _on_move_button_pressed() -> void:
	movePressed.emit()


func _on_wait_button_pressed() -> void:
	waitPressed.emit()


func _on_attack_button_pressed() -> void:
	attackPressed.emit()


func _on_cancel_button_pressed() -> void:
	cancelPressed.emit()
