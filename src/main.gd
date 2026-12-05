extends Node

var Discord:DiscordRichPresence = DiscordRichPresence.new()

var TimeStamp:int = 0
var CurrentSaveSlot:int = 1

var NeedsRefresh:bool = false

var CurrentActivity:Dictionary = {}
var LastUpdate:int = 0

@onready var TimeOffset:SpinBox = $Control/VBoxContainer1/HBoxContainer10/TimeOffset
@onready var Name:LineEdit = $Control/VBoxContainer1/Name
@onready var LargeImage:LineEdit = $Control/VBoxContainer1/HBoxContainer1/LargeImage
@onready var LargeText:LineEdit = $Control/VBoxContainer1/HBoxContainer1/LargeText
@onready var LargeURL:LineEdit = $Control/VBoxContainer1/HBoxContainer1/LargeURL
@onready var SmallImage:LineEdit = $Control/VBoxContainer1/HBoxContainer2/SmallImage
@onready var SmallText:LineEdit = $Control/VBoxContainer1/HBoxContainer2/SmallText
@onready var SmallURL:LineEdit = $Control/VBoxContainer1/HBoxContainer2/SmallURL
@onready var Details:LineEdit = $Control/VBoxContainer1/HBoxContainer3/Details
@onready var DetialsURL:LineEdit = $Control/VBoxContainer1/HBoxContainer3/DetialsURL
@onready var State:LineEdit = $Control/VBoxContainer1/HBoxContainer4/State
@onready var StateURL:LineEdit = $Control/VBoxContainer1/HBoxContainer4/StateURL
@onready var ButtonLabel:LineEdit = $Control/VBoxContainer1/HBoxContainer5/ButtonLabel
@onready var ButtonURL:LineEdit = $Control/VBoxContainer1/HBoxContainer5/ButtonURL
@onready var Select1:Button = $Control/VBoxContainer1/HBoxContainer/Select1
@onready var Idicator1:Circle = $Control/VBoxContainer1/HBoxContainer/Outline/Idicator1
@onready var Select2:Button = $Control/VBoxContainer1/HBoxContainer7/Select2
@onready var Idicator2:Circle = $Control/VBoxContainer1/HBoxContainer7/Outline/Idicator2
@onready var Select3:Button = $Control/VBoxContainer1/HBoxContainer8/Select3
@onready var Idicator3:Circle = $Control/VBoxContainer1/HBoxContainer8/Outline/Idicator3
@onready var Save:Button = $Control/VBoxContainer1/HBoxContainer10/Save
@onready var Load:Button = $Control/VBoxContainer1/HBoxContainer10/Load
@onready var Start:Button = $Control/VBoxContainer1/HBoxContainer9/Start
@onready var Restart:Button = $Control/VBoxContainer1/HBoxContainer9/Restart
@onready var AppID:LineEdit = $Control/VBoxContainer1/HBoxContainer9/AppID

@onready var Min:Button = $Control/Window/HBoxContainer/Min
@onready var Close:Button = $Control/Window/HBoxContainer/Close
@onready var Drag:Control = $Control/Window/HBoxContainer/DragZone

@onready var Hourglass:Button = $Control/VBoxContainer1/HBoxContainer10/Hourglass
@onready var HourglassTooltip:RichTextLabel = $Control/VBoxContainer1/HBoxContainer10/Hourglass/Tooltip

@onready var ResetTime:Button = $Control/VBoxContainer1/HBoxContainer10/ResetTime
@onready var ResetTimeTooltip:RichTextLabel = $Control/VBoxContainer1/HBoxContainer10/ResetTime/Tooltip

