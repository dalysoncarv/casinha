class_name Casa
extends Node2D
## A sala na tela: piso, paredes, móveis, moradores, luz e a mão que arrasta as coisas.

signal mudou                      ## algo da sala mudou e precisa ser salvo
signal selecionou(id: int)
signal pegou_solto(segurando: bool)
signal recado(texto: String)
signal flutua(texto: String, onde: Vector2, cor: Color)    ## numerozinho que sobe na tela
signal arrasta_janela             ## apertou num lugar vazio no modo área de trabalho

const HORAS := [
	# hora, luz da sala, céu em cima, meio, embaixo, nuvem, estrelas
	[0.0, "7872b6", "161433", "262252", "443a7a", "3a3468", 1.0], [5.0, "7c74b4", "1d1a42", "3a2f68", "6b4f8c", "4f4480", 0.8], [6.6, "e6c6c2", "5a6cb8", "e79aa0", "ffd3a0", "ffc6b0", 0.1],
	[8.5, "fdf6ee", "5aa8e6", "9ad3f2", "e2f3f4", "ffffff", 0.0], [16.0, "ffffff", "58a4e4", "9ed2f0", "f2ecd8", "ffffff", 0.0], [17.8, "ffdcbc", "5c6bc0", "f0907e", "ffcf8a", "ffb59a", 0.0],
	[19.2, "b49cba", "33306e", "7a4f92", "e07f7a", "8a5a96", 0.4], [21.0, "7c74b6", "19173c", "2b2660", "50428a", "3f3872", 1.0], [24.0, "7872b6", "161433", "262252", "443a7a", "3a3468", 1.0],
]
const CLIMAS := ["limpo", "chuva", "neve", "petalas", "vagalumes"]

var planta := Planta.new()
var com_loja := false             ## peças custam fuxicos e a caixa acompanha o acervo. os testes da sala usam sem
var comodos: Array[Dictionary] = [{"nome": "Sala"}]     ## {nome, sala, clima, teto}; o cômodo aberto só tem o nome aqui
var comodo := 0
var fichas: Array[Dictionary] = []
var bonecos: Array[Boneco] = []
var hora := -1.0                  ## -1 = acompanha o relógio do computador
var clima := "limpo"
var teto := {"on": true, "cor": "ffe2b8", "forca": 0.35}
var decorando := false
var musica := false:
	set(v):
		if v and not musica:
			for b in bonecos:
				b.ouviu_musica()
		musica = v
var so_sala := false              ## na área de trabalho não tem céu de fundo
var zoom := 0                     ## 0 = ajusta sozinho
var margens := Rect2()            ## espaço ocupado pelos painéis: posição = esquerda/cima, tamanho = direita/baixo
var selecionado := -1

var mao := {}                     ## o que está sendo carregado: {item, id, vista, filhos, ok, desloc}
var _movendo_boneco: Boneco
var _alvo_boneco := Vector2.ZERO
var _vel_mao := Vector2.ZERO
var _apertou := {}                ## clique em andamento
var _passa := -1                  ## móvel embaixo do mouse
var _passa_boneco: Boneco

var _vistas := {}                 ## id -> Movel
var _malha := AStarGrid2D.new()
var _mat: ShaderMaterial
var _mat_boneco: ShaderMaterial
var _mat_piso: ShaderMaterial
var _mat_parede: ShaderMaterial
var _mat_sombra: ShaderMaterial
var _parede: Casca
var _piso: Casca
var _canto: Sprite2D
var _camada_parede: Node2D
var _camada_tapete: Node2D
var _sombras: Node2D
var _grade: Node2D
var _palco: Node2D
var _halo: Node2D
var _vp_luz: SubViewport
var _luzes: Node2D
var _bola: GradientTexture2D
var _bola_halo: GradientTexture2D  ## a mesma bola, só que some pela transparência
var _esc := 3.0
var _desl := Vector2.ZERO         ## arrasto da câmera
var _ceu: ColorRect
var _clima_fundo: ColorRect
var _clima_frente: ColorRect
var amb := {}
var _borda_ok := 0.0
var _ultima_cor := 0
var _ultimo_visual := 0
var _ultimo_oi := 0


## piso ou paredes: a cor escolhida viaja no desenho, para o shader trocar a cor certa
class Casca extends Node2D:
	var tex: Texture2D
	var cor := Color.WHITE

	func _draw() -> void:
		if tex:
			draw_texture(tex, Vector2.ZERO, cor)


func _init() -> void:
	name = "Casa"


func liga_fundo(ceu: ColorRect, fundo: ColorRect, frente: ColorRect) -> void:
	_ceu = ceu
	_clima_fundo = fundo
	_clima_frente = frente


func _ready() -> void:
	_vp_luz = SubViewport.new()
	_vp_luz.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_vp_luz.disable_3d = true
	_vp_luz.transparent_bg = true      # senão a cor de fundo do jogo entra na conta da luz e tinge a sala
	_vp_luz.size = Vector2i(320, 180)
	add_child(_vp_luz)
	_luzes = Node2D.new()
	_luzes.draw.connect(_desenha_luzes)
	var som_luz := CanvasItemMaterial.new()
	som_luz.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_luzes.material = som_luz
	_vp_luz.add_child(_luzes)
	_bola = GradientTexture2D.new()
	_bola.width = 128
	_bola.height = 128
	_bola.fill = GradientTexture2D.FILL_RADIAL
	_bola.fill_from = Vector2(0.5, 0.5)
	_bola.fill_to = Vector2(1.0, 0.5)
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0, 0.18, 0.4, 0.7, 1])
	g.colors = PackedColorArray([Color.WHITE, Color(.86, .86, .86), Color(.46, .46, .46), Color(.13, .13, .13), Color.BLACK])
	_bola.gradient = g
	_bola_halo = _bola.duplicate()
	var gh := g.duplicate()
	gh.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, .86), Color(1, 1, 1, .46), Color(1, 1, 1, .13), Color(1, 1, 1, 0)])
	_bola_halo.gradient = gh

	_mat = _material("mundo")
	_mat.set_shader_parameter("dados", Dados.tex_dados)
	_mat_piso = _material("mundo")
	_mat_parede = _material("mundo")
	_mat_boneco = _material("boneco")
	_mat_sombra = ShaderMaterial.new()
	_mat_sombra.shader = load("res://shaders/sombra.gdshader")

	_parede = _casca(_mat_parede)
	_piso = _casca(_mat_piso)
	_canto = Sprite2D.new()
	_canto.centered = false
	add_child(_canto)
	_camada_parede = _no()
	_camada_tapete = _no()
	_sombras = _no()
	_sombras.material = _mat_sombra
	_sombras.draw.connect(_desenha_sombras)
	_grade = _no()
	_grade.draw.connect(_desenha_grade)
	_palco = _no()
	_palco.y_sort_enabled = true
	_halo = _no()
	_halo.z_index = 10
	_halo.material = som_luz
	_halo.draw.connect(_desenha_halo)
	_atualiza_ambiente()
	Acervo.mudou.connect(acerta, CONNECT_DEFERRED)


