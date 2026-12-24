class_name Dialogo
extends CanvasLayer
## Caja de texto de abajo: escribe letra a letra; "aceptar" avanza.

signal avanzar

var panel: PanelContainer
var nombre_l: Label
var texto_l: RichTextLabel
var flecha: Label
var escribiendo: bool = false
var abierto_en: int = -1
var activo: bool = false
var ignorar_en: int = -1

func _ready() -> void:
	layer = 20
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Estilo.panel())
	panel.anchor_left = 0.08
	panel.anchor_right = 0.92
	panel.anchor_top = 0.74
	panel.anchor_bottom = 0.95
	panel.visible = false
	add_child(panel)
	var caja: VBoxContainer = VBoxContainer.new()
	panel.add_child(caja)
	nombre_l = Label.new()
	nombre_l.add_theme_font_size_override("font_size", 22)
	nombre_l.add_theme_color_override("font_color", Color("#ffe070"))
	caja.add_child(nombre_l)
	texto_l = RichTextLabel.new()
	texto_l.bbcode_enabled = true
	texto_l.fit_content = false
	texto_l.scroll_active = false
	texto_l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	texto_l.add_theme_font_size_override("normal_font_size", 26)
	texto_l.add_theme_color_override("default_color", Color("#f4f8ff"))
	caja.add_child(texto_l)
	flecha = Label.new()
	flecha.text = "▼"
	flecha.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	flecha.add_theme_color_override("font_color", Color("#ffe070"))
	caja.add_child(flecha)

func _process(_d: float) -> void:
	if not activo:
		return
	flecha.visible = not escribiendo and int(Time.get_ticks_msec() / 350) % 2 == 0
	if Engine.get_process_frames() == abierto_en or Engine.get_process_frames() == ignorar_en:
		return
	if Input.is_action_just_pressed("aceptar") or Input.is_action_just_pressed("cancelar"):
		avanzar.emit()

## Muestra varias líneas, una tras otra. Se usa con await.
func decir(lineas: Array, nombre: String = "") -> void:
	activo = true
	panel.visible = true
	nombre_l.text = nombre
	nombre_l.visible = nombre != ""
	abierto_en = Engine.get_process_frames()
	for l in lineas:
		var txt: String = str(l)
		texto_l.text = txt
		texto_l.visible_characters = 0
		escribiendo = true
		var total: int = texto_l.get_total_character_count()
		var t: float = 0.0
		while escribiendo and texto_l.visible_characters < total:
			var dt: float = get_process_delta_time()
			t += dt * 55.0
			texto_l.visible_characters = mini(total, int(t))
			var r: int = await _siguiente_cuadro_o_aceptar()
			if r == 1:
				ignorar_en = Engine.get_process_frames()
				break
		texto_l.visible_characters = -1
		escribiendo = false
		await avanzar
	panel.visible = false
	activo = false

## 0 = pasó un cuadro; 1 = el jugador pidió completar el texto.
func _siguiente_cuadro_o_aceptar() -> int:
	await get_tree().process_frame
	if Engine.get_process_frames() != abierto_en and (Input.is_action_just_pressed("aceptar") or Input.is_action_just_pressed("cancelar")):
		return 1
	return 0

## Para capturas: muestra el texto completo sin esperar.
func mostrar_fijo(lineas: Array, nombre: String = "") -> void:
	activo = false
	panel.visible = true
	nombre_l.text = nombre
	nombre_l.visible = nombre != ""
	texto_l.text = str(lineas[0])
	texto_l.visible_characters = -1
	flecha.visible = true

func ocultar() -> void:
	panel.visible = false
	activo = false
