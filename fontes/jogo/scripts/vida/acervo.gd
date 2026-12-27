extends Node
## O que a pessoa tem: móveis (por unidade), roupas, pisos, paredes, cômodos e melhorias. Também compra, vende e escolhe a vitrine do dia.

signal mudou
signal ganhou(chave: String)       ## chegou um item novo (compra, presente ou prêmio)

const DEVOLVE := 900.0             ## segundos em que vender devolve tudo o que foi pago
const VENDA := 0.5
const VITRINE := 0.25

var moveis := {}                   ## tipo -> quantas unidades
var itens := {}                    ## "cabelo:coque" -> 1, "melhoria:cofrinho" -> degrau
var compras: Array = []            ## [chave, pago, quando]
var vitrine := {"dia": 0, "itens": []}
var sonho := ""                    ## item para o qual está juntando
var moradores := 2                 ## quantos moram na casa (rende um pouquinho mais)


func abre(d: Dictionary) -> void:
	var a: Dictionary = d.get("acervo") if d.get("acervo") is Dictionary else {}
	moveis = {}
	itens = {}
	if a.get("moveis") is Dictionary:
		for t: String in a.moveis:
			if Dados.moveis.has(t) and int(a.moveis[t]) > 0:
				moveis[t] = int(a.moveis[t])
	if a.get("tem") is Dictionary:
		for k: String in a.tem:
			if int(a.tem[k]) > 0:
				itens[k] = int(a.tem[k])
	# o que está na sala, na caixa ou vestido é da pessoa, mesmo que a lista tenha se perdido
	var p := MigraSalvo.posses(d)
	for t: String in p.moveis:
		if Dados.moveis.has(t):
			moveis[t] = maxi(int(moveis.get(t, 0)), int(p.moveis[t]))
	for k: String in p.tem:
		if Precos.existe(k) and not tem(k):
			itens[k] = 1
	compras = []
	for c: Variant in (a.get("compras") if a.get("compras") is Array else []):
		if c is Array and c.size() == 3:
			compras.append([str(c[0]), int(c[1]), float(c[2])])
	vitrine = {"dia": 0, "itens": []}
	var v: Variant = a.get("vitrine")
	if v is Dictionary and v.get("itens") is Array:
		vitrine = {"dia": int(v.get("dia", 0)), "itens": v.itens.filter(func(k: Variant) -> bool: return k is String and Precos.existe(k))}
	sonho = str(a.get("sonho", "")) if Precos.existe(str(a.get("sonho", ""))) else ""
	mudou.emit()


func para_dic() -> Dictionary:
	return {"sonho": sonho, "moveis": moveis.duplicate(), "tem": itens.duplicate(), "compras": compras.duplicate(true), "vitrine": vitrine.duplicate(true)}


# ---------------------------------------------------------------- consultas
func quantos(t: String) -> int:
	return int(moveis.get(t, 0))


func tem(chave: String) -> bool:
	if chave.begins_with("movel:"):
		return quantos(chave.trim_prefix("movel:")) > 0
	return Precos.de(chave) == 0 or int(itens.get(chave, 0)) > 0


func degrau(m: String) -> int:
	return clampi(int(itens.get("melhoria:" + m, 0)), 0, Precos.MELHORIAS[m].precos.size())


func valor_melhoria(m: String) -> int:
	return int(Precos.MELHORIAS[m].valores[degrau(m)])


func comodos() -> int:
	var n := 1
	for k in Precos.COMODOS.size():
		n += int(tem("comodo:%d" % (k + 1)))
	return n


## tipos diferentes de móvel, visuais, e quanto da coleção já está completo
func variedade() -> int:
	return moveis.size()


func visuais() -> int:
	var n := 0
	for k: String in itens:
		n += int(Precos.VISUAL.has(k.get_slice(":", 0)))
	return n


func colecao() -> Vector2i:
	var n := 0
	var l := Precos.todas()
	for k in l:
		n += int(tem(k))
	return Vector2i(n, l.size())


# ---------------------------------------------------------------- preço
func desconto(chave: String) -> float:
	var d := 0.0
	if int(vitrine.dia) == Relogio.dia() and vitrine.itens.has(chave):
		d = VITRINE
	var f := Festas.no_dia(Relogio.dia())
	if not f.is_empty() and f.itens.has(chave):
		d = maxf(d, Festas.DESCONTO)
	return d


## quanto custa hoje. -1 = não está à venda
func preco(chave: String) -> int:
	if chave.begins_with("melhoria:"):
		var m := chave.trim_prefix("melhoria:")
		var g := degrau(m)
		var p: Array = Precos.MELHORIAS[m].precos
		return int(p[g]) if g < p.size() else -1
	var b := Precos.de(chave)
	return b if b <= 0 else int(ceil(b * (1.0 - desconto(chave)) / 5.0)) * 5


## por que não dá para comprar (vazio = dá)
func impede(chave: String) -> String:
	if preco(chave) < 0:
		return de_onde_vem(chave)
	if not chave.begins_with("movel:") and not chave.begins_with("melhoria:") and tem(chave):
		return "Você já tem."
	if chave.begins_with("comodo:") and int(chave.get_slice(":", 1)) > comodos():
		return "Primeiro vem o cômodo anterior."
	if not Carteira.pode(preco(chave)):
		return "Faltam %s fuxicos." % Carteira.formata(preco(chave) - Carteira.saldo)
	return ""


## de onde vem um item que não se compra
func de_onde_vem(chave: String) -> String:
	for n: int in Carteira.PRESENTES:
		if Carteira.PRESENTES[n] == chave:
			return "Presente do nível %d" % n
	for o: Dictionary in Missoes.OBJETIVOS:
		if o.get("itens", {}).values().has(chave):
			return "Prêmio do objetivo %s" % o.nome
	return "Já está completo" if chave.begins_with("melhoria:") else "Não está à venda"


