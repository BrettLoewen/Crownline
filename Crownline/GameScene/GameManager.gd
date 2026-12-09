class_name GameManager
extends Node3D

signal loaded

static var instance: GameManager

@export var overworldScene: PackedScene
var overworld: OverworldManager

@export var battleScene: PackedScene
var battleManager: BattleManager

@export var empireScene: PackedScene
@export var empireParent: Node3D
var empires: Array[Empire]


func _init() -> void:
	instance = self


func _ready() -> void:
	CreateEmpires()

	# Leaving to the main menu in the middle of a battle comes back to that battle
	if SaveDataManager.instance.inBattle:
		LoadBattle()
	else:
		await SetupOverworld()

	loaded.emit()


func IsLoaded() -> bool:
	if battleManager != null:
		return true
	return overworld != null and overworld.loadedMap and overworld.coreUIManager.isLoaded


# Empires exist for the whole game, whether it is showing the overworld or a battle
func CreateEmpires() -> void:
	for e: EmpireData in SaveDataManager.instance.empires.values():
		var empire: Empire = empireScene.instantiate() as Empire
		if empire != null:
			empire.Setup(e.id, null)
			e.empire = empire
			empireParent.add_child(empire)
			empires.append(empire)


func SetupOverworld() -> void:
	overworld = overworldScene.instantiate() as OverworldManager
	self.add_child(overworld)

	for empire: Empire in empires:
		empire.overworldManager = overworld

	AssignPlayerControllerEmpire()
	GetPlayerEmpire().UpdateCommodityTurnProfits()
	overworld.coreUIManager.Setup()

	if not overworld.coreUIManager.isLoaded:
		await overworld.coreUIManager.loaded

	# Only start the game if it hasn't already started in this save file
	if SaveDataManager.instance.turn == 0:
		SaveDataManager.instance.turn = 1
		GetActiveEmpire().StartTurn()
	else:
		overworld.coreUIManager.turnDisplay.DisplayActiveEmpire()


func AssignPlayerControllerEmpire() -> void:
	overworld.playerController.empire = GetPlayerEmpire()


func GetPlayerEmpire() -> Empire:
	var playerEmpireId = SaveDataManager.instance.GetPlayerEmpireId()
	return SaveDataManager.instance.GetEmpire(playerEmpireId).empire


func GetActiveEmpire() -> Empire:
	return empires[SaveDataManager.instance.activeEmpireIndex]


func EndTurn(empireId: String) -> void:
	# Only the current active empire can end their turn
	if GetActiveEmpire().empireId != empireId:
		return

	var empire = SaveDataManager.instance.GetEmpire(empireId).empire

	# If the empire has completed all mandatory actions for their turn, start the next empire's turn
	if empire.CanEndTurn():
		SaveDataManager.instance.activeEmpireIndex += 1
		if SaveDataManager.instance.activeEmpireIndex >= empires.size():
			SaveDataManager.instance.activeEmpireIndex = 0
			SaveDataManager.instance.turn += 1
		GetActiveEmpire().StartTurn()


func TriggerBattle(attackingEmpire: String, targetCoords: Vector2i) -> void:
	SceneManager.instance.loadingScreen.visible = true

	# Remember the battle so it can be returned to after leaving to the main menu
	var saveData: SaveDataManager = SaveDataManager.instance
	saveData.inBattle = true
	saveData.battleAttackingEmpire = attackingEmpire
	saveData.battleTargetCoords = targetCoords
	saveData.battleTurn = 0

	overworld.queue_free()
	overworld = null
	for empire: Empire in empires:
		empire.overworldManager = null

	LoadBattle()

	SceneManager.instance.loadingScreen.visible = false


# Starts the battle in the save data, either from the beginning or from where it was left off
func LoadBattle() -> void:
	var saveData: SaveDataManager = SaveDataManager.instance
	battleManager = battleScene.instantiate() as BattleManager
	self.add_child(battleManager)
	battleManager.Setup(saveData.battleAttackingEmpire, saveData.battleTargetCoords)


# Called when a battle is over (or retreated from), returning to the overworld
func EndBattle() -> void:
	SceneManager.instance.loadingScreen.visible = true

	SaveDataManager.instance.inBattle = false
	SaveDataManager.instance.battleTurn = 0

	battleManager.queue_free()
	battleManager = null
	for unit: UnitData in SaveDataManager.instance.GetUnits().values():
		unit.battleUnit = null

	await SetupOverworld()

	SceneManager.instance.loadingScreen.visible = false
