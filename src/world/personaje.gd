class_name Personaje
extends Node3D
## Figura de persona hecha con formas simples (cuerpo, cabeza, pelo, ojos).

const PIEL: Array[String] = ["#f1c9a5", "#e0ac84", "#c68a62", "#8d5a3b"]
const ROPA: Array[String] = ["#e5484d", "#3a78c8", "#2fa05a", "#e8b030", "#8a4fd0", "#e8793a", "#2aa8b8", "#d65a9a", "#5a6a7a", "#9a6a3a"]
const PELO: Array[String] = ["#2a1a10", "#6a3a1a", "#c8a030", "#a83a2a", "#3a3a4a", "#d8d0c0"]

var cuerpo: Node3D
var dir_visual: Vector2i = Vector2i(0, 1)
var _t: float = 0.0
var caminando: bool = false

static func crear(variante: int, color_ropa: String = "", color_pelo: String = "") -> Personaje:
	var p: Personaje = Personaje.new()
	p._armar(variante, color_ropa, color_pelo)
	return p

func _armar(v: int, ropa_hex: String, pelo_hex: String) -> void:
	cuerpo = Node3D.new()
	add_child(cuerpo)
	var piel: Color = Color(PIEL[v % PIEL.size()])
	var ropa: Color = Color(ropa_hex) if ropa_hex != "" else Color(ROPA[v % ROPA.size()])
	var pelo: Color = Color(pelo_hex) if pelo_hex != "" else Color(PELO[(v * 3 + 1) % PELO.size()])
	var c: Constructor = Constructor.new()
	c.caja(Vector3(0, 0.22, 0), Vector3(0.3, 0.44, 0.22), ropa.darkened(0.35))        # piernas
	c.caja(Vector3(0, 0.6, 0), Vector3(0.4, 0.4, 0.26), ropa)                          # torso
	c.caja(Vector3(-0.26, 0.6, 0), Vector3(0.1, 0.34, 0.14), ropa.darkened(0.1))      # brazos
	c.caja(Vector3(0.26, 0.6, 0), Vector3(0.1, 0.34, 0.14), ropa.darkened(0.1))
	c.esfera(Vector3(0, 0.98, 0), Vector3(0.23, 0.24, 0.23), piel)                      # cabeza
	c.esfera(Vector3(0, 1.06, -0.03), Vector3(0.25, 0.2, 0.25), pelo)                   # pelo
	c.caja(Vector3(-0.08, 0.98, 0.2), Vector3(0.05, 0.07, 0.03), Color("#1a1a22"))    # ojos
	c.caja(Vector3(0.08, 0.98, 0.2), Vector3(0.05, 0.07, 0.03), Color("#1a1a22"))
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = c.malla()
	mi.material_override = Constructor.material_vertices(0.8)
	cuerpo.add_child(mi)
	var sombra: MeshInstance3D = MeshInstance3D.new()
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(0.7, 0.7)
	sombra.mesh = q
	sombra.rotation_degrees = Vector3(-90, 0, 0)
	sombra.position = Vector3(0, 0.02, 0)
	var sm: StandardMaterial3D = StandardMaterial3D.new()
	sm.albedo_color = Color(0, 0, 0, 0.3)
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sombra.material_override = sm
	sombra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sombra)

func mirar(d: Vector2i) -> void:
	if d == Vector2i.ZERO:
		return
	dir_visual = d
	cuerpo.rotation.y = atan2(float(d.x), float(d.y))

func _process(delta: float) -> void:
	_t += delta
	if caminando:
		cuerpo.position.y = absf(sin(_t * 14.0)) * 0.07
	else:
		cuerpo.position.y = lerpf(cuerpo.position.y, sin(_t * 2.0) * 0.012, 0.2)
