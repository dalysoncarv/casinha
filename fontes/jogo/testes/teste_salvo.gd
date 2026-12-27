extends BaseTeste
## O salvamento contra tudo o que pode dar errado: arquivo cortado, queda no meio, versão antiga, versão nova demais, duas instâncias, cópias.

var base := ""


func roda() -> void:
	base = Cofre.pasta
	_ida_e_volta()
	_cortado()
	_interrompido()
	_futuro()
	_antigo()
	_recusa()
	_conflito()
	_rodizio()
	_atualizacao()
	_restaura()
	_sem_pasta()
	await _duas()
	await _quedas()


## Cofre zerado apontando para uma pasta limpa, como se o jogo tivesse acabado de abrir
func _cofre(nome: String, limpa := true) -> void:
	if limpa and DirAccess.dir_exists_absolute(base + nome):
		_apaga(base + nome)
	if Cofre._trava:
		Cofre._trava.solta()
		Cofre._trava = null
	Cofre.pasta = base + nome + "/"
	Cofre.antiga = base + nome + "_velho/"
	Cofre.copias = CopiasSalvo.new(Cofre.pasta)
	Cofre.numero = 0
	Cofre.trancado = ""
	Cofre.fonte = Callable()
	Cofre.resumo = Callable()
	Cofre._desde_copia = 0


func _apaga(p: String) -> void:
	for s in DirAccess.get_directories_at(p):
		_apaga(p + "/" + s)
	for f in DirAccess.get_files_at(p):
		DirAccess.remove_absolute(p + "/" + f)
	DirAccess.remove_absolute(p)


func _jogo(saldo: int) -> Dictionary:
	return {"sala": {"itens": [{"id": 1, "t": "sofa", "x": 2, "y": 2}], "guardados": []}, "moradores": [{"nome": "Zé Ção", "cabelo": "coque"}], "carteira": {"saldo": saldo}, "acervo": {"moveis": {"sofa": 1}, "tem": {}}}


func _saldo(d: Dictionary) -> int:
	return int(d.get("carteira", {}).get("saldo", -1))


func _bytes(n: String) -> PackedByteArray:
	return FileAccess.get_file_as_bytes(Cofre.pasta + n)


func _escreve(n: String, b: PackedByteArray) -> void:
	DirAccess.make_dir_recursive_absolute((Cofre.pasta + n).get_base_dir())
	var f := FileAccess.open(Cofre.pasta + n, FileAccess.WRITE)
	f.store_buffer(b)
	f.close()


func _ida_e_volta() -> void:
	_cofre("ida")
	ok(Cofre.abre().is_empty(), "pasta vazia: primeira vez")
	ok(Cofre.grava(_jogo(10)) and Cofre.grava(_jogo(20)), "grava duas vezes")
	var cab := ArquivoSalvo.cabecalho(Cofre.pasta + Cofre.ARQUIVO)
	igual([int(cab.versao), int(cab.numero), cab.jogo], [ArquivoSalvo.VERSAO, 2, Cofre.versao_jogo()], "o cabeçalho traz versão do formato, número e versão do jogo")
	_cofre("ida", false)
	var d := Cofre.abre()
	igual([_saldo(d), d.moradores[0].nome, Cofre.veio_de, Cofre.numero], [20, "Zé Ção", "salvo", 2], "abre o que gravou, com acento e tudo")
	igual(_saldo(ArquivoSalvo.le(Cofre.pasta + Cofre.ARQUIVO + ".anterior").dados), 10, "o anterior fica guardado")
	ok(not FileAccess.file_exists(Cofre.pasta + Cofre.ARQUIVO + ".novo"), "não sobra arquivo pela metade")


