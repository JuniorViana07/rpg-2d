extends CharacterBody2D

const VELOCIDADE = 60.0
const DISTANCIA_VISAO = 240.0
const QUADRO = Vector2i(128, 128)
const DANO_CONTATO = 1
const DISTANCIA_CONTATO = 50
const FORCA_EMPURRAO = 220.0

# nome: [linha da sheet, qtd de quadros, fps, loop]
const ANIMACOES = {
	"idle_right": [0, 4, 6, true],
	"idle_left": [1, 4, 6, true],
	"walk_left": [2, 6, 10, true],
	"idle_down": [3, 4, 6, true],
}



# arraste o Goblin_Chieftain_sheet.png para este campo no Inspetor
@export var sheet: Texture2D
@export var vida = 10

@onready var anim = $AnimatedSprite2D
@onready var barra = $BarraVida

var vida_max = 0
var jogador = null
var morto = false
var empurrao = Vector2.ZERO

func _ready():
	add_to_group("inimigos") # ou remova essa linha se nao usar grupo para inimigos
	motion_mode = MOTION_MODE_FLOATING
	collision_layer = 2  # MANTEM o goblin na camada 2 (inimigos)
	collision_mask = 1 | 2 | 4  # equivale a 7 (colide com player, outros inimigos e arvores)
	vida_max = vida
	barra.iniciar(vida_max)
	anim.sprite_frames = SpriteUtil.criar_frames(sheet, QUADRO, ANIMACOES)
	anim.play("idle_down")
	jogador = get_tree().get_first_node_in_group("player")
	add_to_group("inimigos")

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

	# abaixo de metade da vida ele fica furioso e mais rapido
	var velocidade = VELOCIDADE
	if vida <= vida_max / 2:
		velocidade = VELOCIDADE * 1.6

	if distancia < DISTANCIA_VISAO and distancia > 12:
		var direcao = (jogador.global_position - global_position).normalized()
		velocity = direcao * velocidade
		# so existe animacao de andar para a esquerda, entao espelhamos
		anim.flip_h = direcao.x > 0
		anim.play("walk_left")
	else:
		velocity = Vector2.ZERO
		anim.flip_h = false
		anim.play("idle_down")

	move_and_slide()

	# encostou no jogador: causa dano
	# o contato e medido dos pes do chefe (centro + 40 px para baixo)
	var distancia_pes = (global_position + Vector2(0, 40)).distance_to(jogador.global_position)
	if distancia_pes < DISTANCIA_CONTATO:
		jogador.receber_dano(DANO_CONTATO)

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
		tween.tween_callback(queue_free)
