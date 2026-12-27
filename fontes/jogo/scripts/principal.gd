extends Node
## Junta tudo: sala, painéis, pílula da música, atalhos, janela normal e modo área de trabalho.

const CIMA := 57.0
const BAIXO := 80.0
const FOLGA := 12.0
const ATALHOS := {KEY_D: "decorar", KEY_L: "loja", KEY_M: "missoes", KEY_J: "jogos"}

var casa: Casa
var ui: CanvasLayer
var raiz: Control
var doca: PanelContainer
var capsula: Capsula
var barrinha: Barrinha
var bolsa: Bolsa
var cortina: Cortina               ## janelinha aberta no meio da tela (minijogo, boas-vindas...)
var paineis := {}
var aberto := ""
var mesa := false
var teste := false                 ## em teste não mexe na posição da janela

var _botoes := {}
var _fundo: CanvasLayer
var _frente: CanvasLayer
var _recados: VBoxContainer
var _recados_fila: Array = []      ## [texto, tempo, ícone] esperando a vez
var _dica: PanelContainer
var _dica_txt: Label
var _desl_painel := {}             ## painel -> 0 (fora) a 1 (dentro)
var _esq := 0.0                    ## largura ocupada pelo painel, já suavizada
var _janela := {}                  ## como a janela estava antes do modo mesa
var _mesa_dados := {"zoom": 2}
var _puxando := Vector2i.MAX
var _viu_ajuda := false
var _contorno := PackedVector2Array()
var _fila: Array[Callable] = []    ## janelinhas esperando a vez
var _etiquetas := {}               ## bolinha com número em cima de um botão da doca
var _salas: HBoxContainer          ## os cômodos, quando há mais de um
var _conta_avisos := true
var _horta_t := 0.0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--foto=") or a.begins_with("--pasta="):
			teste = true
	get_tree().auto_accept_quit = false
	get_window().title = "Casinha"
	get_window().min_size = Vector2i(900, 560)
	_monta_mundo()
	_monta_tela()
	if not _abre():
		return
	Cofre.fonte = para_dic
	Cofre.resumo = Vida.resumo.bind(casa)
	Cofre.chamada.connect(_chamaram)
	_liga_vida()
	casa.mudou.connect(func() -> void:
		Cofre.mudou()
		if Acervo.moradores != casa.fichas.size():
			Acervo.moradores = casa.fichas.size()
			Missoes.pedidos.confere_gente()
			Missoes.mudou.emit()
		_mostra_salas()
		if aberto == "decorar":
			paineis.decorar.atualiza())
	Cofre.falhou.connect(recado)
	Spotify.aviso.connect(func(_t: String, texto: String) -> void:
		if aberto != "musica":
			recado(texto))
	Spotify.mudou.connect(func() -> void: casa.musica = Spotify.tocando())
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--foto="):
			var f: Node = load("res://scripts/conferencia.gd").new()
			f.set("pasta", a.trim_prefix("--foto="))
			f.set("jogo", self)
			add_child(f)


# ---------------------------------------------------------------- montar
func _monta_mundo() -> void:
	_fundo = CanvasLayer.new()
	_fundo.layer = -10
	add_child(_fundo)
	_frente = CanvasLayer.new()
	_frente.layer = 1
	add_child(_frente)
	var rs: Array[ColorRect] = []
	for s: String in ["ceu", "clima", "clima"]:
		var r := ColorRect.new()
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/%s.gdshader" % s)
		r.material = m
		(_frente if rs.size() == 2 else _fundo).add_child(r)
		rs.append(r)
	casa = Casa.new()
	casa.liga_fundo(rs[0], rs[1], rs[2])
	add_child(casa)


