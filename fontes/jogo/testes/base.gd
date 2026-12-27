class_name BaseTeste
extends Node
## O básico dos testes: conta o que passou e o que falhou.

var certos := 0
var errados := 0


func _ready() -> void:
	_vai.call_deferred()


func _vai() -> void:
	await roda()
	print("%s: %d certos, %d errados" % [name, certos, errados])
	get_tree().quit(1 if errados > 0 else 0)


func roda() -> void:
	pass


func ok(v: bool, texto: String) -> void:
	if v:
		certos += 1
	else:
		errados += 1
		printerr("  FALHOU: ", texto)


func igual(a: Variant, b: Variant, texto: String) -> void:
	ok(a == b, "%s (esperava %s, veio %s)" % [texto, b, a])


func espera(s: float) -> void:
	await get_tree().create_timer(s).timeout


## espera até a condição valer, no máximo 's' segundos
func ate(cond: Callable, s := 4.0) -> bool:
	var fim := Time.get_ticks_msec() + int(s * 1000)
	while Time.get_ticks_msec() < fim:
		if cond.call():
			return true
		await get_tree().process_frame
	return cond.call()
