class_name BonecoArte
extends RefCounted
## Desenha um morador a partir da ficha dele: pinta as peças com as cores escolhidas e monta cada quadro de cada animação.
## Vista 0 = de frente (olhando para a esquerda-baixo); vista 1 = de costas (olhando para a direita-cima).

const Q := 64                    ## tamanho do quadro
const PE := Vector2(32, 58)      ## onde o pé fica no quadro
const COLUNAS := 8

const PELE := 0
const CABELO := 1
const ROUPA := 2
const DETALHE := 3
const CALCA := 4
const SAPATO := 5
const COURO := 12
const CORTE_FONE := 99
const CANOS := {"bota": 4.6, "cano_alto": 4.0, "galocha": 6.2, "patins": 4.6}   ## calçados que sobem pela perna

## nome: [quadros, quadros por segundo]
const ANIMS := {
	"parado": [16, 8.0], "andar": [12, 18.0], "sentar": [16, 6.0], "sentar_cafe": [16, 6.0], "sentar_ler": [16, 5.0], "digitar": [12, 12.0], "dormir": [12, 5.0],
	"dancar": [16, 16.0], "forro": [16, 14.0], "embalo": [12, 10.0], "acenar": [12, 12.0], "ler": [16, 5.0], "cozinhar": [12, 10.0], "lanche": [12, 8.0], "violao": [12, 10.0],
	"piano": [12, 11.0], "jogar": [12, 11.0], "olhar": [16, 7.0], "banho": [16, 6.0], "arrastado": [8, 9.0], "feliz": [10, 13.0],
}

const PADRAO := {
	"id": "", "nome": "Morador", "corpo": 1, "altura": 1, "pele": "dca070", "cabelo": "curto", "cor_cabelo": "3a2622", "olhos": "redondo", "cor_olhos": "5a3a2a", "boca": "sorriso", "barba": "nenhum", "rosto": "nenhum",
	"roupa": "camiseta", "cor_roupa": "e0705f", "cor_detalhe": "f3e0c0", "baixo": "calca", "cor_baixo": "4f6a9f", "sapato": "tenis", "cor_sapato": "f4efe8",
	"chapeu": "nenhum", "cor_chapeu": "6fb7e0", "oculos": "nenhum", "pescoco": "nenhum", "cor_acess": "f0b04f", "costas": "nenhum", "cor_costas": "8a63bd",
}

var ficha: Dictionary
var _cores := []                 ## rampa -> 9 tons
var _cache := {}
var _larg := 13.0


func _init(f: Dictionary) -> void:
	ficha = arruma(f)
	_larg = [11.0, 13.0, 15.4][ficha.corpo]
	var mapa := {PELE: ficha.pele, CABELO: ficha.cor_cabelo, ROUPA: ficha.cor_roupa, DETALHE: ficha.cor_detalhe, CALCA: ficha.cor_baixo, SAPATO: ficha.cor_sapato, 6: ficha.cor_chapeu, 7: ficha.cor_acess, 13: ficha.cor_olhos, 16: ficha.cor_costas}
	for k: String in Dados.boneco.fixas:
		mapa[int(k)] = String(Dados.boneco.fixas[k]).trim_prefix("#")
	for r in 17:
		var c := Color.html(mapa[r])
		var tons := []
		for t in 9:
			var s: float = [-2.6, -1.95, -1.3, -0.65, 0.0, 0.5, 1.0, 1.5, 2.0][t]
			tons.append(Dados.rampa(c, s))
		_cores.append(tons)


## completa e corrige uma ficha vinda do salvamento
static func arruma(f: Dictionary) -> Dictionary:
	var r := PADRAO.duplicate()
	for k: String in r:
		if not f.has(k):
			continue
		if k in ["corpo", "altura"]:
			r[k] = clampi(int(f[k]), 0, 2)
		elif k == "nome":
			r[k] = str(f[k]).strip_edges().left(18)
		elif k == "id":
			r[k] = str(f[k]).left(24)      # é por ele que a amizade reconhece o morador
		elif k == "pele" or k.begins_with("cor_"):
			if f[k] is String and Color.html_is_valid(f[k]):
				r[k] = f[k]
		else:
			for op: Array in Dados.boneco.catalogo.get(k, []):
				if op[0] == f[k]:
					r[k] = f[k]
	if r.nome == "":
		r.nome = "Morador"
	return r


