class_name BattleUnit
extends Node3D

#signal finishedWalking

var unitData: UnitData

@export var unitAnimator: UnitAnimator


func Setup(appearanceData: Array[String]) -> void:
	unitAnimator.SetupModularCharacter(appearanceData)


func CalculateWalkableTiles(battleMap: BattleMap) -> Array[BattleTileData]:
	var allTiles = battleMap.tilemap.values()
	var startingTile: BattleTileData = battleMap.tilemap[unitData.battleCoords]
	
	# Max out the possible distance so the first path to it is always shorter
	for tile: BattleTileData in allTiles:
		tile.distance = float(allTiles.size())
		tile.previous = null
	
	startingTile.distance = 0
	
	var unexploredTiles: Array[BattleTileData] = [startingTile]
	
	for tile: BattleTileData in unexploredTiles:
		for neighbouringTile: BattleTileData in battleMap.GetNeighbouringTiles(tile.coords):
			# Calculate the cost to move from tile to neighbouringTile for this unit
			var movementCost: float = battleMap.CalculateMovementCostBetweenTiles(tile.coords, neighbouringTile.coords, unitData)
			
			if tile.distance + movementCost < neighbouringTile.distance and CanAccessTile(neighbouringTile):
				unexploredTiles.append(neighbouringTile)
				neighbouringTile.distance = tile.distance + movementCost
				neighbouringTile.previous = tile
	
	var walkableTiles: Array[BattleTileData] = []
	var movementDistance: float = unitData.GetBattleMovementDistance()
	for tile: BattleTileData in allTiles:
		if tile.distance <= movementDistance:
			walkableTiles.append(tile)
	
	return walkableTiles


func CanAccessTile(tile: BattleTileData) -> bool:
	if tile.terrainType == BattleTileData.BATTLE_TILE_TERRAIN_TYPE.INACCESSIBLE:
		return false
	
	return true
