class_name Mapa
extends RefCounted
## Un mapa del mundo cargado desde data/mapas/<id>.json.

var id: String = ""
var nombre: String = ""
var w: int = 0
var h: int = 0
var filas: PackedStringArray = PackedStringArray()
var interior: bool = false
var zona: int = 0
var entidades: Array = []
var casas: Array = []
var salidas: Dictionary = {}   # "x,y" -> {a, lado, req, salir, peaje, camp}
var llegada: Dictionary = {}   # id de origen -> [x, y]
var frente: Dictionary = {}    # índice de casa -> [x, y]
var carteles: Dictionary = {}  # "x,y" -> texto
var padre: String = ""

static var _cache: Dictionary = {}

static func ruta(id_mapa: String) -> String:
	return "res://data/mapas/%s.json" % id_mapa.replace(":", "_")

static func existe(id_mapa: String) -> bool:
	return FileAccess.file_exists(ruta(id_mapa))

static func cargar(id_mapa: String) -> Mapa:
	if _cache.has(id_mapa):
		return _cache[id_mapa]
	var f: FileAccess = FileAccess.open(ruta(id_mapa), FileAccess.READ)
	if f == null:
		push_error("Mapa inexistente: " + id_mapa)
		return null
	var d: Variant = JSON.parse_string(f.get_as_text())
	if typeof(d) != TYPE_DICTIONARY:
		push_error("Mapa dañado: " + id_mapa)
		return null
	var m: Mapa = Mapa.new()
	m._leer(d)
	_cache[id_mapa] = m
	return m

func _leer(d: Dictionary) -> void:
	id = str(d["id"])
	nombre = str(d.get("nombre", id))
	w = int(d["w"])
	h = int(d["h"])
	for fila in d["g"]:
		filas.append(str(fila))
	interior = int(d.get("int", 0)) == 1
	zona = int(d.get("z", 0)) if d.get("z", null) != null else 0
	entidades = d.get("E", [])
	casas = d.get("casas", [])
	salidas = d.get("pu", {})
	llegada = d.get("llegada", {})
	var fr: Variant = d.get("frente", {})
	if typeof(fr) == TYPE_ARRAY:
		for i in (fr as Array).size():
			if fr[i] != null:
				frente[str(i)] = fr[i]
	elif typeof(fr) == TYPE_DICTIONARY:
		frente = fr
	carteles = d.get("signs", {})
	padre = str(d.get("pad", ""))

func dentro(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < w and y < h

func celda(x: int, y: int) -> String:
	if not dentro(x, y):
		return ""
	return filas[y][x]

func solido(x: int, y: int) -> bool:
	return Tiles.solido(celda(x, y), interior)

func salida_en(x: int, y: int) -> Dictionary:
	var k: String = "%d,%d" % [x, y]
	if salidas.has(k):
		return salidas[k]
	return {}

## Índice de la casa cuya puerta está en (x, y), o -1.
func casa_en_puerta(x: int, y: int) -> int:
	for i in casas.size():
		var c: Array = casas[i]
		var px: int = int(c[0]) + (int(c[2]) >> 1)
		var py: int = int(c[1]) + int(c[3]) - 1
		if px == x and py == y:
			return i
	return -1

func cartel_en(x: int, y: int) -> String:
	var k: String = "%d,%d" % [x, y]
	return str(carteles.get(k, ""))

## Casilla de llegada al venir de otro mapa: [x, y].
func punto_llegada(desde: String, casa: int = -1) -> Vector2i:
	if casa >= 0 and frente.has(str(casa)):
		var f: Array = frente[str(casa)]
		return Vector2i(int(f[0]), int(f[1]))
	if llegada.has(desde):
		var l: Array = llegada[desde]
		return Vector2i(int(l[0]), int(l[1]))
	if llegada.size() > 0:
		var l2: Array = llegada.values()[0]
		return Vector2i(int(l2[0]), int(l2[1]))
	return Vector2i(w >> 1, h >> 1)

func entidad_en(x: int, y: int) -> Dictionary:
	for e in entidades:
		if int(e.get("x", -99)) == x and int(e.get("y", -99)) == y:
			return e
	return {}
