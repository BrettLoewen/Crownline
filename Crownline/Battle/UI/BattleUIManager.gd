class_name BattleUIManager
extends Control

@export var playerCommander: PlayerCommander
@export var battleManager: BattleManager
@export var unitActionSelector: UnitActionSelector
@export var selectedUnitDisplay: Control
@export var selectedUnitLabel: Label
@export var turnLabel: Label
@export var nextTurnButton: Button
@export var unitsLeftContainer: Container
@export var pauseMenu: BattlePauseMenu
@export var attackTargetDisplay: Control
@export var attackTargetLabel: Label

var isPaused: bool = false


func Setup() -> void:
	unitActionSelector.visible = false
	selectedUnitDisplay.visible = false
	attackTargetDisplay.visible = false
	UnpauseGame()

	playerCommander.unitSelected.connect(_on_player_commander_unit_selected)
	playerCommander.unitDeselected.connect(_on_player_commander_unit_deselected)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("Pause"):
		if isPaused:
			UnpauseGame()
		else:
			PauseGame()


func PauseGame() -> void:
	isPaused = true
	pauseMenu.visible = true
	pauseMenu.canAct = true


func UnpauseGame() -> void:
	isPaused = false
	pauseMenu.visible = false
	pauseMenu.canAct = false


# The player can only end their turn once all their units have acted (and finished walking)
func UpdateTurnDisplay() -> void:
	turnLabel.text = "Turn " + str(SaveDataManager.instance.battleTurn)
	var playerEmpireId: String = playerCommander.empire.empireId
	var canEndTurn: bool = battleManager.GetActiveEmpireId() == playerEmpireId and battleManager.CanEndBattleTurn(playerEmpireId)
	nextTurnButton.disabled = not canEndTurn or playerCommander.state == PlayerCommander.ControllerState.Walking


# One label per empire in the battle, showing how many of their units are still fighting
func UpdateUnitsLeftDisplay() -> void:
	for child: Node in unitsLeftContainer.get_children():
		unitsLeftContainer.remove_child(child)
		child.queue_free()

	for empireId: String in battleManager.battleEmpireIds:
		var label: Label = Label.new()
		var empireName: String = SaveDataManager.instance.GetEmpire(empireId).name
		label.text = "{0}: {1}".format([empireName, battleManager.GetBattleUnitsForEmpire(empireId).size()])
		unitsLeftContainer.add_child(label)


func ShowAttackTarget(unit: UnitData) -> void:
	attackTargetLabel.text = "Target: " + unit.name
	attackTargetDisplay.visible = true


func HideAttackTarget() -> void:
	attackTargetDisplay.visible = false


func _on_next_turn_button_pressed() -> void:
	battleManager.EndBattleTurn(playerCommander.empire.empireId)


func _on_pause_menu_resume_game() -> void:
	UnpauseGame()


func _on_player_commander_unit_selected(unit: UnitData) -> void:
	selectedUnitLabel.text = unit.name
	selectedUnitDisplay.visible = true


func _on_player_commander_unit_deselected() -> void:
	selectedUnitDisplay.visible = false


func _on_deselect_button_pressed() -> void:
	playerCommander.DeselectUnit()


func _on_unit_action_selector_move_pressed() -> void:
	playerCommander.UnitMoveAction()


func _on_unit_action_selector_attack_pressed() -> void:
	playerCommander.UnitAttackAction()


func _on_unit_action_selector_wait_pressed() -> void:
	playerCommander.UnitWaitAction()


func _on_unit_action_selector_cancel_pressed() -> void:
	playerCommander.CancelAction()
