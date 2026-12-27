class_name CopiasSalvo
extends RefCounted
## As cópias de segurança, na pasta "copias":
##   recente_*   as últimas aberturas do jogo e uma a cada dez minutos de jogo (rodízio)
##   dia_*       uma por dia, das duas últimas semanas em que se jogou
##   antes_*     antes de atualização, migração ou restauração (nunca são apagadas)
##   antigo_v1   os arquivos da primeira versão, exatamente como estavam (nunca são apagados)

const RECENTES := 8
const DIAS := 14
const FIM := ".salvo"

var pasta := ""


func _init(p: String) -> void:
	pasta = p + "copias/"


func _garante() -> void:
	DirAccess.make_dir_recursive_absolute(pasta)


## cópia que nunca é apagada sozinha. o nome ganha um número se já existir
func fixa(de: String, nome: String) -> String:
	_garante()
	var alvo := pasta + nome + FIM
	var k := 2
	while FileAccess.file_exists(alvo):
		alvo = "%s%s_%d%s" % [pasta, nome, k, FIM]
		k += 1
	return alvo if ArquivoSalvo.copia(de, alvo) else ""


func recente(de: String, numero: int) -> void:
	_garante()
	ArquivoSalvo.copia(de, "%srecente_%010d%s" % [pasta, numero, FIM])
	_rodizio("recente_", RECENTES)


func do_dia(de: String, dia: String) -> void:
	_garante()
	var alvo := pasta + "dia_" + dia + FIM
	if not FileAccess.file_exists(alvo):
		ArquivoSalvo.copia(de, alvo)
		_rodizio("dia_", DIAS)


func _rodizio(comeco: String, quantas: int) -> void:
	var l := _nomes(comeco)
	while l.size() > quantas:
		DirAccess.remove_absolute(pasta + l.pop_front())


func _nomes(comeco := "") -> Array:
	if not DirAccess.dir_exists_absolute(pasta):
		return []
	var r := Array(DirAccess.get_files_at(pasta)).filter(func(n: String) -> bool: return n.begins_with(comeco) and n.ends_with(FIM))
	r.sort()
	return r


## a cópia inteira mais nova que der para ler: {arquivo, estado, cab, dados} ou vazio
func melhor() -> Dictionary:
	var fila := []
	for n: String in _nomes():
		fila.append([int(ArquivoSalvo.cabecalho(pasta + n).get("numero", -1)), n])
	fila.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for x: Array in fila:
		if x[0] < 0:
			continue
		var r := ArquivoSalvo.le(pasta + x[1])
		if r.estado == ArquivoSalvo.BOM:
			r["arquivo"] = pasta + x[1]
			return r
	return {}


## para mostrar na tela, da mais nova para a mais antiga
func lista() -> Array[Dictionary]:
	var r: Array[Dictionary] = []
	for n: String in _nomes():
		var c := ArquivoSalvo.cabecalho(pasta + n)
		if not c.is_empty():
			r.append({"arquivo": pasta + n, "nome": n, "cab": c, "quando": int(c.get("quando", 0)), "numero": int(c.get("numero", 0))})
	r.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.numero > b.numero if a.numero != b.numero else a.nome < b.nome)
	return r
