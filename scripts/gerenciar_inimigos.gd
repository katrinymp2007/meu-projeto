extends Node
var tipos_inimg = [ preload("res://cenas/inimigo_1.tscn")]
var quant_inimg = 5
var intervalo = 7.0
var inimg_vivo = 0
var fim_inimg = false

@onready var pontos_surgir = $"../Ponto_surg"
@onready var portal_retrn = $"../PortalRetorno"

func _ready() -> void:
	iniciar_surgimentos()
	
func _process(delta: float) -> void:
	pass
	
func surgir_inimigo() -> void:
	var escolher_inimg = tipos_inimg.pick_random()
	var inimigo = escolher_inimg.instantiate()
	var pontos = pontos_surgir.get_children()
	var ponto_achado = pontos.pick_random()
	get_tree().current_scene.add_child(inimigo)
	inimg_vivo = inimg_vivo + 1
	inimigo.tree_exited.connect(_on_inimigo_removido)
	inimigo.global_position = ponto_achado.global_position
	
func iniciar_surgimentos() -> void:
	for i in range(quant_inimg):
		surgir_inimigo()
		await get_tree().create_timer(intervalo).timeout
	fim_inimg = true
	
func _on_inimigo_removido() -> void:
	inimg_vivo = inimg_vivo - 1
	print("Inimigos que faltam: ", inimg_vivo)
	if (fim_inimg and inimg_vivo == 0):
		portal_retrn.liberar_portal()
