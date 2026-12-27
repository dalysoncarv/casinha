extends Node
## Uma segunda Casinha, usada pelos testes: grava sem parar até alguém derrubar, ou só segura a pasta aberta.

var _modo := ""
var _n := 0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--modo="):
			_modo = a.trim_prefix("--modo=")
	var d := Cofre.abre()
	_n = int(d.get("carteira", {}).get("saldo", 0))
	_conta("aberto:%s" % (Cofre.trancado if Cofre.trancado != "" else "livre"))
	if Cofre.trancado != "":
		# como o jogo faz: sem a pasta, não grava nada, nem se pedirem
		Cofre.fonte = _monta
		Cofre.agora()
		get_tree().quit()


func _process(_dt: float) -> void:
	if _modo != "grava":
		return
	for _k in 3:
		_n += 1
		if Cofre.grava(_monta()):
			_conta(str(_n))


func _monta() -> Dictionary:
	var peso := []
	for k in 400:
		peso.append({"id": k, "t": "sofa", "x": _n % 17, "y": k % 13, "c": "ffb36b"})
	return {"sala": {"itens": peso, "guardados": []}, "moradores": [], "carteira": {"saldo": _n}, "acervo": {}}


## diário de gravações confirmadas: o teste compara com o que sobrou no disco
func _conta(t: String) -> void:
	var c := Cofre.pasta + "diario_%d.txt" % OS.get_process_id()
	var f := FileAccess.open(c, FileAccess.READ_WRITE if FileAccess.file_exists(c) else FileAccess.WRITE)
	f.seek_end()
	f.store_string(t + "\n")
	f.close()
