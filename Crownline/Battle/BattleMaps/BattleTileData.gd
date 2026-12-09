class_name BattleTileData
extends RefCounted

enum BATTLE_TILE_TERRAIN_TYPE {WALKABLE, INACCESSIBLE}


var coords: Vector2i
var terrainType: BATTLE_TILE_TERRAIN_TYPE

var distance: float
var previous: BattleTileData


func _init(newCoords: Vector2i) -> void:
	coords = newCoords
	terrainType = BATTLE_TILE_TERRAIN_TYPE.WALKABLE
