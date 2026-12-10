class_name PlayerCommander
extends Node3D

signal unitSelected(unit: UnitData)
signal unitDeselected

# Every input handler checks this first, so each state only accepts the inputs that make sense for it
enum ControllerState {
	NothingSelected, # No unit is selected
	UnitSelected,    # A unit is selected, hovering previews paths, clicking a tile chooses a target
	TargetChosen,    # A target tile is locked in, waiting on the action selector (or an attack target to be clicked)
	Walking,         # The selected unit is walking its path (or attacking), all selection input is ignored
}

# How long the attacker and defender face each other before the attack lands
const ATTACK_PAUSE_TIME: float = 0.5

var state: ControllerState = ControllerState.NothingSelected

var empire: Empire
@export var battleManager: BattleManager
@export var tileVisuals: BattleTileVisuals
@export var battleUI: BattleUIManager

var selectedUnit: UnitData
var walkableTiles: Dictionary[Vector2i, BattleTileData] = {}

# The tiles the selected unit will walk across, in order. Doesn't include the tile it starts on,
# so an empty path means the unit stays where it is.
var path: Array[BattleTileData] = []
var pathCost: float = 0.0
var targetCoords: Vector2i

# Every tile the selected unit could attack after moving. Kept as a dictionary to avoid duplicates.
var attackableTiles: Dictionary[Vector2i, bool] = {}
# Enemy units in range of the chosen target tile, and which of them would be attacked
var attackTargets: Array[UnitData] = []
var currentAttackTarget: UnitData
# Set when the attack action is chosen, so the attack happens once the unit arrives
var pendingAttackTarget: UnitData


