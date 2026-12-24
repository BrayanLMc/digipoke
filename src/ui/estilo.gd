class_name Estilo
extends RefCounted
## Aspecto común de los paneles: azul noche, borde claro, esquinas redondeadas.

static func panel(opaco: float = 0.92) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = Color(0.07, 0.1, 0.2, opaco)
	s.border_color = Color("#9ec8ff")
	s.set_border_width_all(3)
	s.set_corner_radius_all(14)
	s.content_margin_left = 20
	s.content_margin_right = 20
	s.content_margin_top = 14
	s.content_margin_bottom = 14
	s.shadow_color = Color(0, 0, 0, 0.45)
	s.shadow_size = 8
	return s

static func boton(resaltado: bool) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = Color("#2a4a8a") if resaltado else Color(0.1, 0.14, 0.28, 0.0)
	s.border_color = Color("#ffe070") if resaltado else Color(0, 0, 0, 0)
	s.set_border_width_all(2)
	s.set_corner_radius_all(8)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s
