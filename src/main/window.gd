extends Control
class_name WindowUI

@onready var CloseButton:Button = $TopBar/Close
@onready var ToTrayButton:Button = $TopBar/ToTray
@onready var DragZone:Control = $TopBar/Drag

var WindowOffset:Vector2i = Vector2i.ZERO
var MouseOffset:Vector2i = Vector2i.ZERO
var isDraging:bool = false

func _ready() -> void:
	CloseButton.pressed.connect(onClose)
	ToTrayButton.pressed.connect(onToTray)
	DragZone.gui_input.connect(onDrag)

func _process(_delta:float) -> void:
	if isDraging:
		DisplayServer.window_set_position(WindowOffset + (DisplayServer.mouse_get_position() - MouseOffset))

func onToTray() -> void:
	Main.hide_main_window()

func onClose() -> void:
	get_tree().quit()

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
