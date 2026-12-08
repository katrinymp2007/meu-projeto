extends Node2D

@export var moeda: PackedScene
@export var carne: PackedScene
@onready var inicio = $inicio
@onready var fim = $fim

func gerar_colet(posicao: Vector2) -> void:
	if (randf() <= 0.68):
		var nova_moeda = moeda.instantiate()
		add_child(nova_moeda)
		nova_moeda.global_position = posicao
	if (randf() <= 0.40):
		var nova_carne = carne.instantiate()
		add_child(nova_carne)
		var posicao_carne = Vector2(
			randf_range(minf(inicio.global_position.x, fim.global_position.x), maxf(inicio.global_position.x, fim.global_position.x)),
			randf_range(minf(inicio.global_position.y, fim.global_position.y), maxf(inicio.global_position.y, fim.global_position.y)))
		nova_carne.global_position = posicao_carne
