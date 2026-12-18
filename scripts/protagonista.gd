extends BaseCharacter

signal vida_mudou(vida)
signal morreu

const CENA_FLECHA = preload("res://cenas/flecha.tscn")
const VIDA_MAX = 70
const DANO = 1
const ESCALA = 3.0
const ALCANCE = 30.0

var vida = VIDA_MAX
var lado = 1  # 1 = direita, -1 = esquerda (so para virar o sprite)
var olhar = Vector2.RIGHT  # direcao do golpe: 4 direcoes
var atacando = false
var tomando_dano = false
var invencivel = false
var morto = false
var hitbox: Area2D


func _ready():
	add_to_group("player")
	motion_mode = MOTION_MODE_FLOATING
	collision_layer = 1
	collision_mask = 1 | 2 | 4  # equivale a 7 (camadas 1, 2 e 3)
	_animation.scale = Vector2(ESCALA, ESCALA)
	_animation.position = Vector2(0, -28)  # leva os pes do sprite para a origem
	_configurar_animacoes()
	_criar_colisao()
	_criar_hitbox()
	_criar_camera()
	_animation.frame_changed.connect(_ao_mudar_quadro)
	_animation.play("Idle")


func _configurar_animacoes():
	# ajusta velocidade e garante que ataques, dano e morte NAO fiquem em loop
	var frames = _animation.sprite_frames
	var config = {
		"Idle": [8.0, true],
		"Run": [10.0, true],
		"Attack1": [12.0, false],
		"Attack2": [12.0, false],
		"Shotter": [12.0, false],
		"Damage": [10.0, false],
		"Death": [8.0, false],
	}
	for nome in config:
		if frames.has_animation(nome):
			frames.set_animation_speed(nome, config[nome][0])
			frames.set_animation_loop(nome, config[nome][1])


func _criar_colisao():
	# colisao nos pes do personagem (a origem agora fica nos pes)
	var forma = RectangleShape2D.new()
	forma.size = Vector2(24, 10)
	$CollisionShape2D.shape = forma
	$CollisionShape2D.position = Vector2(0, -4)


func _criar_hitbox():
	hitbox = Area2D.new()
	hitbox.collision_layer = 0
	hitbox.collision_mask = 2
	hitbox.monitorable = false
	var area = CollisionShape2D.new()
	var circulo = CircleShape2D.new()
	circulo.radius = 28.0
	area.shape = circulo
	hitbox.add_child(area)
	add_child(hitbox)


func _criar_camera():
	# o nome precisa ser Camera2D: o script da fase usa $Player/Camera2D
	var camera = Camera2D.new()
	camera.name = "Camera2D"
	camera.position_smoothing_enabled = true
	add_child(camera)


func _physics_process(_delta):
	if morto or atacando or tomando_dano:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	# Verifica os 3 ataques
	if Input.is_action_just_pressed("left_attack"):
		var anim = _left_attack_name if _left_attack_name != "" else "Attack1"
		atacar(anim)
		return
	elif Input.is_action_just_pressed("right_attack"):
		var anim = _right_attack_name if _right_attack_name != "" else "Attack2"
		atacar(anim)
		return
	elif Input.is_action_just_pressed("space_attack"):
		var anim = _space_attack_name if _space_attack_name != "" else "Shotter"
		atacar(anim)
		return

	var direcao = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direcao * _move_speed
	move_and_slide()

	if direcao != Vector2.ZERO:
		# lado dominante do movimento define para onde o golpe vai
		if abs(direcao.x) >= abs(direcao.y):
			lado = 1 if direcao.x > 0 else -1
			olhar = Vector2.RIGHT if direcao.x > 0 else Vector2.LEFT
			_animation.flip_h = lado < 0
		else:
			olhar = Vector2.DOWN if direcao.y > 0 else Vector2.UP
		_animation.play("Run")
	else:
		_animation.play("Idle")


func atacar(nome_animacao: String):
	atacando = true
	_attack_animation_name = nome_animacao
	hitbox.position = Vector2(0, -12) + olhar * ALCANCE
	_animation.play(nome_animacao)


func _ao_mudar_quadro():
	if not atacando:
		return

	var anim_atual = _animation.animation

	if (anim_atual == "Attack1" or anim_atual == "Attack2") and _animation.frame == 5:
		for corpo in hitbox.get_overlapping_bodies():
			if corpo.has_method("receber_dano"):
				corpo.receber_dano(DANO, global_position)

	elif anim_atual == "Shotter" and _animation.frame == 8:
		disparar_flecha()


func disparar_flecha():
	var flecha = CENA_FLECHA.instantiate()
	flecha.direcao = olhar.normalized()
	flecha.dano = DANO
	# Aumente o numero negativo do Y (ex: -28 a -36) para subir a flecha ate a altura do arco
	flecha.global_position = global_position + Vector2(0, -25) + olhar * 16.0
	get_parent().add_child(flecha)

func receber_dano(dano, _origem = Vector2.ZERO):
	if invencivel or morto:
		return
	vida -= dano
	vida_mudou.emit(vida)
	if vida <= 0:
		morrer()
		return

	# Cancela qualquer ataque em andamento e toca a animacao de dano
	atacando = false
	tomando_dano = true
	invencivel = true
	_animation.play("Damage")
	_animation.modulate = Color(1, 0.4, 0.4)

	await get_tree().create_timer(1.0).timeout
	if not morto:
		_animation.modulate = Color.WHITE
	invencivel = false


func morrer():
	morto = true
	atacando = false
	tomando_dano = false
	velocity = Vector2.ZERO
	_animation.modulate = Color.WHITE
	_animation.play("Death")


func curar(qtd):
	if morto:
		return
	vida = min(vida + qtd, VIDA_MAX)
	vida_mudou.emit(vida)


# sobrescreve a funcao do BaseCharacter; o parametro opcional corrige o erro do sinal
func _on_animated_sprite_2d_animation_finished(_anim_name: StringName = &"") -> void:
	if morto:
		morreu.emit()
	elif tomando_dano:
		tomando_dano = false
	elif atacando:
		atacando = false
