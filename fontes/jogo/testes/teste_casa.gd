extends BaseTeste
## Regras de decorar e o salvamento.

func roda() -> void:
	_encaixe()
	_mover_e_girar()
	_em_cima()
	_parede()
	_caixa_e_desfazer()
	_tamanhos()
	_modelos()
	_acaso()
	_ida_e_volta()
	_estragado()
	_fichas()
	await _automatico()


func _nova(tam := "media") -> Planta:
	var p := Planta.new()
	p.de_dic({"tam": tam})
	return p


func _poe(p: Planta, t: String, x: int, y: int, r := 0, c := "") -> int:
	var i := p.novo(t, c)
	i.x = x
	i.y = y
	i.r = r
	return p.poe(i)


## nada em cima de nada que não devia, tudo dentro da sala
func _coerente(p: Planta) -> String:
	var ids := {}
	for i in p.itens:
		if ids.has(i.id):
			return "número repetido"
		ids[i.id] = true
		if p.e_parede(i):
			var a := p.area_parede(i)
			if a.position.x < 0 or a.end.x > p.n * 8:
				return "%s fora da parede" % i.t
			continue
		if not Rect2i(0, 0, p.n, p.n).encloses(p.area(i)):
			return "%s fora da sala" % i.t
		if i.em >= 0:
			var b := p.pega(i.em)
			if b.is_empty() or not p.area(b).encloses(p.area(i)):
				return "%s flutuando" % i.t
		if p.e_tapete(i):
			continue
		for o in p.itens:
			if o.id != i.id and not p.e_parede(o) and not p.e_tapete(o) and o.em == i.em and p.area(o).intersects(p.area(i)):
				return "%s dentro de %s" % [i.t, o.t]
	return ""


func _encaixe() -> void:
	var p := _nova()
	var a := _poe(p, "cama", 2, 2)
	ok(a > 0, "a cama cabe na sala vazia")
	igual(_poe(p, "comoda", 3, 3), -1, "não deixa pôr um móvel dentro do outro")
	igual(_poe(p, "cama", 18, 18), -1, "não deixa passar da beirada")
	igual(_poe(p, "cama", -1, 0), -1, "não deixa posição negativa")
	ok(_poe(p, "tapete_redondo", 1, 1) > 0, "tapete pode ficar embaixo da cama")
	ok(p.ocupadas().has(Vector2i(2, 2)) and not p.ocupadas().has(Vector2i(1, 1)), "a cama ocupa o chão e o tapete não")


func _mover_e_girar() -> void:
	var p := _nova()
	var a := _poe(p, "sofa", 0, 0)
	var b := _poe(p, "poltrona", 10, 10)
	var i := p.pega(a).duplicate()
	i.x = 5
	i.y = 6
	ok(p.move(a, i), "move o sofá")
	igual([p.pega(a).x, p.pega(a).y], [5, 6], "o sofá está no lugar novo")
	i.x = 10
	i.y = 10
	ok(not p.move(a, i), "não move para cima da poltrona")
	igual([p.pega(a).x, p.pega(a).y], [5, 6], "o sofá ficou onde estava")
	var antes := p.area(p.pega(a)).size
	ok(p.gira(a), "gira o sofá")
	igual(p.area(p.pega(a)).size, Vector2i(antes.y, antes.x), "largura e fundo trocam ao girar")
	for _k in 3:
		p.gira(a)
	igual(int(p.pega(a).r), 0, "quatro giros voltam ao começo")
	ok(b > 0 and _coerente(p) == "", "tudo coerente depois de girar")


func _em_cima() -> void:
	var p := _nova()
	var m := _poe(p, "mesa_jantar", 6, 6)
	var v := _poe(p, "vela", 7, 7)
	igual(int(p.pega(v).em), m, "a vela fica em cima da mesa")
	var i := p.pega(m).duplicate()
	i.x = 1
	i.y = 2
	ok(p.move(m, i), "move a mesa com a vela")
	igual([p.pega(v).x, p.pega(v).y], [2, 3], "a vela foi junto")
	for _k in 4:
		ok(p.gira(m), "gira a mesa com a vela em cima")
		igual(_coerente(p), "", "a vela continua na mesa")
	ok(p.guarda(m), "guarda a mesa")
	igual(p.itens.size(), 0, "a vela foi para a caixa junto")
	igual(p.guardados.size(), 2, "as duas peças estão na caixa")


