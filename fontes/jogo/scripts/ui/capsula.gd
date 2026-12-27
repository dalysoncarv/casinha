class_name Capsula
extends PanelContainer
## A pílula da música, sempre à vista: o que está tocando e os botões principais.
## No modo área de trabalho ela também traz tamanho, mover e voltar.

signal abrir
signal voltar
signal tamanho(d: int)
signal arrastar

var _capa: Capa
var _nome: Label
var _quem: Label
var _ondas: Ondinhas
var _botoes: Array[Button] = []
var _play: Button
var _barra: ColorRect
var _mesa: HBoxContainer


func _init() -> void:
	name = "Capsula"
	var s := Tema.caixa(Color("17112a"), 24, Tema.BORDA, 1, 9, 6)
	s.shadow_color = Color(0.06, 0.03, 0.14, 0.35)
	s.shadow_size = 10
	s.shadow_offset = Vector2(0, 3)
	add_theme_stylebox_override("panel", s)
	var l := Tema.linha(8)
	add_child(l)
	_capa = Capa.new(32, 4)
	l.add_child(_capa)
	var c := Tema.coluna(-3)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nome = Tema.rotulo("", 13, Tema.CREME, true)
	_quem = Tema.rotulo("", 12, Tema.FRACO)
	for r: Label in [_nome, _quem]:
		r.clip_text = true
		r.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		r.custom_minimum_size.x = 176
		c.add_child(r)
	l.add_child(c)
	_ondas = Ondinhas.new()
	l.add_child(_ondas)
	var ant := Tema.botao("", "anterior", "Fino", "Anterior")
	ant.pressed.connect(func() -> void: Spotify.anterior())
	_play = Tema.botao("", "tocar", "Fino", "Tocar ou pausar (Espaço)")
	_play.name = "Play"
	_play.pressed.connect(func() -> void: Spotify.toca_ou_pausa())
	var pro := Tema.botao("", "proxima", "Fino", "Próxima")
	pro.pressed.connect(func() -> void: Spotify.proxima())
	_botoes = [ant, _play, pro]
	var lb := Tema.linha(0)
	for b in _botoes:
		lb.add_child(b)
	l.add_child(lb)
	_mesa = Tema.linha(0)
	for q: Array in [["menos", "Menor", func() -> void: tamanho.emit(-1)], ["mais", "Maior", func() -> void: tamanho.emit(1)], ["casa", "Voltar para a janela normal", func() -> void: voltar.emit()]]:
		var b := Tema.botao("", q[0], "Fino", q[1])
		b.name = "mesa_" + q[0]
		b.pressed.connect(q[2])
		_mesa.add_child(b)
	_mesa.visible = false
	l.add_child(_mesa)
	_barra = ColorRect.new()
	_barra.color = Tema.MENTA
	_barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_barra.top_level = true
	add_child(_barra)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	Spotify.mudou.connect(atualiza)


func _ready() -> void:
	atualiza()


func modo_mesa(sim: bool) -> void:
	_mesa.visible = sim
	mouse_default_cursor_shape = Control.CURSOR_MOVE if sim else Control.CURSOR_POINTING_HAND
	for r: Label in [_nome, _quem]:
		r.custom_minimum_size.x = 104 if sim else 176
	_ondas.visible = _ondas.visible and not sim
	atualiza()
	reset_size()


func atualiza() -> void:
	var t := Spotify.toca
	var tem := Spotify.fase == Spotify.CONECTADO
	for b in _botoes:
		b.visible = tem
	_botoes[0].disabled = not Spotify.pode("anterior")
	_botoes[2].disabled = not Spotify.pode("proxima")
	_play.icon = Icones.tex("pausar" if Spotify.tocando() else "tocar")
	_ondas.visible = Spotify.tocando() and not _mesa.visible
	if not tem:
		_nome.text = "Sua música aqui"
		_quem.text = "Abrindo o Spotify…" if Spotify.fase == Spotify.ABRINDO else "Conectar o Spotify"
		_capa.poe("")
	elif t.is_empty():
		_nome.text = "Spotify fechado" if Spotify.erro == "fechado" else "Nada tocando"
		_quem.text = "Aperte tocar para abrir" if Spotify.erro == "fechado" else "Dê o play no Spotify"
		_capa.poe("")
	else:
		_nome.text = t.nome
		_quem.text = t.artista
		_capa.poe(t.capa)
	tooltip_text = "%s\n%s" % [t.nome, t.artista] if tem and not t.is_empty() else ""


func _process(_dt: float) -> void:
	var t := Spotify.toca
	_barra.visible = Spotify.fase == Spotify.CONECTADO and not t.is_empty() and t.dur > 0
	if _barra.visible:
		var g := get_global_rect()
		_barra.global_position = Vector2(g.position.x + 24, g.end.y - 4)
		_barra.size = Vector2((g.size.x - 48) * Spotify.progresso() / t.dur, 2)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		if _mesa.visible:
			arrastar.emit()
		else:
			Som.faz("clique")
			abrir.emit()
