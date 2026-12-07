extends Area2D

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func _on_body_entered(body: Node2D) -> void:
	if (body.is_in_group("jogador")):
		ContadorFase.avanca_fase()
		get_tree().call_deferred("change_scene_to_file", "res://cenas/mapa_batalha.tscn")
