extends BaseTeste
## Fuxicos, loja, tempo com o jogo fechado, missões, pedidos, horta e minijogos. Sem tela.

var casa: Casa
const H := 3600.0


func roda() -> void:
	casa = Casa.new()
	add_child(casa)
	Som.volume = 0
	_precos()
	_carteira()
	_loja()
	_casa_e_acervo()
	_desfazer()
	_comodos()
	_modelos()
	_fechado()
	_relogio_mexido()
	_presenca()
	_missoes()
	_pedidos()
	_jogos()
	await _telas_dos_jogos()
	_horta()
	_festas()
	_vai_e_volta()
	_estrago()


func _nova(extra := {}) -> void:
	Relogio.desvio = 0
	var d := Modelos.casa_inicial()
	casa.abre(d)
	Vida.abre(d, casa, true)
	Relogio.recebe()
	if extra.has("saldo"):
		Carteira.saldo = extra.saldo


## guarda, fecha, espera 'seg' segundos e abre de novo, como se o computador tivesse ficado desligado
func _fecha_e_abre(seg: float) -> void:
	var d: Dictionary = JSON.parse_string(JSON.stringify(_tudo()))
	Relogio.ligado = false
	Relogio.desvio += seg
	casa.com_loja = false
	casa.abre(d)
	Vida.abre(d, casa, false)


func _tudo() -> Dictionary:
	var d := casa.para_dic()
	d.merge(Vida.para_dic(), true)
	return d


func _precos() -> void:
	for t: String in Dados.moveis:
		ok(Precos.MOVEIS.has(t), "móvel com preço: " + t)
	for g: String in Precos.VISUAL:
		for op: Array in Dados.boneco.catalogo[g]:
			ok(Precos.VISUAL[g].has(op[0]), "visual com preço: %s:%s" % [g, op[0]])
	for x: Array in [["piso", "pisos"], ["parede", "paredes"]]:
		for i: Dictionary in Dados.casca[x[1]]:
			ok(Precos.CASCA[x[0]].has(i.id), "casca com preço: %s:%s" % [x[0], i.id])
	# o contrário também: nada à venda que não exista
	var sobra := Precos.todas().filter(func(c: String) -> bool:
		var a := c.get_slice(":", 0)
		var b := c.get_slice(":", 1)
		if a == "movel":
			return not Dados.moveis.has(b)
		if Precos.VISUAL.has(a):
			return not Dados.boneco.catalogo[a].any(func(o: Array) -> bool: return o[0] == b)
		return not Dados.casca[a + "s"].any(func(i: Dictionary) -> bool: return i.id == b))
	igual(sobra, [], "nada à venda que não exista no jogo")
	# tudo que não se compra vem de algum lugar
	var sem_dono := Precos.todas().filter(func(c: String) -> bool: return Precos.de(c) < 0 and Acervo.de_onde_vem(c) == "Não está à venda")
	igual(sem_dono, [], "todo prêmio tem de onde vir")
	for n: int in Carteira.PRESENTES:
		ok(Precos.existe(Carteira.PRESENTES[n]), "presente de nível existe: " + Carteira.PRESENTES[n])
	for o: Dictionary in Missoes.OBJETIVOS:
		igual(o.metas.size(), o.premios.size(), "objetivo com prêmio em cada etapa: " + o.id)
		for g: int in o.get("itens", {}):
			ok(Precos.existe(o.itens[g]) and g < o.metas.size(), "item do objetivo existe: " + o.itens[g])
	# mais raro nunca é mais barato que a faixa de baixo, em média
	var soma := [0, 0, 0, 0, 0]
	var n := [0, 0, 0, 0, 0]
	for c in Precos.todas():
		if Precos.de(c) > 0:
			soma[Precos.raridade(c)] += Precos.de(c)
			n[Precos.raridade(c)] += 1
	for r in 4:
		ok(float(soma[r]) / n[r] < float(soma[r + 1]) / n[r + 1], "%s custa menos que %s" % [Precos.RARIDADES[r][0], Precos.RARIDADES[r + 1][0]])
	ok(n[4] >= 4, "tem lendários para sonhar")


func _carteira() -> void:
	_nova()
	igual([Carteira.saldo, Carteira.nivel], [150, 1], "casinha nova começa com 150 fuxicos")
	Carteira.recebe(50, "jogo")
	igual([Carteira.saldo, Carteira.ganho, Carteira.por.jogo], [200, 50, 50], "receber soma")
	ok(not Carteira.paga(201, "x") and Carteira.saldo == 200, "não gasta o que não tem")
	ok(Carteira.paga(200, "x") and Carteira.saldo == 0, "gasta até o fim")
	ok(not Carteira.paga(-5, "x"), "preço negativo não vira dinheiro")
	Carteira.recebe(-10, "jogo")
	igual(Carteira.saldo, 0, "receber valor negativo não faz nada")
	Carteira.recebe(10, "jogo")
	igual([Carteira.nivel, Carteira.saldo], [2, 10 + 30], "chegou a 60 ganhos: nível 2 e prêmio")
	Carteira.recebe(900, "jogo")
	ok(Carteira.nivel == 5 and Acervo.quantos("porquinho") == 1, "no nível 5 vem o porquinho")
	igual([Carteira.formata(0), Carteira.formata(999), Carteira.formata(1234567), Carteira.formata(-1500)], ["0", "999", "1.234.567", "-1.500"], "números com ponto")
	for _k in 300:
		Carteira.recebe(1, "jogo", "linha %d" % _k)
	ok(Carteira.historico.size() <= Carteira.HISTORICO, "o extrato não cresce para sempre")


