extends CharacterBody2D

signal vida_mudou(vida)
signal morreu

const VELOCIDADE = 100.0
const VELOCIDADE_RAPIDA = 180.0
const SHEET = preload("res://assets/Void-Megapack V1/Void-Megapack V1/Goblins/Barbarian/Barbarian.png")
const QUADRO = Vector2i(160, 160)
const VIDA_MAX = 50
const DANO = 1
const ALCANCE = 36

const DIRECOES = {
	"right": Vector2.RIGHT,
	"left": Vector2.LEFT,
	"down": Vector2.DOWN,
	"up": Vector2.UP,
}

# nome: [linha da sheet, qtd de quadros, fps, loop]
const ANIMACOES = {
	"idle_down": [0, 9, 10, true],
	"idle_up": [1, 9, 10, true],
	"walk_down": [2, 6, 10, true],
	"walk_up": [3, 6, 10, true],
	"idle_right": [4, 9, 10, true],
	"idle_left": [5, 9, 10, true],
	"walk_right": [6, 6, 10, true],
	"walk_left": [7, 6, 10, true],
	"attack_down": [9, 6, 12, false],
	"attack_right": [10, 6, 12, false],
	"attack_left": [11, 6, 12, false],
	"attack_up": [12, 6, 12, false],
	"death": [20, 10, 10, false],
}

@onready var anim = $AnimatedSprite2D
@onready var hitbox = $Hitbox

var lado = "down"  # para onde o personagem esta olhando
var atacando = false
var vida = VIDA_MAX
var invencivel = false
var morto = false

func _ready():
	anim.sprite_frames = SpriteUtil.criar_frames(SHEET, QUADRO, ANIMACOES)
	anim.animation_finished.connect(_ao_terminar_animacao)
	anim.frame_changed.connect(_ao_mudar_quadro)
	anim.play("idle_down")

func _physics_process(_delta):
	if morto:
		velocity = Vector2.ZERO
		return

	# durante o ataque o personagem fica parado
	if atacando:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if Input.is_action_just_pressed("attack"):
		atacar()
		return

	var direcao = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var correndo = Input.is_key_pressed(KEY_SHIFT)
	velocity = direcao * (VELOCIDADE_RAPIDA if correndo else VELOCIDADE)
	move_and_slide()

	if direcao != Vector2.ZERO:
		# escolhe o lado dominante do movimento
		if abs(direcao.x) > abs(direcao.y):
			lado = "right" if direcao.x > 0 else "left"
		else:
			lado = "down" if direcao.y > 0 else "up"
		anim.play("walk_" + lado)
	else:
		anim.play("idle_" + lado)

func atacar():
	atacando = true
	# posiciona o golpe a frente do personagem, na altura dos pes
	hitbox.position = Vector2(0, 30) + DIRECOES[lado] * ALCANCE
	anim.play("attack_" + lado)

func _ao_mudar_quadro():
	# o golpe acerta no quadro 3 da animacao
	if atacando and anim.animation.begins_with("attack") and anim.frame == 3:
		for corpo in hitbox.get_overlapping_bodies():
			if corpo.has_method("receber_dano"):
				corpo.receber_dano(DANO, global_position)

func receber_dano(dano):
	if invencivel or morto:
		return
	vida -= dano
	vida_mudou.emit(vida)
	if vida <= 0:
		morrer()
		return
	# fica invencivel por 1 segundo, piscando em vermelho
	invencivel = true
	anim.modulate = Color(1, 0.4, 0.4)
	await get_tree().create_timer(1.0).timeout
	anim.modulate = Color.WHITE
	invencivel = false

func morrer():
	morto = true
	atacando = false
	velocity = Vector2.ZERO
	anim.modulate = Color.WHITE
	anim.play("death")

func _ao_terminar_animacao():
	if morto:
		morreu.emit()
	elif atacando:
		atacando = false
		
func curar(qtd):
	if morto:
		return
	vida = min(vida + qtd, VIDA_MAX)
	vida_mudou.emit(vida)
