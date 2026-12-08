extends StatusIndicator
class_name Tray

var Menu:PopupMenu = PopupMenu.new()
var SubMenu:PopupMenu = PopupMenu.new()

enum Items {
	ENABLED = 1,
	SHOW,
	EXIT,
	SLOT1,
	SLOT2,
	SLOT3,
}

func _ready() -> void:
	SubMenu.add_item("Slot 1", Items.SLOT1)
	SubMenu.add_item("Slot 2", Items.SLOT2)
	SubMenu.add_item("Slot 3", Items.SLOT3)
	Menu.add_child(SubMenu)
	Menu.add_check_item("Enabled", Items.ENABLED)
	Menu.add_item("Show", Items.SHOW)
	Menu.add_submenu_node_item("Quick Slot", SubMenu)
	Menu.add_separator()
	Menu.add_item("Exit", Items.EXIT)
	add_child(Menu)
	icon = load("res://res/texture/icon/icon.svg")
	menu = Menu.get_path()
	visible = false
	Menu.id_pressed.connect(onItemClick)
	SubMenu.id_pressed.connect(onItemClick)
	pressed.connect(onClick)

func _process(_delta:float) -> void:
	Menu.set_item_checked(Items.ENABLED-1, Main.Enabled)

func onClick(mouse_mask:int, _pos:Vector2i) -> void:
	if mouse_mask == MouseButton.MOUSE_BUTTON_LEFT:
		Main.show_main_window()

func onItemClick(item:int) -> void:
	match item:
		Items.ENABLED:
			Main.Enabled = not Main.Enabled
		Items.SHOW:
			Main.show_main_window()
		Items.EXIT:
			get_tree().quit()
		Items.SLOT1:
			print("SLOT1")
		Items.SLOT2:
			print("SLOT2")
		Items.SLOT3:
			print("SLOT3")
