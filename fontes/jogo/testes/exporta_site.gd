extends Node
## Folhas dos moradores para o site: cada linha de 8 quadros de 64x64. Uso: --saida=<pasta>

const FOLHAS := [["parado", 0], ["andar", 0], ["andar", 1], ["dancar", 0], ["acenar", 0], ["feliz", 0], ["arrastado", 0]]


func _ready() -> void:
	var saida := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--saida="):
			saida = a.trim_prefix("--saida=")
	var gente: Array = Modelos.MORADORES.duplicate(true)
	var nomes := ["Bia", "Zeca", "Nina", "Caju", "Flor", "Dito", "Mel", "Rosa"]
	seed(11)
	for k in nomes.size():
		var f := BonecoArte.sorteia()
		f.nome = nomes[k]
		f.barba = "nenhum"
		gente.append(f)
	for k in gente.size():
		var b := BonecoArte.new(gente[k])
		var partes: Array[Image] = []
		var alt := 0
		for x: Array in FOLHAS:
			partes.append(b.folha(x[0], x[1]))
			alt += partes[-1].get_height()
		var tudo := Image.create_empty(512, alt, false, Image.FORMAT_RGBA8)
		alt = 0
		for p in partes:
			tudo.blit_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(0, alt))
			alt += p.get_height()
		tudo.save_png("%s/gente%d.png" % [saida, k])
	print("moradores: %d, altura %d" % [gente.size(), partes_altura()])
	get_tree().quit()


func partes_altura() -> int:
	var n := 0
	for x: Array in FOLHAS:
		n += ceili(BonecoArte.ANIMS[x[0]][0] / 8.0) * 64
	return n
