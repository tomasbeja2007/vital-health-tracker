#!/usr/bin/env python3
"""Generate Vital's original SVG art: scenes (4 times x dark/light), orb, milestone stones, app icons.

Everything is procedural and seeded so the SwiftUI port (SceneView / MilestoneStoneView) can reproduce it.
Usage: python3 scripts/gen_art.py   -> writes into art/ and copies to mockups/assets/
"""
import math, os, shutil, colorsys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "art")
MOCK = os.path.join(ROOT, "mockups", "assets")

# ---------------------------------------------------------------- utilities
class Rng:
    """mulberry32 — identical in Swift (UInt32 wrapping arithmetic)."""
    def __init__(self, seed): self.s = seed & 0xFFFFFFFF
    def next(self):
        self.s = (self.s + 0x6D2B79F5) & 0xFFFFFFFF
        t = self.s
        t = ((t ^ (t >> 15)) * (t | 1)) & 0xFFFFFFFF
        t ^= (t + (((t ^ (t >> 7)) * (t | 61)) & 0xFFFFFFFF)) & 0xFFFFFFFF
        return ((t ^ (t >> 14)) & 0xFFFFFFFF) / 4294967296.0

def hex2rgb(h): h = h.lstrip("#"); return tuple(int(h[i:i+2], 16) / 255 for i in (0, 2, 4))
def rgb2hex(c): return "#" + "".join(f"{max(0, min(255, round(v * 255))):02X}" for v in c)
def mix(a, b, t):
    A, B = hex2rgb(a), hex2rgb(b)
    return rgb2hex(tuple(A[i] + (B[i] - A[i]) * t for i in range(3)))

def value_noise(rng, n):
    return [rng.next() for _ in range(n + 2)]

def ridge_y(x, width, ctrl_sets):
    """Sum of octaves of cosine-interpolated value noise. ctrl_sets: list of (values, amp)."""
    y = 0.0
    for vals, amp in ctrl_sets:
        seg = len(vals) - 2
        f = x / width * seg
        i = int(f); t = f - i
        t2 = (1 - math.cos(t * math.pi)) / 2
        y += (vals[i] * (1 - t2) + vals[i + 1] * t2 - 0.5) * amp
    return y

# ---------------------------------------------------------------- scenes
W, H = 393, 392  # 46% of an 852pt screen

SCENES = {
    # sky stops (offset, colour), glow (cx, cy, r, colour, opacity), ridges far->near, mist colour, base
    "dawn": dict(
        sky=[(0, "#101829"), (0.42, "#2A3354"), (0.66, "#6E6585"), (0.84, "#D9967E")],
        glow=(0.70, 0.62, 0.55, "#FFC2A0", 0.6), sun=None,
        ridges=["#7C7395", "#56547A", "#383B5A", "#22283D", "#121824"], mist="#C9B7C9", stars=0),
    "day": dict(
        sky=[(0, "#142B42"), (0.45, "#2F5F7C"), (0.85, "#8DB7C4")],
        glow=(0.36, 0.30, 0.6, "#E8F1E6", 0.28), sun=None,
        ridges=["#5D8697", "#4A7282", "#365869", "#213B46", "#122128"], mist="#B9D3D6", stars=0),
    "dusk": dict(
        sky=[(0, "#12121F"), (0.38, "#30264A"), (0.64, "#7A4766"), (0.84, "#E2825F")],
        glow=(0.28, 0.64, 0.55, "#FFAA80", 0.55), sun=None,
        ridges=["#835C7E", "#5B3C5F", "#3B2945", "#251B31", "#14111D"], mist="#B98FA6", stars=6),
    "night": dict(
        sky=[(0, "#05070B"), (0.5, "#0A141D"), (0.86, "#123039")],
        glow=(0.5, 0.74, 0.6, "#2E6B5C", 0.55), sun=None, moon=(0.88, 0.37, 8),
        ridges=["#1F343C", "#172A32", "#112028", "#0C171D", "#080F13"], mist="#2E5A5A", stars=90),
}
BASE = {"dark": "#0E1216", "light": "#F2F1EC"}

