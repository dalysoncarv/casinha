class_name Mini
extends Control
## Desenho pequeno de um móvel, piso ou parede, com a cor escolhida.

var tipo := ""               ## móvel
var casca := ""              ## ou "piso_tabuas" / "parede_lisa"
var cor := ""
var giro := 0
var _tex: Texture2D          ## guardada aqui para não sumir da memória depois do desenho
static var _mat: ShaderMaterial
static var _mats := {}


func _init(t := "", c := "", de_casca := "") -> void:
	tipo = t
	cor = c
	casca = de_casca
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	resized.connect(queue_redraw)


func _ready() -> void:
	if casca != "":
		if not _mats.has(casca):
			var m := ShaderMaterial.new()
			m.shader = load("res://shaders/mini.gdshader")
			m.set_shader_parameter("dados", Dados.textura_casca(casca + "_pequena_dados"))
			_mats[casca] = m
		_tex = Dados.textura_casca(casca + "_pequena")
		material = _mats[casca]
		return
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://shaders/mini.gdshader")
		_mat.set_shader_parameter("dados", Dados.tex_dados)
	material = _mat


## tamanho de um pixel da arte, para cair sempre em pixels inteiros da tela
func _escala(caixa: Vector2) -> float:
	var fator := get_viewport().get_screen_transform().get_scale().x
	var cabe := minf(size.x / caixa.x, size.y / caixa.y)
	var k := floorf(cabe * fator)
	return minf(k, 5.0) / fator if k >= 1 else cabe


func _draw() -> void:
	if casca != "":
		var t := _tex
		var fator := get_viewport().get_screen_transform().get_scale().x
		var e := maxf(roundf(1.4 * fator), 1.0) / fator
		var meio := Vector2(t.get_size().x * (0.5 if casca.begins_with("piso") else 0.75), t.get_size().y * 0.5)
		var s := size / e
		draw_texture_rect_region(t, Rect2(Vector2.ZERO, size), Rect2((meio - s / 2.0).floor(), s), Color.html(cor) if cor != "" else Color.WHITE)
		return
	if tipo == "":
		return
	var cx := Dados.caixa(tipo, giro)
	var k := _escala(cx.size)
	var o := ((size - cx.size * k) / 2.0 - cx.position * k).round()
	draw_set_transform(o, 0, Vector2(k, k))
	var c := Color.html(cor if cor != "" else Dados.cor_fabrica(tipo))
	for f: Array in Dados.lado(tipo, giro).quadros[0]:
		draw_texture_rect_region(Dados.tex_moveis, Rect2(f[5], f[6], f[3], f[4]), Rect2(f[1], f[2], f[3], f[4]), c)
