import sys, pathlib
from playwright.sync_api import sync_playwright
def render(svgs, outdir, size=1024, bg=None):
    """svgs: dict nombre->texto svg. Guarda PNG transparentes (o con fondo) en outdir."""
    out = pathlib.Path(outdir); out.mkdir(parents=True, exist_ok=True)
    with sync_playwright() as p:
        b = p.chromium.launch(); pg = b.new_page(viewport={'width': size, 'height': size})
        for n, s in svgs.items():
            pg.set_content(f'<html><body style="margin:0;background:{bg or "transparent"}">{s.replace(chr(34)+"512"+chr(34), chr(34)+str(size)+chr(34))}</body></html>')
            pg.screenshot(path=str(out / f'{n}.png'), omit_background=bg is None)
        b.close()
