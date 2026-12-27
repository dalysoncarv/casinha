extends Node
## Os fuxicos (a moeda da casinha), o nível de aconchego e o extrato.

signal mudou
signal recebeu(quanto: int, origem: String)
signal subiu(nivel: int, premio: int, presente: String)

const HISTORICO := 80
const ORIGENS := {"presenca": "Tempo na casinha", "musica": "Ouvindo música", "offline": "Com o jogo fechado", "tarefa": "Tarefas do dia", "semana": "Evento da semana", "festa": "Missão da época", "objetivo": "Objetivos", "pedido": "Pedidos dos moradores",
	"jogo": "Minijogos", "horta": "Horta", "nivel": "Subiu de nível", "venda": "Vendas", "presente": "Presentes"}
## a cada cinco níveis chega um presente que não se compra
const PRESENTES := {5: "movel:porquinho", 10: "movel:neon_casa", 15: "costas:casco", 20: "movel:tapete_ceu", 25: "costas:fada", 30: "parede:galaxia", 35: "movel:capivara", 40: "piso:nuvens"}

var saldo := 0
var ganho := 0                     ## tudo o que já recebeu na vida (vendas não contam): é o que faz o nível subir
var gasto := 0
var nivel := 1
var por := {}                      ## origem -> quanto já rendeu
var historico: Array = []          ## [quando, valor, texto]


func abre(d: Dictionary) -> void:
	saldo = maxi(int(d.get("saldo", 0)), 0)
	ganho = maxi(int(d.get("ganho", 0)), 0)
	gasto = maxi(int(d.get("gasto", 0)), 0)
	nivel = maxi(int(d.get("nivel", nivel_de(ganho))), 1)
	por = {}
	var p: Variant = d.get("por")
	if p is Dictionary:
		for k: String in p:
			por[k] = int(p[k])
	historico = []
	for h: Variant in (d.get("historico") if d.get("historico") is Array else []):
		if h is Array and h.size() == 3:
			historico.append([int(h[0]), int(h[1]), str(h[2])])
	mudou.emit()


func para_dic() -> Dictionary:
	return {"saldo": saldo, "ganho": ganho, "gasto": gasto, "nivel": nivel, "por": por.duplicate(), "historico": historico.duplicate(true)}


## quanto precisa ter recebido na vida para chegar no nível
static func para_nivel(n: int) -> int:
	return 60 * (n - 1) * (n - 1)


static func nivel_de(total: int) -> int:
	return int(floor(sqrt(total / 60.0))) + 1


## 0 a 1: quanto falta para o próximo nível
func andamento() -> float:
	var a := para_nivel(nivel)
	return clampf(float(ganho - a) / float(para_nivel(nivel + 1) - a), 0, 1)


func recebe(n: int, origem: String, texto := "") -> void:
	if n <= 0:
		return
	saldo += n
	por[origem] = int(por.get(origem, 0)) + n
	_anota(n, texto if texto != "" else ORIGENS.get(origem, origem))
	if origem != "venda":
		ganho += n
		_sobe()
	recebeu.emit(n, origem)
	mudou.emit()
	Cofre.mudou(true)


static func premio_nivel(n: int) -> int:
	return 20 + 5 * n


func _sobe() -> void:
	while ganho >= para_nivel(nivel + 1):
		nivel += 1
		var premio := premio_nivel(nivel)
		saldo += premio
		por["nivel"] = int(por.get("nivel", 0)) + premio
		_anota(premio, "Nível %d" % nivel)
		var presente: String = PRESENTES.get(nivel, "")
		if presente != "" and not Acervo.tem(presente):
			Acervo.ganha(presente)
		subiu.emit(nivel, premio, presente)


func pode(n: int) -> bool:
	return saldo >= n


func paga(n: int, texto: String) -> bool:
	if n < 0 or saldo < n:
		return false
	if n == 0:
		return true
	saldo -= n
	gasto += n
	_anota(-n, texto)
	mudou.emit()
	Cofre.mudou(true)
	return true


## tira o que não devia ter entrado (relógio adiantado), junto com o prêmio dos níveis que isso adiantou.
## devolve o que faltou para completar
func devolve(n: int, texto: String) -> int:
	if n <= 0:
		return 0
	ganho = maxi(ganho - n, 0)
	while nivel > 1 and ganho < para_nivel(nivel):
		n += premio_nivel(nivel)
		nivel -= 1
	var t := mini(n, saldo)
	saldo -= t
	if t > 0:
		_anota(-t, texto)
	mudou.emit()
	return n - t


## compra desfeita: volta o dinheiro e o gasto
func estorna(n: int, texto: String) -> void:
	saldo += n
	gasto = maxi(gasto - n, 0)
	_anota(n, texto)
	mudou.emit()
	Cofre.mudou(true)


func _anota(v: int, texto: String) -> void:
	var t := int(Relogio.agora())
	# ganhos miúdos e seguidos viram uma linha só
	if not historico.is_empty() and historico[-1][2] == texto and v > 0 and int(historico[-1][1]) > 0 and t - int(historico[-1][0]) < 3600:
		historico[-1][1] += v
		return
	historico.append([t, v, texto])
	if historico.size() > HISTORICO:
		historico.pop_front()


## 12345 -> "12.345"
static func formata(n: int) -> String:
	var s := str(absi(n))
	var r := ""
	while s.length() > 3:
		r = "." + s.right(3) + r
		s = s.left(-3)
	return ("-" if n < 0 else "") + s + r