func _material(n: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % n)
	m.set_shader_parameter("luz", _vp_luz.get_texture())
	return m


func _no() -> Node2D:
	var x := Node2D.new()
	add_child(x)
	return x


func _casca(m: Material) -> Casca:
	var c := Casca.new()
	c.material = m
	add_child(c)
	return c


# ---------------------------------------------------------------- montar a sala
func abre(d: Dictionary) -> void:
	planta.de_dic(d.get("sala", {}))
	hora = float(d.get("hora", -1.0))
	clima = d.get("clima", "limpo") if d.get("clima", "limpo") in CLIMAS else "limpo"
	var t: Variant = d.get("teto", {})
	if t is Dictionary:
		teto.on = bool(t.get("on", true))
		teto.forca = clampf(float(t.get("forca", 0.35)), 0, 1)
		if t.get("cor") is String and Color.html_is_valid(t.cor):
			teto.cor = t.cor
	fichas.clear()
	for f: Variant in (d.get("moradores", []) if d.get("moradores") is Array else []):
		if f is Dictionary and fichas.size() < 8:
			fichas.append(_com_id(BonecoArte.arruma(f)))
	comodos = [{"nome": "Sala"}]
	comodo = 0
	var com: Variant = d.get("comodos")
	if com is Dictionary and com.get("lista") is Array and not com.lista.is_empty():
		comodos.clear()
		comodo = clampi(int(com.get("atual", 0)), 0, com.lista.size() - 1)
		for k: int in com.lista.size():
			var c: Dictionary = com.lista[k] if com.lista[k] is Dictionary else {}
			var x := {"nome": str(c.get("nome", "Cômodo %d" % (k + 1))).left(18)}
			if k != comodo:
				x.merge({"sala": c.get("sala") if c.get("sala") is Dictionary else _sala_vazia(), "clima": str(c.get("clima", "limpo")), "teto": c.get("teto") if c.get("teto") is Dictionary else teto.duplicate()})
			comodos.append(x)
	refaz_casca()
	sincroniza(false)
	refaz_bonecos()
	_atualiza_ambiente()


func para_dic() -> Dictionary:
	return {"sala": planta.para_dic(), "hora": hora, "clima": clima, "teto": teto.duplicate(), "moradores": fichas.duplicate(true), "comodos": {"atual": comodo, "lista": comodos.duplicate(true)}}


static func _sala_vazia() -> Dictionary:
	return {"tam": "media", "piso": "tabuas", "cor_piso": "c98f5e", "parede": "lisa", "cor_parede": "8fb8b0", "itens": [], "guardados": []}


## cada morador tem um número só dele, para a amizade não se confundir com o nome
func _com_id(f: Dictionary) -> Dictionary:
	while f.id == "" or fichas.any(func(o: Dictionary) -> bool: return o.id == f.id):
		f.id = "m%08x" % randi()
	return f


# ---------------------------------------------------------------- cômodos e acervo
## quantas peças de cada tipo estão nos outros cômodos
func nos_outros() -> Dictionary:
	var r := {}
	for k in comodos.size():
		if k != comodo:
			for i: Variant in comodos[k].sala.get("itens", []):
				if i is Dictionary and i.get("t") is String:
					r[i.t] = int(r.get(i.t, 0)) + 1
	return r


## a caixa é o que a pessoa tem e não está em sala nenhuma: depois de comprar, vender ou desfazer, a conta fecha aqui
func acerta() -> void:
	if not com_loja:
		return
	var fez := false
	while comodos.size() < Acervo.comodos():          # cômodo comprado que ainda não tem sala
		comodos.append({"nome": Precos.COMODOS[comodos.size() - 1][0], "sala": _sala_vazia(), "clima": "limpo", "teto": {"on": true, "cor": "ffe2b8", "forca": 0.35}})
		fez = true
	var fora := nos_outros()
	var aqui := planta.conta()
	var tirou := false
	for t: String in Dados.ordem:
		var devia := maxi(Acervo.quantos(t) - int(fora.get(t, 0)), 0)
		var n := int(aqui.get(t, 0))
		while n < devia:
			planta.guardados.append({"t": t, "c": Dados.cor_fabrica(t)})
			n += 1
			fez = true
		while n > devia:
			tirou = tirou or not planta.tem_na_caixa(t)
			planta.some(t)
			n -= 1
			fez = true
	if tirou:
		sincroniza()
	if fez:
		mudou.emit()


func renomeia_comodo(k: int, nome: String) -> void:
	if nome.strip_edges() != "":
		comodos[k].nome = nome.strip_edges().left(18)
		mudou.emit()


## muda de cômodo: a caixa e os moradores vão junto
func vai_ao_comodo(k: int) -> void:
	if k == comodo or k < 0 or k >= comodos.size():
		return
	larga(false)
	seleciona(-1)
	Som.faz("voa")
	var d := planta.para_dic()
	var caixa := planta.guardados
	d.guardados = []
	comodos[comodo] = {"nome": comodos[comodo].nome, "sala": d, "clima": clima, "teto": teto.duplicate()}
	var c := comodos[k]
	comodo = k
	comodos[k] = {"nome": c.nome}
	planta = Planta.new()
	planta.de_dic(c.sala)
	planta.guardados = caixa
	clima = c.clima if c.clima in CLIMAS else "limpo"
	teto.merge(c.teto, true)
	for id: int in _vistas:
		_vistas[id].queue_free()
	_vistas.clear()
	acerta()
	refaz_casca()
	sincroniza(false)
	refaz_bonecos()
	_atualiza_ambiente()
	centraliza()
	mudou.emit()


## alguém está usando este visual, ou ele está em algum cômodo?
func em_uso(chave: String) -> bool:
	var a := chave.get_slice(":", 0)
	var b := chave.get_slice(":", 1)
	if Precos.VISUAL.has(a):
		return fichas.any(func(f: Dictionary) -> bool: return f[a] == b)
	if a in ["piso", "parede"]:
		return planta.get(a) == b or comodos.any(func(c: Dictionary) -> bool: return c.has("sala") and str(c.sala.get(a, "")) == b)
	return false


## o que falta para montar uma casinha pronta: {chaves, preco}
func falta_no_modelo(m: Dictionary) -> Dictionary:
	var quer := {}
	for l: String in ["itens", "parede_itens"]:
		for i: Array in m[l]:
			quer[i[0]] = int(quer.get(i[0], 0)) + 1
	var fora := nos_outros()
	var chaves: Array[String] = []
	for t: String in quer:
		for _k in int(quer[t]) - (Acervo.quantos(t) - int(fora.get(t, 0))):
			chaves.append("movel:" + t)
	for x: String in ["piso", "parede"]:
		if not Acervo.tem(x + ":" + str(m[x])):
			chaves.append(x + ":" + str(m[x]))
	return {"chaves": chaves, "preco": Acervo.preco_pacote(chaves)}