LIGHT_SCENES = {
    "dawn": dict(sky=[(0, "#AEB6D2"), (0.45, "#D3CFE0"), (0.7, "#F1D9CE"), (0.86, "#F7CDB6")],
                 glow=(0.70, 0.62, 0.55, "#FFD9C2", 0.65), sun=None,
                 ridges=["#C9C1D6", "#ABA6C3", "#8D8DAE", "#6F7493", "#585E7A"], mist="#F4EAF0", stars=0),
    "day": dict(sky=[(0, "#86AFC6"), (0.5, "#B7D3DE"), (0.86, "#E5EFEE")],
                glow=(0.36, 0.30, 0.6, "#FFFFFF", 0.35), sun=None,
                ridges=["#B6CDD3", "#93B2BC", "#7096A2", "#557D8A", "#426774"], mist="#F2F6F4", stars=0),
    "dusk": dict(sky=[(0, "#6E6A93"), (0.42, "#A98FB0"), (0.68, "#E0A7A2"), (0.86, "#F4B892")],
                 glow=(0.28, 0.64, 0.55, "#FFC7A4", 0.6), sun=None,
                 ridges=["#BB98B0", "#9A7898", "#7A5D7E", "#5F4766", "#4B3853"], mist="#F2DDE2", stars=3),
    "night": dict(sky=[(0, "#2C3A52"), (0.5, "#45597A"), (0.86, "#7E9BA8")],
                  glow=(0.5, 0.74, 0.6, "#7FC8B4", 0.45), sun=None, moon=(0.88, 0.37, 8),
                  ridges=["#6E8496", "#5A7086", "#475C73", "#374A60", "#2B3B4F"], mist="#A9C4C6", stars=30),
}

def lighten_scene(s, name):
    """Light appearance: same time of day, paler, hazier, higher-key; fades into Mist."""
    return LIGHT_SCENES[name]

