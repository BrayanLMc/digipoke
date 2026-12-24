class_name Criatura
extends RefCounted
## Un Digipoke del equipo del jugador, guardado como diccionario simple:
## {id, nivel, ps, xp, ataques}. Aquí están las reglas de experiencia y ataques.

static func nueva(id: int, nivel: int) -> Dictionary:
	var d: Dictionary = {"id": id, "nivel": nivel, "xp": 0, "ataques": []}
	d["ataques"] = ataques_para(id, nivel)
	d["ps"] = int(Reglas.stats(id, nivel)["ps"])
	return d

static func ataques_para(id: int, nivel: int) -> Array:
	var tipo: String = Reglas.tipo(id)
	var candidatos: Array = []
	for pref in ["normal", tipo]:
		for i in 4:
			var k: String = "%s%d" % [pref, i]
			var todos: Dictionary = Datos.cargar("ataques")
			if todos.has(k) and int(todos[k]["lv"]) <= nivel:
				candidatos.append(k)
	candidatos.sort_custom(func(a: String, b: String) -> bool:
		return int(Reglas.ataque(a)["lv"]) > int(Reglas.ataque(b)["lv"]))
	var r: Array = []
	for k in candidatos:
		if r.size() < 4:
			r.append(k)
	r.reverse()
	return r

static func xp_siguiente(nivel: int) -> int:
	return int(10.0 + float(nivel) * float(nivel) * 1.6)

static func ps_max(d: Dictionary) -> int:
	return int(Reglas.stats(int(d["id"]), int(d["nivel"]))["ps"])

static func nombre(d: Dictionary) -> String:
	return Reglas.nombre(int(d["id"]), int(d["nivel"]))

static func a_luchador(d: Dictionary) -> Luchador:
	var l: Luchador = Luchador.crear(int(d["id"]), int(d["nivel"]), d["ataques"])
	l.ps = clampi(int(d["ps"]), 0, l.ps_max)
	return l

## Suma experiencia y devuelve los mensajes (subidas de nivel, evolución, ataques nuevos).
static func ganar_xp(d: Dictionary, cantidad: int) -> Array:
	var msgs: Array = []
	d["xp"] = int(d["xp"]) + cantidad
	msgs.append("%s gana %d puntos de experiencia." % [nombre(d), cantidad])
	while int(d["xp"]) >= xp_siguiente(int(d["nivel"])) and int(d["nivel"]) < 100:
		d["xp"] = int(d["xp"]) - xp_siguiente(int(d["nivel"]))
		var antes: String = nombre(d)
		var ps_antes: int = ps_max(d)
		d["nivel"] = int(d["nivel"]) + 1
		var ganado: int = ps_max(d) - ps_antes
		if int(d["ps"]) > 0:
			d["ps"] = int(d["ps"]) + ganado
		msgs.append("¡%s sube al nivel %d!" % [antes, int(d["nivel"])])
		var despues: String = nombre(d)
		if despues != antes:
			msgs.append("¡%s está evolucionando! ¡Ahora es %s!" % [antes, despues])
		for k in ataques_para(int(d["id"]), int(d["nivel"])):
			if not (d["ataques"] as Array).has(k):
				if (d["ataques"] as Array).size() >= 4:
					var viejo: String = str((d["ataques"] as Array)[0])
					(d["ataques"] as Array).remove_at(0)
					msgs.append("%s olvidó %s." % [despues, str(Reglas.ataque(viejo)["n"])])
				(d["ataques"] as Array).append(k)
				msgs.append("¡%s aprendió %s!" % [despues, str(Reglas.ataque(k)["n"])])
	return msgs
