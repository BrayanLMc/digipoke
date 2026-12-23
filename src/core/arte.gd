class_name Arte
extends RefCounted
## Busca la imagen de un Digipoke. Orden: arte importado (ID_forma_nombre.png),
## y si no existe, el dibujo vectorial provisional (por nombre).

static var _cache: Dictionary = {}
static var _indice: Dictionary = {}

static func _normalizar(texto: String) -> String:
	var t: String = texto.to_lower()
	for par in [["á", "a"], ["é", "e"], ["í", "i"], ["ó", "o"], ["ú", "u"], ["ü", "u"], ["ñ", "n"]]:
		t = t.replace(par[0], par[1])
	var r: String = ""
	for c in t:
		r += c if (c >= "a" and c <= "z") or (c >= "0" and c <= "9") else "_"
	while r.contains("__"):
		r = r.replace("__", "_")
	return r.strip_edges().trim_prefix("_").trim_suffix("_")

static func _construir_indice() -> void:
	if not _indice.is_empty():
		return
	var d: DirAccess = DirAccess.open("res://art/digipokes")
	if d == null:
		return
	for f in d.get_files():
		var nombre: String = f.trim_suffix(".import")
		if nombre.ends_with(".png"):
			_indice[nombre.trim_suffix(".png")] = "res://art/digipokes/" + nombre

## Textura del Digipoke. "espalda" usa la vista trasera si existe.
static func textura(id: int, forma: int, espalda: bool = false) -> Texture2D:
	_construir_indice()
	var nombre: String = Reglas.especie(id)["n"][forma]
	var base: String = "%02d_%d_%s" % [id, forma, _normalizar(nombre)]
	var claves: Array = []
	if espalda:
		claves.append(base + "_espalda")
	claves.append(base)
	claves.append(_normalizar(nombre))  # dibujo vectorial provisional: brasito.png, flamarok.png…
	for k in claves:
		if _indice.has(k):
			if not _cache.has(k):
				_cache[k] = load(_indice[k])
			return _cache[k]
	return null