func _ready() -> void:
	TimeStamp = getTime()
	Discord.presence_disconnected.connect(onDiscordDissconnect)
	
	get_window().close_requested.connect(onWindowClose)
	
	Start.pressed.connect(onStart)
	Restart.pressed.connect(onRestart)
	
	Select1.pressed.connect(onSelect.bind(1))
	Select2.pressed.connect(onSelect.bind(2))
	Select3.pressed.connect(onSelect.bind(3))
	
	Save.pressed.connect(onSave)
	Load.pressed.connect(onLoad)
	
	loadSettings()
	
	Close.pressed.connect(onClose)
	Min.pressed.connect(onMin)
	
	Drag.gui_input.connect(onDrag)
	
	ResetTime.pressed.connect(onResetTime)

var WindowOffset:Vector2i = Vector2i.ZERO
var MouseOffset:Vector2i = Vector2i.ZERO
var isDraging:bool = false

func _process(_delta: float) -> void:
	if Discord.app_id != AppID.text:
		Discord.app_id = AppID.text
		NeedsRefresh = true
	if Input.is_action_just_pressed("Save"):
		saveSlot(CurrentSaveSlot)
		saveSettings()
	if isDraging:
		DisplayServer.window_set_position(WindowOffset + (DisplayServer.mouse_get_position() - MouseOffset))
	if Hourglass.is_hovered(): HourglassTooltip.show()
	else: HourglassTooltip.hide()
	if ResetTime.is_hovered(): ResetTimeTooltip.show()
	else: ResetTimeTooltip.hide()

func _physics_process(_delta: float) -> void:
	refresh_time()

func onDrag(event: InputEvent) -> void:
	if not event is InputEventMouseButton: return
	event = event as InputEventMouseButton
	if not event.button_index == MouseButton.MOUSE_BUTTON_LEFT: return
	if event.pressed:
		isDraging = true
		MouseOffset = DisplayServer.mouse_get_position()
		WindowOffset = DisplayServer.window_get_position()
	else:
		isDraging = false

func getSetting(data:Variant, key:String, default:Variant = "") -> Variant:
	if data == null:
		return default
	if data.has(key):
		return data.get(key)
	return default

func loadSlot(id:int) -> void:
	var file = FileAccess.open("slot"+str(id)+".json", FileAccess.READ)
	var data:Variant
	if file == null: data = null
	else:
		data = JSON.parse_string(file.get_as_text())
		file.close()
	Name.text = getSetting(data, "Name")
	LargeImage.text = getSetting(data, "LargeImage")
	LargeText.text = getSetting(data, "LargeText")
	LargeURL.text = getSetting(data, "LargeURL")
	SmallImage.text = getSetting(data, "SmallImage")
	SmallText.text = getSetting(data, "SmallText")
	SmallURL.text = getSetting(data, "SmallURL")
	Details.text = getSetting(data, "Details")
	DetialsURL.text = getSetting(data, "DetialsURL")
	State.text = getSetting(data, "State")
	StateURL.text = getSetting(data, "StateURL")
	ButtonLabel.text = getSetting(data, "ButtonLabel")
	ButtonURL.text = getSetting(data, "ButtonURL")
	Hourglass.button_pressed = getSetting(data, "Hourglass", false)

func saveSlot(id:int) -> void:
	var file = FileAccess.open("slot"+str(id)+".json", FileAccess.WRITE_READ)
	var json:String = JSON.stringify({
		"Name": Name.text,
		"LargeImage": LargeImage.text,
		"LargeText": LargeText.text,
		"LargeURL": LargeURL.text,
		"SmallImage": SmallImage.text,
		"SmallText": SmallText.text,
		"SmallURL": SmallURL.text,
		"Details": Details.text,
		"DetialsURL": DetialsURL.text,
		"State": State.text,
		"StateURL": StateURL.text,
		"ButtonLabel": ButtonLabel.text,
		"ButtonURL": ButtonURL.text,
		"Hourglass": Hourglass.button_pressed
	}, "\t")
	file.store_string(json)
	file.close()
	