func _monta_tela() -> void:
	ui = CanvasLayer.new()
	ui.layer = 5
	add_child(ui)
	raiz = Control.new()
	raiz.name = "Tela"
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	raiz.theme = Tema.cria()
	ui.add_child(raiz)

	barrinha = Barrinha.new()
	barrinha.casa = casa
	raiz.add_child(barrinha)
	casa.selecionou.connect(barrinha.escolheu)
	casa.pegou_solto.connect(func(sim: bool) -> void:
		barrinha.na_mao(sim)
		_mostra_dica())
	casa.recado.connect(recado)
	casa.flutua.connect(_flutua)
	casa.arrasta_janela.connect(_puxa_janela)

	doca = PanelContainer.new()
	doca.name = "Doca"
	var s := Tema.caixa(Color(Tema.FUNDO, 0.95), 19, Tema.BORDA, 1, 7, 6)
	s.shadow_color = Color(0.06, 0.03, 0.14, 0.35)
	s.shadow_size = 10
	s.shadow_offset = Vector2(0, 3)
	doca.add_theme_stylebox_override("panel", s)
	var l := Tema.linha(3)
	doca.add_child(l)
	for d: Array in [["decorar", "Decorar", "D"], ["loja", "Loja", "L"], ["moradores", "Moradores", ""], ["missoes", "Missões", "M"], ["jogos", "Atividades", "J"], ["musica", "Música", ""], ["luz", "Luz e clima", ""], ["mesa", "Flutuar", "F10"], ["ajustes", "Ajustes", ""]]:
		var b := Tema.botao_alto(d[1], d[0], "Doca", Vector2(78, 52))
		b.tooltip_text = "Deixa a casinha flutuando em cima da área de trabalho (F10)" if d[0] == "mesa" else ""
		b.name = d[0]
		b.toggle_mode = d[0] != "mesa"
		b.pressed.connect(func() -> void: _doca(d[0]))
		l.add_child(b)
		_botoes[d[0]] = b
		if d[0] in ["missoes", "jogos"]:
			var e := Selo.new("", "", Color("3a2030"), Tema.PESSEGO, 11)
			e.visible = false
			b.add_child(e)
			_etiquetas[d[0]] = e
	raiz.add_child(doca)

	bolsa = Bolsa.new()
	bolsa.casa = casa
	bolsa.abrir.connect(_doca)
	raiz.add_child(bolsa)
	_salas = Tema.linha(4)
	_salas.name = "Salas"
	raiz.add_child(_salas)

	capsula = Capsula.new()
	capsula.abrir.connect(func() -> void: _doca("musica"))
	capsula.voltar.connect(sai_da_mesa)
	capsula.arrastar.connect(_puxa_janela)
	capsula.tamanho.connect(func(d: int) -> void:
		_mesa_dados.zoom = clampi(int(_mesa_dados.zoom) + d, 1, 4)
		_poe_mesa(true)
		Cofre.mudou())
	raiz.add_child(capsula)

	for p: Painel in [PainelDecorar.new(), PainelLoja.new(), PainelMoradores.new(), PainelMissoes.new(), PainelAtividades.new(), PainelLuz.new(), PainelMusica.new(), PainelAjustes.new()]:
		var k: String = {"PainelLoja": "loja", "PainelMissoes": "missoes", "PainelAtividades": "jogos", "PainelDecorar": "decorar", "PainelMoradores": "moradores", "PainelLuz": "luz", "PainelMusica": "musica", "PainelAjustes": "ajustes"}[p.name]
		p.casa = casa
		p.visible = false
		p.quer_fechar.connect(fecha)
		p.recado.connect(recado)
		raiz.add_child(p)
		paineis[k] = p
		_desl_painel[k] = 0.0
	paineis.ajustes.tela_cheia.connect(tela_cheia)
	paineis.ajustes.modo_mesa.connect(entra_na_mesa)
	paineis.ajustes.restaurar.connect(_restaura)
	paineis.decorar.ver_item.connect(ver_item)
	paineis.missoes.ver_item.connect(ver_item)
	paineis.jogos.jogar.connect(jogar)
	paineis.loja.colocar.connect(func(t: String) -> void:
		if Dados.tipo(t).has("parede") and casa.planta.parede == "nenhuma":
			recado("Esta peça vai na parede, e a sala está sem paredes agora.")
			return
		abre_painel("decorar")
		paineis.decorar.vai_para(t)
		casa.pega_novo(t, "", true))

	_recados = Tema.coluna(6)
	_recados.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_recados.alignment = BoxContainer.ALIGNMENT_END
	raiz.add_child(_recados)
	_dica = PanelContainer.new()
	_dica.add_theme_stylebox_override("panel", Tema.caixa(Color(Tema.ESCURO, 0.9), 13, Tema.PESSEGO, 1, 14, 6))
	_dica.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dica_txt = Tema.rotulo("", 13)
	_dica.add_child(_dica_txt)
	_dica.visible = false
	raiz.add_child(_dica)


