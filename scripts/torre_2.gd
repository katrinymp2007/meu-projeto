extends Node2D

var jogador = null

@onready var base = $Base
@onready var sprite = $Sprite2D
func _ready() -> void:
	jogador = get_tree().get_first_node_in_group("jogador")
	
func _process(_delta: float) -> void:
	if (jogador == null):
		return
		#parte do efeito que muda de frente pra traz a torre
	if (jogador.global_position.y < base.global_position.y):
		sprite.z_index = 1
	else:
		sprite.z_index = 0
