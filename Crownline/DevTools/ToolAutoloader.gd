# Excluding class_name because autoloading makes it globally accessible anyway
extends Node

func _ready() -> void:
	if OS.has_feature("editor"):
		var debugMenuScene: PackedScene = load("res://DevTools/DebugMenu.tscn")
		var debugMenu = debugMenuScene.instantiate()
		self.add_child(debugMenu)