func _cortado() -> void:
	_cofre("cortado")
	Cofre.abre()
	for k in 4:
		Cofre.grava(_jogo(100 + k))
	var b := _bytes(Cofre.ARQUIVO)
	# corta em vários pontos, troca um byte, zera tudo
	var casos := {"cortado no fim": b.slice(0, b.size() - 5), "cortado no meio": b.slice(0, b.size() / 2), "só o começo": b.slice(0, 20), "vazio": PackedByteArray(), "zerado": PackedByteArray()}
	casos["zerado"].resize(b.size())
	var troca := b.duplicate()
	troca[b.size() - 30] = 65 if troca[b.size() - 30] != 65 else 66
	casos["um byte trocado"] = troca
	for n: String in casos:
		_escreve(Cofre.ARQUIVO, casos[n])
		igual(ArquivoSalvo.le(Cofre.pasta + Cofre.ARQUIVO).estado, ArquivoSalvo.ESTRAGADO, "percebe o arquivo " + n)
		var d := Cofre.abre()
		igual([_saldo(d), Cofre.veio_de], [102, "anterior"], "%s: recupera o anterior" % n)
		ok(Cofre.aviso_abertura != "", "e avisa")
	ok(DirAccess.get_files_at(Cofre.pasta + "estragados").size() >= 5, "os estragados ficam guardados, não são apagados")
	# estragado não vira cópia boa: grava por cima e o anterior continua sendo o último inteiro
	_escreve(Cofre.ARQUIVO, b.slice(0, 50))
	Cofre.abre()
	Cofre.grava(_jogo(500))
	igual(_saldo(ArquivoSalvo.le(Cofre.pasta + Cofre.ARQUIVO + ".anterior").dados), 102, "o arquivo ruim não substitui a cópia boa")
	# principal e anterior ruins: vai para as cópias
	_cofre("cortado", false)
	Cofre.abre()          # faz a cópia de abertura (saldo 500)
	Cofre.grava(_jogo(501))
	for n: String in [Cofre.ARQUIVO, Cofre.ARQUIVO + ".anterior"]:
		_escreve(n, "lixo".to_utf8_buffer())
	var e := Cofre.abre()
	igual([_saldo(e), Cofre.veio_de], [500, "copia"], "tudo ruim: usa a cópia de segurança mais nova")
	DirAccess.remove_absolute(Cofre.pasta + Cofre.ARQUIVO)
	igual(_saldo(Cofre.abre()), 500, "arquivo sumiu: também recupera")


func _interrompido() -> void:
	_cofre("interrompido")
	Cofre.abre()
	Cofre.grava(_jogo(1))
	var b := ArquivoSalvo.embrulha(_jogo(2), {"numero": 2, "quando": 0, "jogo": "x"})
	_escreve(Cofre.ARQUIVO + ".novo", b)
	igual([_saldo(Cofre.abre()), Cofre.veio_de], [2, "interrompido"], "caiu entre gravar e trocar: a gravação nova vale")
	_escreve(Cofre.ARQUIVO + ".novo", b.slice(0, b.size() - 9))
	igual([_saldo(Cofre.abre()), Cofre.veio_de], [1, "salvo"], "caiu no meio da escrita: vale o que estava inteiro")
	Cofre.grava(_jogo(3))
	igual(_saldo(Cofre.abre()), 3, "e segue gravando normalmente")


func _futuro() -> void:
	_cofre("futuro")
	Cofre.abre()
	Cofre.grava(_jogo(7))
	var b := _bytes(Cofre.ARQUIVO)
	b = b.get_string_from_utf8().replace("\"versao\":%d" % ArquivoSalvo.VERSAO, "\"versao\":99").to_utf8_buffer()
	_escreve(Cofre.ARQUIVO, b)
	_cofre("futuro", false)
	ok(Cofre.abre().is_empty() and Cofre.trancado == "futuro", "salvamento de uma versão mais nova: não abre")
	ok(not Cofre.grava(_jogo(8)), "e não grava")
	igual(_bytes(Cofre.ARQUIVO), b, "o arquivo fica exatamente como estava")
	# apareceu um mais novo com o jogo aberto
	_cofre("futuro2")
	Cofre.abre()
	Cofre.grava(_jogo(7))
	_escreve(Cofre.ARQUIVO, b)
	ok(not Cofre.grava(_jogo(9)) and _bytes(Cofre.ARQUIVO) == b, "nem com o jogo já aberto ele passa por cima")