func _parede() -> void:
	var p := _nova()
	var i := p.novo("janela")
	i.p = 0
	i.u = 3
	i.v = 20
	var a := p.poe(i)
	ok(a > 0, "a janela entra na parede")
	igual(p.poe(i), -1, "duas janelas não ficam no mesmo lugar")
	i.p = 1
	ok(p.poe(i) > 0, "mas cabe na outra parede")
	i.v = 70
	igual(p.poe(i), -1, "não passa do teto")
	p.muda_casca("parede", "nenhuma")
	i.v = 20
	i.u = 12
	igual(p.poe(i), -1, "sem parede não dá para pendurar")


func _caixa_e_desfazer() -> void:
	var p := _nova()
	ok(not p.desfaz(), "sala nova não tem o que desfazer")
	var a := _poe(p, "sofa", 4, 4, 0, "e0705f")
	p.pinta(a, "5bb05a")
	igual(p.pega(a).c, "5bb05a", "pinta o sofá")
	p.desfaz()
	igual(p.pega(a).c, "e0705f", "desfazer devolve a cor")
	p.refaz()
	igual(p.pega(a).c, "5bb05a", "refazer pinta de novo")
	p.guarda(a)
	igual(p.guardados, [{"t": "sofa", "c": "5bb05a"}] as Array[Dictionary], "a caixa lembra a cor")
	p.desfaz()
	ok(p.itens.size() == 1 and p.guardados.is_empty(), "desfazer tira da caixa e devolve para a sala")
	var d := p.duplica(a)
	ok(d > 0 and p.itens.size() == 2 and _coerente(p) == "", "duplica num lugar livre")
	p.muda_casca("piso", "xadrez", "d2504a")
	p.esvazia()
	igual(p.guardados.size(), 2, "esvaziar guarda tudo")
	for _k in 9:
		p.desfaz()
	igual(p.itens.size(), 0, "dá para desfazer até o começo")
	igual(p.piso, "tabuas", "o piso também volta")
	var cheia := _nova("grande")
	for x in 24:
		for y in 24:
			_poe(cheia, "pedra", x, y)
	ok(cheia.itens.size() <= Planta.MAX_ITENS, "respeita o limite de peças")


func _tamanhos() -> void:
	var p := _nova("grande")
	_poe(p, "cama", 20, 17)
	_poe(p, "sofa", 0, 0)
	var foi := p.muda_tamanho("pequena")
	igual(_coerente(p), "", "nada fica fora ao diminuir a sala")
	igual(p.itens.size() + p.guardados.size(), 2, "nenhuma peça some (%d na caixa)" % foi)
	p.desfaz()
	igual(p.n, 24, "desfazer devolve o tamanho")
	igual(p.itens.size(), 2, "e devolve as peças")


func _modelos() -> void:
	for m: Dictionary in Modelos.LISTA:
		var p := Planta.new()
		p.de_dic(Modelos.sala(m))
		igual(p.itens.size(), m.itens.size() + m.parede_itens.size(), "todas as peças de %s cabem" % m.id)
		igual(_coerente(p), "", "%s está coerente" % m.id)
	for t: String in Dados.ordem:
		for r in 4:
			ok(Dados.lado(t, r).quadros.size() > 0, "%s tem desenho no giro %d" % [t, r])
	for u: Dictionary in Planta.new().usos():
		ok(false, "sala vazia não tem usos")


