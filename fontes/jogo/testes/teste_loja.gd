extends TelaBase
## As telas novas com mouse e teclado de mentira: loja, missões, atividades, minijogos, volta e cópias.


func roda() -> void:
	await abre_jogo()
	Spotify.abre_programa = false
	await _comeco()
	await _compra()
	await _veste()
	await _vende()
	await _comodos()
	await _missoes()
	await _horta()
	await _jogos()
	await _playlist()
	await _volta()
	await _apertada()
	await _copias()


func _saldo_na_tela() -> String:
	return (_acha("Saldo", jogo.bolsa) as Label).text


func _aba(p: Painel, k: int) -> void:
	await _clica_em(p._abas[k], "aba %d" % k)
	await _quadros(3)


func _abre(tecla: Key, qual: String) -> void:
	if jogo.aberto != qual:
		await _tecla(tecla)
	igual(jogo.aberto, qual, "a tecla abre " + qual)
	await _assenta()


## o tempo passa com o jogo aberto e o que isso rendeu já entra
func _passa(seg: float) -> void:
	Relogio.desvio += seg
	Relogio.ligado = false
	Relogio.confere(false)
	Relogio.recebe()
	Relogio.ligado = true
	jogo._fila.clear()
	if jogo.cortina:
		jogo.cortina.fecha()


func _comeco() -> void:
	igual([_saldo_na_tela(), Carteira.saldo], ["150", 150], "a bolsa mostra os 150 fuxicos do começo")
	ok(jogo.cortina == null, "sem janelinha na primeira vez")
	for k: String in ["decorar", "loja", "moradores", "missoes", "jogos", "musica", "luz", "mesa", "ajustes"]:
		ok(jogo._botoes.has(k), "botão na doca: " + k)


func _compra() -> void:
	await _abre(KEY_L, "loja")
	var p: PainelLoja = jogo.paineis.loja
	igual(p._cartas().size() >= 4, true, "a vitrine tem os achados do dia")
	await _aba(p, 1)
	var antes := casa.planta.itens.size()
	await _clica_em(_acha("item_movel_piano", p) if _acha("item_movel_piano", p) else p._cartas()[-1], "móvel caro")
	ok(_acha("Comprar", p) != null and _acha("Comprar", p).disabled, "sem dinheiro o botão fica apagado")
	await _clica_em(_acha("item_movel_pufe", p), "pufe")
	await _clica_em(_acha("Comprar", p), "Comprar")
	igual([Carteira.saldo, casa.planta.guardados.size()], [100, 1], "comprou o pufe: pagou 50 e ele está na caixa")
	ok(await ate(func() -> bool: return _saldo_na_tela() == "100"), "a bolsa acompanha")
	await _clica_em(_acha("Usar", p), "Colocar na sala")
	igual(jogo.aberto, "decorar", "vai para Decorar")
	ok(not casa.mao.is_empty(), "com a peça na mão")
	var livre := casa.planta.novo("pufe")
	ok(casa.planta.lugar_livre(livre, Vector2(10, 16)), "tem lugar livre para o pufe")
	await _assenta()
	await _clica(_tela_de(livre.x + 1.0, livre.y + 1.0))
	igual([casa.planta.itens.size(), casa.planta.guardados.size(), Carteira.saldo], [antes + 1, 0, 100], "um clique coloca, e não paga de novo")
	# comprar direto do catálogo de Decorar, colocando
	await _clica_em(_acha("peca_cacto") if _acha("peca_cacto") else _acha("peca_pufe"), "peça do catálogo")
	var t: String = casa.mao.item.t if not casa.mao.is_empty() else ""
	ok(t != "", "catálogo põe na mão")
	livre = casa.planta.novo("pufe")
	casa.planta.lugar_livre(livre, Vector2(12, 15))
	await _clica(_tela_de(livre.x + 1.0, livre.y + 1.0))
	igual(Carteira.saldo, 100 - Precos.de("movel:" + t), "colocar uma peça nova paga na hora")
	await _tecla(KEY_ESCAPE)


