class_name Mundo
extends Node3D
## Convierte un Mapa (letras) en un escenario 3D con luz, sombras y niebla.

const ALTO_MURO: float = 1.5

var mapa: Mapa
var entorno: Environment
var sol: DirectionalLight3D
var nodos_entidad: Dictionary = {}   # clave "x,y" original -> Node3D
var luces: Array[OmniLight3D] = []

func construir(m: Mapa, hora: int = 0) -> void:
	for h in get_children():
		remove_child(h)
		h.queue_free()
	nodos_entidad.clear()
	luces.clear()
	mapa = m
	_ambiente(hora)
	_suelo()
	_relieve()
	_edificios()
	_entidades()

func _ambiente(hora: int) -> void:
	entorno = Environment.new()
	var cielo: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	var cols: Array = [["#4f86d6", "#cfe6ff"], ["#e8794a", "#ffd2a0"], ["#101a3a", "#2a3a6a"]]
	var par: Array = cols[clampi(hora, 0, 2)]
	cielo.sky_top_color = Color(par[0])
	cielo.sky_horizon_color = Color(par[1])
	cielo.ground_horizon_color = Color(par[1])
	cielo.ground_bottom_color = Tiles.color_hierba(mapa.zona).darkened(0.3)
	var sky: Sky = Sky.new()
	sky.sky_material = cielo
	entorno.background_mode = Environment.BG_SKY
	entorno.sky = sky
	entorno.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	entorno.ambient_light_energy = [0.5, 0.45, 0.3][clampi(hora, 0, 2)]
	entorno.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	entorno.glow_enabled = true
	entorno.glow_intensity = 0.3
	entorno.fog_enabled = true
	entorno.fog_light_color = Color(par[1])
	entorno.fog_density = 0.004
	entorno.adjustment_enabled = true
	entorno.adjustment_saturation = 1.15
	entorno.adjustment_contrast = 1.05
	var we: WorldEnvironment = WorldEnvironment.new()
	we.environment = entorno
	add_child(we)
	sol = DirectionalLight3D.new()
	sol.rotation_degrees = [Vector3(-52, -35, 0), Vector3(-22, -60, 0), Vector3(-50, 30, 0)][clampi(hora, 0, 2)]
	sol.light_color = [Color("#fff1d6"), Color("#ffb070"), Color("#7a8aff")][clampi(hora, 0, 2)]
	sol.light_energy = [1.15, 1.0, 0.35][clampi(hora, 0, 2)]
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 40.0
	add_child(sol)

func _mat_suelo() -> StandardMaterial3D:
	return Constructor.material_vertices(0.95)

func _suelo() -> void:
	var c: Constructor = Constructor.new()
	var agua: Constructor = Constructor.new()
	var zona: int = mapa.zona
	var base: Color = Tiles.color_hierba(zona)
	var interior: bool = mapa.interior
	for y in mapa.h:
		for x in mapa.w:
			var ch: String = mapa.celda(x, y)
			var r: float = Tiles.ruido(x, y)
			var col: Color
			if interior:
				col = Color("#b88a58") if ch != "r" else Color("#b8484a")
				col = col.darkened(0.08 * r)
				if (x + y) % 2 == 0:
					col = col.darkened(0.05)
			else:
				match ch:
					"=":
						col = Color("#d6bd88").darkened(0.08 * r)
					"+":
						col = Color("#b9b8c0").darkened(0.1 * r)
						if (x + y) % 2 == 0:
							col = col.darkened(0.04)
					":":
						col = Color("#8a8076").darkened(0.12 * r)
					"\"":
						col = base.darkened(0.2 + 0.08 * r)
					"~":
						col = Color("#7a6a4a")
					_:
						col = base.lightened(0.05 * r).darkened(0.07 * (1.0 - r))
			var y0: float = 0.0
			if ch == "~" or ch == "b":
				y0 = -0.35
				agua.quad(Vector3(x, -0.12, y), Vector3(x, -0.12, y + 1), Vector3(x + 1, -0.12, y + 1), Vector3(x + 1, -0.12, y), Color("#3a86d8"))
			c.quad(Vector3(x, y0, y), Vector3(x, y0, y + 1), Vector3(x + 1, y0, y + 1), Vector3(x + 1, y0, y), col)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = c.malla()
	mi.material_override = _mat_suelo()
	add_child(mi)
	var mw: ArrayMesh = agua.malla()
	if mw.get_surface_count() > 0:
		var wi: MeshInstance3D = MeshInstance3D.new()
		wi.mesh = mw
		var wm: StandardMaterial3D = Constructor.material_vertices(0.12)
		wm.metallic = 0.35
		wm.metallic_specular = 0.8
		wm.albedo_color = Color(1, 1, 1, 0.82)
		wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		wi.material_override = wm
		wi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(wi)

