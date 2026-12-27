class_name Pedidos
extends RefCounted
## O que os moradores pedem, e a amizade com cada um. Atender dá fuxicos e corações.

const JUNTOS := 3                  ## pedidos ao mesmo tempo
const POR_DIA := 6
const ESPERA := 25.0               ## minutos de casinha entre um pedido e outro
const CORACAO := [0, 2, 5, 9, 14, 20, 27, 35, 44, 54, 65]      ## pontos para cada coração
const PREMIO_CORACAO := 25         ## vezes o número do coração

## tipo -> [chave que o pedido acompanha, quanto, fuxicos, pontos de amizade, texto]
const TIPOS := {
	"conversa": ["chamou", 3, 25, 1, "Passa aqui para conversar comigo? É só me dar um oi umas três vezes."],
	"alto": ["voou", 2, 25, 1, "Me joga para o alto! Duas vezes!"],
	"luzes": ["acendeu", 3, 25, 1, "Vamos brincar com as luzes? Acende e apaga umas três."],
	"visual": ["visual", 1, 35, 1, "Estou querendo mudar de visual. Me ajuda?"],
	"memoria": ["memoria", 1, 45, 2, "Aposto que você não vence uma partida de Memória!"],
	"caju": ["caju", 25, 45, 2, "Estou com vontade de caju. Pega uns 25 para mim?"],
	"mudanca": ["linhas", 5, 45, 2, "Me ajuda com a mudança? Cinco fileiras e está ótimo."],
	"peixe": ["peixes", 2, 45, 2, "Vamos pescar? Dois peixes e eu fico feliz."],
	"horta": ["colheu", 2, 40, 2, "A horta está linda. Colhe duas plantas para mim?"],
	"musica": ["min_musica", 5, 40, 2, "Coloca uma música! Quero dançar uns cinco minutos."],
	"movel": ["", 1, 0, 3, "Queria tanto ter isto aqui: %s."],
	"cor": ["", 1, 35, 2, "Acho que %s ficaria linda em outra cor."],
}

var ativos: Array = []             ## [{quem, tipo, alvo, feito, meta}]
var amizade := {}                  ## id do morador -> pontos
var hoje := {"dia": 0, "feitos": 0}
var _prox := 3.0                   ## minutos de casinha até o próximo


func abre(d: Dictionary) -> void:
	ativos = []
	for p: Variant in (d.get("ativos") if d.get("ativos") is Array else []):
		if p is Dictionary and TIPOS.has(p.get("tipo", "")):
			ativos.append({"quem": str(p.get("quem", "")), "tipo": str(p.tipo), "alvo": str(p.get("alvo", "")), "feito": int(p.get("feito", 0)), "meta": maxi(int(p.get("meta", 1)), 1)})
	amizade = {}
	if d.get("amizade") is Dictionary:
		for k: String in d.amizade:
			amizade[k] = maxi(int(d.amizade[k]), 0)
	var h: Variant = d.get("hoje")
	hoje = {"dia": int(h.get("dia", 0)), "feitos": int(h.get("feitos", 0))} if h is Dictionary else {"dia": 0, "feitos": 0}
	_prox = clampf(float(d.get("prox", 3.0)), 0, ESPERA * 2)


func para_dic() -> Dictionary:
	return {"ativos": ativos.duplicate(true), "amizade": amizade.duplicate(), "hoje": hoje.duplicate(), "prox": _prox}


func confere_dia() -> void:
	var d := Relogio.dia()
	if d > int(hoje.dia):
		hoje = {"dia": d, "feitos": 0}
		_prox = minf(_prox, 1.0)      # dia novo, sempre tem alguém querendo alguma coisa


## um minuto de casinha passou
func passou_minuto() -> void:
	_prox -= 1.0
	if _prox <= 0 and ativos.size() < JUNTOS and int(hoje.feitos) + ativos.size() < POR_DIA:
		_prox = ESPERA * randf_range(0.7, 1.2)
		novo()


func _casa() -> Casa:
	return Missoes.casa


func novo() -> bool:
	var casa := _casa()
	if casa == null or casa.fichas.is_empty():
		return false
	var livres := casa.fichas.filter(func(f: Dictionary) -> bool: return not ativos.any(func(p: Dictionary) -> bool: return p.quem == f.id))
	if livres.is_empty():
		return false
	var f: Dictionary = livres.pick_random()
	var ops := []
	for t: String in TIPOS:
		if ativos.any(func(p: Dictionary) -> bool: return p.tipo == t) or t == "musica" and not Missoes.teve_musica:
			continue
		ops.append(t)
	var t: String = ops.pick_random()
	var p := {"quem": f.id, "tipo": t, "alvo": "", "feito": 0, "meta": int(TIPOS[t][1])}
	if t == "movel":
		p.alvo = _escolhe_movel()
	elif t == "cor":
		var c := casa.planta.itens.filter(func(i: Dictionary) -> bool: return Dados.cor_fabrica(i.t) != "")
		p.alvo = c.pick_random().t if not c.is_empty() else ""
	if t in ["movel", "cor"] and p.alvo == "":
		p.merge({"tipo": "conversa", "meta": 3}, true)
	ativos.append(p)
	Missoes.mudou.emit()
	Cofre.mudou()
	return true


