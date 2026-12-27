class_name PainelLoja
extends Painel
## A loja: vitrine do dia, móveis, roupas (provar é de graça), a casa e o que dá para vender.

signal colocar(tipo: String)       ## pôr na sala uma peça que está na caixa

const ABAS := ["Vitrine", "Móveis", "Visual", "Casa", "Vender"]
const CORTES := {"cabelo": PainelMoradores.CABECA, "chapeu": PainelMoradores.CHAPEU, "oculos": PainelMoradores.CABECA, "roupa": PainelMoradores.TRONCO, "baixo": PainelMoradores.TRONCO, "sapato": PainelMoradores.TRONCO, "pescoco": PainelMoradores.PESCOCO, "costas": PainelMoradores.COSTAS}

var aba := 0
var cat := "sala"
var grupo := "cabelo"
var chave := ""                    ## o que está escolhido
var quem := 0                      ## morador que prova as roupas
var _abas: Array[Button]
var _chips: HFlowContainer
var _por_fazer: Array[Callable] = []
var _resta: Label
var _sujo := false
var _provando := false             ## piso ou parede aparecendo na sala só para ver


func _init() -> void:
	super("Loja", "loja")
	name = "PainelLoja"
	_abas = abas(ABAS, _vai)
	_chips = HFlowContainer.new()
	_chips.add_theme_constant_override("h_separation", 5)
	_chips.add_theme_constant_override("v_separation", 5)
	fixo.add_child(_chips)
	Acervo.mudou.connect(func() -> void: _sujo = true)
	Carteira.mudou.connect(func() -> void: _sujo = true)


func abriu() -> void:
	quem = clampi(quem, 0, maxi(casa.fichas.size() - 1, 0))
	_mostra()


func fechou() -> void:
	_por_fazer.clear()
	chave = ""
	_tira_prova()


func ficha_atual() -> Dictionary:
	return casa.fichas[quem] if quem < casa.fichas.size() else BonecoArte.PADRAO


## vai direto para um item (pedido de um morador, sonho...)
func mostra_item(c: String) -> void:
	var a := c.get_slice(":", 0)
	if a == "movel":
		aba = 1
		cat = Dados.tipo(c.get_slice(":", 1)).cat
	elif Precos.VISUAL.has(a):
		aba = 2
		grupo = a
	else:
		aba = 3
	acende(_abas, aba)
	_mostra()
	_escolhe(c)
	await get_tree().process_frame
	await get_tree().process_frame
	for k: Carta in _cartas():
		if k.chave == c:
			rolo.ensure_control_visible(k)


func _process(dt: float) -> void:
	var ini := Time.get_ticks_usec()
	while not _por_fazer.is_empty() and Time.get_ticks_usec() - ini < 5000:
		_por_fazer.pop_front().call()
	if _sujo and is_visible_in_tree():
		_sujo = false
		_remarca()
	if _resta and is_instance_valid(_resta) and is_visible_in_tree():
		_resta.text = "Trocam em " + Relogio.fala(Relogio.resta_do_dia())


# ---------------------------------------------------------------- abas
func _vai(k: int) -> void:
	aba = k
	chave = ""
	_mostra()


func _mostra(do_comeco := true) -> void:
	_por_fazer.clear()
	_tira_prova()
	Tema.limpa(miolo)
	Tema.limpa(_chips)
	_resta = null
	if do_comeco:
		rolo.scroll_vertical = 0
	match aba:
		0: _vitrine()
		1: _moveis()
		2: _visual()
		3: _da_casa()
		4: _vender()
	_chips.visible = _chips.get_child_count() > 0
	_detalhe()


func _chip(nome: String, ligado: bool, g: ButtonGroup, faz: Callable) -> void:
	var b := Tema.botao(nome, "", "Etiqueta")
	b.toggle_mode = true
	b.button_group = g
	b.set_pressed_no_signal(ligado)
	b.pressed.connect(func() -> void:
		Som.faz("clique")
		faz.call()
		chave = ""
		_mostra())
	_chips.add_child(b)