func _loja() -> void:
	_nova({"saldo": 1000})
	var n := Acervo.quantos("piano")
	Acervo.vitrine = {"dia": Relogio.dia(), "itens": []}
	ok(not Acervo.compra("movel:piano") and Acervo.quantos("piano") == n and Carteira.saldo == 1000, "sem dinheiro não compra nem gasta")
	ok(Acervo.compra("movel:bau") and Acervo.quantos("bau") == 1 and Carteira.saldo == 560, "compra um baú")
	igual(Acervo.valor_venda("movel:bau"), 440, "logo depois, devolver vale tudo")
	igual([Acervo.vende("movel:bau"), Carteira.saldo, Acervo.quantos("bau")], [440, 1000, 0], "devolveu e o dinheiro voltou inteiro")
	igual(Acervo.vende("movel:bau"), -1, "não vende o que não tem")
	Acervo.compra("movel:bau")
	Relogio.desvio += 1000
	igual(Acervo.valor_venda("movel:bau"), 220, "depois de 15 minutos vale metade")
	var ganho := Carteira.ganho
	igual([Acervo.vende("movel:bau"), Carteira.saldo, Carteira.ganho], [220, 780, ganho], "vender paga metade e não faz o nível subir")
	Relogio.desvio = 0
	Carteira.saldo = 1000
	ok(Acervo.compra("cabelo:coque") and Acervo.tem("cabelo:coque"), "compra um penteado")
	ok(not Acervo.compra("cabelo:coque"), "não compra duas vezes")
	ok(not Acervo.compra("chapeu:aureola") and not Acervo.tem("chapeu:aureola"), "prêmio não se compra")
	igual(Acervo.vende("cabelo:curto"), -1, "o que é de todo mundo não se vende")
	ok(not Acervo.compra("movel:nave") and not Acervo.compra("xis") and not Acervo.compra(""), "item que não existe não quebra a loja")
	# comprar e vender sem parar nunca dá lucro
	Carteira.saldo = 5000
	for k in 60:
		Acervo.compra("movel:pufe")
		Relogio.desvio += 500 * (k % 3)
		Acervo.vende("movel:pufe")
	ok(Carteira.saldo <= 5000, "comprar e vender em volta não gera dinheiro (sobrou %d)" % Carteira.saldo)
	# na promoção, devolver devolve o que pagou, e vender nunca passa do que custou
	Relogio.desvio = 0
	_nova({"saldo": 5000})
	Acervo.vitrine = {"dia": Relogio.dia(), "itens": ["movel:lareira"]}
	var p := Acervo.preco("movel:lareira")
	ok(p < Precos.de("movel:lareira"), "a vitrine tem desconto")
	Acervo.compra("movel:lareira")
	igual(Acervo.valor_venda("movel:lareira"), p, "devolve o que pagou, não o preço cheio")
	for c in Precos.todas():
		if Precos.de(c) > 0:
			ok(Precos.de(c) * Acervo.VENDA <= Precos.de(c) * (1.0 - maxf(Festas.DESCONTO, Acervo.VITRINE)) and Precos.de(c) * Acervo.VENDA <= Precos.de(c) * (1.0 - Acervo.VITRINE) * (1.0 - Acervo.PACOTE), "revender com lucro é impossível: " + c)
	# melhorias
	_nova({"saldo": 3000})
	igual([Acervo.valor_melhoria("cofrinho"), Acervo.preco("melhoria:cofrinho")], [12, 400], "cofrinho de fábrica")
	ok(Acervo.compra("melhoria:cofrinho") and Acervo.valor_melhoria("cofrinho") == 16 and Acervo.preco("melhoria:cofrinho") == 1500, "melhora um degrau e o próximo custa mais")
	Carteira.saldo = 999999
	for _k in 9:
		Acervo.compra("melhoria:cofrinho")
	igual([Acervo.valor_melhoria("cofrinho"), Acervo.preco("melhoria:cofrinho")], [36, -1], "o cofrinho para no último degrau")
	igual(Acervo.valor_venda("melhoria:cofrinho"), -1, "melhoria não se vende")
	# vitrine
	Acervo.vitrine = {"dia": 0, "itens": []}
	Acervo.escolhe_vitrine()
	var v: Array = Acervo.vitrine.itens.duplicate()
	Acervo.escolhe_vitrine()
	ok(v.size() == 4 and v == Acervo.vitrine.itens, "quatro achados, os mesmos o dia todo")
	Relogio.desvio += 86400
	Acervo.escolhe_vitrine()
	ok(v != Acervo.vitrine.itens and not v.any(func(c: String) -> bool: return Acervo.vitrine.itens.has(c)), "no outro dia são outros")
	Acervo.sonha("movel:roda_gigante")
	igual(Acervo.sonho, "movel:roda_gigante", "guarda o sonho")
	Acervo.compra("movel:roda_gigante")
	igual(Acervo.sonho, "", "sonho comprado sai da vitrine")
	Relogio.desvio = 0


func _na_sala(t: String) -> int:
	return casa.planta.itens.filter(func(i: Dictionary) -> bool: return i.t == t).size()


func _na_caixa(t: String) -> int:
	return casa.planta.guardados.filter(func(i: Dictionary) -> bool: return i.t == t).size()


## sala + caixa + outros cômodos = o que a pessoa tem
func _bate(texto: String) -> void:
	var c := casa.planta.conta()
	var f := casa.nos_outros()
	for t: String in Dados.ordem:
		if int(c.get(t, 0)) + int(f.get(t, 0)) != Acervo.quantos(t):
			ok(false, "%s: %s tem %d, mas aparecem %d" % [texto, t, Acervo.quantos(t), int(c.get(t, 0)) + int(f.get(t, 0))])
			return
	ok(true, texto)


## põe uma peça nova num canto livre, como o mouse faria
func _coloca(t: String, da_caixa := false) -> bool:
	casa.pega_novo(t, "", da_caixa)
	for y in casa.planta.n:
		for x in casa.planta.n:
			casa.move_mao(Dados.iso(x + 0.5, y + 0.5))
			if casa.mao.get("cabe", casa.mao.get("ok", false)):
				var r := casa.larga(true)
				return r
	casa.larga(false)
	return false