func _v1() -> Dictionary:
	return {"versao": 1, "hora": -1.0, "clima": "limpo", "som": 0.6, "teto": {"on": true, "cor": "ffd9a0", "forca": 0.3}, "viu_ajuda": true,
		"sala": {"tam": "pequena", "piso": "taco", "cor_piso": "c98f5e", "parede": "meia", "cor_parede": "5f8f8a",
			"itens": [{"id": 1, "t": "sofa", "x": 1, "y": 1, "r": 0, "c": "5fa8a0", "on": true, "em": -1}, {"id": 2, "t": "pufe", "x": 9, "y": 9, "r": 0, "c": "f0b04f", "on": true, "em": -1}], "guardados": [{"t": "pufe", "c": "d2504a"}, {"t": "piano", "c": "3d3850"}]},
		"moradores": [{"nome": "Lia", "cabelo": "dreads", "chapeu": "coroa", "roupa": "gibao", "costas": "asas"}]}


func _antigo() -> void:
	_cofre("antigo")
	_apaga(Cofre.antiga) if DirAccess.dir_exists_absolute(Cofre.antiga) else null
	DirAccess.make_dir_recursive_absolute(Cofre.antiga)
	var velho := JSON.stringify(_v1(), "\t")
	for n: String in ["casinha.json", "casinha.json.copia", "musica.json"]:
		var f := FileAccess.open(Cofre.antiga + n, FileAccess.WRITE)
		f.store_string(velho if n != "musica.json" else "{\"ligado\":true}")
		f.close()
	var d := Cofre.abre()
	igual([Cofre.veio_de, d.sala.itens.size(), d.moradores[0].nome, d.som], ["antigo", 2, "Lia", 0.6], "o salvamento da primeira versão vem inteiro")
	igual([int(d.acervo.moveis.pufe), int(d.acervo.moveis.piano), int(d.acervo.moveis.sofa)], [2, 1, 1], "tudo que estava na sala e na caixa é da pessoa")
	ok(d.acervo.tem.has("cabelo:dreads") and d.acervo.tem.has("chapeu:coroa") and d.acervo.tem.has("roupa:gibao") and d.acervo.tem.has("costas:asas") and d.acervo.tem.has("piso:taco") and d.acervo.tem.has("parede:meia"), "o que os moradores vestem, o piso e a parede também")
	igual([_saldo(d), d.presente_v1], [MigraSalvo.PRESENTE_V1, true], "e chega um presente de boas-vindas")
	igual(FileAccess.get_file_as_string(Cofre.antiga + "casinha.json"), velho, "o arquivo antigo não é tocado")
	igual(FileAccess.get_file_as_string(Cofre.pasta + "copias/antigo_v1/casinha.json"), velho, "e uma cópia idêntica fica guardada")
	igual(FileAccess.get_file_as_string(Cofre.arquivo_solto("musica.json")), "{\"ligado\":true}", "a ligação com a música vem junto")
	ok(Cofre.grava(d), "grava no formato novo")
	_cofre("antigo", false)
	d = Cofre.abre()
	igual([Cofre.veio_de, d.sala.itens.size(), int(d.acervo.moveis.pufe)], ["salvo", 2, 2], "da segunda vez abre o novo, sem migrar de novo")
	# o antigo mudou depois (abriram a versão velha): o progresso novo continua mandando
	d.carteira.saldo = 999
	Cofre.grava(d)
	igual(_saldo(Cofre.abre()), 999, "o antigo nunca passa por cima do novo")
	# principal antigo cortado: usa a cópia dele
	_cofre("antigo2")
	DirAccess.make_dir_recursive_absolute(Cofre.antiga)
	for n: String in ["casinha.json", "casinha.json.copia"]:
		var f := FileAccess.open(Cofre.antiga + n, FileAccess.WRITE)
		f.store_string(velho if n.ends_with("copia") else velho.left(300))
		f.close()
	igual(Cofre.abre().get("moradores", [{}])[0].get("nome"), "Lia", "antigo cortado: abre a cópia que a versão velha fazia")


