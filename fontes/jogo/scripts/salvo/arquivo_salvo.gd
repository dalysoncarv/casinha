class_name ArquivoSalvo
extends RefCounted
## O formato do arquivo salvo e a gravação segura.
## Primeira linha: cabeçalho (versão do formato, número da gravação, tamanho e soma de conferência). O resto: o jogo em JSON.
## Gravar = escrever um arquivo novo ao lado, ler de volta e conferir, guardar o anterior e só então trocar.

const VERSAO := 2                ## versão do formato do salvamento (não é a versão do jogo)

## o que se pode encontrar ao abrir
const BOM := "bom"
const FALTA := "falta"
const ESTRAGADO := "estragado"
const FUTURO := "futuro"         ## feito por uma versão mais nova do jogo


static func embrulha(d: Dictionary, cab: Dictionary) -> PackedByteArray:
	var corpo := JSON.stringify(d, "\t").to_utf8_buffer()
	var c := cab.duplicate()
	c["casinha"] = true
	c["versao"] = VERSAO
	c["tamanho"] = corpo.size()
	c["resumo"] = _soma(corpo)
	var r := (JSON.stringify(c) + "\n").to_utf8_buffer()
	r.append_array(corpo)
	return r


static func _soma(b: PackedByteArray) -> String:
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	if not b.is_empty():
		h.update(b)
	return h.finish().hex_encode()


## só a primeira linha, para saber o número da gravação sem ler tudo
static func cabecalho(caminho: String) -> Dictionary:
	var f := FileAccess.open(caminho, FileAccess.READ)
	if f == null:
		return {}
	var c := _cab(f.get_buffer(mini(f.get_length(), 4096)))
	f.close()
	return c


static func _cab(b: PackedByteArray) -> Dictionary:
	var fim := b.find(10)
	if fim < 2 or fim > 4000 or b[0] != 123:
		return {}
	var linha := b.slice(0, fim)
	for x in linha:
		if x < 32:
			return {}
	var j := JSON.new()
	if j.parse(linha.get_string_from_utf8()) != OK or not (j.data is Dictionary) or not j.data.has("casinha") or not j.data.has("resumo"):
		return {}
	return j.data


## lê e confere. devolve {estado, cab, dados}
static func le(caminho: String) -> Dictionary:
	if not FileAccess.file_exists(caminho):
		return {"estado": FALTA, "cab": {}, "dados": {}}
	var ruim := {"estado": ESTRAGADO, "cab": {}, "dados": {}}
	var b := FileAccess.get_file_as_bytes(caminho)
	var cab := _cab(b)
	if cab.is_empty():
		return ruim
	var corpo := b.slice(b.find(10) + 1)
	if corpo.size() != int(cab.get("tamanho", -1)) or _soma(corpo) != str(cab.resumo):
		return ruim
	if int(cab.get("versao", 0)) > VERSAO:
		return {"estado": FUTURO, "cab": cab, "dados": {}}
	var j := JSON.new()
	if j.parse(corpo.get_string_from_utf8()) != OK or not (j.data is Dictionary):
		return ruim
	return {"estado": BOM, "cab": cab, "dados": j.data}


## grava em segurança. devolve "" se deu certo ou o motivo da falha; na falha, o arquivo que valia continua valendo
static func grava(alvo: String, d: Dictionary, cab: Dictionary) -> String:
	var novo := alvo + ".novo"
	var f := FileAccess.open(novo, FileAccess.WRITE)
	if f == null:
		return "Não consegui escrever na pasta do salvamento."
	f.store_buffer(embrulha(d, cab))
	f.flush()
	f.close()
	var volta := le(novo)
	if volta.estado != BOM or int(volta.cab.numero) != int(cab.numero):
		return "O arquivo salvo saiu incompleto. O disco pode estar cheio."
	# o que estava valendo vira o anterior (só se estiver inteiro: um estragado não substitui uma cópia boa)
	if le(alvo).estado == BOM:
		copia(alvo, alvo + ".anterior")
	if not troca(novo, alvo):
		return "Não consegui trocar o arquivo salvo. A gravação nova ficou guardada ao lado."
	return ""


## troca de nome insistindo um pouco: um antivírus pode estar olhando o arquivo bem na hora
static func troca(de: String, para: String) -> bool:
	for k in 8:
		if DirAccess.rename_absolute(de, para) == OK:
			return true
		OS.delay_msec(10 + 15 * k)
	return false


## cópia conferida: escreve ao lado, compara com o original e só então assume o nome
static func copia(de: String, para: String) -> bool:
	var b := FileAccess.get_file_as_bytes(de)
	if b.is_empty():
		return false
	var temp := para + ".parte"
	var f := FileAccess.open(temp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(b)
	f.flush()
	f.close()
	if FileAccess.get_file_as_bytes(temp) != b:
		DirAccess.remove_absolute(temp)
		return false
	return troca(temp, para)
