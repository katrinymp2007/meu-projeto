extends Area2D
const TEMPO = 4.0
func _ready() -> void:
	await get_tree().create_timer(TEMPO).timeout
	queue_free()

func coleta_moeda(body: Node2D) -> void:
	if (body.is_in_group("jogador")):
		print("Moeda coletada!")
		queue_free()
