class_name UnitData
extends RefCounted

var name: String
var empire: String

var mapUnit: MapUnit
var coords: Vector2i
var hasActed: bool

var battleUnit: BattleUnit
var battleCoords: Vector2i
var battleHasActed: bool
# Only tracks defeats within the current battle, every unit is back for the next one
var battleDefeated: bool

var appearanceData: Array[String]


func GetBattleMovementDistance() -> float:
	return 5.0


# Will eventually depend on the equipped weapon
func GetBattleAttackDistance() -> int:
	return 1
