class_name Paleta
extends HFlowContainer
## Fileira de bolinhas de cor, com uma no fim para escolher qualquer cor.

signal escolheu(cor: String)

var cor := ""
var cores: Array[String] = []
var lado := 26.0
var _livre: Popup


class Bolinha extends Control:
	var dona: Paleta
	var cor := ""            ## vazio = "outra cor"
	var _em_cima := false

	func _init() -> void:
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(func() -> void: _em_cima = true; queue_redraw())
		mouse_exited.connect(func() -> void: _em_cima = false; queue_redraw())

	func _draw() -> void:
		var c := size / 2.0
		var r := size.x / 2.0 - 3.0 + (1.2 if _em_cima else 0.0)
		var marcada := cor == dona.cor if cor != "" else (dona.cor != "" and not dona.cores.has(dona.cor))
		if marcada:
			draw_circle(c, r + 3.0, Tema.PESSEGO, true, -1, true)
			draw_circle(c, r + 1.2, Tema.FUNDO, true, -1, true)
		if cor != "":
			draw_circle(c, r, Color.html(cor), true, -1, true)
		else:
			for k in 24:
				var a := TAU * k / 24.0
				draw_colored_polygon(PackedVector2Array([c, c + Vector2.from_angle(a) * r, c + Vector2.from_angle(a + TAU / 23.0) * r]), Color.from_hsv(k / 24.0, 0.62, 0.98))
			draw_circle(c, r * 0.42, Color.html(dona.cor) if marcada else Tema.CREME, true, -1, true)

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
			accept_event()
			if cor != "":
				dona._escolhe(cor)
			else:
				dona._abre_livre(self)


func _init(lista: Array[String], atual := "", com_livre := true, tam := 26.0) -> void:
	cores = lista
	cor = atual
	lado = tam
	add_theme_constant_override("h_separation", 2)
	add_theme_constant_override("v_separation", 2)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for c in lista + ([""] as Array[String] if com_livre else [] as Array[String]):
		var b := Bolinha.new()
		b.dona = self
		b.cor = c
		b.custom_minimum_size = Vector2(lado, lado)
		if c == "":
			b.tooltip_text = "Outra cor"
		add_child(b)


func marca(c: String) -> void:
	cor = c
	for b in get_children():
		if b is Bolinha:
			b.queue_redraw()


func _escolhe(c: String) -> void:
	marca(c)
	Som.faz("tinta", 0.08)
	escolheu.emit(c)


func _abre_livre(b: Control) -> void:
	if _livre == null:
		_livre = PopupPanel.new()
		var p := ColorPicker.new()
		p.edit_alpha = false
		p.can_add_swatches = false
		p.presets_visible = false
		p.sampler_visible = false
		p.color_modes_visible = false
		p.sliders_visible = false
		p.hex_visible = false
		p.picker_shape = ColorPicker.SHAPE_HSV_RECTANGLE
		p.color = Color.html(cor) if cor != "" else Color.WHITE
		p.color_changed.connect(func(c: Color) -> void:
			marca(c.to_html(false))
			escolheu.emit(cor))
		_livre.add_child(p)
		add_child(_livre)
	var g := b.get_global_rect()
	_livre.popup(Rect2i(Vector2i(int(g.position.x) - 250, int(g.position.y) + 30), Vector2i(240, 220)))
