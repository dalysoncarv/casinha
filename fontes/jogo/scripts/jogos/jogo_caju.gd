class_name JogoCaju
extends MiniJogo
## Chuva de caju: um minuto para um morador pegar o que cair do cajueiro. Desvie dos cactos.

const TEMPO := 60.0
const CHAO := 122.0
const CORRE := 165.0

var x := PALCO.x / 2.0
var cajus := 0
var caem: Array = []               ## [nome, posição, velocidade, balanço]
var resta := TEMPO
var _boneco: BonecoArte
var _texturas := {}
var _anim := "parado"
var _olha := 1.0
var _prox := 0.4
var _tonto := 0.0
var _pop: Array = []               ## [texto, posição, idade, cor]
var _teclas := false


func comeca(n := 0) -> void:
	super(n)
	var f: Dictionary = casa.fichas.pick_random() if casa and not casa.fichas.is_empty() else BonecoArte.PADRAO
	_boneco = BonecoArte.new(f)
	_texturas.clear()
	x = PALCO.x / 2.0
	cajus = 0
	caem.clear()
	_pop.clear()
	resta = TEMPO
	_prox = 0.4
	_tonto = 0
	_placar()


func _placar() -> void:
	placar.emit("Cajus: %d   ·   %d s" % [cajus, ceili(resta)])


func _process(dt: float) -> void:
	_t += dt
	queue_redraw()
	if not rodando:
		return
	anda(minf(dt, 0.1))


## um passo do jogo, separado para os testes jogarem sem tela
func anda(dt: float) -> void:
	var antes := ceili(resta)
	resta -= dt
	_tonto -= dt
	var alvo := rato.x
	var lado := float(Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A))
	if lado != 0:
		_teclas = true
	if _teclas:
		alvo = x + lado * 40.0
	var passo := clampf(alvo - x, -CORRE * dt, CORRE * dt) if _tonto <= 0 else 0.0
	x = clampf(x + passo, 14, PALCO.x - 14)
	if absf(passo) > 0.12:
		_olha = signf(passo)
	_anim = "arrastado" if _tonto > 0 else ("andar" if absf(passo) > 0.12 else "parado")
	var andou := 1.0 - resta / TEMPO
	_prox -= dt
	if _prox <= 0:
		_prox = lerpf(0.78, 0.36, andou) * randf_range(0.7, 1.25)
		var s := randf()
		var ruim := lerpf(0.10, 0.24, andou)
		caem.append(["espinho" if s < ruim else ("caju_ouro" if s > 0.94 else "caju"), Vector2(randf_range(14, PALCO.x - 14), 18), lerpf(42, 78, andou) * randf_range(0.85, 1.2), randf() * TAU])
	for c: Array in caem.duplicate():
		c[1].y += c[2] * dt
		var boca := CHAO - 46.0
		if absf(c[1].x - x) < 19.0 and c[1].y > boca - 5.0 and c[1].y < boca + 9.0:
			caem.erase(c)
			if c[0] == "espinho":
				var tira := mini(2, cajus)
				cajus -= tira
				_tonto = 0.7
				Som.faz("perde")
				_pop.append(["Ai!", c[1], 0.0, Tema.ROSA])
			else:
				var v := 3 if c[0] == "caju_ouro" else 1
				cajus += v
				Som.faz("pega", 0.12)
				_pop.append(["+%d" % v, c[1], 0.0, Color("ffd45e") if v > 1 else Tema.CREME])
			_placar()
		elif c[1].y > CHAO + 4:
			caem.erase(c)
	for p: Array in _pop.duplicate():
		p[2] += dt
		if p[2] > 0.7:
			_pop.erase(p)
	if ceili(resta) != antes:
		if resta < 5 and resta > 0:
			Som.faz("tique", 0)
		_placar()
	if resta <= 0:
		_acaba()


func _acaba() -> void:
	Missoes.conta("caju", cajus)
	fim(Jogos.premio_caju(cajus), cajus, "A cesta encheu: %d cajus!" % cajus if cajus > 0 else "Nenhum caju desta vez.")


func encerra() -> void:
	_acaba()


func _folha(a: String) -> Texture2D:
	if not _texturas.has(a):
		_texturas[a] = ImageTexture.create_from_image(_boneco.folha(a, 0))
	return _texturas[a]


func _draw() -> void:
	_palco()
	var noite: bool = casa != null and casa.de_noite()
	_ceu(CHAO - 8, noite)
	# morros, chão e o cajueiro
	for m: Array in [[Color("4f7f8a") if not noite else Color("3b2f6e"), 16.0, 0.031, 92.0], [Color("6fae6a") if not noite else Color("3a4a78"), 9.0, 0.055, 104.0]]:
		for c in range(0, int(PALCO.x), 2):
			var y := floorf(m[3] - sin(c * m[2] + m[1]) * m[1])
			draw_rect(Rect2(c, y, 2, CHAO - y), m[0])
	draw_rect(Rect2(0, CHAO - 4, PALCO.x, 30), Color("d9a066") if not noite else Color("7a5a78"))
	draw_rect(Rect2(0, CHAO - 4, PALCO.x, 2), Color("8fd06a") if not noite else Color("5a8a78"))
	for c in 40:
		draw_rect(Rect2(fmod(c * 47.3, PALCO.x), CHAO + fmod(c * 7.7, 13.0), 2, 1), Color(0.3, 0.15, 0.2, 0.22))
	for c in 3:
		_des("copa", Vector2(c * 96 - 10 + roundf(sin(_t * 0.8) * 1.0), -12), Color("9a90d8") if noite else Color.WHITE)
	for c: Array in caem:
		var r := Figura.ret(c[0]).size
		_des(c[0], c[1] - r / 2.0 + Vector2(sin(_t * 5.0 + c[3]) * 1.2, 0))
	if _boneco:
		draw_rect(Rect2((Vector2(x - 11, CHAO + 1)).round(), Vector2(22, 3)), Color(0.15, 0.06, 0.2, 0.3))
		var a: Array = BonecoArte.ANIMS[_anim]
		var q := int(_t * a[1]) % int(a[0])
		var em := Rect2(Vector2(q % BonecoArte.COLUNAS, q / BonecoArte.COLUNAS) * BonecoArte.Q, Vector2(BonecoArte.Q, BonecoArte.Q))
		var d := Rect2(Vector2(roundf(x) - 32, CHAO - 56), Vector2(64 * _olha, 64))
		draw_texture_rect_region(_folha(_anim), d, em)
		_des("cesta", Vector2(x - 18, CHAO - 54 + (1 if q % 6 < 3 and _anim == "andar" else 0)))
	for p: Array in _pop:
		_escreve(p[0], p[1] - Vector2(0, 8 + p[2] * 16), 16, Color(p[3], 1.0 - maxf(p[2] - 0.4, 0) / 0.3), true)
