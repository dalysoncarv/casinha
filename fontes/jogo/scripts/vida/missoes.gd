extends Node
## Tarefas do dia, evento da semana, missão da época, primeiros passos e objetivos de longo prazo.
## O jogo só avisa o que aconteceu com conta("chave", n); quem decide o que isso vale é aqui.

signal mudou
signal completou(texto: String)    ## algo ficou pronto para receber

const BONUS_DIA := 60
const CARTELA := 7                 ## dias com as três tarefas feitas para fechar uma cartela
const PREMIO_CARTELA := 300

## [id, grupo, chave, texto, quanto, fuxicos, ícone]. uma de cada grupo por dia
const TAREFAS := [
	["postos", "casa", "postos", "Coloque %d peças na sala", 3, 30, "decorar"],
	["pintou", "casa", "pintou", "Troque a cor de %d móveis", 3, 30, "cor"],
	["comprou", "casa", "comprou", "Compre %d coisa na loja", 1, 50, "loja"],
	["clima", "casa", "clima", "Mude o clima %d vez", 1, 25, "chuva"],
	["acendeu", "casa", "acendeu", "Acenda ou apague %d luzes", 4, 25, "lampada"],
	["regou", "casa", "regou", "Regue a horta %d vezes", 4, 35, "planta"],
	["colheu", "casa", "colheu", "Colha %d plantas", 3, 45, "planta"],
	["visual", "gente", "visual", "Mude o visual de alguém %d vezes", 3, 30, "moradores"],
	["chamou", "gente", "chamou", "Dê oi para os moradores %d vezes", 5, 30, "coracao"],
	["voou", "gente", "voou", "Jogue alguém para o alto %d vezes", 3, 30, "moradores"],
	["pedidos", "gente", "pedidos", "Atenda %d pedidos dos moradores", 2, 55, "balao"],
	["min_jogo", "gente", "min_jogo", "Fique %d minutos na casinha", 30, 40, "casa"],
	["memoria", "jogo", "memoria", "Vença %d partida de Memória", 1, 45, "jogos"],
	["caju", "jogo", "caju", "Pegue %d cajus na Chuva de caju", 40, 45, "jogos"],
	["linhas", "jogo", "linhas", "Feche %d fileiras na Mudança", 8, 45, "jogos"],
	["peixes", "jogo", "peixes", "Pesque %d peixes", 4, 45, "jogos"],
	["musicas", "jogo", "musicas", "Ouça %d músicas", 5, 50, "musica"],
	["min_musica", "jogo", "min_musica", "Ouça %d minutos de música", 20, 50, "musica"],
]
const DE_MUSICA := ["musicas", "min_musica"]

const PRIMEIROS := [
	["postos", 1, "Coloque uma peça na sala", 30, "decorar"], ["chamou", 1, "Dê oi para um morador", 20, "coracao"], ["visual", 1, "Mude o visual de um morador", 30, "moradores"],
	["comprou", 1, "Compre algo na loja", 50, "loja"], ["plantou", 1, "Plante algo na horta", 40, "planta"], ["partidas", 1, "Jogue um minijogo", 50, "jogos"],
]

const SEMANAS := [
	["caju", "Semana do caju", "Cajus na Chuva de caju", [60, 200, 450], "jogos"], ["linhas", "Semana da mudança", "Fileiras na Mudança", [15, 50, 110], "jogos"], ["peixes", "Semana da pescaria", "Peixes na Pescaria", [8, 25, 50], "jogos"],
	["memoria", "Semana da memória", "Partidas vencidas na Memória", [2, 6, 12], "jogos"], ["colheu", "Semana da horta", "Plantas colhidas", [8, 24, 50], "planta"], ["pedidos", "Semana da amizade", "Pedidos atendidos", [4, 10, 20], "balao"],
	["postos", "Semana da reforma", "Peças colocadas na sala", [10, 25, 50], "decorar"], ["min_jogo", "Semana do aconchego", "Minutos na casinha", [90, 240, 480], "casa"],
]
const PREMIO_SEMANA := [70, 140, 280]

