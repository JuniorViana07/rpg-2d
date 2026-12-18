extends Area2D

const VELOCIDADE = 350.0
const TEMPO_DE_VIDA = 2.0

var direcao: Vector2 = Vector2.RIGHT
var dano: int = 1


func _ready() -> void:
	collision_layer = 0
	# Detecta APENAS camada 2 (inimigos = 2) e camada 3 (arvores/construcoes = 4)
	collision_mask = 2 | 4  # equivale a 6
	body_entered.connect(_ao_atingir_corpo)

	scale = Vector2(1,1) # mantenha o valor que voce escolheu
	rotation = direcao.angle()

	get_tree().create_timer(TEMPO_DE_VIDA).timeout.connect(queue_free)


func _physics_process(delta: float) -> void:
	position += direcao * VELOCIDADE * delta


func _ao_atingir_corpo(corpo: Node2D) -> void:
	# Se for inimigo (camada 2), aplica dano
	if corpo.has_method("receber_dano"):
		corpo.receber_dano(dano, global_position)

	# Desaparece ao bater em inimigos (camada 2) ou arvores/construcoes (camada 3)
	queue_free()
