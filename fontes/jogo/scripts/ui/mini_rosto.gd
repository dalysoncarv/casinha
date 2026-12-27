class_name MiniRosto
extends Control
## Miniatura do morador com uma opção trocada (este cabelo, aquele chapéu...).

var k := ""
var v := ""
var corte := Rect2(0, 0, 64, 64)
var _tex: Texture2D


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func desenha(painel: Painel) -> void:
	if not is_inside_tree():
		return
	var f: Dictionary = painel.call("ficha_atual").duplicate()
	f[k] = v
	if k in ["cabelo", "olhos", "rosto", "barba", "boca"]:
		# tira o que esconderia a opção
		f["chapeu"] = "nenhum"
		if k != "cabelo":
			f["oculos"] = "nenhum"
	if k == "costas":
		f["cabelo"] = "curto"
	_tex = ImageTexture.create_from_image(BonecoArte.new(f).retrato("parado", 0, 1 if k == "costas" else 0))
	queue_redraw()


func _draw() -> void:
	if _tex == null:
		return
	var fator := get_viewport().get_screen_transform().get_scale().x
	var n := maxf(floorf(minf(size.x / corte.size.x, size.y / corte.size.y) * fator), 1.0) / fator
	var s := corte.size * n
	draw_texture_rect_region(_tex, Rect2(((size - s) / 2.0).round(), s), corte)
