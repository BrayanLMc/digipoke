class_name Tiles
extends RefCounted
## Leyenda de los mapas: qué significa cada letra y si se puede pisar.
## Es la misma leyenda del juego HTML, para poder reutilizar los 225 mapas.

const CAMINABLES_EXT: String = ".=:;\"b+"
const SOLIDOS_INT: String = "#kvtbcpmPsfxeBXY"
## Letras que en el exterior son mobiliario o adorno (no edificios).
const DECORADOS: String = "klFmSBVECy$"

static func solido(c: String, interior: bool) -> bool:
	if c == "":
		return true
	if interior:
		return SOLIDOS_INT.contains(c)
	return not CAMINABLES_EXT.contains(c)

static func es_agua(c: String) -> bool:
	return c == "~"

static func es_hierba_alta(c: String) -> bool:
	return c == "\""

## Paleta por zona (0 a 9). La zona -1 es el pueblo inicial.
const HIERBA: Array[String] = [
	"#7fbf5b", "#5fb3a0", "#a8c24e", "#4fa85a", "#b8a24a",
	"#9ecbd8", "#7a6aa8", "#6f9a5a", "#c4b07a", "#7a8aa8",
]
const MURO: Array[String] = [
	"#6c6a62", "#4a6a7a", "#6a5a3a", "#3a5a3a", "#6a3a2a",
	"#7a8aa0", "#3a2a4a", "#4a5a4a", "#6a5a4a", "#4a4a5a",
]

static func color_hierba(zona: int) -> Color:
	return Color(HIERBA[clampi(zona, 0, HIERBA.size() - 1)])

static func color_muro(zona: int) -> Color:
	return Color(MURO[clampi(zona, 0, MURO.size() - 1)])

## Color determinista por casilla (da textura sin usar imágenes).
static func ruido(x: int, y: int, semilla: int = 0) -> float:
	var h: int = (x * 73856093) ^ (y * 19349663) ^ (semilla * 83492791)
	h = absi(h) % 1000
	return float(h) / 1000.0
