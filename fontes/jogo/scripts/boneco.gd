class_name Boneco
extends Node2D
## Um morador vivo: passeia, usa os móveis, dança quando tem música, acena, e aguenta ser arrastado e jogado.

enum { LIVRE, ANDANDO, PULANDO, USANDO, MAO, VOANDO }

const VELOCIDADE := 2.5          ## passos por segundo
const ACAO_ANIM := {"dormir": "dormir", "sentar": "sentar", "deitar": "sentar", "digitar": "digitar", "ler": "ler", "dancar": "dancar", "violao": "violao", "piano": "piano", "lanche": "lanche",
	"cozinhar": "cozinhar", "jogar": "jogar", "banho": "banho", "olhar": "olhar"}
const ACAO_EMOTE := {"dormir": "sono", "deitar": "sono", "digitar": "codigo", "ler": "livro", "violao": "nota", "piano": "nota", "lanche": "comida", "cozinhar": "comida", "jogar": "jogo", "banho": "feliz", "olhar": "estrela"}
const DURACAO := {"dormir": 38.0, "deitar": 26.0, "sentar": 20.0, "digitar": 26.0, "violao": 20.0, "piano": 18.0, "banho": 24.0, "lanche": 7.0, "olhar": 6.0}

var arte: BonecoArte
var casa: Node                   ## a Casa
var pos := Vector2(5, 5)         ## no chão, em passos
var alt := 0.0                   ## altura em pixels
var estado := LIVRE
var olha := 0                    ## 0 esquerda-baixo, 1 direita-baixo, 2 direita-cima, 3 esquerda-cima
var anim := "parado"
var uso := {}                    ## lugar que está usando ou para onde está indo
var _uso_indo := false
var _folhas := {}
var _tempo := 0.0
var _caminho := PackedVector2Array()
var _falta := 1.0
var _pulo := {}
var _vel := Vector3.ZERO
var _giro := 0.0
var _mola := Vector2.ONE
var _mola_v := Vector2.ZERO
var _emote := ""
var _emote_t := 0.0
var _prox_emote := 4.0
var _animado := false            ## acabou de começar uma música
var _corpo: Node2D
var _balao: Node2D
var _ultimo_quadro := -1


class Corpo extends Node2D:
	var d: Boneco

	func _draw() -> void:
		d._desenha_corpo(self)


class Balao extends Node2D:
	var d: Boneco

	func _draw() -> void:
		d._desenha_balao(self)


func prepara(ficha: Dictionary, a_casa: Node, mat: Material) -> void:
	casa = a_casa
	_corpo = Corpo.new()
	_corpo.d = self
	_corpo.material = mat
	_balao = Balao.new()
	_balao.d = self
	_balao.z_index = 20
	add_child(_corpo)
	add_child(_balao)
	veste(ficha)
	_falta = randf_range(0.5, 3.0)
	_tempo = randf() * 4.0


func veste(ficha: Dictionary) -> void:
	arte = BonecoArte.new(ficha)
	_folhas.clear()
	_ultimo_quadro = -1


func _draw() -> void:
	# sombrinha no chão
	if estado == USANDO and uso.get("z", 0) > 0:
		return
	var k := clampf(1.0 - alt / 60.0, 0.35, 1.0)
	draw_set_transform(Vector2(0, 0), 0, Vector2(1, 0.5))
	draw_circle(Vector2.ZERO, 8.5 * k, Color(0.13, 0.08, 0.3, 0.3))


func _desenha_corpo(c: CanvasItem) -> void:
	var v := 0 if olha < 2 else 1
	var chave := "%s%d" % [anim, v]
	if not _folhas.has(chave):
		_folhas[chave] = ImageTexture.create_from_image(arte.folha(anim, v))
	var f := _quadro()
	var espelho := -1.0 if olha % 2 == 1 else 1.0
	var desce := 9.0 if anim == "dormir" else 0.0
	var meio := Vector2(0, -18)
	var m := Transform2D(_giro, _mola * Vector2(espelho, 1), 0, Vector2(0, -alt + desce))
	if _giro != 0.0:
		m = Transform2D(0, Vector2(0, -alt) + meio) * Transform2D(_giro, _mola * Vector2(espelho, 1), 0, Vector2.ZERO) * Transform2D(0, -meio)
	c.draw_set_transform_matrix(m)
	c.draw_texture_rect_region(_folhas[chave], Rect2(-BonecoArte.PE, Vector2(BonecoArte.Q, BonecoArte.Q)), Rect2(f % BonecoArte.COLUNAS * BonecoArte.Q, f / BonecoArte.COLUNAS * BonecoArte.Q, BonecoArte.Q, BonecoArte.Q))


