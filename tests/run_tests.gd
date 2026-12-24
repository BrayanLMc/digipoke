extends SceneTree
## Pruebas automáticas de las reglas. Se ejecutan con:
##   godot --headless --path . --script tests/run_tests.gd
## Terminan con código 1 si alguna falla.

var fallos: int = 0
var total: int = 0

func ok(cond: bool, nombre: String) -> void:
	total += 1
	if cond:
		print("  PASA  ", nombre)
	else:
		fallos += 1
		print("  FALLA ", nombre)

func _init() -> void:
	print("== Pruebas de Digipoke ==")
	var especies: Array = Datos.cargar("especies")
	var ataques: Dictionary = Datos.cargar("ataques")
	ok(especies.size() == 53, "hay 53 familias de Digipokes")
	ok(ataques.size() >= 57, "hay al menos 57 ataques")

	# Fases de evolución
	ok(Reglas.fase(0, 1) == 0 and Reglas.fase(0, 16) == 1 and Reglas.fase(0, 36) == 2 and Reglas.fase(0, 60) == 3, "fases 1/16/36/60 del inicial de fuego")
	ok(Reglas.nombre(0, 1) == "Brasito" and Reglas.nombre(0, 60) == "Solarión", "nombres por fase")

	# Estadísticas (mismos números que el juego HTML)
	var s: Dictionary = Reglas.stats(0, 1)
	ok(int(s["ps"]) == 108 and int(s["atq"]) == 20 and int(s["def"]) == 10 and int(s["vel"]) == 12, "estadísticas del inicial a nivel 1")

	# Tipos
	ok(Reglas.eficacia("fuego", "planta") == 1.5, "fuego es fuerte contra planta")
	ok(Reglas.eficacia("planta", "fuego") == 0.75, "planta es débil contra fuego")
	ok(Reglas.eficacia("normal", "fuego") == 1.0, "normal es neutro")

	# Etapas
	ok(is_equal_approx(Reglas.mult_etapa(0), 1.0) and is_equal_approx(Reglas.mult_etapa(2), 2.0) and is_equal_approx(Reglas.mult_etapa(-2), 0.5), "multiplicador de etapas")
	ok(is_equal_approx(Reglas.mult_etapa(9), 4.0) and is_equal_approx(Reglas.mult_etapa(-9), 0.25), "las etapas se limitan a +-6")

	# Daño
	ok(Reglas.dano(21.0, 10.0, 1.0, 1.0, 100, false) == 19, "fórmula de daño")
	ok(Reglas.dano(21.0, 10.0, 1.0, 1.0, 100, true) == 7, "la protección divide el daño entre 3")
	ok(Reglas.dano(1.0, 500.0, 1.0, 1.0, 100, false) == 5, "el daño mínimo es 5")

	_pruebas_arte()
	_pruebas_motor()
	_pruebas_mundo()
	_pruebas_equipo()
	print("== %d pruebas, %d fallos ==" % [total, fallos])
	quit(1 if fallos > 0 else 0)

func _luchador(id: int, nivel: int, mv: Array, obj: String = "") -> Luchador:
	return Luchador.crear(id, nivel, mv, obj)