func _casa_e_acervo() -> void:
	_nova({"saldo": 1000})
	_bate("casinha nova: tudo que está na sala é da pessoa")
	var chaves: Array = casa.mao.keys()
	casa.pega_novo("pufe")
	chaves = casa.mao.keys()
	casa.larga(false)
	igual(Carteira.saldo, 1000, "pegar uma peça e desistir não custa nada")
	var n := _na_sala("pufe")
	var pos := int(Missoes.cont.get("postos", 0))
	ok(_coloca("pufe"), "coloca um pufe novo (%s)" % ", ".join(chaves))
	igual([_na_sala("pufe"), Carteira.saldo, Acervo.quantos("pufe")], [n + 1, 950, n + 1], "colocar na sala paga e a peça é da pessoa")
	igual(int(Missoes.cont.postos), pos + 1, "conta para as tarefas")
	_bate("depois de comprar colocando")
	Carteira.saldo = 10
	n = _na_sala("sofa")
	_coloca("sofa")
	igual([_na_sala("sofa"), Carteira.saldo, casa.mao.is_empty()], [n, 10, true], "sem dinheiro a peça não fica")
	_bate("depois de não poder pagar")
	Carteira.saldo = 500
	var id: int = casa.planta.itens.filter(func(i: Dictionary) -> bool: return i.t == "pufe")[-1].id
	casa.guarda(id)
	igual(_na_caixa("pufe"), 1, "guardar põe na caixa")
	_bate("depois de guardar")
	ok(_coloca("pufe") and Carteira.saldo == 500 and _na_caixa("pufe") == 0, "colocar o que já é seu é de graça, mesmo pegando do catálogo")
	_bate("depois de tirar da caixa")
	id = casa.planta.itens.filter(func(i: Dictionary) -> bool: return i.t == "pufe")[-1].id
	casa.duplica_item(id)
	igual(Carteira.saldo, 450, "fazer outro igual compra outro")
	_bate("depois de duplicar")
	Carteira.saldo = 100
	Acervo.compra("movel:bau")
	casa.acerta()
	igual(_na_caixa("bau"), 0, "sem dinheiro não aparece na caixa")
	Carteira.saldo = 1000
	Acervo.compra("movel:bau")
	casa.acerta()
	igual(_na_caixa("bau"), 1, "o que se compra na loja chega na caixa")
	Acervo.vende("movel:bau")
	casa.acerta()
	igual(_na_caixa("bau"), 0, "o que se vende sai da caixa")
	_bate("depois de vender")
	ok(casa.em_uso("cabelo:cacheado") and casa.em_uso("piso:tabuas") and not casa.em_uso("cabelo:sereia"), "sabe o que está em uso")


func _desfazer() -> void:
	_nova({"saldo": 1000})
	var antes := casa.planta.itens.size()
	_coloca("pufe")
	casa.volta()
	igual([casa.planta.itens.size(), _na_caixa("pufe"), Carteira.saldo], [antes, 1, 950], "desfazer uma compra deixa a peça na caixa, sem devolver nem perder dinheiro")
	_bate("depois de desfazer")
	Acervo.vende("movel:pufe")
	casa.acerta()
	casa.volta(true)
	_bate("refazer depois de vender não cria peça do nada")
	# mil idas e vindas misturadas: a conta tem que fechar sempre
	seed(11)
	var ruim := ""
	for k in 160:
		Carteira.saldo = 5000
		match randi() % 7:
			0: _coloca(["pufe", "cacto", "vela", "tapete_redondo", "banqueta"].pick_random())
			1:
				if not casa.planta.itens.is_empty():
					casa.guarda(casa.planta.itens.pick_random().id)
			2: casa.volta()
			3: casa.volta(true)
			4:
				if not casa.planta.guardados.is_empty():
					Acervo.vende("movel:" + casa.planta.guardados.pick_random().t)
					casa.acerta()
			5:
				if not casa.planta.itens.is_empty():
					casa.duplica_item(casa.planta.itens.pick_random().id)
			6:
				if randf() < 0.2:
					casa.troca_tamanho(["pequena", "media", "grande"].pick_random())
		var c := casa.planta.conta()
		for t: String in Dados.ordem:
			if int(c.get(t, 0)) != Acervo.quantos(t):
				ruim = "mexida %d: %s" % [k, t]
		if ruim != "":
			break
	igual(ruim, "", "160 mexidas misturadas e a conta de peças sempre fecha")


func _comodos() -> void:
	_nova({"saldo": 999999})
	igual(casa.comodos.size(), 1, "começa com um cômodo")
	ok(not Acervo.compra("comodo:2"), "o terceiro não vem antes do segundo")
	ok(Acervo.compra("comodo:1"), "compra o segundo cômodo")
	casa.acerta()
	igual(casa.comodos.size(), 2, "ele aparece")
	var pecas := casa.planta.itens.size()
	_coloca("pufe")
	casa.guarda(casa.planta.itens[-1].id)
	var caixa := casa.planta.guardados.size()
	casa.muda_clima("chuva")
	casa.vai_ao_comodo(1)
	igual([casa.planta.itens.size(), casa.planta.guardados.size(), casa.clima, casa.bonecos.size()], [0, caixa, "limpo", 2], "outro cômodo: vazio, com a mesma caixa, clima próprio e os moradores juntos")
	_bate("no segundo cômodo")
	ok(_coloca("pufe") and casa.planta.guardados.size() == caixa - 1, "a caixa serve os dois")
	_bate("depois de decorar o segundo")
	_fecha_e_abre(5)
	igual([casa.comodo, casa.planta.itens.size(), casa.comodos.size()], [1, 1, 2], "salva e abre no mesmo cômodo")
	_bate("depois de reabrir")
	casa.vai_ao_comodo(0)
	igual([casa.planta.itens.size(), casa.clima], [pecas, "chuva"], "a sala de antes está como ficou")
	_bate("de volta na sala")