func _desenha_balao(c: CanvasItem) -> void:
	if _emote == "":
		return
	var t := _emote_t
	var k := clampf(t / 0.18, 0, 1) * clampf((2.4 - t) / 0.2, 0, 1)
	var topo: float = -42.0 - alt - {0: 0.0, 1: 2.0, 2: 4.0}[int(arte.ficha.altura)] + (14.0 if anim in ["dormir", "banho"] else (6.0 if alt > 0 else 0.0)) - sin(t * 3.0) * 1.2
	c.draw_set_transform(Vector2(9, topo).round(), 0, Vector2(k, k))
	var fundo := Color("fff8ea")
	var borda := Color("3a2c56")
	c.draw_rect(Rect2(-8, -7, 17, 13), borda)
	c.draw_rect(Rect2(-7, -8, 15, 15), borda)
	c.draw_rect(Rect2(-7, -7, 15, 13), fundo)
	c.draw_rect(Rect2(-5, 6, 4, 2), borda)
	c.draw_rect(Rect2(-4, 6, 2, 1), fundo)
	var e: Array = Dados.emotes[_emote]
	c.draw_texture_rect_region(Dados.tex_miudos, Rect2(-4, -4, 9, 7), Rect2(e[0], e[1], e[2], e[3]))


func _quadro() -> int:
	var a: Array = BonecoArte.ANIMS[anim]
	return int(_tempo * a[1]) % int(a[0])


func faz(nova: String) -> void:
	if anim != nova:
		anim = nova
		_tempo = 0.0


func emote(e: String) -> void:
	_emote = e
	_emote_t = 0.0


func aperta(forca := 1.0) -> void:
	_mola_v += Vector2(3.2, -4.6) * forca


# ---------------------------------------------------------------- vida
func _process(dt: float) -> void:
	dt = minf(dt, 0.1)
	_tempo += dt
	_falta -= dt
	match estado:
		LIVRE: _livre()
		ANDANDO: _anda(dt)
		PULANDO: _pula(dt)
		USANDO: _usa(dt)
		VOANDO: _voa(dt)
	position = Dados.iso(pos.x, pos.y)
	if estado == USANDO and uso.get("z", 0) > 0:
		position.y += 0.03
	_mola_v += ((Vector2.ONE - _mola) * 380.0 - _mola_v * 16.0) * minf(dt, 0.02)
	_mola += _mola_v * minf(dt, 0.02)
	if _emote != "":
		_emote_t += dt
		if _emote_t > 2.4:
			_emote = ""
		_balao.queue_redraw()
	_corpo.queue_redraw()
	queue_redraw()


func _livre() -> void:
	if anim == "acenar" or anim == "feliz":
		if _tempo < 1.6:
			return
		faz("parado")
	if _falta > 0:
		if anim in ["dancar", "forro", "embalo"]:
			if not casa.musica:
				faz("parado")
				_falta = 0.6
			elif randf() < get_process_delta_time() * 0.4:
				emote("nota")
		elif casa.musica and anim == "parado" and _falta > 2.0:
			_falta = 0.4
		return
	_decide()


## a música começou: quase todo mundo levanta e dança um pouco
func ouviu_musica() -> void:
	if anim == "dormir" and (casa.de_noite() or randf() < 0.4):
		return
	_animado = true
	_falta = minf(_falta, randf_range(0.3, 3.0))


func _decide() -> void:
	if casa.musica and (_animado or randf() < 0.45):
		_animado = false
		faz(["dancar", "forro", "embalo"].pick_random())
		olha = randi() % 2
		_falta = randf_range(6, 14)
		if randf() < 0.6:
			emote("nota")
		return
	var r := randf()
	if r < 0.62:
		var livres: Array = casa.usos_livres(self)
		livres.shuffle()
		for u: Dictionary in livres.slice(0, 5):
			if u.acao == "dancar" and not casa.musica:
				continue
			if (u.acao in ["dormir", "deitar"]) and not casa.de_noite() and randf() < 0.75:
				continue
			if vai_usar(u):
				return
	if r < 0.9:
		var alvo: Vector2 = casa.casa_livre(self)
		if vai_para(alvo):
			return
	faz("parado")
	olha = randi() % 4 if randf() < 0.3 else randi() % 2
	_falta = randf_range(1.5, 5.0)