def scene_svg(name, theme, seed=7, fade=True):
    s = SCENES[name] if theme == "dark" else lighten_scene(SCENES[name], name)
    base = BASE[theme]
    rng = Rng(seed * 101 + len(name))
    o = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" preserveAspectRatio="xMidYMid slice">', "<defs>"]
    o.append('<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">' + "".join(
        f'<stop offset="{off}" stop-color="{c}"/>' for off, c in s["sky"]) + "</linearGradient>")
    gx, gy, gr, gc, go = s["glow"]
    o.append(f'<radialGradient id="glow" cx="{gx}" cy="{gy}" r="{gr}"><stop offset="0" stop-color="{gc}" stop-opacity="{go}"/>'
             f'<stop offset="1" stop-color="{gc}" stop-opacity="0"/></radialGradient>')
    o.append(f'<linearGradient id="fade" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{base}" stop-opacity="0"/>'
             f'<stop offset="1" stop-color="{base}" stop-opacity="1"/></linearGradient>')
    o.append(f'<linearGradient id="mist" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{s["mist"]}" stop-opacity="0"/>'
             f'<stop offset="0.5" stop-color="{s["mist"]}" stop-opacity="0.32"/><stop offset="1" stop-color="{s["mist"]}" stop-opacity="0"/></linearGradient>')
    o.append('<filter id="soft" x="-20%" y="-50%" width="140%" height="200%"><feGaussianBlur stdDeviation="6"/></filter>')
    o.append('<filter id="sunblur" x="-100%" y="-100%" width="300%" height="300%"><feGaussianBlur stdDeviation="3"/></filter>')
    o.append("</defs>")
    o.append(f'<rect width="{W}" height="{H}" fill="url(#sky)"/>')
    # stars
    for _ in range(s.get("stars", 0)):
        x, y = rng.next() * W, rng.next() * H * 0.52
        r = 0.35 + rng.next() ** 3 * 1.0
        op = 0.25 + rng.next() * 0.6
        if y < H * 0.15 or (x < W * 0.68 and H * 0.28 < y < H * 0.42):
            continue  # keep the status bar and the greeting clean
        o.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r:.2f}" fill="#FFFFFF" opacity="{op:.2f}"/>')
    if s.get("moon"):
        mx, my, mr = s["moon"]
        mx, my = mx * W, my * H
        col = "#E9EEF0"
        o.append(f'<circle cx="{mx}" cy="{my}" r="{mr*3}" fill="{col}" opacity="0.06" filter="url(#soft)"/>')
        o.append(f'<mask id="crescent"><rect width="{W}" height="{H}" fill="#fff"/><circle cx="{mx+mr*0.42}" cy="{my-mr*0.25}" r="{mr*0.95}" fill="#000"/></mask>')
        o.append(f'<circle cx="{mx}" cy="{my}" r="{mr}" fill="{col}" opacity="0.9" mask="url(#crescent)"/>')
    o.append(f'<rect width="{W}" height="{H}" fill="url(#glow)"/>')
    if s.get("sun"):
        sx, sy, sr, sc = s["sun"]
        o.append(f'<circle cx="{sx*W}" cy="{sy*H}" r="{sr*2.2}" fill="{sc}" opacity="0.35" filter="url(#sunblur)"/>')
        o.append(f'<circle cx="{sx*W}" cy="{sy*H}" r="{sr}" fill="{sc}" opacity="0.95"/>')
    # ridges: far -> near
    n = len(s["ridges"])
    for i, col in enumerate(s["ridges"]):
        base_y = H * (0.54 + 0.075 * i)
        amp = H * (0.16 + 0.03 * i)
        ctrl = [(value_noise(rng, 2 + i), amp), (value_noise(rng, 7 + 2 * i), amp * 0.38), (value_noise(rng, 22 + 3 * i), amp * 0.10), (value_noise(rng, 60), amp * 0.03)]
        pts = []
        steps = 96
        for k in range(steps + 1):
            x = W * k / steps
            r0 = ridge_y(x, W, ctrl)
            r = ridge_y(min(W, max(0.0, x + 0.18 * abs(r0))), W, ctrl)  # skew -> asymmetric slopes
            pts.append((x, base_y - amp * 0.62 + abs(r) * 1.35))  # cusp peaks, rounded valleys
        d = f"M0 {H} " + " ".join(f"L{x:.1f} {y:.1f}" for x, y in pts) + f" L{W} {H} Z"
        o.append(f'<path d="{d}" fill="{col}"/>')
        if i == 2:  # mist band settles into the valley in front of the middle ridge
            my = base_y + amp * 0.05
            o.append(f'<rect class="mist" x="-40" y="{my-28:.1f}" width="{W+80}" height="56" fill="url(#mist)" filter="url(#soft)"/>')
    if fade:
        o.append(f'<rect y="{H*0.70:.1f}" width="{W}" height="{H*0.30+1:.1f}" fill="url(#fade)"/>')
    o.append("</svg>")
    return "\n".join(o)

# ---------------------------------------------------------------- orb
# Shades of grey only (matches OrbPalette.high in Vital/Art/ArtPalette.swift): highlight, base, sheen.
ORB_TEAL, ORB_LAV, ORB_PEACH = "#F1F2F3", "#B6BABE", "#D9DBDD"