func _relieve() -> void:
	var c: Constructor = Constructor.new()
	var zona: int = mapa.zona
	var hierba: Color = Tiles.color_hierba(zona)
	var muro: Color = Tiles.color_muro(zona)
	var puertas: Dictionary = {}
	for i in mapa.casas.size():
		var cs: Array = mapa.casas[i]
		puertas["%d,%d" % [int(cs[0]) + (int(cs[2]) >> 1), int(cs[1]) + int(cs[3]) - 1]] = true
	for y in mapa.h:
		for x in mapa.w:
			var ch: String = mapa.celda(x, y)
			var r: float = Tiles.ruido(x, y, 3)
			var cx: float = x + 0.5
			var cz: float = y + 0.5
			if mapa.interior:
				_interior(c, ch, x, y, cx, cz, r)
				continue
			if puertas.has("%d,%d" % [x, y]) or ch == "H":
				continue
			match ch:
				"A":
					c.caja(Vector3(cx, 0.35, cz), Vector3(0.22, 0.7, 0.22), Color("#6a4420"))
					var copa: Color = hierba.darkened(0.35).lightened(0.1 * r)
					c.esfera(Vector3(cx, 1.15, cz), Vector3(0.62, 0.55, 0.62), copa)
					c.esfera(Vector3(cx + 0.1, 1.55, cz - 0.05), Vector3(0.42, 0.38, 0.42), copa.lightened(0.12))
				"r":
					c.esfera(Vector3(cx, 0.18, cz), Vector3(0.42, 0.3, 0.38), Color("#8a8a92").lightened(0.1 * r), 6, 4)
				"#":
					var alto: float = ALTO_MURO + 0.5 * r
					c.caja(Vector3(cx, alto * 0.5, cz), Vector3(1.0, alto, 1.0), muro.lightened(0.1 * r), muro.lightened(0.25))
				"\"":
					for k in 4:
						var ox: float = (Tiles.ruido(x, y, 10 + k) - 0.5) * 0.7
						var oz: float = (Tiles.ruido(x, y, 20 + k) - 0.5) * 0.7
						c.piramide(Vector3(cx + ox, 0.0, cz + oz), 0.28, 0.28, 0.55 + 0.2 * r, hierba.darkened(0.1 + 0.05 * k))
				";":
					for k in 3:
						var fx: float = (Tiles.ruido(x, y, 30 + k) - 0.5) * 0.7
						var fz: float = (Tiles.ruido(x, y, 40 + k) - 0.5) * 0.7
						var cols: Array = ["#ff6a8a", "#ffe070", "#ffffff", "#b88aff"]
						c.caja(Vector3(cx + fx, 0.07, cz + fz), Vector3(0.1, 0.14, 0.1), Color(cols[int(Tiles.ruido(x, y, 50 + k) * 4.0) % 4]))
				"b":
					c.caja(Vector3(cx, -0.04, cz), Vector3(1.0, 0.1, 1.0), Color("#a87848").lightened(0.06 * r), Color("#c89a62"))
				"~", ".", "=", "+", ":":
					pass
				_:
					_prop(c, ch, x, y, cx, cz, r, muro)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = c.malla()
	mi.material_override = Constructor.material_vertices(0.85)
	add_child(mi)

