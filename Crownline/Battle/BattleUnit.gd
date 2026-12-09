class_name BattleUnit
extends Node3D

signal finishedWalking

var unitData: UnitData
var battleManager: BattleManager

@export var unitAnimator: UnitAnimator
@export var moveSpeed: float = 6.0

var curve: Curve3D
var isWalking: bool = false
var walkedLength: float = 0.0


func _process(delta: float) -> void:
	if not isWalking or curve == null:
		return

	var curveLength: float = curve.get_baked_length()
	walkedLength = min(walkedLength + (moveSpeed * delta), curveLength)
	var nextPosition: Vector3 = curve.sample_baked(walkedLength)
	FacePosition(nextPosition)
	position = nextPosition

	if walkedLength >= curveLength:
		isWalking = false
		curve = null
		unitAnimator.PlayAnimation("SwordsmanIdle", 1.0)
		finishedWalking.emit()


func Setup(appearanceData: Array[String]) -> void:
	unitAnimator.SetupModularCharacter(appearanceData)


# Walks straight lines between the given points, turning sharply at each one
func WalkPath(points: Array[Vector3]) -> void:
	if points.size() < 2:
		printerr("A path needs at least two points to walk along!")
		return

	curve = Curve3D.new()
	for point: Vector3 in points:
		# No handles, so the curve is made of straight lines
		curve.add_point(point)

	walkedLength = 0.0
	isWalking = true
	unitAnimator.PlayAnimation("SwordsmanRun", 1.0)


# Turns the unit (around the Y axis only) to look at a position
func FacePosition(targetPosition: Vector3) -> void:
	var direction: Vector3 = targetPosition - global_position
	direction.y = 0
	if direction.length_squared() > 0.0001:
		look_at(global_position + direction, Vector3.UP)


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

	# Units can move through allied units, but units that aren't allied block the tile like terrain does
	var unitOnTile: UnitData = battleManager.GetUnitAt(tile.coords)
	if unitOnTile != null and not battleManager.IsAlliedUnit(unitData, unitOnTile):
		return false

	return true