# ---------------------------------------------------------------- comprar e vender
func compra(chave: String) -> bool:
	if impede(chave) != "":
		return false
	var p := preco(chave)
	if not Carteira.paga(p, "Comprou " + nome(chave)):
		return false
	_poe(chave)
	if chave == sonho:
		sonho = ""
	if not chave.begins_with("melhoria:") and not chave.begins_with("comodo:"):
		compras.append([chave, p, Relogio.agora()])
		if compras.size() > 40:
			compras.pop_front()
	Missoes.conta("comprou")
	Missoes.conta("gastou", p)
	mudou.emit()
	ganhou.emit(chave)
	Cofre.mudou(true)
	return true


const PACOTE := 0.15               ## desconto de levar junto tudo o que falta de uma casinha pronta


func preco_pacote(chaves: Array[String]) -> int:
	var soma := 0
	for c in chaves:
		var p := preco(c)
		if p < 0:
			return -1
		soma += p
	return int(ceil(soma * (1.0 - PACOTE) / 5.0)) * 5


func compra_pacote(chaves: Array[String], nome_pacote: String) -> bool:
	var p := preco_pacote(chaves)
	if p < 0 or chaves.is_empty() or not Carteira.paga(p, "Comprou " + nome_pacote):
		return false
	for c in chaves:
		_poe(c)
	Missoes.conta("comprou", chaves.size())
	Missoes.conta("gastou", p)
	mudou.emit()
	Cofre.mudou(true)
	return true


func nome(chave: String) -> String:
	if chave.begins_with("melhoria:"):
		return Precos.MELHORIAS[chave.trim_prefix("melhoria:")].nome
	return Precos.nome(chave)


func _poe(chave: String) -> void:
	if chave.begins_with("movel:"):
		var t := chave.trim_prefix("movel:")
		moveis[t] = quantos(t) + 1
	elif chave.begins_with("melhoria:"):
		itens[chave] = degrau(chave.trim_prefix("melhoria:")) + 1
	else:
		itens[chave] = 1


## presente ou prêmio
func ganha(chave: String) -> void:
	if not Precos.existe(chave):
		return
	if tem(chave) and not chave.begins_with("movel:"):
		return
	_poe(chave)
	mudou.emit()
	ganhou.emit(chave)
	Cofre.mudou(true)


## compra feita agora há pouco: posição na lista ou -1
func _recente(chave: String, lista := compras) -> int:
	var t := Relogio.agora()
	for k in range(lista.size() - 1, -1, -1):
		if lista[k][0] == chave and t - float(lista[k][2]) < DEVOLVE and t >= float(lista[k][2]) - 1.0:
			return k
	return -1


## quanto a loja paga por ele. -1 = não compra (prêmios e coisas de graça)
func valor_venda(chave: String) -> int:
	if Precos.de(chave) <= 0 or chave.begins_with("comodo:"):
		return -1
	var k := _recente(chave)
	return int(compras[k][1]) if k >= 0 else int(floor(Precos.de(chave) * VENDA))


## quanto rende vender várias de uma vez. as compradas agora há pouco devolvem o que custaram, uma por uma
func valor_lote(chaves: Array) -> int:
	var lista := compras.duplicate(true)
	var t := 0
	for c: String in chaves:
		if valor_venda(c) < 0:
			continue
		var k := _recente(c, lista)
		t += int(lista[k][1]) if k >= 0 else int(floor(Precos.de(c) * VENDA))
		if k >= 0:
			lista.remove_at(k)
	return t


func devolucao(chave: String) -> bool:
	return _recente(chave) >= 0


## tira uma unidade e paga. quem chama garante que ela não está em uso
func vende(chave: String) -> int:
	var v := valor_venda(chave)
	if v < 0 or not tem(chave):
		return -1
	var k := _recente(chave)
	if chave.begins_with("movel:"):
		var t := chave.trim_prefix("movel:")
		moveis[t] = quantos(t) - 1
		if moveis[t] <= 0:
			moveis.erase(t)
	else:
		itens.erase(chave)
	if k >= 0:
		compras.remove_at(k)
		Carteira.estorna(v, "Devolveu " + Precos.nome(chave))
	else:
		Carteira.recebe(v, "venda", "Vendeu " + Precos.nome(chave))
	Missoes.conta("vendeu")
	mudou.emit()
	Cofre.mudou(true)
	return v


# ---------------------------------------------------------------- vitrine
## quatro achados do dia com desconto: dois baratinhos, um médio e um dos sonhos. não muda até o dia virar
func escolhe_vitrine() -> void:
	var d := Relogio.dia()
	if int(vitrine.dia) == d:
		return
	var r := RandomNumberGenerator.new()
	r.seed = hash("vitrine%d" % d)
	var ontem: Array = vitrine.itens
	var l: Array[String] = []
	for faixa: Array in [[1, 300], [1, 500], [300, 1500], [900, 12000]]:
		var c := Precos.todas().filter(func(k: String) -> bool: return Precos.de(k) >= faixa[0] and Precos.de(k) <= faixa[1] and not l.has(k) and not ontem.has(k))
		var novos := c.filter(func(k: String) -> bool: return not tem(k))
		if not novos.is_empty():
			c = novos
		l.append(c[r.randi() % c.size()])
	vitrine = {"dia": d, "itens": l}
	mudou.emit()


# ---------------------------------------------------------------- sonho
## o item para o qual a pessoa está juntando
func sonha(chave: String) -> void:
	sonho = chave if Precos.existe(chave) else ""
	mudou.emit()
	Cofre.mudou()
