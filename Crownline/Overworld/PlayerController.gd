class_name PlayerController
extends Node3D

signal unitSelected(unit: UnitData)
signal unitDeselected

const WALK_DISTANCE_PER_TURN = 3

var empire: Empire
@export var overworldManager: OverworldManager
@export var walkableRoadGenerator: RoadGenerator
var walkablePath: MeshInstance3D
var walkableCurve: Curve3D

var selectedUnit: UnitData
var selectedAction: String
var selectedCoords: Vector2i

func HandleTileInputEvent(coords: Vector2i, _camera: Node, _event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if _event.is_action_pressed("MouseSelect"):
		if selectedUnit == null:
			for unit: UnitData in empire.GetUnitData().values():
				if unit.coords == coords and unit.hasActed == false:
					SelectUnit(unit)
		else:
			HandleUnitAction(coords)
	elif _event is InputEventMouseMotion:
		if selectedUnit != null:
			# If a walkable path has been saved, clear it so it can possibly be replaced by a new one.
			# If the unit selector is visible, don't clear the selection.
			if walkablePath != null and overworldManager.coreUIManager.unitActionSelector.visible != true:
				walkablePath.queue_free()
				walkablePath = null
				walkableCurve = null
			# Only try to get a new path if:
			# - The unit has not acted yet.
			# - The unit has not started moving yet.
			# - A target tile has not already been selected (the action selector is not already open)
			if not selectedUnit.hasActed and not selectedUnit.mapUnit.isWalking  and overworldManager.coreUIManager.unitActionSelector.visible != true:
				# Only show a path to roads the unit can reach this turn
				if overworldManager.roads.has(coords) and overworldManager.roads[coords].distance <= WALK_DISTANCE_PER_TURN:
					var walkableData: Dictionary = walkableRoadGenerator.GenerateWalkablePathMesh(overworldManager.roads[coords], overworldManager.roads[selectedUnit.coords])
					if walkableData.has("mesh"):
						walkablePath = walkableData["mesh"]
						walkableCurve = walkableData["curve"]

func HandleUnitAction(coords: Vector2i) -> void:
	if not selectedUnit.hasActed:
		if overworldManager.roads.has(coords) and overworldManager.roads[coords].distance <= WALK_DISTANCE_PER_TURN:
			if walkablePath != null and walkableCurve != null:
				selectedCoords = coords
				overworldManager.coreUIManager.unitActionSelector.visible = true
				overworldManager.coreUIManager.unitActionSelector.cancelButton.visible = true
				var clickedCity: CityData = SaveDataManager.instance.GetCity(coords)
				if clickedCity == null or clickedCity.empire == "Player" or clickedCity.empire == "":
					selectedAction = "Move"
					overworldManager.coreUIManager.unitActionSelector.moveButton.visible = true
					overworldManager.coreUIManager.unitActionSelector.attackButton.visible = false
				elif clickedCity != null and clickedCity.empire == "1":
					selectedAction = "Attack"
					overworldManager.coreUIManager.unitActionSelector.moveButton.visible = false
					overworldManager.coreUIManager.unitActionSelector.attackButton.visible = true
					

func SelectUnit(unit: UnitData) -> void:
	# Clear out any meshes from a previous selection
	if DeselectUnit():
		selectedUnit = unit
		unitSelected.emit(unit)
	
	if not selectedUnit.hasActed:
		var roads: Dictionary[Vector2i, RoadData] = overworldManager.roads
		unit.mapUnit.CalculateWalkableTiles(unit.coords, roads)
		var walkableRoads: Dictionary[Vector2i, RoadData] = {}
		for road: RoadData in roads.values():
			if road.distance <= WALK_DISTANCE_PER_TURN:
				var walkableRoad: RoadData = RoadData.new()
				walkableRoad.type = road.type
				walkableRoad.coords = road.coords
				walkableRoad.distance = road.distance
				walkableRoad.previous = road.previous
				walkableRoad.connections = []
				for connection: Vector2i in road.connections:
					if roads[connection].distance <= WALK_DISTANCE_PER_TURN:
						walkableRoad.connections.append(connection)
				walkableRoads.set(road.coords, walkableRoad)
		
		walkableRoadGenerator.GenerateRoadMeshes(walkableRoads, false)

# Returns true if the unit was successfully deselected. False otherwise.
func DeselectUnit() -> bool:
	# Don't deselect a unit that is currently walking a path
	if selectedUnit != null and selectedUnit.mapUnit.isWalking:
		return false
	selectedUnit = null
	overworldManager.coreUIManager.unitActionSelector.visible = false
	ClearWalkableMeshes()
	unitDeselected.emit()
	return true

func SkipSelectedUnitTurn() -> void:
	# Can't skip a unit that has already acted or been skipped
	if selectedUnit.hasActed:
		return
	selectedUnit.hasActed = true
	DeselectUnit()

func UnitMoveAction() -> void:
	if walkableCurve == null:
		printerr("walkableCurve is null! Must move along curve!")
		return
		
	overworldManager.coreUIManager.unitActionSelector.visible = false
	
	selectedUnit.mapUnit.WalkCurve(walkableCurve)
	selectedUnit.coords = selectedCoords
	ClearWalkableMeshes()

func UnitFinishedWalking() -> void:
	selectedUnit.hasActed = true
	DeselectUnit()
	if selectedAction == "Move":
		selectedAction = ""
	elif selectedAction == "Attack":
		GameManager.instance.TriggerBattle(empire.empireId, selectedCoords)

func ClearWalkableMeshes() -> void:
	walkablePath = null
	for child: Node in walkableRoadGenerator.get_children():
		child.queue_free()
	
