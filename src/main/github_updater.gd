extends Node
class_name GithubUpdater

var HTTP:HTTPRequest = HTTPRequest.new()

var Downloading:bool = false

var MESSAGE_TIME:int = 2

func _ready() -> void:
	add_child(HTTP)
	HTTP.request_completed.connect(recive)

func update_and_restart() -> void:
	Main.getOverlay().show()
	Main.getOverlay().setDialog("Checking for Update..")
	HTTP.request("https://api.github.com/repos/CookyHD/Cookycord/releases/latest", ["User-Agent: Cookycord"])

func recive(result:int, code:int, _headers:PackedStringArray, body:PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or not str(code).begins_with("2") or (body.is_empty() and  not Downloading):
		Downloading = false
		Main.getOverlay().setTimeoutDialog("Update Failed..", MESSAGE_TIME)
		return
	if not Downloading:
		var json:Variant = JSON.parse_string(body.get_string_from_utf8())
		var latest_version:String
		if json is Dictionary:
			latest_version = json.get("name", "")
		if Main.VERSION != latest_version:
			HTTP.download_file = "Cookycord.pck"
			HTTP.request("https://github.com/CookyHD/Cookycord/releases/download/" + latest_version + "/Cookycord.pck")
			Downloading = true
			Main.getOverlay().setDialog("Downloading Update..")
		else:
			Main.getOverlay().setTimeoutDialog("No Update Avaiable..", MESSAGE_TIME)
	else:
		Main.getOverlay().setDialog("Update Done, Restarting..")
		await get_tree().create_timer(MESSAGE_TIME).timeout
		OS.set_restart_on_exit(true)
		get_tree().quit()
