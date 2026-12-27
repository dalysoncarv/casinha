extends Node
## Joga centenas de horas em segundos, com as mesmas contas do jogo, para equilibrar preços e ganhos.
## Uso: simula.tscn -- --pasta=... --horas=300 --por_dia=2 --musica=0.6 --rodadas=2 --capricho=0.75

var casa: Casa
var horas := 300.0
var por_dia := 2.0
var musica := 0.6
var rodadas := 2.0                 ## minijogos por hora aberta
var capricho := 0.75               ## chance de fazer cada tarefa, pedido...
var r := RandomNumberGenerator.new()
var compradas := 0
var alvo := ""
var ultima_compra := 0.0
var maior_espera := 0.0
var faz_tempo := 0.0


func _arg(n: String, padrao: float) -> float:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % n):
			return float(a.get_slice("=", 1))
	return padrao


func _ready() -> void:
	horas = _arg("horas", horas)
	por_dia = _arg("por_dia", por_dia)
	musica = _arg("musica", musica)
	rodadas = _arg("rodadas", rodadas)
	capricho = _arg("capricho", capricho)
	_vai.call_deferred()


func _vai() -> void:
	r.seed = int(_arg("semente", 7))
	seed(r.seed)
	casa = Casa.new()
	add_child(casa)
	casa.abre(Modelos.casa_inicial())
	Vida.abre(Modelos.casa_inicial(), casa, true)
	casa.com_loja = false
	Relogio.set_process(false)
	Presenca.set_process(false)
	set_process(false)
	var total := 0
	var vale := 0
	for c in Precos.todas():
		if Precos.de(c) > 0:
			total += 1
			vale += Precos.de(c)
	for m: String in Precos.MELHORIAS:
		for p: int in Precos.MELHORIAS[m].precos:
			vale += p
	print("perfil: %.1f h por dia, música %d%%, %.1f rodadas por hora, capricho %d%%  |  tudo que se compra custa %s (%d itens + melhorias)" % [por_dia, musica * 100, rodadas, capricho * 100, Carteira.formata(vale), total])
	var marcos := [1.0, 5.0, 10.0, 25.0, 50.0, 100.0, 150.0, 200.0, 250.0, 300.0, 400.0, 500.0]
	var aberta := 0.0
	var dia := 0
	while aberta < horas:
		dia += 1
		_dia(aberta)
		aberta += por_dia
		while not marcos.is_empty() and aberta >= marcos[0]:
			_conta(marcos.pop_front(), aberta, dia)
	print("   por origem: ", Carteira.por)
	print("   nível %d, objetivos %d de %d etapas, amizade máxima %d, compras %d, maior espera por uma compra nas primeiras 50 h: %.1f h; em tudo: %.1f h" % [Carteira.nivel, _etapas()[0], _etapas()[1], Missoes.pedidos.maior_amizade(), compradas, faz_tempo, maior_espera])
	var falta := []
	for o: Dictionary in Missoes.OBJETIVOS:
		if int(Missoes.pagos.get(o.id, 0)) < o.metas.size():
			falta.append("%s %d/%d" % [o.id, int(Missoes.pagos.get(o.id, 0)), o.metas.size()])
	print("   objetivos abertos: ", ", ".join(falta))
	get_tree().quit()


func _etapas() -> Array:
	var f := 0
	var t := 0
	for o: Dictionary in Missoes.OBJETIVOS:
		f += int(Missoes.pagos.get(o.id, 0))
		t += o.metas.size()
	return [f, t]


func _conta(m: float, h: float, dia: int) -> void:
	var col := Acervo.colecao()
	print("   %3d h (dia %3d): ganhou %7s  saldo %6s  nível %2d  coleção %3d de %d  cômodos %d  melhorias %2d  objetivos %3d" % [m, dia, Carteira.formata(Carteira.ganho), Carteira.formata(Carteira.saldo), Carteira.nivel, col.x if col is Vector2i else col[0], col.y if col is Vector2i else col[1], Acervo.comodos(), Missoes.valor("melhorias"), _etapas()[0]])


func _dia(ja: float) -> void:
	# abre: recebe o que juntou, cuida da horta e vê o que tem para fazer
	Relogio.confere(true)
	Relogio.recebe()
	Missoes.confere_dia()
	Acervo.escolhe_vitrine()
	var min_total := int(por_dia * 60)
	var jogar := 0.0
	var faz := []
	for i in 3:
		faz.append(r.randf() < capricho)
	var toca := false
	var faixa := 0
	for m in min_total:
		if m % 4 == 0:
			toca = r.randf() < musica
			faixa = r.randi()
		for _p in 4:
			Relogio.desvio += 15
			Presenca.passa(15.0, toca, "m%d" % faixa, "a%d" % (absi(faixa) % 90))
		Relogio.vivido += 60
		Relogio.coberto = Relogio.agora()
		Missoes.pedidos.passou_minuto()
		jogar += rodadas / 60.0
		if jogar >= 1.0:
			jogar -= 1.0
			_joga(["memoria", "caju", "mudanca", "pesca"][r.randi() % 4])
		if m % 15 == 3:
			_horta()
			for i in 3:
				if faz[i]:
					_tarefa(i)
			_pedidos()
			_recebe_tudo()
			_compras(ja + m / 60.0)
	_recebe_tudo()
	_compras(ja + por_dia)
	# fecha até o dia seguinte
	Relogio.desvio += 86400.0 - por_dia * 3600.0


