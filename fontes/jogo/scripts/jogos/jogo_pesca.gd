class_name JogoPesca
extends MiniJogo
## Pescaria: jogue a linha, espere a boia afundar, clique, e segure o peixe dentro da faixa.

enum {PRONTO, VOO, ESPERA, FISGA, LUTA, MOSTRA}

const AGUA := 74.0
const PONTA := Vector2(76, 40)

var estado := PRONTO
var iscas := 0
var ganhou := 0
var pegos := 0
var peixe := ""
var faixa := 0.5                   ## centro da faixa verde, 0 embaixo a 1 em cima
var alvo := 0.5                    ## onde o peixe está
var forca := 0.35                  ## quanto falta para puxar
var segura := false
var boia := Vector2(128, AGUA)
var _tempo := 0.0
var _vel := 0.0
var _vai := 0.5
var _troca := 0.0
var _belisca := 0.0
var _info := {}
var _ficha: Texture2D
var _anel: Array = []


func comeca(n := 0) -> void:
	super(n)
	iscas = Jogos.ISCAS
	ganhou = 0
	pegos = 0
	estado = PRONTO
	_info = {}
	if casa and not casa.fichas.is_empty():
		_ficha = ImageTexture.create_from_image(BonecoArte.new(casa.fichas.pick_random()).folha("sentar", 0))
	_placar()


func _placar() -> void:
	placar.emit("Iscas: %d   ·   Peixes: %d   ·   %d fuxicos" % [iscas, pegos, ganhou])


func _clique(desce: bool) -> void:
	segura = desce
	if not desce:
		return
	match estado:
		PRONTO: _lanca()
		ESPERA:
			if _tempo > 0.35:
				_perde("Cedo demais! Espere a boia afundar.")
		FISGA:
			estado = LUTA
			faixa = 0.35
			_vel = 0
			alvo = 0.4
			_vai = 0.5
			_troca = 0
			forca = 0.35
			Som.faz("fisgou")
		MOSTRA:
			if _tempo < 1.4:
				_proximo()


func _lanca() -> void:
	estado = VOO
	_tempo = 0.55
	boia = Vector2(clampf(rato.x, 100, 160), AGUA + randf_range(4, 14))
	Som.faz("linha", 0.1)


func _perde(t: String) -> void:
	_info = {"texto": t}
	peixe = ""
	estado = MOSTRA
	_tempo = 1.9
	Som.faz("perde")


func _proximo() -> void:
	iscas -= 1
	_placar()
	estado = PRONTO
	if iscas <= 0:
		encerra()


func encerra() -> void:
	fim(ganhou, ganhou, "%d %s no balde." % [pegos, "peixe" if pegos == 1 else "peixes"] if pegos > 0 else "Hoje eles escaparam todos.")


func _process(dt: float) -> void:
	_t += dt
	queue_redraw()
	if rodando:
		anda(minf(dt, 0.1))


func anda(dt: float) -> void:
	_tempo -= dt
	for a: Array in _anel.duplicate():
		a[1] += dt
		if a[1] > 1.0:
			_anel.erase(a)
	match estado:
		VOO:
			if _tempo <= 0:
				estado = ESPERA
				_tempo = randf_range(1.6, 5.0)
				_belisca = randf_range(0.6, 1.4)
				_anel.append([boia, 0.0])
				Som.faz("agua")
		ESPERA:
			_belisca -= dt
			if _belisca <= 0:
				_belisca = randf_range(0.7, 1.8)
				_anel.append([boia, 0.3])
			if _tempo <= 0:
				estado = FISGA
				_tempo = 0.95
				peixe = Jogos.sorteia_peixe()
				_anel.append([boia, 0.0])
				Som.faz("agua")
		FISGA:
			if _tempo <= 0:
				_perde("Escapou! Clique assim que a boia afundar.")
		LUTA: _luta(dt)
		MOSTRA:
			if _tempo <= 0:
				_proximo()