func _veste() -> void:
	Carteira.recebe(3000, "presente")
	await _abre(KEY_L, "loja")
	var p: PainelLoja = jogo.paineis.loja
	await _aba(p, 2)
	var era: String = casa.fichas[0].cabelo
	await _clica_em(_acha("item_cabelo_coque", p), "coque")
	igual(casa.fichas[0].cabelo, era, "ver o penteado não muda o morador")
	await _clica_em(_acha("Comprar", p), "Comprar o penteado")
	ok(Acervo.tem("cabelo:coque"), "comprou o penteado")
	await _clica_em(_acha("Usar", p), "Vestir")
	igual(casa.fichas[0].cabelo, "coque", "vestiu")
	# parede: experimenta na sala, e sair desfaz
	var par := casa.planta.parede
	jogo.ver_item("parede:cobogo")
	await _quadros(4)
	igual(casa.planta.parede, par, "experimentar uma parede não muda a sala de verdade")
	await _clica_em(_acha("Comprar", p), "Comprar a parede")
	await _clica_em(_acha("Usar", p), "Usar a parede")
	igual(casa.planta.parede, "cobogo", "a parede comprada fica")
	await _aba(p, 3)
	await _clica_em(_acha("melhoria_cofrinho", p), "Cofrinho")
	igual(Acervo.valor_melhoria("cofrinho"), 16, "melhora o cofrinho")
	# sonho
	jogo.ver_item("movel:roda_gigante")
	await _quadros(4)
	await _clica_em(_acha("Sonho", p), "Sonhar")
	igual(Acervo.sonho, "movel:roda_gigante", "guarda um sonho")


func _vende() -> void:
	var p: PainelLoja = jogo.paineis.loja
	Acervo.compra("movel:bau")
	await _quadros(2)
	_passa(1200)
	await _aba(p, 4)
	var s := Carteira.saldo
	await _clica_em(_acha("item_movel_bau", p), "baú na lista de venda")
	await _clica_em(_acha("Vender", p), "Vender")
	igual([Carteira.saldo, Acervo.quantos("bau"), casa.planta.guardados.any(func(g: Dictionary) -> bool: return g.t == "bau")], [s + 220, 0, false], "vendeu o baú pela metade e ele saiu da caixa")
	ok(_acha("item_movel_sofa", p) == null, "o que está na sala não aparece para vender")
	# vender tudo da caixa, com confirmação
	for t: String in ["pufe", "bau", "vela"]:
		Acervo.compra("movel:" + t)
	await _quadros(3)
	_passa(1200)
	Acervo.compra("movel:pufe")        # um recém-comprado (devolve tudo) e um antigo (metade)
	await _quadros(3)
	var na_caixa := casa.planta.guardados.size()
	ok(na_caixa >= 3, "três peças na caixa")
	await _abre(KEY_D, "decorar")
	await _aba(jogo.paineis.decorar, 4)
	s = Carteira.saldo
	await _clica_em(_acha("VenderCaixa"), "Vender tudo da caixa")
	igual([Carteira.saldo, casa.planta.guardados.size()], [s, na_caixa], "primeiro pergunta")
	var disse := int(_acha("VenderMesmo").get_meta("valor", 0)) if _acha("VenderMesmo") else 0
	await _clica_em(_acha("VenderMesmo"), "Confirmar a venda")
	igual(Carteira.saldo, s + disse, "depois vende, pelo valor que disse")
	ok(casa.planta.guardados.all(func(g: Dictionary) -> bool: return Precos.de("movel:" + g.t) < 0), "e na caixa só ficam os prêmios")
	await _tecla(KEY_ESCAPE)


func _comodos() -> void:
	Carteira.saldo = 4000
	Acervo.compra("comodo:1")
	await _quadros(3)
	igual(casa.comodos.size(), 2, "cômodo novo")
	await _clica_em(_acha("sala_1", jogo._salas), "botão do segundo cômodo")
	igual(casa.comodo, 1, "o botão de cima leva para o cômodo novo")
	await _abre(KEY_D, "decorar")
	await _aba(jogo.paineis.decorar, 3)
	var nome := _acha("NomeComodo") as LineEdit
	await _clica_em(nome, "nome do cômodo")
	nome.select_all()
	await _escreve("Estúdio")
	await _tecla(KEY_ENTER)
	igual(casa.comodos[1].nome, "Estúdio", "muda o nome do cômodo")
	await _clica_em(_acha("comodo_0"), "voltar para a sala")
	igual(casa.comodo, 0, "volta para a sala")
	await _tecla(KEY_ESCAPE)


func _missoes() -> void:
	Missoes.conta("postos", 1)
	await _abre(KEY_M, "missoes")
	var p: PainelMissoes = jogo.paineis.missoes
	await _aba(p, 0)
	var b := p.miolo.find_children("receber_*", "Button", true, false)
	ok(b.size() > 0, "tem o que receber")
	var s := Carteira.saldo
	if b.size() > 0:
		await _clica_em(b[0], "Receber")
	ok(Carteira.saldo > s, "receber paga")
	Missoes.pedidos.ativos = [{"quem": casa.fichas[0].id, "tipo": "conversa", "alvo": "", "feito": 0, "meta": 1}]
	Missoes.mudou.emit()
	await _aba(p, 1)
	ok(_acha("pedido_0", p) == null, "pedido por fazer não tem botão de receber")
	Missoes.conta("chamou", 1, casa.fichas[0].id)
	await _quadros(3)
	s = Carteira.saldo
	await _clica_em(_acha("pedido_0", p), "Receber o pedido")
	ok(Carteira.saldo > s and int(Missoes.pedidos.amizade[casa.fichas[0].id]) >= 1, "pedido paga e aumenta a amizade")
	await _aba(p, 2)
	igual(p.miolo.get_child_count() > 15, true, "lista de objetivos")
	ok(p.size.x <= 385, "os objetivos cabem no painel (%d)" % p.size.x)
	await _aba(p, 3)
	ok(p.miolo.get_child_count() >= 3, "extrato abre")
	await _tecla(KEY_ESCAPE)


