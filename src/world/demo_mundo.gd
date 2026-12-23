extends Node3D
## Demostración del mundo 2.5D: un pueblo con luces, sombras, niebla y brillo.
## Sirve para decidir el aspecto antes de construir los mapas reales.

var sol: DirectionalLight3D
var entorno: Environment
var luces_calle: Array[OmniLight3D] = []
var cam: Camera3D

func _ready() -> void:
	_entorno()
	_terreno()
	_pueblo()
	_arboles()
	_personajes()
	_camara()
	_hora(0.0)

func _mat(color: Color, rugosidad: float = 0.9, emision: Color = Color.BLACK, energia: float = 0.0) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rugosidad
	if energia > 0.0:
		m.emission_enabled = true
		m.emission = emision
		m.emission_energy_multiplier = energia
	return m

func _caja(pos: Vector3, tam: Vector3, mat: Material, padre: Node = self) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = tam
	mi.mesh = bm
	mi.position = pos
	mi.material_override = mat
	padre.add_child(mi)
	return mi

func _entorno() -> void:
	entorno = Environment.new()
	var cielo: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	cielo.sky_top_color = Color("#4f86d6")
	cielo.sky_horizon_color = Color("#cfe6ff")
	cielo.ground_horizon_color = Color("#cfe6ff")
	cielo.ground_bottom_color = Color("#6f9a78")
	var sky: Sky = Sky.new()
	sky.sky_material = cielo
	entorno.background_mode = Environment.BG_SKY
	entorno.sky = sky
	entorno.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	entorno.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	entorno.glow_enabled = true
	entorno.glow_intensity = 0.35
	entorno.glow_bloom = 0.0
	entorno.fog_enabled = true
	entorno.fog_light_color = Color("#dbeaff")
	entorno.fog_density = 0.0015
	entorno.adjustment_enabled = true
	entorno.adjustment_saturation = 1.18
	entorno.adjustment_contrast = 1.06
	var we: WorldEnvironment = WorldEnvironment.new()
	we.environment = entorno
	add_child(we)
	sol = DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-52, -38, 0)
	sol.shadow_enabled = true
	sol.light_energy = 0.85
	sol.directional_shadow_max_distance = 80.0
	add_child(sol)

func _terreno() -> void:
	var suelo: MeshInstance3D = MeshInstance3D.new()
	var pl: PlaneMesh = PlaneMesh.new()
	pl.size = Vector2(120, 120)
	suelo.mesh = pl
	suelo.material_override = _mat(Color("#5fae5a"), 1.0)
	add_child(suelo)
	# Camino de piedra en cruz
	var piedra: StandardMaterial3D = _mat(Color("#d8c9a6"), 0.95)
	_caja(Vector3(0, 0.02, 0), Vector3(5, 0.04, 70), piedra)
	_caja(Vector3(0, 0.02, 4), Vector3(60, 0.04, 5), piedra)
	# Plaza redonda con fuente
	var plaza: MeshInstance3D = MeshInstance3D.new()
	var cil: CylinderMesh = CylinderMesh.new()
	cil.top_radius = 6.0
	cil.bottom_radius = 6.0
	cil.height = 0.08
	plaza.mesh = cil
	plaza.position = Vector3(0, 0.04, 4)
	plaza.material_override = _mat(Color("#e6d9b8"), 0.9)
	add_child(plaza)
	var fuente: MeshInstance3D = MeshInstance3D.new()
	var fc: CylinderMesh = CylinderMesh.new()
	fc.top_radius = 1.6
	fc.bottom_radius = 1.9
	fc.height = 0.7
	fuente.mesh = fc
	fuente.position = Vector3(0, 0.4, 4)
	fuente.material_override = _mat(Color("#b9b3a4"), 0.7)
	add_child(fuente)
	var agua: MeshInstance3D = MeshInstance3D.new()
	var ac: CylinderMesh = CylinderMesh.new()
	ac.top_radius = 1.4
	ac.bottom_radius = 1.4
	ac.height = 0.05
	agua.mesh = ac
	agua.position = Vector3(0, 0.72, 4)
	agua.material_override = _mat(Color("#4aa8f0"), 0.1, Color("#3a98e8"), 0.6)
	add_child(agua)

