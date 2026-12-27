extends Node
## O tempo da casinha: quanto passou com o jogo fechado, quanto isso rendeu e a proteção contra relógio mexido.
## Não precisa de internet nem de programa em segundo plano: na volta, compara a hora de agora com a última hora já contada.
##
## Proteção: cada ganho com o jogo fechado fica anotado como [de, até, fuxicos]. Um pedaço do tempo nunca rende duas vezes.
## Se o relógio do Windows for adiantado, o ganho vem; quando ele voltar ao normal, o que rendeu "no futuro" é devolvido.
## Mas se o errado é o relógio de agora (pilha da placa-mãe fraca, data de anos atrás), ninguém perde nada: a conta espera ele se acertar.

signal rendeu                      ## tem recompensa esperando na tela de volta
signal ajustou(quanto: int)        ## o relógio voltou no tempo e a conta foi refeita
signal atrasou                     ## o relógio de agora está errado: a conta fica parada, sem tirar nada
signal virou_dia(dia: int)

const TOLERA := 300.0              ## acerto pequeno de relógio não é nada
const SALTO := 120.0               ## o computador dormiu (ou o relógio pulou) com o jogo aberto
const METADE := 48.0               ## horas até onde rende metade
const LIMITE := 168.0              ## horas até onde rende um quarto; depois disso, para
const ESPERA := 3 * 86400.0        ## se o relógio "errado" andar três dias, é ele que vale
const MIUDO := 600                 ## ausência menor que isso entra direto, sem tela

var desvio := 0.0                  ## os testes andam no tempo por aqui
var coberto := 0.0                 ## até que hora o tempo já foi contado
var vivido := 0.0                  ## segundos de vida da casinha (aberta + fechada). é o relógio da horta
var creditos: Array = []           ## [de, até, fuxicos]
var divida := 0                    ## devolução que não coube no saldo: os próximos ganhos fechados pagam primeiro
var pendente := {"moedas": 0, "seg": 0.0, "cheio": 0.0}
var fora_total := 0.0              ## segundos somados com o jogo fechado
var nascida := 0.0                 ## a hora mais antiga em que a casinha já esteve aberta
var atraso := 0.0                  ## > 0: o relógio está errado desde essa hora (dele)
var ligado := false
var _sobra := 0.0
var _um := 0.0
var _dia := 0


func agora() -> float:
	return Time.get_unix_time_from_system() + desvio


func _fuso() -> float:
	return float(Time.get_time_zone_from_system().bias) * 60.0


## dia corrido, na hora local. com o relógio errado, continua no último dia certo
func dia(t := -1.0) -> int:
	return int(floor(((_certa() if t < 0 else t) + _fuso()) / 86400.0))


func _certa() -> float:
	return coberto if atraso > 0 else agora()


## semana corrida, começando na segunda
func semana() -> int:
	return int(floor((dia() + 3) / 7.0))


func resta_do_dia() -> float:
	return 86400.0 - fposmod(_certa() + _fuso(), 86400.0)


## "8 h 20 min"
static func fala(seg: float) -> String:
	var m := int(seg / 60.0)
	if m < 1:
		return "menos de um minuto"
	if m < 60:
		return "%d min" % m
	if m < 1440:
		return "%d h" % (m / 60) + (" %d min" % (m % 60) if m % 60 > 0 else "")
	var h := m / 60
	return ("%d dia" if h / 24 == 1 else "%d dias") % (h / 24) + (" e %d h" % (h % 24) if h % 24 > 0 else "")


func abre(d: Dictionary) -> void:
	coberto = float(d.get("coberto", 0))
	vivido = maxf(float(d.get("vivido", 0)), 0)
	divida = maxi(int(d.get("divida", 0)), 0)
	fora_total = maxf(float(d.get("fora", 0)), 0)
	_sobra = clampf(float(d.get("sobra", 0)), 0, 1)
	creditos = []
	for c: Variant in (d.get("creditos") if d.get("creditos") is Array else []):
		if c is Array and c.size() == 3:
			creditos.append([float(c[0]), float(c[1]), int(c[2])])
	nascida = float(d.get("nascida", creditos[0][0] if not creditos.is_empty() else coberto))
	atraso = maxf(float(d.get("atraso", 0)), 0)
	var p: Variant = d.get("pendente")
	pendente = {"moedas": maxi(int(p.get("moedas", 0)), 0), "seg": maxf(float(p.get("seg", 0)), 0), "cheio": maxf(float(p.get("cheio", 0)), 0)} if p is Dictionary else {"moedas": 0, "seg": 0.0, "cheio": 0.0}
	ligado = true
	confere(true)
	_dia = dia()