func meia_faixa() -> float:
	return 0.15


func _luta(dt: float) -> void:
	var dif: float = Jogos.PEIXES[peixe][3]
	_vel += (2.6 if segura else -2.4) * dt
	_vel = clampf(_vel, -1.1, 1.1)
	faixa += _vel * dt
	var m := meia_faixa()
	if faixa < m or faixa > 1.0 - m:
		faixa = clampf(faixa, m, 1.0 - m)
		_vel *= -0.25
	_troca -= dt
	if _troca <= 0:
		_troca = randf_range(0.5, 1.5) * (1.25 - dif * 0.6)
		_vai = clampf(alvo + randf_range(-1, 1) * (0.18 + dif * 0.62), 0.06, 0.94)
	alvo = move_toward(alvo, _vai, dt * (0.22 + dif * 0.75))
	var dentro := absf(alvo - faixa) < m
	forca += dt * (0.34 if dentro else -(0.16 + dif * 0.12))
	if forca >= 1.0:
		_pegou()
	elif forca <= 0:
		_perde("Ele se soltou... Quase!")


func _pegou() -> void:
	var x: Array = Jogos.PEIXES[peixe]
	_info = Jogos.pescou(peixe)
	_info["texto"] = "%s, %d cm" % [x[0], _info.tamanho]
	pegos += 1
	ganhou += int(x[2])
	estado = MOSTRA
	_tempo = 2.8
	Som.faz("premio" if _info.novo or x[1] >= 2 else "pega")
	_placar()


func _draw() -> void:
	_palco()
	var noite: bool = casa != null and casa.de_noite()
	_ceu(AGUA, noite)
	for c in range(0, int(PALCO.x), 2):
		var y := floorf(66 - sin(c * 0.045 + 2.0) * 7 - sin(c * 0.11) * 3)
		draw_rect(Rect2(c, y, 2, AGUA - y), Color("5a9a7a") if not noite else Color("3a3a72"))
	var a1 := Color("3f8fc0") if not noite else Color("2f3a80")
	var a2 := Color("2a5f98") if not noite else Color("1f2560")
	for f in 7:
		draw_rect(Rect2(0, AGUA + f * 9, PALCO.x, 9), a1.lerp(a2, f / 6.0))
	for o in 46:
		var p := Vector2(fposmod(o * 53.7 + _t * (4 + o % 3 * 2), PALCO.x), AGUA + 2 + fmod(o * 17.3, 58.0)).floor()
		draw_rect(Rect2(p, Vector2(4 + o % 5, 1)), Color(1, 1, 1, 0.10 + 0.08 * sin(_t * 2 + o)))
	# o cais e quem pesca
	for x in range(0, 58, 8):
		draw_rect(Rect2(x, 62, 7, 8), Color("b5764a"))
		draw_rect(Rect2(x, 62, 7, 1), Color("d9a066"))
		draw_rect(Rect2(x, 69, 7, 1), Color("6a4030"))
	for x: int in [6, 46]:
		draw_rect(Rect2(x, 70, 5, 24), Color("6a4030"))
		draw_rect(Rect2(x, 70, 1, 24), Color("8a5a3a"))
	if _ficha:
		var an: Array = BonecoArte.ANIMS["sentar"]
		var q := int(_t * an[1]) % int(an[0])
		draw_texture_rect_region(_ficha, Rect2(8, 10, 64, 64), Rect2(Vector2(q % BonecoArte.COLUNAS, q / BonecoArte.COLUNAS) * BonecoArte.Q, Vector2(BonecoArte.Q, BonecoArte.Q)))
	var ponta := PONTA + (Vector2(-3, 5) if estado == LUTA else Vector2.ZERO)
	_risco(Vector2(46, 56), ponta, Color("8a5a3a"), 2)
	if estado in [VOO, ESPERA, FISGA, LUTA]:
		var b := boia
		if estado == VOO:
			var v := 1.0 - clampf(_tempo / 0.55, 0, 1)
			b = ponta.lerp(boia, v) - Vector2(0, sin(v * PI) * 26)
		elif estado == FISGA:
			b.y += 5
		elif estado == LUTA:
			b += Vector2(sin(_t * 9) * 3, 4 + cos(_t * 7) * 2)
		else:
			b.y += roundf(sin(_t * 2.4) * 1.0) + (1.0 if _belisca < 0.12 else 0.0)
		var ant := ponta
		for s in range(1, 11):
			var v := s / 10.0
			var p := ponta.lerp(b - Vector2(0, 8), v) + Vector2(0, sin(v * PI) * (7 if estado != LUTA else 0))
			_risco(ant, p, Color(1, 1, 1, 0.55), 1)
			ant = p
		if estado in [FISGA, LUTA]:
			_des("boia", b - Vector2(6, 12), Color(1, 1, 1, 0.75))
			draw_rect(Rect2(b.x - 6, b.y - 1, 12, 6), Color(a1, 0.85))
		else:
			_des("boia", b - Vector2(6, 13))
	for a: Array in _anel:
		var r: float = 4 + a[1] * 12
		for g in 20:
			var an := TAU * g / 20.0
			draw_rect(Rect2((a[0] + Vector2(cos(an) * r, sin(an) * r * 0.35)).floor(), Vector2.ONE), Color(1, 1, 1, 0.5 * (1.0 - a[1])))
	match estado:
		PRONTO: _escreve("Clique na água para jogar a linha", Vector2(128, 116), 15, Tema.CREME, true)
		FISGA: _escreve("!", boia - Vector2(0, 16), 34, Color("ffd45e"), true)
		LUTA: _barra()
		MOSTRA: _mostra_peixe()


