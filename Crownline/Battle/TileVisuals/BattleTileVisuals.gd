class_name BattleTileVisuals
extends Node3D

# Everything is layered by height so nothing clips. The ground itself goes up to about 0.12 (the dirt
# path), and the debug menu's tilemap is drawn at 0.2, in between the tiles and the path.
const WALKABLE_TILES_HEIGHT: float = 0.15
# Attackable tiles never overlap walkable tiles, but the attack range does, so it sits on top
const ATTACKABLE_TILES_HEIGHT: float = 0.15
const ATTACK_RANGE_HEIGHT: float = 0.17
const PATH_OUTLINE_HEIGHT: float = 0.22
const PATH_FILL_HEIGHT: float = 0.24
const HOVER_HEIGHT: float = 0.26

@export var battleManager: BattleManager

var playerHoverMesh: MeshInstance3D = null
@export var hoverMeshMaterial: Material
@export var hiddenMeshMaterial: Material

var walkableTilesMesh: MeshInstance3D
@export var walkableTilesMeshMaterial: Material

var attackableTilesMesh: MeshInstance3D
var attackRangeMesh: MeshInstance3D
@export var attackableTilesMeshMaterial: Material

# Floats above the unit that would be attacked
var targetMarker: MeshInstance3D
@export var targetMarkerMaterial: Material
@export var targetMarkerHeight: float = 2.6
var targetMarkerTime: float = 0.0

var pathMesh: MeshInstance3D
@export var pathFillMaterial: Material
@export var pathOutlineMaterial: Material
@export var pathWidth: float = 0.5
@export var pathOutlineWidth: float = 0.08
@export var arrowWidth: float = 1.2
@export var arrowLength: float = 0.9
# How far past the destination tile's center the arrow's tip sits
@export var arrowTipOffset: float = 0.3


func _process(delta: float) -> void:
	# Bob the target marker up and down so it catches the eye
	if is_instance_valid(targetMarker):
		targetMarkerTime += delta
		targetMarker.position.y = targetMarkerHeight + (sin(targetMarkerTime * 4.0) * 0.15)


func CreateHoverMesh() -> void:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	#var cornerPos: Vector3 = battleManager.battleMap.CoordsToPosition(coords)
	#var farCornerPos: Vector3 = Vector3(cornerPos.x + battleManager.battleMap.tileSize.x, 0.0, cornerPos.z + battleManager.battleMap.tileSize.y)

	var cornerPos: Vector3 = Vector3.ZERO
	var farCornerPos: Vector3 = Vector3(battleManager.battleMap.tileSize.x, 0.0, battleManager.battleMap.tileSize.y)
	var test: float = 0.5

	st.set_uv(Vector2(0, 0))
	st.add_vertex(Vector3(cornerPos.x, HOVER_HEIGHT, cornerPos.z))
	st.add_vertex(Vector3(cornerPos.x + test, HOVER_HEIGHT, cornerPos.z))
	st.add_vertex(Vector3(cornerPos.x, HOVER_HEIGHT, cornerPos.z + test))
	st.add_index(0)
	st.add_index(1)
	st.add_index(2)
	st.add_vertex(Vector3(farCornerPos.x, HOVER_HEIGHT, cornerPos.z))
	st.add_vertex(Vector3(farCornerPos.x, HOVER_HEIGHT, cornerPos.z + test))
	st.add_vertex(Vector3(farCornerPos.x - test, HOVER_HEIGHT, cornerPos.z))
	st.add_index(3)
	st.add_index(4)
	st.add_index(5)
	st.add_vertex(Vector3(cornerPos.x, HOVER_HEIGHT, farCornerPos.z))
	st.add_vertex(Vector3(cornerPos.x, HOVER_HEIGHT, farCornerPos.z - test))
	st.add_vertex(Vector3(cornerPos.x + test, HOVER_HEIGHT, farCornerPos.z))
	st.add_index(6)
	st.add_index(7)
	st.add_index(8)
	st.add_vertex(Vector3(farCornerPos.x, HOVER_HEIGHT, farCornerPos.z))
	st.add_vertex(Vector3(farCornerPos.x - test, HOVER_HEIGHT, farCornerPos.z))
	st.add_vertex(Vector3(farCornerPos.x, HOVER_HEIGHT, farCornerPos.z - test))
	st.add_index(9)
	st.add_index(10)
	st.add_index(11)

	st.generate_normals()
	var mesh: ArrayMesh = st.commit()

	playerHoverMesh = MeshInstance3D.new()
	playerHoverMesh.mesh = mesh
	playerHoverMesh.material_override = hoverMeshMaterial
	self.add_child(playerHoverMesh)

	var hiddenMesh: MeshInstance3D = MeshInstance3D.new()
	hiddenMesh.mesh = mesh
	hiddenMesh.material_override = hiddenMeshMaterial
	playerHoverMesh.add_child(hiddenMesh)


