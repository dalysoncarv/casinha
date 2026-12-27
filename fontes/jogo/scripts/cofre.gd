extends Node
## O salvamento. Mora numa pasta só dele (%LOCALAPPDATA%\Casinha), longe dos arquivos do jogo: trocar o Casinha.exe não encosta nela.
## Formato e gravação segura em ArquivoSalvo, cópias em CopiasSalvo, versões antigas em MigraSalvo, uma instância por vez em TravaSalvo.

signal salvou
signal falhou(motivo: String)
signal chamada                     ## alguém tentou abrir o jogo de novo: hora de aparecer

const ARQUIVO := "casinha.salvo"
const ESPERA := 0.6                ## junta mudanças seguidas numa gravação só
const BATIDA := 60.0               ## grava de tempos em tempos mesmo sem mudança, para a hora da última visita ficar certa
const COPIA := 600.0               ## intervalo das cópias de rodízio durante o jogo

var pasta := ""                    ## onde fica o salvamento
var antiga := ""                   ## onde a primeira versão guardava
var fonte: Callable                ## quem sabe montar o que precisa ser salvo
var resumo: Callable               ## dados curtos para a lista de cópias (moedas, peças...)
var aviso_abertura := ""           ## recado se foi preciso recuperar alguma coisa
var trancado := ""                 ## "aberta" = outra Casinha usando; "futuro" = salvamento de versão mais nova. trancado nunca grava
var veio_de := ""                  ## "", "salvo", "interrompido", "anterior", "copia" ou "antigo"
var numero := 0
var copias: CopiasSalvo
var _trava: TravaSalvo
var _pendente := -1.0
var _ja := false
var _batida := 0.0
var _desde_copia := 0.0
var _um := 0.0


func _enter_tree() -> void:
	var local := OS.get_environment("LOCALAPPDATA").replace("\\", "/")
	pasta = (local + "/Casinha/") if local != "" else ProjectSettings.globalize_path("user://salvo/")
	antiga = ProjectSettings.globalize_path("user://")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pasta="):
			pasta = a.trim_prefix("--pasta=").replace("\\", "/").trim_suffix("/") + "/"
			antiga = pasta
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--antiga="):
			antiga = a.trim_prefix("--antiga=").replace("\\", "/").trim_suffix("/") + "/"
	copias = CopiasSalvo.new(pasta)


func garante_pasta() -> void:
	DirAccess.make_dir_recursive_absolute(pasta)


func _process(dt: float) -> void:
	if _pendente > 0:
		_pendente -= dt
		if _pendente <= 0:
			agora()
	if not fonte.is_valid() or trancado != "":
		return
	_batida += dt
	_desde_copia += dt
	if _batida > BATIDA:
		agora()
	_um += dt
	if _um > 1.0:
		_um = 0.0
		if FileAccess.file_exists(pasta + "chamou"):
			DirAccess.remove_absolute(pasta + "chamou")
			chamada.emit()


func _notification(o: int) -> void:
	if o == NOTIFICATION_WM_CLOSE_REQUEST or o == NOTIFICATION_EXIT_TREE:
		if _pendente > 0 or _ja:
			agora()
	if o == NOTIFICATION_EXIT_TREE and _trava:
		_trava.solta()


## algo mudou. ja = importante (compra, prêmio, venda): grava no fim deste quadro, sem esperar
func mudou(ja := false) -> void:
	if not ja:
		if _pendente <= 0:
			_pendente = ESPERA
		else:
			_pendente = maxf(_pendente, ESPERA * 0.7)
	elif not _ja:
		_ja = true
		agora.call_deferred()


func agora() -> bool:
	_pendente = -1
	_ja = false
	_batida = 0
	if not fonte.is_valid():
		return false
	return grava(fonte.call())


func grava(d: Dictionary) -> bool:
	if trancado != "":
		return false
	var erro := MigraSalvo.confere(d)
	if erro != "":
		push_error("salvamento recusado: " + erro)
		falhou.emit("Algo saiu errado ao montar o salvamento. O anterior continua guardado.")
		return false
	garante_pasta()
	var alvo := pasta + ARQUIVO
	# alguém gravou depois da gente? guarda o que está lá antes de seguir. nada mais novo é coberto em silêncio
	var disco := ArquivoSalvo.cabecalho(alvo)
	if int(disco.get("versao", 0)) > ArquivoSalvo.VERSAO:
		trancado = "futuro"
		return false
	if int(disco.get("numero", 0)) > numero:
		copias.fixa(alvo, "antes_conflito_%d" % int(disco.numero))
		numero = int(disco.numero)
	d["versao"] = ArquivoSalvo.VERSAO
	var cab := {"numero": numero + 1, "quando": int(Time.get_unix_time_from_system()), "jogo": versao_jogo()}
	if resumo.is_valid():
		cab["mostra"] = resumo.call()
	erro = ArquivoSalvo.grava(alvo, d, cab)
	if erro != "":
		falhou.emit(erro)
		return false
	numero += 1
	if _desde_copia > COPIA:
		_desde_copia = 0
		copias.recente(alvo, numero)
	salvou.emit()
	return true


static func versao_jogo() -> String:
	return str(ProjectSettings.get_setting("application/config/version", "0"))


