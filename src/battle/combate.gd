class_name Combate
extends Node3D
## Pantalla de combate jugable: escenario 3D, barras de vida y menús.
## Usa MotorCombate para las reglas. Se lanza con Combate.lanzar(...).

signal fin(resultado: Dictionary)

var motor: MotorCombate = MotorCombate.new()
var cam: Camera3D
var dialogo: Dialogo
var selector: Selector
var hud: CanvasLayer

var equipo: Array = []          # diccionarios de Partida.equipo
var luch_jugador: Array = []    # Luchador por cada criatura del equipo
var activo: int = 0
var rivales: Array = []         # Array de Luchador
var rival_i: int = 0
var salvaje: bool = false
var nombre_rival: String = ""
var recompensa: int = 0
var resultado: Dictionary = {"gano": false, "huyo": false, "capturado": false}
var inventario: Dictionary = {}

var spr_j: Sprite3D
var spr_r: Sprite3D
var base_j: Vector3 = Vector3(-4.6, 0.12, 3.4)
var base_r: Vector3 = Vector3(5.6, 0.12, -5.5)
var barra_j: ProgressBar
var barra_r: ProgressBar
var etq_j: Label
var etq_r: Label
var etq_en_j: Label

## Lanza un combate dentro de "padre" y espera a que termine. Devuelve el resultado.
static func lanzar(padre: Node, equipo_j: Array, rivales_l: Array, es_salvaje: bool, nombre_r: String, premio: int = 0) -> Dictionary:
	var c: Combate = Combate.new()
	padre.add_child(c)
	c.equipo = equipo_j
	c.rivales = rivales_l
	c.salvaje = es_salvaje
	c.nombre_rival = nombre_r
	c.recompensa = premio
	c.correr()
	var r: Dictionary = await c.fin
	c.queue_free()
	return r

# ------------------------------------------------------------ escenario

func _mat(color: Color, rug: float = 0.9, em: Color = Color.BLACK, en: float = 0.0) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rug
	if en > 0.0:
		m.emission_enabled = true
		m.emission = em
		m.emission_energy_multiplier = en
	return m

func _escenario() -> void:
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
	var suelo: MeshInstance3D = MeshInstance3D.new()
	var pl: PlaneMesh = PlaneMesh.new()
	pl.size = Vector2(200, 200)
	suelo.mesh = pl
	suelo.material_override = _mat(Color("#5cae58"), 1.0)
	add_child(suelo)
	_plataforma(base_j, 3.0, Color("#8fd070"))
	_plataforma(base_r, 2.6, Color("#7cc060"))
	for i in 9:
		var m: MeshInstance3D = MeshInstance3D.new()
		var s: SphereMesh = SphereMesh.new()
		s.radius = 9.0 + (i % 3) * 3.0
		s.height = s.radius * 1.4
		m.mesh = s
		m.position = Vector3(-60 + i * 15, -2.0, -42 - (i % 2) * 10)
		m.material_override = _mat(Color("#4a9a6c").darkened((i % 3) * 0.1), 1.0)
		add_child(m)
	var relleno: OmniLight3D = OmniLight3D.new()
	relleno.position = Vector3(-6, 3, 6)
	relleno.light_color = Color("#8aaaff")
	relleno.light_energy = 0.9
	relleno.omni_range = 16.0
	add_child(relleno)
	cam = Camera3D.new()
	cam.fov = 38.0
	cam.position = Vector3(-8.2, 3.2, 11.0)
	cam.current = true
	add_child(cam)
	cam.look_at_from_position(cam.position, Vector3(2.6, 1.5, -1.6), Vector3.UP)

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

func _sprite(l: Luchador, base: Vector3, alto: float, espejo: bool) -> Sprite3D:
	var s: Sprite3D = Sprite3D.new()
	s.texture = Arte.textura_o_provisional(l.especie, Reglas.fase(l.especie, l.nivel), not espejo)
	s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.pixel_size = alto / 512.0
	s.position = base + Vector3(0, alto / 2.0, 0)
	s.flip_h = espejo
	s.shaded = false
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(s)
	return s

