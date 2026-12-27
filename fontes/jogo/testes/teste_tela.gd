extends TelaBase
## O jogo inteiro, com mouse e teclado de mentira, sem abrir janela.


func roda() -> void:
	jogo = load("res://principal.tscn").instantiate()
	add_child(jogo)
	casa = jogo.casa
	Carteira.saldo = 200000            # estas são as telas de sempre; comprar e vender está em teste_loja
	# estas mexidas não podem depender de onde os moradores estão andando
	await _assenta()
	igual(casa.fichas.size(), 2, "primeira vez: começa com dois moradores")
	ok(casa.planta.itens.size() > 20, "primeira vez: a casinha já vem montada")
	await _decorar()
	await _catalogo()
	await _casca()
	await _moradores()
	await _luz()
	await _brincar()
	await _musica()
	await _mesa()
	await _salvo()


func _decorar() -> void:
	await _clica_em(_acha("decorar", jogo.doca), "botão Decorar")
	igual(jogo.aberto, "decorar", "abre o painel de decorar")
	ok(casa.decorando, "entra no modo decorar")
	await _assenta()
	var s := _do_tipo("sofa")
	await _clica(_ponto(s.id))
	igual(casa.selecionado, s.id, "clicar no sofá escolhe o sofá")
	ok(jogo.barrinha.visible, "a barrinha aparece")
	ok(jogo.raiz.get_global_rect().encloses(jogo.barrinha.get_global_rect()), "a barrinha cabe na tela")
	var t := _do_tipo("tapete_redondo")
	await _clica(_ponto(t.id))
	igual(casa.selecionado, t.id, "clicar no tapete escolhe o tapete")
	var pufe := _do_tipo("pufe")
	await _clica(_ponto(pufe.id))
	await _clica_em(_acha("cor", jogo.barrinha), "cor")
	await get_tree().process_frame
	var bola: Control = jogo.barrinha._paleta.get_child(12)
	await _clica(bola.get_global_rect().get_center())
	igual(casa.planta.pega(pufe.id).c, Dados.PALETA[12], "a bolinha troca a cor do pufe")
	await _clica_em(_acha("guardar", jogo.barrinha), "guardar")
	ok(casa.planta.pega(pufe.id).is_empty() and casa.planta.guardados.size() == 1, "o botão guardar põe o pufe na caixa")
	await _tecla(KEY_Z, true)
	ok(not casa.planta.pega(pufe.id).is_empty() and casa.planta.guardados.is_empty(), "Ctrl+Z devolve o pufe")
	# arrastar com o mouse
	var gato := _do_tipo("gato")
	var de := Vector2(gato.x, gato.y)
	var pg := _ponto(gato.id)
	await _arrasta(pg, pg + (Dados.iso(3, 2) - Dados.iso(0, 0)) * casa.scale.x)
	var g := casa.planta.pega(gato.id)
	igual(Vector2(g.x, g.y) - de, Vector2(3, 2), "arrastar leva o gatinho três passos para um lado e dois para o outro")
	ok(casa.mao.is_empty(), "ao soltar, a mão fica vazia")
	# soltar onde não cabe devolve
	var antes := Vector2(g.x, g.y)
	await _arrasta(_ponto(gato.id), _ponto(_do_tipo("cama_casal").id))
	g = casa.planta.pega(gato.id)
	igual(Vector2(g.x, g.y), antes, "soltar em cima da cama devolve o gatinho")
	casa.seleciona(gato.id)
	var r0 := int(casa.planta.pega(pufe.id).r)
	casa.seleciona(_do_tipo("poltrona").get("id", pufe.id))
	await _tecla(KEY_R)
	igual(int(casa.planta.pega(pufe.id).r), (r0 + 1) % 4, "R gira o que está escolhido")
	await _tecla(KEY_ESCAPE)
	igual(casa.selecionado, -1, "Esc desmarca")


