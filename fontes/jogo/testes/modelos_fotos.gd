extends SceneTree
## Põe no jogo as miniaturas das casinhas prontas, recortadas pelas fotos (foto.sh <pasta> --quais=salas).
## Uso: -s testes/modelos_fotos.gd -- <pasta das fotos>

func _init() -> void:
	for id in ["aconchego", "neon", "sertao", "jardim", "vazia"]:
		var i := Image.load_from_file("%s/modelo_%s.png" % [OS.get_cmdline_user_args()[0], id])
		i.resize(302, 224, Image.INTERPOLATE_LANCZOS)
		i.save_png("res://arte/modelo_%s.png" % id)
	quit()