func DeleteHoverMesh() -> void:
	if playerHoverMesh == null:
		self.remove_child(playerHoverMesh)
		playerHoverMesh.queue_free()
		playerHoverMesh = null


func ShowHover(coords: Vector2i) -> void:
	if playerHoverMesh == null:
		CreateHoverMesh()

	playerHoverMesh.position = battleManager.battleMap.CoordsToPosition(coords)


#region Tile meshes
func ShowWalkableTiles(walkableTiles: Array[Vector2i]) -> void:
	ClearWalkableTiles()
	walkableTilesMesh = CreateTilesMesh(walkableTiles, WALKABLE_TILES_HEIGHT, walkableTilesMeshMaterial)


func ClearWalkableTiles() -> void:
	walkableTilesMesh = FreeMesh(walkableTilesMesh)


# Tiles the selected unit could attack after moving, not including the walkable tiles
func ShowAttackableTiles(attackableTiles: Array[Vector2i]) -> void:
	ClearAttackableTiles()
	attackableTilesMesh = CreateTilesMesh(attackableTiles, ATTACKABLE_TILES_HEIGHT, attackableTilesMeshMaterial)


func ClearAttackableTiles() -> void:
	attackableTilesMesh = FreeMesh(attackableTilesMesh)


# Tiles in attack range of the chosen target tile
func ShowAttackRange(tilesInRange: Array[Vector2i]) -> void:
	ClearAttackRange()
	attackRangeMesh = CreateTilesMesh(tilesInRange, ATTACK_RANGE_HEIGHT, attackableTilesMeshMaterial)


func ClearAttackRange() -> void:
	attackRangeMesh = FreeMesh(attackRangeMesh)


# An upside down cone pointing at the unit on the tile
func ShowTargetMarker(coords: Vector2i) -> void:
	if not is_instance_valid(targetMarker):
		var cone: CylinderMesh = CylinderMesh.new()
		cone.top_radius = 0.35
		cone.bottom_radius = 0.0
		cone.height = 0.6
		targetMarker = MeshInstance3D.new()
		targetMarker.mesh = cone
		targetMarker.material_override = targetMarkerMaterial
		self.add_child(targetMarker)
	
	var tileCenter: Vector3 = battleManager.battleMap.CoordsToPositionCenter(coords)
	targetMarker.position = Vector3(tileCenter.x, targetMarkerHeight, tileCenter.z)


func ClearTargetMarker() -> void:
	targetMarker = FreeMesh(targetMarker)


# Builds one mesh with a square for every tile, all at the given height
func CreateTilesMesh(tiles: Array[Vector2i], height: float, material: Material) -> MeshInstance3D:
	var battleMap: BattleMap = battleManager.battleMap

	var tilesMesh: MeshInstance3D = MeshInstance3D.new()
	var indexCount: int = 0
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for coords: Vector2i in tiles:
		var tilePosition = battleMap.CoordsToPosition(coords)

		st.set_uv(Vector2(0, 0))
		st.add_vertex(Vector3(tilePosition.x, height, tilePosition.z))
		st.set_uv(Vector2(1, 0))
		st.add_vertex(Vector3(tilePosition.x + battleMap.tileSize.x, height, tilePosition.z))
		st.set_uv(Vector2(0, 1))
		st.add_vertex(Vector3(tilePosition.x, height, tilePosition.z + battleMap.tileSize.y))
		st.set_uv(Vector2(1, 1))
		st.add_vertex(Vector3(tilePosition.x + battleMap.tileSize.x, height, tilePosition.z + battleMap.tileSize.y))

		st.add_index(indexCount)
		st.add_index(indexCount + 1)
		st.add_index(indexCount + 2)

		st.add_index(indexCount + 1)
		st.add_index(indexCount + 3)
		st.add_index(indexCount + 2)

		indexCount += 4

	# A mesh with no vertices can't be committed, so leave it empty instead
	if indexCount > 0:
		st.generate_normals()
		tilesMesh.mesh = st.commit()
	tilesMesh.material_override = material
	self.add_child(tilesMesh)
	return tilesMesh