const OBJETIVOS := [
	{"id": "visitas", "nome": "Dias de casinha", "texto": "dias diferentes de visita", "icone": "casa", "metas": [3, 7, 15, 30, 60, 120], "premios": [50, 100, 200, 400, 800, 1500]},
	{"id": "horas", "nome": "Horas de aconchego", "texto": "horas na casinha", "icone": "relogio", "metas": [1, 5, 20, 50, 100, 200, 300], "premios": [40, 80, 200, 400, 700, 1200, 2500], "itens": {4: "movel:cuco"}},
	{"id": "nivel", "nome": "Lar doce lar", "texto": "nível de aconchego", "icone": "coracao", "metas": [5, 10, 20, 30, 40, 50], "premios": [50, 100, 250, 500, 1000, 2000]},
	{"id": "colecao", "nome": "Colecionador", "texto": "% da coleção", "icone": "loja", "metas": [15, 30, 50, 75, 100], "premios": [100, 300, 800, 2000, 5000]},
	{"id": "variedade", "nome": "Um de cada", "texto": "tipos diferentes de móvel", "icone": "decorar", "metas": [30, 45, 65, 90, 115], "premios": [80, 200, 500, 1000, 2000], "itens": {3: "movel:trofeu"}},
	{"id": "visuais", "nome": "Guarda-roupa cheio", "texto": "roupas, cabelos e acessórios", "icone": "moradores", "metas": [10, 20, 35, 50, 65], "premios": [60, 150, 400, 800, 1600]},
	{"id": "comodos", "nome": "Casa crescendo", "texto": "cômodos", "icone": "casa", "metas": [2, 3, 4], "premios": [300, 800, 1600]},
	{"id": "melhorias", "nome": "Tudo nos trinques", "texto": "melhorias compradas", "icone": "barraca", "metas": [1, 5, 10, 15], "premios": [50, 200, 600, 1500]},
	{"id": "gastou", "nome": "Mão aberta", "texto": "fuxicos gastos", "icone": "fuxico", "metas": [500, 5000, 25000, 75000, 150000], "premios": [50, 150, 400, 1000, 2000]},
	{"id": "vendeu", "nome": "Bazar da casinha", "texto": "coisas vendidas", "icone": "guardar", "metas": [1, 10, 30], "premios": [30, 80, 200]},
	{"id": "postos", "nome": "Decorador", "texto": "peças colocadas", "icone": "decorar", "metas": [10, 50, 200, 600], "premios": [40, 100, 250, 600]},
	{"id": "pintou", "nome": "Mão de tinta", "texto": "móveis pintados", "icone": "cor", "metas": [10, 50, 200], "premios": [40, 120, 350]},
	{"id": "visual", "nome": "Estilista", "texto": "mudanças de visual", "icone": "moradores", "metas": [10, 60, 250], "premios": [40, 120, 350]},
	{"id": "gente", "nome": "Casa cheia", "texto": "moradores", "icone": "moradores", "metas": [3, 5, 8], "premios": [60, 150, 400]},
	{"id": "amizade", "nome": "Melhor amigo", "texto": "corações com um morador", "icone": "coracao", "metas": [2, 5, 10], "premios": [60, 200, 800], "itens": {2: "chapeu:aureola"}},
	{"id": "amizades", "nome": "Querido por todos", "texto": "corações somando todos", "icone": "coracao", "metas": [10, 25, 50], "premios": [150, 500, 1500]},
	{"id": "pedidos", "nome": "Pode deixar comigo", "texto": "pedidos atendidos", "icone": "balao", "metas": [3, 25, 100, 250], "premios": [40, 150, 500, 1200]},
	{"id": "chamou", "nome": "Bom de papo", "texto": "ois para os moradores", "icone": "coracao", "metas": [20, 200, 1000], "premios": [40, 150, 500]},
	{"id": "voou", "nome": "Para o alto!", "texto": "moradores jogados para o alto", "icone": "moradores", "metas": [10, 100, 400], "premios": [40, 120, 350]},
	{"id": "tarefas", "nome": "Dia rendido", "texto": "tarefas do dia feitas", "icone": "missoes", "metas": [5, 30, 100, 300], "premios": [50, 200, 600, 1500], "itens": {2: "pescoco:medalha"}},
	{"id": "cartelas", "nome": "Cartela cheia", "texto": "cartelas completas", "icone": "missoes", "metas": [1, 5, 15, 30], "premios": [80, 300, 800, 1500]},
	{"id": "semanas", "nome": "Sem perder um", "texto": "eventos da semana completos", "icone": "missoes", "metas": [1, 5, 15], "premios": [100, 400, 1200]},
	{"id": "musicas", "nome": "Trilha sonora", "texto": "músicas ouvidas", "icone": "musica", "metas": [5, 50, 200, 600, 1500], "premios": [40, 120, 300, 700, 1500], "itens": {2: "movel:discos_parede"}},
	{"id": "horas_musica", "nome": "Som na caixa", "texto": "horas de música", "icone": "musica", "metas": [1, 10, 40, 100], "premios": [40, 150, 450, 1000]},
	{"id": "artistas", "nome": "Ouvido curioso", "texto": "artistas diferentes", "icone": "musica", "metas": [5, 25, 80], "premios": [40, 150, 500]},
	{"id": "memoria", "nome": "Boa memória", "texto": "partidas vencidas", "icone": "jogos", "metas": [1, 10, 30, 80], "premios": [30, 100, 300, 800]},
	{"id": "caju", "nome": "Chuva de caju", "texto": "cajus pegos", "icone": "jogos", "metas": [50, 500, 2500, 8000], "premios": [30, 100, 300, 800]},
	{"id": "rec_caju", "nome": "Cesto cheio", "texto": "cajus numa rodada só", "icone": "jogos", "metas": [30, 50, 70], "premios": [50, 150, 400]},
	{"id": "linhas", "nome": "Mudança boa", "texto": "fileiras fechadas", "icone": "jogos", "metas": [10, 100, 500, 1500], "premios": [30, 100, 300, 800]},
	{"id": "rec_mudanca", "nome": "Encaixe perfeito", "texto": "pontos numa mudança só", "icone": "jogos", "metas": [300, 800, 1600], "premios": [50, 150, 400]},
	{"id": "peixes", "nome": "Pescador", "texto": "peixes pescados", "icone": "jogos", "metas": [5, 40, 150, 400], "premios": [30, 100, 300, 800]},
	{"id": "especies", "nome": "Álbum da pescaria", "texto": "espécies no álbum", "icone": "jogos", "metas": [4, 8, 12, 16], "premios": [50, 150, 400, 1000], "itens": {3: "oculos:monoculo"}},
	{"id": "colheu", "nome": "Mão boa para planta", "texto": "plantas colhidas", "icone": "planta", "metas": [5, 50, 200, 600], "premios": [30, 100, 300, 800], "itens": {2: "movel:bonsai"}},
	{"id": "regou", "nome": "Regador", "texto": "regas", "icone": "planta", "metas": [10, 100, 400], "premios": [30, 100, 300]},
	{"id": "dormindo", "nome": "Enquanto você dormia", "texto": "horas com o jogo fechado", "icone": "lua", "metas": [8, 72, 300, 1000], "premios": [40, 120, 350, 900]},
	{"id": "climas", "nome": "Todas as estações", "texto": "climas diferentes vistos", "icone": "chuva", "metas": [5], "premios": [60]},
]

