"""Herramientas para dibujar Digipokes en SVG con sombreado de celdas y luz de borde."""
import itertools
OUT = "#241020"   # color de contorno común a todos los Digipokes
_ids = itertools.count(1)

def spline(pts, closed=True, k=0.5):
    """Curva suave (Catmull-Rom -> Bezier) por los puntos dados."""
    n = len(pts)
    if n < 3: return "M%g,%g L%g,%g" % (pts[0] + pts[-1])
    d = "M%g,%g " % pts[0]
    rng = range(n) if closed else range(n - 1)
    for i in rng:
        p0 = pts[(i - 1) % n] if (closed or i > 0) else pts[i]
        p1 = pts[i]; p2 = pts[(i + 1) % n]
        p3 = pts[(i + 2) % n] if (closed or i + 2 < n) else p2
        c1 = (p1[0] + (p2[0] - p0[0]) * k / 3 * 2 * 0.5 * 1.0, p1[1] + (p2[1] - p0[1]) * k / 3 * 2 * 0.5 * 1.0)
        c2 = (p2[0] - (p3[0] - p1[0]) * k / 3 * 2 * 0.5 * 1.0, p2[1] - (p3[1] - p1[1]) * k / 3 * 2 * 0.5 * 1.0)
        d += "C%g,%g %g,%g %g,%g " % (c1 + c2 + p2)
    return d + ("Z" if closed else "")

def mix(a, b, t):
    ca = [int(a[i:i + 2], 16) for i in (1, 3, 5)]; cb = [int(b[i:i + 2], 16) for i in (1, 3, 5)]
    return "#%02x%02x%02x" % tuple(round(ca[i] + (cb[i] - ca[i]) * t) for i in range(3))

class Art:
    def __init__(self): self.defs = []; self.parts = {}; self.order = []
    def add(self, part, svg):
        if part not in self.parts: self.parts[part] = []; self.order.append(part)
        self.parts[part].append(svg)

    def shape(self, part, d, base, sw=6, ox=14, oy=16, hx=9, hy=10, shade=None, light=None, extra="", grad=True, outline=True, rim=None):
        """Forma con sombra inferior-derecha, luz superior-izquierda y contorno."""
        i = next(_ids)
        shade = shade or mix(base, "#1a0a30", .38); light = light or mix(base, "#ffffff", .5)
        top = mix(base, "#ffffff", .12) if grad else base; bot = mix(base, "#000000", .06) if grad else base
        self.defs.append(f'<clipPath id="c{i}"><path d="{d}"/></clipPath>'
                         f'<linearGradient id="g{i}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{top}"/><stop offset="1" stop-color="{bot}"/></linearGradient>'
                         f'<mask id="m{i}"><rect x="-2000" y="-2000" width="5000" height="5000" fill="#000"/><path d="{d}" fill="#fff"/><path d="{d}" fill="#000" transform="translate({hx},{hy})"/></mask>')
        s = f'<g>'
        s += f'<path d="{d}" fill="{shade}"/>'
        s += f'<g clip-path="url(#c{i})"><path d="{d}" fill="url(#g{i})" transform="translate({-ox},{-oy})"/>'
        s += f'<path d="{d}" fill="{light}" mask="url(#m{i})" opacity=".85"/>'
        if rim: s += f'<path d="{d}" fill="none" stroke="{rim}" stroke-width="10" transform="translate({-6},{-6})" opacity=".0"/>'
        s += extra + '</g>'
        if outline: s += f'<path d="{d}" fill="none" stroke="{OUT}" stroke-width="{sw}" stroke-linejoin="round" stroke-linecap="round"/>'
        s += '</g>'
        self.add(part, s)

    def flat(self, part, d, fill, sw=4, opacity=1):
        self.add(part, f'<path d="{d}" fill="{fill}" stroke="{OUT if sw else "none"}" stroke-width="{sw}" stroke-linejoin="round" opacity="{opacity}"/>')

    def eye(self, part, cx, cy, rx, ry, iris="#ffb020", rot=0, look=(0, 0)):
        i = next(_ids)
        self.defs.append(f'<radialGradient id="e{i}" cx=".5" cy=".35" r=".75"><stop offset="0" stop-color="{mix(iris, "#ffffff", .35)}"/><stop offset=".55" stop-color="{iris}"/><stop offset="1" stop-color="{mix(iris, "#200010", .7)}"/></radialGradient>')
        lx, ly = look
        s = f'<g transform="rotate({rot} {cx} {cy})"><ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="#fffaf0" stroke="{OUT}" stroke-width="5"/>'
        s += f'<ellipse cx="{cx+lx}" cy="{cy+ly+ry*.04}" rx="{rx*.78}" ry="{ry*.86}" fill="url(#e{i})"/>'
        s += f'<ellipse cx="{cx+lx}" cy="{cy+ly+ry*.06}" rx="{rx*.38}" ry="{ry*.58}" fill="#1a0814"/>'
        s += f'<circle cx="{cx+lx-rx*.28}" cy="{cy+ly-ry*.32}" r="{rx*.24}" fill="#fff"/><circle cx="{cx+lx+rx*.26}" cy="{cy+ly+ry*.3}" r="{rx*.11}" fill="#fff" opacity=".9"/>'
        s += f'<path d="M{cx-rx*1.02},{cy-ry*.35} Q{cx},{cy-ry*1.28} {cx+rx*1.02},{cy-ry*.35}" fill="none" stroke="{OUT}" stroke-width="7" stroke-linecap="round"/></g>'
        self.add(part, s)

    def flame(self, part, cx, base_y, w, h, lean=0, tone=0):
        """Llama de 3 capas (roja, naranja, amarilla)."""
        def f(sc, col, dy=0):
            ww, hh = w * sc, h * sc
            pts = [(cx - ww * .5, base_y + dy), (cx - ww * .55, base_y + dy - hh * .35), (cx - ww * .2 + lean * .4, base_y + dy - hh * .7), (cx + lean, base_y + dy - hh),
                   (cx + ww * .15 + lean * .5, base_y + dy - hh * .62), (cx + ww * .55, base_y + dy - hh * .38), (cx + ww * .5, base_y + dy)]
            return spline(pts, closed=True, k=.55), col
        self.defs.append('')
        for sc, col, dy in ((1.0, "#e2332a", 0), (.74, "#ff8a2a", h * .04), (.46, "#ffe27a", h * .08)):
            d, c = f(sc, col, dy)
            self.add(part, f'<path d="{d}" fill="{c}" stroke="{OUT if sc==1.0 else "none"}" stroke-width="5" stroke-linejoin="round"/>')

    def svg(self, size=512, bg=None):
        body = "".join("".join(self.parts[p]).join([f'<g id="{p}">', "</g>"]) for p in self.order)
        b = f'<rect width="{size}" height="{size}" fill="{bg}"/>' if bg else ''
        return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="{size}" height="{size}">'
                f'<defs>{"".join(self.defs)}<radialGradient id="sombra"><stop offset="0" stop-color="#000" stop-opacity=".38"/><stop offset="1" stop-color="#000" stop-opacity="0"/></radialGradient></defs>{b}{body}</svg>')