# ------------------------------------------------------------ interfaz

func _panel_estado(derecha: bool) -> Array:
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", Estilo.panel(0.88))
	p.anchor_left = 0.04 if derecha else 0.58
	p.anchor_right = 0.38 if derecha else 0.96
	p.anchor_top = 0.06 if derecha else 0.5
	p.anchor_bottom = p.anchor_top
	p.grow_vertical = Control.GROW_DIRECTION_END
	hud.add_child(p)
	var v: VBoxContainer = VBoxContainer.new()
	p.add_child(v)
	var nombre: Label = Label.new()
	nombre.add_theme_font_size_override("font_size", 24)
	nombre.add_theme_color_override("font_color", Color("#f4f8ff"))
	v.add_child(nombre)
	var barra: ProgressBar = ProgressBar.new()
	barra.custom_minimum_size = Vector2(0, 18)
	barra.show_percentage = false
	var fondo: StyleBoxFlat = StyleBoxFlat.new()
	fondo.bg_color = Color(0, 0, 0, 0.5)
	fondo.set_corner_radius_all(8)
	barra.add_theme_stylebox_override("background", fondo)
	v.add_child(barra)
	var ps: Label = Label.new()
	ps.add_theme_font_size_override("font_size", 18)
	ps.add_theme_color_override("font_color", Color("#cfe0ff"))
	v.add_child(ps)
	return [nombre, barra, ps]

func _crear_hud() -> void:
	hud = CanvasLayer.new()
	hud.layer = 5
	add_child(hud)
	var a: Array = _panel_estado(true)
	etq_r = a[0]
	barra_r = a[1]
	var b: Array = _panel_estado(false)
	etq_j = b[0]
	barra_j = b[1]
	etq_en_j = b[2]
	dialogo = Dialogo.new()
	add_child(dialogo)
	selector = Selector.new()
	add_child(selector)

func _color_barra(b: ProgressBar, frac: float) -> void:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = Color("#3ddc6a") if frac > 0.5 else (Color("#f2c230") if frac > 0.2 else Color("#e5484d"))
	s.set_corner_radius_all(8)
	b.add_theme_stylebox_override("fill", s)

func _actualizar_hud() -> void:
	var r: Luchador = rivales[rival_i]
	etq_r.text = "%s  Nv.%d%s" % [r.nombre(), r.nivel, ("  [%s]" % r.estado) if r.estado != "" else ""]
	barra_r.max_value = r.ps_max
	barra_r.value = r.ps
	_color_barra(barra_r, float(r.ps) / float(r.ps_max))
	var j: Luchador = luch_jugador[activo]
	etq_j.text = "%s  Nv.%d%s" % [j.nombre(), j.nivel, ("  [%s]" % j.estado) if j.estado != "" else ""]
	barra_j.max_value = j.ps_max
	barra_j.value = j.ps
	_color_barra(barra_j, float(j.ps) / float(j.ps_max))
	etq_en_j.text = "PS %d/%d   ⚡ %d" % [j.ps, j.ps_max, j.energia]

func _decir(lineas: Array) -> void:
	await dialogo.decir(lineas)

# ------------------------------------------------------------ animaciones

func _golpe_anim(atacante: Sprite3D, hacia: Vector3, receptor: Sprite3D) -> void:
	var ini: Vector3 = atacante.position
	var tw: Tween = create_tween()
	tw.tween_property(atacante, "position", ini + (hacia - ini).normalized() * 1.6, 0.12)
	tw.tween_property(atacante, "position", ini, 0.18)
	await tw.finished
	var tw2: Tween = create_tween()
	for k in 3:
		tw2.tween_property(receptor, "modulate", Color(1, 0.4, 0.4), 0.05)
		tw2.tween_property(receptor, "modulate", Color(1, 1, 1), 0.05)
	await tw2.finished

