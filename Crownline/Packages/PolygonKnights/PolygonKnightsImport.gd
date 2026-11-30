@tool
extends EditorScenePostImport

# Applies the PolygonKnights atlas materials to every surface of an imported FBX.
# Change these paths to swap the default variant used by all models.
const EnvironmentMaterial = "res://Packages/PolygonKnights/Materials/PolygonKnights_01.tres"
const CharacterMaterial = "res://Packages/PolygonKnights/Materials/Characters_01_Blue.tres"


func _post_import(scene: Node) -> Object:
	var path := CharacterMaterial if get_source_file().contains("/Characters/") else EnvironmentMaterial
	ApplyMaterial(scene, load(path))
	return scene


func ApplyMaterial(node: Node, material: Material) -> void:
	if node is MeshInstance3D and node.mesh:
		for i in node.mesh.get_surface_count():
			node.mesh.surface_set_material(i, material)
	for child in node.get_children():
		ApplyMaterial(child, material)
