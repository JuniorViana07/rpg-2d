extends CharacterBody2D

const VELOCIDADE = 100.0
const SHEET = preload("res://assets/Void-Megapack V1/Void-Megapack V1/Goblins/Barbarian/Barbarian.png")
const QUADRO = Vector2i(160, 160)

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
}

@onready var anim = $AnimatedSprite2D

var lado = "down"  # para onde o personagem esta olhando

func _ready():
	anim.sprite_frames = SpriteUtil.criar_frames(SHEET, QUADRO, ANIMACOES)
	anim.play("idle_down")

func _physics_process(_delta):
	var direcao = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direcao * VELOCIDADE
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
