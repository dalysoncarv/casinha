class_name Barrinha
extends PanelContainer
## Botões que aparecem perto do móvel escolhido: girar, cor, acender, duplicar e guardar.

signal recado(texto: String)

var casa: Casa
var area := Rect2()                 ## onde ela pode ficar
var _luz: Button
var _nome: Label
var _cores: PanelContainer
var _paleta: Paleta
var _id := -1
var _mao := false


func _init() -> void:
	name = "Barrinha"
	add_theme_stylebox_override("panel", _fundo())
	var c := Tema.coluna(2)
	add_child(c)
	_nome = Tema.rotulo("", 12, Tema.FRACO, true)
	_nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(_nome)
	var l := Tema.linha(1)
	c.add_child(l)
	var faz := func(icone: String, dica: String, acao: Callable) -> Button:
		var b := Tema.botao("", icone, "Fino", dica)
		b.name = icone
		b.pressed.connect(acao)
		l.add_child(b)
		return b
	faz.call("girar", "Girar (R)", func() -> void: casa.gira_item(_id))
	faz.call("cor", "Trocar a cor", _abre_cores)
	_luz = faz.call("lampada", "Acender ou apagar", func() -> void: casa.acende(_id))
	faz.call("duplicar", "Fazer outro igual (Ctrl+D)", func() -> void: casa.duplica_item(_id))
	faz.call("guardar", "Guardar na caixa (Del)", func() -> void: casa.guarda(_id))
	_cores = PanelContainer.new()
	_cores.add_theme_stylebox_override("panel", _fundo())
	_cores.top_level = true
	_cores.visible = false
	add_child(_cores)
	_paleta = Paleta.new(Dados.PALETA)
	_paleta.custom_minimum_size.x = 8 * 28
	_paleta.escolheu.connect(func(cor: String) -> void: casa.pinta_item(_id, cor))
	_cores.add_child(_paleta)
	visible = false


func _fundo() -> StyleBoxFlat:
	var s := Tema.caixa(Color(Tema.FUNDO, 0.96), 13, Tema.BORDA, 1, 6, 4)
	s.shadow_color = Color(0.06, 0.03, 0.14, 0.35)
	s.shadow_size = 8
	s.shadow_offset = Vector2(0, 3)
	return s


func _abre_cores() -> void:
	Som.faz("clique")
	_cores.visible = not _cores.visible
	_paleta.marca(casa.planta.pega(_id).get("c", ""))


func escolheu(id: int) -> void:
	if id != _id:
		_cores.visible = false
	_id = id
	var i := casa.planta.pega(id)
	if i.is_empty():
		_id = -1
		visible = false
		return
	_nome.text = Dados.tipo(i.t).nome
	_luz.visible = Dados.tipo(i.t).has("liga")
	_paleta.marca(i.c)
	reset_size()
	_segue()


func na_mao(sim: bool) -> void:
	_mao = sim
	_segue()


func _process(_dt: float) -> void:
	_segue()


func _segue() -> void:
	visible = _id >= 0 and not _mao and casa.decorando
	if not visible:
		_cores.visible = false
		return
	var r := casa.caixa_na_tela(_id)
	var p := Vector2(r.get_center().x - size.x / 2.0, r.position.y - size.y - 8)
	if p.y < area.position.y:
		p.y = minf(r.end.y + 8, area.end.y - size.y)
	p.x = clampf(p.x, area.position.x, maxf(area.end.x - size.x, area.position.x))
	p.y = clampf(p.y, area.position.y, maxf(area.end.y - size.y, area.position.y))
	position = p.round()
	if _cores.visible:
		var q := Vector2(p.x + size.x / 2.0 - _cores.size.x / 2.0, p.y - _cores.size.y - 6)
		if q.y < 4:
			q.y = p.y + size.y + 6
		q.x = clampf(q.x, area.position.x, maxf(area.end.x - _cores.size.x, area.position.x))
		_cores.global_position = q.round()


## o ponto está em cima da barrinha ou das cores?
func tem(p: Vector2) -> bool:
	return visible and (get_global_rect().has_point(p) or (_cores.visible and _cores.get_global_rect().has_point(p)))