## so_meus = sorteia só entre os visuais que a pessoa já tem
static func sorteia(so_meus := false) -> Dictionary:
	var f := {}
	for k: String in Dados.boneco.catalogo:
		var ops: Array = Dados.boneco.catalogo[k]
		if so_meus and Precos.VISUAL.has(k):
			ops = ops.filter(func(o: Array) -> bool: return Acervo.tem(k + ":" + o[0]))
		f[k] = ops.pick_random()[0]
	for k in ["chapeu", "oculos", "pescoco", "costas", "barba", "rosto"]:
		if randf() < {"chapeu": 0.45, "oculos": 0.65, "pescoco": 0.6, "costas": 0.7, "barba": 0.75, "rosto": 0.5}[k]:
			f[k] = "nenhum"
	f.cor_roupa = Dados.PALETA.pick_random()
	f.cor_detalhe = ["f4efe8", "f3e0c0", "f6d25c", "3d3850"].pick_random()
	f.cor_baixo = ["33458f", "4f7fd0", "5a3b34", "3d3850", "8a5a3a", "a7a6b4", "2f7a56"].pick_random()
	f.cor_sapato = ["f4efe8", "3d3850", "d2504a", "8a5a3a"].pick_random()
	for k in ["cor_chapeu", "cor_acess", "cor_costas"]:
		f[k] = Dados.PALETA.pick_random()
	f.pele = Dados.PELES.slice(0, 9).pick_random()
	f.cor_cabelo = Dados.CABELOS.pick_random()
	f.cor_olhos = Dados.OLHOS.pick_random()
	f.corpo = randi() % 3
	f.altura = randi() % 3
	return f


# ---------------------------------------------------------------- peças pintadas
func _peca(nome: String, corte := 0) -> Array:
	var chave := nome + str(corte)
	if _cache.has(chave):
		return _cache[chave]
	var ret := []
	if Dados.boneco.pecas.has(nome):
		var p: Array = Dados.boneco.pecas[nome]
		var img := Dados.img_pecas.get_region(Rect2i(p[0], p[1], p[2], p[3]))
		for y in int(p[3]):
			for x in int(p[2]):
				var c := img.get_pixel(x, y)
				if c.a < 0.5:
					continue
				if corte == CORTE_FONE:
					# o arco do fone abaixa o cabelo que passaria dele
					if y + int(p[5]) < -5 and Vector2(x + int(p[4]), y + int(p[5]) + 0.6).length() > 11.4:
						img.set_pixel(x, y, Color(0, 0, 0, 0))
						continue
				elif corte != 0 and y + int(p[5]) < corte:
					img.set_pixel(x, y, Color(0, 0, 0, 0))
					continue
				img.set_pixel(x, y, _cores[int(roundf(c.r * 255.0 / 8.0))][int(roundf(c.g * 255.0 / 30.0))])
		ret = [img, Vector2i(p[4], p[5])]
	_cache[chave] = ret
	return ret


func _cola(alvo: Image, base: Vector2i, nome: String, onde: Vector2, corte := 0) -> void:
	var p := _peca(nome, corte)
	if p.is_empty():
		return
	var img: Image = p[0]
	var d := Vector2i(onde.round()) + (p[1] as Vector2i)
	# não deixa vazar para o quadro vizinho
	var ini := Vector2i(maxi(0, -d.x), maxi(0, -d.y))
	var fim := Vector2i(mini(img.get_width(), Q - d.x), mini(img.get_height(), Q - d.y))
	if fim.x > ini.x and fim.y > ini.y:
		alvo.blend_rect(img, Rect2i(ini, fim - ini), base + d + ini)


