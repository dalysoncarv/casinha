class_name PainelMoradores
extends Painel
## Criador de personagem: quem mora na casinha e como cada um é.

const MAX := 8
const ABAS := ["Corpo", "Cabelo", "Rosto", "Roupa", "Extras"]
const CABECA := Rect2(16, 17, 32, 32)
const CHAPEU := Rect2(14, 8, 36, 35)
const COSTAS := Rect2(14, 25, 36, 35)
const PESCOCO := Rect2(18, 29, 28, 28)
const TRONCO := Rect2(17, 36, 30, 25)
const INTEIRO := Rect2(9, 7, 46, 54)

var qual := 0
var aba := 0
var _fila_gente: HBoxContainer
var _grande: Retratinho
var _nome: LineEdit
var _tirar: Button
var _certeza := 0.0
var _por_fazer: Array[Callable] = []
var _danca := 0
var _prova := {}                   ## a ficha com o que está sendo provado; vazia = nada
var _pro_que := ""
var _barra_prova: VBoxContainer
var _corac: HBoxContainer
var _sujo := false


func _init() -> void:
	super("Moradores", "moradores")
	name = "PainelMoradores"
	_fila_gente = Tema.linha(4)
	fixo.add_child(_fila_gente)

	var palco := PanelContainer.new()
	palco.add_theme_stylebox_override("panel", Tema.caixa(Tema.ESCURO, 13, Tema.BORDA, 0, 8, 8))
	var l := Tema.linha(10)
	palco.add_child(l)
	_grande = Retratinho.new({}, INTEIRO)
	_grande.custom_minimum_size = Vector2(128, 146)
	l.add_child(_grande)
	var c := Tema.coluna(6)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	_nome = LineEdit.new()
	_nome.max_length = 18
	_nome.placeholder_text = "Nome"
	_nome.text_changed.connect(func(t: String) -> void: _muda("nome", t, false))
	_nome.text_submitted.connect(func(_t: String) -> void: _nome.release_focus())
	c.add_child(_nome)
	_corac = Tema.linha(0)
	c.add_child(_corac)
	var s := Tema.botao("Surpresa", "dado", "Destaque", "Sorteia um visual com o que você já tem")
	s.name = "Surpresa"
	s.pressed.connect(_surpresa)
	c.add_child(s)
	var v := Tema.botao("", "vira", "", "Ver de costas")
	v.pressed.connect(func() -> void:
		_grande.mostra(ficha_atual() if _prova.is_empty() else _prova, "", 1 - _grande.vista))
	var d := Tema.botao("", "tocar", "", "Ver em movimento")
	d.pressed.connect(func() -> void:
		_danca = (_danca + 1) % 5
		_grande.mostra(ficha_atual() if _prova.is_empty() else _prova, ["parado", "andar", "dancar", "forro", "acenar"][_danca]))
	_tirar = Tema.botao("", "lixo", "", "Tirar da casinha")
	_tirar.name = "Tirar"
	_tirar.pressed.connect(_tira)
	for b: Button in [v, d, _tirar]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.add_child(Tema.linha(5, [v, d, _tirar]))
	l.add_child(c)
	fixo.add_child(palco)
	_barra_prova = Tema.coluna(6)
	_barra_prova.visible = false
	fixo.add_child(_barra_prova)
	Acervo.mudou.connect(func() -> void: _sujo = true)
	Carteira.mudou.connect(func() -> void: _sujo = true)
	abas(ABAS, func(k: int) -> void:
		aba = k
		_mostra())


func _ficha() -> Dictionary:
	return casa.fichas[qual] if qual < casa.fichas.size() else {}


func abriu() -> void:
	qual = clampi(qual, 0, maxi(casa.fichas.size() - 1, 0))
	if casa.fichas.is_empty():
		casa.novo_morador(BonecoArte.sorteia(true))
	_gente()
	_troca_morador(qual)


func fechou() -> void:
	_por_fazer.clear()
	_larga_prova()
	_nome.release_focus()


func _process(dt: float) -> void:
	# as miniaturas nascem aos poucos, para o painel abrir sem engasgar
	var ini := Time.get_ticks_usec()
	while not _por_fazer.is_empty() and Time.get_ticks_usec() - ini < 5000:
		_por_fazer.pop_front().call()
	if _sujo and is_visible_in_tree():
		_sujo = false
		_marca()
	if _certeza > 0:
		_certeza -= dt
		if _certeza <= 0:
			_tirar.icon = Icones.tex("lixo")
			_tirar.theme_type_variation = ""


# ---------------------------------------------------------------- quem
func _gente() -> void:
	Tema.limpa(_fila_gente)
	for k in casa.fichas.size():
		var r := Retratinho.new(casa.fichas[k], CABECA)
		r.set_process(false)
		var c := Carta.new(r, "", Vector2(34, 36), casa.fichas[k].nome)
		c.name = "morador_%d" % k
		c.toggle_mode = true
		c.set_pressed_no_signal(k == qual)
		c.clicou.connect(func() -> void:
			Som.faz("clique")
			_troca_morador(k)
			_gente())
		_fila_gente.add_child(c)
	if casa.fichas.size() < MAX:
		var b := Tema.botao("", "mais", "", "Novo morador")
		b.name = "Novo"
		b.custom_minimum_size = Vector2(34, 36)
		b.pressed.connect(func() -> void:
			var f := BonecoArte.sorteia(true)
			f["nome"] = _nome_livre()
			qual = casa.novo_morador(f)
			_gente()
			_troca_morador(qual))
		_fila_gente.add_child(b)