def orb_svg(size=512, glow="#C9CED3", state="alive", bg=None, uid="o"):
    c, r = size / 2, size * 0.30
    t = {"alive": 1.0, "dim": 0.0}[state]
    teal, lav, peach = (ORB_TEAL, ORB_LAV, ORB_PEACH) if t else ("#9AA0A3", "#8B9094", "#A7A6A2")
    o = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}" width="{size}" height="{size}">', "<defs>"]
    o.append(f'<clipPath id="{uid}c"><circle cx="{c}" cy="{c}" r="{r}"/></clipPath>')
    o.append(f'<filter id="{uid}b" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="{r*0.30:.1f}"/></filter>')
    o.append(f'<filter id="{uid}h" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="{r*0.035:.1f}"/></filter>')
    o.append(f'<radialGradient id="{uid}g"><stop offset="0.35" stop-color="{glow}" stop-opacity="{0.42*t+0.05:.2f}"/>'
             f'<stop offset="1" stop-color="{glow}" stop-opacity="0"/></radialGradient>')
    o.append(f'<radialGradient id="{uid}s" cx="0.38" cy="0.32" r="0.75"><stop offset="0" stop-color="#FFFFFF" stop-opacity="0"/>'
             f'<stop offset="0.62" stop-color="#0A1418" stop-opacity="0.10"/><stop offset="1" stop-color="#061015" stop-opacity="0.62"/></radialGradient>')
    o.append(f'<linearGradient id="{uid}rim" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FFFFFF" stop-opacity="0.55"/>'
             f'<stop offset="0.5" stop-color="#FFFFFF" stop-opacity="0.04"/><stop offset="1" stop-color="{teal}" stop-opacity="0.5"/></linearGradient>')
    o.append("</defs>")
    if bg: o.append(f'<rect width="{size}" height="{size}" fill="{bg}"/>')
    o.append(f'<circle cx="{c}" cy="{c}" r="{r*1.65}" fill="url(#{uid}g)"/>')
    o.append(f'<g clip-path="url(#{uid}c)">')
    o.append(f'<circle cx="{c}" cy="{c}" r="{r}" fill="{lav}"/>')
    blobs = [(-0.45, -0.35, 0.75, teal), (0.55, 0.15, 0.7, peach), (-0.1, 0.65, 0.6, teal), (0.35, -0.6, 0.5, lav), (-0.7, 0.4, 0.45, peach)]
    o.append(f'<g filter="url(#{uid}b)">')
    for dx, dy, rr, col in blobs:
        o.append(f'<circle cx="{c+dx*r:.1f}" cy="{c+dy*r:.1f}" r="{rr*r:.1f}" fill="{col}" opacity="0.95"/>')
    o.append("</g>")
    o.append(f'<circle cx="{c}" cy="{c}" r="{r}" fill="url(#{uid}s)"/>')
    o.append(f'<ellipse cx="{c-r*0.30:.1f}" cy="{c-r*0.46:.1f}" rx="{r*0.22:.1f}" ry="{r*0.12:.1f}" fill="#FFFFFF" opacity="{0.75*t+0.2:.2f}" filter="url(#{uid}h)" transform="rotate(-28 {c-r*0.34:.1f} {c-r*0.42:.1f})"/>')
    o.append("</g>")
    o.append(f'<radialGradient id="{uid}fr"><stop offset="0.86" stop-color="#FFFFFF" stop-opacity="0"/><stop offset="0.97" stop-color="#FFFFFF" stop-opacity="0.30"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="0.12"/></radialGradient>')
    o.append(f'<circle cx="{c}" cy="{c}" r="{r}" fill="url(#{uid}fr)"/>')  # fresnel rim instead of an outline
    o.append("</svg>")
    return "\n".join(o)

# ---------------------------------------------------------------- stones (low-poly lathe renderer)
LIGHT = (-0.45, -0.75, 0.62)
def norm(v): l = math.sqrt(sum(a * a for a in v)) or 1; return tuple(a / l for a in v)
LIGHT = norm(LIGHT)

def lathe(profile, sides, rot=0.0, tilt=0.32, jitter=0.0, seed=1, ox=0, oy=0, sx=1.0, lean=0.0):
    """profile: list of (y, radius) from top to bottom (radius 0 = apex). Returns list of (poly2d, normal, depth)."""
    rng = Rng(seed)
    rings = []
    for y, rad in profile:
        ring = []
        for k in range(sides if rad > 0 else 1):
            a = rot + 2 * math.pi * k / sides
            rr = rad * (1 + (rng.next() - 0.5) * jitter) if rad > 0 else 0
            yy = y + (rng.next() - 0.5) * jitter * 0.3
            x3, z3 = rr * math.cos(a) * sx, rr * math.sin(a)
            x3 += lean * (-yy)  # lean the crystal
            ring.append((x3 + ox, yy + oy, z3))
        rings.append(ring)
    faces = []
    def proj(p): return (p[0], p[1] + p[2] * tilt)
    def add(pts):
        a, b, c = pts[0], pts[1], pts[2]
        u = tuple(b[i] - a[i] for i in range(3)); v = tuple(c[i] - a[i] for i in range(3))
        nrm = norm((u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]))
        cz = sum(p[2] for p in pts) / len(pts)
        faces.append(([proj(p) for p in pts], nrm, cz))
    for j in range(len(rings) - 1):
        A, B = rings[j], rings[j + 1]
        for k in range(sides):
            k2 = (k + 1) % sides
            if len(A) == 1: add([A[0], B[k2], B[k]])
            elif len(B) == 1: add([A[k], A[k2], B[0]])
            else: add([A[k], A[k2], B[k2], B[k]])
    # visible = facing viewer (+z after tilt). Sort back to front.
    vis = []
    for poly, nrm, cz in faces:
        facing = nrm[2] * 1.0 + nrm[1] * (-tilt) * 0.0
        vis.append((poly, nrm, cz, facing))
    vis.sort(key=lambda f: f[2])
    return vis

