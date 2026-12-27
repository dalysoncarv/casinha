class_name Tema
extends RefCounted
## Cores, letras e pecinhas de tela usadas em todos os painéis.

const FUNDO := Color("2b2140")
const FUNDO2 := Color("362a52")
const FUNDO3 := Color("45376a")
const ESCURO := Color("1f1730")
const BORDA := Color("4f4075")
const CREME := Color("f8efe0")
const FRACO := Color("b9aecb")
const PESSEGO := Color("ffb36b")
const MENTA := Color("7fe0b0")
const ROSA := Color("ff8a9a")

static var _fontes := {}


static func fonte(peso := 400) -> Font:
	if not _fontes.has(peso):
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Segoe UI", "Arial", "sans-serif"])
		f.font_weight = peso
		f.generate_mipmaps = false
		f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
		_fontes[peso] = f
	return _fontes[peso]


static func caixa(cor: Color, raio := 10, borda := Color.TRANSPARENT, larg := 0, mx := 10, my := 6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.set_corner_radius_all(raio)
	s.corner_detail = 6
	if larg > 0:
		s.set_border_width_all(larg)
		s.border_color = borda
	s.content_margin_left = mx
	s.content_margin_right = mx
	s.content_margin_top = my
	s.content_margin_bottom = my
	return s


static func cria() -> Theme:
	var t := Theme.new()
	t.default_font = fonte(400)
	t.default_font_size = 14
	var pn := caixa(Color(FUNDO, 0.97), 16, BORDA, 1, 14, 12)
	pn.shadow_color = Color(0.06, 0.03, 0.14, 0.32)
	pn.shadow_size = 12
	pn.shadow_offset = Vector2(0, 4)
	t.set_stylebox("panel", "PanelContainer", pn)
	t.set_color("font_color", "Label", CREME)

	_botao(t, "Button", FUNDO3, FUNDO3.lightened(0.1), PESSEGO, CREME, 10, 11, 6)
	_botao(t, "Fino", Color(1, 1, 1, 0), Color(1, 1, 1, 0.09), Color(1, 1, 1, 0.16), CREME, 10, 7, 5, CREME)
	_botao(t, "Destaque", PESSEGO, PESSEGO.lightened(0.18), PESSEGO.darkened(0.12), Color("3a2030"), 11, 14, 8)
	_botao(t, "Menta", MENTA, MENTA.lightened(0.2), MENTA.darkened(0.12), Color("16352a"), 11, 14, 8)
	_botao(t, "Aba", Color(1, 1, 1, 0), Color(1, 1, 1, 0.08), CREME, FRACO, 9, 10, 5)
	_botao(t, "Etiqueta", FUNDO2, FUNDO3, PESSEGO, CREME, 13, 10, 3)
	_botao(t, "Doca", Color(1, 1, 1, 0), Color(1, 1, 1, 0.1), PESSEGO, CREME, 13, 6, 6)
	_botao(t, "Carta", FUNDO2, FUNDO3, FUNDO3, CREME, 11, 4, 4, CREME)
	for e in ["pressed", "hover_pressed"]:
		var s := caixa(Color("54406e"), 11, PESSEGO, 2, 4, 4)
		t.set_stylebox(e, "Carta", s)
	t.set_font_size("font_size", "Etiqueta", 13)
	t.set_font_size("font_size", "Aba", 13)

	t.set_stylebox("normal", "LineEdit", caixa(ESCURO, 9, BORDA, 1, 10, 6))
	t.set_stylebox("focus", "LineEdit", caixa(Color(0, 0, 0, 0), 9, PESSEGO, 2, 10, 6))
	t.set_stylebox("read_only", "LineEdit", caixa(ESCURO, 9, BORDA, 1, 10, 6))
	t.set_color("font_color", "LineEdit", CREME)
	t.set_color("font_uneditable_color", "LineEdit", CREME)
	t.set_color("font_placeholder_color", "LineEdit", Color(FRACO, 0.6))
	t.set_color("caret_color", "LineEdit", PESSEGO)
	t.set_color("selection_color", "LineEdit", Color(PESSEGO, 0.4))

	var trilho := caixa(ESCURO, 4, BORDA, 0, 0, 3)
	t.set_stylebox("slider", "HSlider", trilho)
	t.set_stylebox("grabber_area", "HSlider", caixa(PESSEGO, 4, BORDA, 0, 0, 3))
	t.set_stylebox("grabber_area_highlight", "HSlider", caixa(PESSEGO.lightened(0.2), 4, BORDA, 0, 0, 3))
	for n in ["grabber", "grabber_highlight", "grabber_disabled"]:
		t.set_icon(n, "HSlider", Icones.bola(16, CREME))
	t.set_type_variation("SliderMenta", "HSlider")
	t.set_stylebox("grabber_area", "SliderMenta", caixa(MENTA, 4, BORDA, 0, 0, 3))
	t.set_stylebox("grabber_area_highlight", "SliderMenta", caixa(MENTA.lightened(0.2), 4, BORDA, 0, 0, 3))

	t.set_stylebox("scroll", "VScrollBar", caixa(Color(0, 0, 0, 0), 3, BORDA, 0, 3, 0))
	t.set_stylebox("grabber", "VScrollBar", caixa(FUNDO3, 3, BORDA, 0, 3, 3))
	t.set_stylebox("grabber_highlight", "VScrollBar", caixa(FUNDO3.lightened(0.2), 3, BORDA, 0, 3, 3))
	t.set_stylebox("grabber_pressed", "VScrollBar", caixa(PESSEGO, 3, BORDA, 0, 3, 3))

	t.set_stylebox("panel", "TooltipPanel", caixa(ESCURO, 8, BORDA, 1, 9, 5))
	t.set_color("font_color", "TooltipLabel", CREME)
	t.set_font_size("font_size", "TooltipLabel", 13)
	t.set_stylebox("panel", "PopupPanel", caixa(FUNDO, 12, BORDA, 1, 10, 10))
	t.set_stylebox("separator", "HSeparator", _linha())
	return t


static func _linha() -> StyleBoxLine:
	var l := StyleBoxLine.new()
	l.color = Color(BORDA, 0.6)
	return l


static func _botao(t: Theme, nome: String, normal: Color, passa: Color, aperta: Color, letra: Color, raio: int, mx: int, my: int, letra_aperta := Color("3a2030")) -> void:
	if nome != "Button":
		t.set_type_variation(nome, "Button")
	t.set_stylebox("normal", nome, caixa(normal, raio, BORDA, 0, mx, my))
	t.set_stylebox("hover", nome, caixa(passa, raio, BORDA, 0, mx, my))
	t.set_stylebox("pressed", nome, caixa(aperta, raio, BORDA, 0, mx, my))
	t.set_stylebox("hover_pressed", nome, caixa(aperta.lightened(0.08), raio, BORDA, 0, mx, my))
	t.set_stylebox("disabled", nome, caixa(Color(normal, normal.a * 0.4), raio, BORDA, 0, mx, my))
	t.set_stylebox("focus", nome, StyleBoxEmpty.new())
	for p in ["font", "icon"]:
		t.set_color(p + ("_normal_color" if p == "icon" else "_color"), nome, letra)
		t.set_color(p + "_hover_color", nome, letra if letra != FRACO else CREME)
		t.set_color(p + "_focus_color", nome, letra)
		t.set_color(p + "_pressed_color", nome, letra_aperta)
		t.set_color(p + "_hover_pressed_color", nome, letra_aperta)
		t.set_color(p + "_disabled_color", nome, Color(letra, 0.35))
	t.set_constant("icon_max_width", nome, 18)
	t.set_constant("h_separation", nome, 6)
	t.set_font("font", nome, fonte(600))
	t.set_font_size("font_size", nome, 14)


# ---------------------------------------------------------------- pecinhas
static func botao(texto := "", icone := "", tipo := "", dica := "") -> Button:
	var b := Button.new()
	b.text = texto
	if icone != "":
		b.icon = Icones.tex(icone)
	if tipo != "":
		b.theme_type_variation = tipo
	b.tooltip_text = dica
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if texto == "":
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return b


static func rotulo(texto: String, tam := 14, cor := CREME, forte := false) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	if forte:
		l.add_theme_font_override("font", fonte(700))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## botão com o desenho em cima e o nome embaixo
static func botao_alto(nome: String, icone: String, tipo: String, tam: Vector2, letra := 11, desenho := 22.0) -> Button:
	var b := botao("", "", tipo)
	b.custom_minimum_size = tam
	var i := TextureRect.new()
	i.texture = Icones.tex(icone)
	i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	i.custom_minimum_size = Vector2(desenho, desenho)
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := rotulo(nome, letra, Color.WHITE)
	l.add_theme_font_override("font", fonte(600))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var c := coluna(2, [i, l])
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.add_child(c)
	var pinta := func() -> void: c.modulate = Color("3a2030") if b.button_pressed else CREME
	b.draw.connect(pinta)
	return b


## texto que quebra linha
static func texto(t: String, tam := 14, cor := FRACO) -> Label:
	var l := rotulo(t, tam, cor)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 60
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


static func secao(t: String) -> Label:
	var l := rotulo(t, 13, FRACO, true)
	return l


static func linha(sep := 8, filhos: Array = []) -> HBoxContainer:
	var c := HBoxContainer.new()
	c.add_theme_constant_override("separation", sep)
	for f: Control in filhos:
		c.add_child(f)
	return c


static func coluna(sep := 8, filhos: Array = []) -> VBoxContainer:
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", sep)
	for f: Control in filhos:
		c.add_child(f)
	return c


static func grade(colunas: int, sep := 8) -> GridContainer:
	var g := GridContainer.new()
	g.columns = colunas
	g.add_theme_constant_override("h_separation", sep)
	g.add_theme_constant_override("v_separation", sep)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return g


static func espaco() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func barra(minimo: float, maximo: float, passo: float, valor: float, tipo := "") -> HSlider:
	var s := HSlider.new()
	s.min_value = minimo
	s.max_value = maximo
	s.step = passo
	s.set_value_no_signal(valor)
	s.focus_mode = Control.FOCUS_NONE
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.scrollable = false
	s.custom_minimum_size.y = 20
	if tipo != "":
		s.theme_type_variation = tipo
	return s


static func limpa(c: Node) -> void:
	for f in c.get_children():
		c.remove_child(f)
		f.queue_free()
