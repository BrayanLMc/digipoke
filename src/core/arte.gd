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

## Dibujo provisional para los Digipokes que todavía no tienen arte:
## un cuerpo redondo del color de su tipo, con ojos. Crece con la forma.
static func provisional(id: int, forma: int) -> Texture2D:
	var clave: String = "prov_%d_%d" % [id, forma]
	if _cache.has(clave):
		return _cache[clave]
	var vis: Dictionary = Datos.cargar("tipos_visual")
	var par: Array = vis.get(Reglas.tipo(id), vis["normal"])
	var base: Color = Color(str(par[1]))
	var claro: Color = Color(str(par[2]))
	var img: Image = Image.create(512, 512, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var rx: float = 170.0 + 22.0 * float(forma)
	var ry: float = 150.0 + 28.0 * float(forma)
	var cx: float = 256.0
	var cy: float = 512.0 - ry - 24.0
	for y in range(int(cy - ry) - 4, int(cy + ry) + 4):
		for x in range(int(cx - rx) - 4, int(cx + rx) + 4):
			var dx: float = (float(x) - cx) / rx
			var dy: float = (float(y) - cy) / ry
			var d: float = dx * dx + dy * dy
			if d > 1.0 or x < 0 or y < 0 or x >= 512 or y >= 512:
				continue
			var c: Color = base
			if dy > 0.1 and dx * dx + (dy - 0.45) * (dy - 0.45) < 0.28:
				c = claro
			c = c.lightened(0.12 * (1.0 - dy) * 0.5)
			if d > 0.9:
				c = c.darkened(0.45)
			img.set_pixel(x, y, c)
	# Cuernitos o crestas según la forma
	for k in range(forma + 1):
		var px: float = cx + (float(k) - float(forma) * 0.5) * 70.0
		for y in range(int(cy - ry) - 46, int(cy - ry) + 14):
			var ancho: float = maxf(0.0, (float(y) - (cy - ry - 46.0)) * 0.28)
			for x in range(int(px - ancho), int(px + ancho) + 1):
				if x >= 0 and x < 512 and y >= 0 and y < 512:
					img.set_pixel(x, y, base.darkened(0.25))
	# Ojos
	for lado in [-1.0, 1.0]:
		var ex: float = cx + lado * rx * 0.38
		var ey: float = cy - ry * 0.15
		for y in range(int(ey) - 26, int(ey) + 27):
			for x in range(int(ex) - 20, int(ex) + 21):
				var dx2: float = (float(x) - ex) / 20.0
				var dy2: float = (float(y) - ey) / 26.0
				if dx2 * dx2 + dy2 * dy2 <= 1.0:
					img.set_pixel(x, y, Color("#ffffff"))
					if dx2 * dx2 + (dy2 + 0.1) * (dy2 + 0.1) <= 0.35:
						img.set_pixel(x, y, Color("#1a1a2a"))
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_cache[clave] = tex
	return tex

## Arte real si existe; si no, el dibujo provisional.
static func textura_o_provisional(id: int, forma: int, espalda: bool = false) -> Texture2D:
	var t: Texture2D = textura(id, forma, espalda)
	if t != null:
		return t
	return provisional(id, forma)
