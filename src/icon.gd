@tool

extends Control
class_name Icon

@export var texture:Texture2D = null:
	set(value):
		texture = value
		queue_redraw()

func _draw() -> void:
	draw_texture_rect(texture, Rect2(Vector2.ZERO,size), false)
