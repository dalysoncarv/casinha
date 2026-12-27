class_name TelaBase
extends BaseTeste
## Mouse, teclado e atalhos para os testes que mexem no jogo inteiro, sem abrir janela.

var jogo: Node
var casa: Casa
var onde := Vector2.ZERO


func _mexe(p: Vector2, botao := 0) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	e.relative = p - onde
	e.button_mask = botao
	onde = p
	get_viewport().push_input(e, true)


func _botao(p: Vector2, desce: bool, qual := MOUSE_BUTTON_LEFT) -> void:
	var e := InputEventMouseButton.new()
	e.position = p
	e.global_position = p
	e.button_index = qual
	e.pressed = desce
	e.button_mask = (1 << (qual - 1)) if desce else 0
	get_viewport().push_input(e, true)


func _clica(p: Vector2) -> void:
	_mexe(p)
	await get_tree().process_frame
	_botao(p, true)
	await get_tree().process_frame
	_botao(p, false)
	await get_tree().process_frame


func _arrasta(a: Vector2, b: Vector2) -> void:
	_mexe(a)
	_botao(a, true)
	for k in range(1, 9):
		_mexe(a.lerp(b, k / 8.0), MOUSE_BUTTON_MASK_LEFT)
		await get_tree().process_frame
	_botao(b, false)
	await get_tree().process_frame


func _tecla(k: Key, ctrl := false, letra := "") -> void:
	for d in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.ctrl_pressed = ctrl
		e.pressed = d
		if letra != "":
			e.unicode = letra.unicode_at(0)
		get_viewport().push_input(e, true)
	await get_tree().process_frame


func _escreve(t: String) -> void:
	for c in t:
		await _tecla(KEY_A, false, c)


func _acha(nome: String, em: Node = null) -> Control:
	return (em if em else jogo.raiz).find_child(nome, true, false) as Control


func _clica_em(c: Control, texto := "") -> void:
	if c == null or not c.is_visible_in_tree():
		ok(false, "não achei na tela: " + texto)
		return
	# rola até aparecer
	var pai := c.get_parent()
	while pai:
		if pai is ScrollContainer:
			pai.ensure_control_visible(c)
			await get_tree().process_frame
			await get_tree().process_frame
		pai = pai.get_parent()
	await _clica(c.get_global_rect().get_center())


## um ponto da tela em que o clique cai neste móvel
func _ponto(id: int) -> Vector2:
	var r := casa.caixa_na_tela(id)
	for k in 600:
		var p := r.position + Vector2(fmod(k * 0.754877, 1.0), fmod(k * 0.569840, 1.0)) * r.size
		if casa.movel_em(casa.arte(p)) == id and casa.boneco_em(casa.arte(p)) == null:
			return p
	return Vector2.INF


func _do_tipo(t: String) -> Dictionary:
	for i in casa.planta.itens:
		if i.t == t:
			return i
	return {}


func _tela_de(x: float, y: float) -> Vector2:
	return casa.position + Dados.iso(x, y) * casa.scale.x


func _assenta() -> void:
	await espera(0.75)


func _quadros(n: int) -> void:
	for _k in n:
		await get_tree().process_frame


func abre_jogo() -> void:
	jogo = load("res://principal.tscn").instantiate()
	add_child(jogo)
	casa = jogo.casa
	await _assenta()