func _recusa() -> void:
	_cofre("recusa")
	Cofre.abre()
	Cofre.grava(_jogo(5))
	var antes := _bytes(Cofre.ARQUIVO)
	for ruim: Dictionary in [{}, {"sala": {}}, {"sala": {"itens": [], "guardados": []}, "moradores": [], "carteira": {"saldo": NAN}, "acervo": {}}, {"sala": {"itens": [], "guardados": []}, "moradores": [], "carteira": {"saldo": -4}, "acervo": {}}]:
		ok(not Cofre.grava(ruim), "recusa gravar dados sem sentido")
	igual(_bytes(Cofre.ARQUIVO), antes, "e o arquivo bom continua lá")


func _conflito() -> void:
	_cofre("conflito")
	Cofre.abre()
	Cofre.grava(_jogo(1))
	_escreve(Cofre.ARQUIVO, ArquivoSalvo.embrulha(_jogo(777), {"numero": 40, "quando": 0, "jogo": "x"}))
	ok(Cofre.grava(_jogo(2)), "grava mesmo com outro arquivo no caminho")
	var l := Cofre.copias.lista().filter(func(c: Dictionary) -> bool: return c.nome.begins_with("antes_conflito"))
	igual([l.size(), _saldo(ArquivoSalvo.le(l[0].arquivo).dados) if l.size() else -1, Cofre.numero], [1, 777, 41], "mas o que estava lá foi guardado antes")


func _rodizio() -> void:
	_cofre("rodizio")
	Cofre.abre()
	Cofre.grava(_jogo(1))
	var alvo := Cofre.pasta + Cofre.ARQUIVO
	Cofre.copias.fixa(alvo, "antes_da_9.9.9")
	for k in 25:
		Cofre._desde_copia = 9999
		Cofre.grava(_jogo(k))
		Cofre.copias.do_dia(alvo, "2026-01-%02d" % (k + 1))
	var n := Array(DirAccess.get_files_at(Cofre.pasta + "copias"))
	igual([n.filter(func(x: String) -> bool: return x.begins_with("recente_")).size(), n.filter(func(x: String) -> bool: return x.begins_with("dia_")).size()], [CopiasSalvo.RECENTES, CopiasSalvo.DIAS], "as cópias fazem rodízio")
	ok(n.has("dia_2026-01-25.salvo") and not n.has("dia_2026-01-01.salvo"), "ficam as mais novas")
	ok(n.has("antes_da_9.9.9.salvo"), "a cópia de antes da atualização nunca sai")
	ok(n.all(func(x: String) -> bool: return ArquivoSalvo.le(Cofre.pasta + "copias/" + x).estado == ArquivoSalvo.BOM), "e todas estão inteiras")


func _atualizacao() -> void:
	_cofre("atualiza")
	Cofre.abre()
	Cofre.grava(_jogo(33))
	# faz de conta que quem gravou foi uma versão anterior do jogo
	_escreve(Cofre.ARQUIVO, ArquivoSalvo.embrulha(_jogo(33), {"numero": 1, "quando": 0, "jogo": "1.9.0"}))
	_cofre("atualiza", false)
	igual(_saldo(Cofre.abre()), 33, "a versão nova abre o salvamento da anterior")
	var n := Array(DirAccess.get_files_at(Cofre.pasta + "copias"))
	ok(n.any(func(x: String) -> bool: return x.begins_with("antes_da_1.9.0_para_")), "e guarda uma cópia antes de gravar qualquer coisa")
	Cofre.grava(_jogo(34))
	_cofre("atualiza", false)
	Cofre.abre()
	igual(Array(DirAccess.get_files_at(Cofre.pasta + "copias")).filter(func(x: String) -> bool: return x.begins_with("antes_da_")).size(), 1, "uma vez por atualização")


func _restaura() -> void:
	_cofre("restaura")
	Cofre.abre()
	Cofre.grava(_jogo(1))
	Cofre.copias.recente(Cofre.pasta + Cofre.ARQUIVO, Cofre.numero)
	Cofre.grava(_jogo(2))
	var alvo: String = Cofre.copias.lista()[-1].arquivo
	ok(Cofre.restaura(alvo), "restaura uma cópia")
	igual(_saldo(Cofre.abre()), 1, "o jogo volta para ela")
	var g := Cofre.copias.lista().filter(func(c: Dictionary) -> bool: return c.nome.begins_with("antes_de_restaurar"))
	igual([g.size(), _saldo(ArquivoSalvo.le(g[0].arquivo).dados) if g.size() else -1], [1, 2], "e o que valia antes fica guardado")
	_escreve("copias/recente_9999999999.salvo", "lixo".to_utf8_buffer())
	ok(not Cofre.restaura(Cofre.pasta + "copias/recente_9999999999.salvo"), "não restaura cópia estragada")
	igual(_saldo(Cofre.abre()), 1, "e nada muda")