func _oi(b: Boneco) -> void:
	var k := bonecos.find(b)
	var t := Time.get_ticks_msec()
	if com_loja and k >= 0 and t - _ultimo_oi > 700:
		_ultimo_oi = t
		Missoes.conta("chamou", 1, fichas[k].id)


func refaz_casca() -> void:
	var tem := planta.parede != "nenhuma"
	_parede.visible = tem
	_canto.visible = tem
	_camada_parede.visible = tem
	_poe_casca(_piso, _mat_piso, "piso_%s_%s" % [planta.piso, planta.tam], planta.cor_piso)
	if tem:
		_poe_casca(_parede, _mat_parede, "parede_%s_%s" % [planta.parede, planta.tam], planta.cor_parede)
		_canto.texture = Dados.textura_casca("canto_" + planta.tam)
		var p: Array = Dados.casca.pos["canto_" + planta.tam]
		_canto.position = Vector2(p[0], p[1])
	_mat_sombra.set_shader_parameter("n", float(planta.n))
	_refaz_malha()


func _poe_casca(c: Casca, m: ShaderMaterial, nome: String, cor: String) -> void:
	c.tex = Dados.textura_casca(nome)
	c.cor = Color.html(cor)
	m.set_shader_parameter("dados", Dados.textura_casca(nome + "_dados"))
	var p: Array = Dados.casca.pos[nome]
	c.position = Vector2(p[0], p[1])
	c.queue_redraw()


## deixa os desenhos iguais à planta
func sincroniza(anima := true) -> void:
	var vivos := {}
	for i in planta.itens:
		vivos[i.id] = true
		var v: Movel = _vistas.get(i.id)
		var novo := v == null
		var refaz: bool = novo or v.item.t != i.t or v.item.get("r") != i.get("r") or v.item.get("p") != i.get("p") or v.item.c != i.c
		var moveu: bool = novo or v.item.get("x") != i.get("x") or v.item.get("y") != i.get("y") or v.item.get("u") != i.get("u") or v.item.get("v") != i.get("v")
		if novo:
			v = Movel.new()
			_vistas[i.id] = v
			_camada(i).add_child(v)
		elif refaz and v.get_parent() != _camada(i):
			v.reparent(_camada(i), false)
		v.altura = _altura(i)
		if refaz:
			v.monta(i.duplicate(), _mat)
		else:
			v.item = i.duplicate()
			v.poe_no_lugar()
		v.modulate = Color.WHITE
		v.redesenha()
		if anima and (refaz or moveu):
			v.pula(0.8)
	for id: int in _vistas.keys():
		if not vivos.has(id):
			_vistas[id].queue_free()
			_vistas.erase(id)
	# ordem dos tapetes = ordem em que foram postos
	var k := 0
	for i in planta.itens:
		if planta.e_tapete(i):
			_camada_tapete.move_child(_vistas[i.id], k)
			k += 1
	if selecionado >= 0 and not vivos.has(selecionado):
		seleciona(-1)
	_refaz_malha()
	_sombras.queue_redraw()
	_grade.queue_redraw()
	for b in bonecos:
		b.confere_chao()


func _camada(i: Dictionary) -> Node2D:
	return _camada_parede if planta.e_parede(i) else (_camada_tapete if planta.e_tapete(i) else _palco)


func _altura(i: Dictionary) -> float:
	if i.em < 0:
		return 0.0
	var pai := planta.pega(i.em)
	return float(Dados.tipo(pai.t).sup) if not pai.is_empty() else 0.0


func aplicou() -> void:
	sincroniza()
	mudou.emit()


# ---------------------------------------------------------------- moradores
func refaz_bonecos() -> void:
	for b in bonecos:
		b.queue_free()
	bonecos.clear()
	for f in fichas:
		_nasce(f)


func _nasce(f: Dictionary) -> Boneco:
	var b := Boneco.new()
	b.prepara(f, self, _mat_boneco)
	_palco.add_child(b)
	bonecos.append(b)
	b.pos = casa_livre(b)
	return b


func novo_morador(f: Dictionary) -> int:
	fichas.append(_com_id(BonecoArte.arruma(f)))
	var b := _nasce(fichas[-1])
	b.pos = casa_perto(Vector2(planta.n, planta.n) * 0.62)
	b.aperta(2.0)
	b.chama()
	mudou.emit()
	return fichas.size() - 1


func tira_morador(k: int) -> void:
	fichas.remove_at(k)
	bonecos[k].queue_free()
	bonecos.remove_at(k)
	mudou.emit()


func veste(k: int, f: Dictionary) -> void:
	var antes := fichas[k]
	fichas[k] = BonecoArte.arruma(f)
	fichas[k].id = antes.id
	var t := Time.get_ticks_msec()
	if com_loja and t - _ultimo_visual > 900 and fichas[k].keys().any(func(c: String) -> bool: return c != "nome" and fichas[k][c] != antes[c]):
		_ultimo_visual = t
		Missoes.conta("visual", 1, antes.id)
	bonecos[k].veste(fichas[k])
	bonecos[k].aperta(0.5)
	mudou.emit()


func _refaz_malha() -> void:
	_malha.region = Rect2i(0, 0, planta.n, planta.n)
	_malha.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_malha.update()
	for c: Vector2i in planta.ocupadas():
		if _malha.is_in_boundsv(c):
			_malha.set_point_solid(c)


func livre(c: Vector2i) -> bool:
	return _malha.is_in_boundsv(c) and not _malha.is_point_solid(c)


func casa_livre(quem: Boneco) -> Vector2:
	for _k in 40:
		var c := Vector2i(randi_range(1, planta.n - 2), randi_range(1, planta.n - 2))
		if livre(c) and not _alguem(c, quem):
			return Vector2(c) + Vector2(0.5, 0.5)
	return casa_perto(Vector2(planta.n, planta.n) / 2.0)


func _alguem(c: Vector2i, quem: Boneco) -> bool:
	for b in bonecos:
		if b != quem and Vector2(c).distance_to(b.pos) < 1.4:
			return true
	return false


func casa_perto(p: Vector2) -> Vector2:
	var melhor := INF
	var r := p
	for x in planta.n:
		for y in planta.n:
			var c := Vector2(x + 0.5, y + 0.5)
			var d := c.distance_squared_to(p)
			if d < melhor and livre(Vector2i(x, y)):
				melhor = d
				r = c
	return r


func caminho(de: Vector2, para: Vector2) -> PackedVector2Array:
	var a := Vector2i(de.floor())
	var b := Vector2i(para.floor())
	var r := PackedVector2Array()
	if not livre(a) or not livre(b):
		return r
	var pts := _malha.get_id_path(a, b)
	if pts.size() < 2:
		return r
	for k in range(1, pts.size()):
		r.append(Vector2(pts[k]) + Vector2(0.5, 0.5))
	r[r.size() - 1] = para
	return r


