extends Node
## Os minijogos por trás da tela: recordes, prêmio de cada rodada, álbum de peixes e o cansaço de repetir demais no mesmo dia.

signal mudou

const LISTA := {
	"memoria": {"nome": "Memória", "texto": "Ache os pares de móveis", "icone": "memoria"},
	"caju": {"nome": "Chuva de caju", "texto": "Um morador corre para pegar tudo", "icone": "caju"},
	"mudanca": {"nome": "Mudança", "texto": "Encaixe as caixas sem pressa", "icone": "caixas"},
	"pesca": {"nome": "Pescaria", "texto": "Fisgue na hora certa e complete o álbum", "icone": "peixe"},
}
## rodadas do mesmo jogo no dia -> quanto o prêmio vale
const FAIXAS := [[4, 1.0], [8, 0.6], [9999, 0.3]]

## id: [nome, raridade, fuxicos, dificuldade 0..1, hora boa ("" = qualquer), cor, cor da barriga, tamanho em cm]
const PEIXES := {
	"piaba": ["Piaba", 0, 3, 0.10, "", "a9b8c8", "f4efe8", [4, 9]], "tilapia": ["Tilápia", 0, 4, 0.18, "", "8c8a98", "f3e0c0", [18, 34]], "traira": ["Traíra", 0, 4, 0.25, "", "8a5a3a", "d9a066", [20, 42]], "sardinha": ["Sardinha", 0, 3, 0.12, "dia", "6fb7e0", "f4efe8", [10, 20]],
	"botinha": ["Bota velha", 0, 2, 0.02, "", "5a3b34", "8a5a3a", [36, 44]], "curimata": ["Curimatã", 1, 7, 0.32, "", "c3cf5e", "f3e0c0", [25, 50]], "tucunare": ["Tucunaré", 1, 8, 0.42, "dia", "f0b04f", "f6d25c", [30, 70]], "pirapora": ["Piau", 1, 7, 0.36, "", "d9a066", "f4efe8", [22, 44]],
	"camarao": ["Camarão", 1, 8, 0.30, "noite", "ee8a45", "f3e0c0", [8, 18]], "cascudo": ["Cascudo", 1, 7, 0.38, "noite", "3d3850", "8a5a3a", [16, 36]], "pintado": ["Surubim", 2, 14, 0.55, "noite", "a7a6b4", "f4efe8", [60, 130]], "dourado": ["Dourado", 2, 15, 0.62, "dia", "f6d25c", "ee8a45", [50, 100]],
	"baiacu": ["Baiacu", 2, 13, 0.50, "", "c3cf5e", "f4efe8", [12, 28]], "pirarucu": ["Pirarucu", 3, 28, 0.75, "", "2f7a56", "d2504a", [120, 220]], "peixelua": ["Peixe-lua", 3, 30, 0.80, "noite", "8fd0c8", "fff0b0", [90, 180]], "encantado": ["Peixe encantado", 4, 60, 0.92, "", "c08ad0", "8fd0c8", [33, 77]],
}
const CHANCE := [100, 42, 13, 3.2, 0.9]   ## peso de cada raridade no sorteio

var recordes := {}
var rodadas := {}                  ## dia -> {jogo: n}
var peixes := {}                   ## espécie -> {n, maior}


func abre(d: Dictionary) -> void:
	recordes = Missoes._numeros(d.get("recordes"))
	rodadas = {}
	if d.get("rodadas") is Dictionary:
		for k: String in d.rodadas:
			rodadas[k] = Missoes._numeros(d.rodadas[k])
	peixes = {}
	if d.get("peixes") is Dictionary:
		for p: String in d.peixes:
			if PEIXES.has(p) and d.peixes[p] is Dictionary:
				peixes[p] = {"n": int(d.peixes[p].get("n", 0)), "maior": int(d.peixes[p].get("maior", 0))}


func para_dic() -> Dictionary:
	return {"recordes": recordes.duplicate(), "rodadas": rodadas.duplicate(true), "peixes": peixes.duplicate(true)}


func recorde(j: String) -> int:
	return int(recordes.get(j, 0))


func feitas(j: String) -> int:
	return int(rodadas.get(str(Relogio.dia()), {}).get(j, 0))


## quanto o prêmio da próxima rodada vale (1 = inteiro)
func fator(j: String) -> float:
	for f: Array in FAIXAS:
		if feitas(j) < f[0]:
			return f[1]
	return 0.3


## a rodada acabou. bruto = fuxicos antes do cansaço. devolve quanto entrou
func fim(j: String, bruto: float, pontos := 0) -> int:
	var v := int(round(bruto * fator(j)))
	var k := str(Relogio.dia())
	if not rodadas.has(k):
		rodadas[k] = {}
		while rodadas.size() > 40:
			rodadas.erase(rodadas.keys()[0])
	rodadas[k][j] = int(rodadas[k].get(j, 0)) + 1
	if pontos > recorde(j):
		recordes[j] = pontos
	Carteira.recebe(v, "jogo", LISTA[j].nome)
	Missoes.conta("partidas")
	mudou.emit()
	Cofre.mudou(true)
	return v


# ---------------------------------------------------------------- pescaria
func noite() -> bool:
	return Missoes.casa != null and Missoes.casa.de_noite()


func sorteia_peixe() -> String:
	var soma := 0.0
	var pesos := {}
	for p: String in PEIXES:
		var x: Array = PEIXES[p]
		if x[4] != "" and (x[4] == "noite") != noite():
			continue
		pesos[p] = float(CHANCE[x[1]])
		soma += pesos[p]
	var s := randf() * soma
	for p: String in pesos:
		s -= pesos[p]
		if s <= 0:
			return p
	return "piaba"


## guarda no álbum. devolve {tamanho, novo, recorde}
func pescou(p: String) -> Dictionary:
	var faixa: Array = PEIXES[p][7]
	var cm := int(round(lerpf(faixa[0], faixa[1], pow(randf(), 1.6))))
	var novo := not peixes.has(p)
	var velho: Dictionary = peixes.get(p, {"n": 0, "maior": 0})
	peixes[p] = {"n": int(velho.n) + 1, "maior": maxi(int(velho.maior), cm)}
	Missoes.conta("peixes")
	mudou.emit()
	Cofre.mudou()
	return {"tamanho": cm, "novo": novo, "recorde": not novo and cm > int(velho.maior)}


# ---------------------------------------------------------------- prêmios de cada jogo
## contas num lugar só: a tela, os testes e o simulador usam as mesmas
const MEMORIA := [["Fácil", 6, 4, 14.0], ["Médio", 10, 5, 24.0], ["Difícil", 15, 6, 38.0]]    ## [nome, pares, colunas, fuxicos]
const ISCAS := 5


static func estrelas_memoria(pares: int, jogadas: int) -> int:
	return 3 if jogadas <= pares * 1.7 else (2 if jogadas <= pares * 2.5 else 1)


static func premio_memoria(nivel: int, jogadas: int) -> float:
	return MEMORIA[nivel][3] * [0.0, 0.8, 1.0, 1.25][estrelas_memoria(MEMORIA[nivel][1], jogadas)]


static func premio_caju(cajus: int) -> float:
	return minf(cajus * 0.45, 45.0)


static func premio_mudanca(linhas: int, pontos: int) -> float:
	return minf(linhas * 3.0 + pontos / 50.0, 90.0)


static func fala_recorde(j: String, r: int) -> String:
	return {"memoria": "%d%% de acerto", "caju": "%d cajus", "mudanca": "%d pontos", "pesca": "%d fuxicos num balde"}[j] % r
