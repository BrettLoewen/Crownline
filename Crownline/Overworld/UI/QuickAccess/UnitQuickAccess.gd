class_name UnitQuickAccess
extends PanelContainer


signal barClicked(unitName: String)
signal detailsClicked(unitName: String)


@export var unitNameLabel: RichTextLabel

var unitData: UnitData


func Setup(newUnitData: UnitData) -> void:
	unitData = newUnitData
	
	unitNameLabel.text = unitData.name
	
	reset_size()


func _on_button_pressed() -> void:
	barClicked.emit(unitData.name)


func _on_focus_unit_button_pressed() -> void:
	print("Focus " + unitData.name)


func _on_open_unit_ui_button_pressed() -> void:
	print("Open UI for " + unitData.name)
	detailsClicked.emit(unitData.name)
