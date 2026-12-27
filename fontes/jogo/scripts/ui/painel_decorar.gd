class_name PainelDecorar
extends Painel
## Catálogo de móveis, piso, parede, tamanho da sala, casinhas prontas e a caixa de guardados.

const CATS := [["sala", "Sala"], ["quarto", "Quarto"], ["cozinha", "Cozinha"], ["escritório", "Escritório"], ["música", "Música"], ["diversão", "Diversão"], ["miudezas", "Miudezas"], ["plantas", "Plantas"], ["jardim", "Jardim"], ["tapetes", "Tapetes"], ["festas", "Festas"], ["parede", "Parede"]]
signal ver_item(chave: String)      ## abrir a loja neste item

const TAMANHOS := [["pequena", "Pequena"], ["media", "Média"], ["grande", "Grande"]]

var aba := 0
var cat := "sala"
var _abas: Array[Button]
var _chips: HFlowContainer
var _desfaz: Button
var _refaz: Button
var _sujo := false
var _certeza := ""                 ## o que está esperando o segundo clique


func _init() -> void:
	super("Decorar", "decorar")
	name = "PainelDecorar"
	_desfaz = Tema.botao("", "desfazer", "Fino", "Desfazer (Ctrl+Z)")
	_desfaz.pressed.connect(func() -> void: casa.volta())
	_refaz = Tema.botao("", "refazer", "Fino", "Refazer (Ctrl+Y)")
	_refaz.pressed.connect(func() -> void: casa.volta(true))
	no_topo(_desfaz)
	no_topo(_refaz)
	_abas = abas(["Móveis", "Piso", "Parede", "Sala", "Caixa"], _vai)
	_chips = HFlowContainer.new()
	_chips.add_theme_constant_override("h_separation", 5)
	_chips.add_theme_constant_override("v_separation", 5)
	fixo.add_child(_chips)
	var g := ButtonGroup.new()
	for c: Array in CATS:
		var b := Tema.botao(c[1], "", "Etiqueta")
		b.toggle_mode = true
		b.button_group = g
		b.set_pressed_no_signal(c[0] == cat)
		b.pressed.connect(func() -> void:
			Som.faz("clique")
			cat = c[0]
			_mostra())
		_chips.add_child(b)


	Carteira.mudou.connect(func() -> void: _sujo = true)
	Acervo.mudou.connect(func() -> void: _sujo = true)


func abriu() -> void:
	_certeza = ""
	_mostra(false)
	atualiza()


func fechou() -> void:
	_certeza = ""


func _process(_dt: float) -> void:
	if _sujo and is_visible_in_tree():
		_sujo = false
		for c: Carta in miolo.find_children("*", "Carta", true, false):
			if c.selo and c.chave != "":
				_etiqueta(c)


## na caixa: é só colocar. senão, o preço (paga na hora de colocar na sala)
func _etiqueta(c: Carta) -> void:
	var t := c.chave.trim_prefix("movel:")
	var n := casa.planta.guardados.filter(func(g: Dictionary) -> bool: return g.t == t).size() if c.chave.begins_with("movel:") else 0
	if n > 0:
		c.selo.poe("%d" % n, "guardar", Tema.MENTA, Color(Tema.MENTA, 0.5))
	else:
		c.selo.do_item(c.chave)


## algo mudou na sala (desfazer, guardar, trocar piso...)
func atualiza() -> void:
	if casa == null or not is_inside_tree():
		return
	_desfaz.disabled = not casa.planta.pode_desfazer()
	_refaz.disabled = not casa.planta.pode_refazer()
	var n := casa.planta.guardados.size()
	_abas[4].text = "Caixa" if n == 0 else "Caixa %d" % n
	if aba != 0 or miolo.get_child_count() == 0:
		_mostra(false)
	else:
		_sujo = true


func _vai(k: int) -> void:
	aba = k
	_certeza = ""
	_mostra()


func _mostra(do_comeco := true) -> void:
	Tema.limpa(miolo)
	_chips.visible = aba == 0
	if do_comeco:
		rolo.scroll_vertical = 0
	match aba:
		0: _moveis()
		1: _casca("piso", "pisos", casa.planta.piso, casa.planta.cor_piso)
		2: _casca("parede", "paredes", casa.planta.parede, casa.planta.cor_parede)
		3: _sala()
		4: _caixa()


func _moveis() -> void:
	var g := Tema.grade(3)
	for t: String in Dados.ordem:
		if Dados.tipo(t).cat == cat:
			g.add_child(_peca(t, ""))
	miolo.add_child(g)


