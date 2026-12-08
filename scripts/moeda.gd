extends Area2D
const TEMPO = 4.0
func _ready() -> void:
	await get_tree().create_timer(TEMPO).timeout
	queue_free()

func coleta_moeda(body: Node2D) -> void:
	if (body.is_in_group("jogador")):
		body.vida_atual = min(body.vida_atual + 2, body.vida_max)
		body.get_node("HUD/barra_vida").value = body.vida_atual
		body.moedas += 1
		body.get_node("HUD/fundo_moeda/cont_moeda").text = "Moedas: " + str(body.moedas)
		print("Moeda coletada!")
		queue_free()
