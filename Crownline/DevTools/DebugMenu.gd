class_name DebugMenu
extends Node

@onready var menuContents: PanelContainer = $"CanvasLayer/PanelContainer"

var tilemapMesh: MeshInstance3D
@export var tilemapMeshMaterial: Material


func _on_toggle_menu_button_pressed() -> void:
	menuContents.visible = !menuContents.visible


func _on_click_me_button_pressed() -> void:
	print("Hi :)")


func _on_attack_button_pressed() -> void:
	if GameManager.instance != null and GameManager.instance.overworld != null:
		GameManager.instance.TriggerBattle("Player", Vector2i(-6, 0))
	else:
		print("Not in overworld")


func _on_retreat_button_pressed() -> void:
	if GameManager.instance != null and GameManager.instance.battleManager != null:
		GameManager.instance.EndBattle()
	else:
		print("Not in battle")


func _on_toggle_tilemap_button_pressed() -> void:
	if GameManager.instance != null and GameManager.instance.battleManager != null and GameManager.instance.battleManager.battleMap != null:
		var battleMap: BattleMap = GameManager.instance.battleManager.battleMap
		if tilemapMesh != null:
			battleMap.remove_child(tilemapMesh)
			tilemapMesh.queue_free()
			tilemapMesh = null
		else:
			DrawDebugTilemapMesh(battleMap)
	else:
		print("Not in battle")


func DrawDebugTilemapMesh(battleMap: BattleMap) -> void:
	tilemapMesh = MeshInstance3D.new()
	var indexCount: int = 0
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_R_FLOAT) # Custom value for channel 0 (pass Color, only care about r value)
	
	for tile in battleMap.tilemap.keys():
		var tilePosition = battleMap.CoordsToPosition(tile)
		var isAccessible: bool = battleMap.tilemap[tile].terrainType == BattleTileData.BATTLE_TILE_TERRAIN_TYPE.WALKABLE
		var tileAvailableFormatted = Color(float(isAccessible), 0, 0, 0) # true -> 1.0, false -> 0.0
		
		st.set_uv(Vector2(0, 0))
		st.set_custom(0, tileAvailableFormatted)
		st.add_vertex(Vector3(tilePosition.x, 0.2, tilePosition.z))
		st.set_uv(Vector2(1, 0))
		st.set_custom(0, tileAvailableFormatted)
		st.add_vertex(Vector3(tilePosition.x + battleMap.tileSize.x, 0.2, tilePosition.z))
		st.set_uv(Vector2(0, 1))
		st.set_custom(0, tileAvailableFormatted)
		st.add_vertex(Vector3(tilePosition.x, 0.2, tilePosition.z + battleMap.tileSize.y))
		st.set_uv(Vector2(1, 1))
		st.set_custom(0, tileAvailableFormatted)
		st.add_vertex(Vector3(tilePosition.x + battleMap.tileSize.x, 0.2, tilePosition.z + battleMap.tileSize.y))
		
		st.add_index(indexCount)
		st.add_index(indexCount + 1)
		st.add_index(indexCount + 2)
		
		st.add_index(indexCount + 1)
		st.add_index(indexCount + 3)
		st.add_index(indexCount + 2)
		
		indexCount += 4
		
		var label: Label3D = Label3D.new()
		tilemapMesh.add_child(label)
		label.text = "{0},{1}".format([tile.x, tile.y])
		var labelPosition: Vector3 = Vector3(0,0,0)
		labelPosition.x = tilePosition.x + (battleMap.tileSize.x / 2.0)
		labelPosition.z = tilePosition.z + (battleMap.tileSize.y / 2.0)
		labelPosition.y = 0.2
		label.position = labelPosition
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.font_size = 32
		label.pixel_size = 0.016
		label.outline_size = 18
		
	st.generate_normals()
	var mesh: ArrayMesh = st.commit()
	tilemapMesh.mesh = mesh
	tilemapMesh.material_override = tilemapMeshMaterial
	battleMap.add_child(tilemapMesh)	# Child of BattleMap so it is freed when returning to the overworld