func _desmayo_anim(s: Sprite3D) -> void:
	var tw: Tween = create_tween()
	tw.tween_property(s, "modulate:a", 0.0, 0.5)
	await tw.finished

# ------------------------------------------------------------ flujo del combate

func correr() -> void:
	_escenario()
	_crear_hud()
	for d in equipo:
		luch_jugador.append(Criatura.a_luchador(d))
	inventario = Partida.inventario
	activo = _primero_vivo()
	if activo < 0:
		resultado["gano"] = false
		fin.emit(resultado)
		return
	spr_j = _sprite(luch_jugador[activo], base_j, 3.4, false)
	spr_r = _sprite(rivales[rival_i], base_r, 4.2, true)
	_actualizar_hud()
	if salvaje:
		await _decir(["¡Un %s salvaje apareció!" % rivales[rival_i].nombre()])
	else:
		await _decir(["¡%s quiere combatir!" % nombre_rival, "%s envía a %s." % [nombre_rival, rivales[rival_i].nombre()]])
	await _decir(["¡Adelante, %s!" % luch_jugador[activo].nombre()])
	var seguir: bool = true
	while seguir:
		seguir = await _turno()
	_guardar_estado()
	fin.emit(resultado)

func _primero_vivo() -> int:
	for i in luch_jugador.size():
		if luch_jugador[i].ps > 0:
			return i
	return -1

func _guardar_estado() -> void:
	for i in equipo.size():
		equipo[i]["ps"] = luch_jugador[i].ps

## Un turno completo. Devuelve false cuando el combate terminó.
func _turno() -> bool:
	var yo: Luchador = luch_jugador[activo]
	var el: Luchador = rivales[rival_i]
	_actualizar_hud()
	var accion: Dictionary = await _elegir_accion()
	if accion.get("tipo") == "huir":
		return false
	var ataque_rival: String = _ia(el, yo)
	var texto_turno: Array = []
	# Acciones que no son ataques ocurren primero
	if accion["tipo"] == "objeto":
		var r: Dictionary = await _usar_objeto(str(accion["item"]), int(accion.get("quien", activo)))
		if r.get("capturado", false):
			return false
		await _decir(r["texto"])
	elif accion["tipo"] == "cambiar":
		var nuevo: int = int(accion["quien"])
		await _decir(["¡Vuelve, %s!" % yo.nombre()])
		activo = nuevo
		spr_j.queue_free()
		spr_j = _sprite(luch_jugador[activo], base_j, 3.4, false)
		_actualizar_hud()
		await _decir(["¡Adelante, %s!" % luch_jugador[activo].nombre()])
	yo = luch_jugador[activo]
	# Ataques
	var ataque_j: String = str(accion.get("ataque", ""))
	var orden: Array = []
	if accion["tipo"] == "atacar":
		var primero: int = motor.quien_primero(yo, ataque_j, el, ataque_rival)
		orden = [0, 1] if primero == 0 else [1, 0]
	else:
		orden = [1]
	for quien in orden:
		if quien == 0:
			if yo.ps <= 0 or el.ps <= 0:
				continue
			var r: Dictionary = motor.usar_ataque(yo, el, ataque_j)
			await _ejecutar(yo, el, spr_j, spr_r, ataque_j, r)
		else:
			if yo.ps <= 0 or el.ps <= 0:
				continue
			var r2: Dictionary = motor.usar_ataque(el, yo, ataque_rival)
			await _ejecutar(el, yo, spr_r, spr_j, ataque_rival, r2)
		_actualizar_hud()
	# Fin de turno
	for l in [yo, el]:
		var extra: String = motor.fin_de_turno(l)
		if extra != "":
			await _decir([extra])
		l.energia = mini(6, l.energia + 1)
		l.guardia = false
	_actualizar_hud()
	# Resolución de desmayos
	if el.ps <= 0:
		return await _rival_cae()
	if yo.ps <= 0:
		return await _jugador_cae()
	return true

