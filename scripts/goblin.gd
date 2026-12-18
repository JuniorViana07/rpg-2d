extends CharacterBody2D

const VELOCIDADE = 45.0
const DISTANCIA_VISAO = 160.0
const QUADRO = Vector2i(160, 160)
const FORCA_EMPURRAO = 200.0
const DANO_CONTATO = 1

# nome: [linha da sheet, qtd de quadros, fps, loop]
const ANIMACOES = {
	"idle_down": [0, 4, 6, true],
	"idle_right": [1, 4, 6, true],
	"idle_left": [2, 4, 6, true],
	"idle_up": [3, 4, 6, true],
	"walk_down": [4, 8, 10, true],
	"walk_right": [5, 8, 10, true],
	"walk_left": [6, 8, 10, true],
	"walk_up": [7, 8, 10, true],
}

# arraste o Goblin Warrior.png para este campo no Inspetor
@export var sheet: Texture2D
@export var vida = 3

@onready var anim = $AnimatedSprite2D
@onready var contato = $Contato
@onready var barra = $BarraVida

var lado = "down"
var jogador = null
var morto = false
var empurrao = Vector2.ZERO

func _ready():
	anim.sprite_frames = SpriteUtil.criar_frames(sheet, QUADRO, ANIMACOES)
	anim.play("idle_down")
	jogador = get_tree().get_first_node_in_group("player")
	add_to_group("inimigos")
	barra.iniciar(vida)

func _physics_process(delta):
	if morto or jogador == null:
		return

	# levou um golpe: e empurrado e nao persegue nem causa dano por um instante
	if empurrao.length() > 10:
		velocity = empurrao
		move_and_slide()
		empurrao = empurrao.move_toward(Vector2.ZERO, 700 * delta)
		return

	var distancia = global_position.distance_to(jogador.global_position)

	if distancia < DISTANCIA_VISAO and distancia > 12:
		# persegue o jogador
		var direcao = (jogador.global_position - global_position).normalized()
		velocity = direcao * VELOCIDADE
		if abs(direcao.x) > abs(direcao.y):
			lado = "right" if direcao.x > 0 else "left"
		else:
			lado = "down" if direcao.y > 0 else "up"
		anim.play("walk_" + lado)
	else:
		velocity = Vector2.ZERO
		anim.play("idle_" + lado)

	move_and_slide()

	# o Area2D "Contato" detecta o jogador encostando
	# (o jogador tem tempo de invencibilidade, entao nao leva dano toda hora)
	for corpo in contato.get_overlapping_bodies():
		if corpo.has_method("receber_dano"):
			corpo.receber_dano(DANO_CONTATO)

func receber_dano(dano, origem = Vector2.ZERO):
	if morto:
		return
	vida -= dano
	barra.atualizar(vida)
	
	if origem != Vector2.ZERO:
		empurrao = (global_position - origem).normalized() * FORCA_EMPURRAO
	anim.modulate = Color.RED
	var tween = create_tween()
	tween.tween_property(anim, "modulate", Color.WHITE, 0.2)
	if vida <= 0:
		morto = true
		barra.visible = false
		remove_from_group("inimigos")
		velocity = Vector2.ZERO
		$CollisionShape2D.set_deferred("disabled", true)
		# 30% de chance de curar 1 de vida ao matar
		if randf() < 0.3 and jogador.has_method("curar"):
			jogador.curar(1)
		tween.tween_callback(queue_free)
