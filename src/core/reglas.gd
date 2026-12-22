class_name Reglas
extends RefCounted
## Reglas puras del juego: fases de evolución, estadísticas, eficacia de tipos y daño.
## No depende de ninguna escena, así que se puede probar sin abrir el juego.

static func especie(id: int) -> Dictionary:
	var lista: Array = Datos.cargar("especies")
	return lista[id]

static func ataque(id: String) -> Dictionary:
	var todos: Dictionary = Datos.cargar("ataques")
	return todos[id]

## Fase de evolución (0 a 3) según el nivel.
static func fase(id: int, nivel: int) -> int:
	var ev: Array = especie(id)["ev"]
	var n: int = 0
	for x in ev:
		if nivel >= int(x):
			n += 1
	return maxi(0, n - 1)

static func nombre(id: int, nivel: int) -> String:
	var nombres: Array = especie(id)["n"]
	return str(nombres[mini(fase(id, nivel), nombres.size() - 1)])

static func tipo(id: int) -> String:
	return str(especie(id)["t"])

## Estadísticas base de una especie a cierto nivel. "evs" suma hasta +6% por estadística.
static func stats(id: int, nivel: int, evs: Dictionary = {}) -> Dictionary:
	var d: Dictionary = especie(id)
	var k: float
	if d.get("leg", false):
		k = 1.4
	elif id < 3:
		k = 1.08
	elif d.get("jefe", false):
		k = 1.15
	else:
		k = 0.9 + float(d.get("r", 0)) * 0.05 + float(d.get("mapa", 0)) * 0.012
	k *= 1.0 + float(fase(id, nivel)) * 0.1
	var n: float = float(nivel)
	var s: Dictionary = {
		"ps": roundi((90.0 + n * 10.0) * k),
		"atq": roundi((16.0 + n * 2.2) * k),
		"def": roundi((8.0 + n * 1.3) * k),
		"vel": roundi((10.0 + n * 1.5) * k),
	}
	for clave in evs:
		if s.has(clave):
			s[clave] = roundi(float(s[clave]) * (1.0 + float(evs[clave]) / 800.0))
	return s

## 1.5 si el ataque es fuerte contra el tipo, 0.75 si es débil, 1.0 en otro caso.
static func eficacia(tipo_ataque: String, tipo_defensa: String) -> float:
	var tabla: Dictionary = Datos.cargar("tabla_tipos")
	var fuertes: Array = tabla.get(tipo_ataque, [])
	if tipo_defensa in fuertes:
		return 1.5
	var inversa: Array = tabla.get(tipo_defensa, [])
	if tipo_ataque in inversa:
		return 0.75
	return 1.0

## Multiplicador de una etapa de estadística (-6 a +6).
static func mult_etapa(n: int) -> float:
	var e: int = clampi(n, -6, 6)
	if e >= 0:
		return (2.0 + e) / 2.0
	return 2.0 / (2.0 - e)

## Fórmula de daño del juego. "variacion" va de 90 a 110.
static func dano(atq: float, def: float, poder: float, eficaz: float, variacion: int, guardia: bool) -> int:
	var d: int = maxi(5, roundi((atq * poder * eficaz * 1.15 - def * 0.55) * float(variacion) / 100.0))
	if guardia:
		d = ceili(float(d) / 3.0)
	return d