func _modelos() -> void:
	_nova({"saldo": 100})
	var m := Modelos.acha("neon")
	var f := casa.falta_no_modelo(m)
	ok(f.chaves.size() > 5 and f.preco > 1000, "sabe o que falta para o estúdio (%d itens, %d fuxicos)" % [f.chaves.size(), f.preco])
	var tinha := Acervo.moveis.duplicate()
	casa.troca_modelo(m)
	_bate("montar só com o que tem")
	igual(Acervo.moveis, tinha, "sem comprar nem perder nada")
	ok(casa.planta.itens.size() > 0 and casa.planta.guardados.size() > 5, "o que sobrou foi para a caixa")
	casa.volta()
	_bate("e dá para desfazer")
	Carteira.saldo = 20000
	f = casa.falta_no_modelo(m)
	var soma := 0
	for c: String in f.chaves:
		soma += Acervo.preco(c)
	ok(Acervo.compra_pacote(f.chaves, m.nome) and f.preco < soma, "o pacote sai mais barato que um por um")
	casa.acerta()
	casa.troca_modelo(m)
	igual(casa.planta.itens.size(), Modelos.sala(m).itens.size(), "com o pacote, o estúdio fica completo")
	igual(casa.falta_no_modelo(m).chaves.size(), 0, "e não falta mais nada")
	_bate("estúdio completo")


func _fechado() -> void:
	_nova()
	igual(Relogio.por_hora(), 11.0, "10 por hora e meio por morador")
	_fecha_e_abre(8 * H)
	igual([int(Relogio.pendente.moedas), int(round(Relogio.pendente.seg / H))], [88, 8], "8 horas fechado: 88 fuxicos esperando")
	var s := Carteira.saldo
	igual([Relogio.recebe(), Carteira.saldo, Carteira.nivel], [88, s + 88 + Carteira.premio_nivel(2), 2], "recebe uma vez (e passa de nível)")
	s = Carteira.saldo
	igual([Relogio.recebe(), Carteira.saldo], [0, s], "e só uma")
	_fecha_e_abre(0.0)
	igual(int(Relogio.pendente.moedas), 0, "fechar e abrir na hora não dá nada")
	# fechar sem receber não perde: soma com a próxima
	_fecha_e_abre(2 * H)
	_fecha_e_abre(2 * H)
	igual(int(Relogio.pendente.moedas), 44, "não recebeu? continua esperando e soma")
	Relogio.recebe()
	# limites
	var v := [Relogio.rende(12 * H), Relogio.rende(24 * H), Relogio.rende(48 * H), Relogio.rende(168 * H), Relogio.rende(400 * H)]
	igual(v[0], 132.0, "12 horas rendem inteiras")
	igual([v[1], v[2]], [132.0 + 66.0, 132.0 + 198.0], "depois, metade até 48 horas")
	igual([v[3], v[4]], [330.0 + 330.0, 660.0], "um quarto até 7 dias, e para")
	_fecha_e_abre(30 * 24 * H)
	igual(int(Relogio.pendente.moedas), 660, "um mês fora: recebe o limite, sem perder nada do que tinha")
	Relogio.recebe()
	# muitas ausências pequenas somam o mesmo que uma grande
	var g := Carteira.ganho
	for _k in 48:
		_fecha_e_abre(600)
		Relogio.recebe()
	ok(absf(Carteira.ganho - g - 88) <= 2, "48 saídas de 10 minutos valem o mesmo que 8 horas (%d)" % (Carteira.ganho - g))
	# melhorias
	Carteira.saldo = 99999
	for m: String in ["cofrinho", "rede"]:
		for _k in 4:
			Acervo.compra("melhoria:" + m)
	igual([Relogio.por_hora(), Relogio.horas_cheias(), Relogio.rende(36 * H)], [19.0, 36.0, 684.0], "cofrinho e barraquinha no máximo")


func _relogio_mexido() -> void:
	_nova()
	var s := Carteira.saldo
	# adianta 5 dias com o jogo fechado, recebe, e volta o relógio ao normal
	_fecha_e_abre(120 * H)
	var ganhou := Relogio.recebe()
	ok(ganhou > 400, "relógio adiantado: o ganho aparece")
	_fecha_e_abre(-120 * H)
	igual([Carteira.saldo, Carteira.nivel, Carteira.ganho], [s, 1, 0], "relógio voltou ao normal: o que veio adiantado é devolvido, com o prêmio dos níveis")
	igual(int(Relogio.pendente.moedas), 0, "e nada fica esperando")
	# agora o tempo de verdade passa: rende normalmente, sem contar duas vezes nem ficar travado
	_fecha_e_abre(8 * H)
	igual(int(Relogio.pendente.moedas), 88, "o tempo de verdade continua rendendo depois disso")
	Relogio.recebe()
	# gastou o que veio adiantado: fica devendo
	s = Carteira.saldo
	_fecha_e_abre(168 * H)
	Relogio.recebe()
	Carteira.paga(Carteira.saldo, "gastou tudo")
	_fecha_e_abre(-168 * H)
	ok(Carteira.saldo == 0 and Relogio.divida > 400, "gastou o adiantado: fica uma dívida de %d" % Relogio.divida)
	var dev := Relogio.divida
	_fecha_e_abre(10 * H)
	igual([int(Relogio.pendente.moedas), Relogio.divida], [0, dev - 110], "os próximos ganhos com o jogo fechado pagam a dívida")
	# repetir o truque dez vezes não gera lucro
	_nova()
	s = Carteira.saldo
	for _k in 10:
		_fecha_e_abre(100 * H)
		Relogio.recebe()
		_fecha_e_abre(-100 * H)
	ok(Carteira.saldo <= s, "adiantar e atrasar dez vezes não dá lucro (%d, era %d)" % [Carteira.saldo, s])
	_nova()
	for _k in 5:
		_fecha_e_abre(12 * H)
		Relogio.recebe()
		for _m in 90:                  # uma hora e meia de jogo aberto por dia
			Relogio.desvio += 60
			Relogio.confere(false)
	s = Carteira.saldo
	var g := Carteira.ganho
	var hoje := Relogio.dia()
	# pilha da placa-mãe acabou: o Windows liga em 2021, e depois acerta a hora pela internet
	var tira := Relogio.agora() - 1609459200.0
	_fecha_e_abre(-tira)
	igual([Carteira.saldo, Carteira.ganho, Relogio.dia(), int(Relogio.pendente.moedas)], [s, g, hoje, 0], "relógio em 2021 por defeito: ninguém perde nada e o dia não muda")
	_fecha_e_abre(3 * H)
	igual([Carteira.saldo, int(Relogio.pendente.moedas)], [s, 0], "e continua esperando")
	_fecha_e_abre(tira - 3 * H + 10 * H)
	igual([int(Relogio.pendente.moedas), Relogio.atraso], [110, 0.0], "quando acerta, as 10 horas fechadas valem")
	Relogio.recebe()
	# o relógio cai três dias para trás, no meio de dias que foram jogados de verdade
	s = Carteira.saldo
	_fecha_e_abre(-60 * H)
	igual([Carteira.saldo, Relogio.divida], [s, 0], "relógio errado no meio de dias jogados: também não tira nada")
	# e se esse relógio for o que vale daqui em diante, volta a render depois de três dias
	for _k in 4:
		_fecha_e_abre(20 * H)
		Relogio.recebe()
	ok(Carteira.saldo >= s and Relogio.atraso == 0, "se a hora nova for a que vale, a conta segue por ela")
	# com o jogo aberto
	_nova()
	s = Carteira.saldo
	Relogio.desvio += 50 * H
	Relogio.confere(false)
	var p := int(Relogio.pendente.moedas)
	ok(p > 200, "pulo do relógio com o jogo aberto conta como ausência")
	Relogio.desvio -= 50 * H
	Relogio.confere(false)
	igual([int(Relogio.pendente.moedas), Carteira.saldo], [0, s], "e voltar desfaz")
	# acerto pequeno (sincronização, horário) não mexe em nada
	Relogio.desvio -= 60
	Relogio.confere(false)
	igual([Carteira.saldo, Relogio.divida], [s, 0], "atraso de um minuto é ignorado")
	Relogio.desvio += 60
	# tarefas: adiantar o dia não dá tarefa nova duas vezes
	_nova()
	Missoes.conta("postos", 9)
	hoje = Relogio.dia()
	var antes := JSON.stringify(Missoes.dias[str(hoje)])
	Relogio.desvio += 86400
	Missoes.confere_dia()
	ok(Missoes.dias.has(str(hoje + 1)), "dia novo tem tarefas novas")
	Relogio.desvio -= 86400
	Missoes.confere_dia()
	igual(JSON.stringify(Missoes.dias[str(hoje)]), antes, "voltar o dia encontra as mesmas tarefas")
	var visitas: int = Missoes.cont.visitas
	Relogio.desvio += 86400
	Missoes.confere_dia()
	igual(Missoes.cont.visitas, visitas, "o mesmo dia não conta duas visitas")
	Relogio.desvio = 0


