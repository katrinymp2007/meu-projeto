extends Node
var thief = preload("res://cenas/thief.tscn")
var minotaur = preload("res://cenas/minotaur.tscn")
var imp = preload("res://cenas/imp.tscn")
var torch = preload("res://cenas/torch.tscn")
var troll = preload("res://cenas/troll.tscn")
var intervalo = 1.0
var inimg_vivo = 0
var seq_inimg = []
var indic_inimg = 0

@onready var pontos_surgir = $"../Ponto_surg"
@onready var portal_retrn = $"../Portal_retrn"
func _ready() -> void:
	iniciar_surgimentos()
	print("Fase: ", ContadorFase.f_atual)
	print("Quantidade de inimigos: ", seq_inimg.size())
	
#essa parte eu mesmo desnhei como eu queria a vinda dos inimigos
func monta_fase() -> void:
	seq_inimg.clear()
	indic_inimg = 0
	match ContadorFase.f_atual:
		1: 
			for i in range(19):
				seq_inimg.append(thief)
		2: 
			for i in range(3):
				for j in range(3):
					seq_inimg.append(thief)
				for j in range(3):
					seq_inimg.append(torch)
		3: 
			for i in range(15):
				seq_inimg.append(torch)
		4: 
			for i in range(10):
				seq_inimg.append(imp)
		5: 
			for i in range(3):
				for j in range(3):
					seq_inimg.append(thief)
				seq_inimg.append(imp)
		6: 
			for i in range(4):
				for j in range(3):
					seq_inimg.append(torch)
				seq_inimg.append(imp)
		7:
			for i in range(5):
				seq_inimg.append(thief)
				seq_inimg.append(torch)
			seq_inimg.append(minotaur)
		8:
			for i in range(2):
				for j in range(5):
					seq_inimg.append(torch)
				seq_inimg.append(minotaur)
		9:
			for i in range(3):
				seq_inimg.append(thief)
			for i in range(2):
				seq_inimg.append(imp)
			seq_inimg.append(minotaur)
		10:
			for i in range(3):
				seq_inimg.append(thief)
			for i in range(3):
				seq_inimg.append(imp)
			for i in range(3):
				seq_inimg.append(torch)
			seq_inimg.append(minotaur)
			for i in range(3):
				seq_inimg.append(thief)
			seq_inimg.append(troll)
			
func surgir_inimigo() -> void:
	print("Iniciando surgimento")
	var escolher_inimg = seq_inimg[indic_inimg]
	print("Iniciando surgimento123", escolher_inimg)
	indic_inimg = indic_inimg + 1
	var inimigo = escolher_inimg.instantiate()
	print("Iniciando surgimento1234", inimigo)
	var pontos = pontos_surgir.get_children()
	var ponto_achado = pontos.pick_random()
	$"../Inimigos".add_child(inimigo)
	inimg_vivo = inimg_vivo + 1
	inimigo.tree_exited.connect(_on_inimigo_removido)
	inimigo.global_position = ponto_achado.global_position
	print("Inimigo criado na posição: ", inimigo.global_position)
	
func iniciar_surgimentos() -> void:
	monta_fase()

	print("Fase atual: ", ContadorFase.f_atual)
	print("Inimigos na sequência: ", seq_inimg.size())

	if (seq_inimg.is_empty()):
		print("Nenhum inimigo foi adicionado!")
		return

	surgir_inimigo()
	
func _on_inimigo_removido() -> void:
	if (not is_inside_tree()):
		return
	inimg_vivo = inimg_vivo - 1
	print("Inimigos que faltam ", seq_inimg.size() - indic_inimg)
	if (indic_inimg < seq_inimg.size()):
		await get_tree().create_timer(intervalo).timeout
		if (not is_inside_tree()):
			return
		surgir_inimigo()
	else:
		if (ContadorFase.f_atual == 10):
			await get_tree().create_timer(1.0).timeout
			var jogador = get_tree().get_first_node_in_group("jogador")
			if (is_instance_valid(jogador)):
				jogador.mostra_vit()
		else:
			if (is_instance_valid(portal_retrn)):
				portal_retrn.liberar_portal()