## o desenho de um item, para o cartão ou para o quadro grande
func _desenho(c: String, grande := false) -> Control:
	var a := c.get_slice(":", 0)
	var b := c.get_slice(":", 1)
	if a == "movel":
		return Mini.new(b, "")
	if Precos.VISUAL.has(a):
		if grande:
			var f := ficha_atual().duplicate()
			f[a] = b
			var r := Retratinho.new({}, PainelMoradores.INTEIRO)
			r.mostra(f, "", 1 if a == "costas" else 0)
			return r
		var t := MiniRosto.new()
		t.k = a
		t.v = b
		t.corte = CORTES[a]
		_por_fazer.append(t.desenha.bind(self))
		return t
	if Precos.CASCA.has(a) and b != "nenhuma":
		return Mini.new("", String(Dados.info_casca(a + "s", b).cor).trim_prefix("#"), a + "_" + b)
	var i := TextureRect.new()
	i.texture = Icones.tex("casa" if a == "comodo" else ("petalas" if b == "nenhuma" else Precos.MELHORIAS.get(b, {"icone": "presente"}).icone))
	i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	i.modulate = Tema.PESSEGO
	return i


func _curto(c: String) -> String:
	return Precos.nome(c).trim_prefix("Piso: ").trim_prefix("Parede: ")


func _cartao(c: String, tam := Vector2(98, 96), vezes := 1) -> Carta:
	var n := _curto(c)
	var k := Carta.new(_desenho(c), n if vezes < 2 else "%d × %s" % [vezes, n], tam, "%s\n%s" % [Precos.nome(c), Precos.RARIDADES[Precos.raridade(c)][0]])
	k.name = "item_" + c.replace(":", "_")
	k.do_item(c)
	k.toggle_mode = true
	k.set_pressed_no_signal(c == chave)
	k.clicou.connect(func() -> void:
		Som.faz("clique")
		_escolhe("" if chave == c else c))
	return k


func _cartas() -> Array:
	return miolo.find_children("*", "Carta", true, false)


func _escolhe(c: String) -> void:
	chave = c
	for k: Carta in _cartas():
		k.set_pressed_no_signal(k.chave == c and c != "")
	_tira_prova()
	var a := c.get_slice(":", 0)
	if Precos.CASCA.has(a):
		var b := c.get_slice(":", 1)
		_provando = true
		casa.prova_casca(a, b, String(Dados.info_casca(a + "s", b).cor).trim_prefix("#"))
	_detalhe()


func _tira_prova() -> void:
	if _provando and casa:
		_provando = false
		casa.refaz_casca()


## só os preços e o quadro de baixo, sem refazer a lista
func _remarca() -> void:
	if aba == 4:
		_mostra(false)
		return
	for k: Carta in _cartas():
		if k.chave != "":
			k.selo.do_item(k.chave)
	if aba in [0, 3]:
		var onde := rolo.scroll_vertical
		_mostra(false)
		rolo.set_deferred("scroll_vertical", onde)
	else:
		_detalhe()


