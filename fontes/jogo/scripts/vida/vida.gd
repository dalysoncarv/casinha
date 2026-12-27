class_name Vida
extends RefCounted
## Abre e fecha de uma vez tudo o que faz a casinha progredir. A ordem importa: o acervo vem primeiro, porque as melhorias mudam o que o tempo rende.

const INICIO := 150                ## fuxicos de quem está começando


static func abre(d: Dictionary, casa: Casa, nova: bool) -> void:
	var p := func(k: String) -> Dictionary: return d.get(k) if d.get(k) is Dictionary else {}
	Missoes.ligado = false
	Relogio.ligado = false
	Presenca.ligado = false
	Missoes.casa = casa
	casa.com_loja = false
	Acervo.abre(d)
	Acervo.moradores = casa.fichas.size()
	Carteira.abre({"saldo": INICIO} if nova else p.call("carteira"))
	Relogio.abre(p.call("relogio"))
	Jogos.abre(p.call("jogos"))
	Horta.abre(p.call("horta"))
	Presenca.abre(p.call("presenca"))
	Spotify.abre_playlists(p.call("musica").get("playlists"))
	casa.com_loja = true
	casa.acerta()
	Missoes.abre(p.call("missoes"))


static func para_dic() -> Dictionary:
	return {"carteira": Carteira.para_dic(), "acervo": Acervo.para_dic(), "relogio": Relogio.para_dic(), "presenca": Presenca.para_dic(), "missoes": Missoes.para_dic(), "jogos": Jogos.para_dic(), "horta": Horta.para_dic(), "musica": {"playlists": Spotify.playlists.duplicate(true)}}


## o que aparece ao lado de cada cópia de segurança na lista
static func resumo(casa: Casa) -> Dictionary:
	return {"moedas": Carteira.saldo, "nivel": Carteira.nivel, "pecas": casa.planta.itens.size(), "moradores": casa.fichas.size()}
