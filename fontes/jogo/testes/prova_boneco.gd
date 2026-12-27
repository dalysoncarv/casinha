extends SceneTree
## monta uma folha com moradores em várias poses para conferência visual (sem janela)
func _initialize() -> void:
	var saida := OS.get_cmdline_user_args()[0]
	var D = root.get_node("Dados")
	await process_frame
	var Arte = load("res://scripts/boneco_arte.gd")
	var fs := [
		{"cabelo": "cacheado", "cor_cabelo": "3a2622", "pele": "8f5636", "roupa": "listrada", "cor_roupa": "f6d25c", "baixo": "jeans", "sapato": "tenis", "oculos": "redondo"},
		{"cabelo": "liso", "cor_cabelo": "c0503a", "pele": "f6cfae", "roupa": "vestido", "cor_roupa": "5fa8a0", "sapato": "bota", "cor_sapato": "8a5a3a", "chapeu": "flor", "cor_chapeu": "f08fae", "rosto": "sardas", "olhos": "cilios", "corpo": 0},
		{"cabelo": "curto", "roupa": "gibao", "cor_roupa": "f3e0c0", "chapeu": "couro", "barba": "bigode", "baixo": "calca", "cor_baixo": "8a5a3a", "sapato": "sandalia", "cor_sapato": "5a3b34", "corpo": 2, "altura": 2, "pescoco": "lenco", "cor_acess": "d2504a"},
		{"cabelo": "black", "cor_cabelo": "241c28", "pele": "6e4029", "roupa": "moletom", "cor_roupa": "8a63bd", "baixo": "saia_pregas", "cor_baixo": "3d3850", "altura": 0, "costas": "mochila", "cor_costas": "ee8a45", "chapeu": "fones", "cor_chapeu": "f4efe8"},
	]
	var anims: Array = Arte.ANIMS.keys()
	var t0 := Time.get_ticks_usec()
	var img := Image.create_empty(64 * anims.size(), 64 * 8, false, Image.FORMAT_RGBA8)
	img.fill(Color("a8b8a8"))
	for i in 4:
		var a = Arte.new(fs[i])
		for k in anims.size():
			for v in 2:
				var r: Image = a.retrato(anims[k], int(Arte.ANIMS[anims[k]][0] * 0.3), v)
				img.blend_rect(r, Rect2i(0, 0, 64, 64), Vector2i(k * 64, (i * 2 + v) * 64))
	print("tempo ms ", (Time.get_ticks_usec() - t0) / 1000.0)
	t0 = Time.get_ticks_usec()
	var b = Arte.new(fs[0])
	b.folha("andar", 0)
	print("folha andar ms ", (Time.get_ticks_usec() - t0) / 1000.0)
	img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_NEAREST)
	img.get_region(Rect2i(0, 0, 11 * 128, 1024)).save_png(saida + "_a.png")
	img.get_region(Rect2i(11 * 128, 0, (anims.size() - 11) * 128, 1024)).save_png(saida + "_b.png")
	quit()
