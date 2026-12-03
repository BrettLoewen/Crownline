class_name PlayerCommander
extends Node3D

@export var battleManager: BattleManager


func HandleMouseMeshInput(_camera: Node, _event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if _event is InputEventMouseMotion:
		var mouseTileCoords: Vector2i = battleManager.battleMap.PositionToCoords(_event_position)
		if battleManager.battleMap.tilemap.has(mouseTileCoords):
			print(mouseTileCoords)
