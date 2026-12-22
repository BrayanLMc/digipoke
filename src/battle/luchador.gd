class_name Luchador
extends RefCounted
## Un Digipoke dentro de un combate.

var especie: int = 0
var nivel: int = 1
var ps_max: int = 1
var ps: int = 1
var energia: int = 6
var etapas: Dictionary = {"atq": 0, "def": 0, "vel": 0}
var estado: String = ""
var guardia: bool = false
var descansa: bool = false
var foco_usado: bool = false
var objeto: String = ""
var evs: Dictionary = {}
var ataques: Array = []

static func crear(id: int, lvl: int, lista_ataques: Array, objeto_equipado: String = "", puntos: Dictionary = {}) -> Luchador:
	var l: Luchador = Luchador.new()
	l.especie = id
	l.nivel = lvl
	l.ataques = lista_ataques.duplicate()
	l.objeto = objeto_equipado
	l.evs = puntos.duplicate()
	l.ps_max = int(Reglas.stats(id, lvl, puntos)["ps"])
	l.ps = l.ps_max
	return l

func nombre() -> String:
	return Reglas.nombre(especie, nivel)

func tipo() -> String:
	return Reglas.tipo(especie)

## Estadísticas con puntos de entrenamiento, etapas y parálisis aplicados.
func stats_efectivas() -> Dictionary:
	var s: Dictionary = Reglas.stats(especie, nivel, evs)
	for clave in ["atq", "def", "vel"]:
		s[clave] = maxi(1, roundi(float(s[clave]) * Reglas.mult_etapa(int(etapas[clave]))))
	if estado == "paralizado":
		s["vel"] = maxi(1, roundi(float(s["vel"]) * 0.5))
	return s

func esta_vivo() -> bool:
	return ps > 0
