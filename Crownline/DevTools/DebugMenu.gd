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
		if tilemapMesh != null:
			self.remove_child(tilemapMesh)
			tilemapMesh.queue_free()
		else:
			var tilemapStart: Vector3 = GameManager.instance.battleManager.battleMap.tilemapStartingPosition
			var tileSize: Vector2 = GameManager.instance.battleManager.battleMap.tileSize
			var indexCount: int = 0
			var st = SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for tile in GameManager.instance.battleManager.battleMap.tilemap.keys():
				var tileX = tilemapStart.x + (tile.x * tileSize.x)
				var tileZ = tilemapStart.z + (tile.y * tileSize.y)
				
				st.set_uv(Vector2(0, 0))
				st.add_vertex(Vector3(tileX, 0.1, tileZ))
				st.set_uv(Vector2(1, 0))
				st.add_vertex(Vector3(tileX + tileSize.x, 0.1, tileZ))
				st.set_uv(Vector2(0, 1))
				st.add_vertex(Vector3(tileX, 0.1, tileZ + tileSize.y))
				st.set_uv(Vector2(1, 1))
				st.add_vertex(Vector3(tileX + tileSize.x, 0.1, tileZ + tileSize.y))
				
				st.add_index(indexCount)
				st.add_index(indexCount + 1)
				st.add_index(indexCount + 2)
				
				st.add_index(indexCount + 1)
				st.add_index(indexCount + 3)
				st.add_index(indexCount + 2)
				
				indexCount += 4
			var mesh: ArrayMesh = st.commit()
			tilemapMesh = MeshInstance3D.new()
			tilemapMesh.mesh = mesh
			tilemapMesh.material_override = tilemapMeshMaterial
			self.add_child(tilemapMesh)
	else:
		print("Not in battle")
