class_name Juego
extends Node3D
## Controlador del juego: camina por los mapas, abre puertas, habla con la gente,
## recoge objetos y guarda la partida.

const PASO_CAMINAR: float = 0.17
const PASO_CORRER: float = 0.1
const PROB_ENCUENTRO: float = 0.1

var mundo: Mundo
var mapa: Mapa
var jugador: Personaje
var cam: Camera3D
var dialogo: Dialogo
var selector: Selector
var cartel_mapa: Label
var cortina: ColorRect

var pos: Vector2i = Vector2i.ZERO
var dir: Vector2i = Vector2i(0, 1)
var moviendo: bool = false
var ocupado: bool = false
var _desde: Vector3 = Vector3.ZERO
var _hasta: Vector3 = Vector3.ZERO
var _t: float = 0.0
var _dur: float = PASO_CAMINAR
var foco: Vector3 = Vector3.ZERO
var hora_forzada: int = -1

var ent_pos: Dictionary = {}      # índice de entidad -> casilla actual
var ent_activa: Dictionary = {}   # índice -> true si sigue en el mapa
var ent_espera: Dictionary = {}   # índice -> segundos hasta su próximo paso
var dialogos: Dictionary = {}
var objetos: Dictionary = {}
var _guardado_auto: float = 0.0
var modo_captura: bool = false

func _ready() -> void:
	Entrada.registrar()
	dialogos = Datos.cargar("dialogos")
	objetos = Datos.cargar("objetos")
	mundo = Mundo.new()
	add_child(mundo)
	jugador = Personaje.crear(2, "#e5484d", "#2a1a10")
	add_child(jugador)
	cam = Camera3D.new()
	cam.fov = 40.0
	cam.current = true
	add_child(cam)
	dialogo = Dialogo.new()
	add_child(dialogo)
	selector = Selector.new()
	add_child(selector)
	_crear_hud()
	if not Partida.existe() or not Partida.cargar():
		Partida.nueva()
	if not Mapa.existe(Partida.mapa):
		Partida.nueva()
	await _cargar_mapa(Partida.mapa, Vector2i(Partida.x, Partida.y), Partida.dir, false)
	if Partida.equipo.is_empty() and OS.get_cmdline_user_args().is_empty():
		await _elegir_companero()

func _elegir_companero() -> void:
	ocupado = true
	await dialogo.decir(["¡Bienvenido al mundo de los Digipokes!", "Antes de salir de casa, elige a tu compañero de aventuras."], "Mamá")
	var ids: Array[int] = [0, 1, 2]
	var elegido: int = -1
	while elegido < 0:
		var ops: Array = []
		for id in ids:
			ops.append("%s  (tipo %s)" % [Reglas.nombre(id, 5), Reglas.tipo(id)])
		var r: int = await selector.elegir("Elige a tu compañero", ops)
		if r < 0:
			continue
		var sub: int = await selector.elegir("¿%s será tu compañero?" % Reglas.nombre(ids[r], 5), ["Sí", "No"])
		if sub == 0:
			elegido = r
	var c: Dictionary = Criatura.nueva(ids[elegido], 5)
	Partida.agregar(c)
	Partida.guardar()
	await dialogo.decir(["¡%s se une a tu equipo!" % Criatura.nombre(c), "Cuídalo mucho. Habla con la gente, explora y gana las ocho medallas."])
	ocupado = false

func _crear_hud() -> void:
	var capa: CanvasLayer = CanvasLayer.new()
	capa.layer = 10
	add_child(capa)
	cartel_mapa = Label.new()
	cartel_mapa.anchor_left = 0.0
	cartel_mapa.anchor_right = 1.0
	cartel_mapa.anchor_top = 0.04
	cartel_mapa.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cartel_mapa.add_theme_font_size_override("font_size", 34)
	cartel_mapa.add_theme_color_override("font_color", Color("#fff6d0"))
	cartel_mapa.add_theme_color_override("font_outline_color", Color("#14203a"))
	cartel_mapa.add_theme_constant_override("outline_size", 10)
	cartel_mapa.modulate.a = 0.0
	capa.add_child(cartel_mapa)
	var ayuda: Label = Label.new()
	ayuda.text = "Flechas/WASD mover · Z/Enter hablar · Mayús correr · Esc menú"
	ayuda.anchor_top = 1.0
	ayuda.anchor_bottom = 1.0
	ayuda.offset_top = -30
	ayuda.offset_left = 14
	ayuda.add_theme_font_size_override("font_size", 15)
	ayuda.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	ayuda.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	ayuda.add_theme_constant_override("outline_size", 4)
	capa.add_child(ayuda)
	var capa2: CanvasLayer = CanvasLayer.new()
	capa2.layer = 50
	add_child(capa2)
	cortina = ColorRect.new()
	cortina.color = Color(0, 0, 0, 1)
	cortina.set_anchors_preset(Control.PRESET_FULL_RECT)
	cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa2.add_child(cortina)

