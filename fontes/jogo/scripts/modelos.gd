class_name Modelos
extends RefCounted
## Casinhas prontas para começar. Cada peça: [tipo, x, y, giro, cor] ou, na parede, [tipo, lado, passo, altura, cor].

const LISTA := [
	{
		"id": "aconchego", "nome": "Quarto aconchegante", "hora": 18.6, "teto": ["ffd9a0", 0.3],
		"tam": "media", "piso": "tabuas", "cor_piso": "c98f5e", "parede": "meia", "cor_parede": "5f8f8a",
		"itens": [
			["tapete_redondo", 4, 8, 0, "e08a6a"], ["tapete_listrado", 12, 7, 0, "6f8fc0"],
			["estante", 0, 0, 0, ""], ["mesa_pc", 5, 0, 0, "caa07a"], ["criado_mudo", 11, 0, 0, "c98f5e"], ["cama_casal", 13, 0, 0, "e58aa0"], ["criado_mudo", 18, 0, 0, "c98f5e"],
			["costela", 0, 4, 0, "f0ead8"], ["sofa", 0, 7, 1, "5fa8a0"], ["vitrola", 0, 13, 1, "d0604f"], ["caixa_som", 0, 16, 1, "5b4a72"], ["mesa_centro", 5, 8, 1, "d9a066"], ["pufe", 9, 10, 0, "f0b04f"],
			["gato", 7, 15, 0, "e79a4e"], ["mesa_redonda", 13, 12, 0, "f0e0c4"], ["banqueta", 11, 13, 0, "f0b04f"], ["banqueta", 17, 13, 0, "f0b04f"], ["abajur_pe", 0, 18, 0, "f6d58a"], ["violao", 3, 17, 1, "e2a35a"],
			["abajur_mesa", 11, 0, 0, "ffc27a"], ["livros_mesa", 18, 0, 0, ""], ["caneca", 19, 1, 0, "6fb7e0"], ["vela", 5, 9, 0, ""], ["livros_mesa", 6, 11, 0, ""], ["flores_mesa", 15, 14, 0, "f08fae"], ["caneca", 14, 13, 0, "e0705f"],
		],
		"parede_itens": [["janela", 0, 14, 22, "f3ead8"], ["varal_luzes", 0, 12, 57, ""], ["poster_musica", 0, 6, 38, "e0705f"], ["janelao", 1, 6, 22, "f3ead8"], ["neon_nota", 1, 14, 36, "ff7ac0"], ["samambaia", 1, 1, 36, "f0ead8"]],
	},
	{
		"id": "neon", "nome": "Estúdio da madrugada", "hora": 22.5, "teto": ["8a63e0", 0.18],
		"tam": "media", "piso": "carpete", "cor_piso": "5a4a86", "parede": "lisa", "cor_parede": "3f3a78",
		"itens": [
			["tapete_quadrado", 7, 8, 0, "4b3f7a"], ["fliperama", 0, 0, 0, "7a5bd6"], ["fliperama", 3, 0, 0, "d2504a"], ["tv", 7, 0, 0, ""], ["caixa_som", 12, 0, 0, "3d3850"], ["mesa_pc", 14, 0, 0, "3d3850"],
			["sofa", 0, 6, 1, "8a63bd"], ["aquario", 0, 12, 1, ""], ["poltrona", 0, 16, 1, "4f7fd0"], ["mesa_centro", 5, 8, 1, "3d3850"], ["pufe", 8, 9, 0, "ee6fa8"], ["pufe", 10, 12, 0, "5fd0c0"],
			["piano", 13, 8, 0, "3d3850"], ["cacto", 17, 15, 0, "ee6f9a"], ["abajur_pe", 18, 6, 0, "ff9ad0"], ["notebook", 5, 9, 0, ""], ["caneca", 6, 11, 0, "f6d25c"],
		],
		"parede_itens": [["neon_coracao", 0, 8, 42, "ff5f78"], ["neon_lua", 1, 7, 40, "7fd0ff"], ["neon_nota", 0, 15, 44, "ffd45e"], ["varal_luzes", 1, 11, 52, ""], ["poster_musica", 1, 3, 26, "8a63bd"]],
	},
	{
		"id": "sertao", "nome": "Casinha do sertão", "hora": 16.8, "teto": ["ffe2b8", 0.25],
		"tam": "media", "piso": "hidraulico", "cor_piso": "4f86a8", "parede": "taipa", "cor_parede": "e0b078",
		"itens": [
			["tapete_losango", 5, 9, 0, "c0504a"], ["geladeira", 0, 0, 0, "8fd0c8"], ["fogao", 3, 0, 0, "f0ead8"], ["balcao", 6, 0, 0, "7fa6c9"], ["criado_mudo", 10, 0, 0, "8a5a3a"], ["cama", 16, 0, 0, "f0b04f"], ["comoda", 12, 0, 0, "c98f5e"],
			["cacto", 0, 4, 0, "ee6f9a"], ["rede", 0, 7, 1, "e0584f"], ["violao", 1, 15, 1, "e2a35a"], ["mesa_jantar", 7, 9, 0, "b5764a"], ["banqueta", 5, 10, 0, "e0584f"], ["banqueta", 12, 10, 0, "e0584f"], ["banqueta", 9, 13, 0, "e0584f"],
			["cacto", 17, 16, 0, "f6d25c"], ["girassol", 0, 18, 0, "f6c343"], ["gato", 14, 13, 0, "5a4a4a"],
			["filtro_barro", 10, 0, 0, ""], ["cafeteira", 9, 0, 0, "d2504a"], ["flores_mesa", 9, 10, 0, "f0b04f"], ["caneca", 8, 11, 0, "f4efe8"], ["vela", 12, 0, 0, ""], ["globo", 14, 0, 0, ""],
		],
		"parede_itens": [["bandeirinhas", 0, 6, 55, ""], ["bandeirinhas", 1, 6, 55, ""], ["janela", 1, 8, 20, "4f8f7a"], ["quadro_sertao", 0, 12, 28, "8a5a3a"], ["janela", 0, 16, 26, "4f8f7a"], ["porta", 1, 14, 0, "4f7fa0"]],
	},
	{
		"id": "jardim", "nome": "Jardim da fogueira", "hora": 19.4, "clima": "vagalumes", "teto": ["ffe2b8", 0.0],
		"tam": "grande", "piso": "grama", "cor_piso": "62b257", "parede": "nenhuma", "cor_parede": "8fb8b0",
		"itens": [
			["arvore", 0, 0, 0, "5bb05a"], ["arvore", 18, 0, 0, "f08fae"], ["arvore", 0, 17, 0, "e9b44c"], ["cerca", 5, 0, 0, "f4efe4"], ["cerca", 9, 0, 0, "f4efe4"], ["cerca", 13, 0, 0, "f4efe4"], ["cerca", 0, 5, 1, "f4efe4"], ["cerca", 0, 9, 1, "f4efe4"], ["cerca", 0, 13, 1, "f4efe4"],
			["fogueira", 10, 10, 0, ""], ["banco", 9, 6, 0, "c98f5e"], ["banco", 6, 9, 1, "c98f5e"], ["pufe", 14, 11, 0, "d96b8a"], ["pufe", 11, 15, 0, "f0b04f"], ["lago", 16, 15, 0, ""], ["poste", 5, 5, 0, ""], ["poste", 21, 8, 0, ""],
			["flores", 15, 2, 0, "f08fae"], ["flores", 3, 14, 0, "c08ad0"], ["flores", 14, 20, 0, "f6d25c"], ["arbusto", 5, 2, 0, "57a862"], ["arbusto", 2, 21, 0, "57a862"], ["pedra", 14, 17, 0, ""], ["girassol", 8, 20, 0, "f6c343"], ["girassol", 10, 21, 0, "f6c343"], ["rede", 15, 5, 0, "4f9fd0"], ["violao", 7, 14, 1, "e2a35a"],
		],
		"parede_itens": [],
	},
	{
		"id": "vazia", "nome": "Vazia", "hora": -1.0, "teto": ["ffe2b8", 0.35],
		"tam": "media", "piso": "tabuas", "cor_piso": "c98f5e", "parede": "lisa", "cor_parede": "8fb8b0", "itens": [], "parede_itens": [],
	},
]

