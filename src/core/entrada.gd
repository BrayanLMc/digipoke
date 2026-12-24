class_name Entrada
extends RefCounted
## Teclas y mando: se registran por código para no depender de la configuración del editor.

static var listo: bool = false

static func _tecla(accion: String, tecla: Key) -> void:
	var e: InputEventKey = InputEventKey.new()
	e.physical_keycode = tecla
	InputMap.action_add_event(accion, e)

static func _boton(accion: String, boton: JoyButton) -> void:
	var e: InputEventJoypadButton = InputEventJoypadButton.new()
	e.button_index = boton
	InputMap.action_add_event(accion, e)

static func _eje(accion: String, eje: JoyAxis, valor: float) -> void:
	var e: InputEventJoypadMotion = InputEventJoypadMotion.new()
	e.axis = eje
	e.axis_value = valor
	InputMap.action_add_event(accion, e)

static func registrar() -> void:
	if listo:
		return
	listo = true
	for a in ["arriba", "abajo", "izquierda", "derecha", "aceptar", "cancelar", "correr", "menu"]:
		if not InputMap.has_action(a):
			InputMap.add_action(a, 0.4)
	_tecla("arriba", KEY_W)
	_tecla("arriba", KEY_UP)
	_boton("arriba", JOY_BUTTON_DPAD_UP)
	_eje("arriba", JOY_AXIS_LEFT_Y, -1.0)
	_tecla("abajo", KEY_S)
	_tecla("abajo", KEY_DOWN)
	_boton("abajo", JOY_BUTTON_DPAD_DOWN)
	_eje("abajo", JOY_AXIS_LEFT_Y, 1.0)
	_tecla("izquierda", KEY_A)
	_tecla("izquierda", KEY_LEFT)
	_boton("izquierda", JOY_BUTTON_DPAD_LEFT)
	_eje("izquierda", JOY_AXIS_LEFT_X, -1.0)
	_tecla("derecha", KEY_D)
	_tecla("derecha", KEY_RIGHT)
	_boton("derecha", JOY_BUTTON_DPAD_RIGHT)
	_eje("derecha", JOY_AXIS_LEFT_X, 1.0)
	_tecla("aceptar", KEY_Z)
	_tecla("aceptar", KEY_ENTER)
	_tecla("aceptar", KEY_SPACE)
	_tecla("aceptar", KEY_E)
	_boton("aceptar", JOY_BUTTON_A)
	_tecla("cancelar", KEY_X)
	_tecla("cancelar", KEY_BACKSPACE)
	_boton("cancelar", JOY_BUTTON_B)
	_tecla("correr", KEY_SHIFT)
	_boton("correr", JOY_BUTTON_X)
	_tecla("menu", KEY_ESCAPE)
	_tecla("menu", KEY_TAB)
	_boton("menu", JOY_BUTTON_START)

## Dirección de casilla pedida ahora mismo (sin diagonales), o (0,0).
static func direccion() -> Vector2i:
	var v: Vector2 = Input.get_vector("izquierda", "derecha", "arriba", "abajo")
	if v.length() < 0.5:
		return Vector2i.ZERO
	if absf(v.x) >= absf(v.y):
		return Vector2i(1 if v.x > 0.0 else -1, 0)
	return Vector2i(0, 1 if v.y > 0.0 else -1)
