class_name Precos
extends RefCounted
## Quanto custa e quão raro é cada item. Chave de um item: "movel:sofa", "cabelo:coque", "piso:taco", "comodo:1", "melhoria:cofrinho".
## Preço 0 = todo mundo já tem. Preço -1 = não se compra: é prêmio de nível ou de objetivo.

const COMUM := 0
const INCOMUM := 1
const RARO := 2
const EPICO := 3
const LENDARIO := 4
const RARIDADES := [["Comum", "b9aecb"], ["Incomum", "7fe0b0"], ["Raro", "7fb8ff"], ["Épico", "d79bff"], ["Lendário", "ffc94d"]]

const MOVEIS := {
	"cama": [0, 90], "cama_casal": [1, 300], "guarda_roupa": [1, 250], "criado_mudo": [0, 50], "comoda": [0, 110], "penteadeira": [1, 320], "beliche": [1, 480], "cama_dossel": [3, 3250],
	"sofa": [0, 120], "poltrona": [0, 90], "pufe": [0, 50], "mesa_centro": [0, 60], "tv": [2, 900], "estante": [1, 230], "lareira": [2, 1250], "abajur_pe": [0, 80], "rede": [1, 280], "cadeira_balanco": [1, 370], "bau": [1, 440], "sofa_canto": [2, 1150],
	"vitrola": [1, 520], "caixa_som": [1, 300], "violao": [1, 340], "piano": [2, 1800], "sanfona": [2, 1150], "bateria": [2, 1700], "jukebox": [3, 4000],
	"mesa_pc": [2, 850], "escrivaninha": [1, 250], "cadeira": [0, 60], "cadeira_gamer": [1, 440],
	"geladeira": [1, 370], "fogao": [1, 340], "balcao": [0, 110], "mesa_jantar": [1, 250], "mesa_redonda": [0, 100], "banqueta": [0, 40], "cristaleira": [2, 800], "fogao_lenha": [2, 1450],
	"filtro_barro": [0, 60], "cafeteira": [0, 90], "vasinho": [0, 40], "flores_mesa": [0, 45], "livros_mesa": [0, 40], "globo": [0, 90], "vela": [0, 40], "abajur_mesa": [0, 70], "caneca": [0, 40], "notebook": [1, 400], "ursinho": [1, 210],
	"radio": [1, 250], "bolo": [0, 80], "cuscuz": [0, 70], "porquinho": [1, -1], "globo_neve": [2, 800], "lampada_lava": [2, 900], "trofeu": [4, -1],
	"costela": [0, 90], "cacto": [0, 60], "girassol": [0, 70], "arvore": [1, 300], "arbusto": [0, 60], "flores": [0, 50], "bonsai": [2, -1], "coqueiro": [1, 480], "ipe": [2, 1250],
	"banco": [0, 100], "fogueira": [1, 400], "cerca": [0, 40], "poste": [1, 280], "lago": [1, 520], "pedra": [0, 40], "balanco": [2, 1100], "fonte": [3, 3500], "barraca": [2, 1550], "piscina": [3, 4750], "poco": [2, 1800], "casinha_cachorro": [1, 410], "roda_gigante": [4, 16000],
	"fliperama": [2, 1150], "aquario": [2, 1100], "banheira": [1, 480], "gato": [1, 460], "sinuca": [2, 1750], "pebolim": [2, 1300], "telescopio": [2, 1600], "cachorro": [1, 520], "papagaio": [2, 1050], "capivara": [3, -1], "cavalinho": [4, 12000],
	"tapete_redondo": [0, 80], "tapete_listrado": [0, 80], "tapete_losango": [0, 90], "tapete_quadrado": [0, 80], "tapete_pelo": [1, 280], "tapete_persa": [2, 1250], "tapete_ceu": [3, -1], "tapete_couro": [2, 850],
	"janela": [0, 90], "janela_redonda": [1, 210], "janelao": [1, 300], "quadro_sertao": [0, 100], "quadro_mar": [0, 100], "poster_musica": [0, 70], "relogio": [0, 80], "prateleira": [0, 60], "varal_luzes": [1, 250], "bandeirinhas": [0, 90],
	"neon_nota": [2, 800], "neon_coracao": [2, 800], "neon_lua": [2, 900], "espelho": [0, 110], "samambaia": [0, 80], "porta": [0, 70], "guitarra_parede": [2, 1100], "discos_parede": [2, -1], "neon_cacto": [2, 1050], "neon_casa": [3, -1], "vitral": [3, 3250], "cuco": [2, -1],
	"arvore_natal": [2, 1550], "boneco_neve": [1, 410], "presentes": [1, 340], "mastro_junino": [2, 1150], "balao_junino": [1, 370], "sombrinha_frevo": [1, 390],
}