func _catalogo() -> void:
	var n := casa.planta.itens.size()
	var carta := _acha("peca_poltrona")
	await _arrasta(carta.get_global_rect().get_center(), _tela_de(17, 17.5))
	igual(casa.planta.itens.size(), n + 1, "arrastar do catálogo coloca uma poltrona")
	ok(casa.mao.is_empty(), "e a mão fica vazia")
	await _clica_em(_acha("peca_pufe"), "pufe do catálogo")
	ok(not casa.mao.is_empty(), "clicar no catálogo deixa a peça na mão")
	var livre := casa.planta.novo("pufe")
	ok(casa.planta.lugar_livre(livre, Vector2(10, 16)), "tem lugar livre para o pufe")
	var pp := _tela_de(livre.x + 1.0, livre.y + 1.0)
	_mexe(pp)
	await get_tree().process_frame
	_botao(pp, true, MOUSE_BUTTON_RIGHT)
	_botao(pp, false, MOUSE_BUTTON_RIGHT)
	igual(int(casa.mao.item.r), 1, "botão direito gira a peça na mão")
	await _clica(pp)
	igual(casa.planta.itens.size(), n + 2, "um clique na sala coloca o pufe")
	await _clica_em(_acha("peca_tv"), "tv do catálogo")
	await _tecla(KEY_ESCAPE)
	ok(casa.mao.is_empty() and casa.planta.itens.size() == n + 2, "Esc desiste da peça")
	# parede
	for b in jogo.paineis.decorar._chips.get_children():
		if b.text == "Parede":
			await _clica_em(b, "categoria parede")
	await _arrasta(_acha("peca_relogio").get_global_rect().get_center(), casa.position + (Dados.iso(4, 0) - Vector2(0, 45)) * casa.scale.x)
	ok(not _do_tipo("relogio").is_empty(), "arrastar um relógio para a parede")
	# caixa
	casa.guarda(_do_tipo("relogio").id)
	await _clica_em(jogo.paineis.decorar._abas[4], "aba Caixa")
	igual(casa.planta.guardados.size(), 1, "o relógio está na caixa")
	await _arrasta(_acha("peca_relogio").get_global_rect().get_center(), casa.position + (Dados.iso(4, 0) - Vector2(0, 45)) * casa.scale.x)
	ok(casa.planta.guardados.is_empty() and not _do_tipo("relogio").is_empty(), "tirar da caixa não deixa cópia nela")


func _casca() -> void:
	await _clica_em(jogo.paineis.decorar._abas[1], "aba Piso")
	await _clica_em(_acha("piso_xadrez"), "piso xadrez")
	igual([jogo.aberto, casa.planta.piso], ["loja", "tabuas"], "piso que ainda não é seu abre a loja nele")
	await _assenta()
	await _clica_em(_acha("Comprar", jogo.paineis.loja), "Comprar o piso")
	ok(Acervo.tem("piso:xadrez"), "compra o piso")
	await _clica_em(_acha("Usar", jogo.paineis.loja), "Usar o piso")
	igual(casa.planta.piso, "xadrez", "troca o piso")
	Acervo.compra("parede:tijolo")
	await _tecla(KEY_D)
	igual(jogo.aberto, "decorar", "D volta para Decorar")
	await _assenta()
	await _clica_em(jogo.paineis.decorar._abas[2], "aba Parede")
	await _clica_em(_acha("parede_tijolo"), "parede de tijolo")
	igual(casa.planta.parede, "tijolo", "troca a parede")
	await _clica_em(_acha("parede_nenhuma"), "sem parede")
	igual(casa.planta.parede, "nenhuma", "tira a parede")
	await _tecla(KEY_Z, true)
	igual(casa.planta.parede, "tijolo", "desfazer traz a parede de volta")
	await _clica_em(jogo.paineis.decorar._abas[3], "aba Sala")
	var antes := JSON.stringify(casa.planta.para_dic().itens)
	await _clica_em(_acha("tam_grande"), "sala grande")
	igual(casa.planta.n, 24, "aumenta a sala")
	await _clica_em(_acha("modelo_jardim"), "jardim pronto")
	ok(casa.planta.piso != "grama" and _acha("MontarModelo") != null, "diz o que falta antes de montar")
	await _clica_em(_acha("ComprarModelo"), "comprar o que falta")
	igual(casa.planta.piso, "grama", "monta o jardim")
	await _assenta()
	for b in casa.bonecos:
		ok(b.pos.x >= 0 and b.pos.y >= 0 and b.pos.x <= casa.planta.n and b.pos.y <= casa.planta.n, "morador continua dentro da sala")
	await _tecla(KEY_Z, true)
	await _tecla(KEY_Z, true)
	igual(JSON.stringify(casa.planta.para_dic().itens), antes, "dois desfazer devolvem a casinha exatamente como era")
	await _tecla(KEY_ESCAPE)
	await _tecla(KEY_ESCAPE)
	igual(jogo.aberto, "", "Esc fecha o painel")


