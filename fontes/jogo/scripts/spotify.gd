extends Node
## Controle remoto do aplicativo do Spotify aberto neste computador, na conta que já está logada nele (grátis ou Premium).
## Quem conversa com o aplicativo é um programinha (ponte/Ponte.cs) que usa os controles de mídia do Windows.
## Não tem site, senha nem internet no meio: o jogo só vê o que está tocando e aperta os botões.

signal mudou                       ## estado da conexão, da música ou da capa
signal aviso(tipo: String, texto: String)

enum { DESCONECTADO, ABRINDO, CONECTADO }

const ESPERA_ABRIR := 40.0
const TEXTOS := {
	"fechado": "O Spotify está fechado. Abra ele para a música aparecer aqui.",
	"nao_abriu": "Não consegui abrir o Spotify. Confira se ele está instalado neste computador e tente de novo.",
	"nao_deixou": "O Spotify não deixou fazer isso agora.",
	"quieto": "Nada tocando no computador agora. Dê o play no seu tocador e a música aparece aqui.",
	"ponte": "Não consegui conversar com o Spotify. Feche a casinha, abra de novo e tente outra vez.",
}
const NOMES_ANUNCIO := ["advertisement", "anúncio", "anuncio", "publicidade", "spotify", "spotify free"]

var app := "Spotify"               ## nome do programa; os testes usam um tocador de mentira
var app_outro := "*"               ## no modo "outro tocador": qualquer um que apareça nos controles de mídia do Windows
var outro := false                 ## acompanha qualquer tocador em vez do Spotify
var playlists: Array = []          ## [{nome, uri}]: atalhos que a pessoa guardou
var pediu_uri := ""
var abre_programa := true          ## os testes desligam para não abrir nada na tela
var pediu_abrir := 0
var fase := DESCONECTADO
var erro := ""                     ## chave de TEXTOS do problema atual, vazio se está tudo bem
var toca := {}                     ## a música atual, vazio se não há nada
var aberto := false                ## o programa do Spotify está aberto
var capas := {}                    ## código -> textura

var _tubo: FileAccess
var _tubo_erros: FileAccess
var _pid := 0
var _sobra := PackedByteArray()
var _t0 := 0.0
var _limite := 0.0
var _quer_tocar := 0.0             ## até quando apertar o "tocar" assim que o Spotify abrir
var _insiste := 0.0
var _segura := {}                  ## campo -> [valor, até quando]: o que a pessoa acabou de escolher vale até o Spotify confirmar
var _vol_pendente := -1
var _vol_quando := 0.0
var _confere := 0.0
var _quedas := 0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--foto=") or a.begins_with("--pasta="):
			app = "CasinhaFalso"          # testes e fotos nunca mexem no Spotify de verdade
			app_outro = app
			abre_programa = false
	var onde := Cofre.arquivo_solto("musica.json")
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(onde)) if FileAccess.file_exists(onde) else null
	if d is Dictionary and d.get("ligado", false):
		outro = bool(d.get("outro", false))
		_liga()


func _exit_tree() -> void:
	_para_ponte()


func agora() -> float:
	return Time.get_ticks_msec() / 1000.0


func _arquivo() -> String:
	return Cofre.pasta + "musica.json"


func _guarda(ligado: bool) -> void:
	Cofre.garante_pasta()
	var f := FileAccess.open(_arquivo(), FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"ligado": ligado, "outro": outro}))


# ---------------------------------------------------------------- ligar e desligar
## o botão "Conectar": vai direto ao aplicativo do Spotify e fica com a conta que estiver nele
func conecta() -> void:
	if outro:
		_para_ponte()
		outro = false
	erro = ""
	fase = ABRINDO
	_limite = agora() + ESPERA_ABRIR
	if not _sobe_ponte():
		fase = DESCONECTADO
		_problema("ponte")
		return
	_abre()
	mudou.emit()


## acompanha qualquer tocador aberto no computador (navegador, outro aplicativo...). não abre nada: só escuta o que já toca
func conecta_outro() -> void:
	_para_ponte()
	outro = true
	erro = ""
	toca = {}
	fase = CONECTADO
	_guarda(true)
	if not _sobe_ponte():
		_problema("ponte")
	mudou.emit()


