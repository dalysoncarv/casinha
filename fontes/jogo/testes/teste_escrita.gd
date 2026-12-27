extends BaseTeste
## Todos os scripts do jogo abrem sem erro de escrita.


func roda() -> void:
	_olha("res://scripts")


func _olha(p: String) -> void:
	for d in DirAccess.get_directories_at(p):
		_olha(p + "/" + d)
	for f in DirAccess.get_files_at(p):
		if f.ends_with(".gd"):
			var s: GDScript = load(p + "/" + f)
			ok(s != null and s.can_instantiate(), p + "/" + f)