func _moradores() -> void:
	await _clica_em(_acha("moradores", jogo.doca), "botão Moradores")
	await _assenta()
	var p: PainelMoradores = jogo.paineis.moradores
	await _clica_em(_acha("Novo", p), "novo morador")
	igual(casa.fichas.size(), 3, "cria um morador")
	igual(casa.bonecos.size(), 3, "ele aparece na sala")
	await _clica_em(p._nome, "campo do nome")
	p._nome.select_all()
	await _escreve("Zé")
	igual(casa.fichas[2].nome, "Zé", "muda o nome, com acento")
	await _tecla(KEY_ENTER)
	for b in p.fixo.find_children("*", "Button", true, false):
		if b.text == "Cabelo":
			await _clica_em(b, "aba Cabelo")
	await _assenta()
	var era: String = casa.fichas[2].cabelo
	await _clica_em(_acha("cabelo_dreads", p), "dreads")
	igual([casa.fichas[2].cabelo, p._prova.get("cabelo")], [era, "dreads"], "provar não muda o morador")
	await _clica_em(_acha("ComprarProva", p), "Comprar o penteado")
	igual(casa.fichas[2].cabelo, "dreads", "troca o cabelo")
	var pal := _acha("cor_cabelo", p)
	await _clica_em(pal.get_child(11), "cabelo rosa")
	igual(casa.fichas[2].cor_cabelo, Dados.CABELOS[11], "troca a cor do cabelo")
	igual(casa.fichas[2].nome, "Zé", "o nome não se perde")
	await _clica_em(_acha("Surpresa", p), "Surpresa")
	igual(casa.fichas[2].nome, "Zé", "Surpresa mantém o nome")
	await _clica_em(p._tirar, "tirar")
	igual(casa.fichas.size(), 3, "tirar pede confirmação")
	await _clica_em(p._tirar, "tirar de novo")
	igual(casa.fichas.size(), 2, "o segundo clique tira")
	# volta com ele para testar o salvamento
	await _clica_em(_acha("Novo", p), "novo morador")
	await _tecla(KEY_ESCAPE)


func _luz() -> void:
	await _clica_em(_acha("luz", jogo.doca), "botão Luz")
	await _assenta()
	for b in jogo.paineis.luz.find_children("*", "Button", true, false):
		if b.text == "Noite":
			await _clica_em(b, "Noite")
	igual(casa.hora, 22.0, "muda para noite")
	await _clica_em(_acha("clima_chuva"), "Chuva")
	igual(casa.clima, "chuva", "muda o clima")
	await _tecla(KEY_ESCAPE)
	await _assenta()


func _brincar() -> void:
	var a := _do_tipo("abajur_pe")
	var antes: bool = a.on
	await _clica(_ponto(a.id))
	igual(casa.planta.pega(a.id).on, not antes, "fora do modo decorar, um clique apaga o abajur")
	var b: Boneco = casa.bonecos[0]
	b.uso = {}
	b.pos = casa.casa_perto(Vector2(12, 17))
	b.estado = Boneco.LIVRE
	b.faz("parado")
	b._falta = 30
	await get_tree().process_frame
	await get_tree().process_frame
	var p := casa.position + (b.position - Vector2(0, 14)) * casa.scale.x
	igual(casa.boneco_em(casa.arte(p)), b, "o mouse acha o morador")
	_mexe(p)
	_botao(p, true)
	for k in 10:
		_mexe(p + Vector2(-k * 9, -k * 5), MOUSE_BUTTON_MASK_LEFT)
		await get_tree().process_frame
	igual(b.estado, Boneco.MAO, "arrastar pega o morador no colo")
	_botao(onde, false)
	await get_tree().process_frame
	ok(b.estado != Boneco.MAO, "soltar larga o morador")
	ok(await ate(func() -> bool: return b.estado in [Boneco.LIVRE, Boneco.ANDANDO, Boneco.USANDO], 6.0), "ele cai e volta à vida normal")
	ok(casa.livre(Vector2i(b.pos.floor())) or b.estado == Boneco.USANDO, "num lugar livre do chão")
	# vida acelerada: ninguém trava nem sai da sala
	Engine.time_scale = 8.0
	var fez := {}
	for _k in 60:
		await espera(0.8)
		for x in casa.bonecos:
			fez[x.anim] = true
			if x.pos.x < 0 or x.pos.y < 0 or x.pos.x > casa.planta.n or x.pos.y > casa.planta.n:
				ok(false, "morador saiu da sala")
	Engine.time_scale = 1.0
	ok(fez.size() >= 4, "os moradores fazem coisas variadas: " + ", ".join(fez.keys()))


