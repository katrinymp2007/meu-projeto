extends Node2D

func _ready() -> void:
	pass 

func _process(delta: float) -> void:
	pass
func tela_conex(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		get_tree().change_scene_to_file("res://cenas/tela_2.tscn")