## algo que ainda não está na sala e cabe no bolso
func _escolhe_movel() -> String:
	var casa := _casa()
	var teto := maxi(150, int(Carteira.saldo * 0.7))
	var c := Dados.ordem.filter(func(t: String) -> bool:
		var v := Precos.de("movel:" + t)
		return v > 0 and v <= teto and not casa.planta.itens.any(func(i: Dictionary) -> bool: return i.t == t) and not (Dados.tipo(t).has("parede") and casa.planta.parede == "nenhuma"))
	return c.pick_random() if not c.is_empty() else ""


func texto(p: Dictionary) -> String:
	var t: String = TIPOS[p.tipo][4]
	return t % (("“%s”" % Dados.tipo(p.alvo).nome) if Dados.moveis.has(p.alvo) else "alguma coisa") if t.contains("%s") else t


## vale mais atender quem pediu um móvel caro
func premio(p: Dictionary) -> int:
	var v: int = TIPOS[p.tipo][2]
	if p.tipo == "movel":
		v = clampi(int(Precos.de("movel:" + p.alvo) * 0.25), 30, 250)
	return Missoes.escala(v)


## o jogo contou alguma coisa. quem = morador envolvido, quando faz diferença
func aconteceu(chave: String, n: int, quem := "", alvo := "") -> void:
	for p: Dictionary in ativos:
		if p.feito >= p.meta:
			continue
		var serve: bool = TIPOS[p.tipo][0] == chave
		if p.tipo in ["conversa", "alto", "visual"]:
			serve = serve and quem == p.quem
		elif p.tipo == "movel":
			serve = chave == "postos" and alvo == p.alvo
		elif p.tipo == "cor":
			serve = chave == "pintou" and alvo == p.alvo
		if serve:
			p.feito = mini(p.feito + n, p.meta)
			if p.feito >= p.meta:
				Missoes.completou.emit("%s ficou feliz com o que você fez!" % nome_de(p.quem))


func nome_de(id: String) -> String:
	if _casa():
		for f in _casa().fichas:
			if f.id == id:
				return f.nome
	return "Alguém"


func prontos() -> int:
	return ativos.filter(func(p: Dictionary) -> bool: return p.feito >= p.meta).size()


func recebe(k: int) -> int:
	if k < 0 or k >= ativos.size() or ativos[k].feito < ativos[k].meta:
		return 0
	var p: Dictionary = ativos[k]
	ativos.remove_at(k)
	hoje.feitos += 1
	var v := premio(p)
	Carteira.recebe(v, "pedido", "Pedido de " + nome_de(p.quem))
	var antes := coracoes(p.quem)
	amizade[p.quem] = int(amizade.get(p.quem, 0)) + int(TIPOS[p.tipo][3])
	for c in range(antes + 1, coracoes(p.quem) + 1):
		Carteira.recebe(PREMIO_CORACAO * c, "pedido", "Amizade com " + nome_de(p.quem))
		v += PREMIO_CORACAO * c
	Missoes._festeja()
	Missoes.conta("pedidos")
	return v


## deixa para lá, sem prejuízo: outro pedido aparece depois
func dispensa(k: int) -> void:
	if k >= 0 and k < ativos.size():
		ativos.remove_at(k)
		Missoes.mudou.emit()
		Cofre.mudou()


## alguém foi embora: os pedidos dele somem, a amizade fica guardada
func confere_gente() -> void:
	if _casa() == null:
		return
	var ids := _casa().fichas.map(func(f: Dictionary) -> String: return f.id)
	ativos = ativos.filter(func(p: Dictionary) -> bool: return ids.has(p.quem))


func coracoes(id: String) -> int:
	var n := 0
	for k in range(1, CORACAO.size()):
		n += int(int(amizade.get(id, 0)) >= CORACAO[k])
	return n


func maior_amizade() -> int:
	var m := 0
	for id: String in amizade:
		m = maxi(m, coracoes(id))
	return m


func soma_amizades() -> int:
	var m := 0
	for id: String in amizade:
		m += coracoes(id)
	return m
