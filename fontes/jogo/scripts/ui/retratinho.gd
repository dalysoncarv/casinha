class_name Retratinho
extends Control
## Morador animado dentro de um painel.

var ficha := {}
var anim := "parado"
var vista := 0
var corte := Rect2(0, 0, 64, 64)       ## pedaço do quadro de 64x64 que aparece
var _tex: Texture2D
var _t := 0.0
var _q := 0


func _init(f: Dictionary = {}, c := Rect2(0, 0, 64, 64)) -> void:
	corte = c
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	resized.connect(queue_redraw)
	if not f.is_empty():
		mostra(f)


func mostra(f: Dictionary, a := "", v := -1) -> void:
	ficha = f
	if a != "" and a != anim:
		anim = a
		_t = 0
	if v >= 0:
		vista = v
	_tex = ImageTexture.create_from_image(BonecoArte.new(ficha).folha(anim, vista))
	queue_redraw()


func _process(dt: float) -> void:
	if not is_visible_in_tree() or _tex == null:
		return
	_t += dt
	var a: Array = BonecoArte.ANIMS[anim]
	var q := int(_t * a[1]) % int(a[0])
	if q != _q:
		_q = q
		queue_redraw()


func _draw() -> void:
	if _tex == null:
		return
	var fator := get_viewport().get_screen_transform().get_scale().x
	var k := maxf(floorf(minf(size.x / corte.size.x, size.y / corte.size.y) * fator), 1.0) / fator
	var s := corte.size * k
	var q := _q % int(BonecoArte.ANIMS[anim][0])
	var em := Vector2(q % BonecoArte.COLUNAS, q / BonecoArte.COLUNAS) * BonecoArte.Q
	draw_texture_rect_region(_tex, Rect2(((size - s) / 2.0).round(), s), Rect2(em + corte.position, corte.size))
