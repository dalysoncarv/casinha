class_name Planta
extends RefCounted
## A casinha em números: o que tem, onde está e o que cabe. Sem desenho nenhum, para poder ser testada.
## Item: {id, t (tipo), x, y, r (giro 0..3), c (cor), on (aceso), em (id do móvel embaixo ou -1)}
## Item de parede: {id, t, p (0 direita, 1 esquerda), u (passo ao longo), v (altura), c, on}

const MAX_ITENS := 160
const HISTORICO := 60

var n := 20
var tam := "media"
var piso := "tabuas"
var cor_piso := "c98f5e"
var parede := "lisa"
var cor_parede := "8fb8b0"
var itens: Array[Dictionary] = []
var guardados: Array[Dictionary] = []
var prox := 1
var _antes: Array[String] = []
var _depois: Array[String] = []


# ---------------------------------------------------------------- guardar e abrir
func para_dic() -> Dictionary:
	return {"tam": tam, "piso": piso, "cor_piso": cor_piso, "parede": parede, "cor_parede": cor_parede, "itens": itens.duplicate(true), "guardados": guardados.duplicate(true)}


## aceita dados estragados: tudo que não faz sentido fica de fora em vez de quebrar o jogo
func de_dic(d: Dictionary) -> void:
	tam = str(d.get("tam", "media"))
	if not Dados.casca.tamanhos.has(tam):
		tam = "media"
	n = int(Dados.casca.tamanhos[tam])
	piso = _valido("pisos", str(d.get("piso", "tabuas")))
	parede = _valido("paredes", str(d.get("parede", "lisa")))
	cor_piso = _cor(d.get("cor_piso"), "c98f5e")
	cor_parede = _cor(d.get("cor_parede"), "8fb8b0")
	itens.clear()
	guardados.clear()
	prox = 1
	var troca := {-1: -1}
	var lista: Array = d.get("itens", []) if d.get("itens") is Array else []
	# primeiro quem fica no chão, depois quem fica em cima
	for passe in 2:
		for bruto: Variant in lista:
			if not (bruto is Dictionary) or not Dados.moveis.has(bruto.get("t", "")):
				continue
			var em := int(bruto.get("em", -1))
			if (em >= 0) != (passe == 1):
				continue
			var i := _limpo(bruto)
			i.em = troca.get(em, -1)
			if em >= 0 and i.em < 0:
				continue
			if cabe(i, -1) and (not Dados.tipo(i.t).has("mini") or apoio(i) == i.em):
				# mantém o número da peça quando dá, para o desfazer saber quem é quem
				var num := int(bruto.get("id", 0))
				i.id = num if num > 0 and num < 1000000 and pega(num).is_empty() else prox
				prox = maxi(prox, i.id + 1)
				if num > 0:
					troca[num] = i.id
				itens.append(i)
	for g: Variant in (d.get("guardados", []) if d.get("guardados") is Array else []):
		if g is Dictionary and Dados.moveis.has(g.get("t", "")):
			guardados.append({"t": g.t, "c": _cor(g.get("c"), Dados.cor_fabrica(g.t))})


func _valido(lista: String, id: String) -> String:
	return Dados.info_casca(lista, id).id


func _cor(c: Variant, padrao: String) -> String:
	return str(c).trim_prefix("#") if c is String and Color.html_is_valid(c) else padrao


func _limpo(b: Dictionary) -> Dictionary:
	var i := {"id": 0, "t": str(b.t), "c": _cor(b.get("c"), Dados.cor_fabrica(b.t)), "on": bool(b.get("on", true)), "em": -1}
	if Dados.tipo(i.t).has("parede"):
		i.merge({"p": clampi(int(b.get("p", 0)), 0, 1), "u": int(b.get("u", 0)), "v": int(b.get("v", 0))})
	else:
		i.merge({"x": int(b.get("x", 0)), "y": int(b.get("y", 0)), "r": posmod(int(b.get("r", 0)), 4)})
	return i


# ---------------------------------------------------------------- consultas
func pega(id: int) -> Dictionary:
	for i in itens:
		if i.id == id:
			return i
	return {}


func e_parede(i: Dictionary) -> bool:
	return Dados.tipo(i.t).has("parede")


func e_tapete(i: Dictionary) -> bool:
	return Dados.tipo(i.t).has("tapete")