## mil mexidas ao acaso não podem quebrar nenhuma regra
func _acaso() -> void:
	seed(20261227)
	var p := _nova()
	var ruim := ""
	for k in 1000:
		var t: String = Dados.ordem.pick_random()
		var id: int = p.itens.pick_random().id if not p.itens.is_empty() else -1
		match randi() % 10:
			0, 1, 2, 3:
				var i := p.novo(t)
				if p.lugar_livre(i, Vector2(randf() * p.n, randf() * p.n)):
					p.poe(i)
			4: p.gira(id)
			5:
				var i := p.pega(id).duplicate()
				if i.has("x"):
					i.x = randi() % p.n
					i.y = randi() % p.n
					p.move(id, i)
			6: p.guarda(id)
			7: p.desfaz()
			8: p.refaz()
			9:
				if randf() < 0.2:
					p.muda_tamanho(["pequena", "media", "grande"].pick_random())
		ruim = _coerente(p)
		if ruim != "":
			ok(false, "mexida %d: %s" % [k, ruim])
			return
	ok(true, "mil mexidas")
	var q := Planta.new()
	q.de_dic(JSON.parse_string(JSON.stringify(p.para_dic())))
	igual(q.itens.size(), p.itens.size(), "a sala bagunçada salva e abre com todas as peças")


func _ida_e_volta() -> void:
	var c := Casa.new()
	add_child(c)
	c.abre(Modelos.casa_inicial())
	c.muda_hora(21.5)
	c.muda_clima("chuva")
	c.teto = {"on": false, "cor": "8a63e0", "forca": 0.7}
	var f := BonecoArte.sorteia()
	f["nome"] = "Zé Ção"
	c.novo_morador(f)
	Cofre.garante_pasta()
	ok(Cofre.grava(_inteiro(c.para_dic())), "grava")
	var e := Cofre.abre()
	var c2 := Casa.new()
	add_child(c2)
	c2.abre(e)
	igual(JSON.stringify(c2.planta.para_dic()), JSON.stringify(c.planta.para_dic()), "a sala volta igual")
	igual(JSON.stringify(c2.fichas), JSON.stringify(c.fichas), "os moradores voltam iguais")
	igual([c2.hora, c2.clima, c2.teto.on, c2.teto.cor, c2.teto.forca], [21.5, "chuva", false, "8a63e0", 0.7], "luz e clima voltam iguais")
	igual(c2.bonecos.size(), 3, "os três moradores aparecem na sala")
	c.queue_free()
	c2.queue_free()


## o cofre só aceita um progresso completo
func _inteiro(d: Dictionary) -> Dictionary:
	return d.merged({"sala": {"itens": [], "guardados": []}, "moradores": [], "carteira": {"saldo": 1}, "acervo": {}})


## arquivo cortado, cópias e versões: ver teste_salvo
func _estragado() -> void:
	# conteúdo sem sentido não derruba o jogo
	var c := Casa.new()
	add_child(c)
	c.abre({"sala": {"tam": "gigante", "piso": 7, "parede": null, "cor_piso": "roxo", "itens": [1, null, {"t": "nave"}, {"t": "sofa", "x": 999}, {"t": "sofa", "x": 2, "y": 2, "c": "zzz"}, {"t": "vela", "x": 0, "y": 0, "em": 55}], "guardados": "oi"}, "moradores": [3, {"pele": "x", "corpo": 99, "cabelo": "fogo"}], "teto": 5, "clima": "lava"})
	igual(c.planta.itens.size(), 1, "só a peça válida entra")
	igual(c.fichas.size(), 1, "só o morador válido entra")
	igual(c.fichas[0].corpo, 2, "valor fora do limite é ajustado")
	igual(c.clima, "limpo", "clima desconhecido vira limpo")
	c.queue_free()


func _fichas() -> void:
	for _k in 60:
		var f := BonecoArte.sorteia()
		var a := BonecoArte.arruma(f)
		for x: String in f:
			if a[x] != f[x]:
				ok(false, "ficha sorteada muda em %s" % x)
	var b := BonecoArte.new({})
	for a: String in BonecoArte.ANIMS:
		ok(b.folha(a, 0) != null and b.folha(a, 1) != null, "animação %s" % a)


func _automatico() -> void:
	var vezes := [0]
	Cofre.fonte = func() -> Dictionary:
		vezes[0] += 1
		return _inteiro({"marca": "auto"})
	for _k in 5:
		Cofre.mudou()
		await espera(0.1)
	igual(vezes[0], 0, "mudanças seguidas não gravam a cada uma")
	await espera(0.9)
	igual(vezes[0], 1, "grava uma vez só, logo depois")
	igual(Cofre.abre().get("marca"), "auto", "o salvamento automático chegou no disco")
	Cofre.fonte = Callable()