func _hora_actual() -> int:
	if hora_forzada >= 0:
		return hora_forzada
	var h: int = Time.get_datetime_dict_from_system()["hour"]
	if h >= 7 and h < 17:
		return 0
	if h >= 17 and h < 19:
		return 1
	return 2

# ------------------------------------------------------------------ mapas

func _fade(a: float, dur: float = 0.25) -> void:
	var tw: Tween = create_tween()
	tw.tween_property(cortina, "color:a", a, dur)
	await tw.finished

func _cargar_mapa(id_mapa: String, casilla: Vector2i, mirada: Vector2i, con_fade: bool = true) -> void:
	ocupado = true
	if con_fade:
		await _fade(1.0)
	mapa = Mapa.cargar(id_mapa)
	var hora: int = _hora_actual()
	mundo.construir(mapa, hora)
	mundo.poner_luces(hora > 0)
	ent_pos.clear()
	ent_activa.clear()
	ent_espera.clear()
	for i in mapa.entidades.size():
		var e: Dictionary = mapa.entidades[i]
		ent_pos[i] = Vector2i(int(e["x"]), int(e["y"]))
		var gone: bool = Partida.hecho(_clave(i))
		ent_activa[i] = not gone
		ent_espera[i] = randf_range(1.0, 3.0)
		if gone:
			mundo.quitar_entidad(i)
	pos = casilla
	dir = mirada
	moviendo = false
	jugador.position = Vector3(pos.x + 0.5, 0.0, pos.y + 0.5)
	jugador.mirar(dir)
	jugador.caminando = false
	cam.fov = 48.0 if mapa.interior else 40.0
	foco = _foco_para(jugador.position)
	_poner_camara()
	Partida.mapa = id_mapa
	Partida.x = pos.x
	Partida.y = pos.y
	Partida.dir = dir
	if con_fade and not modo_captura:
		Partida.guardar()
	if con_fade:
		await _fade(0.0)
	else:
		cortina.color.a = 0.0
	_anunciar(mapa.nombre)
	ocupado = false

func _anunciar(nombre: String) -> void:
	cartel_mapa.text = nombre
	var tw: Tween = create_tween()
	tw.tween_property(cartel_mapa, "modulate:a", 1.0, 0.3)
	tw.tween_interval(1.6)
	tw.tween_property(cartel_mapa, "modulate:a", 0.0, 0.6)

func _clave(i: int) -> String:
	var e: Dictionary = mapa.entidades[i]
	return "%s/%s" % [mapa.id, str(e.get("k", "%d,%d" % [int(e["x"]), int(e["y"])]))]

func _foco_para(p: Vector3) -> Vector3:
	var mx: float = 7.5 if not mapa.interior else 0.0
	var mz: float = 5.0 if not mapa.interior else 0.0
	var fx: float = clampf(p.x, mx, float(mapa.w) - mx) if float(mapa.w) > mx * 2.0 else float(mapa.w) * 0.5
	var fz: float = clampf(p.z, mz, float(mapa.h) - mz) if float(mapa.h) > mz * 2.0 else float(mapa.h) * 0.5
	if mapa.interior:
		fx = float(mapa.w) * 0.5
		fz = float(mapa.h) * 0.5 + 0.2
	return Vector3(fx, 0.3, fz)

func _poner_camara() -> void:
	var off: Vector3 = Vector3(0, 6.5, 5.2) if mapa.interior else Vector3(0, 10.0, 7.6)
	cam.position = foco + off
	cam.look_at(foco, Vector3.UP)

# ------------------------------------------------------------------ bucle