func _pruebas_motor() -> void:
	var m: MotorCombate = MotorCombate.new(12345)
	var lento: Luchador = _luchador(0, 5, ["normal0", "rapido"])
	var rapido: Luchador = _luchador(1, 60, ["normal0"])
	# Orden
	ok(m.quien_primero(lento, "normal0", rapido, "normal0") == 1, "el más rápido ataca primero")
	ok(m.quien_primero(lento, "rapido", rapido, "normal0") == 0, "la prioridad vence a la velocidad")
	var par: Luchador = _luchador(1, 60, ["normal0"])
	par.estado = "paralizado"
	var rival: Luchador = _luchador(1, 40, ["normal0"])
	ok(int(par.stats_efectivas()["vel"]) < int(_luchador(1, 60, []).stats_efectivas()["vel"]), "la parálisis reduce la velocidad")
	ok(m.quien_primero(par, "normal0", rival, "normal0") in [0, 1], "el orden siempre es 0 o 1")

	# Etapas
	var a: Luchador = _luchador(0, 30, ["normal0", "coraza", "mirada", "impulso"])
	var b: Luchador = _luchador(1, 30, ["normal0"])
	m.usar_ataque(a, b, "coraza")
	ok(int(a.etapas["def"]) == 2, "Coraza sube la defensa propia 2 etapas")
	for i in 5:
		m.usar_ataque(a, b, "coraza")
	ok(int(a.etapas["def"]) == 6, "las etapas no pasan de +6")
	m.usar_ataque(a, b, "mirada")
	ok(int(b.etapas["def"]) == -1, "Mirada Fiera baja la defensa del rival")
	m.usar_ataque(a, b, "impulso")
	ok(int(a.etapas["vel"]) == 2, "Impulso sube la velocidad 2 etapas")
	var antes: int = int(_luchador(0, 30, []).stats_efectivas()["def"])
	ok(int(a.stats_efectivas()["def"]) > antes * 3, "la defensa efectiva crece con las etapas")

	# Daño normal, eficacia y retroceso
	var at2: Luchador = _luchador(0, 40, ["filo", "normal0"])
	var de2: Luchador = _luchador(3, 40, ["normal0"])
	var ps_antes: int = at2.ps
	var r: Dictionary = m.usar_ataque(at2, de2, "filo", {"fallo": false, "critico": false, "variacion": 100})
	ok(int(r["dano"]) > 0 and de2.ps == de2.ps_max - int(r["dano"]), "Doble Filo hace daño")
	ok(at2.ps < ps_antes and at2.ps >= 1, "Doble Filo causa retroceso sin matar a quien ataca")

	# Fallo forzado
	var r2: Dictionary = m.usar_ataque(at2, de2, "normal0", {"fallo": true})
	ok(int(r2["dano"]) == 0 and str(r2["texto"]) == "El ataque falló.", "un fallo no hace daño")

	# Golpes múltiples
	var at3: Luchador = _luchador(0, 40, ["rafaga"])
	var de3: Luchador = _luchador(3, 40, [])
	var r3: Dictionary = m.usar_ataque(at3, de3, "rafaga", {"fallo": false, "critico": false, "variacion": 100})
	ok(int(r3["golpes"]) >= 2 and int(r3["golpes"]) <= 3, "Ráfaga golpea 2 o 3 veces")

	# Carga
	var at4: Luchador = _luchador(0, 60, ["hiper", "normal0"])
	var de4: Luchador = _luchador(3, 60, [])
	m.usar_ataque(at4, de4, "hiper", {"fallo": false, "critico": false, "variacion": 100})
	ok(at4.descansa, "Hiperrayo obliga a descansar")
	var ps_rival: int = de4.ps
	var r4: Dictionary = m.usar_ataque(at4, de4, "normal0", {"fallo": false})
	ok(de4.ps == ps_rival and not at4.descansa, "el turno de descanso no ataca")

	# Curación
	var at5: Luchador = _luchador(0, 30, ["respiro"])
	var de5: Luchador = _luchador(1, 30, [])
	at5.ps = 10
	m.usar_ataque(at5, de5, "respiro")
	ok(at5.ps == mini(at5.ps_max, 10 + roundi(float(at5.ps_max) * 0.5)), "Respiro cura la mitad de la vida máxima")

	# Objetos equipados
	var at6: Luchador = _luchador(0, 60, ["normal3"])
	var de6: Luchador = _luchador(3, 5, [], "foco")
	m.usar_ataque(at6, de6, "normal3", {"fallo": false, "critico": false, "variacion": 110})
	ok(de6.ps == 1 and de6.foco_usado, "la Banda Foco deja con 1 de vida un golpe mortal")
	var rr: Luchador = _luchador(0, 30, [], "restos")
	rr.ps = rr.ps_max - 50
	var antes_r: int = rr.ps
	m.fin_de_turno(rr)
	ok(rr.ps > antes_r, "Restos recupera vida al final del turno")

	# Determinismo
	var m1: MotorCombate = MotorCombate.new(777)
	var m2: MotorCombate = MotorCombate.new(777)
	var x1: Luchador = _luchador(0, 30, ["normal1"])
	var y1: Luchador = _luchador(3, 30, [])
	var x2: Luchador = _luchador(0, 30, ["normal1"])
	var y2: Luchador = _luchador(3, 30, [])
	var ra: Dictionary = m1.usar_ataque(x1, y1, "normal1")
	var rb: Dictionary = m2.usar_ataque(x2, y2, "normal1")
	ok(int(ra["dano"]) == int(rb["dano"]), "misma semilla, mismo resultado")