## casa livre encostada no móvel, com caminho até ela. (-1,-1) se não houver
func beirada(id: int, de: Vector2, perto: Vector2) -> Vector2:
	var i := planta.pega(id)
	if i.is_empty():
		return Vector2(-1, -1)
	var a := planta.area(i).grow(1)
	var melhor := INF
	var r := Vector2(-1, -1)
	for x in range(a.position.x, a.end.x):
		for y in range(a.position.y, a.end.y):
			var c := Vector2i(x, y)
			if not livre(c):
				continue
			var p := Vector2(c) + Vector2(0.5, 0.5)
			var d := p.distance_to(perto) * 2.0 + p.distance_to(de) * 0.4
			if d < melhor and (Vector2i(de.floor()) == c or not livre(Vector2i(de.floor())) or not _malha.get_id_path(Vector2i(de.floor()), c).is_empty()):
				melhor = d
				r = p
	return r


func usos_livres(quem: Boneco) -> Array:
	var r := []
	for u in planta.usos():
		var tem := false
		for b in bonecos:
			if b != quem and not b.uso.is_empty() and b.uso.id == u.id and b.uso.k == u.k:
				tem = true
		if not tem:
			r.append(u)
	return r


func uso_vale(u: Dictionary, quem: Boneco) -> bool:
	if u.is_empty():
		return false
	if not mao.is_empty() and mao.id == u.id:
		return false
	for x: Dictionary in usos_livres(quem):
		if x.id == u.id and x.k == u.k and (x.pos as Vector2).is_equal_approx(u.pos) and x.olha == u.olha:
			return true
	return false


# ---------------------------------------------------------------- luz e hora
func hora_agora() -> float:
	if hora >= 0:
		return hora
	var t := Time.get_time_dict_from_system()
	return t.hour + t.minute / 60.0


func de_noite() -> bool:
	var h := hora_agora()
	return h < 6 or h > 20


func _atualiza_ambiente() -> void:
	var h := hora_agora()
	var a: Array = HORAS[0]
	var b: Array = HORAS[-1]
	for k in HORAS.size() - 1:
		if h >= HORAS[k][0] and h <= HORAS[k + 1][0]:
			a = HORAS[k]
			b = HORAS[k + 1]
			break
	var t := inverse_lerp(a[0], b[0], h)
	var c := func(i: int) -> Color: return Color.html(a[i]).lerp(Color.html(b[i]), t)
	amb = {"luz": c.call(1), "topo": c.call(2), "meio": c.call(3), "base": c.call(4), "nuvem": c.call(5), "estrelas": lerpf(a[6], b[6], t), "hora": h}
	var fecha := clima in ["chuva", "neve"]
	if fecha:
		for k in ["topo", "meio", "base", "nuvem"]:
			var cinza: float = (amb[k] as Color).get_luminance()
			amb[k] = (amb[k] as Color).lerp(Color(cinza * 0.86, cinza * 0.92, cinza * 1.05), 0.62)
		amb.luz = (amb.luz as Color).lerp(Color(0.7, 0.75, 0.86) * (amb.luz as Color).get_luminance(), 0.35)
		amb.estrelas *= 0.15
	_mat.set_shader_parameter("ceu_topo", amb.topo)
	_mat.set_shader_parameter("ceu_base", (amb.base as Color).lerp(amb.meio, 0.35))
	_mat.set_shader_parameter("estrelas", amb.estrelas)
	_mat.set_shader_parameter("clima", CLIMAS.find(clima))
	if _ceu:
		var m: ShaderMaterial = _ceu.material
		for k in ["topo", "meio", "base", "nuvem"]:
			m.set_shader_parameter(k, amb[k])
		m.set_shader_parameter("estrelas", amb.estrelas)
		m.set_shader_parameter("nuvens", 0.85 if fecha else 0.55)
		var noite: bool = h < 5.8 or h > 18.8
		m.set_shader_parameter("lua", 1.0 if noite else 0.0)
		m.set_shader_parameter("astro", Color("f6f0d8") if noite else Color("ffe9a8").lerp(Color("ffb070"), clampf((h - 15.0) / 3.0, 0, 1)))
		var arco := fposmod((h - 18.5) / 11.5 if h >= 18.5 else ((h + 5.5) / 11.5 if h < 6 else (h - 6.0) / 12.5), 1.0)
		m.set_shader_parameter("astro_em", Vector2(0.1 + 0.8 * arco, 0.62 - 0.46 * sin(arco * PI)) if not fecha else Vector2(2, 2))
	_poe_clima()


func _poe_clima() -> void:
	if _clima_fundo == null:
		return
	var k := CLIMAS.find(clima)
	for r: ColorRect in [_clima_fundo, _clima_frente]:
		(r.material as ShaderMaterial).set_shader_parameter("tipo", k)
	_clima_fundo.visible = k > 0 and not so_sala
	# dentro de casa não chove: na frente da sala só cai alguma coisa no jardim
	_clima_frente.visible = k > 0 and not so_sala and planta.parede == "nenhuma"


func muda_hora(h: float) -> void:
	hora = h
	_atualiza_ambiente()
	mudou.emit()


func muda_clima(c: String) -> void:
	if com_loja and c != clima:
		Missoes.viu_clima(c)
	clima = c
	_atualiza_ambiente()
	mudou.emit()


func _lista_luzes() -> Array:
	var r := []
	for id: int in _vistas:
		var v: Movel = _vistas[id]
		if not v.visible or (planta.parede == "nenhuma" and planta.e_parede(v.item)):
			continue
		var l: Variant = v.luz()
		if l != null:
			l["id"] = id
			r.append(l)
	if not mao.is_empty():
		var l: Variant = mao.vista.luz()
		if l != null:
			l["id"] = 0
			r.append(l)
	return r


func _escuro() -> float:
	return clampf(1.0 - (amb.luz as Color).get_luminance(), 0, 1)


func _tremor(l: Dictionary) -> float:
	var t := Time.get_ticks_msec() / 1000.0
	if l.fogo:
		return 0.9 + 0.1 * sin(t * 9.0 + l.id) * sin(t * 5.3 + l.id * 2.0) + 0.05 * sin(t * 17.0)
	if l.tela:
		return 0.85 + 0.15 * sin(floor(t * 3.0) * 2.4 + l.id)
	return 1.0