func _process(delta: float) -> void:
	if mapa == null:
		return
	var meta: Vector3 = _foco_para(jugador.position)
	foco = foco.lerp(meta, 1.0 - exp(-9.0 * delta))
	_poner_camara()
	_mover_npcs(delta)
	if ocupado or modo_captura:
		return
	if moviendo:
		_t += delta
		var k: float = clampf(_t / _dur, 0.0, 1.0)
		jugador.position = _desde.lerp(_hasta, k)
		if k >= 1.0:
			moviendo = false
			jugador.position = _hasta
			_al_llegar()
			if not ocupado:
				var d2: Vector2i = Entrada.direccion()
				if d2 != Vector2i.ZERO:
					_intentar_paso(d2)
		return
	jugador.caminando = false
	if Input.is_action_just_pressed("menu"):
		_menu()
		return
	if Input.is_action_just_pressed("aceptar"):
		_interactuar()
		return
	var d: Vector2i = Entrada.direccion()
	if d != Vector2i.ZERO:
		_intentar_paso(d)

func _intentar_paso(d: Vector2i) -> void:
	var cambia: bool = d != dir
	dir = d
	jugador.mirar(dir)
	var dest: Vector2i = pos + d
	# 1) puertas de edificios y salidas del mapa
	var idx_casa: int = mapa.casa_en_puerta(dest.x, dest.y)
	if idx_casa >= 0 and not mapa.interior:
		_entrar_casa(idx_casa)
		return
	var sal: Dictionary = mapa.salida_en(dest.x, dest.y)
	if not sal.is_empty():
		_usar_salida(sal)
		return
	# 2) obstáculos
	if mapa.solido(dest.x, dest.y) or _entidad_en(dest) >= 0 or not mapa.dentro(dest.x, dest.y):
		if cambia:
			Partida.dir = dir
		return
	_empezar_paso(dest)

func _empezar_paso(dest: Vector2i) -> void:
	_desde = jugador.position
	_hasta = Vector3(dest.x + 0.5, 0.0, dest.y + 0.5)
	pos = dest
	_t = 0.0
	_dur = PASO_CORRER if Input.is_action_pressed("correr") else PASO_CAMINAR
	moviendo = true
	jugador.caminando = true

func _al_llegar() -> void:
	Partida.x = pos.x
	Partida.y = pos.y
	Partida.dir = dir
	Partida.pasos += 1
	if Tiles.es_hierba_alta(mapa.celda(pos.x, pos.y)) and randf() < PROB_ENCUENTRO:
		_encuentro()
		return
	# Entrenadores que te ven pasar
	var i: int = _entrenador_que_ve()
	if i >= 0:
		_retar(i, true)

func _entidad_en(c: Vector2i) -> int:
	for i in ent_pos:
		if ent_activa.get(i, false) and ent_pos[i] == c:
			var t: String = str(mapa.entidades[i].get("t", ""))
			if t != "sello":
				return int(i)
	return -1

func _es_entrenador(i: int) -> bool:
	return ["rival", "lider", "jefe", "kai", "villano"].has(str(mapa.entidades[i].get("t", "")))

## Un entrenador que mira hacia ti desde hasta 4 casillas, sin nada en medio.
func _entrenador_que_ve() -> int:
	for i in ent_pos:
		if not ent_activa.get(i, false) or not _es_entrenador(i) or Partida.hecho("venc:" + _clave(int(i))):
			continue
		var e: Dictionary = mapa.entidades[i]
		if not e.has("d"):
			continue
		var d: Array = e["d"]
		var v: Vector2i = Vector2i(int(d[0]), int(d[1]))
		var c: Vector2i = ent_pos[i]
		for paso in range(1, 5):
			var q: Vector2i = c + v * paso
			if q == pos:
				return int(i)
			if mapa.solido(q.x, q.y) or _entidad_en(q) >= 0:
				break
	return -1

# ------------------------------------------------------------------ salidas

func _entrar_casa(idx: int) -> void:
	var id_dest: String = "i:%s:%d" % [mapa.id, idx]
	if not Mapa.existe(id_dest):
		await _decir(["La puerta está cerrada."])
		return
	var origen: String = mapa.id
	await _cargar_mapa(id_dest, Mapa.cargar(id_dest).punto_llegada(origen), Vector2i(0, -1))