func _pruebas_arte() -> void:
	ok(Arte._normalizar("Solarión") == "solarion", "nombres de archivo sin tildes")
	ok(Arte._normalizar("Reina Abismal") == "reina_abismal", "nombres con espacios")
	ok(Arte._normalizar("Lich Calavex") == "lich_calavex", "nombres con dos palabras")
	var prompts: Array = Datos.cargar("arte_prompts")
	ok(prompts.size() == 128, "hay 128 prompts de arte")
	var unicos: Dictionary = {}
	for p in prompts:
		unicos[str(p["archivo"])] = true
	ok(unicos.size() == 128, "los 128 nombres de archivo son distintos")

func _alcanzables(m: Mapa, ini: Vector2i) -> Dictionary:
	var vistos: Dictionary = {}
	var cola: Array[Vector2i] = [ini]
	vistos[ini] = true
	while not cola.is_empty():
		var c: Vector2i = cola.pop_back()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if vistos.has(n) or not m.dentro(n.x, n.y):
				continue
			if m.solido(n.x, n.y) and m.salida_en(n.x, n.y).is_empty():
				continue
			vistos[n] = true
			if not m.salida_en(n.x, n.y).is_empty():
				continue   # las puertas son el final del camino
			cola.append(n)
	return vistos

func _pruebas_mundo() -> void:
	var indice: Dictionary = Datos.cargar("mapas_indice")
	ok(indice.size() == 225, "hay 225 mapas en el índice")
	var dims_mal: int = 0
	var destinos_mal: int = 0
	var llegadas_mal: int = 0
	var puertas_mal: int = 0
	var frentes_mal: int = 0
	var inalcanzables: int = 0
	var vacios: int = 0
	for id in indice:
		var m: Mapa = Mapa.cargar(str(id))
		if m == null:
			vacios += 1
			continue
		if m.filas.size() != m.h:
			dims_mal += 1
		for f in m.filas:
			if f.length() != m.w:
				dims_mal += 1
				break
		for k in m.salidas:
			if not Mapa.existe(str(m.salidas[k]["a"])):
				destinos_mal += 1
		for o in m.llegada:
			var l: Array = m.llegada[o]
			if m.solido(int(l[0]), int(l[1])):
				llegadas_mal += 1
		for i in m.casas.size():
			var c: Array = m.casas[i]
			var px: int = int(c[0]) + (int(c[2]) >> 1)
			var py: int = int(c[1]) + int(c[3]) - 1
			if m.casa_en_puerta(px, py) != i:
				puertas_mal += 1
			if not m.frente.has(str(i)):
				frentes_mal += 1
				continue
			var fr: Array = m.frente[str(i)]
			if int(fr[0]) != px or int(fr[1]) != py + 1 or m.solido(px, py + 1):
				frentes_mal += 1
			if not Mapa.existe("i:%s:%d" % [m.id, i]):
				puertas_mal += 1
		# Desde la primera llegada se llega a las demás y a todas las puertas de casa
		if m.llegada.size() > 0 and not m.interior:
			var l0: Array = m.llegada.values()[0]
			var ok_set: Dictionary = _alcanzables(m, Vector2i(int(l0[0]), int(l0[1])))
			for o in m.llegada:
				var l2: Array = m.llegada[o]
				if not ok_set.has(Vector2i(int(l2[0]), int(l2[1]))):
					inalcanzables += 1
			for i in m.casas.size():
				if m.frente.has(str(i)):
					var f2: Array = m.frente[str(i)]
					if not ok_set.has(Vector2i(int(f2[0]), int(f2[1]))):
						inalcanzables += 1
	ok(vacios == 0, "los 225 mapas cargan")
	ok(dims_mal == 0, "todos los mapas miden w x h")
	ok(destinos_mal == 0, "todas las puertas llevan a un mapa que existe")
	ok(llegadas_mal == 0, "las casillas de llegada son pisables")
	ok(puertas_mal == 0, "cada casa tiene su puerta y su interior")
	ok(frentes_mal == 0, "la casilla frente a cada puerta es pisable")
	print("   (inalcanzables: %d)" % inalcanzables)
	ok(inalcanzables == 0, "desde la entrada se llega a cada llegada y a cada puerta")
	# Pueblo inicial
	var p: Mapa = Mapa.cargar("p")
	ok(p.w == 46 and p.h == 32, "el pueblo inicial mide 46x32")
	ok(p.solido(0, 0) and not p.solido(5, 11), "bordes sólidos y la puerta de casa tiene paso delante")
	ok(p.casa_en_puerta(5, 10) == 0, "la puerta de la casa 0 está en (5,10)")
	ok(Tiles.es_hierba_alta("\"") and not Tiles.solido(";", false) and Tiles.solido("A", false), "leyenda de tiles")
	# Guardado
	Partida.nueva()
	Partida.mapa = "c4"
	Partida.x = 7
	Partida.y = 9
	Partida.dar("bola", 4)
	Partida.marcar("c4/a")
	ok(Partida.guardar("user://prueba_partida.json"), "se guarda la partida")
	Partida.nueva()
	ok(Partida.cargar("user://prueba_partida.json"), "se carga la partida")
	ok(Partida.mapa == "c4" and Partida.x == 7 and int(Partida.inventario["bola"]) == 14 and Partida.hecho("c4/a"), "la partida conserva lugar, objetos y sucesos")
	Partida.nueva()
	var dl: Dictionary = Datos.cargar("dialogos")
	ok(dl.has("generico") and dl.has("mama") and dl.has("enfermera"), "hay diálogos por rol")