func _ejecutar(at: Luchador, de: Luchador, s_at: Sprite3D, s_de: Sprite3D, id_atq: String, r: Dictionary) -> void:
	var nombre_ataque: String = str(Reglas.ataque(id_atq).get("n", id_atq))
	var lineas: Array = ["¡%s usa %s!" % [at.nombre(), nombre_ataque], str(r["texto"])]
	if int(r.get("dano", 0)) > 0:
		await _golpe_anim(s_at, s_de.position, s_de)
	_actualizar_hud()
	await _decir(lineas)

func _ia(el: Luchador, yo: Luchador) -> String:
	var opciones: Array = []
	var pesos: Array = []
	for k in el.ataques:
		var a: Dictionary = Reglas.ataque(str(k))
		if int(a.get("c", 0)) <= el.energia:
			opciones.append(str(k))
			var p: float = maxf(0.5, float(a.get("p", 0.5)))
			p *= Reglas.eficacia(str(a.get("t", "normal")), yo.tipo())
			pesos.append(p)
	if opciones.is_empty():
		return "normal0"
	var total: float = 0.0
	for w in pesos:
		total += float(w)
	var x: float = motor.rng.randf() * total
	for i in opciones.size():
		x -= float(pesos[i])
		if x <= 0.0:
			return str(opciones[i])
	return str(opciones[0])

# ------------------------------------------------------------ menús

func _elegir_accion() -> Dictionary:
	while true:
		var ops: Array = ["Atacar", "Mochila", "Equipo", "Huir" if salvaje else "—"]
		var r: int = await selector.elegir("¿Qué hará %s?" % luch_jugador[activo].nombre(), ops, false)
		if r == 0:
			var a: Dictionary = await _menu_ataques()
			if not a.is_empty():
				return a
		elif r == 1:
			var o: Dictionary = await _menu_mochila()
			if not o.is_empty():
				return o
		elif r == 2:
			var c: Dictionary = await _menu_equipo(false)
			if not c.is_empty():
				return c
		elif r == 3 and salvaje:
			var yo: Luchador = luch_jugador[activo]
			var el: Luchador = rivales[rival_i]
			var prob: float = 0.5 + 0.02 * float(yo.nivel - el.nivel)
			if motor.rng.randf() < clampf(prob, 0.25, 0.95):
				await _decir(["¡Escapaste sin problemas!"])
				resultado["huyo"] = true
				return {"tipo": "huir"}
			await _decir(["¡No pudiste escapar!"])
			return {"tipo": "nada"}
		elif r == 3:
			await _decir(["¡No puedes huir de un combate de entrenador!"])
	return {}

func _menu_ataques() -> Dictionary:
	var yo: Luchador = luch_jugador[activo]
	var ops: Array = []
	for k in yo.ataques:
		var a: Dictionary = Reglas.ataque(str(k))
		ops.append("%s  (%s · ⚡%d)" % [str(a["n"]), str(a["t"]), int(a.get("c", 0))])
	ops.append("Volver")
	var r: int = await selector.elegir("Ataques  (energía %d)" % yo.energia, ops)
	if r < 0 or r >= yo.ataques.size():
		return {}
	var id_a: String = str(yo.ataques[r])
	if int(Reglas.ataque(id_a).get("c", 0)) > yo.energia:
		await _decir(["¡No tienes energía suficiente!"])
		return {}
	return {"tipo": "atacar", "ataque": id_a}

