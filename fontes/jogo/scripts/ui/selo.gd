class_name Selo
extends Control
## Etiquetinha: preço, desconto, "seu", cadeado... Desenhada de uma vez, para caber muitas na tela sem pesar.

static var _caixas := {}

var texto := ""
var icone := ""                    ## "fuxico" ou um ícone de linha
var cor := Tema.CREME
var borda := Tema.BORDA
var letra := 12


func _init(t := "", ic := "", c := Tema.CREME, b := Tema.BORDA, tam := 12) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	letra = tam
	poe(t, ic, c, b)


func poe(t: String, ic := "", c := Tema.CREME, b := Tema.BORDA) -> void:
	if t == texto and ic == icone and c == cor and b == borda and custom_minimum_size.x > 0:
		return
	texto = t
	icone = ic
	cor = c
	borda = b
	var larg := Tema.fonte(700).get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, letra).x if texto != "" else 0.0
	custom_minimum_size = Vector2(ceilf(larg) + (letra + 3.0 if icone != "" else 0.0) + 10.0, letra + 6.0)
	size = custom_minimum_size
	queue_redraw()


func _draw() -> void:
	var ch := str(borda)
	if not _caixas.has(ch):
		_caixas[ch] = Tema.caixa(Color(Tema.ESCURO, 0.92), 8, borda, 1, 0, 0)
	draw_style_box(_caixas[ch], Rect2(Vector2.ZERO, size))
	var x := 5.0
	if icone != "":
		var l := letra + 1.0
		draw_texture_rect(Icones.fuxico() if icone == "fuxico" else Icones.tex(icone), Rect2(x - 1, (size.y - l) / 2.0, l, l), false, Color.WHITE if icone == "fuxico" else cor)
		x += l + 1.0
	if texto != "":
		var f := Tema.fonte(700)
		draw_string(f, Vector2(x, (size.y + f.get_ascent(letra) - f.get_descent(letra)) / 2.0), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, letra, cor)


## a etiqueta de um item da loja
func do_item(chave: String) -> void:
	var p := Acervo.preco(chave)
	var raro := Precos.cor(chave) if Precos.raridade(chave) > 0 else Tema.BORDA
	if not chave.begins_with("movel:") and Acervo.tem(chave):
		poe("", "certo", Tema.MENTA, Color(Tema.MENTA, 0.5))
	elif p < 0:
		poe("Prêmio", "estrela", Precos.cor(chave), raro)
	else:
		poe(Carteira.formata(p), "fuxico", Tema.MENTA if Acervo.desconto(chave) > 0 else (Tema.CREME if Carteira.pode(p) else Tema.FRACO), raro)