func para_dic() -> Dictionary:
	return {"nascida": nascida, "atraso": atraso, "coberto": coberto, "vivido": vivido, "divida": divida, "fora": fora_total, "sobra": _sobra, "creditos": creditos.duplicate(true), "pendente": pendente.duplicate()}


func _process(dt: float) -> void:
	if not ligado:
		return
	_um += dt
	if _um < 1.0:
		return
	_um = 0
	confere(false)
	if dia() != _dia:
		_dia = dia()
		virou_dia.emit(_dia)


## compara a hora de agora com a última hora contada
func confere(abrindo: bool) -> void:
	var t := agora()
	if coberto <= 0:
		coberto = t
		nascida = t
		return
	var d := t - coberto
	if d < -TOLERA:
		if _esta_errado(t):
			_espera(t, abrindo)
			return
		_voltou_no_tempo(t)
	atraso = 0
	if d < -TOLERA:
		return
	elif d > SALTO or (abrindo and d > 0):
		_ausencia(coberto, t)
		coberto = t
	elif d > 0:
		vivido += d
		coberto = t


func por_hora() -> float:
	return Acervo.valor_melhoria("rede") + 0.5 * mini(Acervo.moradores, 8)


func horas_cheias() -> float:
	return float(Acervo.valor_melhoria("cofrinho"))


## quanto rende ficar 'seg' segundos com o jogo fechado
func rende(seg: float) -> float:
	var h := maxf(seg, 0) / 3600.0
	var c := horas_cheias()
	return por_hora() * (minf(h, c) + 0.5 * clampf(h - c, 0, METADE - c) + 0.25 * clampf(h - METADE, 0, LIMITE - METADE))


func _ausencia(de: float, ate: float) -> void:
	var seg := ate - de
	var v := rende(seg) + _sobra
	var m := int(floor(v))
	_sobra = v - m
	vivido += seg
	fora_total += seg
	if m > 0 or seg > TOLERA:
		creditos.append([de, ate, m])
		if creditos.size() > 60:       # junta os dois mais velhos
			var a: Array = creditos.pop_front()
			creditos[0] = [a[0], creditos[0][1], int(a[2]) + int(creditos[0][2])]
	var paga := mini(divida, m)
	divida -= paga
	pendente.moedas += m - paga
	pendente.seg += seg
	pendente.cheio = horas_cheias()
	Cofre.mudou(true)
	rendeu.emit()


## o relógio voltou. quem está errado: o de antes (foi adiantado) ou o de agora?
## é o de agora se a hora for anterior à própria casinha, ou se boa parte do tempo "desfeito" foi vivida com o jogo aberto
func _esta_errado(t: float) -> bool:
	if t < nascida - TOLERA:
		return true
	var fechado := 0.0
	var n := 0
	for c: Array in creditos:
		if c[1] > t:
			fechado += c[1] - maxf(c[0], t)
			n += 1
	var aberto := coberto - t - fechado
	return n >= 3 and aberto > 7200.0 and aberto > 0.04 * (coberto - t)


func _espera(t: float, abrindo: bool) -> void:
	if atraso <= 0 or t < atraso:
		var novo := atraso <= 0
		atraso = t
		if novo:
			atrasou.emit()
	if not abrindo:
		vivido += 1.0
	if t - atraso > ESPERA:
		creditos = []
		coberto = t
		nascida = minf(nascida, t)
		atraso = 0
		Cofre.mudou()


func _voltou_no_tempo(t: float) -> void:
	var tira := 0
	var seg := 0.0
	var ficam := []
	for c: Array in creditos:
		if c[1] <= t + TOLERA:
			ficam.append(c)
			continue
		var vale := 0
		if c[0] < t:
			vale = mini(int(rende(t - c[0])), int(c[2]))
			ficam.append([c[0], t, vale])
		tira += int(c[2]) - vale
		seg += c[1] - maxf(c[0], t)
	creditos = ficam
	vivido = maxf(vivido - seg, 0)
	fora_total = maxf(fora_total - seg, 0)
	coberto = t
	var falta := tira
	var p := mini(falta, int(pendente.moedas))
	pendente.moedas -= p
	pendente.seg = maxf(pendente.seg - seg, 0)
	falta = Carteira.devolve(falta - p, "Acerto do relógio")
	divida += falta
	Cofre.mudou(true)
	if tira > 0:
		ajustou.emit(tira)


## entrega o que está esperando. devolve quanto foi
func recebe() -> int:
	var m := int(pendente.moedas)
	var seg: float = pendente.seg
	pendente = {"moedas": 0, "seg": 0.0, "cheio": 0.0}
	if m > 0:
		Carteira.recebe(m, "offline", "Com o jogo fechado (%s)" % fala(seg))
	else:
		Cofre.mudou()
	return m
