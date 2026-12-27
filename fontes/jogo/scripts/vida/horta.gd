extends Node
## A horta: cresce no tempo da casinha, com o jogo aberto ou fechado.

signal mudou
signal madurou(planta: String)

## id: [nome, segundos, custo, rende, nível, cor da planta madura, cor do fruto]
const PLANTAS := {
	"coentro": ["Coentro", 300, 2, 5, 1, "5bb05a", "7fc05a"], "alface": ["Alface", 1200, 3, 8, 1, "7fc05a", "c3cf5e"], "tomate": ["Tomate", 3600, 6, 15, 2, "2f7a56", "d2504a"], "milho": ["Milho", 10800, 8, 21, 4, "5bb05a", "f6d25c"],
	"macaxeira": ["Macaxeira", 28800, 12, 32, 7, "2f7a56", "8a5a3a"], "abacaxi": ["Abacaxi", 57600, 16, 43, 11, "5fa8a0", "f0b04f"], "girassol": ["Girassol", 86400, 20, 56, 16, "5bb05a", "f6d25c"],
}
const REGAS := 3
const ENTRE_REGAS := 600.0         ## segundos até a terra secar de novo
const ADIANTA := 0.08              ## cada rega adianta 8% do tempo
const DOURADA := 0.05              ## chance de a colheita sair dourada e valer três vezes

var canteiros: Array = []          ## [{p, desde, regas, molhou}] ou {} vazio
var _avisou := {}


func abre(d: Dictionary) -> void:
	canteiros = []
	for c: Variant in (d.get("canteiros") if d.get("canteiros") is Array else []):
		if c is Dictionary and PLANTAS.has(c.get("p", "")):
			canteiros.append({"p": str(c.p), "desde": float(c.get("desde", 0)), "regas": clampi(int(c.get("regas", 0)), 0, REGAS), "molhou": float(c.get("molhou", -99999))})
		else:
			canteiros.append({})
	_completa()
	_avisou.clear()
	for k in canteiros.size():
		_avisou[k] = pronta(k)


func para_dic() -> Dictionary:
	return {"canteiros": canteiros.duplicate(true)}


func _completa() -> void:
	while canteiros.size() < Acervo.valor_melhoria("canteiro"):
		canteiros.append({})


func _ready() -> void:
	Acervo.mudou.connect(func() -> void:
		if canteiros.size() < Acervo.valor_melhoria("canteiro"):
			_completa()
			mudou.emit())


## chamado de vez em quando para avisar o que ficou pronto
func confere() -> void:
	for k in canteiros.size():
		var v := pronta(k)
		if v and not _avisou.get(k, false):
			madurou.emit(canteiros[k].p)
		_avisou[k] = v


## 0 = acabou de plantar, 1 = pronta
func cresceu(k: int) -> float:
	var c: Dictionary = canteiros[k]
	if c.is_empty():
		return 0.0
	var t: float = PLANTAS[c.p][1]
	return clampf((Relogio.vivido - c.desde) / t + c.regas * ADIANTA, 0, 1)


func falta(k: int) -> float:
	return maxf((1.0 - cresceu(k)) * PLANTAS[canteiros[k].p][1], 0) if not canteiros[k].is_empty() else 0.0


func pronta(k: int) -> bool:
	return not canteiros[k].is_empty() and cresceu(k) >= 1.0


func prontas() -> int:
	return range(canteiros.size()).filter(pronta).size()


func liberada(p: String) -> bool:
	return Carteira.nivel >= int(PLANTAS[p][4])


func planta(k: int, p: String) -> bool:
	if not canteiros[k].is_empty() or not liberada(p) or not Carteira.paga(PLANTAS[p][2], "Sementes de " + PLANTAS[p][0]):
		return false
	canteiros[k] = {"p": p, "desde": Relogio.vivido, "regas": 0, "molhou": -99999.0}
	_avisou[k] = false
	Missoes.conta("plantou")
	mudou.emit()
	Cofre.mudou(true)
	return true


func pode_regar(k: int) -> bool:
	var c: Dictionary = canteiros[k]
	return not c.is_empty() and not pronta(k) and c.regas < REGAS and absf(Relogio.vivido - c.molhou) >= minf(ENTRE_REGAS, PLANTAS[c.p][1] * 0.15)


func rega(k: int) -> bool:
	if not pode_regar(k):
		return false
	canteiros[k].regas += 1
	canteiros[k].molhou = Relogio.vivido
	Missoes.conta("regou")
	mudou.emit()
	Cofre.mudou()
	return true


## devolve {valor, dourada} ou vazio
func colhe(k: int) -> Dictionary:
	if not pronta(k):
		return {}
	var p: String = canteiros[k].p
	canteiros[k] = {}
	var ouro := randf() < DOURADA
	var v := int(PLANTAS[p][3]) * (3 if ouro else 1)
	Carteira.recebe(v, "horta", "Colheita")
	Missoes.conta("colheu")
	mudou.emit()
	Cofre.mudou(true)
	return {"valor": v, "dourada": ouro, "planta": p}


## arranca antes da hora (sem devolver as sementes)
func arranca(k: int) -> void:
	canteiros[k] = {}
	mudou.emit()
	Cofre.mudou()