func cancela() -> void:
	if fase == ABRINDO:
		desconecta()


func desconecta() -> void:
	_para_ponte()
	_guarda(false)
	toca = {}
	erro = ""
	fase = DESCONECTADO
	mudou.emit()


# ---------------------------------------------------------------- playlists guardadas
## entende o link que o Spotify copia em "Compartilhar" ou o endereço spotify:... . vazio = não é do Spotify
static func le_link(t: String) -> String:
	t = t.strip_edges()
	var p := PackedStringArray()
	if t.begins_with("spotify:"):
		p = t.trim_prefix("spotify:").split(":")
	elif t.contains("open.spotify.com/"):
		p = t.get_slice("open.spotify.com/", 1).get_slice("?", 0).get_slice("#", 0).split("/", false)
		if p.size() > 2 and p[0].begins_with("intl-"):
			p.remove_at(0)
	if p.size() < 2 or p[0] not in ["playlist", "album", "artist", "track", "show", "episode"]:
		return ""
	if p[1].length() < 10 or p[1].length() > 40:
		return ""
	for c in p[1]:
		if not (c >= "0" and c <= "9" or c >= "a" and c <= "z" or c >= "A" and c <= "Z"):
			return ""
	return "spotify:%s:%s" % [p[0], p[1]]


func guarda_playlist(nome: String, link: String) -> bool:
	var uri := le_link(link)
	if uri == "" or playlists.any(func(p: Dictionary) -> bool: return p.uri == uri) or playlists.size() >= 40:
		return false
	playlists.append({"nome": nome.strip_edges().left(40) if nome.strip_edges() != "" else "Playlist %d" % (playlists.size() + 1), "uri": uri})
	Cofre.mudou()
	return true


func abre_playlist(uri: String) -> void:
	if le_link(uri) == "":
		return
	pediu_uri = uri
	if abre_programa:
		OS.shell_open(uri)


func abre_playlists(l: Variant) -> void:
	playlists = []
	for p: Variant in (l if l is Array else []):
		if p is Dictionary and le_link(str(p.get("uri", ""))) != "":
			playlists.append({"nome": str(p.get("nome", "Playlist")).left(40), "uri": le_link(str(p.uri))})


## traz o aplicativo do Spotify para a frente (ou abre, se estiver fechado)
func abre_spotify() -> void:
	_abre()


func _abre() -> void:
	pediu_abrir += 1
	if abre_programa:
		OS.shell_open("spotify:")


func _liga() -> void:
	fase = CONECTADO
	if not _sobe_ponte():
		_problema("ponte", false)
	mudou.emit()


# ---------------------------------------------------------------- a ponte
func _sobe_ponte() -> bool:
	if _pid > 0 and OS.is_process_running(_pid):
		return true
	_para_ponte()
	var b := FileAccess.get_file_as_bytes("res://ponte/ponte.bin")
	if b.is_empty():
		return false
	var h := HashingContext.new()
	h.start(HashingContext.HASH_MD5)
	h.update(b)
	var pasta := Cofre.pasta + "ponte"
	var prog := "%s/CasinhaMusica_%s.exe" % [pasta, h.finish().hex_encode().left(8)]
	if not FileAccess.file_exists(prog) or FileAccess.get_file_as_bytes(prog) != b:
		DirAccess.make_dir_recursive_absolute(pasta)
		var f := FileAccess.open(prog, FileAccess.WRITE)
		if f == null:
			return false
		f.store_buffer(b)
		f.close()
	var r := OS.execute_with_pipe(ProjectSettings.globalize_path(prog), ["--app=" + (app_outro if outro else app), "--pai=%d" % OS.get_process_id()], false)
	if r.is_empty():
		return false
	_tubo = r.stdio
	_tubo_erros = r.stderr
	_pid = r.pid
	_sobra.clear()
	_confere = agora() + 2.0
	return true


func _para_ponte() -> void:
	if _pid > 0 and OS.is_process_running(_pid):
		_manda("sair")
	if _tubo:
		_tubo.close()
	if _tubo_erros:
		_tubo_erros.close()
	_tubo = null
	_tubo_erros = null
	_pid = 0
	aberto = false
	_vol_pendente = -1
	_segura.clear()