func _menu_mochila() -> Dictionary:
	var claves: Array = []
	var ops: Array = []
	var objetos: Dictionary = Datos.cargar("objetos")
	for k in ["pocion", "super", "maxp", "revivir", "energia", "bola", "ultra", "maestra"]:
		if int(inventario.get(k, 0)) > 0:
			if (k == "bola" or k == "ultra" or k == "maestra") and not salvaje:
				continue
			claves.append(k)
			ops.append("%s x%d" % [str(objetos[k][0]), int(inventario[k])])
	if claves.is_empty():
		await _decir(["La mochila no tiene nada útil ahora."])
		return {}
	ops.append("Volver")
	var r: int = await selector.elegir("Mochila", ops)
	if r < 0 or r >= claves.size():
		return {}
	var item: String = claves[r]
	var quien: int = activo
	if item in ["pocion", "super", "maxp", "revivir"]:
		var c: Dictionary = await _menu_equipo(true)
		if c.is_empty():
			return {}
		quien = int(c["quien"])
		var l: Luchador = luch_jugador[quien]
		if item == "revivir" and l.ps > 0:
			await _decir(["No tiene efecto: %s no está caído." % l.nombre()])
			return {}
		if item != "revivir" and (l.ps <= 0 or l.ps >= l.ps_max):
			await _decir(["No tiene efecto en %s." % l.nombre()])
			return {}
	return {"tipo": "objeto", "item": item, "quien": quien}

## Para elegir a quién cambiar (o a quién curar si es_objetivo).
func _menu_equipo(es_objetivo: bool) -> Dictionary:
	var ops: Array = []
	for i in luch_jugador.size():
		var l: Luchador = luch_jugador[i]
		ops.append("%s Nv.%d  PS %d/%d%s" % [l.nombre(), l.nivel, l.ps, l.ps_max, "  (en combate)" if i == activo else ""])
	ops.append("Volver")
	var r: int = await selector.elegir("Equipo", ops)
	if r < 0 or r >= luch_jugador.size():
		return {}
	if es_objetivo:
		return {"tipo": "objeto", "quien": r}
	if r == activo:
		await _decir(["¡%s ya está en combate!" % luch_jugador[r].nombre()])
		return {}
	if luch_jugador[r].ps <= 0:
		await _decir(["¡%s no puede combatir!" % luch_jugador[r].nombre()])
		return {}
	return {"tipo": "cambiar", "quien": r}

func _usar_objeto(item: String, quien: int) -> Dictionary:
	var l: Luchador = luch_jugador[quien]
	match item:
		"pocion", "super", "maxp":
			inventario[item] = int(inventario[item]) - 1
			var frac: float = {"pocion": 0.4, "super": 0.75, "maxp": 1.0}[item]
			var cura: int = mini(l.ps_max - l.ps, roundi(float(l.ps_max) * frac))
			l.ps += cura
			_actualizar_hud()
			return {"texto": ["%s recupera %d PS." % [l.nombre(), cura]]}
		"revivir":
			inventario[item] = int(inventario[item]) - 1
			l.ps = maxi(1, l.ps_max / 2)
			_actualizar_hud()
			return {"texto": ["¡%s vuelve a la vida!" % l.nombre()]}
		"energia":
			inventario[item] = int(inventario[item]) - 1
			l.energia = 6
			_actualizar_hud()
			return {"texto": ["%s recupera toda su energía." % l.nombre()]}
		"bola", "ultra", "maestra":
			return await _capturar(item)
	return {"texto": ["..."]}

