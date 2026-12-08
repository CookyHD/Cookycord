extends Node
class_name SlotManager

var Files:DirAccess = DirAccess.open("")

func _ready() -> void:
	if not Files.dir_exists("slots"):
		Files.make_dir("slots")

func loadSlotPath(path:String) -> void:
	var file = FileAccess.open(path, FileAccess.READ)
	var data:Variant = JSON.parse_string(file.get_as_text())
	if data is Dictionary:
		Main.CurrentActivity["type"] = data.get("type", 0)
		Main.CurrentActivity["name"] = data.get("name", "")
		Main.CurrentActivity["url"] = data.get("url", "")
		Main.CurrentActivity["large_image"] = data.get("large_image", "")
		Main.CurrentActivity["large_text"] = data.get("large_text", "")
		Main.CurrentActivity["large_url"] = data.get("large_url", "")
		Main.CurrentActivity["small_image"] = data.get("small_image", "")
		Main.CurrentActivity["small_text"] = data.get("small_text", "")
		Main.CurrentActivity["small_url"] = data.get("small_url", "")
		Main.CurrentActivity["details"] = data.get("details", "")
		Main.CurrentActivity["detials_url"] = data.get("detials_url", "")
		Main.CurrentActivity["state"] = data.get("state", "")
		Main.CurrentActivity["state_url"] = data.get("state_url", "")
		Main.CurrentActivity["button_label"] = data.get("button_label", "")
		Main.CurrentActivity["button_url"] = data.get("button_url", "")
		Main.CurrentActivity["hourglass"] = data.get("hourglass", false)
	file.close()

func loadSlot(slot_name:String) -> void:
	loadSlotPath("slots/"+slot_name+".json")

func saveSlot(slot_name:String) -> void:
	var file = FileAccess.open("slots/"+slot_name+".json", FileAccess.WRITE_READ)
	var json:String = JSON.stringify({
		"type":Main.CurrentActivity["type"],
		"name": Main.CurrentActivity["name"],
		"url":Main.CurrentActivity["url"],
		"large_image": Main.CurrentActivity["large_image"],
		"large_text": Main.CurrentActivity["large_text"],
		"large_url": Main.CurrentActivity["large_url"],
		"small_image": Main.CurrentActivity["small_image"],
		"small_text": Main.CurrentActivity["small_text"],
		"small_url": Main.CurrentActivity["small_url"],
		"details": Main.CurrentActivity["details"],
		"detials_url": Main.CurrentActivity["detials_url"],
		"state": Main.CurrentActivity["state"],
		"state_url": Main.CurrentActivity["state_url"],
		"button_label": Main.CurrentActivity["button_label"],
		"button_url": Main.CurrentActivity["button_url"],
		"hourglass": Main.CurrentActivity["hourglass"]
	}, "\t")
	file.store_string(json)
	file.close()

func importSlot(path:String) -> void:
	var slot_name:String = path.get_file().substr(0,path.get_file().rfind("."))
	loadSlotPath(path)
	saveSlot(slot_name)

func getSlotNames() -> PackedStringArray:
	var array:PackedStringArray = PackedStringArray()
	for file_name:String in DirAccess.get_files_at("slots"):
		if file_name.ends_with(".json"):
			array.append(file_name.substr(0,file_name.rfind(".")))
	return array

func isOverride(slot_name:String) -> bool:
	return Files.file_exists("slots/"+slot_name+".json")
