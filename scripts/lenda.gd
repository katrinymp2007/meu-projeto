extends CharacterBody2D
const SPEED = 200.0

@onready var sprite = $AnimatedSprite2D
@onready var bases_torres = [
	$"../torre1/Base",
	$"../torre2/Base",
	$"../torre3/Base",
	$"../torre4/Base"
]
var atacando = false
var protegendo = false
func _ready() -> void:
	sprite.animation_finished.connect(_on_animation_finished)

func _physics_process(_delta: float) -> void:
	var direction = Vector2.ZERO
	direction.x = Input.get_axis("esquerda", "direita")
	direction.y = Input.get_axis("cima", "baixo")
	
	if (atacando or protegendo) and direction != Vector2.ZERO:
		atacando = false
		protegendo = false
	if not atacando and not protegendo:
		if Input.is_action_just_pressed("ataque-cima"):
			iniciar_acao("ataque-cima")
		elif Input.is_action_just_pressed("ataque-baixo"):
			iniciar_acao("ataque-baixo")
		elif Input.is_action_just_pressed("proteger"):
			iniciar_acao("proteger")
	
	if atacando or protegendo:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	
	velocity = direction.normalized() *SPEED
	move_and_slide()
	var base_mais_proxima = bases_torres[0]
	var menor_distancia = global_position.distance_to(base_mais_proxima.global_position)

	for base in bases_torres:
		var distancia = global_position.distance_to(base.global_position)
		if distancia < menor_distancia:
			menor_distancia = distancia
			base_mais_proxima = base
	if global_position.y < base_mais_proxima.global_position.y:
		z_index = -1
	else:
		z_index = 0
	if direction != Vector2.ZERO:
		sprite.play("correndo")
		if direction.x < 0:
			sprite.flip_h = true
		elif direction.x > 0:
			sprite.flip_h = false
	else:
		sprite.play("parado")
		
func iniciar_acao(nome: String) -> void:
	atacando = nome == "ataque-cima" or nome == "ataque-baixo"
	protegendo = nome == "proteger"
	velocity = Vector2.ZERO
	sprite.play(nome)
func _on_animation_finished() -> void:
	if sprite.animation in ["ataque-cima", "ataque-baixo", "proteger"]:
		atacando = false
		protegendo = false
