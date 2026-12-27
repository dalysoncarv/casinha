extends Node
## Só para conferir o jogo por imagem (argumento --foto=pasta): passa pelas telas e tira uma foto de cada.

var pasta := ""
var jogo: Node


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(pasta)
	_roda.call_deferred()


func _espera(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [pasta, nome])


## grava quadros crus para arte/gif.py transformar em GIF. faz(k) roda antes de cada quadro
func _grava(nome: String, quadros: int, faz: Callable, ret := Rect2i(), pausa := 0.08) -> void:
	var f := FileAccess.open("%s/%s.rgb" % [pasta, nome], FileAccess.WRITE)
	var tam := Vector2i.ZERO
	for k in quadros:
		faz.call(k)
		await _espera(pausa)
		await RenderingServer.frame_post_draw
		var i := get_viewport().get_texture().get_image()
		if ret.size != Vector2i.ZERO:
			i = i.get_region(ret)
		i.convert(Image.FORMAT_RGB8)
		tam = i.get_size()
		f.store_buffer(i.get_data())
	f.close()
	print("gravou %s %d %d" % [nome, tam.x, tam.y])


func _gifs() -> void:
	var casa: Casa = jogo.casa
	var nada := func(_k: int) -> void: pass
	Carteira.saldo = 4320
	Carteira.mudou.emit()
	await _espera(17.0)                # as dicas do começo saem da frente
	await _grava("casinha", 60, nada, Rect2i(290, 60, 700, 560))
	await _grava("dia", 48, func(k: int) -> void: casa.muda_hora(fmod(6.0 + k * 0.5, 24.0)), Rect2i(290, 60, 700, 560))
	casa.muda_hora(17.0)
	jogo.abre_painel("decorar")
	await _espera(1.0)
	var livre := casa.planta.novo("poltrona")
	casa.planta.lugar_livre(livre, Vector2(12, 16))
	var fim := Dados.iso(livre.x + 2.0, livre.y + 2.0)
	await _grava("decorar", 60, func(k: int) -> void:
		if k == 6:
			casa.pega_novo("poltrona", "8a63bd")
		if k >= 6 and k < 26:
			casa.move_mao(Dados.iso(18, 4).lerp(fim, smoothstep(6, 24, k)))
		if k == 28:
			casa.larga(true)
		if k == 38:
			jogo.ver_item("parede:cobogo")
		if k == 48:
			jogo.ver_item("piso:mosaico"))
	jogo.fecha()
	await _espera(0.8)
	for j: String in ["caju", "pesca"]:
		jogo.jogar(j)
		await _espera(0.6)
		var t: TelaJogo = jogo.cortina
		t._joga(0)
		var r := Rect2i(t.cartao.get_global_rect())
		if j == "caju":
			await _espera(2.0)
			await _grava("caju", 60, func(_k: int) -> void:
				var alvo := Vector2(100, 0)
				for c: Array in t.jogo.caem:
					if c[0] != "espinho" and c[1].y > alvo.y and c[1].y < 74:
						alvo = c[1]
				t.jogo.rato.x = alvo.x, r)
		else:
			var g: JogoPesca = t.jogo
			await _grava("pescaria", 110, func(k: int) -> void:
				if k == 5:
					g._clique(true)
					g._clique(false)
				if g.estado == JogoPesca.ESPERA:
					g._tempo = minf(g._tempo, 1.2)
				if g.estado == JogoPesca.FISGA and g._tempo < 0.6:
					g._clique(true)
				if g.estado == JogoPesca.LUTA:
					g.segura = g.faixa + g._vel * 0.25 < g.alvo, r)
		t.jogo.encerra()
		t.fecha()
		await _espera(0.8)


