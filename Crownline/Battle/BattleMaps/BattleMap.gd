class_name BattleMap
extends Node3D

var tilemap: Dictionary[Vector2i, BattleTileData] = {}

var tilemapStartingPosition: Vector3 = Vector3(-21, 0, -21)
var tileSize: Vector2 = Vector2(2.0, 2.0)
var tilemapSizeX: int = 20
var tilemapSizeZ: int = 25

# Where units start the battle. The battle manager uses them in order, starting from the first.
# Attackers start out on the grass, defenders start inside the town walls.
var attackerSpawnPoints: Array[Vector2i] = []
var defenderSpawnPoints: Array[Vector2i] = []


func Setup() -> void:
	GenerateTilemapV1()
	GenerateSpawnPointsV1()


func GenerateSpawnPointsV1() -> void:
	attackerSpawnPoints = [Vector2i(10, 8), Vector2i(9, 8), Vector2i(11, 8), Vector2i(10, 9), Vector2i(9, 9), Vector2i(11, 9), Vector2i(8, 8), Vector2i(10, 7)]
	defenderSpawnPoints = [Vector2i(10, 16), Vector2i(9, 16), Vector2i(11, 16), Vector2i(10, 17), Vector2i(9, 17), Vector2i(11, 17), Vector2i(8, 16), Vector2i(12, 16)]


func GenerateTilemapV1() -> void:
	for x in tilemapSizeX:
		for z in tilemapSizeZ:
			var tile: BattleTileData = BattleTileData.new(Vector2i(x, z))
			# Wall but not gate
			if (z == 12 or z == 13) and x != 10:
				tile.terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
				tilemap[Vector2i(x, z)] = tile
			else:
				tilemap[Vector2i(x, z)] = tile
	
	# Tent
	tilemap[Vector2i(16,0)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(16,1)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(17,0)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(17,1)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	
	# Carts
	tilemap[Vector2i(8,4)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(9,4)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(12,8)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(12,9)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(6,17)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(6,18)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(7,17)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(7,18)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	
	# Trees
	tilemap[Vector2i(2,1)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(3,2)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(3,9)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(15,7)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(16,14)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(2,17)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(18,21)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	
	# Rocks
	tilemap[Vector2i(7,0)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(14,3)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(4,6)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(5,6)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	
	# Well
	tilemap[Vector2i(10,18)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	
	# Lamps
	tilemap[Vector2i(11,14)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	
	# Crates
	tilemap[Vector2i(18,3)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(14,15)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(14,16)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(5,14)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(6,14)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	
	# Houses
	tilemap[Vector2i(16,16)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(16,17)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(17,16)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(17,17)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(18,16)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(18,17)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(13,20)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(13,21)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(14,20)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(14,21)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(15,20)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(15,21)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(1,24)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(2,24)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(5,24)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(6,24)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(10,24)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(11,24)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(3,15)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(3,16)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(4,15)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(4,16)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(5,15)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(5,16)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(3,19)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(3,20)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(4,19)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(4,20)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(5,19)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(5,20)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(8,21)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(8,22)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(9,21)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE
	tilemap[Vector2i(9,22)].terrainType = BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE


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


func GetNeighbouringTiles(coords: Vector2i) -> Array[BattleTileData]:
	var neighbouringTiles: Array[BattleTileData] = []
	
	var posXCoords = Vector2i(coords.x + 1, coords.y)
	var posZCoords = Vector2i(coords.x, coords.y + 1)
	var negXCoords = Vector2i(coords.x - 1, coords.y)
	var negZCoords = Vector2i(coords.x, coords.y - 1)
	
	var potentialNeighbours: Array[Vector2i] = [posXCoords, posZCoords, negXCoords, negZCoords]
	
	# Check every coordinate that could neighbour the given coordinates
	for c: Vector2i in potentialNeighbours:
		# If that coordinate is in the tilemap, then it is a valid neighbour
		if tilemap.has(c):
			neighbouringTiles.append(tilemap[c])
	
	return neighbouringTiles


func CalculateMovementCostBetweenTiles(_fromCoords: Vector2i, _toCoords: Vector2i, _unit: UnitData) -> float:
	return 1.0