const MORADORES := [
	{"nome": "Lia", "corpo": 0, "altura": 1, "pele": "b07045", "cabelo": "cacheado", "cor_cabelo": "3a2622", "olhos": "cilios", "cor_olhos": "5a3a2a", "boca": "sorriso", "rosto": "blush", "roupa": "macacao", "cor_roupa": "f6d25c", "cor_detalhe": "4f7fd0",
		"baixo": "jeans", "cor_baixo": "4f7fd0", "sapato": "tenis", "cor_sapato": "d2504a", "chapeu": "flor", "cor_chapeu": "f08fae"},
	{"nome": "Téo", "corpo": 1, "altura": 2, "pele": "eab98e", "cabelo": "baguncado", "cor_cabelo": "8a5230", "olhos": "redondo", "cor_olhos": "5a8f4a", "boca": "aberta", "roupa": "moletom", "cor_roupa": "5fa8a0", "cor_detalhe": "f4efe8",
		"baixo": "calca", "cor_baixo": "3d3850", "sapato": "tenis", "cor_sapato": "f4efe8", "chapeu": "fones", "cor_chapeu": "e0705f", "cor_acess": "f6d25c"},
]


static func acha(id: String) -> Dictionary:
	for m: Dictionary in LISTA:
		if m.id == id:
			return m
	return LISTA[0]


## transforma o modelo no formato do salvamento
static func sala(m: Dictionary) -> Dictionary:
	var p := Planta.new()
	p.de_dic({"tam": m.tam, "piso": m.piso, "cor_piso": m.cor_piso, "parede": m.parede, "cor_parede": m.cor_parede})
	for i: Array in m.itens:
		var x := p.novo(i[0], i[4])
		x.x = i[1]
		x.y = i[2]
		x.r = i[3]
		if p.poe(x) < 0:
			push_warning("modelo %s: %s não cabe em %d,%d" % [m.id, i[0], i[1], i[2]])
	for i: Array in m.parede_itens:
		var x := p.novo(i[0], i[4])
		x.p = i[1]
		x.u = i[2]
		x.v = i[3]
		if p.poe(x) < 0:
			push_warning("modelo %s: %s não cabe na parede %d, %d,%d" % [m.id, i[0], i[1], i[2], i[3]])
	return p.para_dic()


static func casa_inicial() -> Dictionary:
	var m: Dictionary = LISTA[0]
	return {"sala": sala(m), "hora": -1.0, "clima": "limpo", "teto": {"on": true, "cor": m.teto[0], "forca": m.teto[1]}, "moradores": MORADORES.duplicate(true)}
