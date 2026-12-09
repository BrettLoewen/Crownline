class_name BattleTileVisuals
extends Node3D

@export var battleManager: BattleManager

var playerHoverMesh: MeshInstance3D = null
@export var hoverMeshMaterial: Material
@export var hiddenMeshMaterial: Material

var walkableTilesMesh: MeshInstance3D
@export var walkableTilesMeshMaterial: Material


func CreateHoverMesh() -> void:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	#var cornerPos: Vector3 = battleManager.battleMap.CoordsToPosition(coords)
	#var farCornerPos: Vector3 = Vector3(cornerPos.x + battleManager.battleMap.tileSize.x, 0.0, cornerPos.z + battleManager.battleMap.tileSize.y)
	
	var cornerPos: Vector3 = Vector3.ZERO
	var farCornerPos: Vector3 = Vector3(battleManager.battleMap.tileSize.x, 0.0, battleManager.battleMap.tileSize.y)
	var test: float = 0.5
	
	st.set_uv(Vector2(0, 0))
	st.add_vertex(Vector3(cornerPos.x, 0.2, cornerPos.z))
	st.add_vertex(Vector3(cornerPos.x + test, 0.2, cornerPos.z))
	st.add_vertex(Vector3(cornerPos.x, 0.2, cornerPos.z + test))
	st.add_index(0)
	st.add_index(1)
	st.add_index(2)
	st.add_vertex(Vector3(farCornerPos.x, 0.2, cornerPos.z))
	st.add_vertex(Vector3(farCornerPos.x, 0.2, cornerPos.z + test))
	st.add_vertex(Vector3(farCornerPos.x - test, 0.2, cornerPos.z))
	st.add_index(3)
	st.add_index(4)
	st.add_index(5)
	st.add_vertex(Vector3(cornerPos.x, 0.2, farCornerPos.z))
	st.add_vertex(Vector3(cornerPos.x, 0.2, farCornerPos.z - test))
	st.add_vertex(Vector3(cornerPos.x + test, 0.2, farCornerPos.z))
	st.add_index(6)
	st.add_index(7)
	st.add_index(8)
	st.add_vertex(Vector3(farCornerPos.x, 0.2, farCornerPos.z))
	st.add_vertex(Vector3(farCornerPos.x - test, 0.2, farCornerPos.z))
	st.add_vertex(Vector3(farCornerPos.x, 0.2, farCornerPos.z - test))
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


func ShowWalkableTiles(walkableTiles: Array[BattleTileData]) -> void:
	var battleMap: BattleMap = battleManager.battleMap
	
	walkableTilesMesh = MeshInstance3D.new()
	var indexCount: int = 0
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	for tile: BattleTileData in walkableTiles:
		var coords: Vector2i = tile.coords
		var tilePosition = battleMap.CoordsToPosition(coords)
		
		st.set_uv(Vector2(0, 0))
		st.add_vertex(Vector3(tilePosition.x, 0.05, tilePosition.z))
		st.set_uv(Vector2(1, 0))
		st.add_vertex(Vector3(tilePosition.x + battleMap.tileSize.x, 0.05, tilePosition.z))
		st.set_uv(Vector2(0, 1))
		st.add_vertex(Vector3(tilePosition.x, 0.05, tilePosition.z + battleMap.tileSize.y))
		st.set_uv(Vector2(1, 1))
		st.add_vertex(Vector3(tilePosition.x + battleMap.tileSize.x, 0.05, tilePosition.z + battleMap.tileSize.y))
		
		st.add_index(indexCount)
		st.add_index(indexCount + 1)
		st.add_index(indexCount + 2)
		
		st.add_index(indexCount + 1)
		st.add_index(indexCount + 3)
		st.add_index(indexCount + 2)
		
		indexCount += 4
		
	st.generate_normals()
	var mesh: ArrayMesh = st.commit()
	walkableTilesMesh.mesh = mesh
	walkableTilesMesh.material_override = walkableTilesMeshMaterial
	self.add_child(walkableTilesMesh)
