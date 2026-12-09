class_name BattleManager
extends Node3D

# Will be replaced later with proper map selection/generation logic
@export var battleMapScene: PackedScene
var battleMap: BattleMap

@export var unitParent: Node3D
@export var battleUnitScene: PackedScene

@export var playerCommander: PlayerCommander
@export var battleUI: BattleUIManager

# Every unit taking part in this battle
var battleUnits: Array[UnitData] = []
# Every empire with units in this battle, in turn order
var battleEmpireIds: Array[String] = []


func Setup(attackingEmpire: String, targetCoords: Vector2i) -> void:
	print("Empire " + attackingEmpire + " is attacking " + str(targetCoords))

	battleMap = battleMapScene.instantiate() as BattleMap
	if battleMap != null:
		self.add_child(battleMap)
		battleMap.Setup()

	# Setup the collider that will detect the player's mouse along the tilemap
	# The WorldBoundaryShape3D is infinite, so the PlayerCommander handles the filtering via the tilemap
	var collisionShape = CollisionShape3D.new()
	collisionShape.shape = WorldBoundaryShape3D.new()
	var staticBody = StaticBody3D.new()
	playerCommander.add_child(staticBody)
	staticBody.add_child(collisionShape)
	staticBody.input_event.connect(playerCommander.HandleMouseMeshInput)

	var saveData: SaveDataManager = SaveDataManager.instance
	playerCommander.empire = saveData.GetEmpire(saveData.GetPlayerEmpireId()).empire
	battleUI.Setup()

	# A battle that has already started (left via the main menu) picks up where it left off
	var isNewBattle: bool = saveData.battleTurn == 0
	if isNewBattle:
		SpawnNewUnits(attackingEmpire)
	else:
		SpawnSavedUnits()

	# Empires take their turns in the same order as in the overworld
	for empireId: String in saveData.GetEmpires().keys():
		if not GetBattleUnitsForEmpire(empireId).is_empty():
			battleEmpireIds.append(empireId)

	battleUI.UpdateUnitsLeftDisplay()

	if isNewBattle:
		saveData.battleTurn = 1
		saveData.battleActiveEmpireIndex = 0
		StartBattleTurn()
	else:
		battleUI.UpdateTurnDisplay()


#region Units
# For now every unit fights. The attackers start on the attacker spawn points, everyone else defends.
func SpawnNewUnits(attackingEmpire: String) -> void:
	var attackerSpawnIndex: int = 0
	var defenderSpawnIndex: int = 0

	for unit: UnitData in SaveDataManager.instance.GetUnits().values():
		var spawnPoints: Array[Vector2i]
		var spawnIndex: int
		if unit.empire == attackingEmpire:
			spawnPoints = battleMap.attackerSpawnPoints
			spawnIndex = attackerSpawnIndex
			attackerSpawnIndex += 1
		else:
			spawnPoints = battleMap.defenderSpawnPoints
			spawnIndex = defenderSpawnIndex
			defenderSpawnIndex += 1

		if spawnIndex >= spawnPoints.size():
			printerr("Not enough spawn points for " + unit.name + " to join the battle!")
			continue

		unit.battleCoords = spawnPoints[spawnIndex]
		unit.battleHasActed = false
		SpawnUnit(unit)


# Puts every unit back where it was saved
func SpawnSavedUnits() -> void:
	for unit: UnitData in SaveDataManager.instance.GetUnits().values():
		SpawnUnit(unit)


func SpawnUnit(unit: UnitData) -> void:
	var battleUnit: BattleUnit = battleUnitScene.instantiate() as BattleUnit
	battleUnit.unitData = unit
	battleUnit.battleManager = self
	unit.battleUnit = battleUnit
	battleUnit.position = battleMap.CoordsToPositionCenter(unit.battleCoords)
	unitParent.add_child(battleUnit)
	# Setup after adding to the tree so the animator's nodes are ready
	battleUnit.Setup(unit.appearanceData)
	battleUnits.append(unit)

	if unit.empire == playerCommander.empire.empireId:
		battleUnit.finishedWalking.connect(playerCommander.UnitFinishedWalking.bind(unit))


func GetUnitAt(coords: Vector2i) -> UnitData:
	for unit: UnitData in battleUnits:
		if unit.battleCoords == coords:
			return unit
	return null


func GetBattleUnitsForEmpire(empireId: String) -> Array[UnitData]:
	var empireUnits: Array[UnitData] = []
	for unit: UnitData in battleUnits:
		if unit.empire == empireId:
			empireUnits.append(unit)
	return empireUnits


# Allied units can move through each other. There will eventually be alliances between empires,
# but for now an empire is only allied with itself.
func IsAlliedUnit(unit: UnitData, otherUnit: UnitData) -> bool:
	return AreEmpiresAllied(unit.empire, otherUnit.empire)


func AreEmpiresAllied(empireId: String, otherEmpireId: String) -> bool:
	return empireId == otherEmpireId
#endregion


#region Turns
func GetActiveEmpireId() -> String:
	return battleEmpireIds[SaveDataManager.instance.battleActiveEmpireIndex]


func StartBattleTurn() -> void:
	var empireId: String = GetActiveEmpireId()

	# Tell all of the empire's units they can act again
	for unit: UnitData in GetBattleUnitsForEmpire(empireId):
		unit.battleHasActed = false

	battleUI.UpdateTurnDisplay()

	# The AI doesn't do anything in battles yet, so it skips its turn
	if empireId != playerCommander.empire.empireId:
		for unit: UnitData in GetBattleUnitsForEmpire(empireId):
			unit.battleHasActed = true
		EndBattleTurn(empireId)


func EndBattleTurn(empireId: String) -> void:
	# Only the active empire can end their turn, and only once all their units have acted
	if GetActiveEmpireId() != empireId or not CanEndBattleTurn(empireId):
		return

	var saveData: SaveDataManager = SaveDataManager.instance
	saveData.battleActiveEmpireIndex += 1
	if saveData.battleActiveEmpireIndex >= battleEmpireIds.size():
		saveData.battleActiveEmpireIndex = 0
		saveData.battleTurn += 1
	StartBattleTurn()


func CanEndBattleTurn(empireId: String) -> bool:
	for unit: UnitData in GetBattleUnitsForEmpire(empireId):
		if not unit.battleHasActed:
			return false
	return true
#endregion


func EndBattle() -> void:
	GameManager.instance.EndBattle()
