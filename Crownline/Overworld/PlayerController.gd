class_name PlayerController
extends Node3D

signal unitSelected(unit: UnitData)
signal unitDeselected

const WALK_DISTANCE_PER_TURN = 3

# Every input handler checks this first, so each state only accepts the inputs that make sense for it
enum ControllerState {
	NothingSelected, # No unit is selected
	UnitSelected,    # A unit is selected, hovering previews paths, clicking a tile chooses a target
	TargetChosen,    # A target tile is locked in, waiting on the action selector
	Walking,         # The selected unit is walking its path, all selection input is ignored
}

var state: ControllerState = ControllerState.NothingSelected

var empire: Empire
@export var overworldManager: OverworldManager
@export var walkableRoadGenerator: RoadGenerator
var walkablePath: MeshInstance3D
var walkableCurve: Curve3D
# The tile the current walkablePath/walkableCurve leads to (only meaningful while walkableCurve is set)
var walkableCoords: Vector2i
# This selection's own copy of the reachable roads, so later calculations can't change them underneath us
var walkableRoads: Dictionary[Vector2i, RoadData] = {}

var selectedUnit: UnitData
var selectedAction: String
var selectedCoords: Vector2i

func HandleTileInputEvent(coords: Vector2i, _camera: Node, _event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if _event.is_action_pressed("MouseSelect"):
		match state:
			ControllerState.NothingSelected:
				for unit: UnitData in empire.GetUnitData().values():
					if unit.coords == coords and unit.hasActed == false:
						SelectUnit(unit)
						return
			ControllerState.UnitSelected:
				ChooseTarget(coords)
			# TargetChosen: the action selector has to be used or cancelled first
			# Walking: wait for the unit to arrive
	elif _event is InputEventMouseMotion:
		# Only preview paths while choosing a target
		if state == ControllerState.UnitSelected:
			UpdateWalkablePath(coords)

func UpdateWalkablePath(coords: Vector2i) -> void:
	ClearWalkablePath()
	# Only show a path to roads the unit can reach this turn
	if not walkableRoads.has(coords) or not walkableRoads.has(selectedUnit.coords):
		return
	var walkableData: Dictionary = walkableRoadGenerator.GenerateWalkablePathMesh(walkableRoads[coords], walkableRoads[selectedUnit.coords], overworldManager.roadGenerator.roadHandles)
	if walkableData.has("mesh"):
		walkablePath = walkableData["mesh"]
		walkableCurve = walkableData["curve"]
		walkableCoords = coords

func ChooseTarget(coords: Vector2i) -> void:
	# The previewed path has to lead to the tile that was clicked
	if walkableCurve == null or walkableCoords != coords:
		return

	var clickedCity: CityData = SaveDataManager.instance.GetCity(coords)
	if clickedCity == null or clickedCity.empire == "Player" or clickedCity.empire == "":
		selectedAction = "Move"
	elif clickedCity.empire == "1":
		selectedAction = "Attack"
	else:
		# No action available on this tile
		return

	selectedCoords = coords
	state = ControllerState.TargetChosen

	var selector: UnitActionSelector = overworldManager.coreUIManager.unitActionSelector
	selector.moveButton.visible = selectedAction == "Move"
	selector.attackButton.visible = selectedAction == "Attack"
	selector.cancelButton.visible = true
	selector.visible = true

# Drops the chosen target but keeps the unit selected
func CancelTarget() -> void:
	if state != ControllerState.TargetChosen:
		return
	overworldManager.coreUIManager.unitActionSelector.visible = false
	selectedAction = ""
	ClearWalkablePath()
	state = ControllerState.UnitSelected

func SelectUnit(unit: UnitData) -> void:
	if unit == null:
		return
	# Clear out any meshes from a previous selection. If that isn't allowed, don't select anything.
	if not DeselectUnit():
		return

	selectedUnit = unit
	state = ControllerState.UnitSelected
	unitSelected.emit(unit)

	if not unit.hasActed:
		BuildWalkableRoads(unit)
		walkableRoadGenerator.GenerateRoadMeshes(walkableRoads, false, overworldManager.roadGenerator.roadHandles)

func BuildWalkableRoads(unit: UnitData) -> void:
	var roads: Dictionary[Vector2i, RoadData] = overworldManager.roads
	unit.mapUnit.CalculateWalkableTiles(unit.coords, roads)
	walkableRoads = {}
	for road: RoadData in roads.values():
		if road.distance <= WALK_DISTANCE_PER_TURN:
			var walkableRoad: RoadData = RoadData.new()
			walkableRoad.type = road.type
			walkableRoad.coords = road.coords
			walkableRoad.distance = road.distance
			walkableRoad.connections = []
			for connection: Vector2i in road.connections:
				if roads[connection].distance <= WALK_DISTANCE_PER_TURN:
					walkableRoad.connections.append(connection)
			walkableRoads.set(road.coords, walkableRoad)

	# Point each copy's previous at the other copies (not the shared roads), so paths only use this selection's data.
	# A road's previous is always one step closer, so it is always in walkableRoads too.
	for road: RoadData in roads.values():
		if walkableRoads.has(road.coords) and road.previous != null:
			walkableRoads[road.coords].previous = walkableRoads.get(road.previous.coords)

# Returns true if the unit was successfully deselected. False otherwise.
func DeselectUnit() -> bool:
	# Don't deselect a unit that is currently walking a path
	if state == ControllerState.Walking:
		return false
	selectedUnit = null
	selectedAction = ""
	overworldManager.coreUIManager.unitActionSelector.visible = false
	ClearWalkableMeshes()
	state = ControllerState.NothingSelected
	unitDeselected.emit()
	return true

func SkipSelectedUnitTurn() -> void:
	# Can't skip while walking, without a unit, or with a unit that has already acted or been skipped
	if state == ControllerState.Walking or selectedUnit == null or selectedUnit.hasActed:
		return
	selectedUnit.hasActed = true
	DeselectUnit()

func UnitMoveAction() -> void:
	if state != ControllerState.TargetChosen:
		return
	if walkableCurve == null:
		printerr("walkableCurve is null! Must move along curve!")
		return

	overworldManager.coreUIManager.unitActionSelector.visible = false

	var curve: Curve3D = walkableCurve
	ClearWalkableMeshes()
	state = ControllerState.Walking
	selectedUnit.mapUnit.WalkCurve(curve)
	selectedUnit.coords = selectedCoords

# Connected per unit with the unit bound, so this always knows which unit arrived
func UnitFinishedWalking(unit: UnitData) -> void:
	unit.hasActed = true
	if unit != selectedUnit or state != ControllerState.Walking:
		return

	# Save these before deselecting clears them
	var action: String = selectedAction
	var targetCoords: Vector2i = selectedCoords

	state = ControllerState.UnitSelected
	DeselectUnit()
	if action == "Attack":
		GameManager.instance.TriggerBattle(empire.empireId, targetCoords)

func ClearWalkablePath() -> void:
	if is_instance_valid(walkablePath):
		walkablePath.queue_free()
	walkablePath = null
	walkableCurve = null

func ClearWalkableMeshes() -> void:
	ClearWalkablePath()
	walkableRoads = {}
	for child: Node in walkableRoadGenerator.get_children():
		child.queue_free()
