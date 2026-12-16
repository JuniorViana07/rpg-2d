extends CharacterBody2D

const VELOCIDADE = 45.0
const DISTANCIA_VISAO = 160.0
const QUADRO = Vector2i(160, 160)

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

var lado = "down"
var jogador = null
var morto = false

func _ready():
	anim.sprite_frames = SpriteUtil.criar_frames(sheet, QUADRO, ANIMACOES)
	anim.play("idle_down")
	jogador = get_tree().get_first_node_in_group("player")
	add_to_group("inimigos")

const DANO_CONTATO = 1
const DISTANCIA_CONTATO = 32.0

func _physics_process(_delta):
	if morto or jogador == null:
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

	# encostou no jogador: causa dano (o jogador tem tempo de invencibilidade)
	if distancia < DISTANCIA_CONTATO:
		jogador.receber_dano(DANO_CONTATO)

func receber_dano(dano):
	if morto:
		return
	vida -= dano
	# pisca vermelho ao levar o golpe
	anim.modulate = Color.RED
	var tween = create_tween()
	tween.tween_property(anim, "modulate", Color.WHITE, 0.2)
	if vida <= 0:
		morto = true
		remove_from_group("inimigos")
		velocity = Vector2.ZERO
		$CollisionShape2D.set_deferred("disabled", true)
		tween.tween_callback(queue_free)
		remove_from_group("inimigos")