func _presenca() -> void:
	_nova()
	var s := Carteira.ganho
	for _k in 60:
		Presenca.passa(1.0, false)
	igual(Carteira.ganho - s, 1, "um minuto na casinha: 1 fuxico")
	s = Carteira.ganho
	for _k in 600:
		Presenca.passa(1.0, true, "Xote", "Trio")
	igual(Carteira.ganho - s, 16 + Presenca.POR_MUSICA, "dez minutos de música: 60% a mais, mais a música ouvida")
	igual([int(Missoes.cont.musicas), int(Missoes.cont.min_musica), Presenca.artistas.size()], [1, 10, 1], "conta a música, os minutos e o artista")
	for k in 40:
		for _j in 50:
			Presenca.passa(1.0, true, "Música %d" % k, "Artista %d" % (k % 7))
	igual(int(Presenca.hoje().mus), 41, "cada música ouvida por 45 segundos conta uma vez")
	ok(Presenca.para_dic().artistas.all(func(a: Variant) -> bool: return a is int), "os nomes dos artistas não são guardados")
	# o ritmo cai em sessões muito longas, sem zerar
	Presenca.hoje().min = 400
	igual(snappedf(Presenca.taxa(false), 0.01), 0.2, "depois de muitas horas no mesmo dia rende menos")
	Relogio.desvio += 86400
	igual(Presenca.taxa(false), 1.0, "e no dia seguinte volta ao normal")
	Relogio.desvio = 0


func _missoes() -> void:
	_nova()
	var h := Missoes.hoje()
	igual(h.tarefas.size(), 3, "três tarefas por dia")
	igual(Missoes.recebe_tarefa(0), 0, "tarefa por fazer não paga")
	var s := Carteira.ganho
	for i in 3:
		var t := Missoes._tarefa(h.tarefas[i].id)
		Missoes.conta(t[2], t[4])
	ok(Missoes.a_receber().dia >= 3, "as três ficam prontas")
	var v := 0
	for i in 3:
		v += Missoes.recebe_tarefa(i)
	ok(v >= 100 and Carteira.ganho >= s + v, "receber paga cada uma e o bônus das três (%d)" % v)
	igual([Missoes.recebe_tarefa(0), Missoes.selos], [0, 1], "não paga duas vezes, e ganha um carimbo")
	# trocar
	Relogio.desvio += 86400
	Missoes.confere_dia()
	h = Missoes.hoje()
	var velha: String = h.tarefas[1].id
	ok(Missoes.troca_tarefa(1) and h.tarefas[1].id != velha and not Missoes.troca_tarefa(2), "troca uma por dia")
	# esqueceu de receber: na virada do dia ela paga sozinha
	var t := Missoes._tarefa(h.tarefas[0].id)
	Missoes.conta(t[2], t[4])
	s = Carteira.ganho
	Relogio.desvio += 86400
	Missoes.confere_dia()
	ok(Carteira.ganho > s, "tarefa pronta que ficou para trás é paga na virada do dia")
	# cartela
	for d in 8:
		Relogio.desvio += 86400
		Missoes.confere_dia()
		h = Missoes.hoje()
		for i in 3:
			t = Missoes._tarefa(h.tarefas[i].id)
			Missoes.conta(t[2], t[4])
			Missoes.recebe_tarefa(i)
	ok(int(Missoes.cont.get("cartelas", 0)) >= 1, "sete dias completos fecham a cartela")
	# semana
	var tema: String = Missoes.tema_da_semana()[0]
	Missoes.conta(tema, 5000)
	ok(Missoes.recebe_semana() and Missoes.recebe_semana() and Missoes.recebe_semana() and not Missoes.recebe_semana(), "três etapas na semana, nem uma a mais")
	Relogio.desvio += 7 * 86400
	Missoes.confere_dia()
	ok(Missoes.tema_da_semana()[0] != tema and int(Missoes.semana.pagos) == 0, "na outra semana o tema muda")
	# primeiros passos
	_nova()
	ok(not Missoes.recebe_primeiro("comprou"), "primeiro passo só depois de dado")
	Missoes.conta("comprou")
	ok(Missoes.recebe_primeiro("comprou") and not Missoes.recebe_primeiro("comprou"), "e paga uma vez")
	# objetivos: do começo ao fim, cada etapa paga uma vez
	Missoes.conta("caju", 99999)
	var o: Dictionary = Missoes.OBJETIVOS.filter(func(x: Dictionary) -> bool: return x.id == "caju")[0]
	for g: int in o.metas.size():
		ok(Missoes.recebe_objetivo("caju"), "objetivo: etapa %d" % (g + 1))
	ok(not Missoes.recebe_objetivo("caju"), "acabaram as etapas")
	Missoes.conta("colheu", 200)
	for _k in 3:
		Missoes.recebe_objetivo("colheu")
	ok(Acervo.tem("movel:bonsai"), "objetivo que dá um item entrega o item")
	for x: Dictionary in Missoes.OBJETIVOS:
		ok(Missoes.valor(x.id) >= 0, "objetivo sabe se medir: " + x.id)
	Relogio.desvio = 0


