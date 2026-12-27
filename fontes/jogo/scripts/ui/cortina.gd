class_name Cortina
extends Control
## Janelinha no meio da tela, com o resto escurecido. Base da tela de volta, dos avisos e dos minijogos.

signal fechou

var cartao: PanelContainer
var miolo: VBoxContainer
var fecha_com_esc := true
var _fundo: ColorRect
var _indo := false


func _init(larg := 420.0) -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_fundo = ColorRect.new()
	_fundo.color = Color(0.06, 0.035, 0.13, 0.6)
	_fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fundo)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	cartao = PanelContainer.new()
	var s := Tema.caixa(Color(Tema.FUNDO, 0.99), 20, Tema.BORDA, 1, 22, 20)
	s.shadow_color = Color(0.04, 0.02, 0.1, 0.5)
	s.shadow_size = 22
	s.shadow_offset = Vector2(0, 8)
	cartao.add_theme_stylebox_override("panel", s)
	cartao.custom_minimum_size.x = larg
	c.add_child(cartao)
	miolo = Tema.coluna(12)
	cartao.add_child(miolo)


func _ready() -> void:
	modulate.a = 0
	var t := create_tween().set_parallel()
	t.tween_property(self, "modulate:a", 1.0, 0.18)
	await get_tree().process_frame
	cartao.pivot_offset = cartao.size / 2.0
	cartao.scale = Vector2(0.94, 0.94)
	create_tween().tween_property(cartao, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func fecha() -> void:
	if _indo:
		return
	_indo = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	fechou.emit()
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.15)
	t.tween_callback(queue_free)


## Esc apertado
func esc() -> void:
	if fecha_com_esc:
		fecha()


func titulo(t: String, tam := 21) -> Label:
	var l := Tema.rotulo(t, tam, Tema.CREME, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 60
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	miolo.add_child(l)
	return l


func fala(t: String, tam := 14, cor := Tema.FRACO) -> Label:
	var l := Tema.texto(t, tam, cor)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	miolo.add_child(l)
	return l


func botoes(l: Array) -> HBoxContainer:
	var h := Tema.linha(8, l)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	miolo.add_child(h)
	return h
