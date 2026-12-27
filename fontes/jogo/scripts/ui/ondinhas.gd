class_name Ondinhas
extends Control
## Três barrinhas que dançam enquanto a música toca.

func _init() -> void:
	custom_minimum_size = Vector2(16, 14)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_dt: float) -> void:
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for k in 3:
		var h := 4.0 + 8.0 * absf(sin(t * (3.1 + k * 0.9) + k * 1.7)) if Spotify.tocando() else 3.0
		draw_rect(Rect2(k * 5.5, size.y - h, 3.5, h), Tema.MENTA)