var casa: Casa                     ## para perguntar quantos moradores e o que tem na sala
var pedidos := Pedidos.new()
var cont := {}                     ## o que aconteceu desde sempre
var dias := {}                     ## dia -> {cont, tarefas, trocou, bonus}
var semana := {"n": 0, "cont": 0, "pagos": 0}
var festas := {}                   ## "natal-2026" -> {feitas, pago}
var pagos := {}                    ## objetivo -> quantos degraus já recebidos
var primeiros := []                ## tarefas de primeiros passos já recebidas
var selos := 0
var teve_musica := false
var climas := {}
var ligado := false
var _avisados := {}


func _ready() -> void:
	Relogio.virou_dia.connect(func(_d: int) -> void: confere_dia())


func abre(d: Dictionary) -> void:
	cont = _numeros(d.get("cont"))
	dias = {}
	if d.get("dias") is Dictionary:
		for k: String in d.dias:
			var x: Variant = d.dias[k]
			if x is Dictionary and x.get("tarefas") is Array:
				dias[k] = {"cont": _numeros(x.get("cont")), "tarefas": x.tarefas.filter(func(t: Variant) -> bool: return t is Dictionary and not _tarefa(str(t.get("id"))).is_empty()), "trocou": bool(x.get("trocou", false)), "bonus": bool(x.get("bonus", false))}
	var s: Variant = d.get("semana")
	semana = {"n": int(s.get("n", 0)), "cont": int(s.get("cont", 0)), "pagos": int(s.get("pagos", 0))} if s is Dictionary else {"n": 0, "cont": 0, "pagos": 0}
	festas = {}
	if d.get("festas") is Dictionary:
		for k: String in d.festas:
			if d.festas[k] is Dictionary:
				festas[k] = {"feitas": int(d.festas[k].get("feitas", 0)), "pago": bool(d.festas[k].get("pago", false))}
	pagos = _numeros(d.get("pagos"))
	primeiros = Array(d.get("primeiros", [])) if d.get("primeiros") is Array else []
	selos = clampi(int(d.get("selos", 0)), 0, CARTELA - 1)
	teve_musica = bool(d.get("teve_musica", false))
	climas = {}
	for c: Variant in (d.get("climas") if d.get("climas") is Array else []):
		climas[str(c)] = true
	pedidos.abre(d.get("pedidos") if d.get("pedidos") is Dictionary else {})
	ligado = true
	_avisados.clear()
	confere_dia()
	for o: Dictionary in OBJETIVOS:
		if objetivo_pronto(o):
			_avisados[o.id] = int(pagos.get(o.id, 0))


