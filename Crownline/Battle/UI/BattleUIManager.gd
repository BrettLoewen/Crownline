class_name BattleUIManager
extends Control

@export var playerCommander: PlayerCommander
@export var unitActionSelector: UnitActionSelector
@export var selectedUnitDisplay: Control
@export var selectedUnitLabel: Label


func Setup() -> void:
	unitActionSelector.visible = false
	selectedUnitDisplay.visible = false

	playerCommander.unitSelected.connect(_on_player_commander_unit_selected)
	playerCommander.unitDeselected.connect(_on_player_commander_unit_deselected)


func _on_player_commander_unit_selected(unit: UnitData) -> void:
	selectedUnitLabel.text = unit.name
	selectedUnitDisplay.visible = true


func _on_player_commander_unit_deselected() -> void:
	selectedUnitDisplay.visible = false


func _on_deselect_button_pressed() -> void:
	playerCommander.DeselectUnit()


func _on_unit_action_selector_move_pressed() -> void:
	playerCommander.UnitMoveAction()


func _on_unit_action_selector_wait_pressed() -> void:
	playerCommander.UnitWaitAction()


func _on_unit_action_selector_cancel_pressed() -> void:
	playerCommander.CancelAction()
