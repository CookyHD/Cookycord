extends Node
class_name DiscordRPC

var Pipe:FileAccess = null
var Connected:bool = false
var Dirty:bool = false

const MAX_PIPE_INDEX:int = 9

const OP_HANDSHAKE:int = 0
const OP_FRAME:int = 1
const OP_CLOSE:int = 2
const OP_PING:int = 3
const OP_PONG:int = 4

const TIMEOUT:int = 5

var AppID:String = ""
var User:Dictionary = {}
var Activity:Dictionary = {}

var LastConnection:int = 0
var Nonce:int = 0

signal on_warning(warning:String)
signal on_connect
signal on_disconnect

func _process(_delta:float) -> void:
	if !isSystemValid():
		return
	if Pipe == null:
		if LastConnection <= getTime():
			LastConnection = getTime() + TIMEOUT
			if open_pipe():
				send(OP_HANDSHAKE,{
					"v": 1,
					"client_id": AppID
				})
		return
	poll()
	if Dirty and Connected:
		Dirty = false
		send(OP_FRAME, {
			"cmd": "SET_ACTIVITY",
			"args": {
				"pid": OS.get_process_id(),
				"activity": Activity
			},
			"nonce": str(Nonce)
		})
		Nonce += 1

func setAppID(id:String) -> void:
	if AppID.is_empty():
		AppID = id
		LastConnection = 0
		return
	if AppID != id:
		AppID = id
		close_pipe()

func getUser() -> Dictionary:
	return User

func setActivity(activity:Dictionary) -> void:
	Activity = activity
	Dirty = true

func clearActivity() -> void:
	setActivity({})

func poll() -> void:
	if Pipe == null: return
	if Pipe.get_length() >= 8:
		var op:int = Pipe.get_32()
		var length:int = Pipe.get_32()
		var body:Dictionary = {}
		if length > 0:
			var json:Variant = JSON.parse_string(Pipe.get_buffer(length).get_string_from_utf8())
			if json is Dictionary: body = json
		recive(op, body)

func send(op:int ,data:Dictionary) -> void:
	if Pipe == null: return
	var buffer:PackedByteArray = JSON.stringify(data).to_utf8_buffer()
	Pipe.store_32(op)
	Pipe.store_32(buffer.size())
	Pipe.store_buffer(buffer)
	Pipe.flush()
	if Pipe.get_error() != OK:
		close_pipe()

func recive(op:int ,data:Dictionary) -> void:
	match op:
		OP_FRAME:
			if data.get("evt", "") == "ERROR":
				var warning:String = str(data.get("data", {}).get("message", {}))
				on_warning.emit(warning)
				push_warning(warning)
			if !Connected and data.get("cmd", "") == "DISPATCH" and data.get("evt", "") == "READY":
				User = data.get("data", {}).get("user", {})
				Connected = true
				on_connect.emit()
		OP_PING:
			send(OP_PONG, data)
		OP_CLOSE:
			close_pipe()

func open_pipe() -> bool:
	if AppID == "":
		return false
	if OS.get_name() == "Windows":
		for index:int in MAX_PIPE_INDEX + 1:
			var path:String = "//?/pipe/discord-ipc-" + str(index)
			Pipe = FileAccess.open(path, FileAccess.READ_WRITE)
			if Pipe == null:
				continue
			return true
		return false
	else:
		return false

func close_pipe() -> void:
	Pipe = null
	Connected = false
	User = {}
	LastConnection = 0
	Nonce = 0
	on_disconnect.emit()

func isSystemValid() -> bool:
	if DisplayServer.get_name() == "headless": return false
	return ["Windows", "macOS", "Linux"].has(OS.get_name())

func getTime() -> int:
	return int(Time.get_unix_time_from_system())