func _sem_pasta() -> void:
	_cofre("some")
	Cofre.abre()
	Cofre.grava(_jogo(1))
	if Cofre._trava:
		Cofre._trava.solta()
		Cofre._trava = null
	_apaga(base + "some")
	ok(Cofre.grava(_jogo(2)), "apagaram a pasta com o jogo aberto: ela é refeita na próxima gravação")


# ---------------------------------------------------------------- com processos de verdade
func _outra(nome: String, modo: String) -> int:
	return OS.create_process(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "res://testes/crianca.tscn", "--", "--pasta=" + base + nome, "--modo=" + modo])


func _diario(nome: String, pid: int) -> PackedStringArray:
	var c := base + nome + "/diario_%d.txt" % pid
	if not FileAccess.file_exists(c):
		return []
	var t := FileAccess.get_file_as_string(c)
	return t.left(t.rfind("\n")).split("\n", false) if t.contains("\n") else PackedStringArray()


func _duas() -> void:
	_cofre("duas")
	var a := _outra("duas", "segura")
	ok(await ate(func() -> bool: return _diario("duas", a).size() > 0, 15), "a primeira abre")
	igual(_diario("duas", a)[0], "aberto:livre", "e usa a pasta")
	_escreve(Cofre.ARQUIVO, ArquivoSalvo.embrulha(_jogo(55), {"numero": 9, "quando": 0, "jogo": "x"}))
	var antes := _bytes(Cofre.ARQUIVO)
	var b := _outra("duas", "segura")
	ok(await ate(func() -> bool: return _diario("duas", b).size() > 0, 15), "a segunda tenta")
	igual(_diario("duas", b)[0], "aberto:aberta", "e percebe que já tem uma aberta")
	ok(await ate(func() -> bool: return not OS.is_process_running(b), 8), "ela sai sozinha")
	igual(_bytes(Cofre.ARQUIVO), antes, "sem gravar nada")
	ok(FileAccess.file_exists(Cofre.pasta + "chamou"), "e deixa um recado para a primeira aparecer")
	OS.kill(a)
	await ate(func() -> bool: return not OS.is_process_running(a), 8)
	await espera(0.3)
	var c := _outra("duas", "segura")
	ok(await ate(func() -> bool: return _diario("duas", c).size() > 0, 15), "a primeira caiu: outra abre")
	igual(_diario("duas", c)[0], "aberto:livre", "e a pasta está livre de novo")
	OS.kill(c)


## derruba o jogo no meio das gravações, várias vezes, e confere que nada confirmado se perdeu
func _quedas() -> void:
	const N := 6
	const VEZES := 3
	for v in VEZES:
		var pids := []
		for k in N:
			pids.append(_outra("queda%d" % k, "grava"))
		await ate(func() -> bool: return range(N).all(func(k: int) -> bool: return _diario("queda%d" % k, pids[k]).size() > 4), 25)
		for k in N:
			await espera(randf_range(0.01, 0.12))
			OS.kill(pids[k])
		await ate(func() -> bool: return pids.all(func(p: int) -> bool: return not OS.is_process_running(p)), 8)
		await espera(0.2)
		for k in N:
			var l := _diario("queda%d" % k, pids[k])
			_cofre("queda%d" % k, false)
			var d := Cofre.abre()
			var ultimo := int(l[-1]) if l.size() > 1 else -1
			ok(l.size() > 4 and Cofre.trancado == "" and _saldo(d) >= ultimo and _saldo(d) <= ultimo + 1, "queda %d.%d: abriu com %d, última gravação confirmada %d (%s)" % [v, k, _saldo(d), ultimo, Cofre.veio_de])
			if Cofre._trava:
				Cofre._trava.solta()
				Cofre._trava = null
