#!/usr/bin/env python3
"""Screenshot every mock-up at 2x (393x852 viewport) into mockups/shots/.
Screens 06-15 are shot in dark and light. Tall screens also get a full-page shot (-full).
Usage: python3 scripts/shoot_mockups.py [filter]
"""
import glob, os, sys
from playwright.sync_api import sync_playwright

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CHROME = "/opt/pw-browsers/chromium-1243/chrome-linux64/chrome"
OUT = f"{ROOT}/mockups/shots"

def main():
    flt = sys.argv[1] if len(sys.argv) > 1 else ""
    os.makedirs(OUT, exist_ok=True)
    with sync_playwright() as p:
        b = p.chromium.launch(executable_path=CHROME) if os.path.exists(CHROME) else p.chromium.launch()
        page = b.new_page(viewport={"width": 393, "height": 852}, device_scale_factor=2)
        for f in sorted(glob.glob(f"{ROOT}/mockups/screens/*.html")):
            name = os.path.basename(f)[:-5]
            if flt and flt not in name: continue
            n = int(name[:2])
            themes = ["dark", "light"] if n >= 6 and n not in (17, 18) else ["dark"]
            for t in themes:
                page.goto(f"file://{f}?theme={t}")
                page.wait_for_timeout(1300)
                page.screenshot(path=f"{OUT}/{name}-{t}.png")
                h = page.evaluate("document.documentElement.scrollHeight")
                if h > 900:  # grow the viewport so fixed chrome (tab bar) lands at the real bottom
                    page.set_viewport_size({"width": 393, "height": h})
                    page.wait_for_timeout(300)
                    page.screenshot(path=f"{OUT}/{name}-{t}-full.png")
                    page.set_viewport_size({"width": 393, "height": 852})
        b.close()
    print("shots in", OUT)

if __name__ == "__main__":
    main()