# ---------------------------------------------------------------- abrir e guardar
## falso = não pode usar a pasta (já aberta em outra janela, ou salva por uma versão mais nova)
func _abre() -> bool:
	var d := Cofre.abre()
	var nova := d.is_empty()
	if nova:
		d = Modelos.casa_inicial()
	casa.abre(d)
	if Cofre.trancado != "":
		_trancada()
		return false
	Vida.abre(d, casa, nova)
	bolsa.comeca()
	_mostra_salas()
	Som.volume = clampf(float(d.get("som", 0.6)), 0, 1)
	_viu_ajuda = bool(d.get("viu_ajuda", false))
	if d.get("mesa") is Dictionary:
		_mesa_dados.merge(d.mesa, true)
		_mesa_dados.zoom = clampi(int(_mesa_dados.get("zoom", 2)), 1, 4)
	if d.get("janela") is Dictionary and not teste:
		_poe_janela(d.janela)
	elif not teste and DisplayServer.get_name() != "headless":
		# primeira vez: janela cheia, e um tamanho confortável para quando sair dela
		var util := DisplayServer.screen_get_usable_rect()
		var t := Vector2i(Vector2(util.size) * 0.82)
		get_window().size = t
		get_window().position = util.position + (util.size - t) / 2
		get_window().mode = Window.MODE_MAXIMIZED
	if Cofre.aviso_abertura != "":
		recado(Cofre.aviso_abertura, 9.0)
	if d.get("presente_v1", false):
		_fila.append(_conta_novidades)
	elif not _viu_ajuda and Cofre.aviso_abertura == "":
		_boas_vindas()
	_viu_ajuda = true
	_confere_volta.call_deferred()
	return true


## o que chegou para quem já tinha a casinha antes da loja existir
func _conta_novidades() -> void:
	var c := Cortina.new(470)
	c.name = "Novidades"
	c.miolo.add_child(Pecas.icone("fuxico", 54))
	c.titulo("A casinha cresceu!")
	c.fala("Agora ela tem a própria moeda: o fuxico, a florzinha de retalho. Tudo o que você já tinha continua seu: a sala, a caixa e as roupas dos moradores.", 14, Tema.CREME)
	for x: Array in [["loja", "Loja com móveis, roupas, pisos, cômodos novos e achados do dia. Provar é de graça."], ["missoes", "Tarefas do dia, pedidos dos moradores e objetivos para muito tempo."], ["jogos", "Quatro minijogos e uma horta."], ["lua", "Com o jogo fechado, a casinha continua juntando fuxicos."]]:
		c.miolo.add_child(Tema.linha(12, [Pecas.icone(x[0], 22), Tema.texto(x[1], 14)]))
	c.titulo("E um presente para começar: %s fuxicos" % Carteira.formata(MigraSalvo.PRESENTE_V1), 16).add_theme_color_override("font_color", Tema.MENTA)
	var b := Tema.botao("Oba!", "", "Destaque")
	b.name = "Oba"
	b.custom_minimum_size = Vector2(150, 42)
	b.pressed.connect(c.fecha)
	c.botoes([b])
	Cofre.mudou()
	poe_cortina(c)


# ---------------------------------------------------------------- janelinhas
func poe_cortina(c: Cortina) -> void:
	if cortina and is_instance_valid(cortina):
		cortina.fecha()
	casa.larga(false)
	casa.solta_tudo()
	cortina = c
	raiz.add_child(c)
	c.fechou.connect(func() -> void:
		cortina = null
		Cofre.mudou(true)
		_proxima.call_deferred()
		for _k in 3:
			_proximo_recado.call_deferred())


func _proxima() -> void:
	if cortina == null and not mesa and not _fila.is_empty():
		_fila.pop_front().call()


## o tempo que passou com o jogo fechado (ou o computador dormindo) rendeu: mostra e entrega
func _confere_volta() -> void:
	if mesa:
		return
	if Relogio.pendente.seg > 0:
		if Relogio.pendente.seg < Relogio.MIUDO or int(Relogio.pendente.moedas) <= 0:
			Relogio.recebe()
		elif not _fila.has(_mostra_volta) and not (cortina is TelaVolta):
			_fila.push_front(_mostra_volta)
	_proxima()


func _mostra_volta() -> void:
	if int(Relogio.pendente.moedas) > 0:
		poe_cortina(TelaVolta.new(casa))


func jogar(qual: String) -> void:
	if mesa or (cortina and is_instance_valid(cortina)):
		return
	var t := TelaJogo.new(qual, casa)
	poe_cortina(t)


## a pasta do progresso não pode ser usada agora: explica e não grava nada
func _trancada() -> void:
	teste = true
	doca.visible = false
	capsula.visible = false
	bolsa.visible = false
	var c := Cortina.new(440)
	c.name = "Trancada"
	c.fecha_com_esc = false
	raiz.add_child(c)
	cortina = c
	c.miolo.add_child(Pecas.icone("casa" if Cofre.trancado == "aberta" else "aviso", 44))
	var b := Tema.botao("Fechar", "", "Destaque")
	b.name = "FecharTudo"
	b.pressed.connect(func() -> void: get_tree().quit())
	if Cofre.trancado == "aberta":
		c.titulo("A Casinha já está aberta")
		c.fala("Trouxe a outra janela para a frente. Esta aqui se fecha sozinha, para as duas não mexerem no mesmo progresso.")
		c.botoes([b])
		get_tree().create_timer(4.0).timeout.connect(func() -> void: get_tree().quit())
		return
	c.titulo("Este progresso é de uma versão mais nova")
	c.fala("Ele foi salvo por um Casinha.exe mais novo que este. Para não estragar nada, esta versão não abre nem grava por cima. Use o jogo mais novo.")
	var p := Tema.botao("Abrir a pasta", "pasta")
	p.pressed.connect(func() -> void: OS.shell_open(Cofre.pasta))
	c.botoes([p, b])


