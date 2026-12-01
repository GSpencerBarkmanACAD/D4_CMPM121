#food code

class_name Food
extends RefCounted

var cell: Vector2i


#yoinked from dragon.gd
func _init(start_cell: Vector2i) -> void:
	cell = start_cell
