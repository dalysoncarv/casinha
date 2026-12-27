class_name TravaSalvo
extends RefCounted
## Só uma Casinha pode mexer no salvamento de cada vez.
## O arquivo fica aberto enquanto o jogo vive: o Windows não deixa outro programa apagá-lo. Se o jogo cair, ele solta sozinho.

var _f: FileAccess
var _caminho := ""


## true = pode usar a pasta. false = já tem outra Casinha aberta nela
func pega(pasta: String) -> bool:
	_caminho = pasta + "aberta.trava"
	if FileAccess.file_exists(_caminho) and DirAccess.remove_absolute(_caminho) != OK:
		return false
	_f = FileAccess.open(_caminho, FileAccess.WRITE)
	if _f == null:
		return true               # pasta sem permissão de escrita: quem avisa é a gravação
	# duas abrindo no mesmo instante: fica quem escreveu por último, a outra desiste
	var senha := "%d-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec(), randi()]
	_f.store_string(senha)
	_f.flush()
	OS.delay_msec(70)
	if FileAccess.get_file_as_string(_caminho) != senha:
		_f = null
		return false
	return true


func solta() -> void:
	if _f:
		_f.close()
		_f = null
		DirAccess.remove_absolute(_caminho)