func loadSettings() -> void:
	var file = FileAccess.open("settings.json", FileAccess.READ)
	var data:Variant
	if file == null: data = null
	else:
		data = JSON.parse_string(file.get_as_text())
		file.close()
	onSelect(getSetting(data, "CurrentSaveSlot", 1))
	TimeOffset.value = getSetting(data, "TimeOffset", 0)
	AppID.text = getSetting(data, "AppID")

func saveSettings() -> void:
	var file = FileAccess.open("settings.json", FileAccess.WRITE_READ)
	var json:String = JSON.stringify({
		"CurrentSaveSlot": CurrentSaveSlot,
		"TimeOffset": TimeOffset.value,
		"AppID": AppID.text,
	}, "\t")
	file.store_string(json)
	file.close()

func onStart() -> void:
	if Discord.get_parent() == null:
		Restart.disabled = false
		Start.disabled = true
		add_child(Discord)
		refresh()

func onSelect(id:int) -> void:
	(get("Idicator"+str(CurrentSaveSlot)) as Circle).hide()
	(get("Idicator"+str(id)) as Circle).show()
	CurrentSaveSlot = id;
	loadSlot(CurrentSaveSlot)

func onSave() -> void:
	saveSlot(CurrentSaveSlot)

func onLoad() -> void:
	loadSlot(CurrentSaveSlot)

func onRestart() -> void:
	if NeedsRefresh:
		onDiscordDissconnect()
	refresh()

func onClose() -> void:
	onWindowClose()
	get_tree().quit()

func onMin() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)

func onWindowClose() -> void:
	saveSettings()
	Discord.clear_activity()

func refresh() -> void:
	var data:Dictionary = {
		"type": 0,
		"assets": {},
		"timestamps": {}
	}
	if !Hourglass.button_pressed:
		data["timestamps"]["start"] = TimeStamp - TimeOffset.value
	else:
		data["timestamps"]["end"] = (getTime() + 10) + ((getTime() - TimeStamp) + TimeOffset.value)
	if !Name.text.is_empty():
		data["name"] = Name.text
	if !LargeImage.text.is_empty():
		data["assets"]["large_image"] = LargeImage.text
	if !LargeText.text.is_empty():
		data["assets"]["large_text"] = LargeText.text
	if !LargeURL.text.is_empty():
		data["assets"]["large_url"] = LargeURL.text
	if !SmallImage.text.is_empty():
		data["assets"]["small_image"] = SmallImage.text
	if !SmallText.text.is_empty():
		data["assets"]["small_text"] = SmallText.text
	if !SmallURL.text.is_empty():
		data["assets"]["small_url"] = SmallURL.text
	if !Details.text.is_empty():
		data["details"] = Details.text
	if !DetialsURL.text.is_empty():
		data["details_url"] = DetialsURL.text
	if !State.text.is_empty():
		data["state"] = State.text
	if !StateURL.text.is_empty():
		data["state_url"] = StateURL.text
	if !ButtonLabel.text.is_empty():
		addButtons(data)
		data["buttons"][0]["label"] = ButtonLabel.text
	if !ButtonURL.text.is_empty():
		addButtons(data)
		data["buttons"][0]["url"] = ButtonURL.text
	Discord.set_activity(data)
	CurrentActivity = data

func refresh_time() -> void:
	if CurrentActivity.is_empty():
		return
	if !CurrentActivity["timestamps"].has("end"):
		return
	
	if getTime() >= LastUpdate + 5:
		CurrentActivity["timestamps"]["end"] = (getTime() + 10) + ((getTime() - TimeStamp) + TimeOffset.value)
		Discord.set_activity(CurrentActivity)
		LastUpdate = getTime()

func onDiscordDissconnect() -> void:
	Discord.connect_now()

func onResetTime() -> void:
	TimeStamp = getTime()
	refresh()

func addButtons(data:Dictionary) -> void:
	if !data.has("buttons"):
		data["buttons"] = [{}]

func getTime() -> int:
	return int(Time.get_unix_time_from_system())