func _pedidos() -> void:
	_nova()
	var p := Missoes.pedidos
	for _k in 40:
		p.passou_minuto()
	ok(p.ativos.size() >= 1 and p.ativos.size() <= 3, "os moradores pedem coisas (%d)" % p.ativos.size())
	igual(p.recebe(0), 0, "pedido por fazer não paga")
	var id: String = casa.fichas[0].id
	var outro: String = casa.fichas[1].id
	p.ativos = [{"quem": id, "tipo": "conversa", "alvo": "", "feito": 0, "meta": 3}, {"quem": outro, "tipo": "movel", "alvo": "cacto", "feito": 0, "meta": 1}]
	Missoes.conta("chamou", 5, outro)
	igual(p.ativos[0].feito, 0, "conversar com outro não vale")
	Missoes.conta("chamou", 3, id)
	igual(p.prontos(), 1, "conversou com quem pediu")
	ok(p.recebe(0) > 0 and int(p.amizade[id]) == 1, "paga e aumenta a amizade")
	Carteira.saldo = 500
	_coloca("cacto")
	igual(p.prontos(), 1, "colocar o móvel pedido atende o pedido")
	p.recebe(0)
	igual(p.coracoes(outro), 1, "o primeiro coração chegou")
	for t: String in Pedidos.TIPOS:
		ok(p.texto({"quem": id, "tipo": t, "alvo": "cacto" if t in ["movel", "cor"] else "", "feito": 0, "meta": 1}).length() > 5 and p.premio({"quem": id, "tipo": t, "alvo": "cacto"}) > 0, "pedido se explica: " + t)
	# veste e dá oi pela sala chegam até aqui
	p.ativos = [{"quem": id, "tipo": "visual", "alvo": "", "feito": 0, "meta": 1}]
	var f := casa.fichas[0].duplicate()
	f.cabelo = "curto"
	casa._ultimo_visual = -9999
	casa.veste(0, f)
	igual([p.prontos(), casa.fichas[0].id], [1, id], "mudar o visual de quem pediu, e ele continua sendo ele")
	# quem vai embora leva o pedido, mas a amizade fica
	casa.tira_morador(0)
	p.confere_gente()
	ok(p.ativos.is_empty() and p.amizade.has(id), "quem sai leva o pedido e deixa a amizade")
	# limite por dia
	p.hoje.feitos = Pedidos.POR_DIA
	p.ativos = []
	for _k in 200:
		p.passou_minuto()
	igual(p.ativos.size(), 0, "tem hora de descansar: no máximo %d por dia" % Pedidos.POR_DIA)


func _jogos() -> void:
	_nova()
	var s := Carteira.saldo
	igual([Jogos.fim("caju", 20, 40), Carteira.saldo, Jogos.recorde("caju")], [20, s + 20, 40], "partida paga e guarda o recorde")
	Jogos.fim("caju", 20, 10)
	igual(Jogos.recorde("caju"), 40, "partida pior não apaga o recorde")
	Jogos.fim("caju", 20, 10)
	Jogos.fim("caju", 20, 10)
	igual([Jogos.fator("caju"), Jogos.fator("pesca")], [0.6, 1.0], "depois de quatro rodadas rende menos, só naquele jogo")
	Relogio.desvio += 86400
	igual(Jogos.fator("caju"), 1.0, "amanhã volta ao normal")
	Relogio.desvio = 0
	seed(5)
	var veio := {}
	for _k in 4000:
		veio[Jogos.sorteia_peixe()] = true
	ok(veio.size() >= 10, "a pescaria varia: %d espécies na mesma hora" % veio.size())
	for p: String in Jogos.PEIXES:
		Jogos.pescou(p)
	igual(Jogos.peixes.size(), 16, "álbum completo")
	var r := Jogos.pescou("dourado")
	ok(r.tamanho >= 50 and r.tamanho <= 100 and not r.novo, "tamanho dentro da espécie")


