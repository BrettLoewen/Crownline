class_name BattleUIManager
extends Control

@export var playerCommander: PlayerCommander
@export var battleManager: BattleManager
@export var unitActionSelector: UnitActionSelector
@export var selectedUnitDisplay: Control
@export var selectedUnitLabel: Label
@export var turnLabel: Label
@export var nextTurnButton: Button


func Setup() -> void:
	unitActionSelector.visible = false
	selectedUnitDisplay.visible = false

	playerCommander.unitSelected.connect(_on_player_commander_unit_selected)
	playerCommander.unitDeselected.connect(_on_player_commander_unit_deselected)


# The player can only end their turn once all their units have acted (and finished walking)
func UpdateTurnDisplay() -> void:
	turnLabel.text = "Turn " + str(SaveDataManager.instance.battleTurn)
	var playerEmpireId: String = playerCommander.empire.empireId
	var canEndTurn: bool = battleManager.GetActiveEmpireId() == playerEmpireId and battleManager.CanEndBattleTurn(playerEmpireId)
	nextTurnButton.disabled = not canEndTurn or playerCommander.state == PlayerCommander.ControllerState.Walking


func _on_next_turn_button_pressed() -> void:
	battleManager.EndBattleTurn(playerCommander.empire.empireId)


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
