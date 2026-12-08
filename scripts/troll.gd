extends CharacterBody2D

const VELOCIDADE = 80.0
const ALCANCE_ATAQUE = 89.0
const TEMPO_ATAQUE = 0.5
const VIDA = 30
enum Estado { PARADO, PERSEGUINDO, ATACANDO }
var estd_atual = Estado.PERSEGUINDO
var vida_atual = VIDA
var pode_ataca = true
var jogador = null

@onready var sprite = $AnimatedSprite2D
@onready var area_ataque = $Area_ataque/CollisionPolygon2D

func _ready() -> void:
	jogador = get_tree().get_first_node_in_group("jogador")
	sprite.play("parado")
	area_ataque.disabled = true

func _physics_process(_delta: float) -> void:
	if (jogador == null):
		jogador = get_tree().get_first_node_in_group("jogador")
	if (not pode_ataca):
		return
	var distc = global_position.distance_to(jogador.global_position)
	if (distc <= ALCANCE_ATAQUE):
		mudar_estd(Estado.ATACANDO)
	else:
		mudar_estd(Estado.PERSEGUINDO)
	executar_estd()

func mudar_estd(novo_estd: Estado) -> void:
	if (estd_atual == novo_estd):
		return
	estd_atual = novo_estd

func executar_estd() -> void:
	match estd_atual:
		Estado.PARADO:
			velocity = Vector2.ZERO
			move_and_slide()
			sprite.play("parado")
		Estado.PERSEGUINDO:
			perseguir()
		Estado.ATACANDO:
			print("TROLL ENTROU NO ATAQUE")
			if (pode_ataca):
				atacar()

func perseguir() -> void:
	var direcao = global_position.direction_to(jogador.global_position)
	velocity = direcao * VELOCIDADE
	move_and_slide()
	sprite.play("andando")
	sprite.flip_h = velocity.x < 0
	if (sprite.flip_h):
		area_ataque.scale.x = -1
	else:
		area_ataque.scale.x = 1
	#parte de ativ/desat o ataque inimigo
func atacar() -> void:
	pode_ataca = false
	velocity = Vector2.ZERO
	move_and_slide()
	desat_ataque()
	sprite.play("atacando")
	while(sprite.frame !=2):
		await sprite.frame_changed
	ativ_ataque()
	await sprite.frame_changed
	desat_ataque()
	while(sprite.frame !=5):
		await sprite.frame_changed
	ativ_ataque()
	await sprite.animation_finished
	desat_ataque()
	await get_tree().create_timer(TEMPO_ATAQUE).timeout
	pode_ataca = true
	
func ativ_ataque() -> void:
	area_ataque.disabled = false
	print("Ativado")
	
func desat_ataque() -> void:
	area_ataque.disabled = true
	print("desativado")
	
func recebe_ataque(body: Node2D) -> void:
	if body.is_in_group("jogador"):
		body.recebe_dano(8)
		
func recebe_dano(quantidade: int) -> void:
	vida_atual = vida_atual - quantidade
	if (vida_atual <= 0):
		var gerenciador = get_tree().get_first_node_in_group("gerenciar_itens")
		if (gerenciador != null):
			gerenciador.call_deferred("gerar_colet", global_position)
		queue_free()
