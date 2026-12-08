extends FileDialog
class_name Filebrowser

var CallBack:Callable

func open(callback:Callable, ...filter:Array) -> void:
	filters = filter
	CallBack = callback
	file_mode = FileDialog.FILE_MODE_OPEN_FILE
	popup_centered()
	Main.getOverlay().show()

func save(callback:Callable, ...filter:Array) -> void:
	filters = filter
	CallBack = callback
	file_mode = FileDialog.FILE_MODE_OPEN_FILE
	popup_centered()
	Main.getOverlay().show()

func _ready() -> void:
	file_selected.connect(on_select)
	close_requested.connect(on_close)
	canceled.connect(on_close)
	confirmed.connect(on_close)
	
	mode_overrides_title = false
	use_native_dialog = true
	title = "Cookycord! File Browser"

func on_select(path:String) -> void:
	CallBack.call(path)
	Main.getOverlay().hide()

func on_close() -> void:
	Main.getOverlay().hide()