# ---------------------------------------------------------------- vitrine
func _vitrine() -> void:
	if Acervo.sonho != "":
		miolo.add_child(Tema.secao("Seu sonho"))
		var p := Acervo.preco(Acervo.sonho)
		var d := _desenho(Acervo.sonho)
		d.custom_minimum_size = Vector2(56, 52)
		var falta := maxi(p - Carteira.saldo, 0)
		var c := Tema.coluna(4, [Tema.rotulo(_curto(Acervo.sonho), 14, Tema.CREME, true), Andamento.new(float(Carteira.saldo) / maxi(p, 1), Tema.MENTA if falta == 0 else Tema.PESSEGO, 8), Tema.rotulo("Já dá para levar!" if falta == 0 else "Faltam %s fuxicos" % Carteira.formata(falta), 12, Tema.MENTA if falta == 0 else Tema.FRACO)])
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var b := Tema.botao("Ver", "", "")
		b.pressed.connect(mostra_item.bind(Acervo.sonho))
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		miolo.add_child(Pecas.caixa([Tema.linha(10, [d, c, b])]))
	miolo.add_child(Tema.secao("Achados de hoje  ·  25% de desconto"))
	var g := Tema.grade(2)
	for c: String in Acervo.vitrine.itens:
		g.add_child(_cartao(c, Vector2(151, 112)))
	miolo.add_child(g)
	_resta = Tema.rotulo("", 12, Tema.FRACO)
	miolo.add_child(_resta)
	var f := Missoes.festa()
	if not f.is_empty():
		miolo.add_child(HSeparator.new())
		miolo.add_child(Tema.secao("%s  ·  %d%% de desconto" % [f.nome, int(Festas.DESCONTO * 100)]))
		var h := Tema.grade(3)
		for c: String in f.itens:
			h.add_child(_cartao(c))
		miolo.add_child(h)
		var dias: int = f.fim - Relogio.dia()
		miolo.add_child(Tema.rotulo("Último dia!" if dias == 0 else ("Mais %d %s" % [dias, "dia" if dias == 1 else "dias"]), 12, Tema.FRACO))


# ---------------------------------------------------------------- móveis e visual
func _moveis() -> void:
	var g := ButtonGroup.new()
	for c: Array in PainelDecorar.CATS:
		_chip(c[1], c[0] == cat, g, func() -> void: cat = c[0])
	var l := Dados.ordem.filter(func(t: String) -> bool: return Dados.tipo(t).cat == cat)
	_lista(l.map(func(t: String) -> String: return "movel:" + t), 3, Vector2(98, 96))


func _visual() -> void:
	var g := ButtonGroup.new()
	for k: String in Precos.GRUPOS:
		_chip(Precos.GRUPOS[k], k == grupo, g, func() -> void: grupo = k)
	var l := []
	for op: Array in Dados.boneco.catalogo[grupo]:
		if Precos.de("%s:%s" % [grupo, op[0]]) != 0:
			l.append("%s:%s" % [grupo, op[0]])
	_lista(l, 4, Vector2(71, 98))


## do mais simples ao mais raro, com os prêmios no fim
func _lista(l: Array, colunas: int, tam: Vector2) -> void:
	l.sort_custom(func(a: String, b: String) -> bool:
		var pa := Precos.de(a) if Precos.de(a) >= 0 else 99999
		var pb := Precos.de(b) if Precos.de(b) >= 0 else 99999
		return pa < pb)
	var g := Tema.grade(colunas, 8 if colunas == 3 else 6)
	for c: String in l:
		g.add_child(_cartao(c, tam))
	miolo.add_child(g)


# ---------------------------------------------------------------- a casa
func _da_casa() -> void:
	miolo.add_child(Tema.secao("Melhorias"))
	for m: String in Precos.MELHORIAS:
		var x: Dictionary = Precos.MELHORIAS[m]
		var n := Acervo.degrau(m)
		var fim: bool = n >= x.precos.size()
		var nome := Tema.rotulo("%s  %d/%d" % [x.nome, n, x.precos.size()], 14, Tema.CREME, true)
		var agora: String = x.mede % x.valores[n]
		var tx := Tema.texto(x.texto, 12)
		var de := Tema.rotulo(agora if fim else "%s  →  %s" % [agora, x.mede % x.valores[n + 1]], 13, Tema.MENTA, true)
		var c := Tema.coluna(2, [nome, tx, de])
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var d: Control
		if fim:
			d = Pecas.icone("certo", 22, Tema.MENTA)
		else:
			var p := Acervo.preco("melhoria:" + m)
			var b := Pecas.botao_preco("", p, Carteira.pode(p))
			b.name = "melhoria_" + m
			b.pressed.connect(_compra.bind("melhoria:" + m))
			d = b
		miolo.add_child(Pecas.caixa([Tema.linha(10, [Pecas.icone(x.icone, 26), c, d])]))
	miolo.add_child(Tema.secao("Cômodos novos"))
	var g := Tema.grade(3)
	for k in Precos.COMODOS.size():
		g.add_child(_cartao("comodo:%d" % (k + 1), Vector2(98, 92)))
	miolo.add_child(g)
	for x: Array in [["piso", "pisos", "Pisos"], ["parede", "paredes", "Paredes"]]:
		miolo.add_child(Tema.secao(x[2]))
		_lista(Precos.CASCA[x[0]].keys().filter(func(i: String) -> bool: return Precos.de(x[0] + ":" + i) != 0).map(func(i: String) -> String: return x[0] + ":" + i), 3, Vector2(98, 88))


