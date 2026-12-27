class_name Bolsa
extends PanelContainer
## O canto de cima: quantos fuxicos, o nível de aconchego e os cômodos da casa.

signal abrir(painel: String)

var casa: Casa
var _saldo: Label
var _nivel: Label
var _barra: Andamento
var _ico: TextureRect
var _vai := 0.0                    ## número que aparece, correndo atrás do saldo
var _veio := 0                     ## ganhos miúdos somados para um aviso só
var _espera := 0.0


func _init() -> void:
	name = "Bolsa"
	var s := Tema.caixa(Color("17112a"), 20, Tema.BORDA, 1, 12, 6)
	s.shadow_color = Color(0.06, 0.03, 0.14, 0.35)
	s.shadow_size = 10
	s.shadow_offset = Vector2(0, 3)
	add_theme_stylebox_override("panel", s)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_ico = TextureRect.new()
	_ico.texture = Icones.fuxico()
	_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_ico.custom_minimum_size = Vector2(24, 24)
	_ico.pivot_offset = Vector2(12, 12)
	_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_saldo = Tema.rotulo("0", 17, Tema.CREME, true)
	_saldo.name = "Saldo"
	_nivel = Tema.rotulo("Nível 1", 11, Tema.FRACO, true)
	_barra = Andamento.new(0, Tema.ROSA, 5)
	_barra.custom_minimum_size.x = 62
	var c := Tema.coluna(2, [_nivel, _barra])
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(Tema.linha(8, [_ico, _saldo, c]))
	get_child(0).mouse_filter = Control.MOUSE_FILTER_IGNORE
	Carteira.mudou.connect(atualiza)
	Carteira.recebeu.connect(_recebeu)


func comeca() -> void:
	_vai = Carteira.saldo
	atualiza()


func atualiza() -> void:
	_nivel.text = "Nível %d" % Carteira.nivel
	_barra.poe(Carteira.andamento())
	tooltip_text = "Seus fuxicos\nFaltam %s para o nível %d de aconchego" % [Carteira.formata(Carteira.para_nivel(Carteira.nivel + 1) - Carteira.ganho), Carteira.nivel + 1]


func _recebeu(n: int, origem: String) -> void:
	_veio += n
	if origem not in ["presenca", "musica"]:
		Som.faz("moeda")
		_espera = minf(_espera, 0.0)
		_pulinho()
	elif _espera <= 0:
		_espera = 0.4


func _pulinho() -> void:
	var t := create_tween()
	_ico.scale = Vector2(1.35, 1.35)
	_ico.rotation = -0.4
	t.set_parallel()
	t.tween_property(_ico, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(_ico, "rotation", 0.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(dt: float) -> void:
	_espera -= dt
	if _veio > 0 and _espera <= 0:
		if visible and is_inside_tree():
			_sobe("+%s" % Carteira.formata(_veio))
		_veio = 0
	if absf(_vai - Carteira.saldo) > 0.5:
		_vai = lerpf(_vai, Carteira.saldo, 1.0 - exp(-dt * 8.0))
		if absf(_vai - Carteira.saldo) < 1.0:
			_vai = Carteira.saldo
	var t := Carteira.formata(int(round(_vai)))
	if t != _saldo.text:
		_saldo.text = t
		reset_size()


func _sobe(t: String) -> void:
	var l := Tema.rotulo(t, 15, Tema.MENTA, true)
	l.add_theme_color_override("font_outline_color", Tema.ESCURO)
	l.add_theme_constant_override("outline_size", 6)
	l.top_level = true
	add_child(l)
	l.global_position = global_position + Vector2(size.x + 6, size.y / 2.0 - 11)
	var w := l.create_tween()
	w.tween_property(l, "global_position:y", l.global_position.y - 6, 0.25).set_ease(Tween.EASE_OUT)
	w.tween_interval(0.8)
	w.tween_property(l, "modulate:a", 0.0, 0.35)
	w.tween_callback(l.queue_free)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		accept_event()
		abrir.emit("loja")
