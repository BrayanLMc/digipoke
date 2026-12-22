class_name Datos
extends RefCounted
## Carga los archivos JSON de la carpeta data/ y los guarda en memoria.

static var _cache: Dictionary = {}

static func cargar(nombre: String) -> Variant:
	if _cache.has(nombre):
		return _cache[nombre]
	var ruta: String = "res://data/%s.json" % nombre
	var f: FileAccess = FileAccess.open(ruta, FileAccess.READ)
	if f == null:
		push_error("No se pudo abrir " + ruta)
		return null
	var datos: Variant = JSON.parse_string(f.get_as_text())
	_cache[nombre] = datos
	return datos
