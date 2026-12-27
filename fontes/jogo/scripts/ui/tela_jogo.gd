class_name TelaJogo
extends Cortina
## Onde os minijogos acontecem: começo com as regras, a partida e o resultado.

const COMO := {
	"memoria": "Vire duas cartas por vez e ache os pares de móveis. Quanto menos jogadas, mais fuxicos.",
	"caju": "Mova o mouse (ou use as setas) e pegue os cajus por um minuto. O dourado vale três. Cacto derruba dois.",
	"mudanca": "Arraste as caixas para o caminhão. Fileira ou coluna cheia sai. Jogue sem pressa e pare quando quiser.",
	"pesca": "Clique na água, espere a boia afundar e clique de novo. Depois segure o botão para manter o peixe na faixa. São cinco iscas.",
}

var qual := ""
var casa: Casa
var jogo: MiniJogo
var _placar: Label
var _quadro: Control
var _por_cima: PanelContainer
var _parar: Button
var _ultimo_nivel := 0


func _init(j: String, c: Casa) -> void:
	super(300)
	name = "TelaJogo"
	qual = j
	casa = c
	fecha_com_esc = false
	var x: Dictionary = Jogos.LISTA[j]
	_placar = Tema.rotulo("", 14, Tema.PESSEGO, true)
	var f := Tema.botao("", "fechar", "Fino", "Sair (Esc)")
	f.name = "Fechar"
	f.pressed.connect(esc)
	_parar = Tema.botao("Terminar", "certo", "", "Parar agora e receber pelo que já fez")
	_parar.name = "Terminar"
	_parar.visible = false
	_parar.pressed.connect(func() -> void: jogo.encerra())
	miolo.add_child(Tema.linha(8, [Pecas.icone(x.icone, 22), Tema.rotulo(x.nome, 18, Tema.CREME, true), Tema.espaco(), _placar, _parar, f]))
	jogo = {"memoria": JogoMemoria, "caju": JogoCaju, "mudanca": JogoMudanca, "pesca": JogoPesca}[j].new()
	jogo.casa = c
	jogo.placar.connect(func(t: String) -> void: _placar.text = t)
	jogo.acabou.connect(_acabou)
	_quadro = MarginContainer.new()
	_quadro.add_child(jogo)
	miolo.add_child(_quadro)
	_por_cima = PanelContainer.new()
	_por_cima.add_theme_stylebox_override("panel", Tema.caixa(Color(Tema.ESCURO, 0.86), 12, Tema.BORDA, 0, 30, 24))
	_quadro.add_child(_por_cima)
	_comeco()


func _capa(filhos: Array) -> void:
	Tema.limpa(_por_cima)
	var c := Tema.coluna(12, filhos)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	_por_cima.add_child(c)
	_por_cima.visible = true
	_parar.visible = false


func _meio(t: String, tam: int, cor := Tema.CREME, forte := false) -> Label:
	var l := Tema.texto(t, tam, cor)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if forte:
		l.add_theme_font_override("font", Tema.fonte(700))
	return l


func _comeco() -> void:
	_placar.text = ""
	var l := [_meio(COMO[qual], 16)]
	l.append_array(_convites("Começar"))
	_capa(l)


## botões para jogar (na Memória, um por dificuldade), com o aviso de quanto rende
func _convites(texto: String) -> Array:
	var h := Tema.linha(8)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	if qual == "memoria":
		for n in Jogos.MEMORIA.size():
			var b := Tema.botao(Jogos.MEMORIA[n][0], "", "Destaque" if n == _ultimo_nivel else "")
			b.name = "nivel_%d" % n
			b.custom_minimum_size = Vector2(104, 40)
			b.pressed.connect(_joga.bind(n))
			h.add_child(b)
	else:
		var b := Tema.botao(texto, "tocar", "Destaque")
		b.name = "Comecar"
		b.custom_minimum_size = Vector2(170, 42)
		b.pressed.connect(_joga.bind(0))
		h.add_child(b)
	var r := [h]
	var f := Jogos.fator(qual)
	if f < 1:
		r.append(_meio("Você já jogou bastante este hoje: a próxima rodada rende %d%%." % int(f * 100), 13))
	return r


func _joga(n: int) -> void:
	Som.faz("clique")
	_ultimo_nivel = n
	_por_cima.visible = false
	_parar.visible = qual != "memoria"
	jogo.comeca(n)


func _acabou(bruto: float, pontos: int, frase: String) -> void:
	_parar.visible = false
	if frase == "":                    # saiu sem terminar: não conta como rodada
		return
	var era := Jogos.recorde(qual)
	var v := Jogos.fim(qual, bruto, pontos)
	if v > 0:
		Som.faz("premio")
	if _indo:
		return
	var h := Tema.linha(8, [Pecas.icone("fuxico", 34), Tema.rotulo("+%d" % v, 30, Tema.CREME, true)])
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	var l := [_meio(frase, 18, Tema.CREME, true), h]
	if pontos > era and era > 0:
		l.append(_meio("Novo recorde! Antes era %s." % Jogos.fala_recorde(qual, era), 14, Tema.MENTA))
	l.append_array(_convites("Jogar de novo"))
	var s := Tema.botao("Voltar para casa", "casa", "Fino")
	s.name = "Sair"
	s.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	s.pressed.connect(fecha)
	l.append(s)
	_capa(l)


## Esc ou X: no meio da partida, termina e recebe; na capa, sai
func esc() -> void:
	if jogo.rodando and qual != "memoria":
		jogo.encerra()
	else:
		jogo.rodando = false
		fecha()