func vai_para(alvo: Vector2) -> bool:
	var c: PackedVector2Array = casa.caminho(pos, alvo)
	if c.is_empty():
		return false
	_caminho = c
	estado = ANDANDO
	faz("andar")
	return true


func vai_usar(u: Dictionary) -> bool:
	var chega: Vector2 = u.pos
	if u.z > 0:
		chega = casa.beirada(u.id, pos, u.pos)
		if chega.x < 0:
			return false
	if chega.distance_to(pos) < 0.3:
		uso = u
		_chegou_no_uso()
		return true
	if not vai_para(chega):
		return false
	uso = u
	_uso_indo = true
	return true


func _anda(dt: float) -> void:
	if _caminho.is_empty():
		estado = LIVRE
		faz("parado")
		_falta = randf_range(1.0, 4.0)
		if _uso_indo:
			_uso_indo = false
			_chegou_no_uso()
		return
	var d := _caminho[0] - pos
	var passo := VELOCIDADE * dt
	if d.length() <= passo:
		pos = _caminho[0]
		_caminho.remove_at(0)
	else:
		pos += d.normalized() * passo
		var nova := (1 if d.x > 0 else 3) if absf(d.x) > absf(d.y) * 1.05 else ((0 if d.y > 0 else 2) if absf(d.y) > absf(d.x) * 1.05 else olha)
		olha = nova


func _chegou_no_uso() -> void:
	if not casa.uso_vale(uso, self):
		uso = {}
		estado = LIVRE
		faz("parado")
		_falta = 0.5
		return
	if uso.z > 0:
		_salta(uso.pos, uso.z, func() -> void: _comeca_uso())
	else:
		pos = uso.pos
		_comeca_uso()


func _comeca_uso() -> void:
	estado = USANDO
	olha = uso.olha
	alt = uso.z
	var a: String = ACAO_ANIM[uso.acao]
	if uso.acao == "sentar":
		a = ["sentar", "sentar", "sentar_cafe", "sentar_ler"].pick_random()
	faz(a)
	_falta = DURACAO.get(uso.acao, 14.0) * randf_range(0.7, 1.4)
	_prox_emote = randf_range(0.8, 3.0)


func _usa(dt: float) -> void:
	_prox_emote -= dt
	if _prox_emote <= 0:
		_prox_emote = randf_range(7, 15)
		if casa.musica and uso.acao in ["sentar", "banho"]:
			emote("nota")
		elif anim == "sentar_cafe":
			emote("cafe")
		elif anim == "sentar_ler":
			emote("livro")
		elif ACAO_EMOTE.has(uso.acao):
			emote(ACAO_EMOTE[uso.acao])
	if casa.musica and anim == "sentar" and uso.z > 0 and randf() < dt * 0.2:
		aperta(0.4)
	if _falta <= 0 or not casa.uso_vale(uso, self):
		levanta()


func levanta() -> void:
	var z: float = uso.get("z", 0)
	var id: int = uso.get("id", -1)
	var de: Vector2 = uso.get("pos", pos)
	uso = {}
	_uso_indo = false
	if z > 0:
		var p: Vector2 = casa.beirada(id, pos, de)
		if p.x < 0:
			p = casa.casa_perto(pos)
		_salta(p, 0, func() -> void:
			estado = LIVRE
			faz("parado")
			_falta = randf_range(0.6, 2.0))
	else:
		estado = LIVRE
		faz("parado")
		_falta = randf_range(0.5, 2.0)


func _salta(para: Vector2, z: float, fim: Callable) -> void:
	_pulo = {"de": pos, "para": para, "z0": alt, "z1": z, "t": 0.0, "fim": fim}
	estado = PULANDO
	var d := para - pos
	if d.length() > 0.1:
		olha = (1 if d.x > 0 else 3) if absf(d.x) > absf(d.y) else (0 if d.y > 0 else 2)
	faz("parado")
	aperta(0.7)


