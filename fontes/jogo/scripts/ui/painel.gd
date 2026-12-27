class_name Painel
extends PanelContainer
## Base dos painéis da direita: título, botão de fechar e um miolo que rola.

signal quer_fechar
signal recado(texto: String)

const LARGURA := 344.0

var casa: Casa
var topo: HBoxContainer
var fixo: VBoxContainer         ## fica parado acima do que rola
var miolo: VBoxContainer
var rolo: ScrollContainer
var pe: VBoxContainer           ## fica parado embaixo do que rola


func _init(titulo: String, icone: String) -> void:
	custom_minimum_size.x = LARGURA
	var tudo := Tema.coluna(10)
	add_child(tudo)
	topo = Tema.linha(4)
	var ic := TextureRect.new()
	ic.texture = Icones.tex(icone)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(20, 20)
	ic.modulate = Tema.PESSEGO
	topo.add_child(ic)
	var t := Tema.rotulo(" " + titulo, 17, Tema.CREME, true)
	topo.add_child(t)
	topo.add_child(Tema.espaco())
	var x := Tema.botao("", "fechar", "Fino", "Fechar (Esc)")
	x.name = "Fechar"
	x.pressed.connect(func() -> void: quer_fechar.emit())
	topo.add_child(x)
	tudo.add_child(topo)
	fixo = Tema.coluna(8)
	tudo.add_child(fixo)
	rolo = ScrollContainer.new()
	rolo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tudo.add_child(rolo)
	var folga := MarginContainer.new()
	folga.add_theme_constant_override("margin_right", 6)
	folga.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolo.add_child(folga)
	miolo = Tema.coluna(10)
	miolo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	folga.add_child(miolo)
	pe = Tema.coluna(8)
	pe.visible = false
	tudo.add_child(pe)


## botão extra no cabeçalho, antes do X
func no_topo(b: Control) -> void:
	topo.add_child(b)
	topo.move_child(b, topo.get_child_count() - 2)


func abriu() -> void:
	pass


func fechou() -> void:
	pass


## fileira de abas; devolve os botões
func abas(nomes: Array, ao_trocar: Callable) -> Array[Button]:
	var l := Tema.linha(2)
	var fundo := PanelContainer.new()
	fundo.add_theme_stylebox_override("panel", Tema.caixa(Tema.ESCURO, 11, Tema.BORDA, 0, 3, 3))
	fundo.add_child(l)
	fixo.add_child(fundo)
	var grupo := ButtonGroup.new()
	var r: Array[Button] = []
	for k in nomes.size():
		var b := Tema.botao(nomes[k], "", "Aba")
		b.toggle_mode = true
		b.button_group = grupo
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			Som.faz("clique")
			ao_trocar.call(k))
		l.add_child(b)
		r.append(b)
	r[0].set_pressed_no_signal(true)
	return r


## acende uma aba (ou etiqueta) e apaga as outras, sem disparar o clique
static func acende(botoes: Array, k: int) -> void:
	for i in botoes.size():
		botoes[i].set_pressed_no_signal(i == k)
