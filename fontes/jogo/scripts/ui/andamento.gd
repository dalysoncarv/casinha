class_name Andamento
extends Control
## Barrinha de quanto falta. Anda suave quando o valor muda.

var valor := 0.0
var cor := Tema.PESSEGO
var texto := ""
var _mostra := -1.0


func _init(v := 0.0, c := Tema.PESSEGO, alt := 8.0, t := "") -> void:
	valor = v
	cor = c
	texto = t
	custom_minimum_size.y = alt
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func poe(v: float, t := "") -> void:
	valor = clampf(v, 0, 1)
	texto = t
	queue_redraw()


func _process(dt: float) -> void:
	if _mostra < 0:
		_mostra = valor
	elif absf(_mostra - valor) > 0.001:
		_mostra = lerpf(_mostra, valor, 1.0 - exp(-dt * 9.0))
		queue_redraw()


func _draw() -> void:
	var r := size.y / 2.0
	var v := clampf(valor if _mostra < 0 else _mostra, 0, 1)
	_pilula(size.x, r, Tema.ESCURO)
	if v > 0.004:
		_pilula(maxf(size.x * v, size.y), r, cor)
	if texto != "":
		var f := Tema.fonte(700)
		draw_string(f, Vector2(0, (size.y + f.get_ascent(11) - f.get_descent(11)) / 2.0), texto, HORIZONTAL_ALIGNMENT_CENTER, size.x, 11, Tema.CREME)


func _pilula(larg: float, r: float, c: Color) -> void:
	draw_circle(Vector2(r, r), r, c, true, -1, true)
	draw_circle(Vector2(larg - r, r), r, c, true, -1, true)
	draw_rect(Rect2(r, 0, larg - r * 2, r * 2), c)