## joga cada minijogo de verdade, do começo ao fim, com um jogador automático
func _telas_dos_jogos() -> void:
	_nova()
	var alvo := Control.new()
	add_child(alvo)
	# caju: corre atrás do caju mais baixo e foge do cacto
	seed(3)
	var c := JogoCaju.new()
	c.casa = casa
	alvo.add_child(c)
	c.set_process(false)
	var fim := []
	c.acabou.connect(func(b: float, p: int, f: String) -> void: fim.append([b, p, f]))
	c.comeca()
	var passos := 0
	while c.rodando and passos < 5000:
		passos += 1
		var perto := Vector2(100, 0)
		for x: Array in c.caem:
			if x[0] != "espinho" and x[1].y > perto.y and x[1].y < JogoCaju.CHAO - 48:
				perto = x[1]
		c.rato.x = perto.x
		c.anda(1.0 / 60.0)
	ok(fim.size() == 1 and absf(passos / 60.0 - 60.0) < 1.0, "chuva de caju dura um minuto e termina uma vez")
	ok(fim[0][1] > 25 and fim[0][1] < 110, "dá para pegar bastante caju (%d)" % fim[0][1])
	igual(int(Missoes.cont.caju), fim[0][1], "e conta para as missões")
	# parado, sem jogar
	c.comeca()
	while c.rodando:
		c.rato.x = 100
		c.anda(0.05)
	ok(fim[1][1] < fim[0][1] / 2, "parado não rende quase nada (%d)" % fim[1][1])
	# mudança: põe cada peça no primeiro lugar que cabe, dando preferência ao que fecha fileira
	var m := JogoMudanca.new()
	alvo.add_child(m)
	m.set_process(false)
	fim.clear()
	m.acabou.connect(func(b: float, p: int, f: String) -> void: fim.append([b, p, f]))
	var soma := 0
	for vez in 5:
		m.comeca()
		var jog := 0
		while m._fecha <= 0 and jog < 400:
			jog += 1
			var melhor := [-1.0, 0, Vector2i.ZERO]
			for p in 3:
				if m.pecas[p].is_empty():
					continue
				for y in 8:
					for x in 8:
						if m.cabe(m.pecas[p][0], Vector2i(x, y)):
							var nota := randf() * 0.1
							for q: Array in m.pecas[p][0]:
								for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
									var v := Vector2i(x + q[0], y + q[1]) + d
									nota += 1.0 if v.x < 0 or v.y < 0 or v.x > 7 or v.y > 7 or m.mapa[v.y * 8 + v.x] >= 0 else 0.0
							if nota / m.pecas[p][0].size() > melhor[0]:
								melhor = [nota / m.pecas[p][0].size(), p, Vector2i(x, y)]
			if not m.poe(melhor[1], melhor[2]):
				ok(false, "mudança: peça que cabia não entrou")
				break
		m.encerra()
		soma += m.linhas
	ok(fim.size() == 5 and soma > 20, "mudança: cinco partidas, %d fileiras fechadas" % soma)
	ok(not m.cabe([[0, 0]], Vector2i(-1, 0)) and not m.cabe([[0, 0], [1, 0]], Vector2i(7, 0)), "nada entra por fora do caminhão")
	# pesca: clica quando afunda e segue o peixe
	var g := JogoPesca.new()
	g.casa = casa
	alvo.add_child(g)
	g.set_process(false)
	fim.clear()
	g.acabou.connect(func(b: float, p: int, f: String) -> void: fim.append([b, p, f]))
	var pegos := 0
	var antes := int(Missoes.cont.get("peixes", 0))
	for vez in 6:
		g.comeca()
		passos = 0
		while g.rodando and passos < 60 * 200:
			passos += 1
			if g.estado in [JogoPesca.PRONTO, JogoPesca.FISGA]:
				g._clique(true)
			elif g.estado == JogoPesca.LUTA:
				g.segura = g.faixa + g._vel * 0.25 < g.alvo
			g.anda(1.0 / 60.0)
		pegos += g.pegos
	ok(fim.size() == 6 and pegos >= 15, "pescaria: %d peixes em 30 iscas" % pegos)
	igual(int(Missoes.cont.peixes) - antes, pegos, "cada peixe conta uma vez")
	g.comeca()
	g._clique(true)
	while g.estado != JogoPesca.ESPERA:
		g.anda(0.05)
	g.anda(0.05)
	g._clique(true)
	igual(g.estado, JogoPesca.MOSTRA, "clicar cedo demais perde a isca")
	g.comeca()
	passos = 0
	while g.rodando and passos < 9000:
		passos += 1
		if g.estado == JogoPesca.PRONTO:
			g._clique(true)
			g._clique(false)
		g.anda(0.05)
	igual(g.pegos, 0, "sem clicar, ninguém pesca nada, e o jogo termina sozinho")
	# memória: um jogador que lembra de tudo
	var q := JogoMemoria.new()
	alvo.add_child(q)
	fim.clear()
	q.acabou.connect(func(b: float, p: int, f: String) -> void: fim.append([b, p, f]))
	for n in 3:
		q.comeca(n)
		igual(q.cartas.size(), Jogos.MEMORIA[n][1] * 2, "memória %s tem as cartas certas" % Jogos.MEMORIA[n][0])
		var por := {}
		for x in q.cartas:
			if not por.has(x.qual):
				por[x.qual] = []
			por[x.qual].append(x)
		ok(por.values().all(func(l: Array) -> bool: return l.size() == 2), "cada figura aparece duas vezes")
		if n == 0:
			q._escolhe(por[0][0])
			q._escolhe(por[0][0])
			igual(q.jogadas, 0, "clicar duas vezes na mesma carta não conta")
			q._escolhe(por[1][0])
			igual([q.jogadas, q.achados], [1, 0], "par errado conta uma jogada")
		for l: Array in por.values():
			q._escolhe(l[0])
			q._escolhe(l[1])
		await espera(0.85)
		ok(fim.size() == n + 1 and fim[-1][0] > 0, "memória %s termina e paga" % Jogos.MEMORIA[n][0])
	igual(int(Missoes.cont.memoria), 3, "três vitórias contadas")
	alvo.queue_free()


