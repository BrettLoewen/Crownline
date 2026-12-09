class_name PlayerCommander
extends Node3D

# Every input handler checks this first, so each state only accepts the inputs that make sense for it
enum ControllerState {
	NothingSelected, # No unit is selected
	UnitSelected,    # A unit is selected, hovering previews paths, clicking a tile chooses a target
	TargetChosen,    # A target tile is locked in, waiting on the action selector
	Walking,         # The selected unit is walking its path, all selection input is ignored
}

var state: ControllerState = ControllerState.NothingSelected

var empire: Empire
@export var battleManager: BattleManager
@export var tileVisuals: BattleTileVisuals

var selectedUnit: UnitData
var walkableTiles: Array[BattleTileData]


func _ready() -> void:
	walkableTiles = []


func HandleMouseMeshInput(_camera: Node, _event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	var mouseTileCoords: Vector2i = battleManager.battleMap.PositionToCoords(_event_position)
	if not battleManager.battleMap.tilemap.has(mouseTileCoords):
		return
	
	if _event.is_action_pressed("MouseSelect"):
		match state:
			ControllerState.NothingSelected:
				for unit: UnitData in empire.GetUnitData().values():
					if unit.battleCoords == mouseTileCoords and unit.battleHasActed == false:
						SelectUnit(unit)
						return
				print("No unit to select")
			ControllerState.UnitSelected:
				ChooseTarget(mouseTileCoords)
			# TargetChosen: the action selector has to be used or cancelled first
			# Walking: wait for the unit to arrive
	elif _event is InputEventMouseMotion:
		tileVisuals.ShowHover(mouseTileCoords)


func SelectUnit(unit: UnitData) -> void:
	print("Clicked unit: " + unit.name)
	selectedUnit = unit
	state = ControllerState.UnitSelected
	walkableTiles = selectedUnit.battleUnit.CalculateWalkableTiles(battleManager.battleMap)
	tileVisuals.ShowWalkableTiles(walkableTiles)


func ChooseTarget(coords: Vector2i) -> void:
	print("Unit: " + selectedUnit.name + ", Target: " + str(coords))
