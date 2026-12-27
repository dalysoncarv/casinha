class_name PainelMissoes
extends Painel
## Tarefas do dia, pedidos dos moradores, objetivos de longo prazo e o extrato dos fuxicos.

signal ver_item(chave: String)

const ABAS := ["Hoje", "Pedidos", "Objetivos", "Extrato"]
const POR_QUE := {"presenca": "relogio", "musica": "musica", "offline": "lua", "tarefa": "missoes", "semana": "estrela", "festa": "presente", "objetivo": "estrela_cheia", "pedido": "balao", "jogo": "jogos", "horta": "planta", "nivel": "coracao_cheio", "venda": "loja", "presente": "presente"}

var aba := 0
var _abas: Array[Button]
var _sujo := false
var _resta: Label


func _init() -> void:
	super("Missões", "missoes")
	name = "PainelMissoes"
	_abas = abas(ABAS, func(k: int) -> void:
		aba = k
		_mostra())
	Missoes.mudou.connect(func() -> void: _sujo = true)
	Carteira.mudou.connect(func() -> void: _sujo = true)


func abriu() -> void:
	# abre onde tem algo esperando
	var r := Missoes.a_receber()
	if r.dia == 0 and [0, r.pedidos, r.objetivos, 0][aba] == 0:
		aba = 1 if r.pedidos > 0 else (2 if r.objetivos > 0 else 0)
		acende(_abas, aba)
	elif r.dia > 0:
		aba = 0
		acende(_abas, 0)
	_mostra()


func _process(_dt: float) -> void:
	if not is_visible_in_tree():
		return
	if _sujo:
		_mostra(false)
	if _resta and is_instance_valid(_resta):
		_resta.text = "Novas em " + Relogio.fala(Relogio.resta_do_dia())


func _mostra(do_comeco := true) -> void:
	_sujo = false
	_resta = null
	var onde := 0 if do_comeco else rolo.scroll_vertical
	Tema.limpa(miolo)
	var r := Missoes.a_receber()
	for k in 3:
		var n: int = [r.dia, r.pedidos, r.objetivos][k]
		_abas[k].text = ABAS[k] + (" %d" % n if n > 0 else "")
	match aba:
		0: _hoje()
		1: _pedidos()
		2: _objetivos()
		3: _extrato()
	rolo.set_deferred("scroll_vertical", onde)


# ---------------------------------------------------------------- linhas
## uma missão: desenho, texto, barrinha e o prêmio (ou o botão de receber)
func _linha(nome: String, icone: String, texto: String, feito: int, quanto: int, premio: int, pago: bool, receber: Callable, extra: Control = null) -> PanelContainer:
	var pronto := feito >= quanto and not pago
	var c := Tema.coluna(5, [Tema.texto(texto, 14, Tema.FRACO if pago else Tema.CREME)])
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	if not pago:
		c.add_child(Tema.linha(8, [Andamento.new(float(feito) / maxi(quanto, 1), Tema.MENTA if pronto else Tema.PESSEGO, 7), Tema.rotulo("%s/%s" % [Carteira.formata(mini(feito, quanto)), Carteira.formata(quanto)], 12, Tema.FRACO)]))
	var l := Tema.linha(10, [Pecas.icone(icone, 22, Tema.MENTA if pago else Tema.PESSEGO), c])
	if pago:
		l.add_child(Pecas.icone("certo", 20, Tema.MENTA))
	elif pronto:
		var b := Pecas.botao_preco("", premio, true, "Menta")
		b.name = "receber_" + nome
		b.tooltip_text = "Receber"
		b.pressed.connect(func() -> void:
			Som.faz("premio")
			receber.call())
		l.add_child(b)
	else:
		l.add_child(Selo.new(Carteira.formata(premio), "fuxico"))
		if extra:
			l.add_child(extra)
	return Pecas.caixa([l])