static func _numeros(d: Variant) -> Dictionary:
	var r := {}
	if d is Dictionary:
		for k: String in d:
			if d[k] is int or d[k] is float:
				r[k] = int(d[k])
	return r


func para_dic() -> Dictionary:
	return {"cont": cont.duplicate(), "dias": dias.duplicate(true), "semana": semana.duplicate(), "festas": festas.duplicate(true), "pagos": pagos.duplicate(), "primeiros": primeiros.duplicate(), "selos": selos, "teve_musica": teve_musica, "climas": climas.keys(), "pedidos": pedidos.para_dic()}


# ---------------------------------------------------------------- contar
## aconteceu alguma coisa no jogo. quem = morador envolvido; alvo = tipo do móvel (para os pedidos)
func conta(chave: String, n := 1, quem := "", alvo := "") -> void:
	if not ligado or n <= 0:
		return
	cont[chave] = int(cont.get(chave, 0)) + n
	if chave in DE_MUSICA:
		teve_musica = true
	var h := hoje()
	var antes := _prontas(h)
	h.cont[chave] = int(h.cont.get(chave, 0)) + n
	if _prontas(h) > antes:
		_avisa("Tarefa do dia pronta!")
	if tema_da_semana()[0] == chave:
		var e := _etapa_semana()
		semana.cont += n
		if _etapa_semana() > e:
			_avisa("%s: mais uma etapa pronta!" % tema_da_semana()[1])
	if primeiros.size() < PRIMEIROS.size():
		for p: Array in PRIMEIROS:
			if p[0] == chave and cont[chave] - n < p[1] and cont[chave] >= p[1]:
				_avisa("Primeiro passo dado!")
	pedidos.aconteceu(chave, n, quem, alvo)
	if chave == "min_jogo":
		pedidos.passou_minuto()
	_ve_objetivos()
	mudou.emit()


func viu_clima(c: String) -> void:
	climas[c] = true
	conta("clima")


func _avisa(t: String) -> void:
	completou.emit(t)


func _ve_objetivos() -> void:
	for o: Dictionary in OBJETIVOS:
		var g := int(pagos.get(o.id, 0))
		if int(_avisados.get(o.id, -1)) < g and objetivo_pronto(o):
			_avisados[o.id] = g
			_avisa("Objetivo alcançado: %s" % o.nome)


# ---------------------------------------------------------------- tarefas do dia
static func _tarefa(id: String) -> Array:
	for t: Array in TAREFAS:
		if t[0] == id:
			return t
	return []


func hoje() -> Dictionary:
	var k := str(Relogio.dia())
	if not dias.has(k):
		confere_dia()
	return dias[k]


## o dia mudou (ou o jogo abriu): fecha as contas de ontem e sorteia as de hoje. um dia já visto volta como estava
func confere_dia() -> void:
	if not ligado:
		return
	var d := Relogio.dia()
	var k := str(d)
	if not dias.has(k):
		dias[k] = {"cont": {}, "tarefas": _sorteia(d), "trocou": false, "bonus": false}
		cont["visitas"] = int(cont.get("visitas", 0)) + 1
		_paga_esquecidas(k)
		while dias.size() > 40:
			dias.erase(dias.keys()[0])
	var s := Relogio.semana()
	if int(semana.n) != s:
		var antiga := int(semana.n)
		if antiga > 0:
			while _etapa_semana() > int(semana.pagos) and recebe_semana():
				pass
		if s > antiga:
			semana = {"n": s, "cont": 0, "pagos": 0}
	Acervo.escolhe_vitrine()
	pedidos.confere_dia()
	mudou.emit()
	Cofre.mudou()


