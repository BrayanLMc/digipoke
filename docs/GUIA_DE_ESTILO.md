# Guía de estilo visual de Digipoke

## Dirección general
- **Mundo:** 2.5D moderno. Escenario en 3D con luces y sombras dinámicas, brillo (glow), niebla y profundidad de campo; personajes y Digipokes como figuras con volumen que miran siempre a la cámara. Referencia de ambiente: ciudades y rutas limpias, de colores vivos, con luz cálida (inspiración, no copia).
- **Digipokes:** formas grandes y legibles en silueta, contorno oscuro uniforme, sombreado de 3 tonos (luz, base, sombra) con luz desde arriba a la izquierda y brillo de borde.

## Reglas de diseño de una criatura
1. **Silueta primero:** se debe reconocer por la sombra. Cada especie tiene una forma distintiva (cuernos, cola, cresta).
2. **Contorno:** color `#241020`, trazo redondeado. Mismo grosor visual en todas las formas.
3. **Ojos:** grandes y brillantes; con cada evolución se vuelven más estrechos y serios.
4. **Evolución:** cada etapa cambia la anatomía, no solo el tamaño. Etapa 1 = redondo y tierno; 2 = ágil; 3 = poderoso, con armadura natural; 4 = majestuoso, con rasgo de leyenda (halo, alas, corona).
5. **Tipo:** cada tipo tiene paleta, elemento y motivo propios (fuego: llamas y cuernos; agua: aletas y gotas; planta: hojas y flores; etc.).
6. **Partes separadas para animar:** cada dibujo se organiza en capas (`cola`, `cuerpo`, `cabeza`, `brazos`, `llamas`…) para poder moverlas en Godot.

## Cómo se genera
Los dibujos se crean con `tools/arte/` (Python): `lib.py` (herramientas de forma, sombra, ojos y llamas), `fuego.py` (línea de fuego) y `render.py` (SVG → PNG).
