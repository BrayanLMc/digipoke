"""Exporta todos los mapas del juego HTML a data/mapas/*.json y data/mapas_indice.json.
Uso: python3 tools/exportar_mapas.py /tmp/sim.html
"""
import json, sys, pathlib
from playwright.sync_api import sync_playwright

html = sys.argv[1] if len(sys.argv) > 1 else '/tmp/sim.html'
raiz = pathlib.Path(__file__).resolve().parent.parent
sal = raiz / 'data' / 'mapas'
sal.mkdir(parents=True, exist_ok=True)

JS = """(id)=>{const m=lugar(id);const o={};
 for(const k of Object.keys(m)){if(k=='db'||k.startsWith('_')||k=='g')continue;const v=m[k];if(typeof v=='function')continue;try{o[k]=JSON.parse(JSON.stringify(v))}catch(e){}}
 o.g=m.g.map(r=>r.join?r.join(''):r);
 o.solidos=[...new Set(o.g.join('').split(''))].filter(c=>sol(c)).join('');
 try{const i=infoL(id);o.z=i.z;o.tipo=i.t||i.tipo||null}catch(e){}
 return o}"""

with sync_playwright() as p:
    b = p.chromium.launch(); g = b.new_page(); g.goto('file://' + html); g.wait_for_timeout(600)
    ids = g.evaluate("""(()=>{const L=['p'];for(let i=0;i<10;i++){L.push('r'+i,'s'+i,'c'+i,'u'+i)}L.push('q0','q1','q2');const out=[];for(const id of L){try{const m=lugar(id);out.push(id);(m.casas||[]).forEach((c,i)=>out.push('i:'+id+':'+i))}catch(e){}}return out})()""")
    indice = {}
    total = 0
    for id_ in ids:
        d = g.evaluate(JS, id_)
        nombre_archivo = id_.replace(':', '_')
        txt = json.dumps(d, ensure_ascii=False, separators=(',', ':'))
        (sal / f'{nombre_archivo}.json').write_text(txt, encoding='utf-8')
        total += len(txt)
        indice[id_] = {'archivo': nombre_archivo, 'nombre': d.get('nombre'), 'w': d['w'], 'h': d['h']}
    (raiz / 'data' / 'mapas_indice.json').write_text(json.dumps(indice, ensure_ascii=False, indent=1), encoding='utf-8')
    print(len(ids), 'mapas', round(total / 1e6, 2), 'MB')
    b.close()