func _casa(pos: Vector3, ancho: float, fondo: float, alto: float, pared: Color, techo: Color, giro: float = 0.0) -> void:
	var raiz: Node3D = Node3D.new()
	raiz.position = pos
	raiz.rotation_degrees.y = giro
	add_child(raiz)
	_caja(Vector3(0, alto / 2.0, 0), Vector3(ancho, alto, fondo), _mat(pared, 0.9), raiz)
	# Techo a dos aguas con prisma triangular
	var prisma: PrismMesh = PrismMesh.new()
	prisma.size = Vector3(ancho + 0.9, 1.9, fondo + 0.9)
	var t: MeshInstance3D = MeshInstance3D.new()
	t.mesh = prisma
	t.position = Vector3(0, alto + 0.95, 0)
	t.material_override = _mat(techo, 0.8)
	raiz.add_child(t)
	# Puerta y ventanas con luz cálida
	_caja(Vector3(0, 0.95, fondo / 2.0 + 0.03), Vector3(1.1, 1.9, 0.08), _mat(Color("#5a3a1c"), 0.8), raiz)
	var luz_v: StandardMaterial3D = _mat(Color("#ffe9a8"), 0.3, Color("#ffcf6a"), 0.5)
	for dx in [-ancho * 0.3, ancho * 0.3]:
		_caja(Vector3(dx, alto * 0.55, fondo / 2.0 + 0.03), Vector3(0.9, 0.9, 0.08), luz_v, raiz)
		_caja(Vector3(dx, alto * 0.55 - 0.55, fondo / 2.0 + 0.1), Vector3(1.1, 0.12, 0.2), _mat(Color("#6a4420"), 0.9), raiz)
	# Chimenea
	_caja(Vector3(ancho * 0.28, alto + 1.5, -fondo * 0.15), Vector3(0.6, 1.4, 0.6), _mat(Color("#7a3c2c"), 0.9), raiz)

func _pueblo() -> void:
	_casa(Vector3(-10, 0, -2), 6.0, 5.0, 3.4, Color("#e8d4a8"), Color("#c8503a"), 8)
	_casa(Vector3(10, 0, -3), 6.0, 5.0, 3.4, Color("#cfe0ee"), Color("#3a6fb8"), -8)
	_casa(Vector3(-11, 0, 11), 5.0, 5.0, 3.0, Color("#f0dcc0"), Color("#4a9a58"), -14)
	_casa(Vector3(11, 0, 12), 7.0, 5.5, 3.6, Color("#e0c8a0"), Color("#8a4a2a"), 12)
	# Centro Digipoke (más grande, techo rojo y puerta central)
	_casa(Vector3(0, 0, -14), 11.0, 7.0, 4.4, Color("#fbe8e0"), Color("#e04848"), 0)
	var cruz: MeshInstance3D = MeshInstance3D.new()
	var cm: SphereMesh = SphereMesh.new()
	cm.radius = 0.9
	cm.height = 1.8
	cruz.mesh = cm
	cruz.position = Vector3(0, 7.2, -10.2)
	cruz.material_override = _mat(Color("#ff5a4a"), 0.3, Color("#ff3a2a"), 1.4)
	add_child(cruz)
	# Farolas con luz real
	for p in [Vector3(-3.4, 0, 8), Vector3(3.4, 0, 8), Vector3(-3.4, 0, -4), Vector3(3.4, 0, -4), Vector3(-7, 0, 4), Vector3(7, 0, 4)]:
		_caja(p + Vector3(0, 1.6, 0), Vector3(0.14, 3.2, 0.14), _mat(Color("#2a2c3a"), 0.6))
		var bulbo: MeshInstance3D = MeshInstance3D.new()
		var sm: SphereMesh = SphereMesh.new()
		sm.radius = 0.28
		sm.height = 0.56
		bulbo.mesh = sm
		bulbo.position = p + Vector3(0, 3.3, 0)
		bulbo.material_override = _mat(Color("#fff0c0"), 0.2, Color("#ffd878"), 2.0)
		add_child(bulbo)
		var ol: OmniLight3D = OmniLight3D.new()
		ol.position = p + Vector3(0, 3.2, 0)
		ol.light_color = Color("#ffd488")
		ol.omni_range = 9.0
		ol.light_energy = 0.0
		ol.shadow_enabled = false
		add_child(ol)
		luces_calle.append(ol)

func _arbol(pos: Vector3, escala: float, tono: float) -> void:
	var tronco: MeshInstance3D = MeshInstance3D.new()
	var tm: CylinderMesh = CylinderMesh.new()
	tm.top_radius = 0.22 * escala
	tm.bottom_radius = 0.32 * escala
	tm.height = 2.0 * escala
	tronco.mesh = tm
	tronco.position = pos + Vector3(0, escala, 0)
	tronco.material_override = _mat(Color("#6a4a2c"), 0.95)
	add_child(tronco)
	var verde: Color = Color.from_hsv(0.31 + tono * 0.03, 0.62, 0.55 + tono * 0.12)
	for i in 3:
		var copa: MeshInstance3D = MeshInstance3D.new()
		var s: SphereMesh = SphereMesh.new()
		var r: float = (1.5 - i * 0.28) * escala
		s.radius = r
		s.height = r * 1.8
		copa.mesh = s
		copa.position = pos + Vector3(sin(i * 2.1) * 0.35 * escala, (2.2 + i * 0.95) * escala, cos(i * 2.1) * 0.35 * escala)
		copa.material_override = _mat(verde.lightened(i * 0.06), 0.85)
		add_child(copa)