func _usar_salida(sal: Dictionary) -> void:
	var destino: String = str(sal.get("a", ""))
	if destino == "" or not Mapa.existe(destino):
		return
	if sal.has("req") and Partida.medallas < int(sal["req"]):
		await _decir(["Un guardia te cierra el paso.", "Necesitas %d medallas para seguir por aquí. Tienes %d." % [int(sal["req"]), Partida.medallas]], "Guardia")
		return
	if sal.has("camp") and not Partida.campeon:
		await _decir(["Este camino es solo para campeones de la Liga."], "Guardia")
		return
	if sal.has("peaje") and not Partida.hecho("peaje:%d" % maxi(0, mapa.zona)):
		var precio: int = 120 * (maxi(0, mapa.zona) + 1)
		ocupado = true
		var r: int = await _elegir("Peaje: %d monedas (pago único)" % precio, ["Pagar", "Mejor no"])
		ocupado = false
		if r != 0:
			return
		if Partida.monedas < precio:
			await _decir(["No te alcanza. Tienes %d monedas." % Partida.monedas], "Guardia")
			return
		Partida.monedas -= precio
		Partida.marcar("peaje:%d" % maxi(0, mapa.zona))
	var origen: String = mapa.id
	var salir: int = int(sal["salir"]) if sal.has("salir") else -1
	var m2: Mapa = Mapa.cargar(destino)
	var casilla: Vector2i = m2.punto_llegada(origen, salir)
	var mirada: Vector2i
	if salir >= 0:
		mirada = Vector2i(0, 1)
	elif m2.interior:
		mirada = Vector2i(0, -1)
	else:
		var centro: Vector2i = Vector2i(m2.w >> 1, m2.h >> 1)
		var dd: Vector2i = centro - casilla
		mirada = Vector2i(signi(dd.x), 0) if absi(dd.x) >= absi(dd.y) else Vector2i(0, signi(dd.y))
	await _cargar_mapa(destino, casilla, mirada)

# ------------------------------------------------------------------ hablar

func _decir(lineas: Array, nombre: String = "") -> void:
	ocupado = true
	await dialogo.decir(lineas, nombre)
	ocupado = false

func _elegir(titulo: String, opciones: Array) -> int:
	return await selector.elegir(titulo, opciones)

func _frase(rol: String, semilla: String) -> String:
	var lista: Array = dialogos.get(rol, dialogos["generico"])
	var h: int = absi(semilla.hash())
	return str(lista[h % lista.size()])

func _nombre_item(clave: String) -> String:
	if objetos.has(clave):
		return str(objetos[clave][0])
	return clave

func _interactuar() -> void:
	var f: Vector2i = pos + dir
	var i: int = _entidad_en(f)
	if i >= 0:
		await _hablar(i)
		return
	var cartel: String = mapa.cartel_en(f.x, f.y)
	if cartel != "":
		await _decir([cartel])
		return
	var ch: String = mapa.celda(f.x, f.y)
	var textos: Dictionary = {
		"k": "Un banco cómodo. Te sientas un momento y respiras.",
		"$": "El agua de la fuente brilla. Pides un deseo.",
		"E": "Un cartel con flechas hacia varios caminos.",
		"V": "Una máquina expendedora. Hoy no tiene nada que te interese.",
		"m": "Un puesto del mercado. ¡Huele de maravilla!",
		"S": "Una estatua antigua. Parece vigilar el camino.",
		"y": "Un seto bien cuidado.",
		"l": "Una farola. Se enciende sola al anochecer.",
	}
	if textos.has(ch):
		await _decir([textos[ch]])

func _hablar(i: int) -> void:
	var e: Dictionary = mapa.entidades[i]
	var t: String = str(e.get("t", "npc"))
	var nodo: Node3D = mundo.nodos_entidad.get(i, null)
	if nodo is Personaje:
		(nodo as Personaje).mirar(-dir)
	match t:
		"npc":
			await _hablar_npc(i, e)
		"rival", "lider", "jefe", "kai", "villano":
			await _retar(i, false)
		"objeto":
			var it: String = str(e.get("item", "pocion"))
			Partida.dar(it)
			Partida.marcar(_clave(i))
			_quitar(i)
			await _decir(["¡Encontraste %s!" % _nombre_item(it)])
		"baya":
			Partida.dar("pocion")
			Partida.marcar(_clave(i))
			_quitar(i)
			await _decir(["Recoges una baya jugosa. Su jugo sirve como poción casera: +1 Poción."])
		"cofre":
			var opciones: Array = ["pocion", "super", "bola", "ultra", "energia", "revivir"]
			var it2: String = opciones[absi(_clave(i).hash()) % opciones.size()]
			var cant: int = 1 + absi(_clave(i).hash() / 7) % 3
			Partida.dar(it2, cant)
			Partida.marcar(_clave(i))
			_quitar(i)
			await _decir(["¡Abres el cofre!", "Dentro hay %s x%d." % [_nombre_item(it2), cant]])
		"roca":
			_empujar_roca(i)
		"leyenda":
			await _decir(["Una presencia enorme llena la sala.", "Todavía no estás listo para enfrentarla."])
		_:
			await _decir(["..."])