func _horta() -> void:
	await _abre(KEY_J, "jogos")
	var p: PainelAtividades = jogo.paineis.jogos
	await _aba(p, 1)
	await _clica_em(_acha("semente_coentro", p), "semente")
	await _clica_em(_acha("canteiro_0", p), "plantar")
	igual(Horta.canteiros[0].get("p"), "coentro", "planta")
	await _clica_em(_acha("Regar_tudo", p), "regar")
	_passa(400)
	await espera(0.7)
	var s := Carteira.saldo
	await _clica_em(_acha("Colher_tudo", p), "colher")
	ok(Horta.canteiros[0].is_empty() and Carteira.saldo > s, "colhe e recebe")


func _jogos() -> void:
	var p: PainelAtividades = jogo.paineis.jogos
	for q: String in ["memoria", "caju", "mudanca", "pesca"]:
		await _aba(p, 0)
		await _clica_em(_acha("jogar_" + q, p), "jogar " + q)
		var t := jogo.cortina as TelaJogo
		ok(t != null and t.qual == q, "abre o jogo " + q)
		if t == null:
			continue
		ok(jogo.raiz.get_global_rect().encloses(t.cartao.get_global_rect()), "cabe na tela: " + q)
		await espera(0.35)
		await _tecla(KEY_L)
		igual(jogo.aberto, "jogos", "atalhos não abrem outra coisa durante o jogo")
		await _clica_em(_acha("nivel_0" if q == "memoria" else "Comecar", t), "começar " + q)
		ok(t.jogo.rodando, "começou: " + q)
		if q == "memoria":
			for c in t.jogo.cartas:
				if not c.achada:
					await _clica_em(c, "carta")
					for d in t.jogo.cartas:
						if d != c and d.qual == c.qual:
							await _clica_em(d, "par")
			await ate(func() -> bool: return not t.jogo.rodando, 3.0)
			ok(_acha("Sair", t) != null, "ganhou a memória com cliques de verdade")
		elif q == "mudanca":
			var m := t.jogo as JogoMudanca
			var peca := range(3).filter(func(k: int) -> bool: return m.tem_lugar(k))[0] as int
			var forma: Array = m.pecas[peca][0]
			var de := m.get_global_transform() * (m._lugar_bandeja(peca).get_center() * m.k)
			var ate_p := m.get_global_transform() * ((JogoMudanca.CANTO + m._tam(forma) * JogoMudanca.C / 2.0 + Vector2(0, 10)) * m.k)
			await _arrasta(de, ate_p)
			igual(m.pontos, forma.size(), "arrastar com o mouse encaixa a caixa no canto")
		elif q == "pesca":
			await _clica(t.jogo.get_global_rect().get_center() + Vector2(60, 40))
			ok((t.jogo as JogoPesca).estado == JogoPesca.VOO, "clicar joga a linha")
		else:
			_mexe(t.jogo.get_global_rect().position + Vector2(20, 100))
			await espera(0.8)
			ok((t.jogo as JogoCaju).x < 60, "o morador corre atrás do mouse")
		if t.jogo.rodando:
			await _tecla(KEY_ESCAPE)
			ok(not t.jogo.rodando and jogo.cortina == t, "Esc termina a partida e mostra o resultado")
		await espera(0.3)
		await _clica_em(_acha("Sair", t), "voltar para casa")
		ok(await ate(func() -> bool: return jogo.cortina == null, 2.0), "fecha " + q)
		await espera(0.3)
	await _tecla(KEY_ESCAPE)


