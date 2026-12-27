class_name PainelAjustes
extends Painel
## Som, janela e onde fica salvo.

signal tela_cheia
signal modo_mesa
signal restaurar(arquivo: String)

var _copias: VBoxContainer
var _certeza := ""

var _som: HSlider
var _cheia: Button


func _init() -> void:
	super("Ajustes", "ajustes")
	name = "PainelAjustes"
	miolo.add_child(Tema.secao("Barulhinhos do jogo"))
	var ic := TextureRect.new()
	ic.texture = Icones.tex("volume")
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(20, 20)
	_som = Tema.barra(0, 1, 0.05, 0.6)
	_som.value_changed.connect(func(v: float) -> void:
		Som.volume = v
		Som.faz("clique")
		Cofre.mudou())
	miolo.add_child(Tema.linha(10, [ic, _som]))
	miolo.add_child(Tema.texto("Não muda o volume do Spotify.", 13))
	miolo.add_child(HSeparator.new())
	miolo.add_child(Tema.secao("Câmera"))
	var menos := Tema.botao("", "menos", "", "Afastar (roda do mouse)")
	menos.pressed.connect(func() -> void: casa.aproxima(-1))
	var mais := Tema.botao("", "mais", "", "Aproximar (roda do mouse)")
	mais.pressed.connect(func() -> void: casa.aproxima(1))
	var cen := Tema.botao("Centralizar", "centro")
	cen.pressed.connect(func() -> void: casa.centraliza())
	for b: Button in [menos, mais, cen]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	miolo.add_child(Tema.linha(6, [menos, mais, cen]))
	miolo.add_child(HSeparator.new())
	miolo.add_child(Tema.secao("Janela"))
	_cheia = Tema.botao("Tela cheia (F11)", "cheia")
	_cheia.toggle_mode = true
	_cheia.pressed.connect(func() -> void: tela_cheia.emit())
	miolo.add_child(_cheia)
	var m := Tema.botao("Flutuar na área de trabalho", "mesa")
	m.pressed.connect(func() -> void: modo_mesa.emit())
	miolo.add_child(m)
	miolo.add_child(HSeparator.new())
	miolo.add_child(Tema.secao("Salvamento"))
	miolo.add_child(Tema.texto("Tudo é salvo sozinho, um instante depois de cada mudança. O progresso fica numa pasta separada do jogo: trocar o Casinha.exe por um mais novo não mexe nela.", 13))
	var p := Tema.botao("Abrir a pasta", "pasta")
	p.pressed.connect(func() -> void: OS.shell_open(ProjectSettings.globalize_path(Cofre.pasta)))
	miolo.add_child(p)
	var ver := Tema.botao("Cópias de segurança", "duplicar")
	ver.name = "VerCopias"
	ver.toggle_mode = true
	miolo.add_child(ver)
	_copias = Tema.coluna(6)
	_copias.visible = false
	ver.toggled.connect(func(sim: bool) -> void:
		Som.faz("clique")
		_certeza = ""
		_copias.visible = sim
		if sim:
			_lista())
	miolo.add_child(_copias)
	miolo.add_child(HSeparator.new())
	miolo.add_child(Tema.secao("Atalhos"))
	var g := Tema.grade(2, 4)
	for a: Array in [["D", "Decorar"], ["L", "Loja"], ["M", "Missões"], ["J", "Atividades"], ["R ou botão direito", "Girar"], ["Del", "Guardar na caixa"], ["Ctrl + D", "Fazer outro igual"], ["Ctrl + Z  /  Ctrl + Y", "Desfazer e refazer"], ["Espaço", "Tocar ou pausar"], ["Esc", "Cancelar ou fechar"], ["F11", "Tela cheia"], ["F10", "Área de trabalho"]]:
		g.add_child(Tema.rotulo(a[0], 13, Tema.PESSEGO))
		var t := Tema.rotulo(a[1], 13, Tema.FRACO)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.add_child(t)
	miolo.add_child(g)


func _lista() -> void:
	Tema.limpa(_copias)
	_copias.add_child(Tema.texto("O jogo guarda cópias sozinho: as 8 mais recentes, uma por dia dos últimos 14 dias e uma antes de cada atualização. Restaurar uma delas guarda o que você tem agora antes de trocar.", 12))
	var l := Cofre.copias.lista()
	if l.is_empty():
		_copias.add_child(Tema.texto("Ainda não há cópias.", 13, Tema.CREME))
	for c: Dictionary in l.slice(0, 14):
		var m: Dictionary = c.cab.get("mostra") if c.cab.get("mostra") is Dictionary else {}
		var q := Time.get_datetime_dict_from_unix_time(int(c.quando) + int(Time.get_time_zone_from_system().bias) * 60)
		var tx := Tema.coluna(0, [Tema.rotulo("%02d/%02d às %02d:%02d" % [q.day, q.month, q.hour, q.minute], 13, Tema.CREME, true),
			Tema.rotulo(("%s fuxicos, nível %d, %d peças" % [Carteira.formata(int(m.get("moedas", 0))), int(m.get("nivel", 1)), int(m.get("pecas", 0))]) if not m.is_empty() else "", 11, Tema.FRACO)])
		if c.nome.begins_with("antes_"):
			tx.add_child(Tema.rotulo("Antes de restaurar" if c.nome.begins_with("antes_de_restaurar") else ("Antes de um conflito" if c.nome.begins_with("antes_conflito") else "Antes da atualização"), 11, Tema.PESSEGO))
		tx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var certo: bool = _certeza == c.arquivo
		var b := Tema.botao("Tem certeza?" if certo else "Restaurar", "", "Destaque" if certo else "Etiqueta")
		b.name = "restaura_" + String(c.nome).get_basename().replace(".", "_")
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(func() -> void:
			Som.faz("clique")
			if _certeza == c.arquivo:
				restaurar.emit(c.arquivo)
			else:
				_certeza = c.arquivo
				_lista())
		_copias.add_child(Pecas.caixa([Tema.linha(8, [tx, b])]))


func abriu() -> void:
	_certeza = ""
	if _copias.visible:
		_lista()
	_som.set_value_no_signal(Som.volume)
	_cheia.set_pressed_no_signal(DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN])