func _arboles() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	for i in 46:
		var ang: float = rng.randf() * TAU
		var d: float = rng.randf_range(22.0, 48.0)
		_arbol(Vector3(cos(ang) * d, 0, sin(ang) * d - 4.0), rng.randf_range(0.9, 1.5), rng.randf())
	for p in [Vector3(-17, 0, 3), Vector3(17, 0, 6), Vector3(-16, 0, -12), Vector3(17, 0, -13), Vector3(-5, 0, 16), Vector3(6, 0, 18)]:
		_arbol(p, 1.1, rng.randf())

func _sprite(textura: String, pos: Vector3, alto: float, espejo: bool = false) -> Sprite3D:
	var s: Sprite3D = Sprite3D.new()
	s.texture = load(textura)
	s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.pixel_size = alto / 512.0
	s.position = pos + Vector3(0, alto / 2.0, 0)
	s.flip_h = espejo
	s.shaded = false
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(s)
	var sombra: MeshInstance3D = MeshInstance3D.new()
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(alto * 0.8, alto * 0.45)
	sombra.mesh = pm
	sombra.position = pos + Vector3(0, 0.05, 0)
	var sm: StandardMaterial3D = StandardMaterial3D.new()
	sm.albedo_color = Color(0, 0, 0, 0.35)
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sombra.material_override = sm
	add_child(sombra)
	return s

func _personajes() -> void:
	_sprite("res://art/digipokes/brasito.png", Vector3(2.4, 0, 8.4), 1.6)
	_sprite("res://art/digipokes/flamarok.png", Vector3(-6.0, 0, 5.5), 2.2)
	_sprite("res://art/digipokes/volcanrex.png", Vector3(7.0, 0, 7.2), 2.8, true)
	_sprite("res://art/digipokes/solarion.png", Vector3(0.0, 0, -6.5), 3.6)

func _camara() -> void:
	cam = Camera3D.new()
	cam.fov = 42.0
	cam.position = Vector3(0, 9.0, 24.0)
	cam.rotation_degrees = Vector3(-21, 0, 0)
	cam.current = true
	add_child(cam)
	var atr: CameraAttributesPractical = CameraAttributesPractical.new()
	atr.dof_blur_far_enabled = true
	atr.dof_blur_far_distance = 40.0
	atr.dof_blur_far_transition = 25.0
	atr.dof_blur_amount = 0.06
	cam.attributes = atr

## t: 0 = mediodía, 1 = atardecer, 2 = noche
func _hora(t: float) -> void:
	var cielo: ProceduralSkyMaterial = entorno.sky.sky_material
	var tops: Array = [Color("#4f86d6"), Color("#6a5aa8"), Color("#0c1230")]
	var hors: Array = [Color("#cfe6ff"), Color("#ffb070"), Color("#2a3a70")]
	var sols: Array = [Color("#fff1d8"), Color("#ffa860"), Color("#6a7fd0")]
	var ener: Array = [0.85, 0.8, 0.3]
	var amb: Array = [0.4, 0.35, 0.4]
	var rots: Array = [-52.0, -14.0, -40.0]
	var i0: int = int(floor(t))
	var i1: int = mini(i0 + 1, 2)
	var f: float = t - float(i0)
	cielo.sky_top_color = (tops[i0] as Color).lerp(tops[i1], f)
	cielo.sky_horizon_color = (hors[i0] as Color).lerp(hors[i1], f)
	cielo.ground_horizon_color = cielo.sky_horizon_color
	sol.light_color = (sols[i0] as Color).lerp(sols[i1], f)
	sol.light_energy = lerpf(ener[i0], ener[i1], f)
	sol.rotation_degrees.x = lerpf(rots[i0], rots[i1], f)
	entorno.ambient_light_energy = lerpf(amb[i0], amb[i1], f)
	entorno.fog_light_color = cielo.sky_horizon_color
	var noche: float = clampf(t - 0.6, 0.0, 1.4) / 1.4
	for l in luces_calle:
		l.light_energy = lerpf(0.0, 3.2, noche)

func preparar_captura(i: int) -> String:
	match i:
		0:
			_hora(0.0)
			return "mediodia"
		1:
			_hora(1.0)
			return "atardecer"
		2:
			_hora(2.0)
			return "noche"
		3:
			_hora(0.0)
			cam.position = Vector3(1.0, 2.6, 15.0)
			cam.rotation_degrees = Vector3(-6, 0, 0)
			return "cerca"
	return ""