## braço ou perna: uma linha grossa com dobra. trechos = [[até onde (0 a 1), rampa], ...]
func _membro(alvo: Image, base: Vector2i, pts: Array, r: float, trechos: Array, tom := 0) -> void:
	var a: Vector2 = pts[0]
	var b: Vector2 = pts[1]
	var c: Vector2 = pts[2]
	var l1 := maxf(a.distance_to(b), 0.01)
	var l2 := maxf(b.distance_to(c), 0.01)
	var x0 := maxi(0, int(minf(a.x, minf(b.x, c.x)) - r - 1))
	var x1 := mini(Q - 1, int(maxf(a.x, maxf(b.x, c.x)) + r + 1))
	var y0 := maxi(0, int(minf(a.y, minf(b.y, c.y)) - r - 1))
	var y1 := mini(Q - 1, int(maxf(a.y, maxf(b.y, c.y)) + r + 1))
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var p := Vector2(x + 0.5, y + 0.5)
			var t1 := clampf((p - a).dot(b - a) / (l1 * l1), 0, 1)
			var t2 := clampf((p - b).dot(c - b) / (l2 * l2), 0, 1)
			var q1 := a + (b - a) * t1
			var q2 := b + (c - b) * t2
			var d1 := p.distance_to(q1)
			var d2 := p.distance_to(q2)
			var perto := q1 if d1 < d2 else q2
			var d := minf(d1, d2)
			if d > r:
				continue
			var t := (t1 * l1 if d1 < d2 else l1 + t2 * l2) / (l1 + l2)
			var ramp := PELE
			for tr: Array in trechos:
				if t <= tr[0]:
					ramp = tr[1]
					break
			var lado := (p - perto).dot(Vector2(0.75, 0.66))
			var k := 4 + tom
			if lado > r * 0.4:
				k -= 2
			elif lado < -r * 0.55:
				k += 1
			alvo.set_pixel(base.x + x, base.y + y, _cores[ramp][clampi(k, 0, 8)])


