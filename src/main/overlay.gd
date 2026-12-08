extends ColorRect
class_name Overlay

func setDialog(text:String) -> void:
	get_node("Dialog").text = text

func setTimeoutDialog(text:String, timeout:int) -> void:
	setDialog(text)
	await get_tree().create_timer(timeout).timeout
	hide()
	setDialog("See File Browser")