func _roda() -> void:
	var quais := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--quais="):
			quais = a.trim_prefix("--quais=")
	var tem := func(q: String) -> bool: return quais == "" or q in quais.split(",")
	await _espera(2.6)
	if tem.call("inicio"):
		await _foto("inicio")
	var casa: Casa = jogo.casa
	if quais == "gifs":
		await _gifs()
	if tem.call("chegada"):
		# quem vem da primeira versão: use com --antiga=<pasta com uma cópia do salvamento antigo>
		await _foto("chegada_1")
		if jogo.cortina:
			jogo.cortina.fecha()
		await _espera(0.8)
		await _foto("chegada_2")
		print("chegada: %d peças na sala, %d na caixa, %s, saldo %d, som %.2f, piso %s, parede %s, veio de '%s'" % [casa.planta.itens.size(), casa.planta.guardados.size(), casa.fichas.map(func(f: Dictionary) -> String: return f.nome), Carteira.saldo, Som.volume, casa.planta.piso, casa.planta.parede, Cofre.veio_de])
	if tem.call("minimizada"):
		# minimizada, o tempo na casinha tem que continuar contando
		get_window().mode = Window.MODE_MINIMIZED
		await _espera(0.5)
		var antes := Presenca._seg
		var ini := Time.get_ticks_msec()
		await _espera(8.0)
		print("minimizada: %s, em %.1f s a casinha contou %.1f s" % [get_window().mode == Window.MODE_MINIMIZED, (Time.get_ticks_msec() - ini) / 1000.0, Presenca._seg - antes])
	if tem.call("playlists"):
		jogo.abre_painel("musica")
		await _espera(0.8)
		await _foto("playlists_0")
		Spotify.app = "CasinhaNenhum"
		Spotify.fase = Spotify.ABRINDO
		Spotify._recebe({"t": "estado", "aberto": true, "nome": "Xote da Casinha", "artista": "Trio de Teste", "album": "Feira", "tocando": true, "dur": 200000, "prog": 60000, "volume": 50, "pode": {"proxima": true, "anterior": true, "posicao": true}})
		Spotify.guarda_playlist("Forró da casa", "https://open.spotify.com/playlist/37i9dQZF1DX0XUsuxWHRQd")
		jogo.paineis.musica._mostra_listas()
		await _espera(0.4)
		jogo.paineis.musica.rolo.scroll_vertical = 600
		await _espera(0.3)
		await _foto("playlists_1")
		jogo.paineis.musica._nova = true
		jogo.paineis.musica._mostra_listas()
		await _espera(0.3)
		jogo.paineis.musica.rolo.scroll_vertical = 900
		await _espera(0.3)
		await _foto("playlists_2")
		Spotify.desconecta()
		jogo.fecha()
	if tem.call("decorar"):
		jogo.abre_painel("decorar")
		await _espera(0.9)
		for i in casa.planta.itens:
			if i.t == "sofa":
				casa.seleciona(i.id)
		jogo.barrinha._abre_cores()
		await _espera(0.4)
		await _foto("decorar")
		casa.seleciona(-1)
		casa.pega_novo("fliperama", "8a63bd")
		casa.move_mao(Dados.iso(12.5, 16.5))
		await _espera(0.5)
		await _foto("decorar_mao")
		casa.larga(false)
		for k in [1, 2, 3]:
			jogo.paineis.decorar._abas[k].button_pressed = true
			jogo.paineis.decorar._vai(k)
			await _espera(0.5)
			await _foto("decorar_%d" % k)
	if tem.call("loja"):
		Carteira.saldo = 4320
		Carteira.mudou.emit()
		jogo.abre_painel("loja")
		await _espera(1.2)
		await _foto("loja_0")
		for k in [1, 2, 3, 4]:
			jogo.paineis.loja._abas[k].button_pressed = true
			jogo.paineis.loja._vai(k)
			await _espera(0.9)
			await _foto("loja_%d" % k)
		for x: Array in [["movel:fliperama", "item"], ["costas:asas", "visual"], ["parede:cobogo", "parede"], ["piso:mosaico", "piso"], ["movel:capivara", "premio"]]:
			jogo.ver_item(x[0])
			await _espera(0.8)
			await _foto("loja_" + x[1])
		jogo.fecha()
		await _espera(0.5)
	if tem.call("missoes"):
		Missoes.conta("postos", 2)
		Missoes.conta("chamou", 3)
		Missoes.pedidos.novo()
		Missoes.pedidos.novo()
		Missoes.conta("caju", 130)
		Carteira.recebe(700, "jogo")
		await _espera(0.6)
		await _foto("nivel")
		jogo.abre_painel("missoes")
		await _espera(4.0)
		for k in 4:
			jogo.paineis.missoes._abas[k].button_pressed = true
			jogo.paineis.missoes._abas[k].pressed.emit()
			await _espera(0.6)
			await _foto("missoes_%d" % k)
	if tem.call("jogos"):
		Carteira.saldo = 900
		for p: String in ["piaba", "tilapia", "dourado", "pirarucu", "siri"]:
			if Jogos.PEIXES.has(p):
				Jogos.pescou(p)
		Horta.planta(0, "coentro")
		Horta.planta(1, "alface")
		Horta.canteiros[1].ate = Relogio.vivido - 1
		Horta.rega(0)
		jogo.abre_painel("jogos")
		await _espera(0.8)
		for k in 3:
			jogo.paineis.jogos._abas[k].button_pressed = true
			jogo.paineis.jogos._abas[k].pressed.emit()
			await _espera(0.6)
			await _foto("atividades_%d" % k)
		for j: String in ["memoria", "caju", "mudanca", "pesca"]:
			jogo.jogar(j)
			await _espera(0.6)
			await _foto("jogo_%s_0" % j)
			var t: TelaJogo = jogo.cortina
			t._joga(1 if j == "memoria" else 0)
			match j:
				"memoria":
					for k in 4:
						t.jogo._escolhe(t.jogo.cartas[k * 3])
					for c in t.jogo.cartas:
						if c.qual == t.jogo.cartas[0].qual and not c.aberta:
							t.jogo._escolhe(c)
					await _espera(0.5)
				"caju":
					for k in 40:
						t.jogo.rato.x = t.jogo.caem[0][1].x if not t.jogo.caem.is_empty() else 100.0
						await _espera(0.1)
				"mudanca":
					for k in 9:
						for p in 3:
							var foi := false
							for q in 64:
								if not foi and not t.jogo.pecas[p].is_empty() and t.jogo.cabe(t.jogo.pecas[p][0], Vector2i(q % 8, q / 8)):
									foi = t.jogo.poe(p, Vector2i(q % 8, q / 8))
									break
							if t.jogo.linhas > 0:
								break
						if t.jogo.linhas > 0:
							break
					t.jogo.mao = 0 if not t.jogo.pecas[0].is_empty() else (1 if not t.jogo.pecas[1].is_empty() else 2)
					t.jogo.rato = Vector2(90, 100)
					await _espera(0.12)
				"pesca":
					await _foto("jogo_pesca_parado")
					t.jogo._clique(true)
					await _espera(1.2)
					await _foto("jogo_pesca_linha")
					t.jogo.peixe = "tilapia" if Jogos.PEIXES.has("tilapia") else "piaba"
					t.jogo.estado = JogoPesca.LUTA
					await _espera(0.4)
			await _foto("jogo_%s_1" % j)
			if j == "pesca":
				t.jogo._pegou()
				await _espera(0.3)
				await _foto("jogo_pesca_peixe")
			if j == "memoria":
				t._acabou(20, 80, "Muito bem! Você achou tudo em 12 jogadas.")
			else:
				t.jogo.encerra()
			await _espera(0.4)
			await _foto("jogo_%s_2" % j)
			t.fecha()
			await _espera(0.5)
	if tem.call("volta"):
		jogo.fecha()
		Relogio.desvio += 8.4 * 3600
		Relogio.confere(false)
		await _espera(1.6)
		await _foto("volta")
		jogo.cortina.fecha()
		await _espera(0.6)
		jogo._conta_novidades()
		await _espera(0.6)
		await _foto("novidades")
		jogo.cortina.fecha()
		Acervo.compra("comodo:1")
		Carteira.saldo = 9000
		Acervo.compra("comodo:1")
		casa.acerta()
		await _espera(0.6)
		casa.vai_ao_comodo(1)
		await _espera(0.8)
		await _foto("comodo_novo")
		casa.vai_ao_comodo(0)
		jogo.abre_painel("decorar")
		jogo.paineis.decorar._abas[3].button_pressed = true
		jogo.paineis.decorar._vai(3)
		await _espera(0.8)
		await _foto("comodo_lista")
		jogo.abre_painel("moradores")
		await _espera(0.6)
		jogo.paineis.moradores._experimenta("chapeu:coroa")
		await _espera(0.6)
		await _foto("provar")
		jogo.abre_painel("ajustes")
		Cofre.mudou(true)
		await _espera(0.6)
		(jogo.paineis.ajustes.find_child("VerCopias", true, false) as Button).button_pressed = true
		await _espera(0.6)
		jogo.paineis.ajustes.rolo.scroll_vertical = 500
		await _espera(0.3)
		await _foto("copias")
		jogo.fecha()
	if tem.call("moradores"):
		jogo.abre_painel("moradores")
		for k in 5:
			jogo.paineis.moradores.fixo.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == PainelMoradores.ABAS[k])[0].button_pressed = true
			jogo.paineis.moradores.fixo.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == PainelMoradores.ABAS[k])[0].pressed.emit()
			await _espera(0.9)
			await _foto("moradores_%d" % k)
	if tem.call("luz"):
		jogo.abre_painel("luz")
		await _espera(0.8)
		await _foto("luz")
	if tem.call("ajustes"):
		jogo.abre_painel("ajustes")
		await _espera(0.8)
		await _foto("ajustes")
	if tem.call("spotify"):
		# com o tocador de mentira aberto (testes/CasinhaFalso.exe)
		jogo.abre_painel("musica")
		await _espera(0.7)
		await _foto("spotify_1_conectar")
		Spotify.app = "CasinhaNenhum"
		Spotify.conecta()
		await _espera(0.5)
		await _foto("spotify_2_abrindo")
		Spotify.desconecta()
		Spotify.app = "CasinhaFalso"
		Spotify.conecta()
		await _espera(3.0)
		await _foto("spotify_3_tocando")
		print("spotify: fase=%d musica=%s capa=%s" % [Spotify.fase, Spotify.toca.get("nome", "nada"), Spotify.capa(Spotify.toca.get("capa", "")) != null])
		Spotify._recebe({"t": "estado", "aberto": true, "nome": "Advertisement", "artista": "", "tocando": true, "dur": 30000, "prog": 4000, "volume": 70, "pode": {"proxima": false, "anterior": false, "posicao": false}})
		await _espera(0.1)
		await _foto("spotify_4_anuncio")
		Spotify._recebe({"t": "estado", "aberto": false})
		await _espera(0.1)
		await _foto("spotify_5_fechado")
		Spotify.proxima()
		Spotify._manda("proxima")
		jogo.fecha()
		await _espera(3.0)
		await _foto("spotify_6_casa")
		jogo.entra_na_mesa()
		await _espera(1.2)
		await _foto("spotify_7_mesa")
		jogo.sai_da_mesa()
		await _espera(0.6)
	if tem.call("musica"):
		jogo.abre_painel("musica")
		await _espera(1.6)
		await _foto("musica")
	if tem.call("horas"):
		for x: Array in [["aconchego", 22.5], ["aconchego", 6.4], ["aconchego", 12.0], ["aconchego", 17.9], ["neon", 23.0], ["jardim", 19.4], ["sertao", 9.0]]:
			casa.troca_modelo(Modelos.acha(x[0]))
			casa.muda_hora(x[1])
			await _espera(0.9)
			await _foto("hora_%s_%s" % [x[0], x[1]])
	if tem.call("salas"):
		jogo.fecha()
		for m: Dictionary in Modelos.LISTA:
			casa.troca_modelo(m)
			casa.muda_hora(m.hora)
			await _espera(1.6)
			await _foto("sala_" + m.id)
			# e o recorte que vira a miniatura
			jogo.raiz.visible = false
			await _espera(0.1)
			await RenderingServer.frame_post_draw
			var z: float = casa.global_scale.x
			var alto: float = casa.altura_sala() * z * 1.12
			var largo := alto * 302.0 / 224.0
			var meio := casa.global_position + Vector2(0, (casa.altura_sala() / 2.0 - casa._topo()) * z)
			var de_tela := get_viewport().get_screen_transform()
			var ret := de_tela * Rect2(meio - Vector2(largo, alto) / 2.0, Vector2(largo, alto))
			var corte := get_viewport().get_texture().get_image().get_region(Rect2i(ret))
			corte.save_png("%s/modelo_%s.png" % [pasta, m.id])
			jogo.raiz.visible = true
	if tem.call("peso"):
		# quanto o jogo pesa: quadros por segundo e tempo de cada quadro
		for limite: int in [0, 60]:
			Engine.max_fps = limite
			var pior := 0.0
			var q := 0
			var ini := Time.get_ticks_usec()
			var antes := ini
			await _espera(0.5)
			ini = Time.get_ticks_usec()
			antes = ini
			while Time.get_ticks_usec() - ini < 6000000:
				await get_tree().process_frame
				var t := Time.get_ticks_usec()
				pior = maxf(pior, (t - antes) / 1000.0)
				antes = t
				q += 1
			print("peso: limite %d -> %.0f quadros por segundo, pior quadro %.1f ms, desenhos %d, memória %.0f MB, vídeo %.0f MB" % [limite, q / 6.0, pior, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
		Engine.max_fps = 0
	if tem.call("perfil"):
		# de onde vem o peso: desliga uma parte por vez
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		var partes := {
			"tudo": [], "sem luz": [casa._luzes, casa._halo], "sem céu": [jogo._fundo, jogo._frente],
			"sem telas": [jogo.raiz], "sem moradores": casa.bonecos, "sem sala": [casa],
		}
		for nome: String in partes:
			for n: Node in partes[nome]:
				n.visible = false
				n.set_process(false)
			if nome == "sem luz":
				casa._vp_luz.render_target_update_mode = SubViewport.UPDATE_DISABLED
			await _espera(0.3)
			var ini := Time.get_ticks_usec()
			var antes := ini
			var q := 0
			var pior := 0.0
			var cpu := 0.0
			while Time.get_ticks_usec() - ini < 2000000:
				await get_tree().process_frame
				var t := Time.get_ticks_usec()
				pior = maxf(pior, (t - antes) / 1000.0)
				antes = t
				cpu += Performance.get_monitor(Performance.TIME_PROCESS)
				q += 1
			print("perfil %-14s quadro %.2f ms (script %.2f ms), pior %.1f ms, desenhos %d" % [nome, 2000.0 / q, cpu / q * 1000.0, pior, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
			for n: Node in partes[nome]:
				n.visible = true
				n.set_process(true)
			casa._vp_luz.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		var b: Boneco = casa.bonecos[0]
		var a := BonecoArte.new(b.arte.ficha)
		for nome: String in BonecoArte.ANIMS:
			var t0 := Time.get_ticks_usec()
			a.folha(nome, 0)
			print("folha %-14s %.1f ms" % [nome, (Time.get_ticks_usec() - t0) / 1000.0])
	if tem.call("mesa"):
		jogo.entra_na_mesa()
		await _espera(1.4)
		await _foto("mesa")
		var w := get_window()
		var img := get_viewport().get_texture().get_image()
		print("mesa: sem borda=%s por cima=%s transparente=%s tamanho=%s canto=%s" % [w.borderless, w.always_on_top, w.transparent, w.size, img.get_pixel(2, 2)])
		jogo.sai_da_mesa()
		await _espera(1.0)
		print("volta: sem borda=%s por cima=%s transparente=%s tamanho=%s" % [get_window().borderless, get_window().always_on_top, get_window().transparent, get_window().size])
		await _foto("volta_da_mesa")
	get_tree().quit()