## tarefa pronta que a pessoa esqueceu de receber não se perde na virada do dia
func _paga_esquecidas(menos: String) -> void:
	for k: String in dias:
		if k == menos:
			continue
		var h: Dictionary = dias[k]
		for i in h.tarefas.size():
			_recebe_de(h, i)


func _sorteia(d: int) -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = hash("tarefas%d" % d)
	var l := []
	for g: String in ["casa", "gente", "jogo"]:
		var c := TAREFAS.filter(func(t: Array) -> bool: return t[1] == g and _serve(t, d))
		l.append({"id": c[r.randi() % c.size()][0], "pago": false})
	return l


## evita repetir as de ontem e só pede música de quem usa música
func _serve(t: Array, d: int) -> bool:
	if t[0] in DE_MUSICA and not teve_musica:
		return false
	var ontem: Dictionary = dias.get(str(d - 1), {})
	return ontem.is_empty() or not ontem.tarefas.any(func(x: Dictionary) -> bool: return x.id == t[0])


func meta(h: Dictionary, i: int) -> Vector2i:
	var t := _tarefa(h.tarefas[i].id)
	return Vector2i(mini(int(h.cont.get(t[2], 0)), t[4]), t[4])


func _prontas(h: Dictionary) -> int:
	var n := 0
	for i in h.tarefas.size():
		var m := meta(h, i)
		n += int(m.x >= m.y)
	return n


## os prêmios crescem um pouco com o nível, para acompanhar os preços dos sonhos maiores
func escala(v: int) -> int:
	return int(round(v * (1.0 + 0.01 * (mini(Carteira.nivel, 31) - 1)) / 5.0)) * 5


func premio_tarefa(i: int) -> int:
	return escala(_tarefa(hoje().tarefas[i].id)[5])


func recebe_tarefa(i: int) -> int:
	return _recebe_de(hoje(), i)


func _recebe_de(h: Dictionary, i: int) -> int:
	var t: Dictionary = h.tarefas[i]
	var m := meta(h, i)
	if t.pago or m.x < m.y:
		return 0
	t.pago = true
	var v := escala(_tarefa(t.id)[5])
	cont["tarefas"] = int(cont.get("tarefas", 0)) + 1
	Carteira.recebe(v, "tarefa")
	_festeja()
	if not h.bonus and h.tarefas.all(func(x: Dictionary) -> bool: return x.pago):
		h.bonus = true
		v += escala(BONUS_DIA)
		Carteira.recebe(escala(BONUS_DIA), "tarefa", "As três tarefas do dia")
		selos += 1
		if selos >= CARTELA:
			selos = 0
			cont["cartelas"] = int(cont.get("cartelas", 0)) + 1
			v += escala(PREMIO_CARTELA)
			Carteira.recebe(escala(PREMIO_CARTELA), "tarefa", "Cartela completa")
	_ve_objetivos()
	mudou.emit()
	return v


## troca uma tarefa por outra do mesmo grupo, uma vez por dia
func troca_tarefa(i: int) -> bool:
	var h := hoje()
	if h.trocou or h.tarefas[i].pago or _tarefa(h.tarefas[i].id).is_empty():
		return false
	var velha := _tarefa(h.tarefas[i].id)
	var c := TAREFAS.filter(func(t: Array) -> bool: return t[1] == velha[1] and t[0] != velha[0] and _serve(t, Relogio.dia()))
	if c.is_empty():
		return false
	h.trocou = true
	h.tarefas[i] = {"id": c.pick_random()[0], "pago": false}
	mudou.emit()
	Cofre.mudou()
	return true


# ---------------------------------------------------------------- semana e época
func tema_da_semana() -> Array:
	return SEMANAS[posmod(int(semana.n), SEMANAS.size())]


func _etapa_semana() -> int:
	var n := 0
	for m: int in tema_da_semana()[3]:
		n += int(int(semana.cont) >= m)
	return n


func recebe_semana() -> bool:
	if int(semana.pagos) >= 3 or _etapa_semana() <= int(semana.pagos):
		return false
	var v := escala(PREMIO_SEMANA[semana.pagos])
	semana.pagos += 1
	if semana.pagos == 3:
		cont["semanas"] = int(cont.get("semanas", 0)) + 1
	Carteira.recebe(v, "semana", tema_da_semana()[1])
	_festeja()
	_ve_objetivos()
	mudou.emit()
	return true


func festa() -> Dictionary:
	return Festas.no_dia(Relogio.dia())


