class_name BattleUnit
extends Node3D

#signal finishedWalking

var unitData: UnitData

@export var unitAnimator: UnitAnimator


func Setup(appearanceData: Array[String]) -> void:
	unitAnimator.SetupModularCharacter(appearanceData)


func CalculateWalkableTiles() -> void:
	pass
