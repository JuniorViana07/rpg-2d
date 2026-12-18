extends TextureProgressBar

# Chame iniciar() uma vez no _ready do inimigo e atualizar() sempre que a vida mudar.

func iniciar(vida_max):
	max_value = vida_max
	value = vida_max

func atualizar(vida_atual):
	# a barra desce suavemente em vez de pular de uma vez
	var tween = create_tween()
	tween.tween_property(self, "value", max(vida_atual, 0), 0.15)