const VISUAL := {
	"cabelo": {"careca": [0, 0], "raspado": [0, 0], "curto": [0, 0], "chanel": [0, 0], "liso": [0, 0], "ondulado": [0, 0], "cacheado": [0, 0], "black": [0, 0], "franja": [0, 80], "topete": [0, 90], "baguncado": [0, 90], "rabo": [0, 80], "surfista": [1, 210], "coque": [1, 210],
		"dreads": [1, 230], "tranca": [1, 230], "chiquinhas": [1, 230], "puffs": [1, 320], "mullet": [1, 340], "moicano": [1, 370], "trancinhas": [1, 520], "espetado": [2, 900], "sereia": [3, 3000]},
	"chapeu": {"nenhum": [0, 0], "flor": [0, 60], "bandana": [0, 60], "laco": [0, 70], "bone": [0, 70], "bone_tras": [0, 80], "gorro": [0, 80], "palha": [0, 100], "boina": [1, 230], "aniversario": [1, 250], "noel": [1, 290], "chef": [1, 300], "gato": [1, 340], "fones": [1, 370],
		"couro": [1, 400], "bruxa": [1, 440], "cartola": [2, 850], "chifres": [2, 900], "sapo": [2, 1050], "cacto": [2, 1150], "coroa": [3, 4400], "aureola": [3, -1], "astronauta": [4, 11000]},
	"oculos": {"nenhum": [0, 0], "redondo": [0, 90], "quadrado": [0, 90], "escuro": [1, 230], "tapa_olho": [1, 280], "coracao": [1, 300], "aviador": [1, 340], "estrela": [2, 800], "mascara": [2, 850], "monoculo": [2, -1]},
	"roupa": {"camiseta": [0, 0], "regata": [0, 0], "vestido": [0, 0], "listrada": [0, 70], "raglan": [0, 80], "xadrez": [0, 110], "social": [0, 110], "moletom": [0, 120], "pijama": [1, 230], "sueter": [1, 280], "macacao": [1, 300], "florida": [1, 300], "vestido_longo": [1, 320],
		"remendada": [1, 320], "futebol": [1, 340], "jaqueta": [1, 370], "gibao": [1, 520], "terno": [2, 1150], "quimono": [2, 1450], "baiana": [2, 1700], "esqueleto": [3, 2750], "astronauta": [4, 12000]},
	"baixo": {"calca": [0, 0], "bermuda": [0, 0], "saia": [0, 0], "short": [0, 60], "jeans": [0, 70], "saia_pregas": [1, 210], "saia_longa": [1, 230], "rasgada": [1, 250], "saia_tutu": [2, 900]},
	"sapato": {"descalco": [0, 0], "tenis": [0, 0], "sandalia": [0, 60], "pantufa": [0, 90], "bota": [0, 110], "galocha": [1, 280], "cano_alto": [1, 300], "patins": [2, 1250]},
	"pescoco": {"nenhum": [0, 0], "lenco": [0, 60], "cachecol": [0, 80], "colar": [0, 110], "gravata_b": [1, 210], "colar_flores": [1, 300], "medalha": [3, -1]},
	"costas": {"nenhum": [0, 0], "mochila": [1, 250], "violao": [1, 440], "capa": [2, 1000], "sanfona": [2, 1250], "casco": [2, -1], "asas": [3, 3750], "fada": [3, -1], "jetpack": [3, 4750]},
}