## tentaram abrir o jogo de novo: esta janela aparece
func _chamaram() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var w := get_window()
	if w.mode == Window.MODE_MINIMIZED:
		w.mode = Window.MODE_WINDOWED
	w.grab_focus()
	w.request_attention()


func _restaura(arquivo: String) -> void:
	if not Cofre.restaura(arquivo):
		Som.faz("nao")
		recado("Não consegui restaurar essa cópia. Nada mudou.")
		return
	Missoes.ligado = false
	Relogio.ligado = false
	Presenca.ligado = false
	_recomeca.call_deferred()


func _recomeca() -> void:
	if get_tree().current_scene == self:
		get_tree().reload_current_scene()


# ---------------------------------------------------------------- moedas, missões e avisos
func _liga_vida() -> void:
	Relogio.rendeu.connect(_confere_volta)
	Relogio.ajustou.connect(func(n: int) -> void: recado("O relógio do computador voltou no tempo. Acertei a conta: %s fuxicos adiantados saíram." % Carteira.formata(n), 7.0))
	Relogio.atrasou.connect(func() -> void: recado("O relógio do computador parece estar errado. Seus fuxicos estão guardados; o tempo fechado volta a contar quando ele se acertar.", 8.0))
	Relogio.virou_dia.connect(func(_d: int) -> void: recado("Dia novo! Tarefas, pedidos e achados da loja mudaram."))
	Carteira.subiu.connect(_subiu)
	Missoes.completou.connect(func(t: String) -> void:
		if not (cortina is TelaJogo):
			Som.faz("par")
		recado(t, 3.5, "missoes"))
	Missoes.mudou.connect(func() -> void: _conta_avisos = true)
	Horta.mudou.connect(func() -> void: _conta_avisos = true)
	Horta.madurou.connect(func(p: String) -> void:
		_conta_avisos = true
		recado("%s no ponto na horta!" % Horta.PLANTAS[p][0], 3.5, "planta"))
	Acervo.ganhou.connect(func(_c: String) -> void: Cofre.mudou(true))


func _subiu(n: int, premio: int, presente: String) -> void:
	Som.faz("premio")
	# subiu vários de uma vez: um aviso só, o do último (o presente nunca fica sem aviso)
	_recados_fila = _recados_fila.filter(func(r: Array) -> bool: return not String(r[0]).begins_with("Nível ") or "presente" in r[0])
	recado("Nível %d de aconchego! +%d fuxicos" % [n, premio] + (" e um presente: %s" % Precos.nome(presente) if presente != "" else ""), 6.0, "coracao_cheio")
	for b in casa.bonecos:
		b.emote("coracao")