# ---------------------------------------------------------------- hoje
func _hoje() -> void:
	var h := Missoes.hoje()
	var faltam := Missoes.PRIMEIROS.filter(func(p: Array) -> bool: return not Missoes.primeiros.has(p[0]))
	if not faltam.is_empty():
		miolo.add_child(Tema.secao("Primeiros passos"))
		for p: Array in faltam:
			miolo.add_child(_linha("primeiro_" + p[0], p[4], p[2], int(Missoes.cont.get(p[0], 0)), p[1], p[3], false, func() -> void: Missoes.recebe_primeiro(p[0])))
	miolo.add_child(Tema.secao("Tarefas do dia"))
	for i: int in h.tarefas.size():
		var t := Missoes._tarefa(h.tarefas[i].id)
		var m := Missoes.meta(h, i)
		var troca: Button = null
		if not h.trocou and not h.tarefas[i].pago and m.x < m.y:
			troca = Tema.botao("", "aleatorio", "Fino", "Trocar por outra (uma vez por dia)")
			troca.name = "trocar_%d" % i
			troca.pressed.connect(func() -> void:
				Som.faz("girar")
				Missoes.troca_tarefa(i))
		miolo.add_child(_linha("tarefa_%d" % i, t[6], t[3] % t[4], m.x, m.y, Missoes.premio_tarefa(i), h.tarefas[i].pago, func() -> void: Missoes.recebe_tarefa(i), troca))
	_resta = Tema.rotulo("", 12, Tema.FRACO)
	miolo.add_child(_resta)
	# a cartela
	var selos := Tema.linha(5)
	for k in Missoes.CARTELA:
		selos.add_child(Pecas.icone("fuxico" if k < Missoes.selos else "vagalumes", 24, Tema.BORDA))
	miolo.add_child(Pecas.caixa([Tema.rotulo("Cartela da casinha  %d/%d" % [Missoes.selos, Missoes.CARTELA], 14, Tema.CREME, true), selos, Tema.texto("Fazer as três do dia dá mais %d fuxicos e um carimbo. Sete carimbos dão mais %d. Não precisa ser em dias seguidos." % [Missoes.escala(Missoes.BONUS_DIA), Missoes.escala(Missoes.PREMIO_CARTELA)], 12)]))
	# a semana
	var s := Missoes.tema_da_semana()
	miolo.add_child(Tema.secao(s[1] + "  ·  até domingo"))
	var e := mini(int(Missoes.semana.pagos), 2)
	var tudo := int(Missoes.semana.pagos) >= 3
	miolo.add_child(_linha("semana", s[4], "%s (etapa %d de 3)" % [s[2], e + 1], int(Missoes.semana.cont), s[3][e], Missoes.escala(Missoes.PREMIO_SEMANA[e]), tudo, func() -> void: Missoes.recebe_semana()))
	var f := Missoes.festa()
	if not f.is_empty():
		miolo.add_child(Tema.secao(f.nome))
		var pago: bool = Missoes.festas.get(f.chave, {}).get("pago", false)
		miolo.add_child(_linha("festa", "presente", "Receba %d prêmios de tarefas, pedidos ou da semana. Vem junto: %s." % [f.meta, Precos.nome(f.premio)], Missoes.feitas_na_festa(), f.meta, f.moedas, pago, func() -> void: Missoes.recebe_festa()))


# ---------------------------------------------------------------- pedidos
func _ficha(id: String) -> Dictionary:
	for f in casa.fichas:
		if f.id == id:
			return f
	return BonecoArte.PADRAO


