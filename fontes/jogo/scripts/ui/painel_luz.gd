class_name PainelLuz
extends Painel
## Hora do dia, clima e a luz do teto.

const NOMES := {"limpo": "Limpo", "chuva": "Chuva", "neve": "Neve", "petalas": "Pétalas", "vagalumes": "Vaga-lumes"}
const LUZES: Array[String] = ["ffe2b8", "fff4e0", "ffd9a0", "ffb0a0", "ff9ad0", "8a63e0", "7fb8ff", "8fe0c0"]
const PRONTAS := [["Manhã", 8.0], ["Tarde", 14.5], ["Pôr do sol", 18.2], ["Noite", 22.0]]

var _rel: Button
var _hora: HSlider
var _txt: Label
var _clima := {}
var _teto: Button
var _forca: HSlider
var _cor: Paleta


func _init() -> void:
	super("Luz e clima", "luz")
	name = "PainelLuz"
	miolo.add_child(Tema.secao("Hora do dia"))
	_rel = Tema.botao("Seguir o relógio do computador", "relogio")
	_rel.toggle_mode = true
	_rel.toggled.connect(func(sim: bool) -> void:
		Som.faz("clique")
		casa.muda_hora(-1.0 if sim else casa.hora_agora())
		atualiza())
	miolo.add_child(_rel)
	_hora = Tema.barra(0, 23.75, 0.25, 12)
	_hora.value_changed.connect(func(v: float) -> void:
		casa.muda_hora(v)
		atualiza())
	_txt = Tema.rotulo("12:00", 15, Tema.CREME, true)
	_txt.custom_minimum_size.x = 46
	miolo.add_child(Tema.linha(8, [_hora, _txt]))
	var l := Tema.linha(5)
	for p: Array in PRONTAS:
		var b := Tema.botao(p[0], "", "Etiqueta")
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			Som.faz("clique")
			casa.muda_hora(p[1])
			atualiza())
		l.add_child(b)
	miolo.add_child(l)

	miolo.add_child(HSeparator.new())
	miolo.add_child(Tema.secao("Lá fora"))
	var g := Tema.grade(3, 6)
	for c: String in Casa.CLIMAS:
		var b := Tema.botao_alto(NOMES[c], c, "", Vector2(98, 56), 12)
		b.name = "clima_" + c
		b.toggle_mode = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			Som.faz("clique")
			casa.muda_clima(c)
			atualiza())
		_clima[c] = b
		g.add_child(b)
	miolo.add_child(g)

	miolo.add_child(HSeparator.new())
	miolo.add_child(Tema.secao("Luz do teto"))
	_teto = Tema.botao("Acesa", "lampada")
	_teto.toggle_mode = true
	_teto.toggled.connect(func(sim: bool) -> void:
		Som.faz("luz")
		casa.teto.on = sim
		casa.mudou.emit()
		atualiza())
	_forca = Tema.barra(0.05, 1.0, 0.05, 0.35)
	_forca.value_changed.connect(func(v: float) -> void:
		casa.teto.forca = v
		casa.mudou.emit())
	miolo.add_child(Tema.linha(10, [_teto, _forca]))
	_cor = Paleta.new(LUZES, "ffe2b8")
	_cor.escolheu.connect(func(c: String) -> void:
		casa.teto.cor = c
		casa.mudou.emit())
	miolo.add_child(_cor)
	miolo.add_child(Tema.texto("Abajures, velas, neon e varal acendem e apagam com um clique neles, fora do modo decorar. A luz aparece mais de noite.", 13))


func abriu() -> void:
	atualiza()


func atualiza() -> void:
	var h := casa.hora_agora()
	_rel.set_pressed_no_signal(casa.hora < 0)
	_hora.set_value_no_signal(h)
	_txt.text = "%02d:%02d" % [int(h), int(fmod(h, 1.0) * 60)]
	for c: String in _clima:
		_clima[c].set_pressed_no_signal(casa.clima == c)
	_teto.set_pressed_no_signal(casa.teto.on)
	_teto.text = "Acesa" if casa.teto.on else "Apagada"
	_forca.set_value_no_signal(casa.teto.forca)
	_cor.marca(casa.teto.cor)
