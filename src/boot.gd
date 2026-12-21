extends Node3D
## Pantalla de arranque. Comprueba que el motor, las luces, las sombras y el
## brillo funcionan. Más adelante aquí vivirá el menú principal.

const VERSION := "0.1.0"

func _ready() -> void:
	_crear_entorno()
	_crear_escena()
	print("Digipoke %s listo" % VERSION)

func _crear_entorno() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#16223f")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#7a8fc8")
	env.ambient_light_energy = 0.6
	env.glow_enabled = true
	env.glow_intensity = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

func _crear_escena() -> void:
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-48, -32, 0)
	sol.light_color = Color("#ffe2b0")
	sol.shadow_enabled = true
	add_child(sol)

	var cam := Camera3D.new()
	cam.position = Vector3(0, 2.4, 6.5)
	cam.rotation_degrees = Vector3(-14, 0, 0)
	add_child(cam)

	var suelo := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(30, 30)
	suelo.mesh = plano
	var mat_suelo := StandardMaterial3D.new()
	mat_suelo.albedo_color = Color("#2f5d4a")
	suelo.material_override = mat_suelo
	add_child(suelo)

	var orbe := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 0.9
	esfera.height = 1.8
	orbe.mesh = esfera
	orbe.position = Vector3(0, 1.0, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#e8452c")
	mat.emission_enabled = true
	mat.emission = Color("#ff7a3a")
	mat.emission_energy_multiplier = 0.5
	orbe.material_override = mat
	add_child(orbe)

	var titulo := Label3D.new()
	titulo.text = "DIGIPOKE"
	titulo.font_size = 140
	titulo.pixel_size = 0.01
	titulo.outline_size = 24
	titulo.outline_modulate = Color("#12081c")
	titulo.modulate = Color("#fff1d0")
	titulo.position = Vector3(0, 3.0, 0)
	add_child(titulo)

func _process(delta: float) -> void:
	rotate_y(delta * 0.0)