func _hablar_npc(i: int, e: Dictionary) -> void:
	var rol: String = str(e.get("rol", ""))
	if str(e.get("acc", "")) == "curar" or rol == "mama" or rol == "enfermera":
		Partida.curar_equipo()
		await _decir([_frase(rol, "a"), "✨ Tu equipo se ha recuperado por completo."], "Mamá" if rol == "mama" else "Enfermera")
		return
	if e.has("regalo") and not Partida.hecho(_clave(i)):
		Partida.marcar(_clave(i))
		Partida.dar("pocion", 3)
		await _decir([_frase(rol, str(e.get("k", ""))), "Toma, llévate esto para el camino: ¡3 Pociones!"])
		return
	await _decir([_frase(rol if dialogos.has(rol) else "generico", mapa.id + str(e.get("k", "")))])

func _quitar(i: int) -> void:
	ent_activa[i] = false
	mundo.quitar_entidad(i)

func _empujar_roca(i: int) -> void:
	var dest: Vector2i = ent_pos[i] + dir
	if mapa.solido(dest.x, dest.y) or _entidad_en(dest) >= 0 or dest == pos or not mapa.salida_en(dest.x, dest.y).is_empty():
		return
	ent_pos[i] = dest
	var n: Node3D = mundo.nodos_entidad.get(i, null)
	if n != null:
		var tw: Tween = create_tween()
		tw.tween_property(n, "position", Vector3(dest.x + 0.5, 0.0, dest.y + 0.5), 0.25)

# ------------------------------------------------------------------ retos y encuentros

func _retar(i: int, te_vio: bool) -> void:
	var e: Dictionary = mapa.entidades[i]
	var t: String = str(e.get("t", "rival"))
	var clave_v: String = "venc:" + _clave(i)
	var nombre: String = "Entrenador"
	var frase: String = "¡Combatamos!"
	var ent: Array = Datos.cargar("entrenadores")
	var h: int = absi(_clave(i).hash())
	var gims: Array = Datos.cargar("gimnasios")
	var z: int = clampi(int(e.get("z", maxi(0, mapa.zona))), 0, gims.size() - 1)
	match t:
		"lider":
			nombre = "Líder " + str(gims[z][0])
			frase = "Soy el líder del gimnasio de tipo %s. ¡Demuestra lo que vales!" % str(gims[z][1])
		"jefe":
			nombre = "Jefe de la Liga"
			frase = "Has llegado muy lejos. Aquí termina tu camino... o empieza tu leyenda."
		"kai":
			nombre = "Kai"
			frase = "Otra vez tú. Esta vez no voy a contenerme."
		"villano":
			nombre = "Equipo Eclipse"
			frase = "¡El Eclipse lo cubrirá todo! Y tú no vas a impedirlo."
		_:
			var d: Dictionary = ent[h % ent.size()]
			nombre = str(d["n"])
			frase = str(d["f"])
	if Partida.hecho(clave_v):
		await _decir(["Buen combate. Me has dado una lección."], nombre)
		return
	if Partida.equipo.is_empty() or not Partida.hay_vivos():
		await _decir(["Vuelve cuando tu equipo esté en condiciones. Descansa en el Centro Digipoke."], nombre)
		return
	var lineas: Array = []
	if te_vio:
		lineas.append("¡Te ha visto!")
	lineas.append(frase)
	await _decir(lineas, nombre)
	var rivales: Array = _equipo_rival(i, e, t, z)
	var premio: int = int(rivales[rivales.size() - 1].nivel) * 14
	var res: Dictionary = await _correr_combate(rivales, false, nombre, premio)
	if res.get("gano", false):
		Partida.marcar(clave_v)
		if t == "lider" and not Partida.hecho("medalla:%d" % z):
			Partida.marcar("medalla:%d" % z)
			Partida.medallas += 1
			await _decir(["¡Has ganado la %s!" % str(gims[z][4]), "Ya tienes %d medalla(s)." % Partida.medallas], "")
		if t == "jefe" and Partida.medallas >= 8:
			Partida.campeon = true
		Partida.guardar()
	elif not Partida.hay_vivos():
		await _derrota()