func _capturar(item: String) -> Dictionary:
	inventario[item] = int(inventario[item]) - 1
	var el: Luchador = rivales[rival_i]
	var mult: float = {"bola": 1.0, "ultra": 1.7, "maestra": 100.0}[item]
	var frac: float = float(el.ps) / float(el.ps_max)
	var dif: float = 0.35 if Reglas.especie(el.especie).get("leg", false) else 1.0
	var p: float = (0.18 + 0.6 * (1.0 - frac)) * mult * dif
	await _decir(["¡Lanzas una esfera!"])
	var tw: Tween = create_tween()
	tw.tween_property(spr_r, "scale", Vector3(0.1, 0.1, 0.1), 0.4)
	await tw.finished
	var ok: bool = motor.rng.randf() < p
	if ok:
		var nueva: Dictionary = Criatura.nueva(el.especie, el.nivel)
		nueva["ps"] = el.ps
		var donde: String = Partida.agregar(nueva)
		var msgs: Array = ["¡Clic! ¡%s fue capturado!" % el.nombre()]
		if donde == "caja":
			msgs.append("Tu equipo está lleno: %s va a la caja." % el.nombre())
		await _decir(msgs)
		resultado["capturado"] = true
		resultado["gano"] = true
		return {"texto": [], "capturado": true}
	var tw2: Tween = create_tween()
	tw2.tween_property(spr_r, "scale", Vector3(1, 1, 1), 0.3)
	await tw2.finished
	return {"texto": ["¡Se escapó! Estuvo cerca..."]}

# ------------------------------------------------------------ desmayos

func _rival_cae() -> bool:
	var el: Luchador = rivales[rival_i]
	await _desmayo_anim(spr_r)
	await _decir(["¡%s se debilitó!" % el.nombre()])
	# Experiencia para el que combate
	var xp: int = int(el.nivel * (8 if salvaje else 12))
	var d: Dictionary = equipo[activo]
	var msgs: Array = Criatura.ganar_xp(d, xp)
	var yo: Luchador = luch_jugador[activo]
	var nivel_antes: int = yo.nivel
	yo.nivel = int(d["nivel"])
	var nuevo_max: int = int(Reglas.stats(yo.especie, yo.nivel)["ps"])
	yo.ps += nuevo_max - yo.ps_max
	yo.ps_max = nuevo_max
	yo.ataques = d["ataques"]
	if yo.nivel != nivel_antes:
		spr_j.texture = Arte.textura_o_provisional(yo.especie, Reglas.fase(yo.especie, yo.nivel), true)
	_actualizar_hud()
	await _decir(msgs)
	rival_i += 1
	if rival_i >= rivales.size():
		rival_i = rivales.size() - 1
		resultado["gano"] = true
		if recompensa > 0:
			Partida.monedas += recompensa
			await _decir(["¡Has ganado el combate!", "Recibes %d monedas." % recompensa])
		else:
			await _decir(["¡Has ganado el combate!"])
		return false
	spr_r.queue_free()
	spr_r = _sprite(rivales[rival_i], base_r, 4.2, true)
	_actualizar_hud()
	await _decir(["%s envía a %s." % [nombre_rival, rivales[rival_i].nombre()]])
	return true

func _jugador_cae() -> bool:
	var yo: Luchador = luch_jugador[activo]
	await _desmayo_anim(spr_j)
	await _decir(["¡%s se debilitó!" % yo.nombre()])
	var siguiente: int = _primero_vivo()
	if siguiente < 0:
		resultado["gano"] = false
		await _decir(["Ya no te quedan Digipokes en condiciones de combatir...", "¡Te quedas sin fuerzas!"])
		return false
	var elegido: int = -1
	while elegido < 0:
		var ops: Array = []
		for i in luch_jugador.size():
			var l: Luchador = luch_jugador[i]
			ops.append("%s Nv.%d  PS %d/%d" % [l.nombre(), l.nivel, l.ps, l.ps_max])
		var r: int = await selector.elegir("Elige al siguiente", ops, false)
		if r >= 0 and r < luch_jugador.size() and luch_jugador[r].ps > 0:
			elegido = r
		else:
			await _decir(["¡Ese no puede combatir!"])
	activo = elegido
	spr_j.queue_free()
	spr_j = _sprite(luch_jugador[activo], base_j, 3.4, false)
	_actualizar_hud()
	await _decir(["¡Adelante, %s!" % luch_jugador[activo].nombre()])
	return true

## Para capturas de pantalla del combate sin jugarlo.
func preparar_captura(i: int) -> String:
	if i > 0:
		return ""
	return "combate_jugable"