func _interior(c: Constructor, ch: String, x: int, y: int, cx: float, cz: float, r: float) -> void:
	var madera: Color = Color("#7a5230")
	match ch:
		"#":
			var alto: float = 2.3 if y < mapa.h - 1 else 0.35
			c.caja(Vector3(cx, alto * 0.5, cz), Vector3(1.0, alto, 1.0), Color("#e8dcc0").darkened(0.05 * r), Color("#8a7458"))
		"v":
			c.caja(Vector3(cx, 1.2, cz), Vector3(0.9, 0.7, 0.9), Color("#9ad0ea"), Color("#e8dcc0"))
		"k":
			c.caja(Vector3(cx, 0.5, cz), Vector3(0.9, 1.0, 0.7), madera, madera.lightened(0.2))
		"b":
			c.caja(Vector3(cx, 0.22, cz), Vector3(1.0, 0.44, 1.0), Color("#e8e0f0"), Color("#d65a7a"))
		"t":
			c.caja(Vector3(cx, 0.55, cz), Vector3(1.0, 0.1, 1.0), madera.lightened(0.15))
			c.caja(Vector3(cx, 0.27, cz), Vector3(0.2, 0.54, 0.2), madera.darkened(0.15))
		"p":
			c.caja(Vector3(cx, 0.15, cz), Vector3(0.36, 0.3, 0.36), Color("#b06a3a"))
			c.esfera(Vector3(cx, 0.55, cz), Vector3(0.38, 0.34, 0.38), Color("#3a9a4a"))
		"r", ".", "D", "":
			pass
		_:
			c.caja(Vector3(cx, 0.45, cz), Vector3(0.85, 0.9, 0.85), Color.from_hsv(Tiles.ruido(x, y, 7), 0.35, 0.8), Color("#f0e4c8"))

func _prop(c: Constructor, ch: String, x: int, y: int, cx: float, cz: float, r: float, muro: Color) -> void:
	match ch:
		"k":
			c.caja(Vector3(cx, 0.28, cz), Vector3(0.9, 0.12, 0.35), Color("#a87848"))
			c.caja(Vector3(cx, 0.5, cz - 0.15), Vector3(0.9, 0.3, 0.06), Color("#8a6030"))
		"l":
			c.caja(Vector3(cx, 0.9, cz), Vector3(0.08, 1.8, 0.08), Color("#2c2c3a"))
			c.esfera(Vector3(cx, 1.85, cz), Vector3(0.18, 0.18, 0.18), Color("#fff0b0"), 6, 4)
			var luz: OmniLight3D = OmniLight3D.new()
			luz.position = Vector3(cx, 1.8, cz)
			luz.omni_range = 4.5
			luz.light_energy = 0.0
			luz.light_color = Color("#ffe0a0")
			add_child(luz)
			luces.append(luz)
		"F", "y", "C":
			var col: Color = {"F": Color("#e870a0"), "y": Color("#2c7a38"), "C": Color("#8a6030")}[ch]
			c.caja(Vector3(cx, 0.25, cz), Vector3(0.9, 0.5, 0.9), col, col.lightened(0.3))
		"V":
			c.caja(Vector3(cx, 0.8, cz), Vector3(0.8, 1.6, 0.7), Color("#e5484d"), Color("#ff7a7a"))
			c.caja(Vector3(cx, 1.0, cz + 0.32), Vector3(0.5, 0.7, 0.04), Color("#9affea"))
		"m":
			c.caja(Vector3(cx, 0.35, cz), Vector3(0.95, 0.7, 0.7), Color("#8a6030"), Color("#e8b030"))
			c.piramide(Vector3(cx, 0.9, cz), 1.1, 0.9, 0.35, Color("#e5484d"))
		"E":
			c.caja(Vector3(cx, 0.4, cz), Vector3(0.1, 0.8, 0.1), Color("#6a4420"))
			c.caja(Vector3(cx, 0.85, cz), Vector3(0.7, 0.4, 0.08), Color("#3a78c8"), Color("#5a98e8"))
		"S":
			c.caja(Vector3(cx, 0.25, cz), Vector3(0.7, 0.5, 0.7), Color("#9a96a8"))
			c.esfera(Vector3(cx, 0.9, cz), Vector3(0.3, 0.4, 0.3), Color("#bab6c8"))
		"$":
			c.caja(Vector3(cx, 0.2, cz), Vector3(0.95, 0.4, 0.95), Color("#aab0c0"), Color("#5aa8e8"))
			c.caja(Vector3(cx, 0.6, cz), Vector3(0.14, 0.6, 0.14), Color("#c8d0e0"))
		"B":
			c.caja(Vector3(cx, 0.3, cz), Vector3(0.9, 0.12, 0.45), Color("#a87848"))
		"Q":
			c.caja(Vector3(cx, 0.45, cz), Vector3(1.0, 0.9, 0.2), Color("#d8b030"), Color("#f0d050"))
		"D":
			c.caja(Vector3(cx, 0.9, cz), Vector3(0.9, 1.8, 0.9), Color("#1a1a22"))
		_:
			# pilares de santuario, estatuas y demás letras especiales
			var tono: Color = Color.from_hsv(fmod(Tiles.ruido(ch.unicode_at(0), 1) * 3.0, 1.0), 0.25, 0.85)
			c.caja(Vector3(cx, 0.9, cz), Vector3(0.6, 1.8, 0.6), tono, tono.lightened(0.3))

