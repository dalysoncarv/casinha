class_name PainelMusica
extends Painel
## O Spotify dentro da casinha: conectar com o aplicativo aberto no computador e controlar o que está tocando.

var _fase := -99
var _capa: Capa
var _nome: Label
var _quem: Label
var _tempo: HSlider
var _t1: Label
var _t2: Label
var _play: Button
var _aleat: Button
var _rep: Button
var _vol: HSlider
var _linha_vol: HBoxContainer
var _ant: Button
var _pro: Button
var _corpo: VBoxContainer
var _aviso: PanelContainer
var _aviso_txt: Label
var _aviso_bt: Button
var _arrastando := false
var _outro := false
var _rende: Label
var _listas: VBoxContainer
var _nova := false                 ## escrevendo uma playlist nova


func _init() -> void:
	super("Música", "musica")
	name = "PainelMusica"
	Spotify.mudou.connect(_mudou)


func abriu() -> void:
	_mudou()


func _mudou() -> void:
	if not is_visible_in_tree() and _fase != -99:
		_fase = -98             # refaz quando abrir de novo
		return
	if Spotify.fase != _fase or Spotify.outro != _outro:
		_fase = Spotify.fase
		_outro = Spotify.outro
		Tema.limpa(miolo)
		Tema.limpa(fixo)
		_aviso = null
		_corpo = null
		match _fase:
			Spotify.DESCONECTADO: _tela_conectar()
			Spotify.ABRINDO: _tela_espera()
			Spotify.CONECTADO: _tela_tocando()
	_atualiza()


# ---------------------------------------------------------------- conectar
func _tela_conectar() -> void:
	_poe_aviso()
	miolo.add_child(Tema.texto("Eu vou direto ao aplicativo do Spotify deste computador e uso a conta que já está nele. Funciona com conta grátis ou Premium.", 14))
	var b := Tema.botao("Conectar o Spotify", "musica", "Menta")
	b.name = "Conectar"
	b.pressed.connect(func() -> void:
		Som.faz("clique")
		Spotify.conecta())
	miolo.add_child(b)
	miolo.add_child(Tema.texto("Na conta grátis, os anúncios tocam normalmente, como no próprio Spotify.", 13))
	miolo.add_child(HSeparator.new())
	miolo.add_child(Tema.secao("Usa outro tocador?"))
	miolo.add_child(Tema.texto("A casinha também acompanha o que estiver tocando no computador: navegador, outro aplicativo de música...", 13))
	var o := Tema.botao("Acompanhar outro tocador", "volume")
	o.name = "Outro"
	o.pressed.connect(func() -> void:
		Som.faz("clique")
		Spotify.conecta_outro())
	miolo.add_child(o)
	_poe_rende(miolo)


func _tela_espera() -> void:
	miolo.add_child(Tema.texto("Abrindo o Spotify…", 15, Tema.CREME))
	miolo.add_child(Tema.texto("Assim que ele abrir, a casinha se conecta sozinha.", 13))
	var x := Tema.botao("Cancelar", "", "Fino")
	x.pressed.connect(func() -> void: Spotify.cancela())
	miolo.add_child(x)


## quanto a música está rendendo agora
func _poe_rende(onde: Control) -> void:
	_rende = Tema.texto("", 13, Tema.CREME)
	var l := Tema.linha(8, [Pecas.icone("fuxico", 20), _rende])
	onde.add_child(Pecas.caixa([l]))
	_atualiza_rende()


func _atualiza_rende() -> void:
	if _rende and is_instance_valid(_rende):
		var fala := func(v: float) -> String: return str(snappedf(v, 0.1)).replace(".", ",").trim_suffix(",0")
		_rende.text = "Com música tocando você junta %s fuxicos por minuto, mesmo com o jogo atrás de outra janela. Em silêncio, %s." % [fala.call(Presenca.taxa(true)), fala.call(Presenca.taxa(false))]


# ---------------------------------------------------------------- tocando
func _poe_aviso() -> void:
	_aviso = PanelContainer.new()
	_aviso.add_theme_stylebox_override("panel", Tema.caixa(Color("4a2f4c"), 11, Tema.ROSA, 1, 11, 9))
	var c := Tema.coluna(7)
	_aviso_txt = Tema.texto("", 13, Tema.CREME)
	c.add_child(_aviso_txt)
	_aviso_bt = Tema.botao("", "", "")
	_aviso_bt.pressed.connect(_resolve)
	c.add_child(_aviso_bt)
	_aviso.add_child(c)
	fixo.add_child(_aviso)