func _barra() -> void:
	var r := Rect2(178, 12, 12, 104)
	draw_rect(r.grow(2), Color("1f1730"))
	draw_rect(r, Color("2f4a86"))
	var m := meia_faixa()
	var dentro := absf(alvo - faixa) < m
	draw_rect(Rect2(r.position.x, r.end.y - (faixa + m) * r.size.y, r.size.x, m * 2 * r.size.y).abs(), Color("7fe0b0") if dentro else Color("4f9a86"))
	var f := Rect2(192, 12, 4, 104)
	draw_rect(f.grow(1), Color("1f1730"))
	draw_rect(Rect2(f.position.x, f.end.y - forca * f.size.y, f.size.x, forca * f.size.y), Color("ff8a9a").lerp(Color("ffd45e"), clampf(forca * 1.4, 0, 1)))
	var y := r.end.y - alvo * r.size.y
	draw_texture_rect_region(Figura.folha(), Rect2(Vector2(172, y - 8).round(), Vector2(24, 16)), Figura.ret("peixe_piaba"))
	_escreve("Segure o botão para subir a faixa", Vector2(96, 128), 13, Tema.CREME, true)


func _mostra_peixe() -> void:
	draw_rect(Rect2(62, 24, 100, 62), Color(0.12, 0.09, 0.2, 0.9))
	if peixe == "":
		_escreve(_info.get("texto", ""), Vector2(112, 57), 14, Tema.CREME, true)
		return
	var x: Array = Jogos.PEIXES[peixe]
	_des("peixe_" + peixe, Vector2(88, 28 + roundf(sin(_t * 4) * 1.5)))
	_escreve(_info.texto, Vector2(112, 69), 16, Color.html(Precos.RARIDADES[x[1]][1]) if x[1] > 0 else Tema.CREME, true)
	_escreve("Novo no álbum!" if _info.novo else ("O maior até agora!" if _info.recorde else "+%d fuxicos" % x[2]), Vector2(112, 79), 13, Tema.MENTA, true)


func _risco(a: Vector2, b: Vector2, cor: Color, g: int) -> void:
	var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y))) + 1
	for i in n + 1:
		draw_rect(Rect2(a.lerp(b, float(i) / n).floor(), Vector2(g, g)), cor)