func _pedidos() -> void:
	var p := Missoes.pedidos
	if p.ativos.is_empty():
		miolo.add_child(Tema.texto("Ninguém está pedindo nada agora. Fique um pouco por aqui que logo alguém aparece com uma ideia." if int(p.hoje.feitos) < Pedidos.POR_DIA else "Todo mundo satisfeito por hoje! Amanhã tem mais.", 14, Tema.CREME))
	for k in p.ativos.size():
		var x: Dictionary = p.ativos[k]
		var pronto: bool = x.feito >= x.meta
		var c := Tema.coluna(5, [Tema.rotulo(p.nome_de(x.quem), 13, Tema.PESSEGO, true), Tema.texto(p.texto(x), 14, Tema.CREME)])
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var baixo := Tema.linha(6)
		if pronto:
			var b := Pecas.botao_preco("Receber", p.premio(x), true, "Menta")
			b.name = "pedido_%d" % k
			b.pressed.connect(func() -> void:
				Som.faz("premio")
				Missoes.pedidos.recebe(k))
			baixo.add_child(b)
		else:
			baixo.add_child(Andamento.new(float(x.feito) / x.meta, Tema.PESSEGO, 7))
			if x.meta > 1:
				baixo.add_child(Tema.rotulo("%d/%d" % [x.feito, x.meta], 12, Tema.FRACO))
			baixo.add_child(Selo.new(Carteira.formata(p.premio(x)), "fuxico"))
			if x.tipo == "movel" and Precos.existe("movel:" + x.alvo):
				var v := Tema.botao("Ver", "", "Etiqueta")
				v.pressed.connect(func() -> void: ver_item.emit("movel:" + x.alvo))
				baixo.add_child(v)
			var n := Tema.botao("", "fechar", "Fino", "Deixar para lá (sem problema nenhum)")
			n.name = "dispensa_%d" % k
			n.pressed.connect(func() -> void:
				Som.faz("fechar")
				Missoes.pedidos.dispensa(k))
			baixo.add_child(n)
		c.add_child(baixo)
		miolo.add_child(Pecas.caixa([Tema.linha(10, [Pecas.rosto(_ficha(x.quem), 48), c])]))
	miolo.add_child(Tema.rotulo("Hoje: %d de %d atendidos" % [int(p.hoje.feitos), Pedidos.POR_DIA], 12, Tema.FRACO))
	miolo.add_child(Tema.secao("Amizades"))
	for f in casa.fichas:
		var n := p.coracoes(f.id)
		var c := Tema.coluna(3, [Tema.rotulo(f.nome, 14, Tema.CREME, true), Pecas.coracoes(n)])
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if n < 10:
			var a: int = Pedidos.CORACAO[n]
			c.add_child(Andamento.new(float(int(p.amizade.get(f.id, 0)) - a) / (Pedidos.CORACAO[n + 1] - a), Tema.ROSA, 4))
		miolo.add_child(Pecas.caixa([Tema.linha(10, [Pecas.rosto(f, 44), c])]))
	miolo.add_child(Tema.texto("Atender pedidos enche os corações. Cada coração novo dá fuxicos.", 12))


# ---------------------------------------------------------------- objetivos
func _objetivos() -> void:
	var l := []
	for o: Dictionary in Missoes.OBJETIVOS:
		var g := int(Missoes.pagos.get(o.id, 0))
		var fim: bool = g >= o.metas.size()
		var v := Missoes.valor(o.id)
		l.append([3.0 if Missoes.objetivo_pronto(o) else (-1.0 if fim else clampf(float(v) / o.metas[mini(g, o.metas.size() - 1)], 0, 1)), o, g, v, fim])
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var degraus := 0
	var feitos := 0
	for o: Dictionary in Missoes.OBJETIVOS:
		degraus += o.metas.size()
		feitos += int(Missoes.pagos.get(o.id, 0))
	miolo.add_child(Tema.linha(8, [Andamento.new(float(feitos) / degraus, Tema.MENTA, 8), Tema.rotulo("%d de %d etapas" % [feitos, degraus], 12, Tema.FRACO)]))
	for x: Array in l:
		var o: Dictionary = x[1]
		var g: int = x[2]
		var cor := Tema.PESSEGO if g > 0 else Tema.FRACO
		var cab := Tema.linha(3, [Tema.rotulo(o.nome, 14, Tema.CREME, true), Tema.espaco(), Pecas.icone("estrela_cheia" if g > 0 else "estrela", 12, cor), Tema.rotulo("%d/%d" % [g, o.metas.size()], 12, cor)])
		if x[4]:
			miolo.add_child(Pecas.caixa([Tema.linha(10, [Pecas.icone(o.icone, 20, Tema.MENTA), _cresce(Tema.coluna(2, [cab, Tema.texto("Completo: " + Missoes.fala_meta(o, x[3]), 12, Tema.MENTA)]))])]))
			continue
		var c := _linha("objetivo_" + o.id, o.icone, Missoes.fala_meta(o, o.metas[g]), x[3], o.metas[g], o.premios[g], false, func() -> void: Missoes.recebe_objetivo(o.id))
		var col: VBoxContainer = c.get_child(0).get_child(1)
		col.add_child(cab)
		col.move_child(cab, 0)
		if o.get("itens", {}).has(g):
			col.add_child(Tema.linha(5, [Pecas.icone("presente", 14, Tema.MENTA), Tema.texto("Vem junto: " + Precos.nome(o.itens[g]), 12, Tema.MENTA)]))
		miolo.add_child(c)


