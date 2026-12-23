# Cómo generar el arte de los Digipokes (Camino 3)

Son **128 formas** (53 familias). Cada una tiene su prompt listo en `lista_digipokes.csv` (columna `prompt_frente`) y en `data/arte_prompts.json` (que además trae el prompt de espalda). No hace falta empezar por todas.

## 1. Elegir el generador
Sirve cualquiera que permita **imagen de referencia** (para repetir el estilo) y tenga licencia que permita usar las imágenes en un juego. Revisa sus términos de uso antes de publicar el juego. Si solo es para tu hermano y para ti, el riesgo es mucho menor.

## 2. Fijar el estilo con 3 criaturas piloto (hazlo primero)
1. Genera `00_0_brasito`, `00_2_volcanrex` y `01_0_gotin` con sus prompts.
2. Repite cada una hasta que te encante. **Ese es el estilo oficial.**
3. Para todas las demás, **sube esas 3 imágenes como referencia de estilo** junto con el prompt. Así todas se parecen entre sí.
4. Cuando las 3 estén bien, me las pasas y yo las pruebo en el juego antes de que generes las otras 125.

## 3. Reglas para que se puedan usar
- **Fondo liso de un solo color** (magenta `#FF00FF`; verde `#00FF00` para tipo sombra). Si el generador pone otro fondo liso, también sirve.
- **Una sola criatura**, de cuerpo completo, sin texto, sin marco, sin suelo ni sombra.
- **Vista 3/4 de frente**, mirando a la derecha o a la izquierda (da igual, yo la volteo).
- Resolución de **1024 px o más**.
- Cada evolución debe parecer **la misma criatura, más desarrollada**: mismos colores y rasgos.
- Nombre del archivo **exacto**, como en la lista: `00_0_brasito.png`, `00_1_flamarok.png`… (`ID_forma_nombre`). Con "forma" empezando en 0.
- **Espalda (opcional):** `00_0_brasito_espalda.png`. Solo la necesitan los Digipokes que uses tú en combate. Si no la hay, el juego usa la de frente.

## 4. Orden recomendado
1. Los 3 pilotos.
2. Los 3 iniciales completos (12 formas).
3. Línea por tipo, una a la vez (fuego, agua, planta, rayo, hielo, roca, sombra, dragón).
4. Jefes y legendarios.

## 5. Meterlos al proyecto
Pon las imágenes en una carpeta y ejecuta (en tu PC con Python, o me las pasas y lo hago yo):

```
python tools/importar_arte.py carpeta_con_imagenes
```

Quita el fondo, recorta, centra, y deja los PNG transparentes en `art/digipokes/`. Te dice cuáles tienen el fondo dudoso y cuáles faltan. Luego se suben al repositorio y GitHub vuelve a compilar el juego.

También me las puedes pasar por aquí (adjuntas) y yo hago el paso 5.