func _horta() -> void:
	_nova({"saldo": 500})
	igual(Horta.canteiros.size(), 4, "quatro canteiros")
	ok(not Horta.planta(0, "girassol"), "semente de nível alto ainda não")
	ok(Horta.planta(0, "coentro") and not Horta.planta(0, "coentro") and Carteira.saldo == 498, "planta, e não planta em cima")
	ok(Horta.colhe(0).is_empty(), "verde não se colhe")
	ok(Horta.rega(0) and not Horta.rega(0), "rega, e a terra já está molhada")
	_fecha_e_abre(3 * 60)
	ok(not Horta.pronta(0), "três minutos: ainda crescendo")
	_fecha_e_abre(3 * 60)
	ok(Horta.pronta(0), "cresce com o jogo fechado")
	var s := Carteira.saldo
	var r := Horta.colhe(0)
	ok(r.valor in [5, 15] and Carteira.saldo == s + r.valor and Horta.canteiros[0].is_empty(), "colhe e recebe")
	Horta.planta(1, "alface")
	_fecha_e_abre(5 * H)
	var avisos := []
	Horta._avisou = {}
	Horta.madurou.connect(func(p: String) -> void: avisos.append(p))
	Horta.confere()
	Horta.confere()
	igual(avisos, ["alface"], "avisa uma vez quando fica pronta")
	# relógio para trás não deixa a planta presa
	_fecha_e_abre(-5 * H)
	ok(Horta.falta(1) <= 1200.0 and Horta.falta(1) >= 0, "voltar o relógio não trava a horta (faltam %d s)" % Horta.falta(1))
	Carteira.saldo = 9999
	Acervo.compra("melhoria:canteiro")
	igual(Horta.canteiros.size(), 5, "a melhoria abre mais um canteiro")
	for p: String in Horta.PLANTAS:
		ok(Horta.PLANTAS[p][3] > Horta.PLANTAS[p][2], "plantar %s compensa" % p)


func _festas() -> void:
	igual(Festas.no_dia(Festas.numero(2026, 12, 27)).get("id"), "natal", "hoje é época de Natal")
	igual(Festas.no_dia(Festas.numero(2027, 1, 5)).get("chave"), "natal-2026", "o Natal passa do ano")
	igual(Festas.no_dia(Festas.numero(2027, 6, 24)).get("id"), "saojoao", "São João")
	igual(Festas.no_dia(Festas.numero(2027, 2, 9)).get("id"), "carnaval", "Carnaval de 2027")
	ok(Festas.no_dia(Festas.numero(2027, 9, 10)).is_empty(), "em setembro, nada")
	igual([Festas.pascoa(2027), Festas.pascoa(2024)], [Festas.numero(2027, 3, 28), Festas.numero(2024, 3, 31)], "a Páscoa cai no dia certo")
	for f: String in Festas.LISTA:
		for c: String in Festas.LISTA[f].itens + [Festas.LISTA[f].premio]:
			ok(Precos.existe(c), "item de festa existe: " + c)
	_nova()
	Relogio.desvio = (Festas.numero(2027, 6, 24) - Relogio.dia()) * 86400.0
	Relogio.recebe()
	Missoes.confere_dia()
	for _k in 12:
		Missoes._festeja()
	ok(Missoes.recebe_festa() and Acervo.tem("movel:balao_junino") and not Missoes.recebe_festa(), "a missão da época paga uma vez, com o item")
	Relogio.desvio = 0


func _vai_e_volta() -> void:
	_nova({"saldo": 9000})
	_coloca("cacto")
	Acervo.compra("chapeu:coroa")
	Acervo.sonha("costas:asas")
	Missoes.conta("chamou", 30, casa.fichas[0].id)
	Missoes.pedidos.novo()
	Missoes.viu_clima("neve")
	Horta.planta(2, "coentro")
	Jogos.fim("mudanca", 30, 700)
	Jogos.pescou("pirarucu")
	Presenca.passa(200, true, "Xote", "Trio")
	Spotify.playlists = [{"nome": "Forró", "uri": "spotify:playlist:37i9dQZF1DX0XUsuxWHRQd"}]
	var a := JSON.stringify(_tudo())
	_fecha_e_abre(0)
	var b := JSON.stringify(_tudo())
	var x: Dictionary = JSON.parse_string(a)
	var y: Dictionary = JSON.parse_string(b)
	for z: Dictionary in [x, y]:       # o que está em cima de outro móvel é relido por último; a ordem da lista não importa
		z.sala.itens.sort_custom(func(i: Dictionary, j: Dictionary) -> bool: return i.id < j.id)
	for k: String in x:
		if k != "relogio":
			ok(JSON.stringify(x[k]) == JSON.stringify(y[k]), "volta igual do disco: " + k)
	ok(absf(x.relogio.coberto - y.relogio.coberto) < 5, "volta igual do disco: relogio")


## arquivo com coisas sem sentido não derruba nada nem dá presente
func _estrago() -> void:
	var lixo := {"carteira": {"saldo": -50, "ganho": "x", "nivel": -3, "por": [1], "historico": [1, [2]]}, "acervo": {"moveis": {"nave": 3, "sofa": -1}, "tem": {"xis:y": 1}, "compras": [3], "vitrine": 7}, "relogio": {"coberto": 0, "creditos": [[1]], "pendente": 5}, "presenca": {"dias": 3, "artistas": "a"},
		"missoes": {"dias": {"1": 5, "2": {"tarefas": [{"id": "nada"}]}}, "cont": {"a": "b"}, "semana": 4, "pedidos": {"ativos": [1, {"tipo": "xis"}]}}, "jogos": {"peixes": {"nada": 1, "piaba": 4}, "rodadas": 9}, "horta": {"canteiros": [1, {"p": "xis"}]}, "comodos": {"lista": [1, {"sala": 4}], "atual": 9}, "musica": {"playlists": [1, {"uri": "http://x"}]},
		"sala": {"tam": "media", "itens": [], "guardados": []}, "moradores": []}
	casa.com_loja = false
	casa.abre(lixo)
	Vida.abre(lixo, casa, false)
	igual([Carteira.saldo, Carteira.nivel, int(Relogio.pendente.moedas), Horta.canteiros.size(), Jogos.peixes.size()], [0, 1, 0, 4, 0], "dados sem sentido viram zero, sem quebrar")
	igual([casa.comodos.size(), casa.comodo, Spotify.playlists.size()], [2, 1, 0], "cômodos e playlists estranhos são arrumados")
	ok(Missoes.hoje().tarefas.size() == 3, "e o dia tem tarefas")
	Spotify.playlists = []