def hsl(h, s, l): r, g, b = colorsys.hls_to_rgb(h % 1.0, max(0, min(1, l)), max(0, min(1, s))); return rgb2hex((r, g, b))

def shade_faces(faces, hue, sat=0.48, locked=False, uid="s"):
    out = [f'<defs><linearGradient id="{uid}ir" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#6EF3D6"/><stop offset=".5" stop-color="#B9BAE9"/><stop offset="1" stop-color="#FFC7A8"/></linearGradient></defs>']
    gi = 0
    for poly, nrm, cz, facing in faces:
        lam = max(0.0, sum(nrm[i] * LIGHT[i] for i in range(3)))
        if locked:
            col = hsl(0.58, 0.05, 0.16 + 0.26 * lam)
            stroke = "#FFFFFF"; sop = 0.05
        else:
            irid = (nrm[0] * 0.10 + nrm[1] * 0.06)  # hue drifts with facet angle -> iridescence
            col = hsl(hue + irid, sat, 0.36 + 0.46 * lam)
            stroke = "#FFFFFF"; sop = 0.10 + 0.25 * lam
        d = "M" + " L".join(f"{x:.1f} {y:.1f}" for x, y in poly) + " Z"
        if locked:
            out.append(f'<path d="{d}" fill="{col}" stroke="{stroke}" stroke-opacity="{sop:.2f}" stroke-width="1" stroke-linejoin="round"/>')
            continue
        gi += 1
        hi = hsl(hue + irid + 0.04, sat * 0.9, min(0.92, 0.50 + 0.46 * lam))
        lo = hsl(hue + irid - 0.03, sat, 0.26 + 0.40 * lam)
        out.append(f'<linearGradient id="{uid}f{gi}" x1="0.1" y1="0" x2="0.7" y2="1"><stop offset="0" stop-color="{hi}"/><stop offset="1" stop-color="{lo}"/></linearGradient>')
        out.append(f'<path d="{d}" fill="url(#{uid}f{gi})" stroke="url(#{uid}ir)" stroke-opacity="{0.35 + 0.4 * lam:.2f}" stroke-width="1.1" stroke-linejoin="round"/>')
    return out

STONES = {
    # name: (hue, models)  models scaled into a 0..1 unit box later
    "first-night": (0.64, [dict(profile=[(-1.0, 0), (-0.62, 0.34), (0.70, 0.34), (0.98, 0)], sides=6, rot=0.3, lean=0.12)]),
    "seven-bedtimes": (0.47, [dict(profile=[(-0.55, 0.30), (-0.38, 0.62), (-0.14, 0.78), (0.70, 0)], sides=8, rot=0.2, tilt=0.42)]),
    "thirty-days": (0.56, [
        dict(profile=[(-0.95, 0), (-0.55, 0.20), (0.55, 0.22), (0.80, 0)], sides=6, rot=0.4, ox=-0.28, oy=0.12, lean=0.42, seed=3),
        dict(profile=[(-0.80, 0), (-0.45, 0.18), (0.55, 0.20), (0.80, 0)], sides=6, rot=0.1, ox=0.30, oy=0.16, lean=-0.38, seed=4),
        dict(profile=[(-1.05, 0), (-0.62, 0.26), (0.65, 0.26), (0.85, 0)], sides=6, rot=0.6, ox=0.0, oy=0.0, seed=5)]),
    "thriving-week": (0.43, [dict(profile=[(-1.0, 0), (-0.30, 0.50), (0.05, 0.62), (0.95, 0)], sides=6, rot=0.35, tilt=0.30)]),
    "hundred-k-steps": (0.23, [dict(profile=[(-1.0, 0), (-0.55, 0.26), (0.10, 0.36), (0.55, 0.26), (1.0, 0)], sides=5, rot=0.2, lean=-0.15)]),
    "hrv-high": (0.955, [dict(profile=[(-0.62, 0.12), (-0.45, 0.70), (-0.25, 0.80), (0.78, 0)], sides=3, rot=0.52, tilt=0.5)]),
}