func _desenha_luzes() -> void:
	# tudo guardado dividido por 1.6, para a luz poder passar do branco
	var k := 1.0 / 1.6
	var base: Color = amb.luz
	if teto.on:
		var c := Color.html(teto.cor)
		var f: float = teto.forca * smoothstep(0.06, 0.6, _escuro())
		base = Color(base.r + c.r * f, base.g + c.g * f, base.b + c.b * f)
	_luzes.draw_rect(Rect2(-4000, -4000, 8000, 8000), Color(base.r * k, base.g * k, base.b * k))
	var esc := _escuro()
	# claridade que entra pelas janelas e cai no chão
	if planta.parede != "nenhuma":
		var sol: Color = (amb.meio as Color).lerp(Color("fff0c8"), 0.6) if esc < 0.5 else Color("8fa4ff")
		var fs := (0.17 if esc < 0.5 else 0.13) * (0.4 if clima in ["chuva", "neve"] else 1.0) * k
		for i in planta.itens:
			if Dados.tipo(i.t).has("janela"):
				var w := float(Dados.tipo(i.t).w)
				var a := float(i.u) + 0.4
				var b := float(i.u) + w - 0.4
				var pts := [Vector2(a + 0.8, 1.5), Vector2(b + 0.8, 1.5), Vector2(b + 3.2, 7.0), Vector2(a + 3.2, 7.0)]
				var pol := PackedVector2Array()
				for q: Vector2 in pts:
					q = q if i.p == 0 else Vector2(q.y, q.x)
					pol.append(Dados.iso(minf(q.x, planta.n), minf(q.y, planta.n)))
				_luzes.draw_colored_polygon(pol, Color(sol.r * fs, sol.g * fs, sol.b * fs))
	var forte := lerpf(0.08, 0.92, smoothstep(0.1, 0.6, esc)) * k
	for l: Dictionary in _lista_luzes():
		var r: float = l.raio
		var f := forte * _tremor(l) * 1.15
		_luzes.draw_texture_rect(_bola, Rect2(l.em - Vector2(r, r * 0.8), Vector2(r * 2, r * 1.6)), false, Color(l.cor.r * f, l.cor.g * f, l.cor.b * f))


func _desenha_halo() -> void:
	var f := 0.24 * clampf(_escuro() * 1.5 - 0.1, 0, 1)
	if f <= 0:
		return
	for l: Dictionary in _lista_luzes():
		var r: float = l.raio * 0.42
		var q: float = f * _tremor(l)
		_halo.draw_texture_rect(_bola_halo, Rect2(l.em - Vector2(r, r), Vector2(r, r) * 2), false, Color(l.cor.r, l.cor.g, l.cor.b, q))


# ---------------------------------------------------------------- sombras e quadriculado
func _desenha_sombras() -> void:
	for i in planta.itens:
		if i.em == -1 and (mao.is_empty() or mao.id != i.id):
			_uma_sombra(i, Dados.iso(i.get("x", 0), i.get("y", 0)))
	if not mao.is_empty() and mao.ok:
		if not planta.e_parede(mao.item) and planta.apoio(mao.item, mao.id) == -1:
			_uma_sombra(mao.item, Dados.iso(mao.item.x, mao.item.y))


func _uma_sombra(i: Dictionary, onde: Vector2) -> void:
	if planta.e_parede(i) or planta.e_tapete(i):
		return
	var s: Array = Dados.lado(i.t, i.r).sombra
	_sombras.draw_texture_rect_region(Dados.tex_moveis, Rect2(onde + Vector2(s[4], s[5]), Vector2(s[2], s[3])), Rect2(s[0], s[1], s[2], s[3]))


func _losango(a: Rect2, cor: Color) -> void:
	_grade.draw_colored_polygon(PackedVector2Array([Dados.iso(a.position.x, a.position.y), Dados.iso(a.end.x, a.position.y), Dados.iso(a.end.x, a.end.y), Dados.iso(a.position.x, a.end.y)]), cor)


func _contorno(a: Rect2, cor: Color) -> void:
	_grade.draw_polyline(PackedVector2Array([Dados.iso(a.position.x, a.position.y), Dados.iso(a.end.x, a.position.y), Dados.iso(a.end.x, a.end.y), Dados.iso(a.position.x, a.end.y), Dados.iso(a.position.x, a.position.y)]), cor, 1.0)


func _face(p: int, u0: float, v0: float, u1: float, v1: float) -> PackedVector2Array:
	var r := PackedVector2Array()
	for q: Vector2 in [Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)]:
		r.append((Dados.iso(q.x, 0) if p == 0 else Dados.iso(0, q.x)) - Vector2(0, q.y))
	return r


func _desenha_grade() -> void:
	if not mao.is_empty():
		var cor := Color(0.5, 1.0, 0.7, 0.42) if mao.ok else Color(1.0, 0.35, 0.35, 0.45)
		var i: Dictionary = mao.item
		if planta.e_parede(i):
			var a := planta.area_parede(i)
			_grade.draw_colored_polygon(_face(i.p, a.position.x / 8.0, a.position.y, a.end.x / 8.0, a.end.y), cor)
			return
		var fio := Color(1, 1, 1, 0.13)
		for k in range(0, planta.n + 1):
			_grade.draw_line(Dados.iso(k, 0), Dados.iso(k, planta.n), fio, 1.0)
			_grade.draw_line(Dados.iso(0, k), Dados.iso(planta.n, k), fio, 1.0)
		if planta.apoio(i, mao.id) == -1:
			_losango(Rect2(planta.area(i)), cor)
	elif selecionado >= 0:
		var i := planta.pega(selecionado)
		if not i.is_empty() and not planta.e_parede(i) and i.em == -1:
			_losango(Rect2(planta.area(i)), Color(1, 0.8, 0.45, 0.28))
			_contorno(Rect2(planta.area(i)), Color(1, 0.8, 0.45, 0.9))


# ---------------------------------------------------------------- câmera
func _process(dt: float) -> void:
	var vis := get_viewport_rect().size
	var fator := get_viewport().get_screen_transform().get_scale().x     # pixels da tela por unidade
	var alvo := float(_zoom_atual(vis, fator)) / fator
	_esc = lerpf(_esc, alvo, 1.0 - exp(-dt * 14.0))
	if absf(_esc - alvo) < 0.004:
		_esc = alvo
	scale = Vector2(_esc, _esc)
	var alt_sala := altura_sala()
	var util := Rect2(margens.position, vis - margens.position - margens.size)
	var c := util.get_center() + _desl
	c.y += (-alt_sala / 2.0 + _topo()) * _esc
	position = position.lerp(c, 1.0 - exp(-dt * 14.0)) if position != Vector2.ZERO else c
	if position.distance_to(c) < 0.5:
		position = (c * fator).round() / fator
	# a câmera da luz é a mesma da sala
	var t := Vector2i((vis / (_esc * 2.0)).ceil()).clamp(Vector2i(64, 36), Vector2i(960, 540))
	if _vp_luz.size != t:
		_vp_luz.size = t
	_vp_luz.canvas_transform = Transform2D(0, Vector2(t) / vis, 0, Vector2.ZERO) * transform
	_luzes.queue_redraw()
	_halo.queue_redraw()
	if _ceu:
		var px := maxf(_esc * fator, 1.0)
		for r: ColorRect in [_ceu, _clima_fundo, _clima_frente]:
			var m: ShaderMaterial = r.material
			m.set_shader_parameter("tela", vis * fator)
			m.set_shader_parameter("px", px)
	_borda_ok -= dt
	if _borda_ok < 0:
		_borda_ok = 20.0
		_atualiza_ambiente()
	if _movendo_boneco:
		var antes := _movendo_boneco.pos
		var lim := planta.n - 0.4
		var q := Dados.chao(_alvo_boneco + Vector2(0, 26))
		q = q.clamp(Vector2(0.4, 0.4), Vector2(lim, lim))
		var n := antes.lerp(q, 1.0 - exp(-dt * 26.0))
		_vel_mao = _vel_mao.lerp((n - antes) / maxf(dt, 0.001), 1.0 - exp(-dt * 14.0))
		_movendo_boneco.leva(n, dt)