func HandleMouseMeshInput(_camera: Node, _event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	var mouseTileCoords: Vector2i = battleManager.battleMap.PositionToCoords(_event_position)
	var isOnMap: bool = battleManager.battleMap.tilemap.has(mouseTileCoords)

	if _event.is_action_pressed("MouseSelect"):
		match state:
			ControllerState.NothingSelected:
				# Units can only be selected during the player's own turn
				if not isOnMap or battleManager.GetActiveEmpireId() != empire.empireId:
					return
				var unit: UnitData = battleManager.GetUnitAt(mouseTileCoords)
				if unit != null and unit.empire == empire.empireId and unit.battleHasActed == false:
					SelectUnit(unit)
				else:
					print("No unit to select")
			ControllerState.UnitSelected:
				ClickTile(mouseTileCoords)
			ControllerState.TargetChosen:
				# Clicking an attack target is the same as choosing it and pressing the attack button.
				# Anything else needs the action selector to be used or cancelled first.
				var targetUnit: UnitData = GetAttackTargetAt(mouseTileCoords)
				if targetUnit != null:
					SetAttackTarget(targetUnit)
					UnitAttackAction()
			# Walking: wait for the unit to arrive
	elif _event is InputEventMouseMotion:
		if not isOnMap:
			return
		tileVisuals.ShowHover(mouseTileCoords)
		# Only preview paths while choosing a target
		if state == ControllerState.UnitSelected:
			UpdatePath(mouseTileCoords)
		# Hovering over an attack target makes it the one that would be attacked
		elif state == ControllerState.TargetChosen:
			var targetUnit: UnitData = GetAttackTargetAt(mouseTileCoords)
			if targetUnit != null:
				SetAttackTarget(targetUnit)


func SelectUnit(unit: UnitData) -> void:
	if unit == null:
		return
	# Clear out anything from a previous selection. If that isn't allowed, don't select anything.
	if not DeselectUnit():
		return

	print("Clicked unit: " + unit.name)
	selectedUnit = unit
	state = ControllerState.UnitSelected

	walkableTiles = {}
	for tile: BattleTileData in selectedUnit.battleUnit.CalculateWalkableTiles(battleManager.battleMap):
		walkableTiles.set(tile.coords, tile)

	var walkableCoords: Array[Vector2i] = []
	walkableCoords.assign(walkableTiles.keys())
	tileVisuals.ShowWalkableTiles(walkableCoords)

	CalculateAttackableTiles()
	# Walkable tiles can always be attacked from a neighbouring walkable tile, so only show the others
	var attackableOnlyCoords: Array[Vector2i] = []
	for coords: Vector2i in attackableTiles:
		if not walkableTiles.has(coords):
			attackableOnlyCoords.append(coords)
	tileVisuals.ShowAttackableTiles(attackableOnlyCoords)

	unitSelected.emit(unit)


# Returns true if the unit was successfully deselected. False otherwise.
func DeselectUnit() -> bool:
	# Don't deselect a unit that is currently walking a path
	if state == ControllerState.Walking:
		return false

	selectedUnit = null
	walkableTiles = {}
	path = []
	pathCost = 0.0
	attackableTiles = {}
	pendingAttackTarget = null
	battleUI.unitActionSelector.visible = false
	tileVisuals.ClearWalkableTiles()
	tileVisuals.ClearAttackableTiles()
	tileVisuals.ClearPath()
	ClearAttackTargets()
	state = ControllerState.NothingSelected
	unitDeselected.emit()
	return true


func ClickTile(coords: Vector2i) -> void:
	# Clicking outside of where the unit can walk lets go of it
	if not walkableTiles.has(coords):
		DeselectUnit()
		return

	# Allied units can be walked through, but not stopped on
	var unitOnTile: UnitData = battleManager.GetUnitAt(coords)
	if unitOnTile != null and unitOnTile != selectedUnit:
		return

	ChooseTarget(coords)


func ChooseTarget(coords: Vector2i) -> void:
	# Make sure the path leads to the clicked tile, even if the mouse never moved onto it
	UpdatePath(coords)
	targetCoords = coords
	state = ControllerState.TargetChosen

	# Swap the attackable tiles for just the ones in range of the target tile
	var tilesInRange: Array[Vector2i] = battleManager.GetTilesInAttackRange(coords, selectedUnit.GetBattleAttackDistance())
	tileVisuals.ClearAttackableTiles()
	tileVisuals.ShowAttackRange(tilesInRange)
	
	attackTargets = []
	for tileCoords: Vector2i in tilesInRange:
		var unitOnTile: UnitData = battleManager.GetUnitAt(tileCoords)
		if unitOnTile != null and not battleManager.IsAlliedUnit(selectedUnit, unitOnTile):
			attackTargets.append(unitOnTile)
	if not attackTargets.is_empty():
		SetAttackTarget(attackTargets[0])
	
	# A unit can't move to the tile it is already on, but it can wait there
	var isCurrentTile: bool = coords == selectedUnit.battleCoords
	battleUI.unitActionSelector.ShowActions(not isCurrentTile, isCurrentTile, not attackTargets.is_empty())


#region Attack targets
# Considers every tile the unit could end its move on, and every tile it could attack from there
func CalculateAttackableTiles() -> void:
	attackableTiles = {}
	var attackDistance: int = selectedUnit.GetBattleAttackDistance()
	for coords: Vector2i in walkableTiles:
		# The unit can't attack from a tile it can't stop on
		var unitOnTile: UnitData = battleManager.GetUnitAt(coords)
		if unitOnTile != null and unitOnTile != selectedUnit:
			continue
		for tileCoords: Vector2i in battleManager.GetTilesInAttackRange(coords, attackDistance):
			attackableTiles.set(tileCoords, true)


func GetAttackTargetAt(coords: Vector2i) -> UnitData:
	for unit: UnitData in attackTargets:
		if unit.battleCoords == coords:
			return unit
	return null


func SetAttackTarget(unit: UnitData) -> void:
	currentAttackTarget = unit
	tileVisuals.ShowTargetMarker(unit.battleCoords)
	battleUI.ShowAttackTarget(unit)


func ClearAttackTargets() -> void:
	attackTargets = []
	currentAttackTarget = null
	tileVisuals.ClearAttackRange()
	tileVisuals.ClearTargetMarker()
	battleUI.HideAttackTarget()
#endregion


#region Path
# Keeps the path following the mouse. It only falls back to the shortest path (from the tiles'
# previous variables) when following the mouse would be too far or the mouse skipped over tiles.
func UpdatePath(coords: Vector2i) -> void:
	# Outside the walkable area, keep the path ending on the last walkable tile the mouse was over
	if not walkableTiles.has(coords):
		return

	var tile: BattleTileData = walkableTiles[coords]

	if coords == selectedUnit.battleCoords:
		# Back on the unit, so there is nowhere to walk
		path = []
	else:
		var indexInPath: int = path.find(tile)
		if indexInPath != -1:
			# The mouse looped back onto the path, so cut off everything after this tile
			path.resize(indexInPath + 1)
		else:
			var endCoords: Vector2i = GetPathEndCoords()
			var stepCost: float = battleManager.battleMap.CalculateMovementCostBetweenTiles(endCoords, coords, selectedUnit)
			var isNextToPathEnd: bool = abs(endCoords.x - coords.x) + abs(endCoords.y - coords.y) == 1
			if isNextToPathEnd and pathCost + stepCost <= selectedUnit.GetBattleMovementDistance():
				path.append(tile)
			else:
				path = BuildShortestPath(tile)

	pathCost = CalculatePathCost(path)
	tileVisuals.ShowPath(GetPathPoints())


func GetPathEndCoords() -> Vector2i:
	if path.is_empty():
		return selectedUnit.battleCoords
	return path.back().coords


# Follows the previous variables set by CalculateWalkableTiles back to the selected unit
func BuildShortestPath(destination: BattleTileData) -> Array[BattleTileData]:
	var shortestPath: Array[BattleTileData] = []
	var tile: BattleTileData = destination
	while tile != null and tile.coords != selectedUnit.battleCoords:
		shortestPath.push_front(tile)
		tile = tile.previous
	return shortestPath


func CalculatePathCost(tiles: Array[BattleTileData]) -> float:
	var cost: float = 0.0
	var previousCoords: Vector2i = selectedUnit.battleCoords
	for tile: BattleTileData in tiles:
		cost += battleManager.battleMap.CalculateMovementCostBetweenTiles(previousCoords, tile.coords, selectedUnit)
		previousCoords = tile.coords
	return cost


# The center of every tile the unit walks through, starting with the one it is on
func GetPathPoints() -> Array[Vector3]:
	var points: Array[Vector3] = [battleManager.battleMap.CoordsToPositionCenter(selectedUnit.battleCoords)]
	for tile: BattleTileData in path:
		points.append(battleManager.battleMap.CoordsToPositionCenter(tile.coords))
	return points
#endregion


#region Actions
func UnitMoveAction() -> void:
	if state != ControllerState.TargetChosen or path.is_empty():
		return

	var points: Array[Vector3] = GetPathPoints()
	battleUI.unitActionSelector.visible = false
	tileVisuals.ClearWalkableTiles()
	tileVisuals.ClearPath()
	ClearAttackTargets()
	state = ControllerState.Walking
	selectedUnit.battleCoords = targetCoords
	selectedUnit.battleHasActed = true
	selectedUnit.battleUnit.WalkPath(points)
	battleUI.UpdateTurnDisplay()


func UnitAttackAction() -> void:
	if state != ControllerState.TargetChosen or currentAttackTarget == null:
		return
	
	pendingAttackTarget = currentAttackTarget
	var points: Array[Vector3] = GetPathPoints()
	var needsToWalk: bool = not path.is_empty()
	battleUI.unitActionSelector.visible = false
	tileVisuals.ClearWalkableTiles()
	tileVisuals.ClearPath()
	ClearAttackTargets()
	state = ControllerState.Walking
	selectedUnit.battleHasActed = true
	battleUI.UpdateTurnDisplay()
	
	# Walk over to the target tile first, unless the unit is already on it
	if needsToWalk:
		selectedUnit.battleCoords = targetCoords
		selectedUnit.battleUnit.WalkPath(points)
	else:
		StartAttack()


# The attacker and defender turn to face each other, then the attack lands after a short pause
func StartAttack() -> void:
	var attacker: UnitData = selectedUnit
	var defender: UnitData = pendingAttackTarget
	pendingAttackTarget = null
	
	attacker.battleUnit.FacePosition(defender.battleUnit.global_position)
	defender.battleUnit.FacePosition(attacker.battleUnit.global_position)
	
	# Connected (rather than awaited) so nothing happens if the battle is left during the pause
	get_tree().create_timer(ATTACK_PAUSE_TIME).timeout.connect(FinishAttack.bind(attacker, defender))


func FinishAttack(attacker: UnitData, defender: UnitData) -> void:
	state = ControllerState.UnitSelected
	DeselectUnit()
	battleUI.UpdateTurnDisplay()
	# Done last, since the battle might end and get cleaned up because of it
	battleManager.Attack(attacker, defender)


func UnitWaitAction() -> void:
	if state != ControllerState.TargetChosen:
		return
	selectedUnit.battleHasActed = true
	DeselectUnit()
	battleUI.UpdateTurnDisplay()


func CancelAction() -> void:
	if state != ControllerState.TargetChosen:
		return
	DeselectUnit()


# Connected per unit with the unit bound, so this always knows which unit arrived
func UnitFinishedWalking(unit: UnitData) -> void:
	if unit != selectedUnit or state != ControllerState.Walking:
		return

	if pendingAttackTarget != null:
		StartAttack()
		return

	state = ControllerState.UnitSelected
	DeselectUnit()
	battleUI.UpdateTurnDisplay()
#endregion
