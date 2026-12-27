class_name MigraSalvo
extends RefCounted
## Leva um salvamento antigo para o formato de hoje, um passo de versão por vez. Trabalha sempre numa cópia dos dados.
## Regra: o que a pessoa já tinha na sala, na caixa ou vestido nos moradores continua sendo dela.

const PRESENTE_V1 := 500         ## fuxicos de boas-vindas para quem já jogava antes da loja existir

const VESTE := ["cabelo", "chapeu", "oculos", "roupa", "baixo", "sapato", "pescoco", "costas"]   ## o que a loja vende para os moradores


static func leva(d: Dictionary, de: int) -> Dictionary:
	var r := d.duplicate(true)
	if de < 2:
		r = _1_para_2(r)
	r["versao"] = ArquivoSalvo.VERSAO
	return r


## 1 → 2: chegaram os fuxicos, a loja e as missões
static func _1_para_2(d: Dictionary) -> Dictionary:
	if not d.has("acervo"):
		d["acervo"] = posses(d)
	if not d.has("carteira"):
		d["carteira"] = {"saldo": PRESENTE_V1, "ganho": 0, "gasto": 0}
		d["presente_v1"] = true      # a tela conta o que aconteceu, uma vez só
	return d


## tudo o que aparece no salvamento: peças na sala, na caixa e nos cômodos, piso, parede e o que cada morador veste
static func posses(d: Dictionary) -> Dictionary:
	var moveis := {}
	var tem := {}
	var salas := [d.get("sala")]
	var com: Variant = d.get("comodos")
	if com is Dictionary and com.get("lista") is Array:
		for c: Variant in com.lista:
			if c is Dictionary:
				salas.append(c.get("sala"))
	for s: Variant in salas:
		if not (s is Dictionary):
			continue
		for lista: String in ["itens", "guardados"]:
			for i: Variant in (s.get(lista) if s.get(lista) is Array else []):
				if i is Dictionary and i.get("t") is String:
					moveis[i.t] = int(moveis.get(i.t, 0)) + 1
		for k: String in ["piso", "parede"]:
			if s.get(k) is String:
				tem[k + ":" + s[k]] = 1
	for f: Variant in (d.get("moradores") if d.get("moradores") is Array else []):
		if f is Dictionary:
			for k: String in VESTE:
				if f.get(k) is String:
					tem[k + ":" + f[k]] = 1
	return {"moveis": moveis, "tem": tem}


## o mínimo para ser um salvamento de verdade. nada que falhe aqui chega a ser gravado por cima do que existe
static func confere(d: Dictionary) -> String:
	for k: String in ["sala", "carteira", "acervo"]:
		if not (d.get(k) is Dictionary):
			return "falta " + k
	if not (d.sala.get("itens") is Array) or not (d.sala.get("guardados") is Array):
		return "sala sem lista de peças"
	if not (d.get("moradores") is Array):
		return "falta moradores"
	var s: Variant = d.carteira.get("saldo")
	if not (s is int or s is float) or not is_finite(float(s)) or float(s) < 0:
		return "saldo sem sentido"
	return ""