func _manda(cmd: String) -> void:
	if _tubo and _tubo.is_open():
		_tubo.store_string(cmd + "\n")
		_tubo.flush()


func _process(_dt: float) -> void:
	if fase == DESCONECTADO:
		return
	var t := agora()
	_le()
	if _vol_pendente >= 0 and t > _vol_quando:
		_manda("volume %d" % _vol_pendente)
		_vol_pendente = -1
	if _insiste > 0 and t > _insiste:
		# abriu, mas ainda sem música na mão: aperta o "tocar" dele até começar
		_insiste = 0.0
		if t < _quer_tocar and aberto and toca.is_empty():
			_manda("tocar")
			_insiste = t + 4.0
	if t > _confere:
		_confere = t + 2.0
		if _pid <= 0 or not OS.is_process_running(_pid):
			_quedas += 1
			if _quedas > 5 or not _sobe_ponte():
				_confere = t + 30.0
				_problema("ponte", _quedas <= 6)
	if fase == ABRINDO and t > _limite:
		_para_ponte()
		fase = DESCONECTADO
		_problema("nao_abriu")


func _le() -> void:
	if _tubo == null or not _tubo.is_open() or not OS.is_process_running(_pid):
		return
	for _i in 8:
		var n := _tubo.get_length()
		if n <= 0:
			break
		_sobra.append_array(_tubo.get_buffer(mini(n, 65536)))
	var de := 0
	while true:
		var ate := _sobra.find(10, de)
		if ate < 0:
			break
		var j := JSON.new()
		if j.parse(_sobra.slice(de, ate).get_string_from_utf8()) == OK and j.data is Dictionary:
			_recebe(j.data)
		de = ate + 1
	if de > 0:
		_sobra = _sobra.slice(de)


func _recebe(j: Dictionary) -> void:
	match j.get("t", ""):
		"estado": _estado(j)
		"capa": _poe_capa(str(j.get("id", "")), Marshalls.base64_to_raw(str(j.get("dados", ""))))
		"feito":
			if not j.get("ok", false):
				_segura.clear()
			if not j.get("ok", false) and _quer_tocar <= 0:
				aviso.emit("nao_deixou", TEXTOS.nao_deixou)


func _estado(j: Dictionary) -> void:
	aberto = j.get("aberto", false)
	if not aberto:
		toca = {}
		if fase == CONECTADO:
			erro = "quieto" if outro else "fechado"
		mudou.emit()
		return
	_quedas = 0
	if fase == ABRINDO:
		fase = CONECTADO
		_guarda(true)
	erro = ""
	toca = le_musica(j)
	_t0 = agora()
	for k: String in _segura.keys():
		var s: Array = _segura[k]
		if _t0 > s[1] or toca.is_empty():
			_segura.erase(k)
		elif k == "prog":
			toca.prog = s[0] + ((_t0 - s[2]) * 1000.0 if toca.tocando else 0.0)
		else:
			toca[k] = s[0]
	if _quer_tocar > 0:
		# estava fechado e a pessoa apertou tocar: toca assim que ele ficar pronto
		if agora() > _quer_tocar or tocando():
			_quer_tocar = 0
		elif not toca.is_empty():
			_quer_tocar = 0
			_manda("tocar")
		else:
			_insiste = agora() + 3.0
	mudou.emit()


## transforma o recado da ponte na música que as telas mostram. vazio = nada carregado
static func le_musica(j: Dictionary) -> Dictionary:
	var nome := str(j.get("nome", ""))
	if nome == "" and str(j.get("artista", "")) == "":
		return {}
	var pode: Dictionary = j.get("pode", {}) if j.get("pode") is Dictionary else {}
	var t := {"nome": nome, "artista": str(j.get("artista", "")), "album": str(j.get("album", "")), "capa": str(j.get("capa", "")), "tocando": bool(j.get("tocando", false)),
		"dur": float(j.get("dur", 0)), "prog": float(j.get("prog", 0)), "aleatorio": bool(j.get("aleatorio", false)), "repete": str(j.get("repete", "off")), "volume": int(j.get("volume", -1)), "pode": pode, "anuncio": false}
	# na conta grátis entram anúncios: o Spotify manda um nome genérico e sem artista
	if nome.strip_edges().to_lower() in NOMES_ANUNCIO and t.artista.to_lower() in ["", "spotify", nome.to_lower()]:
		t.merge({"anuncio": true, "nome": "Anúncio", "artista": "A música volta já", "album": "", "capa": ""}, true)
	return t


