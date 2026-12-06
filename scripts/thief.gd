extends CharacterBody2D

const VELOCIDADE = 80.0
const ALCANCE_ATAQUE = 58.0
const TEMPO_ATAQUE = 0.5
enum Estado { PARADO, PERSEGUINDO, ATACANDO }
var estd_atual = Estado.PERSEGUINDO
var pode_ataca = true
var jogador = null

@onready var sprite = $AnimatedSprite2D

func _ready() -> void:
	jogador = get_tree().get_first_node_in_group("jogador")
	sprite.play("parado")

func _physics_process(_delta: float) -> void:
	if (jogador == null):
		jogador = get_tree().get_first_node_in_group("jogador")
	if (jogador == null):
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
			if (pode_ataca):
				atacar()

func perseguir() -> void:
	var direcao = global_position.direction_to(jogador.global_position)
	velocity = direcao * VELOCIDADE
	move_and_slide()
	sprite.play("correndo")
	sprite.flip_h = velocity.x < 0

func atacar() -> void:
	pode_ataca = false
	velocity = Vector2.ZERO
	move_and_slide()
	sprite.play("atacando")
	await sprite.animation_finished
	await get_tree().create_timer(TEMPO_ATAQUE).timeout
	pode_ataca = true