func _nome_livre() -> String:
	var usados := casa.fichas.map(func(f: Dictionary) -> String: return f.nome)
	var nomes := ["Bia", "Caju", "Dora", "Zeca", "Nina", "Tito", "Juju", "Beto", "Malu", "Chico", "Lua", "Rafa", "Sol", "Davi", "Flor", "Noel"].filter(func(n: String) -> bool: return not usados.has(n))
	return nomes.pick_random() if not nomes.is_empty() else "Morador"


func _troca_morador(k: int) -> void:
	_larga_prova()
	qual = k
	Tema.limpa(_corac)
	_corac.add_child(Pecas.coracoes(Missoes.pedidos.coracoes(_ficha().get("id", "")), 10, 12))
	_corac.tooltip_text = "Amizade: atenda os pedidos em Missões"
	_nome.text = _ficha().nome
	_grande.mostra(_ficha())
	if qual < casa.bonecos.size():
		casa.bonecos[qual].chama()
	_mostra()


func _tira() -> void:
	if casa.fichas.size() <= 1:
		recado.emit("A casinha precisa de pelo menos um morador.")
		Som.faz("nao")
		return
	if _certeza <= 0:
		_certeza = 4.0
		_tirar.icon = Icones.tex("certo")
		_tirar.theme_type_variation = "Destaque"
		recado.emit("Clique de novo para %s ir embora." % _ficha().nome)
		return
	_certeza = 0.001
	Som.faz("guardar")
	casa.tira_morador(qual)
	qual = mini(qual, casa.fichas.size() - 1)
	_gente()
	_troca_morador(qual)


func _surpresa() -> void:
	_larga_prova()
	var f := BonecoArte.sorteia(true)
	f["nome"] = _ficha().nome
	Som.faz("pronto")
	casa.veste(qual, f)
	_grande.mostra(_ficha())
	_gente()
	_mostra()


# ---------------------------------------------------------------- como
func _muda(k: String, v: Variant, refaz := true) -> void:
	_larga_prova()
	var f := _ficha().duplicate()
	if k == "nome" and str(v).strip_edges() == "":
		return
	f[k] = v
	casa.veste(qual, f)
	if refaz:
		_grande.mostra(_ficha())
		if k != "nome":
			_atualiza_cabeca()


func _atualiza_cabeca() -> void:
	var c := _fila_gente.get_node_or_null("morador_%d" % qual)
	if c:
		for r in c.find_children("*", "Retratinho", true, false):
			(r as Retratinho).mostra(_ficha())


func _mostra() -> void:
	_por_fazer.clear()
	Tema.limpa(miolo)
	rolo.scroll_vertical = 0
	match aba:
		0:
			_botoes("Tamanho do corpo", "corpo", ["Magro", "Médio", "Cheinho"])
			_botoes("Altura", "altura", ["Baixa", "Média", "Alta"])
			_cores("Cor da pele", "pele", Dados.PELES)
		1:
			_cores("Cor do cabelo", "cor_cabelo", Dados.CABELOS)
			_opcoes("Cabelo", "cabelo", CABECA)
		2:
			_opcoes("Olhos", "olhos", CABECA)
			_cores("Cor dos olhos", "cor_olhos", Dados.OLHOS)
			_opcoes("Boca", "boca", CABECA)
			_opcoes("Detalhe", "rosto", CABECA)
			_opcoes("Barba", "barba", CABECA)
		3:
			_opcoes("Em cima", "roupa", TRONCO)
			_cores("Cor principal", "cor_roupa", Dados.PALETA)
			_cores("Cor do detalhe", "cor_detalhe", Dados.PALETA)
			_opcoes("Embaixo", "baixo", TRONCO)
			_cores("Cor", "cor_baixo", Dados.PALETA)
			_opcoes("Nos pés", "sapato", TRONCO)
			_cores("Cor", "cor_sapato", Dados.PALETA)
		4:
			_opcoes("Na cabeça", "chapeu", CHAPEU)
			_cores("Cor", "cor_chapeu", Dados.PALETA)
			_opcoes("Óculos", "oculos", CABECA)
			_opcoes("No pescoço", "pescoco", PESCOCO)
			_cores("Cor dos óculos e do pescoço", "cor_acess", Dados.PALETA)
			_opcoes("Nas costas", "costas", COSTAS)
			_cores("Cor", "cor_costas", Dados.PALETA)


