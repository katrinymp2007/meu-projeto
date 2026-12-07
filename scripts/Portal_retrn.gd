extends Area2D

var portal_lib = false

func _ready() -> void:
	visible = false
	monitoring = false

func liberar_portal() -> void:
	portal_lib = true
	visible = true
	monitoring = true

func _on_body_entered(body: Node2D) -> void:
	if (portal_lib and body.is_in_group("jogador")):
		get_tree().call_deferred("change_scene_to_file", "res://cenas/mapa.tscn")
