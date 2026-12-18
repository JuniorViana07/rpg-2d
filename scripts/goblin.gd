extends CharacterBody2D

const VELOCIDADE = 45.0
const DISTANCIA_VISAO = 160.0
const DISTANCIA_ATAQUE = 36.0
const QUADRO = Vector2i(100, 100)
const FORCA_EMPURRAO = 200.0
const DANO_ATAQUE = 1
const ESCALA = 2.0 # ajuste se quiser ele maior ou menor (ex: 3.0 igual ao protagonista)

# nome: [linha da sheet, qtd de quadros, fps, loop]
const ANIMACOES = {
	"idle": [0, 6, 8, true],
	"walk": [1, 8, 10, true],
	"attack1": [2, 6, 12, false],
	"attack2": [3, 6, 12, false],
	"damage": [4, 4, 10, false],
	"death": [5, 4, 8, false],
}

# Carrega direto a nova sprite do Orc (ou voce pode deixar @export e arrastar no Inspetor)
@export var sheet: Texture2D = preload("res://assets/Tiny RPG Character Asset Pack 01 v2.0 -Free Soldier&Orc/Characters(100x100 split)/Orc/Orc with shadows/Orc.png")
@export var vida = 3

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var barra = $BarraVida

var jogador = null
var atacando = false
var tomando_dano = false
var morto = false
var acertou_neste_ataque = false
var empurrao = Vector2.ZERO


func _ready():
	add_to_group("inimigos")
	motion_mode = MOTION_MODE_FLOATING
	collision_layer = 2  # mantem na camada 2 (inimigos)
	collision_mask = 1 | 2 | 4  # colide com player (1), outros inimigos (2) e arvores (3)

	anim.scale = Vector2(ESCALA, ESCALA)
	anim.sprite_frames = SpriteUtil.criar_frames(sheet, QUADRO, ANIMACOES)
	anim.animation_finished.connect(_ao_terminar_animacao)
	anim.frame_changed.connect(_ao_mudar_quadro)
	anim.play("idle")

	jogador = get_tree().get_first_node_in_group("player")
	barra.iniciar(vida)


func _physics_process(delta):
	if morto or jogador == null:
		return

	# Aplica empurrao quando leva golpe
	if empurrao.length() > 10:
		velocity = empurrao
		move_and_slide()
		empurrao = empurrao.move_toward(Vector2.ZERO, 700 * delta)
		return

	# Enquanto estiver atacando ou tomando dano, fica parado esperando a animacao terminar
	if atacando or tomando_dano:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var distancia = global_position.distance_to(jogador.global_position)
	var direcao = (jogador.global_position - global_position).normalized()

	# Vira o sprite para o lado do jogador
	if abs(direcao.x) > 0.1:
		anim.flip_h = direcao.x < 0

	if distancia <= DISTANCIA_ATAQUE:
		iniciar_ataque()
	elif distancia < DISTANCIA_VISAO:
		velocity = direcao * VELOCIDADE
		anim.play("walk")
	else:
		velocity = Vector2.ZERO
		anim.play("idle")

	move_and_slide()


func iniciar_ataque():
	atacando = true
	acertou_neste_ataque = false
	velocity = Vector2.ZERO
	# Alterna aleatoriamente entre attack1 e attack2
	var nome_ataque = "attack1" if randf() < 0.5 else "attack2"
	anim.play(nome_ataque)


func _ao_mudar_quadro():
	if not atacando or acertou_neste_ataque or jogador == null:
		return

	# No quadro 3 o machado desce nas duas animacoes de ataque
	if (anim.animation == "attack1" or anim.animation == "attack2") and anim.frame == 3:
		var distancia = global_position.distance_to(jogador.global_position)
		if distancia <= DISTANCIA_ATAQUE + 12.0:
			jogador.receber_dano(DANO_ATAQUE)
			acertou_neste_ataque = true


func receber_dano(dano, origem = Vector2.ZERO):
	if morto:
		return
	vida -= dano
	barra.atualizar(vida)

	if origem != Vector2.ZERO:
		empurrao = (global_position - origem).normalized() * FORCA_EMPURRAO

	if vida <= 0:
		morrer()
		return

	# Cancela ataque e toca animacao de dano
	atacando = false
	tomando_dano = true
	anim.play("damage")


func morrer():
	morto = true
	atacando = false
	tomando_dano = false
	remove_from_group("inimigos")
	velocity = Vector2.ZERO
	barra.visible = false
	$CollisionShape2D.set_deferred("disabled", true)

	# 30% de chance de curar 1 de vida ao matar
	if randf() < 0.3 and jogador and jogador.has_method("curar"):
		jogador.curar(1)

	anim.play("death")


func _ao_terminar_animacao():
	if morto:
		queue_free()
	elif tomando_dano:
		tomando_dano = false
	elif atacando:
		atacando = false
