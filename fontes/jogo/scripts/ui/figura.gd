class_name Figura
extends Control
## Desenho em pixel da folha dos minijogos e da horta, sempre em pixels inteiros da tela.

static var _tex: Texture2D
static var _onde := {}

var nome := ""
var maximo := 6.0
var silhueta := false              ## só a sombra, para o que ainda não foi descoberto
var embaixo := false               ## encosta na base em vez de centralizar


func _init(n := "", tam := Vector2.ZERO) -> void:
	nome = n
	custom_minimum_size = tam
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	resized.connect(queue_redraw)


static func folha() -> Texture2D:
	if _tex == null:
		_tex = load("res://arte/jogos.png")
		_onde = JSON.parse_string(FileAccess.get_file_as_string("res://arte/jogos.json"))
	return _tex


static func ret(n: String) -> Rect2:
	folha()
	var r: Array = _onde.get(n, [0, 0, 1, 1])
	return Rect2(r[0], r[1], r[2], r[3])


func poe(n: String) -> void:
	if n != nome:
		nome = n
		queue_redraw()


func _draw() -> void:
	if nome == "":
		return
	var r := ret(nome)
	var fator := get_viewport().get_screen_transform().get_scale().x
	var k := clampf(floorf(minf(size.x / r.size.x, size.y / r.size.y) * fator), 1.0, maximo) / fator
	var s := r.size * k
	var p := ((size - s) / 2.0).round()
	if embaixo:
		p.y = size.y - s.y
	draw_texture_rect_region(folha(), Rect2(p, s), r, Color(0.09, 0.06, 0.16, 0.75) if silhueta else Color.WHITE)