func _joga(j: String) -> void:
	match j:
		"memoria":
			var pares: int = Jogos.MEMORIA[1][1]
			var jog := int(pares * r.randf_range(1.5, 2.6))
			Missoes.conta("memoria")
			Jogos.fim(j, Jogos.premio_memoria(1, jog), pares * 100 / jog)
		"caju":
			var n := r.randi_range(28, 62)
			Missoes.conta("caju", n)
			Jogos.fim(j, Jogos.premio_caju(n), n)
		"mudanca":
			var l := r.randi_range(3, 16)
			Missoes.conta("linhas", l)
			Jogos.fim(j, Jogos.premio_mudanca(l, l * 42), l * 42)
		"pesca":
			var v := 0
			for _k in 5:
				if r.randf() < 0.72:
					var p := Jogos.sorteia_peixe()
					Jogos.pescou(p)
					v += int(Jogos.PEIXES[p][2])
			Jogos.fim(j, v, v)


func _tarefa(i: int) -> void:
	var h := Missoes.hoje()
	var t: Dictionary = h.tarefas[i]
	if t.get("pago", false):
		return
	var q := Missoes.meta(h, i)
	if q.x >= q.y:
		return
	_faz(Missoes._tarefa(t.id)[2], q.y - q.x)


## faz o que falta para uma chave: jogando de verdade quando é de jogo
func _faz(chave: String, falta: int, quem := "") -> void:
	match chave:
		"memoria", "caju", "linhas", "peixes":
			_joga({"memoria": "memoria", "caju": "caju", "linhas": "mudanca", "peixes": "pesca"}[chave])
		"musicas", "min_musica", "min_jogo", "colheu", "regou", "pedidos", "comprou":
			pass                       # vem sozinho com o resto do dia
		_:
			Missoes.conta(chave, falta, quem)


func _pedidos() -> void:
	for p: Dictionary in Missoes.pedidos.ativos.duplicate():
		if int(p.feito) >= int(p.meta) or r.randf() > capricho:
			continue
		var x: Array = Pedidos.TIPOS[p.tipo]
		if p.tipo == "movel":
			if Acervo.quantos(p.alvo) > 0 or (Acervo.preco("movel:" + p.alvo) >= 0 and Acervo.preco("movel:" + p.alvo) < Carteira.saldo / 3 and Acervo.compra("movel:" + p.alvo)):
				Missoes.conta("postos", 1, "", p.alvo)
		elif p.tipo == "cor":
			Missoes.conta("pintou", 1, "", p.alvo)
		else:
			_faz(x[0], int(p.meta) - int(p.feito), p.quem)


func _horta() -> void:
	for k in Horta.canteiros.size():
		if Horta.pronta(k):
			Horta.colhe(k)
		if Horta.canteiros[k].is_empty() and r.randf() < capricho:
			var melhor := "coentro"
			for p: String in Horta.PLANTAS:
				if Horta.liberada(p) and (Horta.PLANTAS[p][1] <= 3600 or r.randf() < 0.4):
					melhor = p
			Horta.planta(k, melhor)
		elif Horta.pode_regar(k) and r.randf() < capricho:
			Horta.rega(k)


func _recebe_tudo() -> void:
	for i in 3:
		Missoes.recebe_tarefa(i)
	for x: Array in Missoes.PRIMEIROS:
		Missoes.recebe_primeiro(x[0])
	while Missoes.recebe_semana():
		pass
	Missoes.recebe_festa()
	for k in range(Missoes.pedidos.ativos.size() - 1, -1, -1):
		Missoes.pedidos.recebe(k)
	for o: Dictionary in Missoes.OBJETIVOS:
		while Missoes.recebe_objetivo(o.id):
			pass


## compra como gente: um agrado barato de vez em quando, e junta para o que está sonhando
func _compras(quando: float) -> void:
	for _k in 4:
		if alvo == "" or Acervo.preco(alvo) < 0 or (not alvo.begins_with("melhoria") and Acervo.tem(alvo)):
			alvo = _sonha()
			if alvo == "":
				return
		if Acervo.compra(alvo):
			_comprou(quando)
			alvo = ""
			continue
		if r.randf() < 0.35:
			var baratos := Precos.todas().filter(func(c: String) -> bool: return Precos.de(c) > 0 and not Acervo.tem(c) and Acervo.preco(c) <= Carteira.saldo * 0.3)
			if not baratos.is_empty():
				Acervo.compra(baratos[r.randi() % baratos.size()])
				_comprou(quando)
				continue
		return


func _comprou(quando: float) -> void:
	compradas += 1
	var e := quando - ultima_compra
	maior_espera = maxf(maior_espera, e)
	if quando < 50:
		faz_tempo = maxf(faz_tempo, e)
	ultima_compra = quando
	if Acervo.comodos() + 0 > casa.comodos.size():
		pass
	Missoes.conta("postos")


func _sonha() -> String:
	var l := []
	var teto := maxi(300, Carteira.saldo * 3 + int(Carteira.ganho * 0.12))
	for c in Precos.todas():
		if Precos.de(c) > 0 and not Acervo.tem(c):
			l.append(c)
	for m: String in Precos.MELHORIAS:
		if Acervo.preco("melhoria:" + m) > 0:
			l.append("melhoria:" + m)
			l.append("melhoria:" + m)
	if Acervo.comodos() <= Precos.COMODOS.size():
		l.append("comodo:%d" % Acervo.comodos())
	if l.is_empty():
		return ""
	var perto := l.filter(func(c: String) -> bool: return Acervo.preco(c) <= teto)
	if perto.is_empty():
		l.sort_custom(func(a: String, b: String) -> bool: return Acervo.preco(a) < Acervo.preco(b))
		return l[0]
	return perto[r.randi() % perto.size()]
