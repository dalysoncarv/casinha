extends Node
## Fuxicos por estar por aqui: contam com a janela na frente, atrás, minimizada ou flutuando. Com música tocando, contam mais.

const MUSICA_MIN := 45.0           ## segundos para uma música contar como ouvida
const MUSICAS_DIA := 30            ## músicas por dia que dão fuxicos (as outras seguem contando para objetivos)
const POR_MUSICA := 2
const FAIXAS := [[180, 1.0], [360, 0.5], [99999, 0.2]]    ## minutos no dia -> quanto rende

var ligado := false
var dias := {}                     ## dia -> {min, mus}: guardado por dia para o relógio voltar sem dar de novo
var artistas := {}                 ## só um número por artista, sem nomes
var _seg := 0.0
var _seg_mus := 0.0
var _fracao := 0.0
var _musica := ""
var _ouviu := 0.0
var _contou := false


func abre(d: Dictionary) -> void:
	dias = {}
	if d.get("dias") is Dictionary:
		for k: String in d.dias:
			if d.dias[k] is Dictionary:
				dias[k] = {"min": int(d.dias[k].get("min", 0)), "mus": int(d.dias[k].get("mus", 0))}
	artistas = {}
	for a: Variant in (d.get("artistas") if d.get("artistas") is Array else []):
		artistas[int(a)] = true
	_fracao = clampf(float(d.get("fracao", 0)), 0, 1)
	_seg = 0
	_seg_mus = 0
	ligado = true


func para_dic() -> Dictionary:
	return {"dias": dias.duplicate(true), "artistas": artistas.keys(), "fracao": _fracao}


func hoje() -> Dictionary:
	var k := str(Relogio.dia())
	if not dias.has(k):
		dias[k] = {"min": 0, "mus": 0}
		while dias.size() > 40:
			dias.erase(dias.keys()[0])
	return dias[k]


func fator() -> float:
	for f: Array in FAIXAS:
		if hoje().min < f[0]:
			return f[1]
	return 0.2


## fuxicos por minuto agora
func taxa(com_musica: bool) -> float:
	return (1.0 + (Acervo.valor_melhoria("ouvido") / 100.0 if com_musica else 0.0)) * fator()


func _process(dt: float) -> void:
	if ligado:
		var t := Spotify.toca
		var vale: bool = not t.get("anuncio", false)      # anúncio não é música ouvida
		passa(minf(dt, 1.0), Spotify.tocando(), str(t.get("nome", "")) if vale else "", str(t.get("artista", "")) if vale else "")


## anda no tempo. separado do _process para o simulador e os testes usarem a mesma conta
func passa(dt: float, com_musica: bool, nome := "", artista := "") -> void:
	_seg += dt
	if com_musica:
		_seg_mus += dt
		var qual := nome + "\n" + artista
		if qual != _musica:
			_musica = qual
			_ouviu = 0
			_contou = false
		_ouviu += dt
		if _ouviu >= MUSICA_MIN and not _contou and nome != "":
			_contou = true
			_ouviu_uma(artista)
	if _seg < 60.0:
		return
	_seg -= 60.0
	var mus := _seg_mus >= 30.0
	_seg_mus = 0
	var v := taxa(mus) + _fracao
	var h := hoje()
	h.min += 1
	_fracao = v - floor(v)
	Missoes.conta("min_jogo")
	if mus:
		Missoes.conta("min_musica")
	if v >= 1.0:
		Carteira.recebe(int(v), "musica" if mus else "presenca")


func _ouviu_uma(artista: String) -> void:
	var h := hoje()
	h.mus += 1
	if artista != "" and artistas.size() < 2000:
		artistas[artista.hash()] = true
	Missoes.conta("musicas")
	if h.mus <= MUSICAS_DIA:
		Carteira.recebe(POR_MUSICA, "musica")