func _pula(dt: float) -> void:
	_pulo.t += dt / 0.36
	var t: float = minf(_pulo.t, 1.0)
	pos = (_pulo.de as Vector2).lerp(_pulo.para, t)
	alt = lerpf(_pulo.z0, _pulo.z1, t) + sin(t * PI) * 11.0
	if t >= 1.0:
		alt = _pulo.z1
		aperta(0.9)
		(_pulo.fim as Callable).call()


## o chão mudou (alguém pôs um móvel em cima, ou tirou o sofá de baixo)
func confere_chao() -> void:
	if estado == MAO or estado == VOANDO:
		return
	if estado == USANDO or (_uso_indo and not uso.is_empty()):
		if casa.uso_vale(uso, self):
			if estado == USANDO and uso.pos.distance_to(pos) > 0.01:
				pos = uso.pos
			if estado == USANDO:
				return
		elif estado == USANDO:
			var p: Vector2 = casa.casa_perto(pos)
			uso = {}
			_salta(p, 0, func() -> void:
				estado = LIVRE
				faz("parado")
				emote("susto")
				_falta = 1.5)
			return
		else:
			uso = {}
			_uso_indo = false
	if estado == PULANDO and not uso.is_empty():
		return
	if not casa.livre(Vector2i(pos.floor())):
		uso = {}
		_uso_indo = false
		_caminho.clear()
		_salta(casa.casa_perto(pos), 0, func() -> void:
			estado = LIVRE
			faz("parado")
			_falta = 1.0)
	elif estado == ANDANDO:
		for p in _caminho:
			if not casa.livre(Vector2i(p.floor())):
				_caminho.clear()
				_uso_indo = false
				uso = {}
				break


# ---------------------------------------------------------------- carinho, mão e arremesso
func chama() -> void:
	if estado in [LIVRE, ANDANDO] or (estado == USANDO and uso.z == 0):
		_caminho.clear()
		uso = {}
		_uso_indo = false
		estado = LIVRE
		olha = randi() % 2
		faz(["acenar", "feliz"].pick_random())
		_falta = 1.8
	aperta(0.8)
	emote(["coracao", "coracao", "feliz", "sol", "estrela"].pick_random())
	Som.faz("oi", 0.12)


func pega() -> void:
	uso = {}
	_uso_indo = false
	_caminho.clear()
	estado = MAO
	faz("arrastado")
	aperta(1.2)
	Som.faz("pegar", 0.1)


func leva(p: Vector2, dt: float) -> void:
	pos = p
	alt = lerpf(alt, 15.0, 1.0 - exp(-dt * 16.0))


func solta(vel: Vector2) -> void:
	estado = VOANDO
	_vel = Vector3(vel.x, vel.y, 40.0 + minf(vel.length() * 5.0, 90.0))
	if vel.length() > 5.0:
		emote("susto")
		Som.faz("voa")


func _voa(dt: float) -> void:
	_vel.z -= 420.0 * dt
	pos += Vector2(_vel.x, _vel.y) * dt
	alt += _vel.z * dt
	var lim: float = casa.planta.n - 0.5
	for e in 2:
		if pos[e] < 0.6 or pos[e] > lim:
			pos[e] = clampf(pos[e], 0.6, lim)
			_vel[e] *= -0.55
	var forte := Vector2(_vel.x, _vel.y).length()
	_giro += dt * clampf((_vel.x - _vel.y) * 0.9, -16.0, 16.0)
	if alt <= 0:
		alt = 0
		if absf(_vel.z) > 90.0 or forte > 7.0:
			_vel = Vector3(_vel.x * 0.55, _vel.y * 0.55, absf(_vel.z) * 0.42)
			aperta(1.6)
			Som.faz("cai", 0.12)
		else:
			_giro = 0
			aperta(1.4)
			Som.faz("colocar", 0.12)
			var p: Vector2 = casa.casa_perto(pos)
			var fim := func() -> void:
				estado = LIVRE
				faz("feliz" if randf() < 0.5 else "parado")
				_falta = 1.4
			if casa.livre(Vector2i(pos.floor())):
				fim.call()
			else:
				_salta(p, 0, fim)


## o ponto (pixels da arte) está em cima do morador?
func toca(p: Vector2) -> bool:
	var q := p - (position + Vector2(0, -alt))
	if anim == "dormir":
		return Rect2(-11, -16, 22, 20).has_point(q)
	return Rect2(-10, -37, 20, 38).has_point(q)
