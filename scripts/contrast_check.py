#!/usr/bin/env python3
"""WCAG contrast check for Vital's text tokens on their real surfaces, Dark and Light.
Surfaces with translucency are composited first (glass over base, tint washes over surface).
Body text needs 4.5:1; large numbers / bold labels >= 18.66px bold or 24px need 3:1.
Usage: python3 scripts/contrast_check.py   (exit code 1 on any failure)
"""
import sys

def rgb(h):
    h = h.lstrip("#"); return [int(h[i:i+2], 16) / 255 for i in (0, 2, 4)]
def over(fg, a, bg):  # composite fg at alpha a over bg
    return [fg[i] * a + bg[i] * (1 - a) for i in range(3)]
def lum(c):
    c = [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c]
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
def ratio(a, b):
    la, lb = lum(a), lum(b); hi, lo = max(la, lb), min(la, lb); return (hi + 0.05) / (lo + 0.05)
INK = {'hrv': '#2F9386', 'rhr': '#CC626E', 'resp': '#598DB8', 'spo2': '#3A92A3', 'temp': '#AD7A5E', 'steps': '#799446', 'vo2': '#9070CC', 'weight': '#94876D', 'cycle': '#B36DA7'}
def ink_of(k): return rgb(INK[k])

T = {
 "dark": dict(base="#0E1216", surface="#161B20", glass=("#FFFFFF", .06), text1="#F2F4F5", text2="#9AA5AE", text3="#808D97", wash_text2="#BAC3CA",
   sleep="#A9B4F0", effort="#3FA3FF", thriving="#22E3A0", steady="#F5C94A", low="#FF6B5E",
   calm="#5FD3C4", balanced="#9CC59A", elevated="#F5C94A", high="#FF8B5E", wash_hi=.22, tintdark=False),
 "light": dict(base="#F2F1EC", surface="#FFFFFF", glass=("#FFFFFF", .72), text1="#14181B", text2="#56616A", text3="#626C75", wash_text2="#56616A",
   sleep="#5B63C9", effort="#1A7BE0", thriving="#0E9E74", steady="#A97800", low="#D9453A",
   calm="#23877B", balanced="#5A8757", elevated="#A97800", high="#D9693A", wash_hi=.16, tintdark=True),
}
TINTS = dict(hrv="#3FC6B5", rhr="#FF7A8A", resp="#7CC4FF", spo2="#55D6F0", temp="#FFB38A", steps="#B8E06A", vo2="#B48CFF", weight="#D9C7A1", cycle="#E58CD6")

fails = 0
def check(theme, name, fg, bg, need):
    global fails
    r = ratio(fg, bg); ok = r >= need
    fails += not ok
    print(f"{'PASS' if ok else 'FAIL'}  {theme:5} {name:42} {r:5.2f} (needs {need})")

for th, t in T.items():
    base, surf = rgb(t["base"]), rgb(t["surface"])
    glass = over(rgb(t["glass"][0]), t["glass"][1], base)
    for bgname, bg in (("base", base), ("glass", glass)):
        check(th, f"text1 on {bgname}", rgb(t["text1"]), bg, 4.5)
        check(th, f"text2 on {bgname}", rgb(t["text2"]), bg, 4.5)
        check(th, f"text3 (captions/axes) on {bgname}", rgb(t["text3"]), bg, 4.5)
        for k in ("sleep", "effort", "thriving", "steady", "low", "calm", "balanced", "elevated", "high"):
            check(th, f"{k} status word on {bgname}", rgb(t[k]), bg, 3.0)   # 12pt semibold uppercase + always a word
    # vitals cards: tint wash at its strongest corner; status word uses the tint (darkened 20% in light)
    for k, hx in TINTS.items():
        wash = over(rgb(hx), t["wash_hi"], surf)
        fg = ink_of(k) if t["tintdark"] else rgb(hx)
        check(th, f"{k} status on its wash", fg, wash, 3.0)
        check(th, f"text1 number on {k} wash", rgb(t["text1"]), wash, 3.0)
        check(th, f"unit/range labels on {k} wash", rgb(t["wash_text2"]), wash, 4.5)
    # deep night (onboarding/paywall) is dark in both
    deep = rgb("#05080A")
    check(th, "onboarding text1 on deep night", rgb("#F2F4F5"), deep, 4.5)
    check(th, "onboarding text2 on deep night", rgb("#9AA5AE"), deep, 4.5)

print(f"\n{fails} failure(s)")
sys.exit(1 if fails else 0)
