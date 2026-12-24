class_name Selector
extends CanvasLayer
## Lista de opciones con teclado o mando. "elegir" devuelve el índice, o -1 si se cancela.

signal elegido(indice: int)

var panel: PanelContainer
var caja: VBoxContainer
var titulo_l: Label
var botones: Array[Button] = []
var abierto: bool = false

func _ready() -> void:
	layer = 25
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Estilo.panel(0.96))
	panel.anchor_left = 0.62
	panel.anchor_right = 0.95
	panel.anchor_top = 0.08
	panel.anchor_bottom = 0.08
	panel.grow_vertical = Control.GROW_DIRECTION_END
	panel.visible = false
	add_child(panel)
	caja = VBoxContainer.new()
	caja.add_theme_constant_override("separation", 4)
	panel.add_child(caja)
	titulo_l = Label.new()
	titulo_l.add_theme_font_size_override("font_size", 24)
	titulo_l.add_theme_color_override("font_color", Color("#ffe070"))
	caja.add_child(titulo_l)

func elegir(titulo: String, opciones: Array, permitir_cancelar: bool = true) -> int:
	for b in botones:
		b.queue_free()
	botones.clear()
	titulo_l.text = titulo
	titulo_l.visible = titulo != ""
	for i in opciones.size():
		var b: Button = Button.new()
		b.text = str(opciones[i])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 24)
		b.add_theme_stylebox_override("normal", Estilo.boton(false))
		b.add_theme_stylebox_override("hover", Estilo.boton(true))
		b.add_theme_stylebox_override("pressed", Estilo.boton(true))
		b.add_theme_stylebox_override("focus", Estilo.boton(true))
		b.add_theme_color_override("font_color", Color("#e8f0ff"))
		b.add_theme_color_override("font_focus_color", Color("#ffffff"))
		b.focus_mode = Control.FOCUS_ALL
		var idx: int = i
		b.pressed.connect(func() -> void: _cerrar(idx))
		caja.add_child(b)
		botones.append(b)
	panel.visible = true
	await get_tree().process_frame
	abierto = true
	if botones.size() > 0:
		botones[0].grab_focus()
	var r: int = -1
	while true:
		var idx2: int = await elegido
		if idx2 >= -1:
			r = idx2
			break
	return r

func _cerrar(i: int) -> void:
	if not abierto:
		return
	abierto = false
	panel.visible = false
	elegido.emit(i)

func _process(_d: float) -> void:
	if abierto and (Input.is_action_just_pressed("cancelar") or Input.is_action_just_pressed("menu")):
		_cerrar(-1)
	if abierto and Input.is_action_just_pressed("aceptar"):
		for i in botones.size():
			if botones[i].has_focus():
				_cerrar(i)
				return