func area(i: Dictionary) -> Rect2i:
	return Rect2i(Vector2i(i.x, i.y), Dados.tamanho(i.t, i.r))


func area_parede(i: Dictionary) -> Rect2i:
	var t := Dados.tipo(i.t)
	return Rect2i(int(i.u) * 8, int(i.v), int(t.w) * 8, int(t.h))


func filhos(id: int) -> Array[Dictionary]:
	var r: Array[Dictionary] = []
	for i in itens:
		if i.em == id:
			r.append(i)
	return r


## em cima de qual móvel a miudeza ficaria (-1 = no chão)
func apoio(i: Dictionary, fora := -1) -> int:
	if not Dados.tipo(i.t).has("mini"):
		return -1
	var a := area(i)
	for o in itens:
		if o.id != fora and o.em == -1 and Dados.tipo(o.t).has("sup") and not e_parede(o) and area(o).encloses(a):
			return o.id
	return -1


## o item cabe aqui? 'fora' é o id que está na mão (ele e o que está em cima dele não contam)
func cabe(i: Dictionary, fora := -1) -> bool:
	if e_parede(i):
		if parede == "nenhuma" and fora != -2:
			return false
		var ap := area_parede(i)
		var teto := int(Dados.casca.alt) - 3
		if ap.position.x < 0 or ap.end.x > n * 8 or ap.position.y < 0 or ap.end.y > teto:
			return false
		if Dados.tipo(i.t).has("rodape") and int(i.v) != 0:
			return false
		for o in itens:
			if o.id != fora and e_parede(o) and o.p == i.p and area_parede(o).intersects(ap):
				return false
		return true
	var a := area(i)
	if not Rect2i(0, 0, n, n).encloses(a):
		return false
	if e_tapete(i):
		return true
	var em := apoio(i, fora)
	for o in itens:
		if o.id == fora or (fora >= 0 and o.em == fora) or e_parede(o) or e_tapete(o) or o.id == em:
			continue
		if o.em == em and area(o).intersects(a):
			return false
		if em == -1 and o.em == -1 and area(o).intersects(a):
			return false
	return true


## casas do chão onde ninguém pode pisar
func ocupadas() -> Dictionary:
	var r := {}
	for i in itens:
		if e_parede(i) or e_tapete(i) or i.em != -1:
			continue
		var a := area(i)
		for x in range(a.position.x, a.end.x):
			for y in range(a.position.y, a.end.y):
				r[Vector2i(x, y)] = i.id
	return r


## lugares de sentar, dormir, tocar... já na posição da sala
func usos() -> Array[Dictionary]:
	var r: Array[Dictionary] = []
	var oc := ocupadas()
	for i in itens:
		if e_parede(i) or not Dados.lado(i.t, i.r).has("usos"):
			continue
		var k := 0
		for u: Array in Dados.lado(i.t, i.r).usos:
			var p := Vector2(i.x + u[1], i.y + u[2])
			if u[3] == 0:
				var casa := Vector2i(p.floor())
				if not Rect2i(0, 0, n, n).has_point(casa) or oc.has(casa):
					k += 1
					continue
			r.append({"id": i.id, "k": k, "t": i.t, "acao": u[0], "pos": p, "z": u[3], "olha": int(u[4])})
			k += 1
	return r


## procura o lugar livre mais perto do ponto pedido
func lugar_livre(i: Dictionary, perto: Vector2) -> bool:
	if e_parede(i):
		var t := Dados.tipo(i.t)
		var altura := 0 if t.has("rodape") else clampi(40 - int(t.h) / 2, 10, int(Dados.casca.alt) - 4 - int(t.h))
		for p: int in [0, 1]:
			for u in range(0, n - int(t.w) + 1):
				i.p = p
				i.u = posmod(u + int(n / 2.0), n - int(t.w) + 1)
				i.v = altura
				if cabe(i):
					return true
		return false
	var melhor := INF
	var achou := Vector2i.ZERO
	var s := Dados.tamanho(i.t, i.r)
	for x in range(0, n - s.x + 1):
		for y in range(0, n - s.y + 1):
			var d := (Vector2(x, y) + Vector2(s) / 2.0).distance_squared_to(perto)
			if d < melhor:
				i.x = x
				i.y = y
				if cabe(i):
					melhor = d
					achou = Vector2i(x, y)
	i.x = achou.x
	i.y = achou.y
	return melhor < INF