## número que sobe e some, em cima do que aconteceu na sala
func _flutua(texto: String, onde: Vector2, cor: Color) -> void:
	if mesa:
		return
	var l := Tema.rotulo(texto, 17, cor, true)
	l.add_theme_color_override("font_outline_color", Tema.ESCURO)
	l.add_theme_constant_override("outline_size", 6)
	raiz.add_child(l)
	l.position = onde - Vector2(l.get_combined_minimum_size().x / 2.0, 18)
	var t := l.create_tween()
	t.tween_property(l, "position:y", l.position.y - 26, 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_property(l, "modulate:a", 0.0, 0.3)
	t.tween_callback(l.queue_free)


func ver_item(chave: String) -> void:
	abre_painel("loja")
	paineis.loja.mostra_item(chave)


func _mostra_salas() -> void:
	var quer := casa.comodos.size() if casa.comodos.size() > 1 else 0
	if _salas.get_child_count() != quer:
		Tema.limpa(_salas)
		for k in quer:
			var b := Tema.botao(str(k + 1), "", "Etiqueta")
			b.name = "sala_%d" % k
			b.toggle_mode = true
			b.pressed.connect(func() -> void:
				if cortina == null:
					casa.vai_ao_comodo(k))
			_salas.add_child(b)
	for k in quer:
		var b := _salas.get_child(k) as Button
		b.text = casa.comodos[k].nome if k == casa.comodo else str(k + 1)
		b.custom_minimum_size = Vector2(30, 26)
		b.tooltip_text = casa.comodos[k].nome
		b.set_pressed_no_signal(k == casa.comodo)
	_salas.reset_size()


func _atualiza_etiquetas() -> void:
	_conta_avisos = false
	var r := Missoes.a_receber()
	for x: Array in [["missoes", int(r.dia) + int(r.pedidos) + int(r.objetivos)], ["jogos", Horta.prontas()]]:
		var e: Selo = _etiquetas[x[0]]
		e.visible = x[1] > 0
		if x[1] > 0:
			e.poe(str(x[1]), "", Tema.PESSEGO, Tema.PESSEGO)
			e.position = Vector2(_botoes[x[0]].size.x - e.size.x - 6, 1)


func _boas_vindas() -> void:
	Cofre.mudou()
	await get_tree().create_timer(1.2).timeout
	recado("Oi! Esta casinha é sua. Em Decorar você muda tudo de lugar.", 5.0)
	await get_tree().create_timer(6.0).timeout
	if mesa:
		return
	recado("Lia e Téo já moram aqui: clique, arraste, jogue para o alto.", 5.0)
	await get_tree().create_timer(6.0).timeout
	if mesa or aberto == "moradores":
		return
	recado("Em Moradores você cria os seus. Em Missões tem ideias do que fazer e fuxicos para gastar na Loja.", 6.0)


func para_dic() -> Dictionary:
	var d := casa.para_dic()
	d.merge(Vida.para_dic(), true)
	d["som"] = Som.volume
	d["viu_ajuda"] = _viu_ajuda
	d["mesa"] = _mesa_dados.duplicate()
	d["janela"] = _janela if mesa else _le_janela()
	return d


func _le_janela() -> Dictionary:
	var w := get_window()
	if w == null:                      # o jogo já está saindo: vale a última posição guardada
		return _janela
	return {"modo": int(w.mode) if w.mode != Window.MODE_MINIMIZED else 0, "x": w.position.x, "y": w.position.y, "w": w.size.x, "h": w.size.y}


func _poe_janela(j: Dictionary) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var w := get_window()
	var r := Rect2i(int(j.get("x", 80)), int(j.get("y", 80)), maxi(int(j.get("w", 1280)), 900), maxi(int(j.get("h", 720)), 560))
	# só volta para um lugar que ainda existe (o monitor pode ter mudado)
	var ok := false
	for k in DisplayServer.get_screen_count():
		var v := DisplayServer.screen_get_usable_rect(k).intersection(r)
		ok = ok or (v.size.x > 300 and v.size.y > 200)
	w.mode = Window.MODE_WINDOWED
	if ok:
		w.size = r.size
		w.position = r.position
	var m := int(j.get("modo", 0))
	if m in [Window.MODE_MAXIMIZED, Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]:
		w.mode = m as Window.Mode


func _notification(o: int) -> void:
	if o == NOTIFICATION_WM_CLOSE_REQUEST:
		if cortina is TelaJogo and cortina.jogo.rodando:
			cortina.jogo.encerra()       # fechar no meio não joga fora o que já foi ganho
		casa.larga(false)
		Cofre.agora()
		get_tree().quit()
	elif o == NOTIFICATION_WM_WINDOW_FOCUS_IN and casa and not mesa:
		Engine.max_fps = 0
	elif o == NOTIFICATION_WM_WINDOW_FOCUS_OUT and casa:
		Engine.max_fps = 60      # em segundo plano não precisa correr a 240 quadros
		if casa.mao.is_empty() or casa.mao.get("arrasta", false):
			casa.solta_tudo()


# ---------------------------------------------------------------- painéis
func _doca(k: String) -> void:
	if k == "mesa":
		entra_na_mesa()
	elif aberto == k:
		fecha()
	else:
		abre_painel(k)


func abre_painel(k: String) -> void:
	if aberto == k or mesa or Cofre.trancado != "":
		return
	casa.larga(false)
	Som.faz("abrir")
	if aberto != "":
		paineis[aberto].fechou()
	aberto = k
	var p: Painel = paineis[k]
	p.visible = true
	p.move_to_front()
	casa.decorando = k == "decorar"
	if not casa.decorando:
		casa.seleciona(-1)
	p.abriu()
	_marca_doca()


func fecha() -> void:
	if aberto == "":
		return
	casa.larga(false)
	casa.seleciona(-1)
	casa.decorando = false
	Som.faz("fechar")
	paineis[aberto].fechou()
	aberto = ""
	_marca_doca()


func _marca_doca() -> void:
	for k: String in _botoes:
		_botoes[k].set_pressed_no_signal(k == aberto)


func _process(dt: float) -> void:
	var vis := raiz.size
	_horta_t -= dt
	if _horta_t <= 0:
		_horta_t = 5.0
		Horta.confere()
	if _conta_avisos and Missoes.ligado:
		_atualiza_etiquetas()
	if mesa:
		capsula.position = Vector2((vis.x - capsula.size.x) / 2.0, vis.y - capsula.size.y - 6).round()
		_arrasta_janela()
		_recorta()
		_poe_recados(Rect2(0, 0, vis.x, vis.y - 62))
		return
	var ease_ := 1.0 - exp(-dt * 16.0)
	for k: String in paineis:
		var p: Painel = paineis[k]
		var alvo := 1.0 if k == aberto else 0.0
		_desl_painel[k] = lerpf(_desl_painel[k], alvo, ease_)
		if absf(_desl_painel[k] - alvo) < 0.003:
			_desl_painel[k] = alvo
		if p.visible:
			p.size = Vector2(Painel.LARGURA, vis.y - FOLGA * 2)
			p.position = Vector2(vis.x - (Painel.LARGURA + FOLGA) * _desl_painel[k], FOLGA)
			if _desl_painel[k] == 0.0 and aberto != k:
				p.visible = false
	var ocupa := Painel.LARGURA + FOLGA if aberto != "" else 0.0
	_esq = lerpf(_esq, ocupa, ease_)
	if absf(_esq - ocupa) < 0.5:
		_esq = ocupa
	casa.margens = Rect2(0, CIMA, ocupa, BAIXO)
	var livre := vis.x - _esq
	_aperta_doca(livre)
	doca.position = Vector2((livre - doca.size.x) / 2.0, vis.y - doca.size.y - FOLGA).round()
	bolsa.position = Vector2(FOLGA, FOLGA)
	_salas.position = Vector2(FOLGA, FOLGA + bolsa.size.y + 6)
	# a pílula da música fica no meio, mas dá lugar aos fuxicos quando a tela aperta
	capsula.position = Vector2(maxf((livre - capsula.size.x) / 2.0, minf(FOLGA + bolsa.size.x + 8, livre - capsula.size.x - 4)), FOLGA).round()
	barrinha.area = Rect2(FOLGA, CIMA, livre - FOLGA * 2, vis.y - CIMA - BAIXO)
	_poe_recados(Rect2(0, 0, livre, vis.y - BAIXO - 4))
	if _dica.visible:
		_dica.position = Vector2((livre - _dica.size.x) / 2.0, vis.y - BAIXO - _dica.size.y - 4).round()


## em janela estreita os botões da doca encolhem até ficar só o desenho
func _aperta_doca(livre: float) -> void:
	var cabe := floorf((livre - 40.0) / _botoes.size()) - 3.0
	var larg := clampf(cabe, 40.0, 78.0)
	if doca.get_meta("larg", 0.0) == larg:
		return
	doca.set_meta("larg", larg)
	for k: String in _botoes:
		var b: Button = _botoes[k]
		b.custom_minimum_size.x = larg
		var nome: Label = b.find_children("*", "Label", true, false)[0]
		nome.visible = larg >= 66
		b.tooltip_text = nome.text if larg < 66 and k != "mesa" else ("Deixa a casinha flutuando em cima da área de trabalho (F10)" if k == "mesa" else "")
	doca.reset_size()
	_conta_avisos = true


# ---------------------------------------------------------------- recados
func recado(texto: String, tempo := 4.5, icone := "") -> void:
	for c in _recados.get_children():
		if c.get_meta("texto", "") == texto and not c.is_queued_for_deletion():
			return
	var cheio := _recados.get_children().filter(func(c: Node) -> bool: return not c.is_queued_for_deletion()).size() > 2
	if cheio or (cortina and is_instance_valid(cortina) and Cofre.trancado == ""):
		# espera a vez: não empilha nem aparece por cima de uma janelinha
		if _recados_fila.size() < 6 and not _recados_fila.any(func(r: Array) -> bool: return r[0] == texto):
			_recados_fila.append([texto, tempo, icone])
		return
	var p := PanelContainer.new()
	p.set_meta("texto", texto)
	p.add_theme_stylebox_override("panel", Tema.caixa(Color(Tema.ESCURO, 0.94), 13, Tema.BORDA, 1, 14, 8))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var l := Tema.rotulo(texto, 14)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var larg := minf(Tema.fonte(400).get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 4.0, minf(430.0, raiz.size.x - 60.0))
	l.custom_minimum_size.x = larg
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p.add_child(l if icone == "" else Tema.linha(8, [Pecas.icone(icone, 18, Tema.ROSA if icone == "coracao_cheio" else Tema.PESSEGO), l]))
	_recados.add_child(p)
	_recados.move_to_front()
	p.modulate.a = 0
	var t := p.create_tween()
	t.tween_property(p, "modulate:a", 1.0, 0.18)
	t.tween_interval(tempo)
	t.tween_property(p, "modulate:a", 0.0, 0.4)
	t.tween_callback(func() -> void:
		p.queue_free()
		_proximo_recado.call_deferred())


func _proximo_recado() -> void:
	if not _recados_fila.is_empty() and not (cortina and is_instance_valid(cortina)):
		recado.callv(_recados_fila.pop_front())


func _poe_recados(a: Rect2) -> void:
	var h := _recados.get_combined_minimum_size().y
	var folga := 44.0 if _dica.visible else 0.0
	_recados.size = Vector2(a.size.x, h)
	_recados.position = Vector2(a.position.x, a.end.y - h - 4 - folga)


func _mostra_dica() -> void:
	_dica.visible = not casa.mao.is_empty() and not mesa
	if not _dica.visible:
		return
	var gira: bool = not casa.planta.e_parede(casa.mao.item)
	_dica_txt.text = ("Clique para colocar" if not casa.mao.get("arrasta", false) and casa.mao.id < 0 else "Solte para colocar") + ("  ·  R gira" if gira else "") + "  ·  Esc cancela"
	_dica.reset_size()


# ---------------------------------------------------------------- teclado
func _input(e: InputEvent) -> void:
	# clicar fora de um campo de texto termina de escrever
	if e is InputEventMouseButton and e.pressed:
		var f := get_viewport().gui_get_focus_owner()
		if f is LineEdit and not f.get_global_rect().has_point(e.position):
			f.release_focus()


func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey) or not e.pressed:
		return
	var tecla: int = e.keycode
	var ctrl: bool = e.ctrl_pressed
	if e.echo and not (ctrl and tecla in [KEY_Z, KEY_Y]):
		return
	var usou := true
	if cortina and is_instance_valid(cortina) and tecla not in [KEY_F11, KEY_SPACE]:
		if tecla == KEY_ESCAPE:
			cortina.esc()
		get_viewport().set_input_as_handled()
		return
	if tecla == KEY_F11:
		tela_cheia()
	elif tecla == KEY_F10:
		if mesa:
			sai_da_mesa()
		else:
			entra_na_mesa()
	elif tecla == KEY_SPACE:
		if Spotify.fase == Spotify.CONECTADO:
			Spotify.toca_ou_pausa()
		else:
			_doca("musica")
	elif tecla == KEY_ESCAPE:
		_esc()
	elif ctrl and tecla == KEY_Z and not e.shift_pressed:
		casa.volta()
	elif ctrl and (tecla == KEY_Y or tecla == KEY_Z):
		casa.volta(true)
	elif ctrl and tecla == KEY_D and casa.selecionado >= 0:
		casa.duplica_item(casa.selecionado)
	elif tecla in ATALHOS and not ctrl and not mesa:
		_doca(ATALHOS[tecla])
	elif tecla == KEY_R and not ctrl:
		if not casa.mao.is_empty():
			casa.gira_mao()
		elif casa.selecionado >= 0:
			casa.gira_item(casa.selecionado)
	elif tecla in [KEY_DELETE, KEY_BACKSPACE]:
		if not casa.mao.is_empty():
			casa.joga_fora_mao()
		elif casa.selecionado >= 0:
			casa.guarda(casa.selecionado)
	else:
		usou = false
	if usou:
		get_viewport().set_input_as_handled()