func _resolve() -> void:
	if Spotify.fase == Spotify.CONECTADO:
		recado.emit("Abrindo o Spotify…")
		Spotify.abre_spotify()
	else:
		Spotify.conecta()


func _tela_tocando() -> void:
	_poe_aviso()
	var cx := PanelContainer.new()
	cx.add_theme_stylebox_override("panel", Tema.caixa(Tema.ESCURO, 13, Tema.BORDA, 0, 12, 12))
	fixo.add_child(cx)
	var c := Tema.coluna(8)
	cx.add_child(c)
	_capa = Capa.new(84, 8)
	_nome = Tema.texto("", 15, Tema.CREME)
	_nome.add_theme_font_override("font", Tema.fonte(700))
	_quem = Tema.texto("", 13)
	var tx := Tema.coluna(2, [_nome, _quem])
	tx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tx.alignment = BoxContainer.ALIGNMENT_CENTER
	c.add_child(Tema.linha(12, [_capa, tx]))
	_tempo = Tema.barra(0, 1000, 1, 0, "SliderMenta")
	_tempo.drag_started.connect(func() -> void: _arrastando = true)
	_tempo.drag_ended.connect(func(_m: bool) -> void:
		_arrastando = false
		if not Spotify.toca.is_empty():
			Spotify.vai_para(_tempo.value / 1000.0 * Spotify.toca.dur))
	_t1 = Tema.rotulo("0:00", 11, Tema.FRACO)
	_t2 = Tema.rotulo("0:00", 11, Tema.FRACO)
	c.add_child(Tema.linha(8, [_t1, _tempo, _t2]))
	_aleat = Tema.botao("", "aleatorio", "Fino", "Ordem aleatória")
	_aleat.pressed.connect(func() -> void: Spotify.aleatorio())
	_ant = Tema.botao("", "anterior", "Fino", "Anterior")
	_ant.pressed.connect(func() -> void: Spotify.anterior())
	_play = Tema.botao("", "tocar", "Menta", "Tocar ou pausar (Espaço)")
	_play.name = "Play"
	_play.pressed.connect(func() -> void: Spotify.toca_ou_pausa())
	_pro = Tema.botao("", "proxima", "Fino", "Próxima")
	_pro.name = "Proxima"
	_pro.pressed.connect(func() -> void: Spotify.proxima())
	_rep = Tema.botao("", "repete", "Fino", "Repetir")
	_rep.pressed.connect(func() -> void: Spotify.repete())
	var bts := Tema.linha(12, [_aleat, _ant, _play, _pro, _rep])
	bts.alignment = BoxContainer.ALIGNMENT_CENTER
	c.add_child(bts)
	var ic := TextureRect.new()
	ic.texture = Icones.tex("volume")
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(18, 18)
	ic.modulate = Tema.FRACO
	_vol = Tema.barra(0, 100, 1, 50, "SliderMenta")
	_vol.value_changed.connect(func(v: float) -> void: Spotify.volume(int(v)))
	_linha_vol = Tema.linha(8, [ic, _vol])
	c.add_child(_linha_vol)
	_corpo = Tema.coluna(8)
	miolo.add_child(_corpo)
	if Spotify.outro:
		_corpo.add_child(Tema.texto("Acompanhando qualquer tocador do computador. O volume e a playlist ficam lá no aplicativo dele.", 13))
		var volta := Tema.botao("Usar o Spotify", "musica")
		volta.name = "UsarSpotify"
		volta.pressed.connect(func() -> void:
			Som.faz("clique")
			Spotify.conecta())
		_corpo.add_child(volta)
	else:
		_corpo.add_child(Tema.texto("Escolha a música ou a playlist no próprio Spotify. Ela aparece aqui na hora.", 13))
		var abre := Tema.botao("Escolher no Spotify", "abrir")
		abre.name = "Escolher"
		abre.pressed.connect(func() -> void:
			Som.faz("clique")
			Spotify.abre_spotify())
		_corpo.add_child(abre)
		_corpo.add_child(Tema.secao("Minhas playlists"))
		_listas = Tema.coluna(5)
		_corpo.add_child(_listas)
		_mostra_listas()
	_poe_rende(_corpo)
	var sair := Tema.botao("Parar de acompanhar" if Spotify.outro else "Desconectar do Spotify", "sair", "Fino")
	sair.name = "Desconectar"
	sair.pressed.connect(func() -> void: Spotify.desconecta())
	_corpo.add_child(sair)


