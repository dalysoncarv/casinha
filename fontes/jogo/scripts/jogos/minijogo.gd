class_name MiniJogo
extends Control
## Base dos minijogos. Os desenhos em pixel usam um palco pequeno, ampliado por um número inteiro de pixels da tela.

signal acabou(bruto: float, pontos: int, frase: String)
signal placar(texto: String)

const PALCO := Vector2(200, 136)

var casa: Casa
var nivel := 0
var rodando := false
var k := 3.0                       ## tamanho de um pixel do palco na tela
var rato := PALCO / 2.0            ## mouse em pixels do palco
var _t := 0.0


func _init() -> void:
	custom_minimum_size = PALCO * 3.0
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	_mede()
	get_viewport().size_changed.connect(_mede)


func _mede() -> void:
	var fator := get_viewport().get_screen_transform().get_scale().x
	var vis := get_viewport_rect().size
	var cabe := minf((vis.x - 90.0) / PALCO.x, (vis.y - 190.0) / PALCO.y)
	k = maxf(floorf(minf(3.4, cabe) * fator), 1.0) / fator
	custom_minimum_size = PALCO * k
	queue_redraw()


func comeca(n := 0) -> void:
	nivel = n
	rodando = true
	_t = 0


## a pessoa quis parar: recebe pelo que já fez
func encerra() -> void:
	pass


func fim(bruto: float, pontos: int, frase: String) -> void:
	if rodando:
		rodando = false
		acabou.emit(bruto, pontos, frase)


func _no_palco(p: Vector2) -> Vector2:
	return p / k


func _palco() -> void:
	draw_set_transform(Vector2.ZERO, 0, Vector2(k, k))


## desenho da folha dos jogos com o canto em p
func _des(n: String, p: Vector2, cor := Color.WHITE, vira := false) -> void:
	var r := Figura.ret(n)
	var a := Rect2(p.round(), r.size)
	if vira:
		a.size.x = -a.size.x
	draw_texture_rect_region(Figura.folha(), a, r, cor)


func _escreve(t: String, p: Vector2, tam: int, cor := Tema.CREME, meio := false) -> void:
	draw_set_transform(Vector2.ZERO)
	var f := Tema.fonte(700)
	var o := p * k
	if meio:
		o.x -= f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x / 2.0
	draw_string_outline(f, o, t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 5, Color(0.09, 0.06, 0.16, 0.85))
	draw_string(f, o, t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)
	_palco()


## céu em faixas, com estrelas de noite
func _ceu(alto: float, noite: bool) -> void:
	var de := Color("2a2160") if noite else Color("7cc4ec")
	var ate := Color("6a4a94") if noite else Color("fbe3c0")
	for f in 9:
		draw_rect(Rect2(0, floorf(alto * f / 9.0), PALCO.x, ceilf(alto / 9.0) + 1), de.lerp(ate, f / 8.0))
	if noite:
		for e in 34:
			var p := Vector2(fmod(e * 61.8, PALCO.x), fmod(e * 37.7, alto * 0.75)).floor()
			draw_rect(Rect2(p, Vector2.ONE), Color(1, 1, 0.9, 0.35 + 0.5 * absf(sin(_t * 1.3 + e))))
	else:
		for n in 3:
			var x := fposmod(n * 83.0 + _t * (2.0 + n), PALCO.x + 60.0) - 40.0
			for b: Array in [[0, 3, 26, 4], [5, 0, 13, 4], [3, 5, 19, 3]]:
				draw_rect(Rect2(Vector2(x + b[0], 14 + n * 13 + b[1]).floor(), Vector2(b[2], b[3])), Color(1, 1, 1, 0.75))


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouse:
		rato = _no_palco(e.position)
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if rodando:
			_clique(e.pressed)


func _clique(_desce: bool) -> void:
	pass
