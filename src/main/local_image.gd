extends Node
class_name LocalImage

var HTTP:HTTPRequest = HTTPRequest.new()

var FilePath:String = ""

var WaitingForRequest:bool = false

var Uploaded:bool = false
var URL:String = ""
var Address:String = ""

var TIMEOUT:int = 5
var EXPIERE_TIME:int = 600

var LastUpload:int = 0
var ExpieresAt:int = 0

var Failed:bool = false

var MISSING_PICTURE_ADDRESS:String = "https:test"

func _ready() -> void:
	add_child(HTTP)
	HTTP.request_completed.connect(recived)

func _process(_delta:float) -> void:
	if FilePath.is_empty(): return
	if Address.is_empty():
		if LastUpload <= getTime():
			if Uploaded:
				HTTP.request(URL)
				WaitingForRequest = true
				LastUpload = getTime() + TIMEOUT
			else:
				sendFile()
				WaitingForRequest = true
				LastUpload = getTime() + TIMEOUT
		return
	else:
		if ExpieresAt <= getTime():
			reset()

func getAddress() -> String:
	if Address.is_empty(): return MISSING_PICTURE_ADDRESS
	if ExpieresAt <= getTime(): return MISSING_PICTURE_ADDRESS
	return Address

func setFile(path:String) -> void:
	if FilePath != path:
		FilePath = path
		reset()

func reset() -> void:
	URL = ""
	Address = ""
	Uploaded = false
	ExpieresAt = 0

func recived(resault:int, code:int, _headers:PackedStringArray, body:PackedByteArray) -> void:
	
	WaitingForRequest = false
	var url:String
	
	if resault != HTTPRequest.RESULT_SUCCESS or not str(code).begins_with("2"):
		Failed = true
		return
	Failed = false
	
	if not Uploaded:
		print(body.get_string_from_utf8())
		var json:Variant = JSON.parse_string(body.get_string_from_utf8())
		if json is Dictionary:
			url = json.get("data", {}).get("url", "")
		if not url.is_empty():
			URL = url
			Uploaded = true
			LastUpload = 0
	else:
		url = find_in_between(body.get_string_from_utf8(), "<a class=\"download\" href=\"", "\">")
		if not url.is_empty():
			Address = url
			print(url)

func sendFile() -> void:
	
	var file_data:PackedByteArray = FileAccess.get_file_as_bytes(FilePath)
	var buffer:PackedByteArray = PackedByteArray()
	
	var BOUND := "TEMPAPIFILEUPLOAD" + str(Time.get_unix_time_from_system())
	
	var dot:int = FilePath.rfind(".")
	
	var data_part_1:String = ""
	data_part_1 += "--" + BOUND + "\r\n"
	data_part_1 += "Content-Disposition: form-data; name=\"file\"; filename=image." + FilePath.substr(dot+1) + "\r\n"
	data_part_1 += "Content-Type: image/"+ FilePath.substr(dot+1) + "\r\n\r\n"
	
	var data_part_2:String = ""
	data_part_2 += "\r\n"
	data_part_2 += "--" + BOUND + "\r\n"
	data_part_2 += "Content-Disposition: form-data; name=\"expire\"" + "\r\n\r\n"
	data_part_2 += str(EXPIERE_TIME) + "\r\n"
	data_part_2 += "--" + BOUND + "--\r\n"
	
	buffer.append_array(data_part_1.to_utf8_buffer())
	buffer.append_array(file_data)
	buffer.append_array(data_part_2.to_utf8_buffer())
	
	var headers := [
		"Content-Type: multipart/form-data; boundary=" + BOUND
	]
	
	HTTP.request_raw(
		"https://tmpfiles.org/api/v1/upload",
		headers,
		HTTPClient.METHOD_POST,
		buffer
	)
	
	ExpieresAt = getTime() + (EXPIERE_TIME - 60)

func find_in_between(text:String, match1:String, match2:String) -> String:
	var pos1:int = text.find(match1) + match1.length()
	if pos1 == -1:
		return ""
	var pos2:int = text.find(match2, pos1)
	if pos2 == -1:
		return ""
	return text.substr(pos1, pos2 - pos1)

func getTime() -> int:
	return int(Time.get_unix_time_from_system())
