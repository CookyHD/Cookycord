extends Node
class_name Main

static var Enabled:bool = false
static var CurrentActivity:Dictionary = {}

const VERSION:String = "0.2"
const APP_NAME:String = "Cookycord"

static var Intance:Main = null

static var CurrentSlotName:String = ""

static var QuickSlotName1:String = ""
static var QuickSlotName2:String = ""
static var QuickSlotName3:String = ""

static var AppId:String = ""

func _ready() -> void:
	Intance = self
	getSettings().removeAutoStart()

func _process(_delta:float) -> void:
	getDiscord().setAppID(AppId)
	if Input.is_action_just_pressed("Save"):
		getSlotManager().saveSlot(CurrentSlotName)

static func getSettings() -> Settings:
	return Intance.get_node("Settings")

static func getSlotManager() -> SlotManager:
	return Intance.get_node("SlotManager")

static func getGithubUpdater() -> GithubUpdater:
	return Intance.get_node("GithubUpdater")

static func getDiscord() -> DiscordRPC:
	return Intance.get_node("Discord")

static func getSystemTray() -> Tray:
	return Intance.get_node("SystemTray")

static func getLargeLocalImage() -> LocalImage:
	return Intance.get_node("LargeLocalImage")

static func getSmallLocalImage() -> LocalImage:
	return Intance.get_node("SmallLocalImage")

static func getFilebrowser() -> Filebrowser:
	return Intance.get_node("Filebrowser")

static func getWindowUI() -> WindowUI:
	return Intance.get_node("WindowBar")

static func getOverlay() -> Overlay:
	return Intance.get_node("Overlay")

static func show_main_window() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_SKIP_TASKBAR, false)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	Main.getSystemTray().visible = false

static func hide_main_window() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_SKIP_TASKBAR, true)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)
	Main.getSystemTray().visible = true


func remove_autoStart() -> void:
	if OS.get_name() != "Windows": return
	var reg_path = "HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run"
	print(OS.execute("reg", ["delete", reg_path, "/v", APP_NAME, "/f"]))

func add_autostart() -> void:
	if OS.get_name() != "Windows": return
	var path:String = OS.get_executable_path()
	var reg_path = "HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run"
	print(OS.execute("reg", ["add", reg_path, "/v", APP_NAME, "/t", "REG_SZ", "/d", path, "/f"]))
