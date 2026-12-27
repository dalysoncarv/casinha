class_name Movel
extends Node2D
## O desenho de um móvel na sala, cortado em faixas de profundidade para os moradores passarem na frente e atrás certinho.

var item: Dictionary
var plano := false               ## tapete ou coisa de parede: uma faixa só, sem ordem de profundidade
var altura := 0.0                ## em cima de outro móvel
var erguido := 0.0               ## quanto está levantado enquanto é carregado
var alvo_erguido := 0.0
var esmaga := Vector2.ONE
var _vel_esmaga := Vector2.ZERO
var _faixas: Array[Faixa] = []
var _lado: Dictionary
var _quadro := 0
var _tempo := 0.0
var _vel := 0.0
var _n := 1
var _centro := Vector2.ZERO


class Faixa extends Node2D:
	var dono: Movel
	var prof := 0.0
	var pecas: Array = []        ## por quadro: [x, y, w, h, ox, oy] ou null

	func _draw() -> void:
		var p: Variant = pecas[dono._quadro]
		if p == null:
			return
		var sobe := Vector2(0, -dono.altura - dono.erguido)
		var c := dono._centro
		draw_set_transform_matrix(Transform2D(0, dono.esmaga, 0, c - c * dono.esmaga + sobe - Vector2(0, position.y)))
		var cor := Color.html(dono.item.c) if dono.item.c != "" else Color.WHITE
		cor.a = 1.0 if dono.item.on else 0.0
		draw_texture_rect_region(Dados.tex_moveis, Rect2(p[4], p[5], p[2], p[3]), Rect2(p[0], p[1], p[2], p[3]), cor)


func monta(i: Dictionary, mat: Material) -> void:
	item = i
	var t := Dados.tipo(i.t)
	var par := t.has("parede")
	plano = par or t.has("tapete")
	y_sort_enabled = not plano
	_lado = Dados.lado(i.t, i.p if par else i.r)
	_vel = float(t.vel)
	_n = _lado.quadros.size()
	_quadro = 0
	for f in _faixas:
		f.queue_free()
	_faixas.clear()
	var s := Dados.tamanho(i.t, i.p if par else i.r)
	_centro = Dados.iso(s.x / 2.0, s.y / 2.0)
	var por_prof := {}
	for q in _n:
		for p: Array in _lado.quadros[q]:
			if not por_prof.has(p[0]):
				var v := []
				v.resize(_n)
				por_prof[p[0]] = v
			por_prof[p[0]][q] = p.slice(1)
	for k: float in por_prof:
		var f := Faixa.new()
		f.dono = self
		f.prof = k
		f.pecas = por_prof[k]
		f.position.y = 0.0 if plano else k * 4.0
		f.material = mat
		add_child(f)
		_faixas.append(f)
	poe_no_lugar()
	set_process(_n > 1 or _mexendo())


func poe_no_lugar() -> void:
	if Dados.tipo(item.t).has("parede"):
		position = (Dados.iso(item.u, 0) if item.p == 0 else Dados.iso(0, item.u)) - Vector2(0, item.v)
	else:
		# a miudeza vem um tiquinho depois do móvel que está embaixo dela
		position = Dados.iso(item.x, item.y) + Vector2(0, 0.02 if altura > 0 else 0.0)


func redesenha() -> void:
	for f in _faixas:
		f.queue_redraw()


func pula(forca := 1.0) -> void:
	_vel_esmaga = Vector2(2.6, -4.2) * forca
	set_process(true)


func ergue(v: float) -> void:
	alvo_erguido = v
	set_process(true)


func _mexendo() -> bool:
	return absf(erguido - alvo_erguido) > 0.05 or not esmaga.is_equal_approx(Vector2.ONE) or _vel_esmaga.length() > 0.01


func _process(dt: float) -> void:
	var muda := false
	if _n > 1 and item.on:
		_tempo += dt * _vel
		var q := int(_tempo) % _n
		if q != _quadro:
			_quadro = q
			muda = true
	if _mexendo():
		muda = true
		erguido = lerpf(erguido, alvo_erguido, 1.0 - exp(-dt * 18.0))
		if absf(erguido - alvo_erguido) < 0.05:
			erguido = alvo_erguido
		# mola: passa do ponto e volta
		var passo := minf(dt, 0.02)
		_vel_esmaga += ((Vector2.ONE - esmaga) * 420.0 - _vel_esmaga * 17.0) * passo
		esmaga += _vel_esmaga * passo
		if (Vector2.ONE - esmaga).length() < 0.003 and _vel_esmaga.length() < 0.05:
			esmaga = Vector2.ONE
			_vel_esmaga = Vector2.ZERO
	elif _n == 1:
		set_process(false)
	if muda:
		redesenha()


## ponto da luz, em pixels da arte, ou null
func luz() -> Variant:
	if not _lado.has("luz") or not item.on:
		return null
	var l: Array = _lado.luz
	var cor := Color.html(item.c) if l[0] == "tinta" else Color.html(l[0])
	if Dados.tipo(item.t).cor != "" and l[0] != "tinta" and Dados.tipo(item.t).cat in ["sala", "miudezas"]:
		cor = cor.lerp(Color.html(item.c), 0.55)        # cúpula colorida, luz colorida
	return {"cor": cor, "raio": float(l[1]), "em": position + Vector2(l[2], l[3] - altura - erguido), "fogo": item.t in ["lareira", "fogueira", "vela", "fogao"], "tela": item.t in ["tv", "fliperama"]}