def stone_svg(name, locked=False, size=240):
    hue, models = STONES[name]
    faces = []
    for i, m in enumerate(models):
        m = dict(m)
        m.setdefault("seed", 11 + i)
        if locked:
            m["jitter"] = 0.38; m["sides"] = max(5, m["sides"] - 1); m["seed"] = m["seed"] + 40
            m["profile"] = [(y * 0.82, max(r, 0.18) if 0 < j < len(m["profile"]) - 1 else r * 1.0) for j, (y, r) in enumerate(m["profile"])]
        faces += lathe(**m)
    faces.sort(key=lambda f: f[2])
    xs = [p[0] for f in faces for p in f[0]]; ys = [p[1] for f in faces for p in f[0]]
    minx, maxx, miny, maxy = min(xs), max(xs), min(ys), max(ys)
    scale = size * 0.62 / max(maxx - minx, maxy - miny)
    cx, cy = (minx + maxx) / 2, (miny + maxy) / 2
    tf = []
    for poly, nrm, cz, fc in faces:
        tf.append(([((x - cx) * scale + size / 2, (y - cy) * scale + size / 2) for x, y in poly], nrm, cz, fc))
    uid = name.replace("-", "")
    glow = hsl(hue, 0.7, 0.62)
    o = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}" width="{size}" height="{size}">', "<defs>",
         f'<radialGradient id="{uid}g"><stop offset="0" stop-color="{glow}" stop-opacity="0.45"/><stop offset="1" stop-color="{glow}" stop-opacity="0"/></radialGradient>',
         "</defs>"]
    if not locked:
        o.append(f'<ellipse cx="{size/2}" cy="{size/2}" rx="{size*0.46}" ry="{size*0.46}" fill="url(#{uid}g)"/>')
    o += shade_faces(tf, hue, locked=locked, uid=uid + ("L" if locked else ""))
    if not locked:  # two small glints on the brightest facets
        best = sorted(tf, key=lambda f: -sum(f[1][i] * LIGHT[i] for i in range(3)))[:2]
        for poly, *_ in best:
            gx = sum(p[0] for p in poly) / len(poly); gy = sum(p[1] for p in poly) / len(poly)
            r1, r2 = size * 0.035, size * 0.008
            o.append(f'<path d="M{gx} {gy-r1} L{gx+r2} {gy-r2} L{gx+r1} {gy} L{gx+r2} {gy+r2} L{gx} {gy+r1} L{gx-r2} {gy+r2} L{gx-r1} {gy} L{gx-r2} {gy-r2} Z" fill="#FFFFFF" opacity="0.85"/>')
    o.append("</svg>")
    return "\n".join(o)