func _peca(t: String, c: String, quantos := 0) -> Carta:
	var nome: String = Dados.tipo(t).nome
	var k := Carta.new(Mini.new(t, c), nome if quantos < 2 else "%d × %s" % [quantos, nome], Vector2(98, 92), nome + "\nClique ou arraste para a sala")
	k.arrastavel = true
	k.name = "peca_" + t
	if quantos == 0:
		k.chave = "movel:" + t
		k.marca(Selo.new())
		_etiqueta(k)
		if Precos.de(k.chave) < 0 and Acervo.quantos(t) == 0:
			k.tooltip_text = "%s\n%s" % [nome, Acervo.de_onde_vem(k.chave)]
	var da_caixa := quantos > 0
	k.clicou.connect(func() -> void: _pega(t, c, da_caixa))
	k.arrasta.connect(func(etapa: int, onde: Vector2) -> void:
		if etapa == 0:
			_pega(t, c, da_caixa)
		elif etapa == 1:
			casa.move_mao(casa.arte(onde))
		elif get_global_rect().has_point(onde):
			casa.larga(false)
		else:
			casa.larga(true))
	return k


func _pega(t: String, c: String, da_caixa: bool) -> void:
	if Dados.tipo(t).has("parede") and casa.planta.parede == "nenhuma":
		recado.emit("Esta peça vai na parede, e a sala está sem paredes agora.")
		Som.faz("nao")
		return
	# dá para experimentar qualquer peça na sala; só não dá para soltar sem poder pagar
	if not da_caixa and not casa.planta.tem_na_caixa(t):
		var nao := Acervo.impede("movel:" + t)
		if Acervo.preco("movel:" + t) < 0:
			recado.emit("%s não se compra: %s." % [Dados.tipo(t).nome, nao.to_lower()])
			Som.faz("nao")
			return
		if nao != "":
			recado.emit("%s Dá para ver como fica, mas não para deixar." % nao)
	casa.pega_novo(t, c, da_caixa)


func _casca(campo: String, lista: String, atual: String, cor_atual: String) -> void:
	var info := Dados.info_casca(lista, atual)
	if info.cor != "":
		miolo.add_child(Tema.secao("Cor"))
		var p := Paleta.new(Dados.PALETA, cor_atual)
		p.escolheu.connect(func(c: String) -> void: casa.troca_casca(campo, atual, c, true))
		miolo.add_child(p)
		miolo.add_child(Tema.secao("Tipo"))
	var g := Tema.grade(3)
	for i: Dictionary in Dados.casca[lista]:
		var des: Control
		if i.id == "nenhuma":
			var t := TextureRect.new()
			t.texture = Icones.tex("petalas")
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			t.modulate = Tema.MENTA
			des = t
		else:
			des = Mini.new("", cor_atual if i.id == atual else String(i.cor).trim_prefix("#"), campo + "_" + i.id)
		var c := Carta.new(des, "Sem parede" if i.id == "nenhuma" else String(i.nome), Vector2(98, 84), i.nome)
		c.name = campo + "_" + i.id
		c.toggle_mode = true
		c.set_pressed_no_signal(i.id == atual)
		var ch: String = campo + ":" + i.id
		if not Acervo.tem(ch):
			c.do_item(ch)
		c.clicou.connect(func() -> void:
			if i.id == atual:
				return
			if Acervo.tem(ch):
				Som.faz("tinta")
				casa.troca_casca(campo, i.id, String(i.cor).trim_prefix("#"))
			else:
				ver_item.emit(ch))
		g.add_child(c)
	miolo.add_child(g)


