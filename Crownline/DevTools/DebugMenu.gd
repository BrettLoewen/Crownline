class_name DebugMenu
extends Node

@onready var menuContents: PanelContainer = $"CanvasLayer/PanelContainer"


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
