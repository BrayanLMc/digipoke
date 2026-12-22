class_name MotorCombate
extends RefCounted
## Reglas de un combate: orden por velocidad y prioridad, ataques, etapas, retroceso,
## golpes múltiples, ataques de carga y objetos equipados. No dibuja nada.

var rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _init(semilla: int = 0) -> void:
	if semilla != 0:
		rng.seed = semilla
	else:
		rng.randomize()

static func prioridad(ataque_id: String) -> int:
	if ataque_id == "":
		return 0
	return int(Reglas.ataque(ataque_id).get("pri", 0))

## Devuelve 0 si actúa primero A y 1 si actúa primero B.
func quien_primero(a: Luchador, ataque_a: String, b: Luchador, ataque_b: String) -> int:
	var pa: int = prioridad(ataque_a)
	var pb: int = prioridad(ataque_b)
	if pa != pb:
		return 0 if pa > pb else 1
	var va: int = int(a.stats_efectivas()["vel"])
	var vb: int = int(b.stats_efectivas()["vel"])
	if va != vb:
		return 0 if va > vb else 1
	return rng.randi_range(0, 1)

func _cambiar_etapa(l: Luchador, estadistica: String, delta: int) -> String:
	var antes: int = int(l.etapas[estadistica])
	var nuevo: int = clampi(antes + delta, -6, 6)
	l.etapas[estadistica] = nuevo
	var nombres: Dictionary = {"atq": "ataque", "def": "defensa", "vel": "velocidad"}
	if nuevo == antes:
		return "%s ya no puede %s más su %s." % [l.nombre(), "subir" if delta > 0 else "bajar", nombres[estadistica]]
	return "%s: %s%s %s." % [l.nombre(), "sube" if delta > 0 else "baja", " mucho" if absi(delta) > 1 else "", nombres[estadistica]]

## Un golpe de daño. "forzar" permite fijar resultados en las pruebas:
## {"fallo": bool, "critico": bool, "variacion": int}
func _golpe(at: Luchador, de: Luchador, a: Dictionary, forzar: Dictionary) -> Dictionary:
	var s: Dictionary = at.stats_efectivas()
	var sd: Dictionary = de.stats_efectivas()
	var fallo: bool
	if forzar.has("fallo"):
		fallo = bool(forzar["fallo"])
	else:
		var prob: float = clampf((float(sd["vel"]) - float(s["vel"])) / 200.0 + 0.06, 0.03, 0.2)
		fallo = rng.randf() < prob or (float(a["p"]) > 2.4 and rng.randf() < 0.2)
	if fallo:
		return {"dano": 0, "fallo": true, "critico": false, "eficacia": 1.0}
	var x: float = Reglas.eficacia(str(a["t"]), de.tipo())
	var critico: bool = bool(forzar["critico"]) if forzar.has("critico") else rng.randf() < 0.1
	if critico:
		x *= 1.5
	var variacion: int = int(forzar["variacion"]) if forzar.has("variacion") else rng.randi_range(90, 110)
	var d: int = Reglas.dano(float(s["atq"]), float(sd["def"]), float(a["p"]), x, variacion, de.guardia)
	if at.objeto == "lente" and rng.randf() < 0.12 and not critico:
		d += maxi(1, roundi(float(d) * 0.5))
		critico = true
	var antes: int = de.ps
	de.ps = maxi(0, de.ps - d)
	if de.ps == 0 and antes == de.ps_max and de.objeto == "foco" and not de.foco_usado:
		de.foco_usado = true
		de.ps = 1
	return {"dano": antes - de.ps, "fallo": false, "critico": critico, "eficacia": Reglas.eficacia(str(a["t"]), de.tipo())}

## Usa un ataque. Devuelve {"texto": String, "dano": int, "golpes": int}.
func usar_ataque(at: Luchador, de: Luchador, ataque_id: String, forzar: Dictionary = {}) -> Dictionary:
	if at.descansa:
		at.descansa = false
		return {"texto": "%s se recupera del esfuerzo." % at.nombre(), "dano": 0, "golpes": 0}
	var a: Dictionary = Reglas.ataque(ataque_id)
	at.energia -= int(a.get("c", 0))
	# Ataques de utilidad: etapas o curación
	if a.get("ef", "") == "s":
		if a.has("cura"):
			var q: int = roundi(float(at.ps_max) * float(a["cura"]))
			var h: int = mini(at.ps_max, at.ps + q) - at.ps
			at.ps += h
			return {"texto": "%s recupera %d de vida." % [at.nombre(), h], "dano": 0, "golpes": 0}
		var par: Array = a["s"]
		var objetivo: Luchador = at if int(par[2]) == 1 else de
		return {"texto": _cambiar_etapa(objetivo, str(par[0]), int(par[1])), "dano": 0, "golpes": 0}
	# Protección
	if float(a.get("p", 0)) == 0.0:
		at.energia = mini(6, at.energia + 2)
		at.guardia = true
		return {"texto": "%s se protege." % at.nombre(), "dano": 0, "golpes": 0}
	# Ataques de daño
	var total: int = 0
	var golpes: int = 0
	var repeticiones: int = rng.randi_range(2, 3) if a.has("multi") else 1
	var critico: bool = false
	var texto: String = ""
	for i in repeticiones:
		if not de.esta_vivo():
			break
		var r: Dictionary = _golpe(at, de, a, forzar)
		if r["fallo"]:
			if golpes == 0:
				return {"texto": "El ataque falló.", "dano": 0, "golpes": 0}
			break
		golpes += 1
		total += int(r["dano"])
		critico = critico or bool(r["critico"])
		var ef: float = float(r["eficacia"])
		if ef > 1.0:
			texto = " ¡Súper eficaz!"
		elif ef < 1.0:
			texto = " Poco eficaz."
	var resumen: String = "%s: %s -%d." % [at.nombre(), str(a["n"]), total]
	if golpes > 1:
		resumen = "%s: %s golpea %d veces (-%d)." % [at.nombre(), str(a["n"]), golpes, total]
	resumen += texto
	if critico:
		resumen += " ¡Crítico!"
	if a.has("dr"):
		at.ps = mini(at.ps_max, at.ps + roundi(float(total) * 0.6))
	if a.has("rec") and total > 0:
		var q2: int = maxi(1, roundi(float(total) * float(a["rec"])))
		at.ps = maxi(1, at.ps - q2)
		resumen += " Retroceso -%d." % q2
	if a.has("carga"):
		at.descansa = true
		resumen += " Necesita recuperarse."
	return {"texto": resumen, "dano": total, "golpes": golpes}

## Efectos de fin de turno (Restos).
func fin_de_turno(l: Luchador) -> String:
	if l.esta_vivo() and l.objeto == "restos" and l.ps < l.ps_max:
		var h: int = mini(l.ps_max - l.ps, maxi(1, roundi(float(l.ps_max) * 0.06)))
		l.ps += h
		return "%s recupera %d con los Restos." % [l.nombre(), h]
	return ""
