extends Node
## Catálogo, texturas, paletas e as contas do desenho isométrico.
## Chão em "passos": 1 passo = losango de 16x8 pixels. x vai para a direita-baixo, y para a esquerda-baixo.

const PASSO := Vector2(8, 4)
const SOMBRA := Color("2b1f5c")
const LUZ := Color("fff0cf")

const PALETA: Array[String] = [
	"f4efe8", "f3e0c0", "d9a066", "c98f5e", "8a5a3a", "5a3b34",
	"d2504a", "e0705f", "ee8a45", "f0b04f", "f6d25c", "c3cf5e",
	"5bb05a", "2f7a56", "5fa8a0", "8fd0c8", "6fb7e0", "4f7fd0",
	"33458f", "8a63bd", "c08ad0", "f08fae", "a7a6b4", "3d3850",
]
const PELES: Array[String] = ["fbe0cc", "f6cfae", "eab98e", "dca070", "c98858", "b07045", "8f5636", "6e4029", "4e2d22", "a9c98f", "9fb8e8", "d8a0d8"]
const CABELOS: Array[String] = ["241c28", "3a2622", "5e3524", "8a5230", "b97a42", "dba850", "f2d98a", "c0503a", "e07a3a", "8c8a98", "eeeaf0", "ee8fb0", "9a5fc8", "5a78c8", "4fb0a0", "7fc05a"]
const OLHOS: Array[String] = ["5a3a2a", "8a5a30", "5a8f4a", "3f7fb8", "7a6aa8", "c0503a"]

var moveis: Dictionary
var ordem: Array
var casca: Dictionary
var boneco: Dictionary
var emotes: Dictionary
var tex_moveis: Texture2D
var tex_dados: Texture2D
var tex_miudos: Texture2D
var img_moveis: Image
var img_pecas: Image


func _enter_tree() -> void:
	var bruto := FileAccess.get_file_as_string("res://arte/dados.json")
	var d: Dictionary = JSON.parse_string(bruto)
	moveis = d.moveis.tipos
	ordem = d.moveis.ordem
	casca = d.casca
	boneco = d.boneco
	emotes = d.emotes
	tex_moveis = load("res://arte/moveis.png")
	tex_dados = load("res://arte/moveis_dados.png")
	tex_miudos = load("res://arte/miudos.png")
	img_moveis = tex_moveis.get_image()
	img_pecas = (load("res://arte/pecas.png") as Texture2D).get_image()
	for i: Image in [img_moveis, img_pecas]:
		if i.is_compressed():
			i.decompress()
		i.convert(Image.FORMAT_RGBA8)


static func iso(x: float, y: float, z := 0.0) -> Vector2:
	return Vector2((x - y) * 8.0, (x + y) * 4.0 - z)


## do pixel da arte para o chão
static func chao(p: Vector2) -> Vector2:
	return Vector2(p.x / 16.0 + p.y / 8.0, p.y / 8.0 - p.x / 16.0)


## do pixel da arte para a parede: x = lado (0 direita, 1 esquerda), y = passo ao longo, z = altura
static func parede(p: Vector2) -> Vector3:
	var lado := 0 if p.x >= 0 else 1
	return Vector3(lado, absf(p.x) / 8.0, absf(p.x) / 2.0 - p.y)


## mesma conta do gerador de arte: escurece para o roxo, clareia para o creme
static func rampa(cor: Color, s: float) -> Color:
	var esc := clampf(-s, 0, 4) * 0.15
	var cla := clampf(s, 0, 4) * 0.13
	var m := (cor.r + cor.g + cor.b) / 3.0 * 1.3
	var k := clampf(esc, 0, 1) * 0.55
	var c := Vector3(cor.r, cor.g, cor.b)
	var r := c * (1.0 - esc * 0.92) + (Vector3(SOMBRA.r, SOMBRA.g, SOMBRA.b) * m - c * 0.35) * k
	r += (Vector3(LUZ.r, LUZ.g, LUZ.b) - r) * cla
	return Color(clampf(r.x, 0, 1), clampf(r.y, 0, 1), clampf(r.z, 0, 1))


func tipo(t: String) -> Dictionary:
	return moveis.get(t, {})


func tamanho(t: String, r: int) -> Vector2i:
	var m: Dictionary = moveis[t]
	return Vector2i(int(m.d), int(m.w)) if r % 2 else Vector2i(int(m.w), int(m.d))


func lado(t: String, r: int) -> Dictionary:
	var l: Array = moveis[t].lados
	return l[r % l.size()]


## retângulo em pixels que o móvel ocupa no desenho, a partir da origem dele
func caixa(t: String, r: int) -> Rect2:
	var ret := Rect2()
	var primeiro := true
	for p: Array in lado(t, r).quadros[0]:
		var q := Rect2(p[5], p[6], p[3], p[4])
		ret = q if primeiro else ret.merge(q)
		primeiro = false
	return ret


## o desenho do móvel tem tinta neste pixel? devolve a profundidade ou -1
func toca(t: String, r: int, p: Vector2) -> float:
	var melhor := -1.0
	for f: Array in lado(t, r).quadros[0]:
		var x := int(floor(p.x)) - int(f[5])
		var y := int(floor(p.y)) - int(f[6])
		if x >= 0 and y >= 0 and x < int(f[3]) and y < int(f[4]):
			if img_moveis.get_pixel(int(f[1]) + x, int(f[2]) + y).a > 0.1:
				melhor = maxf(melhor, f[0])
	return melhor


func cor_fabrica(t: String) -> String:
	return String(moveis[t].cor).trim_prefix("#")


func textura_casca(nome: String) -> Texture2D:
	return load("res://arte/casca/%s.png" % nome)


func info_casca(lista: String, id: String) -> Dictionary:
	for c: Dictionary in casca[lista]:
		if c.id == id:
			return c
	return casca[lista][0]
