extends Control

# Ajuste este caminho para o nome exato da sua primeira fase
const CENA_JOGO = "res://cenas/fase1.tscn"

@onready var quadros: Array[Control] = [
	$QuadroContainer/Quadro1,
	$QuadroContainer/Quadro2,
	$QuadroContainer/Quadro3,
]
@onready var texto_lore: Label = $MolduraHQ/TextoLore
@onready var dica_pular: Label = $MolduraHQ/DicaPular

const TEXTOS: Array[String] = [
	"Por muito tempo, nosso herói treinou longe de casa, dominando a espada e o arco...",
	"Ao voltar para o seu vilarejo, encontrou destruição: uma horda goblin atacava as construções!",
	"Agora, restam apenas sua coragem e suas armas. Ele precisa derrotar todos eles!\nSetas/WASD: Andar | Clique Esq/Dir: Espada | Espaço: Arco",
]

var quadro_atual: int = 0
var tween_texto: Tween
var transicionando: bool = false


func _ready() -> void:
	for i in range(quadros.size()):
		quadros[i].visible = (i == 0)
		quadros[i].modulate.a = 1.0 if i == 0 else 0.0

	_mostrar_quadro(0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("space_attack"):
		if transicionando:
			return
		# Se o texto ainda estiver digitando, completa ele na hora
		if tween_texto and tween_texto.is_running():
			tween_texto.kill()
			texto_lore.visible_ratio = 1.0
			return
		# Avanca para o proximo quadro ou comeca o jogo
		if quadro_atual < quadros.size() - 1:
			_avancar_quadro()
		else:
			_iniciar_jogo()


func _mostrar_quadro(indice: int) -> void:
	texto_lore.text = TEXTOS[indice]
	texto_lore.visible_ratio = 0.0

	if indice == quadros.size() - 1:
		dica_pular.text = "Enter: Começar o jogo"
	else:
		dica_pular.text = "Enter: Próximo"

	# Efeito maquina de escrever no texto
	if tween_texto:
		tween_texto.kill()
	tween_texto = create_tween()
	tween_texto.tween_property(texto_lore, "visible_ratio", 1.0, 2.5)


func _avancar_quadro() -> void:
	transicionando = true
	var anterior = quadros[quadro_atual]
	quadro_atual += 1
	var proximo = quadros[quadro_atual]

	proximo.visible = true
	proximo.modulate.a = 0.0

	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(anterior, "modulate:a", 0.0, 0.45)
	tween.tween_property(proximo, "modulate:a", 1.0, 0.45)
	tween.chain().tween_callback(func():
		anterior.visible = false
		transicionando = false
	)

	_mostrar_quadro(quadro_atual)


func _iniciar_jogo() -> void:
	get_tree().change_scene_to_file(CENA_JOGO)
