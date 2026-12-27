extends BaseTeste
## A conversa com o aplicativo de música, feita com um tocador de mentira (ponte/Falso.cs) que aparece no Windows igual ao Spotify.
## Não encosta no Spotify de verdade nem usa internet.

var tubo: FileAccess
var pid := 0
var ouvido := ""
var avisos := []


func roda() -> void:
	Spotify.app = "CasinhaFalso"
	Spotify.abre_programa = false
	Spotify.aviso.connect(func(t: String, _x: String) -> void: avisos.append(t))
	_leitura()
	await _fechado()
	await _conecta()
	await _comandos()
	await _gratis()
	await _some_e_volta()
	await _guardado()
	_para_falso()


func _falso() -> void:
	var p := func(n: String) -> String: return ProjectSettings.globalize_path("res://testes/" + n)
	var r := OS.execute_with_pipe(p.call("CasinhaFalso.exe"), [p.call("capa0.dat"), p.call("capa1.dat"), "--vive=80"], false)
	tubo = r.stdio
	pid = r.pid
	ouvido = ""


func _para_falso() -> void:
	if pid > 0 and OS.is_process_running(pid):
		OS.kill(pid)
	pid = 0
	tubo = null


func _diz(t: String) -> void:
	tubo.store_string(t + "\n")
	tubo.flush()


func _ouve() -> String:
	if tubo and OS.is_process_running(pid) and tubo.get_length() > 0:
		ouvido += tubo.get_buffer(tubo.get_length()).get_string_from_utf8()
	return ouvido


func _chegou(t: String, texto: String) -> void:
	ok(await ate(func() -> bool: return _ouve().contains(t)), "%s (esperava ouvir '%s')" % [texto, t])


func _leitura() -> void:
	igual(Spotify.le_musica({"t": "estado", "aberto": true, "volume": 50}), {}, "aberto sem música nenhuma")
	var m: Dictionary = Spotify.le_musica({"nome": "Xote", "artista": "Trio", "album": "Feira", "dur": 1000, "prog": 10, "tocando": true})
	igual([m.nome, m.artista, m.tocando, m.anuncio, m.volume, m.repete], ["Xote", "Trio", true, false, -1, "off"], "lê uma música simples")
	for n: String in ["Advertisement", "Anúncio", "Spotify"]:
		ok(Spotify.le_musica({"nome": n, "artista": "", "tocando": true}).anuncio, "reconhece anúncio: " + n)
	ok(Spotify.le_musica({"nome": "Spotify", "artista": "Spotify"}).anuncio, "anúncio assinado pelo Spotify")
	ok(not Spotify.le_musica({"nome": "Anúncio", "artista": "Uma Banda"}).anuncio, "música que se chama Anúncio não é anúncio")
	var fonte := FileAccess.get_file_as_string("res://scripts/spotify.gd") + FileAccess.get_file_as_string("res://scripts/ui/painel_musica.gd")
	ok(not fonte.contains("http") and not fonte.contains("Client ID") and not fonte.contains("developer"), "nenhum site no caminho")


func _fechado() -> void:
	igual(Spotify.fase, Spotify.DESCONECTADO, "começa desconectado")
	Spotify.conecta()
	igual([Spotify.fase, Spotify.pediu_abrir], [Spotify.ABRINDO, 1], "conectar vai direto abrir o aplicativo")
	await espera(1.2)
	igual(Spotify.fase, Spotify.ABRINDO, "espera o aplicativo abrir")
	Spotify._limite = 0
	ok(await ate(func() -> bool: return Spotify.fase == Spotify.DESCONECTADO), "se não abrir, desiste")
	igual([Spotify.erro, avisos], ["nao_abriu", ["nao_abriu"]], "e explica")
	Spotify.conecta()
	Spotify.cancela()
	igual([Spotify.fase, Spotify.erro], [Spotify.DESCONECTADO, ""], "cancelar volta atrás")
	avisos.clear()


func _conecta() -> void:
	_falso()
	await _chegou("pronto", "o tocador de mentira abriu")
	Spotify.conecta()
	ok(await ate(func() -> bool: return Spotify.fase == Spotify.CONECTADO and not Spotify.toca.is_empty(), 8), "conecta sozinho no aplicativo aberto")
	var t := Spotify.toca
	igual([t.artista, t.album, t.tocando, t.dur], ["Banda Inventada, Artista de Mentira", "Disco do Quintal", true, 214000.0], "mostra a música que já estava tocando")
	ok(await ate(func() -> bool: return Spotify.toca.capa != "" and Spotify.capa(Spotify.toca.capa) != null), "a capa chega")
	igual(Spotify.capa(Spotify.toca.capa).get_size(), Vector2(300, 300), "a capa vem inteira")
	var a := Spotify.progresso()
	await espera(1.0)
	ok(absf(Spotify.progresso() - a - 1000) < 250, "o tempo anda junto (%d ms em 1 s)" % (Spotify.progresso() - a))
	ok(await ate(func() -> bool: return Spotify.toca.volume == 100), "lê o volume")


