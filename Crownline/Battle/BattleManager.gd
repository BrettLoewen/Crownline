class_name BattleManager
extends Node3D

# Will be replaced later with proper map selection/generation logic
@export var battleMapScene: PackedScene
var battleMap: BattleMap

@export var unitParent: Node3D
@export var battleUnitScene: PackedScene

@export var playerCommander: PlayerCommander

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
	
	var unit = SaveDataManager.instance.units.values()[0]
	var battleUnit = battleUnitScene.instantiate()
	battleUnit.unitData = unit
	battleUnit.Setup(unit.appearanceData)
	unit.battleUnit = battleUnit
	battleUnit.position = battleMap.CoordsToPositionCenter(unit.battleCoords)
	unitParent.add_child(battleUnit)

func EndBattle() -> void:
	GameManager.instance.EndBattle()
