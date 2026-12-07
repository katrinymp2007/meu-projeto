extends Area2D
const TEMPO = 4.0
func _ready() -> void:
	$AnimatedSprite2D.play()
	await get_tree().create_timer(TEMPO).timeout
	queue_free()
func coleta_alimento(body: Node2D) -> void:
	if (body.is_in_group("jogador")):
		print("Alimento coletado!")
		queue_free()
