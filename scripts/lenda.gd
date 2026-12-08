extends CharacterBody2D
signal ataque_iniciado
const SPEED = 200.0

@onready var sprite = $AnimatedSprite2D
@onready var dano_cima = $Area_ataque/dano_cima
@onready var dano_baixo = $Area_ataque/dano_baixo
@onready var game_over = $HUD/game_over
@onready var venceu_1 = $HUD/venceu_1
@onready var venceu_2 = $HUD/venceu_2

var vida_max = 0
var vida_atual = 0
var morreu = false
var moedas = 0
var comida = 0
var agua = null
var base_tor = []
var atacando = false
var protegendo = false
var estava_agua = false
var caiu_agua = false
var ult_posicao = Vector2.ZERO
var efeito_queda = preload("res://cenas/efeito_queda.tscn")

func _ready() -> void:
	vida_max = ContadorFase.vida_max()
	vida_atual = vida_max
	$HUD/barra_vida.max_value = vida_max
	$HUD/barra_vida.value = vida_atual
	sprite.animation_finished.connect(_on_animation_finished)
	ult_posicao = global_position
	agua = get_node_or_null("../../agua")
	for i in range(1, 5):
		var base = get_node_or_null("../torre" + str(i) + "/Base")
		if (base != null):
			base_tor.append(base)
			
func _physics_process(_delta: float) -> void:
	var direcao = Vector2.ZERO
	direcao.x = Input.get_axis("esquerda", "direita")
	direcao.y = Input.get_axis("cima", "baixo")
	if (caiu_agua):
		velocity = Vector2.ZERO
		move_and_slide()
		return
	if ((atacando or protegendo) and direcao != Vector2.ZERO):
		atacando = false
		protegendo = false
	if (not atacando and not protegendo):
		if (Input.is_action_just_pressed("ataque-cima")):
			inicia("ataque-cima")
		elif (Input.is_action_just_pressed("ataque-baixo")):
			inicia("ataque-baixo")
		elif (Input.is_action_just_pressed("proteger")):
			inicia("proteger")
	if (atacando or protegendo):
		velocity = Vector2.ZERO
		move_and_slide()
		return
	velocity = direcao.normalized() *SPEED
	move_and_slide()
	var entrou_agua = esta_agua()
	if (entrou_agua and not estava_agua):
		if (direcao != Vector2.ZERO):
			ult_posicao -= direcao.normalized() * 60.0
		inicia_queda_agua()
	if (not entrou_agua):
		ult_posicao = global_position
	estava_agua = entrou_agua
	if (base_tor.size() > 0):
		var base_proxima = base_tor[0]
		var menor_distc = global_position.distance_to(base_proxima.global_position)

		for base in base_tor:
			var distc = global_position.distance_to(base.global_position)
			if (distc < menor_distc):
				menor_distc = distc
				base_proxima = base
	z_index = 0
	if (direcao != Vector2.ZERO):
		sprite.play("correndo")
		if (direcao.x < 0):
			sprite.flip_h = true
		elif (direcao.x > 0):
			sprite.flip_h = false
	else:
		sprite.play("parado")
	if (sprite.flip_h):
		$Area_ataque.scale.x = -1
	else:
		$Area_ataque.scale.x = 1
		
func inicia(nome: String) -> void:
	atacando = nome == "ataque-cima" or nome == "ataque-baixo"
	protegendo = nome == "proteger"
	velocity = Vector2.ZERO
	sprite.play(nome)
	if (atacando):
		ataque_iniciado.emit()
		
func _on_animation_finished() -> void:
	if (sprite.animation in ["ataque-cima", "ataque-baixo", "proteger"]):
		atacando = false
		protegendo = false
		
func esta_agua() -> bool:
	if (agua == null):
		return false
	var posicao_local = agua.to_local(global_position)
	var coordenada_tile = agua.local_to_map(posicao_local)
	return agua.get_cell_source_id(coordenada_tile) != -1
	
func inicia_queda_agua() -> void:
	if (caiu_agua):
		return
	caiu_agua = true
	velocity = Vector2.ZERO
	var posic_queda = global_position
	var efeito = efeito_queda.instantiate()
	get_tree().current_scene.add_child(efeito)
	efeito.global_position = posic_queda
	efeito.z_index = 10
	#efeito pra sumir na agua
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.4)
	tween.tween_property(self, "global_position:y", posic_queda.y + 15.0, 0.8)
	
	await tween.finished
	await get_tree().create_timer(0.1).timeout
	await efeito.get_node("AnimatedSprite2D").animation_finished
	global_position = ult_posicao
	#efeito de volta da agua
	var tween_esmaecer = create_tween()
	tween_esmaecer.tween_property(sprite, "modulate:a", 1.0, 0.8)
	await tween_esmaecer.finished
	caiu_agua = false
	
func _process(_delta: float) -> void:
	if (atacando and sprite.frame == 2):
		if (sprite.animation == "ataque-cima"):
			dano_cima.set_deferred("disabled", false)
		elif (sprite.animation == "ataque-baixo"):
			dano_baixo.set_deferred("disabled", false)
	else:
		dano_cima.set_deferred("disabled", true)
		dano_baixo.set_deferred("disabled", true)
		
func detecta_inimigo(body: Node2D) -> void:
	var inimigo = body.get_parent()
	if (body.has_method("recebe_dano")):
		body.recebe_dano(2)
func recebe_dano(quantidade: int) -> void:
	if (protegendo):
		return
	if (morreu):
		return
	vida_atual = vida_atual - quantidade
	$HUD/barra_vida.value = vida_atual
	print("quantidade de vida: ", vida_atual)
	if (vida_atual <= 0):
		morreu = true
		get_tree().paused = true
		game_over.visible = true
		await get_tree().create_timer(3.0).timeout
		get_tree().paused = false
		get_tree().change_scene_to_file("res://cenas/tela_menu.tscn")
func mostra_vit() -> void:
	venceu_1.visible = true
	await get_tree().create_timer(3.7).timeout
	venceu_1.visible = false
	venceu_2.visible = true
	await get_tree().create_timer(4.0).timeout
	get_tree().change_scene_to_file("res://cenas/tela_menu.tscn")
