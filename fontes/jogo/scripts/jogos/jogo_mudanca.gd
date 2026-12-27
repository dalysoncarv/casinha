class_name JogoMudanca
extends MiniJogo
## Mudança: encaixe as caixas no caminhão 8 x 8. Fileira ou coluna cheia sai. Sem relógio, sem pressa.

const N := 8
const C := 16.0
const CANTO := Vector2(4, 4)
const BANDEJA := Vector2(140, 6)
const FORMAS := [
	[[0, 0]], [[0, 0], [1, 0]], [[0, 0], [0, 1]], [[0, 0], [1, 0], [2, 0]], [[0, 0], [0, 1], [0, 2]], [[0, 0], [1, 0], [0, 1]], [[0, 0], [1, 0], [1, 1]], [[0, 0], [0, 1], [1, 1]], [[1, 0], [0, 1], [1, 1]],
	[[0, 0], [1, 0], [0, 1], [1, 1]], [[0, 0], [1, 0], [2, 0], [3, 0]], [[0, 0], [0, 1], [0, 2], [0, 3]], [[0, 0], [0, 1], [0, 2], [1, 2]], [[1, 0], [1, 1], [1, 2], [0, 2]], [[0, 0], [1, 0], [2, 0], [0, 1]], [[0, 0], [1, 0], [2, 0], [2, 1]],
	[[0, 0], [1, 0], [2, 0], [1, 1]], [[1, 0], [0, 1], [1, 1], [2, 1]], [[1, 0], [2, 0], [0, 1], [1, 1]], [[0, 0], [1, 0], [1, 1], [2, 1]], [[0, 0], [1, 0], [2, 0], [0, 1], [1, 1], [2, 1]], [[0, 0], [1, 0], [0, 1], [1, 1], [0, 2], [1, 2]],
	[[0, 0], [1, 0], [2, 0], [0, 1], [1, 1], [2, 1], [0, 2], [1, 2], [2, 2]],
]

const CORES := ["d9a066", "7fc0a8", "e58aa0", "f0b04f", "7fa6d9", "a88ad0", "e0705f"]

var mapa: Array = []               ## N*N: -1 vazio ou a cor da caixa
var pecas: Array = []              ## [forma, cor] ou vazio
var linhas := 0
var pontos := 0
var mao := -1
var _brilho: Array = []            ## [casa, idade, cor]
var _fecha := 0.0


func comeca(n := 0) -> void:
	super(n)
	mapa.resize(N * N)
	mapa.fill(-1)
	linhas = 0
	pontos = 0
	mao = -1
	_fecha = 0
	_brilho.clear()
	_novas()
	_placar()


func _placar() -> void:
	placar.emit("Pontos: %d   ·   Fileiras: %d" % [pontos, linhas])


## três peças novas, das quais pelo menos uma cabe
func _novas() -> void:
	for vez in 40:
		pecas = []
		for _p in 3:
			pecas.append([FORMAS[randi() % FORMAS.size()] if vez < 30 else FORMAS[randi() % 9], randi() % 7])
		if range(3).any(tem_lugar):
			return


func cabe(forma: Array, em: Vector2i) -> bool:
	for c: Array in forma:
		var x: int = em.x + c[0]
		var y: int = em.y + c[1]
		if x < 0 or y < 0 or x >= N or y >= N or mapa[y * N + x] >= 0:
			return false
	return true


func tem_lugar(p: int) -> bool:
	if pecas[p].is_empty():
		return false
	for y in N:
		for x in N:
			if cabe(pecas[p][0], Vector2i(x, y)):
				return true
	return false


func poe(p: int, em: Vector2i) -> bool:
	if pecas[p].is_empty() or not cabe(pecas[p][0], em):
		return false
	for c: Array in pecas[p][0]:
		mapa[(em.y + c[1]) * N + em.x + c[0]] = pecas[p][1]
	pontos += pecas[p][0].size()
	pecas[p] = []
	Som.faz("colocar")
	_limpa()
	if pecas.all(func(x: Array) -> bool: return x.is_empty()):
		_novas()
	_placar()
	if not range(3).any(tem_lugar):
		_fecha = 1.4
		Som.faz("cai")
	return true


func _limpa() -> void:
	var tira := {}
	var n := 0
	for a in N:
		var lin := range(N).map(func(b: int) -> int: return a * N + b)
		var col := range(N).map(func(b: int) -> int: return b * N + a)
		for l: Array in [lin, col]:
			if l.all(func(i: int) -> bool: return mapa[i] >= 0):
				n += 1
				for i: int in l:
					tira[i] = true
	if n == 0:
		return
	for i: int in tira:
		_brilho.append([i, -0.02 * (i % N), mapa[i]])
		mapa[i] = -1
	linhas += n
	pontos += 10 * n * (n + 1) / 2 + 10 * n
	Som.faz("linha")
	Missoes.conta("linhas", n)