## Pool de especies comunes de una zona (y de un tipo, si se pide).
func _pool(z: int, tipo: String = "") -> Array[int]:
	var lista: Array = Datos.cargar("especies")
	var r: Array[int] = []
	for id in lista.size():
		var s: Dictionary = lista[id]
		if id < 3 or s.get("leg", false) or s.get("jefe", false) or s.get("mit", false):
			continue
		if tipo != "" and str(s["t"]) != tipo:
			continue
		if absi(int(s.get("mapa", 0)) - z) <= (1 if tipo == "" else 8):
			r.append(id)
	if r.is_empty():
		for id in range(3, lista.size()):
			r.append(id)
	return r

func _equipo_rival(i: int, e: Dictionary, t: String, z: int) -> Array:
	var gims: Array = Datos.cargar("gimnasios")
	var zz: int = maxi(0, mapa.zona)
	var n: int = clampi(int(e.get("nE", 2)), 1, 6)
	var base: int = 3 + zz * 8 + int(e.get("dif", 0)) * 2
	var tipo: String = ""
	if t == "lider":
		n = int(gims[z][3])
		base = int(gims[z][2])
		tipo = str(gims[z][1])
	elif t == "jefe" or t == "kai" or t == "villano":
		n = 3
		base = 5 + zz * 8
	var pool: Array[int] = _pool(zz, tipo)
	var r: Array = []
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = absi(_clave(i).hash()) + 1
	for k in n:
		var id_e: int = pool[rng.randi() % pool.size()]
		var nv: int = base - (n - 1 - k) * 2 + rng.randi_range(0, 2)
		nv = maxi(2, nv)
		r.append(Luchador.crear(id_e, nv, Criatura.ataques_para(id_e, nv)))
	return r

## Abre el combate, esconde el mundo mientras dura y devuelve el resultado.
func _correr_combate(rivales: Array, es_salvaje: bool, nombre: String, premio: int) -> Dictionary:
	ocupado = true
	await _fade(1.0, 0.2)
	remove_child(mundo)
	jugador.visible = false
	cam.current = false
	await _fade(0.0, 0.2)
	var res: Dictionary = await Combate.lanzar(self, Partida.equipo, rivales, es_salvaje, nombre, premio)
	await _fade(1.0, 0.2)
	add_child(mundo)
	jugador.visible = true
	cam.current = true
	await _fade(0.0, 0.2)
	ocupado = false
	Partida.guardar()
	return res

func _derrota() -> void:
	await _decir(["Todos tus Digipokes están agotados...", "Corres a casa, donde te recuperas."])
	Partida.curar_equipo()
	Partida.monedas = maxi(0, Partida.monedas - Partida.monedas / 4)
	var p: Mapa = Mapa.cargar("p")
	var f: Vector2i = p.punto_llegada("", 0)
	await _cargar_mapa("p", f, Vector2i(0, 1))

func _encuentro() -> void:
	if Partida.equipo.is_empty() or not Partida.hay_vivos():
		return
	var z: int = maxi(0, mapa.zona)
	var pool: Array[int] = _pool(z)
	var id_e: int = pool[randi() % pool.size()]
	var nivel: int = 3 + z * 8 + randi() % 4
	var rival: Luchador = Luchador.crear(id_e, nivel, Criatura.ataques_para(id_e, nivel))
	var res: Dictionary = await _correr_combate([rival], true, "", 0)
	if not res.get("gano", false) and not res.get("huyo", false) and not Partida.hay_vivos():
		await _derrota()

# ------------------------------------------------------------------ NPC que pasean