## quanto a sala sobe acima do canto do fundo: parede ou, no jardim, as árvores
func _topo() -> float:
	return (float(Dados.casca.alt) if planta.parede != "nenhuma" else 82.0) + 6.0


func altura_sala() -> float:
	return planta.n * 8.0 + _topo() + 10.0


func _zoom_atual(vis: Vector2, fator: float) -> int:
	if zoom > 0:
		return zoom
	var util := vis - margens.position - margens.size
	var z := minf(util.x * fator / (planta.n * 16.0 + 14.0), util.y * fator / altura_sala())
	return clampi(int(floor(z * 1.07)), 1, 7)      # aceita encostar um tiquinho nas barras para a sala ficar maior


func aproxima(d: int) -> void:
	zoom = clampi(_zoom_atual(get_viewport_rect().size, get_viewport().get_screen_transform().get_scale().x) + d, 1, 8)


func centraliza() -> void:
	zoom = 0
	_desl = Vector2.ZERO


func arte(p: Vector2) -> Vector2:
	return (p - position) / _esc


# ---------------------------------------------------------------- achar o que está embaixo do mouse
func movel_em(p: Vector2) -> int:
	var melhor := -1
	var prof := -INF
	for i in planta.itens:
		var par := planta.e_parede(i)
		if par and planta.parede == "nenhuma":
			continue
		var o: Vector2 = _vistas[i.id].position
		var h := _altura(i)
		var d := Dados.toca(i.t, i.p if par else i.r, p - o + Vector2(0, h))
		if d < 0:
			continue
		var k := d + h * 0.02
		if par:
			k = -500.0
		elif planta.e_tapete(i):
			k = -300.0 + planta.itens.find(i)
		else:
			k += i.x + i.y
		if k > prof:
			prof = k
			melhor = i.id
	return melhor


func boneco_em(p: Vector2) -> Boneco:
	var r: Boneco = null
	for b in bonecos:
		if b.toca(p) and (r == null or b.position.y > r.position.y):
			r = b
	return r


# ---------------------------------------------------------------- carregar móveis
func pega_novo(t: String, cor := "", da_caixa := false) -> void:
	larga(false)
	seleciona(-1)
	var i := planta.novo(t, cor)
	_comeca_mao(i, -1)
	mao["desloc"] = null
	mao["caixa"] = da_caixa
	move_mao(arte(get_global_mouse_position()))


func pega_item(id: int, p: Vector2) -> void:
	var i := planta.pega(id)
	if i.is_empty():
		return
	seleciona(-1)
	_comeca_mao(i.duplicate(), id)
	if planta.e_parede(i):
		var q := Dados.parede(p)
		mao["desloc"] = Vector2(q.y - i.u, q.z - i.v) if int(q.x) == int(i.p) else null
	else:
		mao["desloc"] = Dados.chao(p + Vector2(0, _altura(i))) - Vector2(i.x, i.y)
	move_mao(p)


func _comeca_mao(i: Dictionary, id: int) -> void:
	var v: Movel
	var fs := []
	if id >= 0:
		v = _vistas[id]
		for f in planta.filhos(id):
			fs.append(f.id)
	else:
		v = Movel.new()
		_camada(i).add_child(v)
		v.monta(i.duplicate(), _mat)
	mao = {"item": i, "id": id, "vista": v, "filhos": fs, "ok": false, "desloc": null}
	v.ergue(5.0)
	v.pula(0.5)
	Som.faz("pegar")
	pegou_solto.emit(true)
	_sombras.queue_redraw()


func move_mao(p: Vector2) -> void:
	if mao.is_empty():
		return
	var i: Dictionary = mao.item
	if planta.e_parede(i):
		var q := Dados.parede(p)
		var t := Dados.tipo(i.t)
		var d: Vector2 = mao.desloc if mao.desloc != null else Vector2(float(t.w) / 2.0, float(t.h) / 2.0)
		i.p = int(q.x)
		i.u = clampi(roundi(q.y - d.x), 0, planta.n - int(t.w))
		i.v = 0 if t.has("rodape") else clampi(roundi((q.z - d.y) / 2.0) * 2, 0, int(Dados.casca.alt) - 3 - int(t.h))
	else:
		var s := Dados.tamanho(i.t, i.r)
		var d: Vector2 = mao.desloc if mao.desloc != null else Vector2(s) / 2.0
		var c := Dados.chao(p) - d
		if Dados.tipo(i.t).has("mini"):
			# procura um tampo de móvel embaixo do mouse, do mais perto de quem olha para o mais longe
			var prof := -INF
			for o in planta.itens:
				if o.id == mao.id or o.em != -1 or not Dados.tipo(o.t).has("sup") or planta.e_parede(o):
					continue
				var c2 := Dados.chao(p + Vector2(0, float(Dados.tipo(o.t).sup)))
				var a := planta.area(o)
				if Rect2(a).has_point(c2) and a.get_center().x + a.get_center().y > prof and a.size.x >= s.x and a.size.y >= s.y:
					prof = a.get_center().x + a.get_center().y
					c = (c2 - Vector2(s) / 2.0).clamp(Vector2(a.position), Vector2(a.end - s))
		i.x = clampi(roundi(c.x), 0, planta.n - s.x)
		i.y = clampi(roundi(c.y), 0, planta.n - s.y)
	_mostra_mao()