# ---------------------------------------------------------------- app icon
def icon_svg(variant="default", size=1024):
    rng = Rng(42)
    bgs = {
        "default": [(0, "#0B1117"), (0.55, "#10222A"), (1, "#1C4A48")],
        "dark": [(0, "#030506"), (0.6, "#071013"), (1, "#0F2A29")],
        "tinted": [(0, "#000000"), (1, "#000000")],
        "night": [(0, "#020407"), (0.6, "#08121B"), (1, "#123039")],
        "mono": [(0, "#15181B"), (0.6, "#1E2226"), (1, "#2C3136")],
    }[variant]
    o = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}" width="{size}" height="{size}">', "<defs>",
         '<linearGradient id="bg" x1="0" y1="0" x2="0" y2="1">' + "".join(f'<stop offset="{a}" stop-color="{c}"/>' for a, c in bgs) + "</linearGradient>",
         f'<radialGradient id="hz" cx="0.5" cy="0.74" r="0.55"><stop offset="0" stop-color="{"#8A949B" if variant in ("mono","tinted") else "#2E8C76"}" stop-opacity="0.55"/><stop offset="1" stop-color="#2E6B5C" stop-opacity="0"/></radialGradient>',
         "</defs>", f'<rect width="{size}" height="{size}" fill="url(#bg)"/>', f'<rect width="{size}" height="{size}" fill="url(#hz)"/>']
    if variant in ("night", "dark"):
        for _ in range(60 if variant == "night" else 24):
            x, y = rng.next() * size, rng.next() * size * 0.55
            o.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{1.5 + rng.next()**3*4:.1f}" fill="#fff" opacity="{0.2+rng.next()*0.6:.2f}"/>')
    # orb (embedded group)
    glow = {"tinted": "#FFFFFF"}.get(variant, "#C9CED3")
    orb = orb_svg(size=size, glow=glow, uid="ic")
    orb_inner = orb.split(">", 1)[1].rsplit("</svg>", 1)[0]
    if variant in ("mono", "tinted"):
        orb_inner = (orb_inner.replace(ORB_TEAL, "#E4E8EB").replace(ORB_LAV, "#9EA6AD").replace(ORB_PEACH, "#C8CDD1"))
    k = 0.70  # orb scale (orb = 42% of width); centre at (0.5, 0.43)
    o.append(f'<g transform="translate({size*(0.5-0.5*k):.0f} {size*(0.43-0.5*k):.0f}) scale({k})">{orb_inner}</g>')
    # single ridgeline
    ctrl = [(value_noise(Rng(5), 4), size * 0.16), (value_noise(Rng(9), 12), size * 0.05)]
    pts = [(size * k / 64, size * 0.775 + 0.55 * ridge_y(size * k / 64, size, ctrl) + 0.07 * size * abs(k - 32) / 32) for k in range(65)]
    ridge = {"mono": "#0B0D0F", "tinted": "#0A0A0A"}.get(variant, "#070C10")
    o.append(f'<path d="M0 {size} ' + " ".join(f"L{x:.0f} {y:.0f}" for x, y in pts) + f' L{size} {size} Z" fill="{ridge}"/>')
    # rim light on the ridge
    o.append('<path d="M' + " L".join(f"{x:.0f} {y:.0f}" for x, y in pts) + f'" fill="none" stroke="{glow}" stroke-opacity="0.55" stroke-width="5" stroke-linejoin="round"/>')
    o.append("</svg>")
    svg = "\n".join(o)
    if variant == "tinted":
        svg = svg.replace("<defs>", '<defs><filter id="gray"><feColorMatrix type="saturate" values="0"/></filter>', 1)
        svg = svg.replace(f'<rect width="{size}" height="{size}" fill="url(#bg)"/>', f'<g filter="url(#gray)"><rect width="{size}" height="{size}" fill="url(#bg)"/>', 1)
        svg = svg.replace("</svg>", "</g></svg>")
    return svg

# ---------------------------------------------------------------- write
def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f: f.write(text)

def main():
    for name in SCENES:
        for theme in ("dark", "light"):
            write(f"{ART}/scenes/scene-{name}-{theme}.svg", scene_svg(name, theme))
    write(f"{ART}/orb/orb-alive.svg", orb_svg(uid="oa"))
    write(f"{ART}/orb/orb-dim.svg", orb_svg(state="dim", glow="#8A9096", uid="od"))
    for st in STONES:
        write(f"{ART}/stones/{st}.svg", stone_svg(st))
        write(f"{ART}/stones/{st}-locked.svg", stone_svg(st, locked=True))
    for v in ("default", "dark", "tinted", "night", "mono"):
        write(f"{ART}/icon/icon-{v}.svg", icon_svg(v))
    os.makedirs(MOCK, exist_ok=True)
    for sub in ("scenes", "orb", "stones", "icon"):
        for fn in os.listdir(f"{ART}/{sub}"):
            if fn.endswith(".svg"): shutil.copy(f"{ART}/{sub}/{fn}", f"{MOCK}/{fn}")
    print("art written")

if __name__ == "__main__":
    main()