# ---------------------------------------------------------------- vender
func vendaveis() -> Dictionary:
	var r := {}
	for i: Dictionary in casa.planta.guardados:
		if Acervo.valor_venda("movel:" + i.t) >= 0:
			r["movel:" + i.t] = int(r.get("movel:" + i.t, 0)) + 1
	for c: String in Acervo.itens:
		if (Precos.VISUAL.has(c.get_slice(":", 0)) or Precos.CASCA.has(c.get_slice(":", 0))) and Acervo.valor_venda(c) >= 0 and not casa.em_uso(c):
			r[c] = 1
	return r


func _vender() -> void:
	var l := vendaveis()
	miolo.add_child(Tema.texto("A loja paga metade do preço. Comprou sem querer? Até 15 minutos depois ela devolve tudo.", 13))
	if not l.has(chave):
		chave = ""
	if l.is_empty():
		miolo.add_child(Tema.texto("Nada para vender agora. Móveis precisam estar guardados na caixa; roupas, pisos e paredes não podem estar em uso.", 14, Tema.CREME))
		return
	for x: Array in [["Da caixa", func(c: String) -> bool: return c.begins_with("movel:"), 3, Vector2(98, 96)], ["Roupas e acessórios", func(c: String) -> bool: return Precos.VISUAL.has(c.get_slice(":", 0)), 4, Vector2(71, 98)], ["Pisos e paredes", func(c: String) -> bool: return Precos.CASCA.has(c.get_slice(":", 0)), 3, Vector2(98, 88)]]:
		var s := l.keys().filter(x[1])
		if s.is_empty():
			continue
		miolo.add_child(Tema.secao(x[0]))
		var g := Tema.grade(x[2], 8 if x[2] == 3 else 6)
		for c: String in s:
			var k := _cartao(c, x[3], l[c])
			k.selo.poe("+" + Carteira.formata(Acervo.valor_venda(c)), "fuxico", Tema.MENTA if Acervo.devolucao(c) else Tema.CREME)
			g.add_child(k)
		miolo.add_child(g)


