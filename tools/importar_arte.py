"""Importa las imágenes de Digipokes generadas fuera (fondo liso) al proyecto.

Uso:  python3 tools/importar_arte.py CARPETA_ENTRADA [--salida art/digipokes] [--tamano 1024]

- Cada imagen debe llamarse como en docs/arte/lista_digipokes.csv (por ejemplo 00_0_brasito.png
  o 00_0_brasito_espalda.png). Se acepta .png, .jpg, .jpeg y .webp.
- Quita el fondo liso (se detecta solo, por las esquinas), recorta, centra en un cuadrado con margen,
  suaviza el borde y guarda un PNG con transparencia.
- Imprime un informe: archivos aceptados, los que no se reconocen y los que tienen el fondo dudoso.
"""
import argparse, pathlib, sys
from collections import deque
import numpy as np
from PIL import Image, ImageFilter

EXT = {'.png', '.jpg', '.jpeg', '.webp'}

def quitar_fondo(img: Image.Image, tol: float = 38.0):
    """Devuelve (imagen RGBA, porcentaje de fondo quitado, ok)."""
    rgb = np.asarray(img.convert('RGB')).astype(np.float32)
    h, w, _ = rgb.shape
    esquinas = np.array([rgb[:6, :6], rgb[:6, -6:], rgb[-6:, :6], rgb[-6:, -6:]]).reshape(-1, 3)
    fondo = np.median(esquinas, axis=0)
    dispersion = float(np.max(np.std(esquinas, axis=0)))
    dist = np.sqrt(((rgb - fondo) ** 2).sum(axis=2))
    candidato = dist < tol
    # Fondos de color vivo (magenta o verde): también cuenta como fondo cualquier tono casi igual
    # del mismo matiz aunque sea más oscuro (sombras proyectadas sobre el fondo).
    mx, mn = rgb.max(axis=2), rgb.min(axis=2)
    sat = (mx - mn) / np.maximum(mx, 1.0)
    if float(fondo.max() - fondo.min()) / max(float(fondo.max()), 1.0) > 0.6:
        bx, bn = float(fondo.max()), float(fondo.min())
        def matiz(r, g, b_):
            m1, m2 = max(r, g, b_), min(r, g, b_)
            d = (m1 - m2) or 1.0
            if m1 == r: hh = ((g - b_) / d) % 6
            elif m1 == g: hh = (b_ - r) / d + 2
            else: hh = (r - g) / d + 4
            return hh * 60.0
        hb = matiz(*[float(v) for v in fondo])
        R, G, B_ = rgb[:, :, 0], rgb[:, :, 1], rgb[:, :, 2]
        d = np.maximum(mx - mn, 1.0)
        hh = np.where(mx == R, ((G - B_) / d) % 6, np.where(mx == G, (B_ - R) / d + 2, (R - G) / d + 4)) * 60.0
        dh = np.minimum(np.abs(hh - hb), 360.0 - np.abs(hh - hb))
        candidato = candidato | ((dh < 14.0) & (sat > 0.6) & (mx > 95))
    # Relleno desde los bordes: solo se quita el fondo conectado con el borde de la imagen
    visto = np.zeros((h, w), bool)
    cola = deque()
    for x in range(w):
        for y in (0, h - 1):
            if candidato[y, x] and not visto[y, x]:
                visto[y, x] = True; cola.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if candidato[y, x] and not visto[y, x]:
                visto[y, x] = True; cola.append((y, x))
    while cola:
        y, x = cola.popleft()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = y + dy, x + dx
            if 0 <= ny < h and 0 <= nx < w and candidato[ny, nx] and not visto[ny, nx]:
                visto[ny, nx] = True; cola.append((ny, nx))
    # Huecos cerrados (entre patas, bajo la cola): también se quitan si el color es casi idéntico al fondo
    visto = visto | (dist < tol * 0.75)
    if float(fondo.max() - fondo.min()) / max(float(fondo.max()), 1.0) > 0.6:
        visto = visto | candidato
    alfa = np.where(visto, 0, 255).astype(np.uint8)
    # Borde suave: se erosiona 1 px y se difumina un poco
    a = Image.fromarray(alfa).filter(ImageFilter.MinFilter(5)).filter(ImageFilter.GaussianBlur(1.0))
    arr = np.asarray(img.convert('RGB')).astype(np.float32)
    al = np.asarray(a).astype(np.float32) / 255.0
    salida = np.dstack([arr.astype(np.uint8), (al * 255).astype(np.uint8)])
    pct = 100.0 * float(visto.mean())
    ok = dispersion < 18.0 and 20.0 < pct < 92.0
    return Image.fromarray(salida, 'RGBA'), pct, ok

def encuadrar(img: Image.Image, tamano: int, margen: float = 0.06):
    caja = img.getchannel('A').point(lambda v: 255 if v > 24 else 0).getbbox()
    if caja is None:
        return img.resize((tamano, tamano))
    rec = img.crop(caja)
    lado = int(max(rec.size) / (1 - 2 * margen))
    lienzo = Image.new('RGBA', (lado, lado), (0, 0, 0, 0))
    # los pies quedan abajo: se centra en horizontal y se apoya con margen en vertical
    lienzo.paste(rec, ((lado - rec.width) // 2, lado - rec.height - int(lado * margen)), rec)
    return lienzo.resize((tamano, tamano), Image.LANCZOS)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('entrada'); ap.add_argument('--salida', default='art/digipokes'); ap.add_argument('--tamano', type=int, default=1024)
    a = ap.parse_args()
    raiz = pathlib.Path(__file__).resolve().parent.parent
    import csv
    validos = {}
    with open(raiz / 'docs/arte/lista_digipokes.csv', encoding='utf-8') as fh:
        for r in csv.DictReader(fh):
            validos[r['archivo_frente'][:-4]] = r['nombre']; validos[r['archivo_espalda'][:-4]] = r['nombre'] + ' (espalda)'
    salida = pathlib.Path(a.salida) if pathlib.Path(a.salida).is_absolute() else raiz / a.salida
    salida.mkdir(parents=True, exist_ok=True)
    buenos, dudosos, raros = [], [], []
    for f in sorted(pathlib.Path(a.entrada).iterdir()):
        if f.suffix.lower() not in EXT: continue
        clave = f.stem.lower().replace(' ', '_')
        if clave not in validos: raros.append(f.name); continue
        img, pct, ok = quitar_fondo(Image.open(f))
        encuadrar(img, a.tamano).save(salida / (clave + '.png'))
        (buenos if ok else dudosos).append((f.name, round(pct)))
    print(f'Importadas {len(buenos) + len(dudosos)} imágenes a {salida}')
    print(f'  Correctas: {len(buenos)}')
    for n, p in dudosos: print(f'  REVISAR (fondo dudoso, {p}% quitado): {n}')
    for n in raros: print(f'  NO RECONOCIDA (el nombre no está en la lista): {n}')
    faltan = sorted(k for k in validos if not k.endswith('_espalda') and not (salida / (k + '.png')).exists())
    print(f'  Faltan {len(faltan)} de {sum(1 for k in validos if not k.endswith("_espalda"))} formas de frente')
    sys.exit(0)

if __name__ == '__main__':
    main()
