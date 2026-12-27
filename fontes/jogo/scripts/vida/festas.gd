class_name Festas
extends RefCounted
## As épocas do ano: Carnaval, São João e Natal. Na época, os itens da festa ficam com desconto e aparece uma missão especial.

const DESCONTO := 0.4
const LISTA := {
	"carnaval": {"nome": "Carnaval", "itens": ["movel:sombrinha_frevo", "roupa:florida", "pescoco:colar_flores", "oculos:estrela", "oculos:mascara", "baixo:saia_tutu", "costas:asas"], "premio": "movel:sombrinha_frevo", "moedas": 300, "meta": 12},
	"saojoao": {"nome": "São João", "itens": ["movel:bandeirinhas", "movel:fogueira", "movel:mastro_junino", "movel:balao_junino", "movel:sanfona", "movel:cuscuz", "movel:fogao_lenha", "roupa:remendada", "chapeu:palha", "costas:sanfona"], "premio": "movel:balao_junino", "moedas": 300, "meta": 12},
	"natal": {"nome": "Natal", "itens": ["movel:arvore_natal", "movel:boneco_neve", "movel:presentes", "movel:globo_neve", "movel:lareira", "chapeu:noel", "pescoco:cachecol"], "premio": "movel:presentes", "moedas": 300, "meta": 12},
}


## domingo de Páscoa (conta de Meeus)
static func pascoa(ano: int) -> int:
	var a := ano % 19
	var b := ano / 100
	var c := ano % 100
	var d := b / 4
	var e := b % 4
	var f := (b + 8) / 25
	var g := (b - f + 1) / 3
	var h := (19 * a + b - d - g + 15) % 30
	var i := c / 4
	var k := c % 4
	var l := (32 + 2 * e + 2 * i - h - k) % 7
	var m := (a + 11 * h + 22 * l) / 451
	var mes := (h + l - 7 * m + 114) / 31
	return numero(ano, mes, (h + l - 7 * m + 114) % 31 + 1)


## dia corrido desde 1970
static func numero(ano: int, mes: int, dia: int) -> int:
	return int(floor(Time.get_unix_time_from_datetime_dict({"year": ano, "month": mes, "day": dia, "hour": 0, "minute": 0, "second": 0}) / 86400.0))


## {id, chave, nome, ini, fim, ...} da festa que está acontecendo no dia, ou vazio
static func no_dia(dia: int) -> Dictionary:
	var ano := int(Time.get_datetime_dict_from_unix_time(dia * 86400).year)
	for a: int in [ano - 1, ano]:
		var p := pascoa(a)
		for x: Array in [["carnaval", p - 54, p - 40], ["saojoao", numero(a, 6, 1), numero(a, 7, 2)], ["natal", numero(a, 12, 1), numero(a + 1, 1, 6)]]:
			if dia >= x[1] and dia <= x[2]:
				var r: Dictionary = LISTA[x[0]].duplicate()
				r.merge({"id": x[0], "chave": "%s-%d" % [x[0], a], "ini": x[1], "fim": x[2]})
				return r
	return {}