func _botoes(titulo: String, k: String, nomes: Array) -> void:
	miolo.add_child(Tema.secao(titulo))
	var l := Tema.linha(6)
	var g := ButtonGroup.new()
	for i in nomes.size():
		var b := Tema.botao(nomes[i])
		b.name = "%s_%d" % [k, i]
		b.toggle_mode = true
		b.button_group = g
		b.set_pressed_no_signal(_ficha()[k] == i)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			Som.faz("clique")
			_muda(k, i))
		l.add_child(b)
	miolo.add_child(l)


func _cores(titulo: String, k: String, lista: Array[String]) -> void:
	miolo.add_child(Tema.secao(titulo))
	var p := Paleta.new(lista, _ficha()[k])
	p.name = k
	p.escolheu.connect(func(c: String) -> void:
		_muda(k, c)
		_refaz_minis())
	miolo.add_child(p)


func _opcoes(titulo: String, k: String, corte: Rect2) -> void:
	miolo.add_child(Tema.secao(titulo))
	var g := Tema.grade(4, 6)
	var grupo := ButtonGroup.new()
	for op: Array in Dados.boneco.catalogo[k]:
		var t := MiniRosto.new()
		t.k = k
		t.v = op[0]
		t.corte = corte
		var c := Carta.new(t, op[1], Vector2(71, 92))
		c.name = "%s_%s" % [k, op[0]]
		c.toggle_mode = true
		c.button_group = grupo
		c.set_pressed_no_signal(_ficha()[k] == op[0])
		var ch: String = k + ":" + op[0]
		if Precos.VISUAL.has(k) and not Acervo.tem(ch):
			c.do_item(ch)
		c.clicou.connect(func() -> void:
			Som.faz("clique")
			if Precos.VISUAL.has(k) and not Acervo.tem(ch):
				_experimenta(ch)
				return
			_muda(k, op[0])
			_refaz_minis())
		g.add_child(c)
		_por_fazer.append(t.desenha.bind(self))
	miolo.add_child(g)


## a escolha mudou: as miniaturas acompanham, começando pelas que estão na tela
func _refaz_minis() -> void:
	_por_fazer.clear()
	var vis := rolo.get_global_rect()
	var depois: Array[Callable] = []
	for t in miolo.find_children("*", "MiniRosto", true, false):
		(_por_fazer if vis.intersects(t.get_global_rect()) else depois).append(t.desenha.bind(self))
	_por_fazer.append_array(depois)


func ficha_atual() -> Dictionary:
	return _ficha()


# ---------------------------------------------------------------- provar antes de comprar
## veste só no retrato grande. o morador da sala não muda até comprar
func _experimenta(chave: String) -> void:
	_pro_que = chave
	_prova = _ficha().duplicate()
	_prova[chave.get_slice(":", 0)] = chave.get_slice(":", 1)
	_grande.mostra(_prova, "", 1 if chave.begins_with("costas:") else 0)
	_mostra_prova()


func _mostra_prova() -> void:
	Tema.limpa(_barra_prova)
	_barra_prova.visible = _pro_que != ""
	if _pro_que == "":
		return
	var p := Acervo.preco(_pro_que)
	var l := Tema.linha(6, [Tema.texto("Provando: " + Precos.nome(_pro_que), 13, Tema.CREME)])
	if p >= 0:
		var b := Pecas.botao_preco("Comprar", p, Carteira.pode(p))
		b.name = "ComprarProva"
		b.pressed.connect(_compra_prova)
		l.add_child(b)
	var x := Tema.botao("", "fechar", "Fino", "Tirar")
	x.name = "TirarProva"
	x.pressed.connect(func() -> void:
		_larga_prova()
		_marca_escolhidos())
	l.add_child(x)
	var cx := [l]
	var nao := Acervo.impede(_pro_que)
	if nao != "":
		cx.append(Tema.rotulo(nao if p >= 0 else "Não se compra. " + nao, 12, Tema.ROSA if p >= 0 else Tema.FRACO))
	_barra_prova.add_child(Pecas.caixa(cx, Color("4a3866"), 11, 9))


func _compra_prova() -> void:
	var ch := _pro_que
	if not Acervo.compra(ch):
		Som.faz("nao")
		return
	Som.faz("compra")
	_muda(ch.get_slice(":", 0), ch.get_slice(":", 1))
	_marca()
	_refaz_minis()


func _larga_prova() -> void:
	if _pro_que == "":
		return
	_pro_que = ""
	_prova = {}
	_barra_prova.visible = false
	if not _ficha().is_empty():
		_grande.mostra(_ficha(), "", 0)


## as etiquetas acompanham o que foi comprado e o saldo
func _marca() -> void:
	for c: Carta in miolo.find_children("*", "Carta", true, false):
		if c.chave != "" and c.selo:
			if Acervo.tem(c.chave):
				c.selo.queue_free()
				c.selo = null
				c.chave = ""
			else:
				c.selo.do_item(c.chave)
	if _pro_que != "":
		_mostra_prova()


func _marca_escolhidos() -> void:
	for c: Carta in miolo.find_children("*", "Carta", true, false):
		var n := String(c.name)
		for k: String in Precos.VISUAL:
			if n.begins_with(k + "_"):
				c.set_pressed_no_signal(n == "%s_%s" % [k, _ficha()[k]])
