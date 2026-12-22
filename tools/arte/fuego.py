from lib import *
P = dict(base="#ff8a3d", shade="#c8421e", light="#ffd0a0", belly="#ffe6b8", belly_sh="#e8b878", dark="#5a1c24", horn="#fff0c8", horn_sh="#e0b878")

def sombra(a, cx=256, cy=468, rx=130, ry=22):
    a.add("sombra", f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="url(#sombra)"/>')

def brasito():
    a = Art(); sombra(a)
    # cola con llama
    a.shape("cola", spline([(168,405),(120,425),(78,410),(52,370),(60,325),(88,300),(100,330),(96,362),(128,380),(170,372)]), P['base'], sw=6)
    a.flame("cola", 74, 330, 70, 96, lean=-8)
    # brazo trasero (izq)
    a.shape("brazo_t", spline([(176,330),(138,346),(128,380),(150,396),(180,380)]), P['shade'], sw=6, ox=6, oy=8)
    # cuerpo
    a.shape("cuerpo", spline([(250,252),(330,282),(352,352),(336,418),(290,448),(222,448),(176,418),(156,352),(176,284)]), P['base'], sw=7)
    a.shape("cuerpo", spline([(228,300),(286,300),(308,352),(298,414),(256,430),(214,414),(204,352)]), P['belly'], shade=P['belly_sh'], light="#fffbea", sw=0, outline=False, ox=8, oy=10, hx=5, hy=6)
    # patas
    a.shape("patas", spline([(168,440),(172,418),(226,414),(246,436),(240,462),(190,468)]), P['base'], sw=6, ox=6, oy=8)
    a.shape("patas", spline([(268,436),(290,414),(344,420),(350,444),(336,466),(278,462)]), P['base'], sw=6, ox=6, oy=8)
    for x in (196, 222, 296, 322): a.flat("patas", f'M{x},452 q4,10 8,0', P['horn'], sw=0)
    # brazo frontal (der)
    a.shape("brazo_f", spline([(332,326),(372,342),(384,376),(362,396),(330,372)]), P['base'], sw=6, ox=6, oy=8)
    for x,y in ((366,386),(376,372)): a.flat("brazo_f", f'M{x},{y} m-3,0 a3,3 0 1,0 6,0 a3,3 0 1,0 -6,0', P['horn'], sw=0)
    # cabeza
    a.shape("cabeza", spline([(262,104),(346,122),(398,182),(392,252),(340,296),(256,304),(176,290),(140,236),(152,164),(206,116)]), P['base'], sw=7, ox=16, oy=18, hx=11, hy=12)
    # cuernos
    a.shape("cabeza", spline([(194,138),(164,92),(158,62),(196,80),(226,122)]), P['horn'], shade=P['horn_sh'], sw=6, ox=5, oy=7, hx=4, hy=4)
    a.shape("cabeza", spline([(318,120),(340,72),(376,56),(370,96),(350,136)]), P['horn'], shade=P['horn_sh'], sw=6, ox=5, oy=7, hx=4, hy=4)
    # hocico
    a.shape("cabeza", spline([(300,228),(356,232),(376,258),(350,284),(304,282),(288,252)]), P['belly'], shade=P['belly_sh'], light="#fffbea", sw=5, ox=6, oy=7, hx=4, hy=5)
    a.flat("cabeza", 'M330,242 q6,-6 14,0 q-2,8 -7,9 q-6,-1 -7,-9z', P['dark'], sw=0)
    a.add("cabeza", f'<path d="M318,268 Q336,284 360,266" fill="none" stroke="{OUT}" stroke-width="5" stroke-linecap="round"/>')
    a.add("cabeza", f'<path d="M336,274 q4,12 16,6 q-2,-8 -10,-12z" fill="#ff7a8a" stroke="{OUT}" stroke-width="3"/>')
    # mejillas
    a.add("cabeza", '<ellipse cx="206" cy="262" rx="22" ry="13" fill="#ff5a3a" opacity=".55"/><ellipse cx="364" cy="276" rx="0" ry="0"/>')
    # ojos
    a.eye("cabeza", 222, 206, 31, 39, iris="#ffae1a", rot=-4, look=(4, 3))
    a.eye("cabeza", 314, 190, 25, 32, iris="#ffae1a", rot=6, look=(3, 3))
    a.shape("cabeza", spline([(150,240),(112,246),(100,268),(128,262),(110,288),(150,276)]), P['base'], sw=5, ox=3, oy=4, hx=3, hy=3)
    # mechón de fuego
    a.flame("cabeza", 262, 118, 46, 64, lean=4)
    return a



def flamarok():
    a = Art(); sombra(a, 270, 472, 200, 20)
    CR = "#fff0c8"
    # cola larga con gran llama
    a.shape("cola", spline([(150,312),(112,314),(80,284),(66,240),(78,196),(104,170),(120,198),(112,232),(130,262),(162,282)]), P['base'], sw=6)
    a.flame("cola", 98, 188, 96, 138, lean=-16)
    # patas lejanas (en sombra)
    a.shape("patas_l", spline([(298,372),(334,370),(338,412),(320,434),(330,456),(292,452),(298,418)]), P['shade'], sw=6, ox=3, oy=5)
    a.shape("patas_l", spline([(250,382),(286,380),(284,428),(296,464),(248,464),(258,430)]), P['shade'], sw=6, ox=3, oy=5)
    # cuerpo arqueado de galgo
    a.shape("cuerpo", spline([(360,262),(318,258),(268,262),(222,262),(180,272),(142,300),(136,344),(164,376),(206,366),(256,350),(310,372),(360,392),(398,356),(396,300)]), P['base'], sw=7, ox=14, oy=16, hx=9, hy=10)
    a.shape("cuerpo", spline([(214,368),(256,352),(310,374),(360,394),(392,362),(352,382),(306,388),(256,370),(214,382)]), P['belly'], shade=P['belly_sh'], light="#fffbea", sw=0, outline=False, ox=0, oy=5, hx=3, hy=4)
    for x in (206, 244, 282, 320):
        a.shape("cuerpo", spline([(x-9,262),(x+10,262),(x+5,304),(x-6,328)]), P['dark'], shade=mix(P['dark'],'#000000',.3), light=mix(P['dark'],'#ffffff',.25), sw=0, outline=False, ox=2, oy=3, hx=2, hy=2)
    # patas cercanas: muslo + pierna baja
    a.shape("patas", spline([(178,398),(214,400),(214,438),(230,466),(176,468),(186,438)]), P['base'], sw=7, ox=6, oy=8)
    a.shape("patas", spline([(146,322),(212,322),(240,370),(224,410),(170,408),(146,364)]), P['base'], sw=7, ox=10, oy=12)
    a.shape("patas", spline([(350,392),(386,392),(384,438),(398,468),(346,468),(354,438)]), P['base'], sw=7, ox=6, oy=8)
    a.shape("patas", spline([(338,340),(392,338),(398,384),(370,408),(340,396)]), P['base'], sw=7, ox=8, oy=10)
    for x in (184, 200, 214, 356, 372, 386): a.flat("patas", f'M{x},462 q4,10 8,0', CR, sw=0)
    # melena de fuego fluyendo hacia atrás
    for cx, by, w, h, ln in ((382, 262, 58, 100, -26), (338, 256, 56, 92, -28), (294, 256, 50, 80, -26), (250, 260, 44, 68, -24)):
        a.flame("melena", cx, by, w, h, lean=ln)
    # cabeza 3/4 con hocico largo
    a.shape("cabeza", spline([(392,266),(410,222),(452,206),(488,222),(510,246),(506,268),(472,284),(446,302),(410,302),(392,288)]), P['base'], sw=7, ox=12, oy=14, hx=8, hy=9)
    a.shape("cabeza", spline([(452,270),(502,262),(500,282),(472,298),(440,298)]), P['belly'], shade=P['belly_sh'], light="#fffbea", sw=0, outline=False, ox=4, oy=5, hx=3, hy=3)
    a.add("cabeza", f'<path d="M452,284 Q476,294 500,278" fill="none" stroke="{OUT}" stroke-width="5" stroke-linecap="round"/>')
    a.flat("cabeza", 'M496,246 q8,-8 18,0 q-2,10 -9,11 q-7,-1 -9,-11z', P['dark'], sw=0)
    # orejas de zorro con punta de cuerno
    a.shape("cabeza", spline([(404,216),(396,158),(376,112),(414,138),(436,206)]), P['shade'], sw=6, ox=3, oy=4, hx=3, hy=3)
    a.shape("cabeza", spline([(436,206),(442,142),(430,92),(472,132),(470,206)]), P['base'], sw=6, ox=5, oy=7, hx=4, hy=4)
    a.flat("cabeza", 'M446,198 L450,146 L444,118 L462,140 L462,196z', CR, sw=0)
    a.flat("cabeza", 'M434,106 L430,92 L446,100z', P['dark'], sw=0)
    a.eye("cabeza", 446, 242, 22, 24, iris="#ffae1a", rot=-14, look=(6, 2))
    a.add("cabeza", '<ellipse cx="410" cy="280" rx="15" ry="9" fill="#ff5a3a" opacity=".5"/>')
    return a

def volcanrex():
    a = Art(); sombra(a, 256, 474, 150, 20)
    LAV, CH = "#ffb02a", "#3a2a3c"
    a.shape("cola", spline([(196,396),(130,422),(76,404),(48,364),(56,318),(92,298),(104,336),(100,366),(140,376),(200,364)]), P['base'], sw=7)
    a.flame("cola", 72, 322, 80, 112, lean=-10)
    # melena detrás de la cabeza
    a.flame("melena", 232, 128, 76, 130, lean=-18); a.flame("melena", 284, 90, 88, 150, lean=-4); a.flame("melena", 338, 114, 70, 116, lean=14)
    # piernas con muslos fuertes
    a.shape("patas", spline([(180,366),(250,370),(256,420),(240,444),(250,474),(176,474),(168,450),(186,430)]), P['base'], sw=7, ox=8, oy=10)
    a.shape("patas", spline([(272,372),(344,366),(360,420),(346,444),(362,474),(288,474),(280,448),(268,420)]), P['base'], sw=7, ox=8, oy=10)
    for x in (182, 202, 222, 296, 316, 336): a.flat("patas", f'M{x},468 q5,12 10,0', P['horn'], sw=3)
    a.shape("brazo_t", spline([(192,248),(140,282),(120,352),(150,382),(188,340)]), P['shade'], sw=7, ox=6, oy=8)
    # cuello y torso en V
    a.shape("cuerpo", spline([(252,178),(326,170),(340,222),(236,226)]), P['base'], sw=7, ox=6, oy=8)
    a.shape("cuerpo", spline([(190,214),(250,196),(322,212),(372,262),(358,336),(314,384),(220,384),(176,338),(164,262)]), P['base'], sw=8, ox=18, oy=20, hx=10, hy=12)
    a.shape("cuerpo", spline([(228,262),(292,262),(320,308),(308,360),(258,376),(210,358),(200,308)]), P['belly'], shade=P['belly_sh'], light="#fffbea", sw=0, outline=False, ox=8, oy=10, hx=5, hy=6)
    for y in (300, 326, 352): a.add("cuerpo", f'<path d="M210,{y} Q258,{y+12} 310,{y-2}" fill="none" stroke="{P["belly_sh"]}" stroke-width="4" stroke-linecap="round"/>')
    a.add("cuerpo", f'<circle cx="260" cy="282" r="20" fill="#e2332a" stroke="{OUT}" stroke-width="5"/><circle cx="260" cy="282" r="12" fill="{LAV}"/><circle cx="260" cy="282" r="6" fill="#fff0a0"/>')
    for pts in ([(150,240),(206,200),(238,246),(184,284)], [(316,214),(384,220),(406,274),(346,284)]):
        a.shape("hombros", spline(pts), CH, shade="#1c1022", light="#8a7a98", sw=7, ox=7, oy=9, hx=5, hy=6)
    a.add("hombros", f'<path d="M182,236 L198,258 L188,274 M356,236 L372,258 L364,272" fill="none" stroke="{LAV}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>')
    a.shape("brazo_f", spline([(340,260),(398,286),(420,344),(392,372),(354,326)]), P['base'], sw=7, ox=7, oy=9)
    for x, y in ((392,366),(408,352),(416,336)): a.flat("brazo_f", f'M{x-8},{y-8} l16,10 l-14,6z', P['horn'], sw=3)
    # cabeza de perfil 3/4 con hocico largo
    a.shape("cabeza", spline([(236,92),(290,68),(344,84),(372,120),(394,140),(402,164),(382,188),(340,194),(300,206),(256,198),(228,162),(224,120)]), P['base'], sw=8, ox=14, oy=16, hx=9, hy=10)
    a.shape("cabeza", spline([(316,186),(386,176),(382,194),(342,204),(312,200)]), P['belly'], shade=P['belly_sh'], light="#fffbea", sw=0, outline=False, ox=3, oy=4, hx=2, hy=2)
    a.add("cabeza", f'<path d="M326,192 Q354,206 386,188" fill="none" stroke="{OUT}" stroke-width="5" stroke-linecap="round"/>')
    a.flat("cabeza", 'M384,150 q8,-7 17,0 q-2,9 -8,10 q-7,-1 -9,-10z', P['dark'], sw=0)
    a.shape("cabeza", spline([(260,94),(228,56),(176,40),(184,74),(222,106)]), CH, shade="#1c1022", light="#8a7a98", sw=7, ox=6, oy=8, hx=4, hy=5)
    a.shape("cabeza", spline([(318,76),(344,36),(392,22),(380,62),(348,92)]), CH, shade="#1c1022", light="#8a7a98", sw=7, ox=6, oy=8, hx=4, hy=5)
    a.add("cabeza", f'<path d="M214,70 L196,54 M352,56 L372,42" fill="none" stroke="{LAV}" stroke-width="4" stroke-linecap="round"/>')
    a.eye("cabeza", 296, 130, 19, 20, iris="#ff9a1a", rot=-14, look=(5, 2))
    a.eye("cabeza", 350, 126, 14, 16, iris="#ff9a1a", rot=10, look=(4, 2))
    a.add("cabeza", '<ellipse cx="262" cy="172" rx="14" ry="8" fill="#ff5a3a" opacity=".5"/>')
    return a

def solarion():
    import math
    a = Art(); sombra(a, 256, 476, 150, 20)
    GOLD, GOLD_S, GOLD_L, RED, CREAM = "#f4b73a", "#b9741c", "#fff2a8", "#d8322b", "#fff1d0"
    cx, cy = 268, 142
    rays = []
    for i in range(18):
        ang = i * math.pi * 2 / 18; r1, r2 = 100, (146 if i % 2 == 0 else 126)
        pts = [(cx + math.cos(ang - .08) * r1, cy + math.sin(ang - .08) * r1), (cx + math.cos(ang) * r2, cy + math.sin(ang) * r2), (cx + math.cos(ang + .08) * r1, cy + math.sin(ang + .08) * r1)]
        rays.append(f'<path d="M{pts[0][0]:.1f},{pts[0][1]:.1f} L{pts[1][0]:.1f},{pts[1][1]:.1f} L{pts[2][0]:.1f},{pts[2][1]:.1f}Z" fill="#ffd24a" stroke="{OUT}" stroke-width="5" stroke-linejoin="round"/>')
    a.add("halo", "".join(rays))
    a.add("halo", f'<circle cx="{cx}" cy="{cy}" r="104" fill="#ff8a2a" stroke="{OUT}" stroke-width="7"/><circle cx="{cx}" cy="{cy}" r="86" fill="#ffc83c"/><circle cx="{cx}" cy="{cy}" r="68" fill="#fff0a8" opacity=".8"/>')
    a.flame("alas", 112, 312, 100, 210, lean=-34); a.flame("alas", 84, 340, 70, 140, lean=-38)
    a.flame("alas", 424, 312, 100, 210, lean=34); a.flame("alas", 452, 340, 70, 140, lean=38)
    a.shape("cola", spline([(208,410),(132,438),(72,418),(42,366),(60,314),(100,298),(106,342),(132,374),(212,378)]), RED, sw=7)
    a.flame("cola", 70, 322, 84, 140, lean=-16)
    # piernas largas con grebas doradas
    a.shape("patas", spline([(206,380),(260,384),(262,430),(250,452),(262,478),(186,478),(180,452),(196,430)]), RED, sw=7, ox=8, oy=10)
    a.shape("patas", spline([(276,384),(332,380),(344,430),(332,452),(346,478),(280,478),(274,452),(270,430)]), RED, sw=7, ox=8, oy=10)
    a.shape("patas", spline([(196,430),(256,432),(250,456),(190,456)]), GOLD, shade=GOLD_S, light=GOLD_L, sw=6, ox=4, oy=5, hx=3, hy=3)
    a.shape("patas", spline([(272,432),(336,430),(340,456),(276,458)]), GOLD, shade=GOLD_S, light=GOLD_L, sw=6, ox=4, oy=5, hx=3, hy=3)
    for x in (190, 208, 228, 288, 308, 328): a.flat("patas", f'M{x},472 q5,12 10,0', CREAM, sw=3)
    a.shape("brazo_t", spline([(210,258),(170,296),(160,360),(186,380),(212,336)]), mix(RED, '#000000', .1), sw=7, ox=6, oy=8)
    # cuello + torso esbelto
    a.shape("cuerpo", spline([(246,196),(306,190),(322,244),(232,248)]), RED, sw=7, ox=6, oy=8)
    a.shape("cuerpo", spline([(212,244),(266,232),(320,246),(344,298),(326,344),(306,396),(226,396),(204,344),(186,298)]), RED, sw=8, ox=18, oy=20, hx=10, hy=12)
    a.shape("cuerpo", spline([(238,274),(294,274),(314,314),(304,366),(266,384),(228,366),(218,314)]), CREAM, shade="#e8c488", light="#ffffff", sw=0, outline=False, ox=8, oy=10, hx=5, hy=6)
    a.shape("cuerpo", spline([(226,266),(266,258),(308,266),(296,304),(266,316),(236,304)]), GOLD, shade=GOLD_S, light=GOLD_L, sw=6, ox=6, oy=8, hx=4, hy=5)
    a.add("cuerpo", f'<circle cx="266" cy="288" r="14" fill="#ff5a2a" stroke="{OUT}" stroke-width="5"/><circle cx="266" cy="288" r="7" fill="#fff6c0"/>')
    a.shape("cuerpo", spline([(206,242),(266,232),(326,244),(310,264),(266,254),(222,266)]), GOLD, shade=GOLD_S, light=GOLD_L, sw=6, ox=5, oy=6, hx=3, hy=4)
    for pts in ([(170,252),(216,224),(244,258),(198,288)], [(316,240),(368,248),(384,290),(334,292)]):
        a.shape("hombros", spline(pts), GOLD, shade=GOLD_S, light=GOLD_L, sw=7, ox=7, oy=9, hx=5, hy=6)
    a.shape("brazo_f", spline([(346,280),(394,306),(410,362),(384,382),(354,338)]), RED, sw=7, ox=7, oy=9)
    a.shape("brazo_f", spline([(374,342),(412,348),(416,372),(386,378)]), GOLD, shade=GOLD_S, light=GOLD_L, sw=6, ox=4, oy=5, hx=3, hy=3)
    # cabeza de león-dragón estilizada
    a.shape("cabeza", spline([(262,96),(318,106),(348,140),(360,166),(396,182),(400,204),(366,224),(330,232),(296,248),(250,242),(218,208),(212,146),(232,110)]), RED, sw=8, ox=14, oy=16, hx=9, hy=10)
    a.shape("cabeza", spline([(318,196),(392,196),(388,214),(350,230),(312,226)]), CREAM, shade="#e8c488", light="#ffffff", sw=0, outline=False, ox=4, oy=5, hx=3, hy=3)
    a.flat("cabeza", 'M384,184 q8,-7 17,0 q-2,9 -8,10 q-7,-1 -9,-10z', P['dark'], sw=0)
    a.add("cabeza", f'<path d="M330,222 Q356,238 388,218" fill="none" stroke="{OUT}" stroke-width="5" stroke-linecap="round"/>')
    a.shape("cabeza", spline([(236,112),(214,66),(190,28),(238,60),(262,106)]), GOLD, shade=GOLD_S, light=GOLD_L, sw=6, ox=5, oy=7, hx=4, hy=4)
    a.shape("cabeza", spline([(292,102),(310,54),(342,22),(344,70),(318,112)]), GOLD, shade=GOLD_S, light=GOLD_L, sw=6, ox=5, oy=7, hx=4, hy=4)
    a.eye("cabeza", 266, 160, 19, 21, iris="#ffd020", rot=-14, look=(5, 2))
    a.eye("cabeza", 328, 160, 14, 17, iris="#ffd020", rot=10, look=(4, 2))
    return a

if __name__ == '__main__':
    import render
    arts = {'brasito': brasito(), 'flamarok': flamarok(), 'volcanrex': volcanrex(), 'solarion': solarion()}
    render.render({k+'_bg': v.svg(bg='#dfe6f2') for k, v in arts.items()}, '/tmp/dp/out', size=1024, bg='#dfe6f2')
    print('ok')
