extends Node
class_name Settings

func loadSettings() -> void:
	var file = FileAccess.open("settings.json", FileAccess.READ)
	var data:Variant = JSON.parse_string(file.get_as_text())
	if file is Dictionary:
		Main.CurrentSlotName = data.get("CurrentSlotName", "default")
		Main.QuickSlotName1 = data.get("QuickSlotName1", "default")
		Main.QuickSlotName2 = data.get("QuickSlotName2", "default")
		Main.QuickSlotName3 = data.get("QuickSlotName3", "default")
		Main.AppId = data.get("AppId", "")
	file.close()

func saveSettings() -> void:
	var file = FileAccess.open("settings.json", FileAccess.WRITE_READ)
	var json:String = JSON.stringify({
		"CurrentSlotName": Main.CurrentSlotName,
		"QuickSlotName1": Main.QuickSlotName1,
		"QuickSlotName2": Main.QuickSlotName2,
		"QuickSlotName3": Main.QuickSlotName3,
		"AppId": Main.AppId
	}, "\t")
	file.store_string(json)
	file.close()