func _mostra_mao() -> void:
	var i: Dictionary = mao.item
	mao.ok = planta.cabe(i, mao.id)
	var v: Movel = mao.vista
	if v.item.get("r") != i.get("r") or v.item.get("p") != i.get("p"):
		v.monta(i.duplicate(), _mat)
	v.item = i.duplicate()
	if not planta.e_parede(i):
		var em := planta.apoio(i, mao.id)
		v.altura = float(Dados.tipo(planta.pega(em).t).sup) if em >= 0 else 0.0
	v.poe_no_lugar()
	v.modulate = Color(1, 1, 1, 0.92) if mao.ok else Color(1.0, 0.55, 0.55, 0.8)
	v.redesenha()
	if mao.id >= 0:
		var de := planta.pega(mao.id)
		for fid: int in mao.filhos:
			var f := planta.acompanha(de, i, planta.pega(fid))
			var fv: Movel = _vistas[fid]
			if fv.item.r != f.r:
				fv.monta(f, _mat)
			fv.item = f
			fv.poe_no_lugar()
			fv.erguido = v.erguido
			fv.alvo_erguido = v.alvo_erguido
			fv.modulate = v.modulate
			fv.redesenha()
	_sombras.queue_redraw()
	_grade.queue_redraw()


func gira_mao() -> void:
	if mao.is_empty():
		return
	Som.faz("girar")
	if planta.e_parede(mao.item):
		return
	mao.item = planta.girado(mao.item)
	mao.desloc = null if mao.id < 0 else Vector2(Dados.tamanho(mao.item.t, mao.item.r)) / 2.0
	move_mao(arte(get_global_mouse_position()))


## solta o que está na mão. vale = tentar colocar; senão devolve
func larga(vale := true) -> bool:
	if mao.is_empty():
		return false
	var m := mao
	var novo_id := -1
	if vale and not m.ok:
		Som.faz("nao")
		if m.id < 0:
			return false                  # peça nova continua na mão até achar lugar
		recado.emit("Ali não cabe. Voltei para o lugar de antes.")
		vale = false
	var da_caixa: bool = m.get("caixa", false)
	if vale and m.id < 0 and com_loja:
		da_caixa = planta.tem_na_caixa(m.item.t)
		var nao := "" if da_caixa else Acervo.impede("movel:" + m.item.t)
		if nao != "":
			Som.faz("nao")
			recado.emit("%s: %s" % [Dados.tipo(m.item.t).nome, nao])
			vale = false
	mao = {}
	if vale:
		if m.id >= 0:
			planta.move(m.id, m.item)
			novo_id = m.id
		else:
			novo_id = planta.poe(m.item)
			if novo_id < 0:
				recado.emit("A casinha chegou no limite de %d peças." % Planta.MAX_ITENS)
			elif com_loja:
				_pagou(m.item.t, m.item.c, da_caixa, novo_id)
			elif da_caixa:
				planta.tira_da_caixa(m.item.t, m.item.c)
	if m.id < 0:
		m.vista.queue_free()
	else:
		m.vista.ergue(0)
		for fid: int in m.filhos:
			_vistas[fid].ergue(0)
	sincroniza(false)
	if novo_id >= 0:
		_vistas[novo_id].pula(1.2)
		Som.faz("colocar")
		seleciona(novo_id)
		mudou.emit()
	elif m.id >= 0:
		_vistas[m.id].pula(0.6)
		seleciona(m.id)
	pegou_solto.emit(false)
	return true


## a peça nova já está na sala: sai da caixa ou é paga agora
func _pagou(t: String, c: String, da_caixa: bool, id: int) -> void:
	if da_caixa:
		planta.tira_tipo(t, c)
	else:
		var p := Acervo.preco("movel:" + t)
		Acervo.compra("movel:" + t)
		_flutua_do_item.call_deferred("−%d" % p, id, Tema.PESSEGO)
	Missoes.conta("postos", 1, "", t)


func _flutua_do_item(texto: String, id: int, cor: Color) -> void:
	var r := caixa_na_tela(id)
	if r.size != Vector2.ZERO:
		flutua.emit(texto, Vector2(r.get_center().x, r.position.y), cor)


func guarda(id: int) -> void:
	if not mao.is_empty() and mao.id == id:
		larga(false)
	if id >= 0 and planta.guarda(id):
		Som.faz("guardar")
		seleciona(-1)
		aplicou()


func joga_fora_mao() -> void:
	## tecla de guardar com algo na mão
	if mao.is_empty():
		return
	var id: int = mao.id
	larga(false)
	if id >= 0:
		guarda(id)


# ---------------------------------------------------------------- pedidos dos painéis
func volta(frente := false) -> bool:
	larga(false)
	var ok := planta.refaz() if frente else planta.desfaz()
	Som.faz("girar" if ok else "nao")
	if ok:
		acerta()
		refaz_casca()
		_poe_clima()
		aplicou()
		seleciona(selecionado)
	return ok


func gira_item(id: int) -> void:
	if id < 0:
		return
	if planta.gira(id):
		Som.faz("girar")
		aplicou()
		seleciona(id)
	else:
		Som.faz("nao")
		recado.emit("Não tem espaço para girar aqui.")


func pinta_item(id: int, cor: String) -> void:
	if planta.pega(id).get("c", cor) == cor:
		return
	var agora := Time.get_ticks_msec()
	planta.pinta(id, cor)
	if agora - _ultima_cor < 400:
		planta.esquece_ultimo()
	elif com_loja:
		Missoes.conta("pintou", 1, "", planta.pega(id).t)
	_ultima_cor = agora
	sincroniza(false)
	mudou.emit()


func duplica_item(id: int) -> void:
	if id < 0:
		return
	var i := planta.pega(id).duplicate()
	if i.is_empty():
		return
	var da_caixa := com_loja and planta.tem_na_caixa(i.t)
	var nao := Acervo.impede("movel:" + i.t) if com_loja and not da_caixa else ""
	if nao != "":
		Som.faz("nao")
		recado.emit("%s: %s" % [Dados.tipo(i.t).nome, nao])
		return
	var novo := planta.duplica(id)
	if novo < 0:
		Som.faz("nao")
		recado.emit("Não achei lugar para mais um.")
		return
	if com_loja:
		_pagou(i.t, i.c, da_caixa, novo)
	Som.faz("colocar")
	aplicou()
	seleciona(novo)


## arrastar a cor livre manda dezenas de cores por segundo: só a primeira entra no desfazer
func troca_casca(campo: String, valor: String, cor := "", so_cor := false) -> void:
	var agora := Time.get_ticks_msec()
	planta.muda_casca(campo, valor, cor)
	if so_cor and agora - _ultima_cor < 400:
		planta.esquece_ultimo()
	_ultima_cor = agora
	refaz_casca()
	_poe_clima()
	aplicou()


func troca_tamanho(t: String) -> int:
	larga(false)
	var foi := planta.muda_tamanho(t)
	refaz_casca()
	aplicou()
	centraliza()
	return foi


## só mostra como ficaria. refaz_casca() volta ao que é de verdade
func prova_casca(campo: String, valor: String, cor: String) -> void:
	var de := [planta.get(campo), planta.get("cor_" + campo)]
	planta.set(campo, valor)
	planta.set("cor_" + campo, cor)
	refaz_casca()
	planta.set(campo, de[0])
	planta.set("cor_" + campo, de[1])