func _esc() -> void:
	if not casa.mao.is_empty():
		casa.larga(false)
	elif mesa:
		sai_da_mesa()
	elif casa.selecionado >= 0:
		casa.seleciona(-1)
	elif aberto != "":
		fecha()
	elif get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]:
		tela_cheia()


func tela_cheia() -> void:
	if mesa:
		return
	var w := get_window()
	w.mode = Window.MODE_WINDOWED if w.mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN] else Window.MODE_FULLSCREEN
	Cofre.mudou()


# ---------------------------------------------------------------- área de trabalho
func entra_na_mesa() -> void:
	if mesa or Cofre.trancado != "" or (cortina and is_instance_valid(cortina)):
		return
	fecha()
	casa.solta_tudo()
	_janela = _le_janela()
	mesa = true
	Som.faz("voa")
	var w := get_window()
	w.mode = Window.MODE_WINDOWED
	w.min_size = Vector2i(1, 1)
	w.borderless = true
	w.always_on_top = true
	w.transparent = true
	w.transparent_bg = true
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	RenderingServer.set_default_clear_color(Color(0, 0, 0, 0))
	for p: Painel in paineis.values():
		p.visible = false
	for c: Control in [doca, barrinha, _dica, bolsa, _salas]:
		c.visible = false
	_fundo.visible = false
	_frente.visible = false
	casa.so_sala = true
	casa.centraliza()
	casa.margens = Rect2(0, 0, 0, 58)
	capsula.modo_mesa(true)
	Engine.max_fps = 60
	_poe_mesa(false)
	Cofre.mudou()


