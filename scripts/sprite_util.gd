class_name SpriteUtil

# Monta um SpriteFrames a partir de uma sprite sheet em grade.
# animacoes = { "nome": [linha, qtd_quadros, fps, loop] }
static func criar_frames(textura: Texture2D, tam: Vector2i, animacoes: Dictionary) -> SpriteFrames:
	var frames = SpriteFrames.new()
	frames.remove_animation("default")
	for nome in animacoes:
		var linha: int = animacoes[nome][0]
		var qtd: int = animacoes[nome][1]
		frames.add_animation(nome)
		frames.set_animation_speed(nome, animacoes[nome][2])
		frames.set_animation_loop(nome, animacoes[nome][3])
		for i in range(qtd):
			# recorta o quadro i da linha pedida
			var atlas = AtlasTexture.new()
			atlas.atlas = textura
			atlas.region = Rect2(i * tam.x, linha * tam.y, tam.x, tam.y)
			frames.add_frame(nome, atlas)
	return frames