# ---------------------------------------------------------------- o item escolhido
func _detalhe() -> void:
	Tema.limpa(pe)
	pe.visible = chave != ""
	if chave == "":
		return
	var a := chave.get_slice(":", 0)
	var b := chave.get_slice(":", 1)
	var movel := a == "movel"
	var visual := Precos.VISUAL.has(a)
	var c := Tema.coluna(5)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	var nome := Tema.texto(Precos.nome(chave), 15, Tema.CREME)
	nome.add_theme_font_override("font", Tema.fonte(700))
	c.add_child(nome)
	var sub := Tema.linha(6, [Tema.rotulo(Precos.RARIDADES[Precos.raridade(chave)][0], 12, Precos.cor(chave), true)])
	if movel and Acervo.quantos(b) > 0:
		sub.add_child(Tema.rotulo("você tem %d" % Acervo.quantos(b), 12, Tema.FRACO))
	c.add_child(sub)
	var p := Acervo.preco(chave)
	if aba == 4:
		var v := Pecas.botao_preco("Devolver" if Acervo.devolucao(chave) else "Vender", Acervo.valor_venda(chave), true)
		v.name = "Vender"
		v.pressed.connect(_vende)
		c.add_child(v)
	else:
		if visual and casa.fichas.size() > 1:
			var q := Tema.botao("Provar em %s" % ficha_atual().nome, "vira", "Etiqueta", "Trocar quem prova")
			q.name = "Quem"
			q.pressed.connect(func() -> void:
				Som.faz("clique")
				quem = (quem + 1) % casa.fichas.size()
				_detalhe()
				_refaz_minis())
			c.add_child(q)
		if p >= 0 and (movel or not Acervo.tem(chave)):
			if Acervo.desconto(chave) > 0:
				c.add_child(Tema.rotulo("De %s por %s" % [Carteira.formata(Precos.de(chave)), Carteira.formata(p)], 12, Tema.MENTA))
			var nao := Acervo.impede(chave)
			var k := Pecas.botao_preco("Comprar", p, nao == "")
			k.name = "Comprar"
			k.pressed.connect(_compra.bind(chave))
			var l := Tema.linha(5, [k])
			if nao != "":
				var s := Tema.botao("", "coracao_cheio" if Acervo.sonho == chave else "coracao", "", "Juntar para este: ele aparece na vitrine como seu sonho")
				s.name = "Sonho"
				s.pressed.connect(func() -> void:
					Som.faz("clique")
					Acervo.sonha("" if Acervo.sonho == chave else chave))
				l.add_child(s)
			c.add_child(l)
			if nao != "":
				c.add_child(Tema.texto(nao, 12, Tema.ROSA))
		elif p < 0:
			c.add_child(Tema.texto("Não se compra: %s." % Acervo.de_onde_vem(chave).to_lower().replace("prêmio do objetivo", "é o prêmio do objetivo").replace("presente do", "é o presente do"), 13))
		if Acervo.tem(chave):
			var usa := Tema.botao({"movel": "Colocar na sala", "comodo": "Ir para lá", "piso": "Usar nesta sala", "parede": "Usar nesta sala"}.get(a, "Vestir em " + str(ficha_atual().nome)), "", "Menta")
			usa.name = "Usar"
			usa.visible = casa.planta.tem_na_caixa(b) if movel else (casa.planta.get(a) != b if Precos.CASCA.has(a) else (ficha_atual()[a] != b if visual else casa.comodo != int(b)))
			usa.pressed.connect(_usa)
			c.add_child(usa)
	var d := _desenho(chave, true)
	d.custom_minimum_size = Vector2(116, 124)
	pe.add_child(Pecas.caixa([Tema.linha(12, [d, c])], Tema.ESCURO, 13, 10))


func _refaz_minis() -> void:
	_por_fazer.clear()
	for t in miolo.find_children("*", "MiniRosto", true, false):
		_por_fazer.append(t.desenha.bind(self))


func _compra(c: String) -> void:
	var nao := Acervo.impede(c)
	if nao != "" or not Acervo.compra(c):
		Som.faz("nao")
		recado.emit("%s: %s" % [Acervo.nome(c), nao])
		return
	Som.faz("compra")
	casa.acerta()
	if c.begins_with("movel:"):
		recado.emit("%s está na sua caixa. Coloque na sala quando quiser." % Precos.nome(c))
	elif c.begins_with("comodo:"):
		recado.emit("A casa cresceu! Os cômodos ficam ali em cima, do lado dos fuxicos.")
	elif c.begins_with("melhoria:"):
		recado.emit("%s melhorou." % Acervo.nome(c))


func _vende() -> void:
	var c := chave
	if not vendaveis().has(c):
		return
	var v := Acervo.vende(c)
	if v < 0:
		Som.faz("nao")
		return
	Som.faz("venda")
	casa.acerta()


func _usa() -> void:
	var a := chave.get_slice(":", 0)
	var b := chave.get_slice(":", 1)
	if a == "movel":
		colocar.emit(b)
	elif a == "comodo":
		casa.vai_ao_comodo(int(b))
		_detalhe()
	elif Precos.CASCA.has(a):
		_provando = false
		Som.faz("tinta")
		casa.troca_casca(a, b, String(Dados.info_casca(a + "s", b).cor).trim_prefix("#"))
		_detalhe()
	else:
		var f := ficha_atual().duplicate()
		f[a] = b
		Som.faz("pronto")
		casa.veste(quem, f)
		_detalhe()