func _sala() -> void:
	miolo.add_child(Tema.secao("Cômodos"))
	var lc := Tema.grade(2, 6)
	for k in casa.comodos.size():
		var b := Tema.botao(casa.comodos[k].nome, "casa")
		b.name = "comodo_%d" % k
		b.toggle_mode = true
		b.set_pressed_no_signal(k == casa.comodo)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.pressed.connect(func() -> void:
			casa.vai_ao_comodo(k)
			_mostra(false))
		lc.add_child(b)
	miolo.add_child(lc)
	var nome := LineEdit.new()
	nome.name = "NomeComodo"
	nome.text = casa.comodos[casa.comodo].nome
	nome.max_length = 18
	nome.placeholder_text = "Nome deste cômodo"
	nome.text_submitted.connect(func(_t: String) -> void: nome.release_focus())
	nome.focus_exited.connect(func() -> void: casa.renomeia_comodo(casa.comodo, nome.text))
	miolo.add_child(nome)
	var falta := Acervo.comodos()
	if falta <= Precos.COMODOS.size():
		var b := Pecas.botao_preco("Mais um cômodo", Acervo.preco("comodo:%d" % falta), Carteira.pode(Acervo.preco("comodo:%d" % falta)), "")
		b.name = "NovoComodo"
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void: ver_item.emit("comodo:%d" % falta))
		b.disabled = false
		miolo.add_child(b)
	miolo.add_child(Tema.secao("Tamanho"))
	var l := Tema.linha(6)
	for t: Array in TAMANHOS:
		var b := Tema.botao(t[1], "", "")
		b.name = "tam_" + t[0]
		b.toggle_mode = true
		b.set_pressed_no_signal(casa.planta.tam == t[0])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			Som.faz("clique")
			var foi := casa.troca_tamanho(t[0])
			if foi > 0:
				recado.emit("%d %s não coube e foi para a caixa." % [foi, "peça" if foi == 1 else "peças"] if foi == 1 else "%d peças não couberam e foram para a caixa." % foi)
			_mostra(false))
		l.add_child(b)
	miolo.add_child(l)
	miolo.add_child(Tema.secao("Casinhas prontas"))
	var g := Tema.grade(2)
	for m: Dictionary in Modelos.LISTA:
		var img := TextureRect.new()
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if ResourceLoader.exists("res://arte/modelo_%s.png" % m.id):
			img.texture = load("res://arte/modelo_%s.png" % m.id)
		var c := Carta.new(img, m.nome, Vector2(151, 106))
		c.name = "modelo_" + m.id
		c.toggle_mode = true
		c.set_pressed_no_signal(_certeza == m.id)
		var f := casa.falta_no_modelo(m)
		if not f.chaves.is_empty():
			c.marca(Selo.new(Carteira.formata(f.preco), "fuxico", Tema.CREME if Carteira.pode(f.preco) else Tema.FRACO))
		c.clicou.connect(func() -> void:
			if f.chaves.is_empty():
				_monta(m)
			else:
				Som.faz("clique")
				_certeza = "" if _certeza == m.id else m.id
				_mostra(false))
		g.add_child(c)
	miolo.add_child(g)
	if _certeza != "":
		var m := Modelos.acha(_certeza)
		var f := casa.falta_no_modelo(m)
		var compra := Pecas.botao_preco("Comprar o que falta", f.preco, Carteira.pode(f.preco))
		compra.name = "ComprarModelo"
		compra.pressed.connect(func() -> void:
			if Acervo.compra_pacote(f.chaves, m.nome):
				Som.faz("compra")
				casa.acerta()
				_monta(m))
		var so := Tema.botao("Montar só com o que eu tenho", "decorar")
		so.name = "MontarModelo"
		so.pressed.connect(func() -> void: _monta(m))
		miolo.add_child(Pecas.caixa([Tema.texto("Para %s faltam %d %s. O pacote sai com 15%% de desconto. O que está na sala agora vai para a caixa." % [m.nome, f.chaves.size(), "item" if f.chaves.size() == 1 else "itens"], 13, Tema.CREME), compra, so]))
	if not casa.planta.itens.is_empty():
		var b := Tema.botao("Guardar tudo na caixa", "guardar", "")
		b.pressed.connect(func() -> void:
			casa.esvazia()
			recado.emit("Tudo guardado na caixa."))
		miolo.add_child(b)


func _monta(m: Dictionary) -> void:
	_certeza = ""
	casa.troca_modelo(m)
	recado.emit("Sala trocada. Se não gostou, é só desfazer.")
	_mostra(false)


func _caixa() -> void:
	if casa.planta.guardados.is_empty():
		miolo.add_child(Tema.texto("A caixa está vazia. O que você guardar da sala aparece aqui, com a cor que tinha, para usar de novo."))
		return
	miolo.add_child(Tema.texto("Clique ou arraste para colocar de volta na sala.", 13))
	var conta := {}
	for x: Dictionary in casa.planta.guardados:
		var ch: String = x.t + "|" + x.c
		conta[ch] = conta.get(ch, 0) + 1
	var g := Tema.grade(3)
	for ch: String in conta:
		g.add_child(_peca(ch.get_slice("|", 0), ch.get_slice("|", 1), conta[ch]))
	miolo.add_child(g)
	var chaves := casa.planta.guardados.map(func(x: Dictionary) -> String: return "movel:" + x.t)
	var vale := Acervo.valor_lote(chaves)
	var quantas := chaves.filter(func(ch: String) -> bool: return Acervo.valor_venda(ch) >= 0).size()
	if quantas == 0:
		return
	if _certeza != "vender":
		var b := Tema.botao("Vender tudo da caixa", "loja", "Fino")
		b.name = "VenderCaixa"
		b.pressed.connect(func() -> void:
			Som.faz("clique")
			_certeza = "vender"
			_mostra(false))
		miolo.add_child(b)
		return
	var sim := Pecas.botao_preco("Vender por", vale, true)
	sim.name = "VenderMesmo"
	sim.pressed.connect(func() -> void:
		_certeza = ""
		Som.faz("venda")
		for x: Dictionary in casa.planta.guardados.duplicate():
			Acervo.vende("movel:" + x.t)
		casa.acerta()
		_mostra(false))
	var nao := Tema.botao("Deixa como está", "", "Fino")
	nao.pressed.connect(func() -> void:
		_certeza = ""
		_mostra(false))
	miolo.add_child(Pecas.caixa([Tema.texto("Vender %d %s da caixa? As que são prêmio continuam com você." % [quantas, "peça" if quantas == 1 else "peças"], 13, Tema.CREME), Tema.linha(8, [sim, nao])]))


## abre a lista na categoria de um móvel
func vai_para(t: String) -> void:
	aba = 0
	cat = Dados.tipo(t).cat
	acende(_abas, 0)
	acende(_chips.get_children(), CATS.map(func(c: Array) -> String: return c[0]).find(cat))
	_mostra()