func _problema(chave: String, avisa := true) -> void:
	erro = chave
	if avisa:
		aviso.emit(chave, TEXTOS[chave])
	mudou.emit()


# ---------------------------------------------------------------- o que está tocando
func progresso() -> float:
	if toca.is_empty():
		return 0.0
	return minf(toca.prog + ((agora() - _t0) * 1000.0 if toca.tocando else 0.0), toca.dur)


func tocando() -> bool:
	return fase == CONECTADO and not toca.is_empty() and toca.tocando


## o Spotify deixa apertar este botão agora? (na conta grátis, pular tem limite e anúncio não pula)
func pode(k: String) -> bool:
	return not toca.is_empty() and toca.pode.get(k, true)


# ---------------------------------------------------------------- comandos
func _escolhe(campo: String, valor: Variant) -> void:
	toca[campo] = valor
	_segura[campo] = [valor, agora() + 1.2, agora()]


func toca_ou_pausa() -> void:
	if fase != CONECTADO:
		return
	if not aberto and outro:
		return
	if not aberto:
		_quer_tocar = agora() + ESPERA_ABRIR
		_abre()
	elif tocando():
		toca.prog = progresso()
		_escolhe("tocando", false)
		mudou.emit()
		_manda("pausar")
	else:
		if not toca.is_empty():
			_t0 = agora()
			_escolhe("tocando", true)
			mudou.emit()
		_manda("tocar")


func proxima() -> void:
	if pode("proxima"):
		_segura.erase("prog")
		_manda("proxima")


func anterior() -> void:
	# igual ao próprio Spotify: no meio da música, volta para o começo dela
	if progresso() > 4000 and pode("posicao"):
		vai_para(0)
	elif pode("anterior"):
		_manda("anterior")


func vai_para(ms: float) -> void:
	if not pode("posicao"):
		return
	_escolhe("prog", clampf(ms, 0, toca.dur))
	_t0 = agora()
	mudou.emit()
	_manda("ir %d" % int(toca.prog))


func volume(v: int) -> void:
	_vol_pendente = clampi(v, 0, 100)
	_vol_quando = agora() + 0.08
	if not toca.is_empty():
		_escolhe("volume", _vol_pendente)


func aleatorio() -> void:
	if not pode("aleatorio"):
		return
	_escolhe("aleatorio", not toca.aleatorio)
	mudou.emit()
	_manda("aleatorio %d" % int(toca.aleatorio))


func repete() -> void:
	if not pode("repete"):
		return
	_escolhe("repete", {"off": "context", "context": "track", "track": "off"}.get(toca.repete, "off"))
	mudou.emit()
	_manda("repete " + str(toca.repete))


# ---------------------------------------------------------------- capas
func capa(codigo: String) -> Texture2D:
	return capas.get(codigo)


func _poe_capa(codigo: String, b: PackedByteArray) -> void:
	var img := Image.new()
	var certo := ERR_FILE_CORRUPT
	if b.size() > 12:
		if b[0] == 0xFF and b[1] == 0xD8:
			certo = img.load_jpg_from_buffer(b)
		elif b[0] == 0x89 and b[1] == 0x50:
			certo = img.load_png_from_buffer(b)
		elif b[0] == 0x42 and b[1] == 0x4D:
			certo = img.load_bmp_from_buffer(b)
		elif b[8] == 0x57 and b[9] == 0x45:
			certo = img.load_webp_from_buffer(b)
	if certo != OK:
		return
	if capas.size() > 60:
		capas.clear()
	img.generate_mipmaps()
	capas[codigo] = ImageTexture.create_from_image(img)
	mudou.emit()