const CASCA := {
	"piso": {"tabuas": [0, 0], "cimento": [0, 0], "xadrez": [0, 100], "carpete": [0, 100], "taco": [0, 120], "grama": [0, 120], "areia": [0, 120], "pedras": [1, 280], "deck": [1, 300], "granilite": [1, 320], "tatame": [1, 370], "hidraulico": [1, 400], "mosaico": [2, 1150], "pista": [3, 3500], "nuvens": [3, -1]},
	"parede": {"lisa": [0, 0], "nenhuma": [0, 0], "meia": [0, 100], "listras": [0, 100], "tijolo": [1, 300], "madeira": [1, 300], "floral": [1, 340], "taipa": [1, 340], "azulejo": [1, 370], "estrelas": [1, 440], "cobogo": [2, 1150], "folhagem": [2, 1250], "galaxia": [3, -1]},
}

## cômodos extras: cada um é outra sala inteira para montar, com a mesma caixa
const COMODOS := [["Segundo cômodo", 2, 3000], ["Terceiro cômodo", 3, 9000], ["Quarto cômodo", 4, 24000]]

## melhorias: compradas em ordem, cada degrau custa mais
const MELHORIAS := {
	"cofrinho": {"nome": "Cofrinho", "icone": "cofre", "texto": "Mais horas rendendo por inteiro com o jogo fechado", "precos": [400, 1500, 4000, 9000], "valores": [12, 16, 20, 24, 36], "mede": "%d h"},
	"rede": {"nome": "Barraquinha", "icone": "barraca", "texto": "Mais fuxicos por hora com o jogo fechado", "precos": [600, 2000, 5000, 10000], "valores": [10, 12, 14, 16, 18], "mede": "%d por hora"},
	"ouvido": {"nome": "Bom ouvido", "icone": "musica", "texto": "Mais fuxicos enquanto a sua música toca", "precos": [500, 2000, 6000], "valores": [60, 80, 100, 120], "mede": "+%d%%"},
	"canteiro": {"nome": "Canteiros", "icone": "planta", "texto": "Mais espaço para plantar na horta", "precos": [300, 900, 2500, 6000], "valores": [4, 5, 6, 7, 8], "mede": "%d canteiros"},
}

const GRUPOS := {"cabelo": "Cabelo", "chapeu": "Na cabeça", "oculos": "Óculos", "roupa": "Em cima", "baixo": "Embaixo", "sapato": "Nos pés", "pescoco": "No pescoço", "costas": "Nas costas"}


static func _linha(chave: String) -> Array:
	var a := chave.get_slice(":", 0)
	var b := chave.get_slice(":", 1)
	if a == "movel":
		return MOVEIS.get(b, [])
	if VISUAL.has(a):
		return VISUAL[a].get(b, [])
	if CASCA.has(a):
		return CASCA[a].get(b, [])
	if a == "comodo" and b.is_valid_int() and int(b) >= 1 and int(b) <= COMODOS.size():
		return [COMODOS[int(b) - 1][1], COMODOS[int(b) - 1][2]]
	return []


static func existe(chave: String) -> bool:
	return not _linha(chave).is_empty()


## preço de tabela, sem desconto
static func de(chave: String) -> int:
	var l := _linha(chave)
	return int(l[1]) if not l.is_empty() else -1


static func raridade(chave: String) -> int:
	var l := _linha(chave)
	return int(l[0]) if not l.is_empty() else 0


static func cor(chave: String) -> Color:
	return Color.html(RARIDADES[raridade(chave)][1])


static func nome(chave: String) -> String:
	var a := chave.get_slice(":", 0)
	var b := chave.get_slice(":", 1)
	if a == "movel":
		return str(Dados.tipo(b).get("nome", b))
	if VISUAL.has(a):
		for op: Array in Dados.boneco.catalogo[a]:
			if op[0] == b:
				return op[1]
	if a == "piso":
		return "Piso: " + str(Dados.info_casca("pisos", b).nome)
	if a == "parede":
		return "Parede: " + str(Dados.info_casca("paredes", b).nome)
	if a == "comodo":
		return COMODOS[int(b) - 1][0]
	return b


## todas as chaves que contam para a coleção (o que é de graça fica de fora)
static func todas() -> Array[String]:
	var r: Array[String] = []
	for t: String in MOVEIS:
		r.append("movel:" + t)
	for tabela: Dictionary in [VISUAL, CASCA]:
		for g: String in tabela:
			for i: String in tabela[g]:
				if int(tabela[g][i][1]) != 0:
					r.append(g + ":" + i)
	return r
