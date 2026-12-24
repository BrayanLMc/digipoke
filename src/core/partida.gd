class_name Partida
extends RefCounted
## Estado de la partida (dónde estás, qué llevas) y su guardado en user://.

const ARCHIVO: String = "user://partida.json"

static var mapa: String = "p"
static var x: int = 5
static var y: int = 11
static var dir: Vector2i = Vector2i(0, 1)
static var banderas: Dictionary = {}   # sucesos ya ocurridos (cofres abiertos, etc.)
static var inventario: Dictionary = {"pocion": 5, "bola": 10}
static var monedas: int = 300
static var medallas: int = 0
static var campeon: bool = false
static var pasos: int = 0
static var equipo: Array = []   # hasta 6 criaturas (ver Criatura)
static var caja: Array = []     # las que no caben en el equipo

static func nueva() -> void:
	mapa = "p"
	x = 5
	y = 11
	dir = Vector2i(0, 1)
	banderas = {}
	inventario = {"pocion": 5, "bola": 10}
	monedas = 300
	medallas = 0
	campeon = false
	pasos = 0
	equipo = []
	caja = []

static func curar_equipo() -> void:
	for d in equipo:
		d["ps"] = Criatura.ps_max(d)

static func hay_vivos() -> bool:
	for d in equipo:
		if int(d["ps"]) > 0:
			return true
	return false

static func agregar(d: Dictionary) -> String:
	if equipo.size() < 6:
		equipo.append(d)
		return "equipo"
	caja.append(d)
	return "caja"

static func marcar(clave: String) -> void:
	banderas[clave] = true

static func hecho(clave: String) -> bool:
	return banderas.has(clave)

static func dar(item: String, n: int = 1) -> void:
	inventario[item] = int(inventario.get(item, 0)) + n

static func a_dic() -> Dictionary:
	return {"mapa": mapa, "x": x, "y": y, "dir": [dir.x, dir.y], "banderas": banderas,
		"inventario": inventario, "monedas": monedas, "medallas": medallas,
		"campeon": campeon, "pasos": pasos, "equipo": equipo, "caja": caja}

static func desde_dic(d: Dictionary) -> void:
	mapa = str(d.get("mapa", "p"))
	x = int(d.get("x", 5))
	y = int(d.get("y", 11))
	var dd: Array = d.get("dir", [0, 1])
	dir = Vector2i(int(dd[0]), int(dd[1]))
	banderas = d.get("banderas", {})
	inventario = d.get("inventario", {})
	monedas = int(d.get("monedas", 0))
	medallas = int(d.get("medallas", 0))
	campeon = bool(d.get("campeon", false))
	pasos = int(d.get("pasos", 0))
	equipo = _enteros(d.get("equipo", []))
	caja = _enteros(d.get("caja", []))

static func guardar(ruta: String = ARCHIVO) -> bool:
	var f: FileAccess = FileAccess.open(ruta, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(a_dic()))
	return true

static func existe(ruta: String = ARCHIVO) -> bool:
	return FileAccess.file_exists(ruta)

static func cargar(ruta: String = ARCHIVO) -> bool:
	var f: FileAccess = FileAccess.open(ruta, FileAccess.READ)
	if f == null:
		return false
	var d: Variant = JSON.parse_string(f.get_as_text())
	if typeof(d) != TYPE_DICTIONARY:
		return false
	desde_dic(d)
	return true

## JSON devuelve números decimales: los convierte otra vez en enteros.
static func _enteros(lista: Array) -> Array:
	var r: Array = []
	for c in lista:
		var d: Dictionary = c
		d["id"] = int(d["id"])
		d["nivel"] = int(d["nivel"])
		d["ps"] = int(d["ps"])
		d["xp"] = int(d["xp"])
		r.append(d)
	return r
