class_name PainelAtividades
extends Painel
## Minijogos, a horta e o álbum da pescaria.

signal jogar(qual: String)

const ABAS := ["Jogos", "Horta", "Álbum"]
const DESENHO := {"memoria": "fuxico", "caju": "caju", "mudanca": "bloco_0", "pesca": "peixe_dourado"}

var aba := 0
var semente := "coentro"
var _abas: Array[Button]
var _sujo := false
var _canteiros := []               ## [k, figura da planta, figura da terra, tempo, botão]
var _um := 0.0


func _init() -> void:
	super("Atividades", "jogos")
	name = "PainelAtividades"
	_abas = abas(ABAS, func(k: int) -> void:
		aba = k
		_mostra())
	Jogos.mudou.connect(func() -> void: _sujo = true)
	Horta.mudou.connect(func() -> void: _sujo = true)


func abriu() -> void:
	if Horta.prontas() > 0:
		aba = 1
		acende(_abas, 1)
	_mostra()


func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	if _sujo:
		_mostra(false)
	_um -= dt
	if _um <= 0 and aba == 1:
		_um = 0.5
		_anda_horta()


func _mostra(do_comeco := true) -> void:
	_sujo = false
	_canteiros.clear()
	var onde := 0 if do_comeco else rolo.scroll_vertical
	Tema.limpa(miolo)
	var n := Horta.prontas()
	_abas[1].text = "Horta" + (" %d" % n if n > 0 else "")
	match aba:
		0: _jogos()
		1: _horta()
		2: _album()
	rolo.set_deferred("scroll_vertical", onde)


# ---------------------------------------------------------------- jogos
func _jogos() -> void:
	miolo.add_child(Tema.texto("Só pela diversão, quando der vontade. A sua música continua tocando.", 13))
	for j: String in Jogos.LISTA:
		var x: Dictionary = Jogos.LISTA[j]
		var c := Tema.coluna(3, [Tema.rotulo(x.nome, 16, Tema.CREME, true), Tema.texto(x.texto, 13)])
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var r := Jogos.recorde(j)
		if r > 0:
			c.add_child(Tema.rotulo("Recorde: " + Jogos.fala_recorde(j, r), 12, Tema.PESSEGO))
		var f := Jogos.fator(j)
		c.add_child(Tema.rotulo("Hoje ainda rende inteiro" if f >= 1 else "Hoje já rende %d%%. Amanhã volta ao normal." % int(f * 100), 12, Tema.MENTA if f >= 1 else Tema.FRACO))
		var b := Tema.botao("Jogar", "tocar", "Destaque")
		b.name = "jogar_" + j
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(func() -> void: jogar.emit(j))
		var d := Figura.new(DESENHO[j], Vector2(58, 62))
		miolo.add_child(Pecas.caixa([Tema.linha(10, [d, c, b])]))


# ---------------------------------------------------------------- horta
func _horta() -> void:
	if not Horta.liberada(semente):
		semente = "coentro"
	miolo.add_child(Tema.secao("Sementes"))
	var g := Tema.grade(4, 6)
	for p: String in Horta.PLANTAS:
		var x: Array = Horta.PLANTAS[p]
		var livre := Horta.liberada(p)
		var fig := Figura.new("planta_%s_3" % p, Vector2(0, 46))
		fig.silhueta = not livre
		var c := Carta.new(fig, x[0], Vector2(71, 88), "%s\nPronta em %s\nCusta %d, rende %d" % [x[0], Relogio.fala(x[1]), x[2], x[3]] if livre else "%s: chega no nível %d" % [x[0], x[4]])
		c.name = "semente_" + p
		c.marca(Selo.new(str(x[2]) if livre else "Nv %d" % x[4], "fuxico" if livre else "", Tema.CREME if livre else Tema.FRACO))
		c.toggle_mode = true
		c.set_pressed_no_signal(p == semente)
		c.clicou.connect(func() -> void:
			if livre:
				Som.faz("clique")
				semente = p
			else:
				Som.faz("nao")
				recado.emit("%s chega no nível %d de aconchego." % [x[0], x[4]])
			_mostra(false))
		g.add_child(c)
	miolo.add_child(g)
	var s: Array = Horta.PLANTAS[semente]
	miolo.add_child(Tema.texto("%s: pronta em %s, custa %d e rende %d. Cresce também com o jogo fechado." % [s[0], Relogio.fala(s[1]), s[2], s[3]], 13))
	var tudo := Tema.linha(6)
	for x: Array in [["Regar tudo", "gota", _rega_tudo], ["Colher tudo", "planta", _colhe_tudo]]:
		var b := Tema.botao(x[0], x[1])
		b.name = String(x[0]).replace(" ", "_")
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(x[2])
		tudo.add_child(b)
	miolo.add_child(tudo)
	var h := Tema.grade(2)
	for k in Horta.canteiros.size():
		h.add_child(_canteiro(k))
	miolo.add_child(h)
	_anda_horta()


