extends Node2D

# cena que carrega ao completar a fase (escolha no Inspetor)
@export_file("*.tscn") var proxima_fase = ""
# marque na ultima fase: ao matar todos os inimigos, o jogador vence
@export var ultima_fase = false

@onready var jogador = $Player
@onready var vida_label = $HUD/VidaLabel
@onready var inimigos_label = $HUD/InimigosLabel
@onready var game_over_label = $HUD/GameOverLabel
@onready var vitoria_label = get_node_or_null("HUD/VitoriaLabel")
@onready var saida = $Saida

var acabou = false
var venceu = false

func _ready():
	jogador.vida_mudou.connect(_atualizar_vida)
	jogador.morreu.connect(_ao_morrer)
	saida.body_entered.connect(_ao_entrar_na_saida)
	game_over_label.hide()
	if vitoria_label:
		vitoria_label.hide()
	_atualizar_vida(jogador.vida) 
	# limita a camera ao tamanho do mapa pintado na camada Agua
	var area = $Agua.get_used_rect()
	var tam = $Agua.tile_set.tile_size
	var camera = $Player/Camera2D
	camera.limit_left = area.position.x * tam.x
	camera.limit_top = area.position.y * tam.y
	camera.limit_right = area.end.x * tam.x
	camera.limit_bottom = area.end.y * tam.y

func _process(_delta):
	var restantes = get_tree().get_nodes_in_group("inimigos").size()
	inimigos_label.text = "Inimigos: " + str(restantes)
	if ultima_fase and restantes == 0 and not venceu and not acabou:
		venceu = true
		if vitoria_label:
			vitoria_label.show()

func _atualizar_vida(vida):
	vida_label.text = "Vida: " + str(vida)

func _ao_morrer():
	acabou = true
	game_over_label.show()

func _ao_entrar_na_saida(corpo):
	# so passa de fase se todos os inimigos morreram
	if corpo != jogador or proxima_fase == "":
		return
	if get_tree().get_nodes_in_group("inimigos").size() == 0:
		get_tree().change_scene_to_file(proxima_fase)

func _unhandled_input(event):
	if not event.is_action_pressed("ui_accept"):
		return
	if venceu:
		get_tree().change_scene_to_file("res://cenas/menu.tscn")
	elif acabou:
		get_tree().reload_current_scene()
