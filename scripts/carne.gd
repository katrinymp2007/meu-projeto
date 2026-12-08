extends Area2D
const TEMPO = 4.0
func _ready() -> void:
	$AnimatedSprite2D.play()
	await get_tree().create_timer(TEMPO).timeout
	queue_free()
func coleta_alimento(body: Node2D) -> void:
	if (body.is_in_group("jogador")):
		body.vida_atual = min(body.vida_atual + 3, body.vida_max)
		body.get_node("HUD/barra_vida").value = body.vida_atual
		body.comida += 1
		body.get_node("HUD/fundo_comida/cont_comida").text = "Alimentos: " + str(body.comida)
		print("Alimento coletado!")
		queue_free()