# ---------------------------------------------------------------- mexer (cada uma destas pode ser desfeita)
func novo(t: String, cor := "") -> Dictionary:
	var i := _limpo({"t": t})
	if cor != "":
		i.c = cor
	return i


func poe(i: Dictionary) -> int:
	if itens.size() >= MAX_ITENS or not cabe(i):
		return -1
	lembra()
	var x := i.duplicate()
	x.id = prox
	x.em = -1 if e_parede(x) else apoio(x)
	prox += 1
	itens.append(x)
	return x.id


## leva um item (e o que está em cima dele) para o lugar descrito em 'para'
func move(id: int, para: Dictionary) -> bool:
	var i := pega(id)
	if i.is_empty() or not cabe(para, id):
		return false
	var iguais := true
	for k: String in (["p", "u", "v"] if e_parede(i) else ["x", "y", "r"]):
		iguais = iguais and i[k] == para[k]
	if iguais:
		return true
	lembra()
	if e_parede(i):
		i.p = para.p
		i.u = para.u
		i.v = para.v
		return true
	for f in filhos(id):
		var novo_f := acompanha(i, para, f)
		f.x = novo_f.x
		f.y = novo_f.y
		f.r = novo_f.r
	i.x = para.x
	i.y = para.y
	i.r = para.r
	i.em = apoio(i, id)
	if e_tapete(i):
		itens.erase(i)
		itens.append(i)      # o tapete mexido por último fica por cima
	return true


## onde a miudeza 'f' vai parar quando o móvel de baixo sai de 'de' e vai para 'para'
func acompanha(de: Dictionary, para: Dictionary, f: Dictionary) -> Dictionary:
	var giros := posmod(int(para.r) - int(de.r), 4)
	var s := Dados.tamanho(de.t, de.r)
	var fs := Dados.tamanho(f.t, f.r)
	var p := Vector2i(int(f.x) - int(de.x), int(f.y) - int(de.y))
	for _k in giros:
		p = Vector2i(p.y, s.x - p.x - fs.x)
		s = Vector2i(s.y, s.x)
		fs = Vector2i(fs.y, fs.x)
	var r := f.duplicate()
	r.x = int(para.x) + p.x
	r.y = int(para.y) + p.y
	r.r = posmod(int(f.r) + giros, 4)
	return r


## gira no lugar, tentando ajeitar para o lado se bater em algo
func gira(id: int) -> bool:
	var i := pega(id)
	if i.is_empty():
		return false
	if e_parede(i):
		var q := i.duplicate()
		q.p = 1 - int(i.p)
		return move(id, q)
	var novo_i := girado(i)
	for d: Vector2i in [Vector2i.ZERO, Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-2, 0), Vector2i(0, -2)]:
		var q := novo_i.duplicate()
		q.x += d.x
		q.y += d.y
		if cabe(q, id):
			return move(id, q)
	return false


## mesma peça com um quarto de volta, mantendo o meio no lugar
func girado(i: Dictionary) -> Dictionary:
	var q := i.duplicate()
	var a := Dados.tamanho(i.t, i.r)
	q.r = (int(i.r) + 1) % 4
	var b := Dados.tamanho(i.t, q.r)
	q.x = int(i.x) + int(floor((a.x - b.x) / 2.0))
	q.y = int(i.y) + int(floor((a.y - b.y) / 2.0))
	return q


func pinta(id: int, cor: String) -> void:
	var i := pega(id)
	if not i.is_empty() and i.c != cor:
		lembra()
		i.c = cor


## tira da sala e põe na caixa de guardados, junto com o que estava em cima
func guarda(id: int) -> bool:
	var i := pega(id)
	if i.is_empty():
		return false
	lembra()
	for f in filhos(id):
		guardados.append({"t": f.t, "c": f.c})
		itens.erase(f)
	guardados.append({"t": i.t, "c": i.c})
	itens.erase(i)
	return true


func duplica(id: int) -> int:
	var i := pega(id)
	if i.is_empty():
		return -1
	var c := i.duplicate()
	c.em = -1
	var perto := Vector2.ZERO if e_parede(c) else Vector2(area(c).get_center())
	return poe(c) if lugar_livre(c, perto) else -1


