class_name BattleManager
extends Node3D

# Will be replaced later with proper map selection logic
@export var battleMap: PackedScene

func Setup(attackingEmpire: String, targetCoords: Vector2i) -> void:
	print("Empire " + attackingEmpire + " is attacking " + str(targetCoords))
	
	var map = battleMap.instantiate()
	self.add_child(map)

func EndBattle() -> void:
	GameManager.instance.EndBattle()