func feitas_na_festa() -> int:
	var f := festa()
	return int(festas.get(f.chave, {}).get("feitas", 0)) if not f.is_empty() else 0


## cada prêmio recebido (tarefa, pedido, etapa da semana) conta para a missão da época
func _festeja() -> void:
	var f := festa()
	if f.is_empty():
		return
	if not festas.has(f.chave):
		festas[f.chave] = {"feitas": 0, "pago": false}
	festas[f.chave].feitas += 1
	if festas[f.chave].feitas == f.meta:
		_avisa("Missão de %s completa!" % f.nome)


func recebe_festa() -> bool:
	var f := festa()
	if f.is_empty() or feitas_na_festa() < f.meta or festas[f.chave].pago:
		return false
	festas[f.chave].pago = true
	Carteira.recebe(f.moedas, "festa", "Missão de " + f.nome)
	Acervo.ganha(f.premio)
	mudou.emit()
	return true


# ---------------------------------------------------------------- primeiros passos
func primeiro_pronto(p: Array) -> bool:
	return int(cont.get(p[0], 0)) >= p[1] and not primeiros.has(p[0])


func recebe_primeiro(chave: String) -> bool:
	for p: Array in PRIMEIROS:
		if p[0] == chave and primeiro_pronto(p):
			primeiros.append(chave)
			Carteira.recebe(p[3], "tarefa", "Primeiros passos")
			mudou.emit()
			return true
	return false


# ---------------------------------------------------------------- objetivos
func valor(id: String) -> int:
	match id:
		"horas": return int(cont.get("min_jogo", 0)) / 60
		"horas_musica": return int(cont.get("min_musica", 0)) / 60
		"nivel": return Carteira.nivel
		"colecao":
			var c := Acervo.colecao()
			return c.x * 100 / maxi(c.y, 1)
		"variedade": return Acervo.variedade()
		"visuais": return Acervo.visuais()
		"comodos": return Acervo.comodos()
		"melhorias":
			var n := 0
			for m: String in Precos.MELHORIAS:
				n += Acervo.degrau(m)
			return n
		"gente": return Acervo.moradores
		"amizade": return pedidos.maior_amizade()
		"amizades": return pedidos.soma_amizades()
		"artistas": return Presenca.artistas.size()
		"dormindo": return int(Relogio.fora_total / 3600.0)
		"climas": return climas.size()
		"especies": return Jogos.peixes.size()
		"rec_caju": return Jogos.recorde("caju")
		"rec_mudanca": return Jogos.recorde("mudanca")
	return int(cont.get(id, 0))


func objetivo_pronto(o: Dictionary) -> bool:
	var g := int(pagos.get(o.id, 0))
	return g < o.metas.size() and valor(o.id) >= int(o.metas[g])


func recebe_objetivo(id: String) -> bool:
	for o: Dictionary in OBJETIVOS:
		if o.id == id and objetivo_pronto(o):
			var g := int(pagos.get(id, 0))
			pagos[id] = g + 1
			Carteira.recebe(o.premios[g], "objetivo", "Objetivo: " + o.nome)
			if o.get("itens", {}).has(g):
				Acervo.ganha(o.itens[g])
			mudou.emit()
			Cofre.mudou(true)
			return true
	return false


# ---------------------------------------------------------------- resumo
## quantas coisas estão prontas para receber, em cada aba do painel
func a_receber() -> Dictionary:
	var h := hoje()
	var r := {"dia": 0, "pedidos": 0, "objetivos": 0}
	for i in h.tarefas.size():
		var m := meta(h, i)
		r.dia += int(m.x >= m.y and not h.tarefas[i].pago)
	r.dia += maxi(_etapa_semana() - int(semana.pagos), 0)
	var f := festa()
	if not f.is_empty() and feitas_na_festa() >= f.meta and not festas[f.chave].pago:
		r.dia += 1
	for p: Array in PRIMEIROS:
		r.dia += int(primeiro_pronto(p))
	for o: Dictionary in OBJETIVOS:
		r.objetivos += int(objetivo_pronto(o))
	r.pedidos = pedidos.prontos()
	return r


## "50 cajus pegos", "15% da coleção", "Nível 5 de aconchego"
func fala_meta(o: Dictionary, n: int) -> String:
	if o.id == "nivel":
		return "Nível %d de aconchego" % n
	return Carteira.formata(n) + ("" if String(o.texto).begins_with("%") else " ") + o.texto