func _canteiro(k: int) -> Control:
	var pilha := Control.new()
	pilha.custom_minimum_size = Vector2(120, 112)
	pilha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var terra := Figura.new("canteiro")
	terra.maximo = 4
	terra.embaixo = true
	terra.set_anchors_preset(Control.PRESET_FULL_RECT)
	var pl := Figura.new("")
	pl.maximo = 4
	pl.embaixo = true
	pl.set_anchors_preset(Control.PRESET_FULL_RECT)
	pl.offset_bottom = -26
	pilha.add_child(terra)
	pilha.add_child(pl)
	var t := Tema.rotulo("", 12, Tema.FRACO)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var b := Tema.botao("Plantar")
	b.name = "canteiro_%d" % k
	b.pressed.connect(_mexe.bind(k))
	_canteiros.append([k, pl, terra, t, b])
	return Pecas.caixa([Tema.coluna(4, [pilha, t, b])], Tema.FUNDO2, 12, 8)


func _anda_horta() -> void:
	for x: Array in _canteiros:
		var k: int = x[0]
		if k >= Horta.canteiros.size() or not is_instance_valid(x[4]):
			continue
		var c: Dictionary = Horta.canteiros[k]
		var b: Button = x[4]
		var v := Horta.cresceu(k)
		if c.is_empty():
			(x[1] as Figura).poe("")
			(x[2] as Figura).poe("canteiro")
			x[3].text = "Terra pronta"
			b.text = "Plantar"
			b.theme_type_variation = ""
			b.disabled = not Carteira.pode(Horta.PLANTAS[semente][2])
			continue
		(x[1] as Figura).poe("planta_%s_%d" % [c.p, 3 if v >= 1 else (2 if v > 0.62 else (1 if v > 0.22 else 0))])
		(x[2] as Figura).poe("canteiro_molhado" if c.regas > 0 and not Horta.pode_regar(k) and v < 1 else "canteiro")
		if v >= 1:
			x[3].text = Horta.PLANTAS[c.p][0] + " no ponto!"
			b.text = "Colher"
			b.theme_type_variation = "Menta"
			b.disabled = false
		else:
			x[3].text = "%s · %s" % [Horta.PLANTAS[c.p][0], Relogio.fala(Horta.falta(k))]
			var pode := Horta.pode_regar(k)
			b.text = "Regar" if c.regas < Horta.REGAS else "Crescendo"
			b.theme_type_variation = ""
			b.disabled = not pode


func _mexe(k: int) -> void:
	if Horta.canteiros[k].is_empty():
		if Horta.planta(k, semente):
			Som.faz("colocar")
		else:
			Som.faz("nao")
	elif Horta.pronta(k):
		_colhe(k)
	elif Horta.rega(k):
		Som.faz("rega")


func _colhe(k: int) -> void:
	var r := Horta.colhe(k)
	if r.is_empty():
		return
	Som.faz("pega")
	if r.dourada:
		recado.emit("Uma colheita dourada! %s valeu %d fuxicos." % [Horta.PLANTAS[r.planta][0], r.valor])


func _rega_tudo() -> void:
	var n := 0
	for k in Horta.canteiros.size():
		n += int(Horta.rega(k))
	Som.faz("rega" if n > 0 else "nao")
	if n == 0:
		recado.emit("Nenhum canteiro precisa de água agora.")


func _colhe_tudo() -> void:
	var n := 0
	for k in Horta.canteiros.size():
		if Horta.pronta(k):
			_colhe(k)
			n += 1
	if n == 0:
		Som.faz("nao")
		recado.emit("Nada no ponto ainda.")


# ---------------------------------------------------------------- álbum
func _album() -> void:
	miolo.add_child(Tema.linha(8, [Andamento.new(float(Jogos.peixes.size()) / Jogos.PEIXES.size(), Tema.MENTA, 8), Tema.rotulo("%d de %d" % [Jogos.peixes.size(), Jogos.PEIXES.size()], 12, Tema.FRACO)]))
	var g := Tema.grade(3)
	for p: String in Jogos.PEIXES:
		var x: Array = Jogos.PEIXES[p]
		var tem := Jogos.peixes.has(p)
		var f := Figura.new("peixe_" + p, Vector2(0, 48))
		f.silhueta = not tem
		var c := Carta.new(f, x[0] if tem else "???", Vector2(98, 92), "%s\n%s\nMaior: %d cm  ·  pescados: %d" % [x[0], Precos.RARIDADES[x[1]][0], Jogos.peixes[p].maior, Jogos.peixes[p].n] if tem else {"": "Aparece a qualquer hora", "dia": "Só aparece de dia", "noite": "Só aparece de noite"}[x[4]])
		c.name = "peixe_" + p
		if tem:
			c.marca(Selo.new("%d cm" % Jogos.peixes[p].maior, "", Tema.CREME, Color.html(Precos.RARIDADES[x[1]][1]) if x[1] > 0 else Tema.BORDA))
		g.add_child(c)
	miolo.add_child(g)
	miolo.add_child(Tema.texto("Alguns só aparecem de dia e outros só de noite, no horário da sua casinha.", 12))
