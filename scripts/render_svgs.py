#!/usr/bin/env python3
"""Render every SVG in art/ to PNG next to it (Chromium via Playwright, so filters render exactly),
plus contact sheets in art/_sheets/. Icons are also rendered at 60px.
Usage: python3 scripts/render_svgs.py
"""
import glob, os, base64
from playwright.sync_api import sync_playwright

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CHROME = "/opt/pw-browsers/chromium-1243/chrome-linux64/chrome"

def launch(p):
    try:
        return p.chromium.launch(executable_path=CHROME) if os.path.exists(CHROME) else p.chromium.launch()
    except Exception:
        return p.chromium.launch()

def svg_size(text):
    import re
    m = re.search(r'viewBox="0 0 ([\d.]+) ([\d.]+)"', text)
    return (float(m.group(1)), float(m.group(2))) if m else (512, 512)

def render(page, svg_path, png_path, width=None, bg="transparent"):
    text = open(svg_path).read()
    w, h = svg_size(text)
    if width: h, w = h * width / w, width
    data = base64.b64encode(text.encode()).decode()
    page.set_viewport_size({"width": int(w), "height": int(h)})
    page.set_content(f'<html><body style="margin:0;background:{bg}"><img src="data:image/svg+xml;base64,{data}" width="{int(w)}" height="{int(h)}" style="display:block"></body></html>')
    page.screenshot(path=png_path, omit_background=(bg == "transparent"))

def sheet(page, pngs, out, cell=260, bg="#0E1216", cols=4):
    imgs = "".join(
        f'<figure style="margin:0;display:flex;flex-direction:column;align-items:center;gap:6px"><img src="data:image/png;base64,{base64.b64encode(open(p,"rb").read()).decode()}" style="width:{cell}px;height:auto"><figcaption style="font:12px sans-serif;color:#9AA5AE">{os.path.basename(p)}</figcaption></figure>'
        for p in pngs)
    page.set_viewport_size({"width": cols * (cell + 20) + 20, "height": 400})
    page.set_content(f'<html><body style="margin:0;padding:20px;background:{bg};display:grid;grid-template-columns:repeat({cols},{cell}px);gap:20px">{imgs}</body></html>')
    page.screenshot(path=out, full_page=True)

def main():
    with sync_playwright() as p:
        b = launch(p)
        page = b.new_page(device_scale_factor=2)
        made = {}
        for svg in sorted(glob.glob(f"{ROOT}/art/*/*.svg")):
            png = svg[:-4] + ".png"
            render(page, svg, png)
            made.setdefault(os.path.basename(os.path.dirname(svg)), []).append(png)
            if "/icon/" in svg:
                small = svg[:-4] + "-60.png"
                p1 = b.new_page(device_scale_factor=1)
                render(p1, svg, small, width=60)
                p1.close()
        os.makedirs(f"{ROOT}/art/_sheets", exist_ok=True)
        for group, pngs in made.items():
            sheet(page, pngs, f"{ROOT}/art/_sheets/{group}.png", cols=4 if group != "stones" else 6, cell=260 if group != "stones" else 150)
        b.close()
    print("rendered", sum(len(v) for v in made.values()), "svgs")

if __name__ == "__main__":
    main()
