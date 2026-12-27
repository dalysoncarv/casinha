class_name TelaVolta
extends Cortina
## "Que bom que você voltou": quanto tempo passou com o jogo fechado e o que a casinha juntou.

var _n: Label
var _alvo := 0
var _vai := 0.0


func _init(casa: Casa) -> void:
	super(430)
	name = "TelaVolta"
	var p := Relogio.pendente
	_alvo = int(p.moedas)
	var cena := PanelContainer.new()
	cena.add_theme_stylebox_override("panel", Tema.caixa(Color("241a46"), 14, Tema.BORDA, 0, 10, 6))
	cena.custom_minimum_size.y = 172
	var l := Tema.linha(2)
	l.alignment = BoxContainer.ALIGNMENT_CENTER
	for k in mini(casa.fichas.size(), 4):
		var r := Retratinho.new(casa.fichas[k], Rect2(12, 8, 40, 52))
		r.mostra(casa.fichas[k], ["acenar", "feliz", "parado", "acenar"][k])
		r.custom_minimum_size = Vector2(96, 156)
		l.add_child(r)
	cena.add_child(l)
	miolo.add_child(cena)
	titulo("Que bom que você voltou!")
	fala("Você ficou fora %s. A casinha continuou por aqui e juntou:" % Relogio.fala(p.seg))
	var ic := TextureRect.new()
	ic.texture = Icones.fuxico()
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(38, 38)
	_n = Tema.rotulo("0", 32, Tema.CREME, true)
	_n.name = "Quanto"
	var h := Tema.linha(10, [ic, _n])
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	miolo.add_child(h)
	var horas: float = p.seg / 3600.0
	if horas > Relogio.LIMITE:
		fala("O cofrinho encheu: ele junta por até 7 dias. Pode sumir quando quiser, nada do que é seu se perde.", 13)
	elif horas > p.cheio:
		fala("As primeiras %d horas renderam inteiras; depois disso o cofrinho junta mais devagar. Na loja dá para aumentar." % int(p.cheio), 13)
	else:
		fala("A barraquinha rende %s fuxicos por hora." % str(snappedf(Relogio.por_hora(), 0.1)).replace(".", ",").trim_suffix(",0"), 13)
	var n := Horta.prontas()
	if n > 0:
		var x := Tema.linha(8, [Figura.new("planta_tomate_3", Vector2(30, 36)), Tema.rotulo("Tem %d %s no ponto na horta." % [n, "planta" if n == 1 else "plantas"], 14, Tema.MENTA)])
		x.alignment = BoxContainer.ALIGNMENT_CENTER
		miolo.add_child(x)
	var b := Tema.botao("Receber", "", "Destaque")
	b.name = "Receber"
	b.custom_minimum_size = Vector2(170, 42)
	b.pressed.connect(fecha)
	botoes([b])


func _process(dt: float) -> void:
	_vai = minf(_vai + maxf(_alvo * dt * 1.4, dt * 30.0), _alvo)
	_n.text = Carteira.formata(int(_vai))


## fechar de qualquer jeito também recebe: nada se perde
func fecha() -> void:
	if not _indo:
		Relogio.recebe()
		Som.faz("premio")
	super()