# ---------------------------------------------------------------- abrir
## abre o salvamento, recuperando ou migrando se precisar. vazio = primeira vez (ou trancado)
func abre() -> Dictionary:
	aviso_abertura = ""
	veio_de = ""
	if _trava == null:
		garante_pasta()
		_trava = TravaSalvo.new()
		if not _trava.pega(pasta):
			_trava = null
			trancado = "aberta"
			var f := FileAccess.open(pasta + "chamou", FileAccess.WRITE)
			if f:
				f.close()
			return {}
	var alvo := pasta + ARQUIVO
	var achado := ArquivoSalvo.le(alvo)
	if achado.estado == ArquivoSalvo.FUTURO:
		trancado = "futuro"
		return {}
	var novo := ArquivoSalvo.le(alvo + ".novo")
	var estado: String = achado.estado
	if estado == ArquivoSalvo.BOM:
		veio_de = "salvo"
		if novo.estado == ArquivoSalvo.BOM and int(novo.cab.numero) > int(achado.cab.numero):
			achado = novo             # o jogo caiu entre gravar e trocar: a gravação nova está inteira
			veio_de = "interrompido"
	else:
		if estado == ArquivoSalvo.ESTRAGADO:
			_guarda_estragado(alvo)
		achado = _recupera(novo, ArquivoSalvo.le(alvo + ".anterior"))
		if achado.is_empty():
			achado = _do_antigo()
		if achado.is_empty():
			if estado == ArquivoSalvo.ESTRAGADO:
				aviso_abertura = "Não consegui ler o salvamento e não achei cópia boa. Comecei uma casinha nova e guardei o arquivo antigo."
			return {}
		if veio_de != "antigo" and (estado == ArquivoSalvo.ESTRAGADO or veio_de == "copia"):
			aviso_abertura = "O último salvamento estava com problema. Recuperei a cópia de segurança mais nova."
	numero = maxi(numero, int(achado.cab.get("numero", 0)))
	var de := int(achado.cab.get("versao", 1))
	var d: Dictionary = achado.dados
	# antes de o jogo novo gravar qualquer coisa: cópia do que a versão anterior deixou
	if veio_de != "antigo" and estado == ArquivoSalvo.BOM:
		var jogo := str(achado.cab.get("jogo", ""))
		if de < ArquivoSalvo.VERSAO:
			copias.fixa(alvo, "antes_da_migracao_%d_para_%d" % [de, ArquivoSalvo.VERSAO])
		elif jogo != versao_jogo():
			copias.fixa(alvo, "antes_da_%s_para_%s" % [jogo, versao_jogo()])
		copias.recente(alvo, int(achado.cab.numero))
		copias.do_dia(alvo, Time.get_date_string_from_system())
	return MigraSalvo.leva(d, de) if de < ArquivoSalvo.VERSAO else d


func _guarda_estragado(alvo: String) -> void:
	DirAccess.make_dir_recursive_absolute(pasta + "estragados")
	var marca := Time.get_datetime_string_from_system().replace(":", "-")
	ArquivoSalvo.copia(alvo, "%sestragados/casinha_%s_%d.salvo" % [pasta, marca, Time.get_ticks_msec()])


## entre a gravação interrompida, a anterior e as cópias, fica com a mais nova que estiver inteira
func _recupera(novo: Dictionary, anterior: Dictionary) -> Dictionary:
	var melhor := {}
	for x: Array in [["interrompido", novo], ["anterior", anterior], ["copia", copias.melhor()]]:
		var r: Dictionary = x[1]
		if r.get("estado") == ArquivoSalvo.BOM and (melhor.is_empty() or int(r.cab.numero) > int(melhor.cab.numero)):
			melhor = r
			veio_de = x[0]
	return melhor


## a primeira versão guardava em %APPDATA%\Casinha\casinha.json. os arquivos de lá são copiados, nunca mexidos
func _do_antigo() -> Dictionary:
	for nome: String in ["casinha.json", "casinha.json.copia"]:
		var j := JSON.new()
		if not FileAccess.file_exists(antiga + nome) or j.parse(FileAccess.get_file_as_string(antiga + nome)) != OK or not (j.data is Dictionary) or not (j.data.get("sala") is Dictionary):
			continue
		var guarda := pasta + "copias/antigo_v1/"
		DirAccess.make_dir_recursive_absolute(guarda)
		for n: String in ["casinha.json", "casinha.json.copia"]:
			if FileAccess.file_exists(antiga + n) and not FileAccess.file_exists(guarda + n):
				ArquivoSalvo.copia(antiga + n, guarda + n)
		veio_de = "antigo"
		return {"estado": ArquivoSalvo.BOM, "cab": {"numero": 0, "versao": int(j.data.get("versao", 1))}, "dados": j.data}
	return {}


## arquivinho de outro sistema (música...): traz da pasta antiga na primeira vez
func arquivo_solto(nome: String) -> String:
	if not FileAccess.file_exists(pasta + nome) and antiga != pasta and FileAccess.file_exists(antiga + nome):
		garante_pasta()
		ArquivoSalvo.copia(antiga + nome, pasta + nome)
	return pasta + nome


# ---------------------------------------------------------------- restaurar
## volta para uma cópia. o que está valendo agora é guardado antes. quem chama recarrega o jogo em seguida
func restaura(arquivo: String) -> bool:
	var r := ArquivoSalvo.le(arquivo)
	if r.estado != ArquivoSalvo.BOM or trancado != "":
		return false
	agora()
	var alvo := pasta + ARQUIVO
	if FileAccess.file_exists(alvo) and copias.fixa(alvo, "antes_de_restaurar_%d" % numero) == "":
		return false
	fonte = Callable()
	var de := int(r.cab.get("versao", 1))
	var d := MigraSalvo.leva(r.dados, de) if de < ArquivoSalvo.VERSAO else r.dados as Dictionary
	return grava(d)