func _cresce(c: Control) -> Control:
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c


# ---------------------------------------------------------------- extrato
func _extrato() -> void:
	var prox := Carteira.para_nivel(Carteira.nivel + 1)
	var cx := [Tema.linha(8, [Pecas.icone("coracao_cheio", 22, Tema.ROSA), Tema.rotulo("Nível %d de aconchego" % Carteira.nivel, 16, Tema.CREME, true)]), Andamento.new(Carteira.andamento(), Tema.ROSA, 9),
		Tema.texto("Faltam %s fuxicos ganhos para o nível %d. Gastar não faz o nível cair." % [Carteira.formata(prox - Carteira.ganho), Carteira.nivel + 1], 12)]
	for n: int in Carteira.PRESENTES:
		if n > Carteira.nivel:
			cx.append(Tema.linha(6, [Pecas.icone("presente", 16, Tema.MENTA), Tema.texto("Presente do nível %d: %s" % [n, Precos.nome(Carteira.PRESENTES[n])], 13, Tema.MENTA)]))
			break
	miolo.add_child(Pecas.caixa(cx))
	var col := Acervo.colecao()
	miolo.add_child(Pecas.caixa([Tema.rotulo("Coleção: %d de %d itens" % [col.x, col.y], 14, Tema.CREME, true), Andamento.new(float(col.x) / col.y, Tema.MENTA, 8)]))
	miolo.add_child(Tema.secao("De onde vieram"))
	var ks := Carteira.por.keys()
	ks.sort_custom(func(a: String, b: String) -> bool: return Carteira.por[a] > Carteira.por[b])
	var g := Tema.coluna(4)
	for k: String in ks:
		g.add_child(Tema.linha(8, [Pecas.icone(POR_QUE.get(k, "fuxico"), 16, Tema.FRACO), _cresce(Tema.rotulo(Carteira.ORIGENS.get(k, k), 13)), Tema.rotulo(Carteira.formata(Carteira.por[k]), 13, Tema.PESSEGO, true)]))
	miolo.add_child(Pecas.caixa([g]))
	miolo.add_child(Tema.secao("Últimos movimentos"))
	var u := Tema.coluna(4)
	var agora := Relogio.agora()
	for k in range(Carteira.historico.size() - 1, maxi(Carteira.historico.size() - 41, -1), -1):
		var x: Array = Carteira.historico[k]
		var faz := agora - float(x[0])
		var t := _cresce(Tema.rotulo(x[2], 13)) as Label
		t.clip_text = true
		t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		t.tooltip_text = "agora há pouco" if faz < 60 else "há " + Relogio.fala(faz)
		t.mouse_filter = Control.MOUSE_FILTER_PASS
		u.add_child(Tema.linha(8, [t, Tema.rotulo(("+" if x[1] > 0 else "−") + Carteira.formata(absi(x[1])), 13, Tema.MENTA if x[1] > 0 else Tema.ROSA, true)]))
	miolo.add_child(Pecas.caixa([u]))
