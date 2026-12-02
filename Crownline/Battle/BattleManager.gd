class_name BattleManager
extends Node3D

# Will be replaced later with proper map selection/generation logic
@export var battleMapScene: PackedScene
var battleMap: BattleMap

func Setup(attackingEmpire: String, targetCoords: Vector2i) -> void:
	print("Empire " + attackingEmpire + " is attacking " + str(targetCoords))
	
	battleMap = battleMapScene.instantiate() as BattleMap
	if battleMap != null:
		self.add_child(battleMap)
		battleMap.Setup()

func EndBattle() -> void:
	GameManager.instance.EndBattle()