# Frees the mesh if it exists. Always returns null so it can clear the variable holding it in one line.
func FreeMesh(mesh: MeshInstance3D) -> MeshInstance3D:
	if is_instance_valid(mesh):
		mesh.queue_free()
	return null
#endregion


#region Path
# Draws straight lines through the given points with sharp corners, ending in an arrow.
# The first point is where the unit starts, the last point is the center of the tile it will end on.
func ShowPath(points: Array[Vector3]) -> void:
	ClearPath()
	if points.size() < 2:
		return

	# Two surfaces: a wide dark outline, with a narrower light fill drawn on top of it
	var mesh: ArrayMesh = ArrayMesh.new()
	AddPathSurface(mesh, points, pathWidth, 0.0, PATH_OUTLINE_HEIGHT, pathOutlineMaterial)
	AddPathSurface(mesh, points, pathWidth - (2.0 * pathOutlineWidth), pathOutlineWidth, PATH_FILL_HEIGHT, pathFillMaterial)

	pathMesh = MeshInstance3D.new()
	pathMesh.mesh = mesh
	self.add_child(pathMesh)


func ClearPath() -> void:
	pathMesh = FreeMesh(pathMesh)


# inset is how far the arrow's edges get pulled in, so the fill's arrow sits inside the outline's arrow
func AddPathSurface(mesh: ArrayMesh, points: Array[Vector3], width: float, inset: float, height: float, material: Material) -> void:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var lastIndex: int = points.size() - 1
	var finalDirection: Vector3 = (points[lastIndex] - points[lastIndex - 1]).normalized()
	var arrowTip: Vector3 = points[lastIndex] + (finalDirection * arrowTipOffset)
	var arrowBase: Vector3 = arrowTip - (finalDirection * arrowLength)

	for index: int in lastIndex:
		var direction: Vector3 = (points[index + 1] - points[index]).normalized()
		# Stretch every line by half its width at both ends. Where two lines meet they overlap
		# into a square, which gives the path its sharp corners.
		var start: Vector3 = points[index] - (direction * width / 2.0)
		var end: Vector3 = points[index + 1] + (direction * width / 2.0)
		# The last line stops at the arrow instead (overlapping slightly so there is no gap)
		if index == lastIndex - 1:
			end = arrowBase + (direction * (inset + 0.01))
		AddLine(st, start, end, width, height)

	AddArrowHead(st, arrowBase, arrowTip, inset, height)

	st.commit(mesh)
	mesh.surface_set_material(mesh.get_surface_count() - 1, material)


func AddLine(st: SurfaceTool, start: Vector3, end: Vector3, width: float, height: float) -> void:
	var direction: Vector3 = (end - start).normalized()
	var side: Vector3 = direction.cross(Vector3.UP).normalized() * (width / 2.0)
	start.y = height
	end.y = height

	AddTriangle(st, start - side, start + side, end + side)
	AddTriangle(st, end + side, end - side, start - side)


func AddArrowHead(st: SurfaceTool, base: Vector3, tip: Vector3, inset: float, height: float) -> void:
	var forward: Vector3 = (tip - base).normalized()
	var side: Vector3 = forward.cross(Vector3.UP).normalized() * (arrowWidth / 2.0)
	var wingA: Vector3 = base + side
	var wingB: Vector3 = base - side

	# Shrinking a triangle towards its incenter moves every edge inwards by the same distance,
	# so scale it down until the edges have moved in by the inset
	var sideLength: float = Vector2(arrowWidth / 2.0, arrowLength).length()
	var inradius: float = (arrowWidth * arrowLength) / (arrowWidth + (2.0 * sideLength))
	var incenter: Vector3 = base + (forward * inradius)
	var shrink: float = max(inradius - inset, 0.0) / inradius

	var points: Array[Vector3] = [wingA, tip, wingB]
	for index: int in points.size():
		points[index] = incenter + ((points[index] - incenter) * shrink)
		points[index].y = height

	AddTriangle(st, points[0], points[1], points[2])


func AddTriangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
#endregion
