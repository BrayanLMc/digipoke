extends Node3D
## Abre un combate de prueba (para capturas y para probar sin jugar todo el mundo).

var c: Combate

func _ready() -> void:
	Entrada.registrar()
	Partida.nueva()
	var eq: Array = [Criatura.nueva(0, 18), Criatura.nueva(1, 14)]
	var riv: Array = [Luchador.crear(5, 17, Criatura.ataques_para(5, 17)), Luchador.crear(7, 17, Criatura.ataques_para(7, 17))]
	c = Combate.new()
	add_child(c)
	c.equipo = eq
	c.rivales = riv
	c.salvaje = false
	c.nombre_rival = "Entrenadora Rosa"
	c.recompensa = 200
	c.correr()

func preparar_captura(i: int) -> String:
	if i == 0:
		return "combate_dialogo"
	if i == 1:
		c.dialogo.avanzar.emit()
		return ""
	return ""
