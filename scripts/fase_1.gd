extends Node2D

# cena que carrega ao completar a fase (escolha no Inspetor da Fase1)
@export_file("*.tscn") var proxima_fase = ""

@onready var jogador = $Player
@onready var vida_label = $HUD/VidaLabel
@onready var inimigos_label = $HUD/InimigosLabel
@onready var game_over_label = $HUD/GameOverLabel
@onready var saida = $Saida

var acabou = false

func _ready():
	jogador.vida_mudou.connect(_atualizar_vida)
	jogador.morreu.connect(_ao_morrer)
	saida.body_entered.connect(_ao_entrar_na_saida)
	game_over_label.hide()
	_atualizar_vida(jogador.vida)

func _process(_delta):
	var restantes = get_tree().get_nodes_in_group("inimigos").size()
	inimigos_label.text = "Inimigos: " + str(restantes)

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
	# Enter reinicia a fase depois de morrer
	if acabou and event.is_action_pressed("ui_accept"):
		get_tree().reload_current_scene()
