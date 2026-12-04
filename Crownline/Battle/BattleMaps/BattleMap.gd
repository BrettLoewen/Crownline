class_name BattleMap
extends Node3D

# Improve with more tile data in the future
var tilemap: Dictionary[Vector2i, bool] = {}

var tilemapStartingPosition: Vector3 = Vector3(-21, 0, -21)
var tileSize: Vector2 = Vector2(2.0, 2.0)
var tilemapSizeX: int = 20
var tilemapSizeZ: int = 25


func Setup() -> void:
	GenerateTilemapV1()


func GenerateTilemapV1() -> void:
	for x in tilemapSizeX:
		for z in tilemapSizeZ:
			# Wall but not gate
			if (z == 12 or z == 13) and x != 10:
				tilemap[Vector2i(x, z)] = false
			else:
				tilemap[Vector2i(x, z)] = true
	
	# Tent
	tilemap[Vector2i(16,0)] = false
	tilemap[Vector2i(16,1)] = false
	tilemap[Vector2i(17,0)] = false
	tilemap[Vector2i(17,1)] = false
	
	# Carts
	tilemap[Vector2i(8,4)] = false
	tilemap[Vector2i(9,4)] = false
	tilemap[Vector2i(12,8)] = false
	tilemap[Vector2i(12,9)] = false
	tilemap[Vector2i(6,17)] = false
	tilemap[Vector2i(6,18)] = false
	tilemap[Vector2i(7,17)] = false
	tilemap[Vector2i(7,18)] = false
	
	# Trees
	tilemap[Vector2i(2,1)] = false
	tilemap[Vector2i(3,2)] = false
	tilemap[Vector2i(3,9)] = false
	tilemap[Vector2i(15,7)] = false
	tilemap[Vector2i(16,14)] = false
	tilemap[Vector2i(2,17)] = false
	tilemap[Vector2i(18,21)] = false
	
	# Rocks
	tilemap[Vector2i(7,0)] = false
	tilemap[Vector2i(14,3)] = false
	tilemap[Vector2i(4,6)] = false
	tilemap[Vector2i(5,6)] = false
	
	# Well
	tilemap[Vector2i(10,18)] = false
	
	# Lamps
	tilemap[Vector2i(11,14)] = false
	
	# Crates
	tilemap[Vector2i(18,3)] = false
	tilemap[Vector2i(14,15)] = false
	tilemap[Vector2i(14,16)] = false
	tilemap[Vector2i(5,14)] = false
	tilemap[Vector2i(6,14)] = false
	
	# Houses
	tilemap[Vector2i(16,16)] = false
	tilemap[Vector2i(16,17)] = false
	tilemap[Vector2i(17,16)] = false
	tilemap[Vector2i(17,17)] = false
	tilemap[Vector2i(18,16)] = false
	tilemap[Vector2i(18,17)] = false
	tilemap[Vector2i(13,20)] = false
	tilemap[Vector2i(13,21)] = false
	tilemap[Vector2i(14,20)] = false
	tilemap[Vector2i(14,21)] = false
	tilemap[Vector2i(15,20)] = false
	tilemap[Vector2i(15,21)] = false
	tilemap[Vector2i(1,24)] = false
	tilemap[Vector2i(2,24)] = false
	tilemap[Vector2i(5,24)] = false
	tilemap[Vector2i(6,24)] = false
	tilemap[Vector2i(10,24)] = false
	tilemap[Vector2i(11,24)] = false
	tilemap[Vector2i(3,15)] = false
	tilemap[Vector2i(3,16)] = false
	tilemap[Vector2i(4,15)] = false
	tilemap[Vector2i(4,16)] = false
	tilemap[Vector2i(5,15)] = false
	tilemap[Vector2i(5,16)] = false
	tilemap[Vector2i(3,19)] = false
	tilemap[Vector2i(3,20)] = false
	tilemap[Vector2i(4,19)] = false
	tilemap[Vector2i(4,20)] = false
	tilemap[Vector2i(5,19)] = false
	tilemap[Vector2i(5,20)] = false
	tilemap[Vector2i(8,21)] = false
	tilemap[Vector2i(8,22)] = false
	tilemap[Vector2i(9,21)] = false
	tilemap[Vector2i(9,22)] = false


func CoordsToPosition(coords: Vector2i) -> Vector3:
	var tileX: float = tilemapStartingPosition.x + (coords.x * tileSize.x)
	var tileZ: float = tilemapStartingPosition.z + (coords.y * tileSize.y)
	return Vector3(tileX, 0, tileZ)


func CoordsToPositionCenter(coords: Vector2i) -> Vector3:
	var cornerCoords: Vector3 = CoordsToPosition(coords)
	cornerCoords.x += tileSize.x / 2.0
	cornerCoords.z += tileSize.y / 2.0
	return cornerCoords

func PositionToCoords(pos: Vector3) -> Vector2i:
	var tileX: int = floor((pos.x - tilemapStartingPosition.x) / tileSize.x)
	var tileY: int = floor((pos.z - tilemapStartingPosition.z) / tileSize.y)
	return Vector2i(tileX, tileY)
