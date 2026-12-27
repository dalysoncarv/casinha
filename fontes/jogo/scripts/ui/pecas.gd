class_name Pecas
extends RefCounted
## Pecinhas repetidas nas telas de loja, missões e atividades.


static func caixa(filhos: Array, cor := Tema.FUNDO2, raio := 12, folga := 10) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Tema.caixa(cor, raio, Tema.BORDA, 0, folga, folga - 1))
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_child(filhos[0] if filhos.size() == 1 else Tema.coluna(8, filhos))
	return p


static func icone(nome: String, tam := 20.0, cor := Tema.PESSEGO) -> TextureRect:
	var i := TextureRect.new()
	i.texture = Icones.fuxico() if nome == "fuxico" else Icones.tex(nome)
	i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	i.custom_minimum_size = Vector2(tam, tam)
	i.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if nome != "fuxico":
		i.modulate = cor
	return i


## botão com texto, o fuxico e um número
static func botao_preco(texto: String, valor: int, pode := true, tipo := "Destaque") -> Button:
	var b := Tema.botao("", "", tipo)
	b.disabled = not pode
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var l := Tema.linha(5)
	l.alignment = BoxContainer.ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tinta := Color("3a2030") if pode else Tema.FRACO
	if texto != "":
		l.add_child(Tema.rotulo(texto, 14, tinta, true))
	l.add_child(icone("fuxico", 17))
	l.add_child(Tema.rotulo(Carteira.formata(valor), 14, tinta, true))
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.add_child(l)
	b.custom_minimum_size = l.get_combined_minimum_size() + Vector2(22, 14)
	b.set_meta("valor", valor)
	return b


## rostinho parado de um morador
static func rosto(f: Dictionary, tam := 40.0) -> Retratinho:
	var r := Retratinho.new(f, PainelMoradores.CABECA)
	r.set_process(false)
	r.custom_minimum_size = Vector2(tam, tam)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return r


static func coracoes(n: int, de := 10, tam := 12.0) -> HBoxContainer:
	var l := Tema.linha(1)
	for k in de:
		l.add_child(icone("coracao_cheio" if k < n else "coracao", tam, Tema.ROSA if k < n else Tema.BORDA))
	return l
