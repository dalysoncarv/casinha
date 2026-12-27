class_name Capa
extends TextureRect
## Capa do disco inteira, com cantos arredondados. Enquanto não chega, mostra uma nota.

var url := ""
var _mat: ShaderMaterial


func _init(tam: float, raio: float) -> void:
	custom_minimum_size = Vector2(tam, tam)
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/cantos.gdshader")
	_mat.set_shader_parameter("tam", Vector2(tam, tam))
	_mat.set_shader_parameter("raio", raio)
	_mostra(null)


func poe(u: String) -> void:
	url = u
	_mostra(Spotify.capa(u) if u != "" else null)


func _mostra(t: Texture2D) -> void:
	texture = t if t else Icones.tex("musica")
	material = _mat if t else null
	modulate = Color.WHITE if t else Color(Tema.MENTA, 0.8)