# ---------------------------------------------------------------- poses
## tudo em pixels a partir do pé. x negativo = para onde o rosto aponta na vista de frente
func pose(anim: String, f: int, v: int) -> Dictionary:
	var n: int = ANIMS[anim][0]
	var t := TAU * f / n
	var frente := v == 0
	var s := -1.0 if frente else 1.0       # sentido "para a frente" na tela
	var cy := 1.0 if frente else -1.0
	var L: float = [6.0, 8.0, 10.0][ficha.altura]
	var o := _larg / 2.0 - 1.0
	var p := {
		"quadril": Vector2(0, -L), "pescoco": Vector2(0, -10), "cabeca": Vector2(0, -7),
		"pes": [Vector2(-2.7, -1), Vector2(2.7, -0.5)], "joelhos": [null, null],
		"maos": [Vector2(-o - 1.6, 9), Vector2(o + 1.6, 9)], "olho": "aberto", "boca": "", "coisa": "", "coisa_em": Vector2.ZERO,
		"frente": false, "alto": false, "saia": 1, "costas": 1, "so_cabeca": false, "pernas": true, "sentado": false,
	}
	var resp := sin(t)
	match anim:
		"parado":
			p.pescoco.y += 0.6 * resp
			p.maos = [Vector2(-o - 1.6, 9 + 0.5 * resp), Vector2(o + 1.6, 9 + 0.5 * resp)]
			if f in [11, 12]:
				p.olho = "fechado"
		"andar":
			var a := sin(t)
			p.pes = [Vector2(-2.4 + s * 3.4 * a, -1 + cy * 1.2 * a - 2.6 * maxf(0, cos(t))), Vector2(2.4 - s * 3.4 * a, -0.5 - cy * 1.2 * a - 2.6 * maxf(0, -cos(t)))]
			p.quadril.y += -1.0 * absf(cos(t)) + 0.4
			p.maos = [Vector2(-o - 1.2 - s * 3.6 * a, 8.4 - absf(a)), Vector2(o + 1.2 + s * 3.6 * a, 8.4 - absf(a))]
			p.cabeca.x += s * 0.6
			p.cabeca.y += 0.5 * sin(t * 2)
			p.saia = 1 + int(roundf(sin(t)))
			p.costas = 1 + int(roundf(sin(t + 0.8)))
		"sentar", "sentar_cafe", "sentar_ler":
			_senta(p, s, cy, L)
			p.pescoco.y += 0.5 * resp
			p.maos = [Vector2(-o + s * 1.5 - 0.5, 8.4), Vector2(o + s * 1.5 + 0.5, 8.6)]
			var bal := sin(t) if frente else 0.0
			p.pes[1] += Vector2(bal * 0.9, 0)
			if f in [12, 13]:
				p.olho = "fechado"
			if anim == "sentar_cafe":
				var sobe := smoothstep(0.1, 0.7, sin(t))
				p.coisa = "caneca"
				p.coisa_em = Vector2(s * 4.5, 5.5 - sobe * 6.5)
				p.maos[1] = Vector2(s * 3.0, 6.5 - sobe * 6.5)
				p.frente = true
				if sobe > 0.6:
					p.olho = "fechado"
			elif anim == "sentar_ler":
				_le(p, s)
				p.cabeca += Vector2(s * 0.6, 0.6)
		"digitar", "piano":
			_senta(p, s, cy, L) if anim == "digitar" else null
			var k := 1.3 if anim == "digitar" else 1.8
			p.maos = [Vector2(-o + s * 3.0, 6.0 + k * sin(t * 2)), Vector2(o + s * 2.4, 6.0 + k * sin(t * 2 + 2.2))]
			p.cabeca += Vector2(0.7 * sin(t) if anim == "piano" else 0.0, 0.7 * absf(sin(t)))
			p.pescoco.x += 0.7 * sin(t) if anim == "piano" else 0.0
		"dormir":
			p.so_cabeca = true
			p.olho = "fechado"
			p.boca = "reta"
			p.quadril = Vector2(0, 3)
			p.pescoco = Vector2(0, -10 + 0.5 * resp)
		"dancar":
			var b := absf(sin(t * 2))
			var bal := sin(t)
			p.quadril += Vector2(1.6 * bal, 1.4 * b)
			p.pescoco += Vector2(-0.8 * bal, 0)
			p.cabeca += Vector2(1.2 * bal, 0.6 * b)
			p.maos = [Vector2(-o - 3.6, -4.5 + 6.5 * sin(t * 2 + 0.6)), Vector2(o + 3.6, -4.5 - 6.5 * sin(t * 2 + 0.6))]
			p.pes = [Vector2(-3.4, -1 - 1.6 * maxf(0, bal)), Vector2(3.4, -0.5 - 1.6 * maxf(0, -bal))]
			p.alto = true
			p.olho = "feliz"
			p.boca = "aberta"
			p.saia = 1 + int(roundf(bal))
			p.costas = p.saia
		"forro":
			# dois pra lá, dois pra cá
			var passo := sin(t)
			var pula := absf(cos(t * 2))
			p.quadril += Vector2(3.0 * passo, 0.9 * pula)
			p.pescoco += Vector2(-1.0 * passo, 0)
			p.cabeca += Vector2(0.9 * sin(t - 0.5), 0.4 * pula)
			p.pes = [Vector2(-2.8 + 3.0 * sin(t + 0.5), -1 - 1.5 * maxf(0, cos(t + 0.5))), Vector2(2.8 + 3.0 * sin(t - 0.3), -0.5 - 1.5 * maxf(0, -cos(t - 0.3)))]
			p.maos = [Vector2(s * 5.5 - 1.0, 3.0 + pula), Vector2(o + 1.0 - 1.5 * passo, 7.0)] if frente else [Vector2(-o - 1.0 - 1.5 * passo, 7.0), Vector2(5.5, 3.0 + pula)]
			p.frente = true
			p.olho = "fechado" if f < 9 else "feliz"
			p.saia = 1 + int(roundf(passo))
			p.costas = p.saia
		"embalo":
			# quem está sentado ou parado curtindo a música
			p.pescoco.y += 0.6 * sin(t * 2)
			p.cabeca += Vector2(1.0 * sin(t), 0.9 * absf(sin(t)))
			p.maos = [Vector2(-o - 1.6, 8.5 + 0.8 * sin(t * 2)), Vector2(o + 1.8, 8.5 - 0.8 * sin(t * 2))]
			p.pes[0].y -= 0.8 * maxf(0, sin(t * 2))
			p.olho = "feliz"
		"acenar":
			var ac := sin(t * 2)
			p.maos[1] = Vector2(o + 4.0 + 2.6 * ac, -9.0 - 0.6 * absf(ac))
			p.alto = true
			p.olho = "feliz"
			p.boca = "aberta"
			p.quadril.y -= 0.6 * absf(sin(t))
		"ler":
			p.pescoco.y += 0.4 * resp
			_le(p, s)
			p.cabeca += Vector2(s * 0.8, 0.8)
			if f in [6, 7]:
				p.olho = "fechado"
		"cozinhar":
			p.maos = [Vector2(-o + s * 2.0, 6.5), Vector2(s * 5.0 + 1.8 * cos(t), 5.0 + 1.1 * sin(t))]
			p.coisa = "colher"
			p.coisa_em = p.maos[1]
			p.frente = true
			p.cabeca.x += 0.5 * sin(t)
		"lanche":
			var m := smoothstep(-0.2, 0.6, sin(t))
			p.coisa = "lanche"
			p.coisa_em = Vector2(s * 4.5, 4.5 - 4.0 * m)
			p.maos = [Vector2(s * 3.0 - 3.0, 5.5 - 4.0 * m), Vector2(s * 3.0 + 2.0, 5.5 - 4.0 * m)]
			p.frente = true
			p.boca = "aberta" if m < 0.5 else "canta"
			p.olho = "feliz" if m > 0.5 else "aberto"
		"violao":
			p.coisa = "violao"
			p.coisa_em = Vector2(0.5, 5.0 + 0.4 * sin(t))
			p.maos = [Vector2(-o - 3.5, 1.6 + 0.5 * sin(t)), Vector2(3.6 + 0.6 * sin(t * 2), 6.0 + 1.7 * sin(t * 2))]
			p.frente = true
			p.pescoco.x += 0.8 * sin(t)
			p.cabeca += Vector2(0.8 * sin(t), 0.5 * absf(sin(t)))
			p.olho = "fechado" if f % 12 < 7 else "aberto"
			p.boca = "canta" if sin(t * 2) > -0.2 else "sorriso"
		"jogar":
			p.maos = [Vector2(-o + s * 3.0 + 1.2 * sin(t), 5.5), Vector2(o + s * 2.6, 5.5 + 1.0 * sin(t * 3))]
			p.pescoco.x += 0.9 * sin(t)
			p.cabeca += Vector2(0.8 * sin(t), 0.5 * sin(t * 2))
		"olhar":
			p.maos[1] = Vector2(o + 1.0 + 0.8 * sin(t * 2), -8.0)
			p.alto = true
			p.cabeca.x += 0.8 * sin(t)
		"banho":
			p.quadril = Vector2(0, 0.6 * resp)
			p.pernas = false
			p.maos = [Vector2(-o - 5.0, 3.5), Vector2(o + 5.0, 3.5)]
			p.olho = "feliz" if f < 11 else "fechado"
			p.boca = "aberta"
		"arrastado":
			var g := sin(t)
			p.quadril.y -= 2
			p.pes = [Vector2(-3.0 + 1.6 * g, 0.5 + cos(t)), Vector2(3.0 + 1.6 * g, 0.5 - cos(t))]
			p.maos = [Vector2(-o - 4.0, -4.0 + 1.6 * g), Vector2(o + 4.0, -4.0 - 1.6 * g)]
			p.alto = true
			p.boca = "aberta"
			p.saia = 1 + int(roundf(g))
		"feliz":
			var pulo := absf(sin(t))
			p.quadril.y -= 5.0 * pulo
			for k in 2:
				p.pes[k].y -= 5.0 * pulo
			p.maos = [Vector2(-o - 3.5, -7.0 * pulo + 1.0), Vector2(o + 3.5, -7.0 * pulo + 1.0)]
			p.alto = true
			p.olho = "feliz"
			p.boca = "aberta"
	return p