func _mover_npcs(delta: float) -> void:
	if ocupado:
		return
	for i in ent_pos:
		if not ent_activa.get(i, false):
			continue
		var e: Dictionary = mapa.entidades[i]
		if int(e.get("mov", 0)) != 1 or str(e.get("t", "")) != "npc":
			continue
		ent_espera[i] = float(ent_espera.get(i, 2.0)) - delta
		if float(ent_espera[i]) > 0.0:
			continue
		ent_espera[i] = randf_range(1.2, 3.5)
		var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
		var d: Vector2i = dirs[randi() % 4]
		var c: Vector2i = ent_pos[i]
		var n: Vector2i = c + d
		var origen: Vector2i = Vector2i(int(e["x"]), int(e["y"]))
		if absi(n.x - origen.x) > 3 or absi(n.y - origen.y) > 3:
			continue
		if mapa.solido(n.x, n.y) or n == pos or _entidad_en(n) >= 0 or not mapa.salida_en(n.x, n.y).is_empty():
			continue
		if moviendo and (pos == n):
			continue
		ent_pos[i] = n
		var nodo: Node3D = mundo.nodos_entidad.get(i, null)
		if nodo is Personaje:
			var p: Personaje = nodo
			p.mirar(d)
			p.caminando = true
			var tw: Tween = create_tween()
			tw.tween_property(p, "position", Vector3(n.x + 0.5, 0.0, n.y + 0.5), 0.35)
			tw.finished.connect(func() -> void: p.caminando = false)

# ------------------------------------------------------------------ menú

func _menu() -> void:
	ocupado = true
	while true:
		var r: int = await _elegir("Menú", ["Mochila", "Guardar partida", "Partida nueva", "Salir del juego", "Seguir jugando"])
		if r == 0:
			var lineas: Array = []
			var txt: String = "Monedas: %d  ·  Medallas: %d\n" % [Partida.monedas, Partida.medallas]
			for k in Partida.inventario:
				if int(Partida.inventario[k]) > 0:
					txt += "%s x%d   " % [_nombre_item(str(k)), int(Partida.inventario[k])]
			lineas.append(txt)
			await dialogo.decir(lineas)
		elif r == 1:
			var ok: bool = Partida.guardar()
			await dialogo.decir(["Partida guardada." if ok else "No se pudo guardar la partida."])
		elif r == 2:
			var s: int = await _elegir("¿Borrar tu progreso?", ["Sí, empezar de nuevo", "No"])
			if s == 0:
				Partida.nueva()
				Partida.guardar()
				ocupado = false
				await _cargar_mapa(Partida.mapa, Vector2i(Partida.x, Partida.y), Partida.dir)
				return
		elif r == 3:
			Partida.guardar()
			get_tree().quit()
			return
		else:
			break
	ocupado = false

func _notification(que: int) -> void:
	if que == NOTIFICATION_WM_CLOSE_REQUEST and not modo_captura:
		Partida.guardar()

# ------------------------------------------------------------------ capturas

var _vistas: Array = [
	["pueblo", "p", 5, 12, 0],
	["ruta", "r0", 20, 14, 0],
	["casa", "i:p:0", 4, 6, 0],
	["ciudad", "c4", 27, 33, 0],
	["ciudad_noche", "c4", 27, 33, 2],
	["cueva", "u3", 3, 4, 0],
	["santuario", "q1", 9, 8, 0],
	["dialogo", "p", 5, 12, 0],
]

func preparar_captura(i: int) -> String:
	if i >= _vistas.size():
		return ""
	modo_captura = true
	var v: Array = _vistas[i]
	if not Mapa.existe(str(v[1])):
		return ""
	hora_forzada = int(v[4])
	var m: Mapa = Mapa.cargar(str(v[1]))
	var c: Vector2i = Vector2i(int(v[2]), int(v[3]))
	# Busca una casilla libre cerca por si la elegida es un obstáculo.
	for r in range(0, 6):
		var hallada: bool = false
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if not m.solido(c.x + dx, c.y + dy):
					c = Vector2i(c.x + dx, c.y + dy)
					hallada = true
					break
			if hallada:
				break
		if hallada:
			break
	_cargar_mapa(str(v[1]), c, Vector2i(0, -1), false)
	cartel_mapa.modulate.a = 0.0
	if str(v[0]) == "dialogo":
		dialogo.mostrar_fijo(["¡Cuídate mucho ahí fuera! Los Digipokes también necesitan dormir, ¿sabías?"], "Mamá")
	else:
		dialogo.ocultar()
	return str(v[0])
