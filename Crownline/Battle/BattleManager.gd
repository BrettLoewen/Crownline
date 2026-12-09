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

	playerCommander.empire = GameManager.instance.GetActiveEmpire()
	battleUI.Setup()

	var unit = SaveDataManager.instance.units.values()[0]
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


func EndBattle() -> void:
	GameManager.instance.EndBattle()