func _process(dt: float) -> void:
	_t += dt
	for b: Array in _brilho.duplicate():
		b[1] += dt
		if b[1] > 0.35:
			_brilho.erase(b)
	if rodando and _fecha > 0:
		_fecha -= dt
		if _fecha <= 0:
			encerra()
	queue_redraw()


func encerra() -> void:
	fim(Jogos.premio_mudanca(linhas, pontos), pontos, "%d pontos e %d %s no caminhão." % [pontos, linhas, "fileira" if linhas == 1 else "fileiras"])


func _tam(forma: Array) -> Vector2:
	var m := Vector2.ZERO
	for c: Array in forma:
		m = m.max(Vector2(c[0] + 1, c[1] + 1))
	return m


func _lugar_bandeja(p: int) -> Rect2:
	return Rect2(BANDEJA + Vector2(0, p * 42), Vector2(56, 40))


## casa do tabuleiro onde a peça da mão cairia
func _alvo() -> Vector2i:
	var t := _tam(pecas[mao][0]) * C
	return Vector2i(((rato - Vector2(0, 10) - t / 2.0 - CANTO) / C).round())


func _clique(desce: bool) -> void:
	if _fecha > 0:
		return
	if desce and mao < 0:
		for p in 3:
			if _lugar_bandeja(p).has_point(rato) and not pecas[p].is_empty():
				mao = p
				Som.faz("pegar")
	elif not desce and mao >= 0:
		var p := mao
		var em := _alvo()
		mao = -1
		if not poe(p, em):
			Som.faz("nao")


func _draw() -> void:
	_palco()
	draw_rect(Rect2(Vector2.ZERO, PALCO), Color("3a2d5c"))
	draw_rect(Rect2(CANTO - Vector2(2, 2), Vector2(N * C + 4, N * C + 4)), Color("1f1730"))
	for y in N:
		for x in N:
			draw_rect(Rect2(CANTO + Vector2(x, y) * C, Vector2(C - 1, C - 1)), Color("352950") if (x + y) % 2 == 0 else Color("30254a"))
	for i in mapa.size():
		if mapa[i] >= 0:
			_des("bloco_%d" % mapa[i], CANTO + Vector2(i % N, i / N) * C, Color(0.62, 0.58, 0.72) if _fecha > 0 else Color.WHITE)
	if mao >= 0:
		var em := _alvo()
		if cabe(pecas[mao][0], em):
			for c: Array in pecas[mao][0]:
				_des("bloco_%d" % pecas[mao][1], CANTO + Vector2(em.x + c[0], em.y + c[1]) * C, Color(1, 1, 1, 0.4))
	for b: Array in _brilho:
		var v := clampf(b[1] / 0.35, 0, 1)
		var l := C * (1.0 - v)
		draw_rect(Rect2(CANTO + Vector2(b[0] % N, b[0] / N) * C + Vector2(C - l, C - l) / 2.0, Vector2(l, l)), Color(1, 0.94, 0.8, 1.0 - v * 0.6))
	for p in 3:
		var r := _lugar_bandeja(p)
		draw_rect(r, Color("2b2140"))
		if pecas.size() <= p or pecas[p].is_empty() or p == mao:
			continue
		var forma: Array = pecas[p][0]
		var m := 8.0
		var o := (r.position + (r.size - _tam(forma) * m) / 2.0).round()
		var cor := Color(CORES[pecas[p][1]])
		var apaga := 1.0 if tem_lugar(p) else 0.35
		for c: Array in forma:
			draw_rect(Rect2(o + Vector2(c[0], c[1]) * m, Vector2(m, m)), Color(cor.darkened(0.45), apaga))
			draw_rect(Rect2(o + Vector2(c[0], c[1]) * m + Vector2.ONE, Vector2(m - 2, m - 2)), Color(cor, apaga))
			draw_rect(Rect2(o + Vector2(c[0], c[1]) * m + Vector2.ONE, Vector2(m - 2, 1)), Color(cor.lightened(0.4), apaga))
	if mao >= 0:
		var t := _tam(pecas[mao][0]) * C
		for c: Array in pecas[mao][0]:
			_des("bloco_%d" % pecas[mao][1], rato - Vector2(0, 10) - t / 2.0 + Vector2(c[0], c[1]) * C)
	if _fecha > 0:
		_escreve("Não cabe mais nada!", CANTO + Vector2(N * C / 2.0, N * C / 2.0), 22, Tema.CREME, true)
