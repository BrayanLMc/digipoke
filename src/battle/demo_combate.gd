extends Node3D
## Demostración de la escena de combate en 3D: plataformas, cámara baja y luces de color.

var cam: Camera3D

func _mat(color: Color, rug: float = 0.9, em: Color = Color.BLACK, en: float = 0.0) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rug
	if en > 0.0:
		m.emission_enabled = true
		m.emission = em
		m.emission_energy_multiplier = en
	return m

func _ready() -> void:
	var env: Environment = Environment.new()
	var cielo: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	cielo.sky_top_color = Color("#3f6fc8")
	cielo.sky_horizon_color = Color("#ffd8a8")
	cielo.ground_horizon_color = Color("#ffd8a8")
	cielo.ground_bottom_color = Color("#3d6f4a")
	var sky: Sky = Sky.new()
	sky.sky_material = cielo
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.4
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.3
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.2
	env.fog_enabled = true
	env.fog_light_color = Color("#ffe2bd")
	env.fog_density = 0.003
	var we: WorldEnvironment = WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sol: DirectionalLight3D = DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-35, -50, 0)
	sol.light_color = Color("#ffe0b0")
	sol.light_energy = 0.9
	sol.shadow_enabled = true
	add_child(sol)

	# Suelo de hierba y plataformas
	var suelo: MeshInstance3D = MeshInstance3D.new()
	var pl: PlaneMesh = PlaneMesh.new()
	pl.size = Vector2(200, 200)
	suelo.mesh = pl
	suelo.material_override = _mat(Color("#5cae58"), 1.0)
	add_child(suelo)
	_plataforma(Vector3(-3.4, 0, 2.5), 3.0, Color("#8fd070"))
	_plataforma(Vector3(5.2, 0, -7.0), 2.6, Color("#7cc060"))
	# Colinas lejanas
	for i in 9:
		var m: MeshInstance3D = MeshInstance3D.new()
		var s: SphereMesh = SphereMesh.new()
		s.radius = 9.0 + (i % 3) * 3.0
		s.height = s.radius * 1.4
		m.mesh = s
		m.position = Vector3(-60 + i * 15, -2.0, -42 - (i % 2) * 10)
		m.material_override = _mat(Color("#4a9a6c").darkened((i % 3) * 0.1), 1.0)
		add_child(m)
	# Luz de relleno de color frío y partículas de ambiente
	var relleno: OmniLight3D = OmniLight3D.new()
	relleno.position = Vector3(-6, 3, 6)
	relleno.light_color = Color("#8aaaff")
	relleno.light_energy = 0.9
	relleno.omni_range = 16.0
	add_child(relleno)
	var part: GPUParticles3D = GPUParticles3D.new()
	var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 180.0
	pm.initial_velocity_min = 0.2
	pm.initial_velocity_max = 0.6
	pm.gravity = Vector3(0, 0.05, 0)
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(14, 3, 10)
	part.process_material = pm
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(0.09, 0.09)
	qm.material = _mat(Color("#fff6c8"), 0.2, Color("#fff0a0"), 3.0)
	part.draw_pass_1 = qm
	part.amount = 80
	part.lifetime = 6.0
	part.position = Vector3(0, 2, 0)
	add_child(part)

	# Rival (de frente, lejos) y jugador (más cerca)
	_sprite("res://art/digipokes/volcanrex.png", Vector3(5.2, 0.12, -7.0), 4.2, false)
	_sprite("res://art/digipokes/flamarok.png", Vector3(-3.4, 0.12, 2.5), 3.4, true)

	cam = Camera3D.new()
	cam.fov = 38.0
	cam.position = Vector3(-8.2, 3.2, 11.0)
	cam.look_at_from_position(cam.position, Vector3(1.4, 1.6, -2.0), Vector3.UP)
	cam.current = true
	add_child(cam)
	var atr: CameraAttributesPractical = CameraAttributesPractical.new()
	atr.dof_blur_far_enabled = true
	atr.dof_blur_far_distance = 16.0
	atr.dof_blur_far_transition = 14.0
	atr.dof_blur_amount = 0.08
	cam.attributes = atr

func _plataforma(pos: Vector3, radio: float, color: Color) -> void:
	var base: MeshInstance3D = MeshInstance3D.new()
	var c: CylinderMesh = CylinderMesh.new()
	c.top_radius = radio
	c.bottom_radius = radio * 1.08
	c.height = 0.25
	base.mesh = c
	base.position = pos + Vector3(0, 0.1, 0)
	base.material_override = _mat(color, 0.9)
	add_child(base)
	var anillo: MeshInstance3D = MeshInstance3D.new()
	var t: TorusMesh = TorusMesh.new()
	t.inner_radius = radio * 0.97
	t.outer_radius = radio * 1.03
	anillo.mesh = t
	anillo.position = pos + Vector3(0, 0.24, 0)
	anillo.material_override = _mat(Color("#fff6d0"), 0.3, Color("#ffe9a0"), 0.8)
	add_child(anillo)

func _sprite(tex: String, pos: Vector3, alto: float, espejo: bool) -> void:
	var s: Sprite3D = Sprite3D.new()
	s.texture = load(tex)
	s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.pixel_size = alto / 512.0
	s.position = pos + Vector3(0, alto / 2.0, 0)
	s.flip_h = espejo
	s.shaded = false
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(s)

func preparar_captura(i: int) -> String:
	if i == 0:
		return "combate"
	return ""