func _comandos() -> void:
	Spotify.toca_ou_pausa()
	ok(not Spotify.tocando(), "pausar responde na hora")
	await _chegou("botao Pause", "pausa")
	await espera(1.9)
	ok(not Spotify.tocando(), "continua pausada")
	Spotify.toca_ou_pausa()
	await _chegou("botao Play", "toca")
	await espera(0.6)
	Spotify.vai_para(100000)
	await _chegou("posicao 100000", "vai para o ponto escolhido")
	ok(absf(Spotify.progresso() - 100000) < 1500, "o tempo acompanha")
	Spotify.aleatorio()
	await _chegou("aleatorio True", "ordem aleatória")
	Spotify.repete()
	await _chegou("repete List", "repete a lista")
	Spotify.repete()
	await _chegou("repete Track", "repete a música")
	# um recado atrasado do aplicativo não desfaz o que a pessoa acabou de escolher
	Spotify._recebe({"t": "estado", "aberto": true, "nome": "X", "artista": "Y", "tocando": true, "repete": "off", "aleatorio": true, "volume": 100, "dur": 200000, "prog": 0})
	igual(Spotify.toca.repete, "track", "recado atrasado não desfaz o clique")
	await espera(1.9)
	igual([Spotify.toca.aleatorio, Spotify.toca.repete], [true, "track"], "os dois ficam ligados")
	for v in [80, 60, 35]:
		Spotify.volume(v)
	await espera(2.0)
	igual(Spotify.toca.volume, 35, "muda o volume só do aplicativo")
	Spotify.anterior()
	await _chegou("posicao 0", "no meio da música, anterior volta para o começo")
	Spotify.proxima()
	await _chegou("botao Next", "próxima")
	ok(await ate(func() -> bool: return Spotify.toca.nome == "Faixa 2"), "mostra a música nova")
	igual([Spotify.toca.artista, Spotify.toca.album], ["Trio \"Sem Nome\" & Cia", "Coração à Vela"], "com acento e aspas certinhos")
	var velha: String = Spotify.toca.capa
	Spotify.anterior()
	await _chegou("botao Previous", "no começo da música, anterior volta uma")
	ok(await ate(func() -> bool: return Spotify.toca.nome == "Faixa 1" and Spotify.toca.capa != velha and Spotify.capa(Spotify.toca.capa) != null), "a capa troca junto")
	igual(avisos, [], "nenhum aviso de erro no caminho")


func _gratis() -> void:
	_diz("proxima 0")
	ok(await ate(func() -> bool: return not Spotify.pode("proxima")), "sabe quando não pode pular (limite da conta grátis)")
	_ouve()
	ouvido = ""
	Spotify.proxima()
	await espera(0.6)
	ok(not _ouve().contains("Next"), "e não insiste")
	_diz("musica Advertisement|||30000")
	ok(await ate(func() -> bool: return not Spotify.toca.is_empty() and Spotify.toca.anuncio), "percebe o anúncio")
	igual([Spotify.toca.nome, Spotify.toca.capa, Spotify.tocando()], ["Anúncio", "", true], "mostra que é anúncio e a casinha segue")
	_diz("proxima 1")
	_diz("musica Asa Nova|Dupla|Disco|90000")
	ok(await ate(func() -> bool: return Spotify.toca.get("nome", "") == "Asa Nova" and not Spotify.toca.anuncio and Spotify.pode("proxima")), "depois do anúncio a música volta")


func _some_e_volta() -> void:
	_diz("some")
	ok(await ate(func() -> bool: return Spotify.toca.is_empty()), "aberto sem música: nada tocando")
	igual([Spotify.fase, Spotify.erro], [Spotify.CONECTADO, ""], "sem reclamar")
	_diz("volta")
	ok(await ate(func() -> bool: return not Spotify.toca.is_empty()), "a música reaparece")
	OS.kill(Spotify._pid)
	await espera(0.5)
	_diz("musica Voltou|Dupla|Disco|90000")
	ok(await ate(func() -> bool: return Spotify.toca.get("nome", "") == "Voltou", 8), "se a ponte cair, ela se levanta sozinha")
	_para_falso()
	ok(await ate(func() -> bool: return Spotify.erro == "fechado"), "percebe quando o aplicativo fecha")
	igual([Spotify.fase, Spotify.toca, Spotify.tocando()], [Spotify.CONECTADO, {}, false], "e espera ele voltar")
	var antes := Spotify.pediu_abrir
	Spotify.toca_ou_pausa()
	igual(Spotify.pediu_abrir, antes + 1, "tocar com ele fechado abre o aplicativo")
	_falso()
	_diz("toca 0")
	ok(await ate(func() -> bool: return Spotify.tocando(), 8), "e a música começa quando ele abre")
	igual(Spotify.erro, "", "o aviso some")


func _guardado() -> void:
	var outro: Node = load("res://scripts/spotify.gd").new()
	outro.app = "CasinhaFalso"
	outro.abre_programa = false
	add_child(outro)
	igual([outro.fase, outro.pediu_abrir], [Spotify.CONECTADO, 0], "na próxima vez já abre conectado, sem abrir janela")
	ok(await ate(func() -> bool: return not outro.toca.is_empty(), 6), "e mostra a música")
	var p: int = outro._pid
	outro.queue_free()
	ok(await ate(func() -> bool: return not OS.is_process_running(p)), "ao fechar o jogo, a ponte fecha junto")
	p = Spotify._pid
	Spotify.desconecta()
	igual([Spotify.fase, Spotify.toca], [Spotify.DESCONECTADO, {}], "desconectar limpa tudo")
	ok(await ate(func() -> bool: return not OS.is_process_running(p)), "e fecha a ponte")
	ok(OS.is_process_running(pid), "sem fechar o aplicativo de música")
	var depois: Node = load("res://scripts/spotify.gd").new()
	add_child(depois)
	igual(depois.fase, Spotify.DESCONECTADO, "e continua desconectado na próxima vez")
	depois.queue_free()
