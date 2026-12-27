class_name Carta
extends Button
## Cartãozinho com desenho e nome. Pode ser clicado ou arrastado para dentro da sala.

signal clicou
signal arrasta(etapa: int, onde: Vector2)     ## 0 começou, 1 mexeu, 2 soltou

var arrastavel := false
var selo: Selo
var chave := ""                    ## item da loja que este cartão mostra
var _ini := Vector2.INF
var _indo := false


func _init(desenho: Control, texto: String, tam: Vector2, dica := "") -> void:
	theme_type_variation = "Carta"
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = tam
	clip_contents = true
	tooltip_text = dica if dica != "" else texto
	var c := Tema.coluna(1)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 5)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	if desenho:
		desenho.size_flags_vertical = Control.SIZE_EXPAND_FILL
		desenho.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(desenho)
	if texto != "":
		var l := Tema.rotulo(texto, 11, Tema.CREME)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.clip_text = true
		if tam.x < 80:
			# cartão estreito: o nome pode usar duas linhas
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.max_lines_visible = 2
			l.custom_minimum_size.y = 27
			l.add_theme_constant_override("line_spacing", -3)
		c.add_child(l)


## etiqueta no canto de cima
func marca(s: Selo) -> Carta:
	if selo:
		selo.queue_free()
	selo = s
	add_child(s)
	s.position = Vector2(4, 4)
	return self


func do_item(c: String) -> Carta:
	chave = c
	marca(Selo.new())
	selo.do_item(c)
	return self


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_ini = e.global_position
			_indo = false
		elif _ini != Vector2.INF:
			_ini = Vector2.INF
			if _indo:
				_indo = false
				arrasta.emit(2, e.global_position)
			elif Rect2(Vector2.ZERO, size).has_point(e.position):
				clicou.emit()
	elif e is InputEventMouseMotion and _ini != Vector2.INF and arrastavel:
		if not _indo and e.global_position.distance_to(_ini) > 7:
			_indo = true
			arrasta.emit(0, e.global_position)
		if _indo:
			arrasta.emit(1, e.global_position)