func _senta(p: Dictionary, s: float, cy: float, L: float) -> void:
	p.quadril = Vector2(0, -1)
	p.sentado = true
	p.pernas = s < 0
	var coxa := 5.0
	var canela := L - 2.0
	p.joelhos = [Vector2(-2.0 + s * coxa, -0.5 + cy * 1.6), Vector2(2.4 + s * coxa, 1.0 + cy * 1.6)]
	p.pes = [Vector2(-2.2 + s * coxa, 1.0 + canela), Vector2(2.2 + s * coxa, 2.4 + canela)]


func _le(p: Dictionary, s: float) -> void:
	p.coisa = "livro"
	p.coisa_em = Vector2(s * 4.0, 5.0)
	p.maos = [Vector2(s * 4.0 - 4.5, 6.4), Vector2(s * 4.0 + 5.0, 6.4)]
	p.frente = true


# ---------------------------------------------------------------- montagem
func desenha(alvo: Image, base: Vector2i, anim: String, f: int, v: int) -> void:
	var p := pose(anim, f, v)
	var vi := "f" if v == 0 else "c"
	var k := str(ficha.corpo)
	var quad: Vector2 = PE + p.quadril
	var pes: Vector2 = quad + p.pescoco
	var cab: Vector2 = pes + p.cabeca
	var corte := CORTE_FONE if ficha.chapeu == "fones" else int(Dados.boneco.corte.get(ficha.chapeu, 0))
	var no_banho := anim == "banho"
	var cab_nome := "%s_%s" % [ficha.cabelo, vi]

	if p.so_cabeca:
		if v == 0:
			_cola(alvo, base, "cabtras_" + cab_nome, cab)
		_rosto(alvo, base, cab, p, v)
		_cola(alvo, base, "cabelo_" + cab_nome, cab)
		return

	var tem_costas: bool = ficha.costas != "nenhum" and not no_banho
	var costas_nome := "costas_%s_%s%s_%d" % [ficha.costas, vi, k, p.costas]
	if v == 0:
		if tem_costas:
			_cola(alvo, base, costas_nome, pes)
		_cola(alvo, base, "cabtras_" + cab_nome, cab, corte)
	elif p.coisa != "":
		_cola(alvo, base, "mao_" + p.coisa, pes + p.coisa_em)

	# braços: 0 é o de longe, 1 o de perto
	var ombros := [pes + Vector2(-_larg / 2.0 + 1.0, 2.4), pes + Vector2(_larg / 2.0 - 1.0, 2.6)]
	var manga: float = 0.0 if no_banho else Dados.boneco.mangas[ficha.roupa]
	var ramp_manga := ROUPA
	match ficha.roupa:
		"raglan": ramp_manga = DETALHE
		"gibao": ramp_manga = COURO
	var bracos := func(i: int) -> void:
		var a: Vector2 = ombros[i]
		var m: Vector2 = pes + p.maos[i]
		var alcance := 10.6
		if a.distance_to(m) > alcance:
			m = a + (m - a).normalized() * alcance
		var meio := (a + m) / 2.0
		var sobra := sqrt(maxf(0.0, 30.0 - meio.distance_squared_to(a)))
		var fora := Vector2(-1 if i == 0 else 1, 0.55)
		var perp := (m - a).orthogonal().normalized()
		if perp.dot(fora) < 0:
			perp = -perp
		var cot := meio + perp * minf(sobra, 2.6)
		var tr := []
		if manga > 0:
			tr.append([minf(manga, 0.82), ramp_manga])
		tr.append([1.1, PELE])
		_membro(alvo, base, [a, cot, m], 1.75, tr, -1 if i == 0 else 0)

	if not p.frente or v == 1:
		if not p.alto:
			bracos.call(0)
	if v == 1 and p.frente:
		bracos.call(1)

	if p.pernas and not no_banho:
		_pernas(alvo, base, p, quad, v)
	if not no_banho:
		_cola(alvo, base, "quadril_%s%s" % [vi, k], quad + Vector2(0, -2))
	var saia: String = ficha.roupa if Dados.boneco.saias.has(ficha.roupa) else (ficha.baixo if String(ficha.baixo).begins_with("saia") else "")
	if saia != "" and not no_banho and not (p.sentado and v == 0):
		_cola(alvo, base, "saia_%s_%s_%d" % [saia, k, p.saia], quad + Vector2(0, -1))
	if no_banho:
		_membro(alvo, base, [pes + Vector2(0, 3), pes + Vector2(0, 5), pes + Vector2(0, 9)], _larg / 2.0 - 0.6, [[0.1, PELE], [1.1, ROUPA]])
	else:
		_cola(alvo, base, "roupa_%s_%s%s" % [ficha.roupa, vi, k], pes)
	if ficha.pescoco != "nenhum" and not no_banho and v == 0:
		_cola(alvo, base, "pescoco_%s_%s%s" % [ficha.pescoco, vi, k], pes)
	if v == 0 and p.frente:
		_cola(alvo, base, "mao_" + p.coisa, pes + p.coisa_em)
		bracos.call(0)
		if p.coisa == "caneca":
			_cola(alvo, base, "mao_caneca", pes + p.coisa_em)
	if not p.alto and not (v == 1 and p.frente):
		bracos.call(1)
	if v == 1:
		if ficha.pescoco != "nenhum" and not no_banho:
			_cola(alvo, base, "pescoco_%s_%s%s" % [ficha.pescoco, vi, k], pes)
		if tem_costas:
			_cola(alvo, base, costas_nome, pes)

	_rosto(alvo, base, cab, p, v)
	_cola(alvo, base, "cabelo_" + cab_nome, cab, corte if not no_banho else 0)
	if v == 0 and ficha.oculos != "nenhum" and not no_banho:
		_cola(alvo, base, "oculos_" + ficha.oculos, cab)
	if ficha.chapeu != "nenhum" and not no_banho:
		_cola(alvo, base, "chapeu_%s_%s" % [ficha.chapeu, vi], cab)
	if v == 0 and p.frente and p.coisa in ["lanche", "caneca"] and p.coisa_em.y < 2:
		_cola(alvo, base, "mao_" + p.coisa, pes + p.coisa_em)
		bracos.call(1)
	if p.alto:
		bracos.call(0)
		bracos.call(1)