func _color_edificio(letra: String, i: int) -> Array:
	var z: int = maxi(0, mapa.zona)
	match letra:
		"P":
			return [Color("#f4efe8"), Color("#e5484d")]
		"T":
			return [Color("#e8f0fa"), Color("#3a78c8")]
		"L":
			return [Color("#eaf0fa"), Color("#7a8aa8")]
		"G", "B":
			return [Color("#d8d0c0"), Color("#8a4fd0")]
	var cuerpo: Color = Color.from_hsv(fmod(0.06 + 0.11 * float(i) + 0.02 * float(z), 1.0), 0.2, 0.96)
	var techo: Color = Color.from_hsv(fmod(0.02 + 0.17 * float(i), 1.0), 0.55, 0.78)
	return [cuerpo, techo]

func _edificios() -> void:
	if mapa.interior:
		return
	var c: Constructor = Constructor.new()
	for i in mapa.casas.size():
		var cs: Array = mapa.casas[i]
		var bx: int = int(cs[0])
		var by: int = int(cs[1])
		var bw: int = int(cs[2])
		var bh: int = int(cs[3])
		var letra: String = str(cs[4])
		var par: Array = _color_edificio(letra, i)
		var cuerpo: Color = par[0]
		var techo: Color = par[1]
		var alto: float = 1.9 if bw < 5 else 2.5
		var cx: float = bx + bw * 0.5
		var cz: float = by + bh * 0.5
		c.caja(Vector3(cx, alto * 0.5, cz), Vector3(bw - 0.1, alto, bh - 0.1), cuerpo, cuerpo.lightened(0.1))
		c.piramide(Vector3(cx, alto, cz), bw + 0.5, bh + 0.5, 0.9 + 0.1 * bw, techo)
		var dx: float = bx + (bw >> 1) + 0.5
		var dz: float = by + bh - 0.05
		c.caja(Vector3(dx, 0.55, dz), Vector3(0.62, 1.1, 0.08), Color("#5a3a1e"))
		c.caja(Vector3(dx + 0.18, 0.55, dz + 0.04), Vector3(0.07, 0.07, 0.04), Color("#ffd850"))
		for k in range(0, bw):
			var wx: float = bx + k + 0.5
			if absf(wx - dx) < 0.9:
				continue
			c.caja(Vector3(wx, 1.15, dz), Vector3(0.45, 0.5, 0.06), Color("#a8d8f0"))
			c.caja(Vector3(wx, 0.88, dz + 0.03), Vector3(0.55, 0.06, 0.1), techo.darkened(0.1))
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = c.malla()
	mi.material_override = Constructor.material_vertices(0.8)
	add_child(mi)