## atalhos para as playlists da pessoa: um clique abre no Spotify
func _mostra_listas() -> void:
	Tema.limpa(_listas)
	for p: Dictionary in Spotify.playlists:
		var b := Tema.botao(p.nome, "tocar", "", "Abrir no Spotify")
		b.name = "lista_" + String(p.uri).get_slice(":", 2)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			Som.faz("clique")
			Spotify.abre_playlist(p.uri)
			recado.emit("Abrindo “%s” no Spotify. É só apertar o play lá." % p.nome))
		var x := Tema.botao("", "fechar", "Fino", "Tirar daqui (a playlist continua no Spotify)")
		x.pressed.connect(func() -> void:
			Spotify.playlists.erase(p)
			Cofre.mudou()
			_mostra_listas())
		_listas.add_child(Tema.linha(4, [b, x]))
	if not _nova:
		var m := Tema.botao("Guardar uma playlist", "mais", "Fino")
		m.name = "NovaLista"
		m.pressed.connect(func() -> void:
			Som.faz("clique")
			_nova = true
			_mostra_listas())
		_listas.add_child(m)
		return
	var link := LineEdit.new()
	link.name = "Link"
	link.placeholder_text = "Cole o link da playlist"
	var nome := LineEdit.new()
	nome.name = "NomeLista"
	nome.placeholder_text = "Nome (como você quiser)"
	nome.max_length = 40
	var g := Tema.botao("Guardar", "certo", "Menta")
	g.name = "GuardarLista"
	g.pressed.connect(func() -> void:
		if Spotify.guarda_playlist(nome.text, link.text):
			Som.faz("pronto")
			_nova = false
			_mostra_listas()
		else:
			Som.faz("nao")
			recado.emit("Esse link não parece ser de uma playlist do Spotify, ou ela já está na lista."))
	var c := Tema.botao("Cancelar", "", "Fino")
	c.pressed.connect(func() -> void:
		_nova = false
		_mostra_listas())
	_listas.add_child(Pecas.caixa([Tema.texto("No Spotify, clique nos três pontinhos da playlist, depois em Compartilhar e Copiar link.", 12), link, nome, Tema.linha(6, [g, c])]))


func _atualiza() -> void:
	_atualiza_rende()
	if _aviso and is_instance_valid(_aviso):
		_aviso.visible = Spotify.TEXTOS.has(Spotify.erro)
		_aviso_txt.text = Spotify.TEXTOS.get(Spotify.erro, "")
		_aviso_bt.text = "Abrir o Spotify"
		_aviso_bt.visible = Spotify.erro == "fechado"
	if _fase != Spotify.CONECTADO or _corpo == null:
		return
	var t := Spotify.toca
	var tem := not t.is_empty()
	_nome.text = t.nome if tem else "Nada tocando"
	_quem.text = t.artista + ("\n" + t.album if t.album != "" and t.album != t.nome else "") if tem else ("Dê o play no seu tocador." if Spotify.outro else "Dê o play em alguma música no Spotify.")
	_capa.poe(t.capa if tem else "")
	_play.icon = Icones.tex("pausar" if Spotify.tocando() else "tocar")
	_tempo.editable = Spotify.pode("posicao")
	for b: Array in [[_ant, "anterior"], [_pro, "proxima"], [_aleat, "aleatorio"], [_rep, "repete"]]:
		b[0].disabled = not Spotify.pode(b[1])
	_aleat.modulate = Tema.MENTA if tem and t.aleatorio else Color.WHITE
	_rep.modulate = Tema.MENTA if tem and t.repete != "off" else Color.WHITE
	_rep.icon = Icones.tex("repete_uma" if tem and t.repete == "track" else "repete")
	_linha_vol.visible = tem and t.volume >= 0
	if tem and t.volume >= 0 and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_vol.set_value_no_signal(t.volume)


static func _mmss(ms: float) -> String:
	var s := int(ms / 1000.0)
	return "%d:%02d" % [s / 60, s % 60]


func _process(_dt: float) -> void:
	if _fase != Spotify.CONECTADO or not is_visible_in_tree() or _tempo == null or not is_instance_valid(_tempo):
		return
	var t := Spotify.toca
	var dur: float = t.get("dur", 0.0)
	var p := Spotify.progresso()
	if _arrastando:
		p = _tempo.value / 1000.0 * dur
	elif dur > 0:
		_tempo.set_value_no_signal(p / dur * 1000.0)
	else:
		_tempo.set_value_no_signal(0)
	_t1.text = _mmss(p)
	_t2.text = _mmss(dur)
