extends Node
## Barulhinhos curtos. Baixinhos, para não brigar com a música.

var volume := 0.6
var _toca: Array[AudioStreamPlayer] = []
var _sons := {}
var _ultimo := {}


func _ready() -> void:
	for n in ["pegar", "colocar", "girar", "guardar", "nao", "clique", "abrir", "fechar", "luz", "oi", "voa", "cai", "pronto", "tinta",
		"moeda", "compra", "venda", "premio", "vira", "par", "pega", "perde", "agua", "fisgou", "linha", "rega", "tique"]:
		_sons[n] = load("res://som/%s.wav" % n)
	for _i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_toca.append(p)


func faz(nome: String, varia := 0.05) -> void:
	if volume <= 0.01 or not _sons.has(nome):
		return
	var t := Time.get_ticks_msec()
	if t - int(_ultimo.get(nome, -999)) < 45:
		return
	_ultimo[nome] = t
	for p in _toca:
		if not p.playing:
			p.stream = _sons[nome]
			p.volume_db = linear_to_db(volume * volume)
			p.pitch_scale = randf_range(1 - varia, 1 + varia)
			p.play()
			return