func _entidades() -> void:
	for i in mapa.entidades.size():
		var e: Dictionary = mapa.entidades[i]
		var n: Node3D = crear_nodo_entidad(e)
		if n == null:
			continue
		n.position = Vector3(float(e["x"]) + 0.5, 0.0, float(e["y"]) + 0.5)
		add_child(n)
		nodos_entidad[i] = n

static func crear_nodo_entidad(e: Dictionary) -> Node3D:
	var t: String = str(e.get("t", "npc"))
	match t:
		"npc", "rival", "lider", "jefe", "kai", "villano":
			var v: int = int(e.get("v", 0))
			var ropa: String = ""
			var pelo: String = ""
			if t == "lider":
				ropa = "#f2c230"
			elif t == "jefe":
				ropa = "#8a2a4a"
			elif t == "kai":
				ropa = "#2a3a6a"
				pelo = "#c8d0e8"
			elif t == "villano":
				ropa = "#2a2236"
				pelo = "#6a2a8a"
			var p: Personaje = Personaje.crear(v, ropa, pelo)
			var d: Array = e.get("d", [0, 1])
			p.mirar(Vector2i(int(d[0]), int(d[1])))
			return p
		"objeto", "baya", "cofre", "roca", "leyenda", "portal", "sello":
			return _objeto(t, e)
	return null

static func _objeto(t: String, e: Dictionary) -> Node3D:
	var n: Node3D = Node3D.new()
	var c: Constructor = Constructor.new()
	match t:
		"objeto":
			c.esfera(Vector3(0, 0.22, 0), Vector3(0.2, 0.2, 0.2), Color("#e5484d"), 8, 5)
			c.caja(Vector3(0, 0.22, 0), Vector3(0.42, 0.05, 0.42), Color("#f4f4f4"))
		"baya":
			c.esfera(Vector3(0, 0.3, 0), Vector3(0.34, 0.28, 0.34), Color("#3a9a4a"))
			for k in 5:
				var a: float = TAU * float(k) / 5.0
				c.esfera(Vector3(cos(a) * 0.25, 0.4 + 0.05 * (k % 2), sin(a) * 0.25), Vector3(0.07, 0.07, 0.07), Color(str(e.get("col", "#f0a030"))), 5, 3)
		"cofre":
			c.caja(Vector3(0, 0.22, 0), Vector3(0.7, 0.44, 0.5), Color("#8a5a2a"), Color("#a87038"))
			c.caja(Vector3(0, 0.3, 0.26), Vector3(0.7, 0.07, 0.04), Color("#e8c030"))
		"roca":
			c.esfera(Vector3(0, 0.38, 0), Vector3(0.48, 0.4, 0.46), Color("#8a8a92"), 7, 5)
		"leyenda":
			c.caja(Vector3(0, 0.1, 0), Vector3(1.2, 0.2, 1.2), Color("#c8c4d4"))
			c.esfera(Vector3(0, 1.0, 0), Vector3(0.45, 0.6, 0.45), Color("#ffe070"), 8, 6)
		"portal":
			c.caja(Vector3(0, 1.0, 0), Vector3(1.1, 2.0, 0.2), Color("#6a3ad0"), Color("#9a6aff"))
		"sello":
			c.caja(Vector3(0, 0.04, 0), Vector3(0.9, 0.08, 0.9), Color("#e8c030"))
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = c.malla()
	mi.material_override = Constructor.material_vertices(0.7)
	n.add_child(mi)
	return n

func quitar_entidad(i: int) -> void:
	if nodos_entidad.has(i):
		var n: Node3D = nodos_entidad[i]
		n.queue_free()
		nodos_entidad.erase(i)

func poner_luces(encendidas: bool) -> void:
	for l in luces:
		l.light_energy = 1.4 if encendidas else 0.0