func _rosto(alvo: Image, base: Vector2i, cab: Vector2, p: Dictionary, v: int) -> void:
	_cola(alvo, base, "cabeca_" + ("f" if v == 0 else "c"), cab)
	if v == 1:
		return
	if ficha.rosto != "nenhum":
		_cola(alvo, base, "rosto_" + ficha.rosto, cab)
	if ficha.barba in ["barba", "barbao", "por_fazer", "cavanhaque"]:
		_cola(alvo, base, "barba_" + ficha.barba, cab)
	_cola(alvo, base, "boca_" + (ficha.boca if p.boca == "" else p.boca), cab)
	if ficha.barba == "bigode":
		_cola(alvo, base, "barba_bigode", cab)
	_cola(alvo, base, "olhos_%s_%s" % [ficha.olhos, p.olho], cab)


func _pernas(alvo: Image, base: Vector2i, p: Dictionary, quad: Vector2, v: int) -> void:
	var cobre: float = Dados.boneco.pernas[ficha.baixo]
	if Dados.boneco.saias.has(ficha.roupa):
		cobre = 0.15
	for i in 2:
		var q := quad + Vector2(-2.6 if i == 0 else 2.6, 0.5)
		var pe: Vector2 = PE + p.pes[i] if not p.sentado else quad + p.pes[i]
		var jo: Vector2 = (q + pe) / 2.0 + Vector2(-0.6 if v == 0 else 0.6, 0)
		if p.joelhos[i] != null:
			jo = quad + p.joelhos[i]
		_membro(alvo, base, [q, jo, pe + Vector2(0, -1)], 2.15, [[cobre, CALCA], [1.1, PELE]], -1 if i == 0 else 0)
		_sapato(alvo, base, pe, v, i)