func _musica() -> void:
	await _tecla(KEY_SPACE)
	igual(jogo.aberto, "musica", "sem Spotify, Espaço mostra como conectar")
	await _assenta()
	Spotify.app = "CasinhaNenhum"
	Spotify.abre_programa = false
	await _clica_em(_acha("Conectar"), "Conectar o Spotify")
	igual([Spotify.fase, Spotify.pediu_abrir], [Spotify.ABRINDO, 1], "um clique já vai para o aplicativo")
	ok(_acha("Conectar") == null, "a tela mostra que está abrindo")
	Spotify._recebe({"t": "estado", "aberto": true, "nome": "Xote", "artista": "Trio", "album": "Feira", "tocando": true, "dur": 1000, "prog": 0, "volume": 50, "pode": {"proxima": false}})
	await get_tree().process_frame
	ok(casa.musica and _acha("Proxima").disabled and _acha("Escolher") != null, "conectou: moradores ouvem a música e o botão proibido fica apagado")
	await _tecla(KEY_SPACE)
	ok(not Spotify.tocando() and not casa.musica, "Espaço pausa")
	await _clica_em(_acha("Desconectar"), "Desconectar")
	igual(Spotify.fase, Spotify.DESCONECTADO, "desconecta")
	ok(_acha("Conectar") != null, "e volta o botão de conectar")
	await _tecla(KEY_ESCAPE)


func _mesa() -> void:
	await _tecla(KEY_F10)
	ok(jogo.mesa, "F10 deixa a casinha flutuando")
	await _assenta()
	var w := get_window()
	ok(w.transparent_bg, "fundo transparente")      # borda e "sempre por cima" só existem com janela: ver conferencia.gd
	var pol: PackedVector2Array = w.mouse_passthrough_polygon
	ok(pol.size() >= 8 and not Geometry2D.triangulate_polygon(pol).is_empty(), "o contorno do clique é válido")
	ok(Geometry2D.is_point_in_polygon(casa.position + Dados.iso(10, 10) * casa.scale.x, pol), "a sala recebe cliques")
	ok(Geometry2D.is_point_in_polygon(jogo.capsula.get_global_rect().get_center(), pol), "a pílula da música recebe cliques")
	for c: Vector2 in [Vector2(3, 3), Vector2(w.size.x - 3, 3), Vector2(3, w.size.y - 3), Vector2(w.size.x - 3, w.size.y - 3)]:
		ok(not Geometry2D.is_point_in_polygon(c, pol), "nos cantos o clique passa para trás")
	var t := w.size
	await _clica_em(_acha("mesa_mais"), "aumentar")
	ok(w.size.x > t.x, "o botão + aumenta")
	await _clica_em(_acha("mesa_casa"), "voltar")
	ok(not jogo.mesa and not w.transparent_bg and jogo.doca.visible, "volta para a janela normal")
	await _assenta()


func _salvo() -> void:
	await espera(1.0)
	var d := Cofre.abre()
	igual(JSON.stringify(d.sala), JSON.stringify(JSON.parse_string(JSON.stringify(casa.planta.para_dic()))), "o que está no disco é o que está na tela")
	igual(d.moradores.size(), 3, "os três moradores foram salvos")
	igual([d.hora, d.clima], [22.0, "chuva"], "luz e clima foram salvos")
	# abre o jogo de novo
	jogo.queue_free()
	await get_tree().process_frame
	jogo = load("res://principal.tscn").instantiate()
	add_child(jogo)
	await get_tree().process_frame
	igual(JSON.stringify(jogo.casa.planta.para_dic()), JSON.stringify(casa_dic(d)), "ao abrir de novo, está tudo no lugar")


func casa_dic(d: Dictionary) -> Dictionary:
	var p := Planta.new()
	p.de_dic(d.sala)
	return p.para_dic()