## uma peça saiu da caixa e voltou para a sala
func tira_da_caixa(t: String, c: String) -> void:
	for k in guardados.size():
		if guardados[k].t == t and guardados[k].c == c:
			guardados.remove_at(k)
			return


func tem_na_caixa(t: String) -> bool:
	return guardados.any(func(g: Dictionary) -> bool: return g.t == t)


## tira da caixa uma peça deste tipo, de preferência da mesma cor
func tira_tipo(t: String, c := "") -> bool:
	for passe in 2:
		for k in guardados.size():
			if guardados[k].t == t and (passe == 1 or guardados[k].c == c):
				guardados.remove_at(k)
				return true
	return false


## quantas peças de cada tipo existem aqui (sala e caixa)
func conta() -> Dictionary:
	var r := {}
	for l: Array[Dictionary] in [itens, guardados]:
		for i in l:
			r[i.t] = int(r.get(i.t, 0)) + 1
	return r


## tira de vez uma peça deste tipo: da caixa, ou a última posta na sala (o que estava em cima vai para a caixa)
func some(t: String) -> void:
	if tira_tipo(t):
		return
	for k in range(itens.size() - 1, -1, -1):
		if itens[k].t == t:
			var i := itens[k]
			for f in filhos(i.id):
				guardados.append({"t": f.t, "c": f.c})
				itens.erase(f)
			itens.erase(i)
			return


## o passado não vale mais (mudou de cômodo)
func esquece_tudo() -> void:
	_antes.clear()
	_depois.clear()


func limpa_caixa() -> void:
	if not guardados.is_empty():
		lembra()
		guardados.clear()


## troca a sala inteira por outra, sem mexer na caixa
func troca_tudo(d: Dictionary) -> void:
	lembra()
	var g := guardados.duplicate(true)
	de_dic(d)
	guardados = g


func esvazia() -> void:
	if itens.is_empty():
		return
	lembra()
	for i in itens:
		guardados.append({"t": i.t, "c": i.c})
	itens.clear()


## troca o tamanho da sala. o que não couber vai para os guardados
func muda_tamanho(novo_tam: String) -> int:
	if novo_tam == tam or not Dados.casca.tamanhos.has(novo_tam):
		return 0
	lembra()
	tam = novo_tam
	n = int(Dados.casca.tamanhos[tam])
	var fora := 0
	for i: Dictionary in itens.duplicate():
		if not itens.has(i):
			continue
		var ok := (area_parede(i).end.x <= n * 8) if e_parede(i) else Rect2i(0, 0, n, n).encloses(area(i))
		if not ok and not e_parede(i) and i.em == -1:
			var q := i.duplicate()
			var s := Dados.tamanho(i.t, i.r)
			q.x = mini(i.x, n - s.x)
			q.y = mini(i.y, n - s.y)
			if q.x >= 0 and q.y >= 0 and cabe(q, i.id):
				for f in filhos(i.id):
					var g := acompanha(i, q, f)
					f.x = g.x
					f.y = g.y
				i.x = q.x
				i.y = q.y
				i.em = apoio(i, i.id)      # pode ter ido parar em cima de uma mesa
				ok = true
		if not ok:
			for f in filhos(i.id):
				guardados.append({"t": f.t, "c": f.c})
				itens.erase(f)
				fora += 1
			guardados.append({"t": i.t, "c": i.c})
			itens.erase(i)
			fora += 1
	return fora


func muda_casca(campo: String, valor: String, cor := "") -> void:
	lembra()
	set(campo, valor)
	if cor != "":
		set("cor_" + campo, cor)


# ---------------------------------------------------------------- desfazer
func lembra() -> void:
	_antes.append(JSON.stringify(para_dic()))
	if _antes.size() > HISTORICO:
		_antes.pop_front()
	_depois.clear()


## o que acabou de ser lembrado não vale: nada mudou de verdade
func esquece_ultimo() -> void:
	_antes.pop_back()


func pode_desfazer() -> bool:
	return not _antes.is_empty()


func pode_refazer() -> bool:
	return not _depois.is_empty()


func desfaz() -> bool:
	return _volta(_antes, _depois)


func refaz() -> bool:
	return _volta(_depois, _antes)


func _volta(de: Array[String], para: Array[String]) -> bool:
	if de.is_empty():
		return false
	para.append(JSON.stringify(para_dic()))
	de_dic(JSON.parse_string(de.pop_back()))
	return true