func _playlist() -> void:
	jogo.abre_painel("musica")
	await _assenta()
	ok(_acha("Outro") != null, "dá para acompanhar outro tocador")
	Spotify.app = "CasinhaNenhum"
	Spotify.fase = Spotify.ABRINDO
	Spotify._recebe({"t": "estado", "aberto": true, "nome": "Xote", "artista": "Trio", "album": "Feira", "tocando": true, "dur": 1000, "prog": 0, "volume": 50, "pode": {}})
	await _quadros(4)
	await _clica_em(_acha("NovaLista"), "Guardar uma playlist")
	(_acha("Link") as LineEdit).text = "isto não é link"
	await _clica_em(_acha("GuardarLista"), "Guardar")
	igual(Spotify.playlists.size(), 0, "link errado não entra")
	(_acha("Link") as LineEdit).text = "https://open.spotify.com/intl-pt/playlist/37i9dQZF1DX0XUsuxWHRQd?si=abc"
	(_acha("NomeLista") as LineEdit).text = "Forró da casa"
	await _clica_em(_acha("GuardarLista"), "Guardar")
	igual(Spotify.playlists.size(), 1, "guardou a playlist")
	await _clica_em(_acha("lista_37i9dQZF1DX0XUsuxWHRQd"), "a playlist")
	igual(Spotify.pediu_uri, "spotify:playlist:37i9dQZF1DX0XUsuxWHRQd", "um clique pede para o Spotify abrir a playlist")
	Spotify.desconecta()
	await _tecla(KEY_ESCAPE)


func _volta() -> void:
	Relogio.recebe()
	var s := Carteira.saldo
	Relogio.desvio += 8 * 3600
	Relogio.confere(false)
	ok(await ate(func() -> bool: return jogo.cortina is TelaVolta, 2.0), "depois de 8 horas aparece a tela de volta")
	var v := int(Relogio.pendente.moedas)
	ok(v >= 88, "com %d fuxicos" % v)
	igual(Carteira.saldo, s, "que só entram quando recebe")
	await espera(0.4)
	await _clica_em(_acha("Receber", jogo.cortina), "Receber")
	ok(Carteira.saldo >= s + v and int(Relogio.pendente.moedas) == 0, "recebeu")
	await ate(func() -> bool: return jogo.cortina == null, 2.0)
	# flutuando, a tela espera
	jogo.entra_na_mesa()
	await _quadros(5)
	Relogio.desvio += 3 * 3600
	Relogio.confere(false)
	await espera(0.3)
	ok(jogo.cortina == null, "flutuando na área de trabalho, nada aparece por cima")
	jogo.sai_da_mesa()
	ok(await ate(func() -> bool: return jogo.cortina is TelaVolta, 2.0), "e aparece quando volta para a janela")
	await espera(0.3)
	await _tecla(KEY_ESCAPE)
	await ate(func() -> bool: return jogo.cortina == null, 2.0)
	igual(int(Relogio.pendente.moedas), 0, "Esc também recebe")


func _apertada() -> void:
	for t: Vector2 in [Vector2(900, 560), Vector2(1280, 720)]:
		get_window().size = Vector2i(t)
		await _quadros(4)
		for k: String in ["decorar", "loja", "moradores", "missoes", "jogos", "musica", "luz", "ajustes"]:
			jogo.abre_painel(k)
			await _assenta()
			var tela: Rect2 = jogo.raiz.get_global_rect().grow(1)
			var d: Rect2 = jogo.doca.get_global_rect()
			var p: Rect2 = jogo.paineis[k].get_global_rect()
			ok(tela.encloses(d) and not d.intersects(p.grow(-1)), "%s em %s: a doca cabe ao lado do painel" % [k, t])
			ok(tela.encloses(p), "%s em %s: o painel cabe na tela (%s)" % [k, t, p])
			ok(not jogo.bolsa.get_global_rect().intersects(jogo.capsula.get_global_rect()), "%s em %s: bolsa e música não se cobrem" % [k, t])
		jogo.fecha()
		await _assenta()


func _copias() -> void:
	Carteira.saldo = 777
	Cofre.agora()
	Cofre.copias.fixa(Cofre.pasta + Cofre.ARQUIVO, "antes_de_restaurar_teste")
	Carteira.saldo = 5
	Cofre.agora()
	jogo.abre_painel("ajustes")
	await _assenta()
	await _clica_em(_acha("VerCopias"), "Cópias de segurança")
	await _quadros(3)
	var bs: Array = jogo.paineis.ajustes.find_children("restaura_*", "Button", true, false)
	ok(bs.size() >= 1, "as cópias aparecem na lista (%d)" % bs.size())
	var qual := _acha("restaura_antes_de_restaurar_teste")
	await _clica_em(qual, "Restaurar")
	igual(Carteira.saldo, 5, "primeiro pergunta")
	await _clica_em(_acha("restaura_antes_de_restaurar_teste"), "Tem certeza")
	jogo.queue_free()
	await _quadros(2)
	await abre_jogo()
	ok(Carteira.saldo >= 777 and Carteira.saldo < 1100, "voltou para a cópia (%d fuxicos)" % Carteira.saldo)
	igual(casa.comodos.size(), 2, "com os cômodos")