## com a loja, usa só o que a pessoa tem; o que sobrar da sala antiga vai para a caixa
func troca_modelo(m: Dictionary) -> void:
	larga(false)
	seleciona(-1)
	Som.faz("pronto")
	var s := Modelos.sala(m)
	if com_loja:
		var fora := nos_outros()
		var usei := {}
		s.itens = s.itens.filter(func(i: Dictionary) -> bool:
			usei[i.t] = int(usei.get(i.t, 0)) + 1
			return usei[i.t] <= Acervo.quantos(i.t) - int(fora.get(i.t, 0)))
		for x: String in ["piso", "parede"]:
			if not Acervo.tem(x + ":" + s[x]):
				s[x] = planta.get(x)
				s["cor_" + x] = planta.get("cor_" + x)
	planta.troca_tudo(s)
	acerta()
	teto = {"on": true, "cor": m.teto[0], "forca": m.teto[1]}
	refaz_casca()
	muda_clima(m.get("clima", clima if clima != "vagalumes" else "limpo"))
	aplicou()
	centraliza()


func esvazia() -> void:
	larga(false)
	Som.faz("guardar")
	planta.esvazia()
	aplicou()


func limpa_caixa() -> void:
	Som.faz("guardar")
	planta.limpa_caixa()
	mudou.emit()


func seleciona(id: int) -> void:
	selecionado = id
	_grade.queue_redraw()
	selecionou.emit(id)


## retângulo na tela do item escolhido, para a barrinha ficar perto dele
func caixa_na_tela(id: int) -> Rect2:
	var i := planta.pega(id)
	if i.is_empty() or not _vistas.has(id):
		return Rect2()
	var c := Dados.caixa(i.t, i.p if planta.e_parede(i) else i.r)
	c.position += _vistas[id].position - Vector2(0, _altura(i))
	return Rect2(position + c.position * _esc, c.size * _esc)


func acende(id: int) -> void:
	var i := planta.pega(id)
	if i.is_empty() or not Dados.tipo(i.t).has("liga"):
		return
	i.on = not i.on
	Som.faz("luz")
	_vistas[id].item = i.duplicate()
	_vistas[id].redesenha()
	_vistas[id].pula(0.35)
	if com_loja:
		Missoes.conta("acendeu")
	mudou.emit()


# ---------------------------------------------------------------- mouse e teclado
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		_mexe(e)
	elif e is InputEventMouseButton:
		_botao(e)


func _mexe(e: InputEventMouseMotion) -> void:
	var p := arte(e.position)
	if e.button_mask & (MOUSE_BUTTON_MASK_MIDDLE | MOUSE_BUTTON_MASK_RIGHT) and mao.is_empty() and not so_sala:
		_desl = (_desl + e.relative).clamp(Vector2(-900, -700), Vector2(900, 700))
		position += e.relative
		return
	if not mao.is_empty():
		move_mao(p)
		return
	if _movendo_boneco:
		_alvo_boneco = p
		return
	if not _apertou.is_empty() and (e.position - _apertou.tela).length() > 5:
		if _apertou.boneco != null:
			_movendo_boneco = _apertou.boneco
			_movendo_boneco.pega()
			_alvo_boneco = p
			_vel_mao = Vector2.ZERO
			pegou_solto.emit(true)
		elif decorando and _apertou.id >= 0:
			pega_item(_apertou.id, _apertou.p)
			mao["arrasta"] = true
			move_mao(p)
		_apertou = {}
		return
	_realca(p)


func _realca(p: Vector2) -> void:
	var b := boneco_em(p) if not decorando else null
	var id := movel_em(p) if b == null else -1
	if not decorando and id >= 0 and not Dados.tipo(planta.pega(id).t).has("liga"):
		id = -1
	if id != _passa:
		if _vistas.has(_passa):
			_vistas[_passa].modulate = Color.WHITE
		_passa = id
		if id >= 0:
			_vistas[id].modulate = Color(1.18, 1.16, 1.1)
	if b != _passa_boneco:
		if is_instance_valid(_passa_boneco):
			_passa_boneco.modulate = Color.WHITE
		_passa_boneco = b
		if b:
			b.modulate = Color(1.14, 1.12, 1.08)
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if id >= 0 or b else Input.CURSOR_ARROW)


func _botao(e: InputEventMouseButton) -> void:
	var p := arte(e.position)
	if e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			if not mao.is_empty():
				if not mao.get("arrasta", false):
					larga(true)
				return
			_apertou = {"tela": e.position, "p": p, "boneco": boneco_em(p) if not decorando else null, "id": -1}
			if _apertou.boneco == null:
				_apertou.id = movel_em(p)
				if so_sala and (_apertou.id < 0 or not Dados.tipo(planta.pega(_apertou.id).t).has("liga")):
					_apertou = {}
					arrasta_janela.emit()
			return
		if _movendo_boneco:
			_movendo_boneco.solta(_vel_mao.limit_length(26.0))
			if com_loja and _vel_mao.length() > 5.0:
				Missoes.conta("voou", 1, fichas[bonecos.find(_movendo_boneco)].id)
			_movendo_boneco = null
			pegou_solto.emit(false)
			return
		if not mao.is_empty():
			if mao.get("arrasta", false):
				larga(true)
			return
		if _apertou.is_empty():
			return
		var a := _apertou
		_apertou = {}
		if a.boneco != null and is_instance_valid(a.boneco):
			a.boneco.chama()
			_oi(a.boneco)
		elif decorando:
			if a.id != selecionado and a.id >= 0:
				Som.faz("clique")
				_vistas[a.id].pula(0.5)
			seleciona(a.id)
		elif a.id >= 0:
			acende(a.id)
	elif e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:
		gira_mao()
	elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var d := 1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1
		if not mao.is_empty():
			gira_mao()
		elif not so_sala:
			aproxima(d)


## o mouse saiu da janela ou o modo mudou no meio de um arrasto
func solta_tudo() -> void:
	_apertou = {}
	if _movendo_boneco:
		_movendo_boneco.solta(Vector2.ZERO)
		_movendo_boneco = null
	larga(false)
	_realca(Vector2(-9999, -9999))


## contorno da sala na tela, para a área de trabalho saber onde o clique vale
func contorno() -> PackedVector2Array:
	var n := float(planta.n)
	var topo := float(Dados.casca.alt) + 4.0 if planta.parede != "nenhuma" else 82.0
	var f := 8.0
	var pts := [Dados.iso(0, 0, topo) - Vector2(0, 8), Dados.iso(n, 0, topo) + Vector2(8, -4), Dados.iso(n, 0, -f) + Vector2(8, 4), Dados.iso(n, n, -f) + Vector2(0, 6), Dados.iso(0, n, -f) + Vector2(-8, 4), Dados.iso(0, n, topo) + Vector2(-8, -4)]
	var r := PackedVector2Array()
	for q: Vector2 in pts:
		r.append(position + q * _esc)
	return r
