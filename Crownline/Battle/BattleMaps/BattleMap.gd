class_name BattleMap
extends Node3D

var tilemap: Dictionary[Vector2i, bool] = {}

var tilemapStartingPosition: Vector3 = Vector3(-21, 0, -21)
var tileSize: Vector2 = Vector2(2.0, 2.0)

func Setup() -> void:
	GenerateTilemapV1()

func GenerateTilemapV1() -> void:
	var mapSizeX = 20
	var mapSizeZ = 25
	
	for x in mapSizeX:
		for z in mapSizeZ:
			tilemap.set(Vector2i(x, z), true)
