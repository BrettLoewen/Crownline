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
	SetupOverworld()
	
	for e: EmpireData in SaveDataManager.instance.empires.values():
		var empire: Empire = empireScene.instantiate() as Empire
		if empire != null:
			empire.Setup(e.id, overworld)
			e.empire = empire
			empireParent.add_child(empire)
			empires.append(empire)
	
	AssignPlayerControllerEmpire()
	overworld.coreUIManager.Setup()
	
	if not overworld.coreUIManager.isLoaded:
		await overworld.coreUIManager.loaded
	
	# Only start the game if it hasn't already started in this save file
	if SaveDataManager.instance.turn == 0:
		SaveDataManager.instance.turn = 1
		GetActiveEmpire().StartTurn()
	else:
		overworld.coreUIManager.turnDisplay.DisplayActiveEmpire()
	
	loaded.emit()


func IsLoaded() -> bool:
	return overworld != null and overworld.loadedMap and overworld.coreUIManager.isLoaded


func SetupOverworld() -> void:
	overworld = overworldScene.instantiate() as OverworldManager
	self.add_child(overworld)
	
	if empires != null and empires.size() > 0:
		AssignPlayerControllerEmpire()
		overworld.coreUIManager.Setup()
		overworld.coreUIManager.turnDisplay.DisplayActiveEmpire()
	
		for e: EmpireData in SaveDataManager.instance.empires.values():
			e.empire.overworldManager = overworld


func AssignPlayerControllerEmpire() -> void:
	var playerEmpireId = SaveDataManager.instance.GetPlayerEmpireId()
	var playerEmpire = SaveDataManager.instance.GetEmpire(playerEmpireId).empire
	overworld.playerController.empire = playerEmpire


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
	
	overworld.queue_free()
	overworld = null
	
	battleManager = battleScene.instantiate() as BattleManager
	self.add_child(battleManager)
	
	battleManager.Setup(attackingEmpire, targetCoords)
	
	SceneManager.instance.loadingScreen.visible = false


func EndBattle() -> void:
	SceneManager.instance.loadingScreen.visible = true
	
	battleManager.queue_free()
	battleManager = null
	
	SetupOverworld()
	
	SceneManager.instance.loadingScreen.visible = false
	
