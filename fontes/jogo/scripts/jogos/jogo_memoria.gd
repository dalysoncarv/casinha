class_name JogoMemoria
extends MiniJogo
## Memória: os pares são móveis da casinha, cada par com a sua cor.

const FOLGA := 5.0

var cartas: Array[CartaMemoria] = []
var viradas: Array[CartaMemoria] = []
var jogadas := 0
var achados := 0
var _espera := 0.0


class CartaMemoria extends Control:
	signal clicou
	var qual := 0
	var aberta := false
	var achada := false
	var _des: Mini
	var _em_cima := false
	static var _verso: StyleBoxFlat
	static var _frente: StyleBoxFlat
	static var _certa: StyleBoxFlat

	func _init(tipo: String, cor: String, q: int) -> void:
		qual = q
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		if _verso == null:
			_verso = Tema.caixa(Color("5b4790"), 9, Color("7a63b8"), 2, 0, 0)
			_frente = Tema.caixa(Color("efe2cf"), 9, Tema.PESSEGO, 2, 0, 0)
			_certa = Tema.caixa(Color("d3ecd9"), 9, Tema.MENTA, 2, 0, 0)
		_des = Mini.new(tipo, cor)
		_des.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
		_des.visible = false
		add_child(_des)
		mouse_entered.connect(func() -> void: _em_cima = true; queue_redraw())
		mouse_exited.connect(func() -> void: _em_cima = false; queue_redraw())

	func vira(abre: bool) -> void:
		aberta = abre
		pivot_offset = size / 2.0
		var t := create_tween()
		t.tween_property(self, "scale:x", 0.04, 0.09).set_ease(Tween.EASE_IN)
		t.tween_callback(func() -> void:
			_des.visible = abre
			queue_redraw())
		t.tween_property(self, "scale:x", 1.0, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func acha() -> void:
		achada = true
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		pivot_offset = size / 2.0
		queue_redraw()
		var t := create_tween()
		t.tween_property(self, "scale", Vector2(1.1, 1.1), 0.1)
		t.tween_property(self, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		if _des.visible:
			draw_style_box(_certa if achada else _frente, r)
			return
		draw_style_box(_verso, r)
		var l := minf(size.x, size.y) * (0.5 if _em_cima else 0.42)
		draw_texture_rect(Icones.fuxico(), Rect2((size - Vector2(l, l)) / 2.0, Vector2(l, l)), false, Color(1, 1, 1, 0.95 if _em_cima else 0.8))

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
			accept_event()
			clicou.emit()


func comeca(n := 0) -> void:
	super(n)
	Tema.limpa(self)
	cartas.clear()
	viradas.clear()
	jogadas = 0
	achados = 0
	_espera = 0
	var pares: int = Jogos.MEMORIA[n][1]
	var col: int = Jogos.MEMORIA[n][2]
	var tipos := Dados.ordem.filter(func(t: String) -> bool:
		var c := Dados.caixa(t, 0).size
		return c.x <= 58 and c.y <= 58 and maxf(c.x, c.y) >= 24)
	tipos.shuffle()
	var ordem := []
	for p in pares:
		var fab := Dados.cor_fabrica(tipos[p])
		var cor: String = Dados.PALETA.pick_random() if fab != "" and randf() < 0.6 else fab
		for _v in 2:
			ordem.append([tipos[p], cor, p])
	ordem.shuffle()
	for o: Array in ordem:
		var c := CartaMemoria.new(o[0], o[1], o[2])
		c.clicou.connect(_escolhe.bind(c))
		add_child(c)
		cartas.append(c)
	_arruma(col)
	_mostra_placar()


func _mede() -> void:
	super()
	if not cartas.is_empty():
		_arruma(Jogos.MEMORIA[nivel][2])


func _arruma(col: int) -> void:
	var area := custom_minimum_size
	var lin := cartas.size() / col
	var t := Vector2((area.x - FOLGA * (col - 1)) / col, (area.y - FOLGA * (lin - 1)) / lin)
	var l := Vector2(minf(t.x, t.y * 1.15), t.y)
	var sobra := (area.x - (l.x + FOLGA) * col + FOLGA) / 2.0
	for i in cartas.size():
		cartas[i].size = l
		cartas[i].position = Vector2(sobra + (i % col) * (l.x + FOLGA), (i / col) * (l.y + FOLGA)).round()


func _mostra_placar() -> void:
	placar.emit("Pares: %d de %d   ·   Jogadas: %d" % [achados, cartas.size() / 2, jogadas])


func _escolhe(c: CartaMemoria) -> void:
	if not rodando or c.aberta or c.achada:
		return
	if viradas.size() == 2:
		_fecha()
	Som.faz("vira")
	c.vira(true)
	viradas.append(c)
	if viradas.size() < 2:
		return
	jogadas += 1
	if viradas[0].qual == viradas[1].qual:
		achados += 1
		for v in viradas:
			v.acha()
		viradas.clear()
		Som.faz("par")
	else:
		_espera = 0.95
	_mostra_placar()
	if achados * 2 == cartas.size():
		await get_tree().create_timer(0.7).timeout
		Missoes.conta("memoria")
		var e := Jogos.estrelas_memoria(achados, jogadas)
		fim(Jogos.premio_memoria(nivel, jogadas), achados * 100 / maxi(jogadas, 1), "%s Você achou tudo em %d jogadas." % [["", "Conseguiu!", "Muito bem!", "Que memória!"][e], jogadas])


func _fecha() -> void:
	for v in viradas:
		v.vira(false)
	viradas.clear()
	_espera = 0


func _process(dt: float) -> void:
	if _espera > 0:
		_espera -= dt
		if _espera <= 0:
			_fecha()


func encerra() -> void:
	fim(0, 0, "")