## tamanho e lugar da janelinha. mantem = cresce a partir do meio de onde está
func _poe_mesa(mantem: bool) -> void:
	var w := get_window()
	var z := int(_mesa_dados.zoom)
	casa.zoom = z
	var t := Vector2i(maxi(casa.planta.n * 16 * z + 24 * z, 330), int(casa.altura_sala() * z) + 66)
	var tela := DisplayServer.screen_get_usable_rect(w.current_screen)
	var p := Vector2i(tela.end.x - t.x - 16, tela.end.y - t.y - 8)
	if mantem:
		p = w.position + Vector2i((w.size.x - t.x) / 2, w.size.y - t.y)
	elif _mesa_dados.has("x"):
		p = Vector2i(int(_mesa_dados.x), int(_mesa_dados.y))
	if not teste:
		var ok := false
		for k in DisplayServer.get_screen_count():
			var v := DisplayServer.screen_get_usable_rect(k).intersection(Rect2i(p, t))
			ok = ok or (v.size.x > 120 and v.size.y > 120)
		if not ok:
			p = Vector2i(tela.end.x - t.x - 16, tela.end.y - t.y - 8)
	else:
		p = w.position
	w.size = t
	w.position = p
	_contorno = PackedVector2Array()


func sai_da_mesa() -> void:
	if not mesa:
		return
	mesa = false
	Som.faz("abrir")
	var w := get_window()
	w.mouse_passthrough_polygon = PackedVector2Array()
	w.transparent_bg = false
	w.transparent = false
	w.always_on_top = false
	w.borderless = false
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	w.min_size = Vector2i(900, 560)
	RenderingServer.set_default_clear_color(Color("261c3d"))
	Engine.max_fps = 0
	_fundo.visible = true
	_frente.visible = true
	doca.visible = true
	bolsa.visible = true
	_salas.visible = true
	casa.so_sala = false
	casa.centraliza()
	casa.muda_clima(casa.clima)
	capsula.modo_mesa(false)
	if teste:
		w.size = Vector2i(int(_janela.w), int(_janela.h))
	else:
		_poe_janela(_janela)
	Cofre.mudou()
	_confere_volta()


