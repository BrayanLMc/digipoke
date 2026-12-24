class_name Constructor
extends RefCounted
## Arma mallas de baja resolución con color por vértice (cajas, pirámides, esferas).
## Así un mapa entero se dibuja con muy pocas llamadas y se ve limpio y suave.

var st: SurfaceTool = SurfaceTool.new()

func _init() -> void:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

func _v(p: Vector3, n: Vector3, c: Color) -> void:
	st.set_color(c)
	st.set_normal(n)
	st.add_vertex(p)

func tri(a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var n: Vector3 = (b - a).cross(c - a).normalized()
	_v(a, n, col)
	_v(b, n, col)
	_v(c, n, col)

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	tri(a, b, c, col)
	tri(a, c, d, col)

## Caja con la base en y = centro.y - tam.y/2. col_sup es el color de la cara de arriba.
func caja(centro: Vector3, tam: Vector3, col: Color, col_sup: Color = Color(0, 0, 0, 0)) -> void:
	var s: Vector3 = tam * 0.5
	var sup: Color = col if col_sup.a == 0.0 else col_sup
	var p: Vector3 = centro
	var a: Vector3 = p + Vector3(-s.x, -s.y, -s.z)
	var b: Vector3 = p + Vector3(s.x, -s.y, -s.z)
	var c: Vector3 = p + Vector3(s.x, -s.y, s.z)
	var d: Vector3 = p + Vector3(-s.x, -s.y, s.z)
	var e: Vector3 = p + Vector3(-s.x, s.y, -s.z)
	var f: Vector3 = p + Vector3(s.x, s.y, -s.z)
	var g: Vector3 = p + Vector3(s.x, s.y, s.z)
	var hh: Vector3 = p + Vector3(-s.x, s.y, s.z)
	quad(e, hh, g, f, sup)                      # arriba
	quad(d, c, g, hh, col.darkened(0.08))       # frente (+z)
	quad(b, a, e, f, col.darkened(0.2))         # atrás
	quad(a, d, hh, e, col.darkened(0.14))       # izquierda
	quad(c, b, f, g, col.darkened(0.14))        # derecha

## Pirámide de base rectangular (sirve para tejados, copas y hierba).
func piramide(base: Vector3, ancho: float, fondo: float, alto: float, col: Color) -> void:
	var x: float = ancho * 0.5
	var z: float = fondo * 0.5
	var a: Vector3 = base + Vector3(-x, 0, -z)
	var b: Vector3 = base + Vector3(x, 0, -z)
	var c: Vector3 = base + Vector3(x, 0, z)
	var d: Vector3 = base + Vector3(-x, 0, z)
	var t: Vector3 = base + Vector3(0, alto, 0)
	tri(d, c, t, col)
	tri(c, b, t, col.darkened(0.1))
	tri(b, a, t, col.darkened(0.2))
	tri(a, d, t, col.darkened(0.1))

## Esfera (o elipsoide) de pocas caras con normales suaves.
func esfera(centro: Vector3, radio: Vector3, col: Color, seg: int = 7, anillos: int = 5) -> void:
	for i in anillos:
		var a0: float = PI * float(i) / float(anillos)
		var a1: float = PI * float(i + 1) / float(anillos)
		for j in seg:
			var b0: float = TAU * float(j) / float(seg)
			var b1: float = TAU * float(j + 1) / float(seg)
			var p00: Vector3 = _punto(a0, b0)
			var p01: Vector3 = _punto(a0, b1)
			var p10: Vector3 = _punto(a1, b0)
			var p11: Vector3 = _punto(a1, b1)
			var arriba: float = 1.0 + (p00.y + p11.y) * 0.12
			var cc: Color = Color(col.r * arriba, col.g * arriba, col.b * arriba, 1.0)
			_tri_suave(centro, radio, p00, p10, p11, cc)
			_tri_suave(centro, radio, p00, p11, p01, cc)

func _punto(a: float, b: float) -> Vector3:
	return Vector3(sin(a) * cos(b), cos(a), sin(a) * sin(b))

func _tri_suave(centro: Vector3, radio: Vector3, a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	for p in [a, b, c]:
		var pv: Vector3 = p
		_v(centro + pv * radio, (pv / radio).normalized(), col)

func malla() -> ArrayMesh:
	return st.commit()

static func material_vertices(rugoso: float = 0.92) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = rugoso
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m