func _pruebas_equipo() -> void:
	var a1: Array = Criatura.ataques_para(0, 1)
	ok(a1.size() == 2 and a1.has("normal0") and a1.has("fuego0"), "a nivel 1 se conocen 2 ataques")
	ok(Criatura.ataques_para(0, 60).size() == 4, "a nivel 60 se conocen 4 ataques")
	var d: Dictionary = Criatura.nueva(0, 1)
	ok(int(d["ps"]) == 108, "una criatura nueva empieza con la vida llena")
	var msgs: Array = Criatura.ganar_xp(d, 11)
	ok(int(d["nivel"]) == 2 and msgs.size() >= 2, "11 puntos de experiencia suben del nivel 1 al 2")
	ok(int(d["ps"]) > 108, "al subir de nivel gana vida")
	var e: Dictionary = Criatura.nueva(0, 15)
	var m2: Array = Criatura.ganar_xp(e, Criatura.xp_siguiente(15))
	var evo: bool = false
	for t in m2:
		if str(t).contains("evolucionando"):
			evo = true
	ok(int(e["nivel"]) == 16 and evo and Criatura.nombre(e) == "Flamarok", "a nivel 16 evoluciona a Flamarok")
	var l: Luchador = Criatura.a_luchador(e)
	ok(l.nivel == 16 and l.ps == int(e["ps"]), "de criatura a luchador conserva nivel y vida")
	Partida.nueva()
	Partida.agregar(Criatura.nueva(1, 7))
	for i in 6:
		Partida.agregar(Criatura.nueva(3, 3))
	ok(Partida.equipo.size() == 6 and Partida.caja.size() == 1, "el equipo admite 6 y el resto va a la caja")
	Partida.equipo[0]["ps"] = 1
	ok(Partida.hay_vivos(), "hay Digipokes en pie")
	Partida.curar_equipo()
	ok(int(Partida.equipo[0]["ps"]) == Criatura.ps_max(Partida.equipo[0]), "curar el equipo llena la vida")
	ok(Partida.guardar("user://prueba2.json"), "se guarda un equipo")
	Partida.nueva()
	ok(Partida.cargar("user://prueba2.json") and Partida.equipo.size() == 6 and typeof(Partida.equipo[0]["nivel"]) == TYPE_INT, "el equipo guardado se recupera con números enteros")
	Partida.nueva()
	var tex: Texture2D = Arte.provisional(5, 1)
	ok(tex != null and tex.get_width() == 512, "hay dibujo provisional para cualquier Digipoke")
	var mt: MotorCombate = MotorCombate.new(7)
	var yo: Luchador = Criatura.a_luchador(Criatura.nueva(0, 20))
	var el: Luchador = Criatura.a_luchador(Criatura.nueva(5, 20))
	var ps0: int = el.ps
	mt.usar_ataque(yo, el, str(yo.ataques[0]))
	ok(el.ps <= ps0, "un ataque de un Digipoke del equipo funciona con el motor")