func _puxa_janela() -> void:
	if mesa:
		_puxando = DisplayServer.mouse_get_position() - get_window().position


func _arrasta_janela() -> void:
	if _puxando == Vector2i.MAX:
		return
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_puxando = Vector2i.MAX
		_mesa_dados["x"] = get_window().position.x
		_mesa_dados["y"] = get_window().position.y
		Cofre.mudou()
		return
	get_window().position = DisplayServer.mouse_get_position() - _puxando


## só a sala e a pílula existem para o mouse: o resto da janela deixa o clique passar
func _recorta() -> void:
	var c := casa.contorno()
	var g := capsula.get_global_rect().grow(8)
	# hexágono da sala com a pílula encaixada embaixo
	var p := PackedVector2Array([c[0], c[1], c[2]])
	if g.position.y < c[3].y or true:
		var dir := _corta(c[2], c[3], g.end.x)
		var esq := _corta(c[4], c[3], g.position.x)
		p.append_array([dir, Vector2(g.end.x, minf(dir.y, g.position.y) if dir.x < g.end.x else g.position.y), Vector2(g.end.x, g.end.y), Vector2(g.position.x, g.end.y), Vector2(g.position.x, g.position.y), esq])
	p.append_array([c[4], c[5]])
	if _contorno.size() == p.size():
		var igual := true
		for k in p.size():
			igual = igual and p[k].distance_to(_contorno[k]) < 1.0
		if igual:
			return
	_contorno = p
	get_window().mouse_passthrough_polygon = p


## ponto da beirada a-b onde o x vale 'x'
func _corta(a: Vector2, b: Vector2, x: float) -> Vector2:
	var t := clampf((x - a.x) / (b.x - a.x), 0, 1) if absf(b.x - a.x) > 0.01 else 0.0
	return a.lerp(b, t)
