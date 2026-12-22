"""Exporta los datos del juego HTML actual a archivos JSON para Godot.
Uso: python3 tools/exportar_datos.py ruta/al/sim.html  (el HTML se genera con build.py del juego original)
"""
import json, sys, pathlib
from playwright.sync_api import sync_playwright

html = sys.argv[1] if len(sys.argv) > 1 else '/tmp/sim.html'
salida = pathlib.Path(__file__).resolve().parent.parent / 'data'
salida.mkdir(exist_ok=True)

CAMPOS = {
    'especies': 'DEX', 'ataques': 'MOV', 'tipos_visual': 'T', 'tabla_tipos': 'FUE',
    'objetos': 'IT', 'equipables': 'EQ', 'naturalezas': 'NAT', 'habilidades': 'HAB',
    'gimnasios': 'GYMS', 'ciudades': 'CIUDADES', 'historia_kai': 'KAI', 'historia_eclipse': 'ECL',
    'entrenadores': 'TIPOS',
}
with sync_playwright() as p:
    b = p.chromium.launch(); g = b.new_page(); g.goto('file://' + html); g.wait_for_timeout(600)
    for nombre, var in CAMPOS.items():
        datos = g.evaluate(f"JSON.parse(JSON.stringify({var}))")
        (salida / f'{nombre}.json').write_text(json.dumps(datos, ensure_ascii=False, indent=1), encoding='utf-8')
        n = len(datos)
        print(f'{nombre}: {n} entradas')
    b.close()