func _sapato(alvo: Image, base: Vector2i, pe: Vector2, v: int, i: int) -> void:
	var s := -1.0 if v == 0 else 1.0
	var ramp := PELE if ficha.sapato in ["descalco", "sandalia"] else SAPATO
	var c := pe + Vector2(s * 0.9, 0)
	var rx := 3.3 if ficha.sapato == "pantufa" else 2.9
	var cano: float = CANOS.get(ficha.sapato, 0.0)
	var alto := maxf(1.9, cano)
	for y in range(int(c.y - alto - 1), int(c.y + 2)):
		for x in range(int(c.x - rx - 1), int(c.x + rx + 2)):
			var q := Vector2(x + 0.5, y + 0.5)
			var dentro := absf(q.x - c.x) <= rx and q.y <= c.y + 0.9 and q.y >= c.y - 1.9 and pow((q.x - c.x) / rx, 2) + pow(minf(q.y - c.y + 0.2, 0) / 2.1, 2) <= 1.0
			if cano > 0:
				dentro = dentro or (absf(q.x - pe.x) <= 2.4 and q.y <= c.y and q.y > c.y - alto)
			if not dentro or x < 0 or y < 0 or x >= Q or y >= Q:
				continue
			var k := 4 - i % 2 * 0
			if q.y > c.y:
				k = 1 if ficha.sapato not in ["tenis", "cano_alto"] else 7
			elif q.x > c.x + rx * 0.4:
				k = 3
			elif q.y < c.y - 1.0:
				k = 5
			var r := ramp
			if ficha.sapato == "sandalia" and (absf(q.x - c.x) < 0.9 or q.y > c.y):
				r = SAPATO
			match ficha.sapato:
				"tenis":
					if q.y > c.y:
						r = 8
				"cano_alto":
					if q.y > c.y or (q.x - c.x) * s > rx * 0.45 and q.y > c.y - 1.2:
						r = 8
						k = 6
				"galocha":
					if q.y < c.y - alto + 1.2 or q.y > c.y:
						r = DETALHE
				"patins":
					if q.y > c.y:
						r = 9 if int(q.x) % 2 == 0 else SAPATO
						k = 4 if int(q.x) % 2 == 0 else 1
					elif absf(q.y - c.y + 2.6) < 0.6:
						r = DETALHE
			alvo.set_pixel(base.x + x, base.y + y, _cores[r][k])


## folha com todos os quadros de uma animação numa vista
func folha(anim: String, v: int) -> Image:
	var n: int = ANIMS[anim][0]
	var img := Image.create_empty(Q * COLUNAS, Q * int(ceil(n / float(COLUNAS))), false, Image.FORMAT_RGBA8)
	for f in n:
		desenha(img, Vector2i(f % COLUNAS, f / COLUNAS) * Q, anim, f, v)
	return img


## um quadro só, para botões e miniaturas
func retrato(anim := "parado", f := 0, v := 0) -> Image:
	var img := Image.create_empty(Q, Q, false, Image.FORMAT_RGBA8)
	desenha(img, Vector2i.ZERO, anim, f, v)
	return img
