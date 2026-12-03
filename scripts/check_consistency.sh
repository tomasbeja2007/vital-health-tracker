#!/usr/bin/env bash
# Vital — static consistency checks (brief §7.3). Run from anywhere: scripts/check_consistency.sh
# Exits 1 with a readable list when something is off; 0 when clean. Warnings never fail the run.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

python3 - "$@" <<'PY'
import glob, json, os, re, sys

ROOT = os.getcwd()
ASSETS = "Vital/Resources/Assets.xcassets"
STOREKIT = "Vital/Resources/Vital.storekit"
FONTS_DIR = "Vital/Resources/Fonts"
FONT_NAMES = {"InstrumentSerif-Regular", "InstrumentSerif-Italic", "Instrument Serif"}
ALLOW = "check:allow"          # put this in a trailing comment to silence a line deliberately

failures, warnings = [], []
def fail(cat, where, msg): failures.append((cat, where, msg))
def warn(cat, where, msg): warnings.append((cat, where, msg))

def files(*patterns):
    out = set()
    for p in patterns:
        out.update(glob.glob(p, recursive=True))
    return sorted(f for f in out if os.path.isfile(f))

APP_SWIFT = files("Vital/**/*.swift")
WIDGET_SWIFT = files("VitalWidgets/**/*.swift")
CORE_SWIFT = files("Packages/VitalCore/Sources/**/*.swift")
TEST_SWIFT = files("VitalTests/**/*.swift", "Packages/VitalCore/Tests/**/*.swift")
UI_SWIFT = APP_SWIFT + WIDGET_SWIFT
ALL_SWIFT = UI_SWIFT + CORE_SWIFT

def read(path):
    with open(path, encoding="utf-8", errors="replace") as f:
        return f.read()

def strip_comment(line):
    """Drop a trailing // comment that is outside a string literal (good enough for line checks)."""
    in_str, i = False, 0
    while i < len(line):
        c = line[i]
        if c == "\\" and in_str:
            i += 2; continue
        if c == '"':
            in_str = not in_str
        elif not in_str and line.startswith("//", i):
            return line[:i]
        i += 1
    return line

def code_lines(path):
    """(lineno, raw, code-without-comments) skipping /* */ blocks and allow-listed lines."""
    in_block = False
    for n, raw in enumerate(read(path).splitlines(), 1):
        line = raw
        if in_block:
            if "*/" in line:
                line = line.split("*/", 1)[1]; in_block = False
            else:
                continue
        while "/*" in line and '"' not in line.split("/*", 1)[0]:
            head, rest = line.split("/*", 1)
            if "*/" in rest:
                line = head + rest.split("*/", 1)[1]
            else:
                line = head; in_block = True; break
        if ALLOW in raw:
            continue
        yield n, raw, strip_comment(line)

def where(path, n): return f"{path}:{n}"

# ------------------------------------------------------------------ asset catalogue
colorsets, imagesets, iconsets = set(), set(), set()
for d in glob.glob(f"{ASSETS}/**/*.*set", recursive=True):
    name, ext = os.path.splitext(os.path.basename(d))
    {".colorset": colorsets, ".imageset": imagesets, ".appiconset": iconsets}.get(ext, set()).add(name)
    contents = os.path.join(d, "Contents.json")
    if not os.path.exists(contents):
        fail("assets", d, "missing Contents.json"); continue
    try:
        data = json.load(open(contents))
    except ValueError as e:
        fail("assets", contents, f"invalid JSON: {e}"); continue
    if ext == ".colorset":
        entries = data.get("colors", [])
        has_any = any(not e.get("appearances") for e in entries)
        has_dark = any(a.get("value") == "dark" for e in entries for a in e.get("appearances", []))
        if not (has_any and has_dark):
            fail("assets", contents, "colour set needs both an Any and a Dark appearance")
    elif ext in (".imageset", ".appiconset"):
        for img in data.get("images", []):
            fn = img.get("filename")
            if fn and not os.path.exists(os.path.join(d, fn)):
                fail("assets", contents, f"references missing file {fn}")

if not colorsets:
    fail("assets", ASSETS, "no colour sets found")

# Every Color("…") / Image("…") / UIImage(named:) literal must exist.
color_re = re.compile(r'\b(?:Color|UIColor)\(\s*(?:named:\s*)?"([^"\\]+)"')
image_re = re.compile(r'\b(?:Image|UIImage)\(\s*(?:named:\s*|decorative:\s*)?"([^"\\]+)"')
interp_asset_re = re.compile(r'\b(?:Color|Image|UIImage)\(\s*(?:named:\s*|decorative:\s*)?"[^"]*\\\(')
for path in UI_SWIFT:
    for n, raw, code in code_lines(path):
        for name in color_re.findall(code):
            if name not in colorsets:
                fail("colour", where(path, n), f'Color("{name}") has no colour set in {ASSETS}')
        for name in image_re.findall(code):
            if name not in imagesets and name not in iconsets:
                fail("image", where(path, n), f'Image("{name}") has no image set in {ASSETS}')
        if interp_asset_re.search(code):
            warn("asset", where(path, n), "asset name built by interpolation; cannot verify statically")

# Theme.swift: every identifier-like string literal passed to a call is an asset colour name.
for theme in files("Vital/DesignSystem/Theme*.swift", "Vital/DesignSystem/**/Theme*.swift"):
    for n, raw, code in code_lines(theme):
        for name in re.findall(r'\(\s*"([A-Za-z][A-Za-z0-9]*)"\s*\)', code):
            if name not in colorsets and name not in imagesets:
                fail("theme", where(theme, n), f'"{name}" is not a colour set in {ASSETS}')

# Stones for every MilestoneKind (contract names).
for s in ["stone-first-night", "stone-seven-bedtimes", "stone-thirty-days", "stone-thriving-week",
          "stone-hundred-k-steps", "stone-hrv-high", "stone-locked"]:
    if s not in imagesets:
        fail("image", ASSETS, f"missing contract image set {s}")
for icon in ["AppIcon", "AppIconNight", "AppIconMono"]:
    if icon not in iconsets:
        fail("icon", ASSETS, f"missing app icon set {icon}")

# Alternate icon names referenced in code must exist.
for path in UI_SWIFT:
    for n, raw, code in code_lines(path):
        for name in re.findall(r'"(AppIcon[A-Za-z]*)"', code):
            if name not in iconsets:
                fail("icon", where(path, n), f'alternate icon "{name}" has no .appiconset')

# ------------------------------------------------------------------ StoreKit product IDs
store_ids = set()
try:
    sk = json.load(open(STOREKIT))
    for g in sk.get("subscriptionGroups", []):
        for s in g.get("subscriptions", []):
            store_ids.add(s["productID"])
    for s in sk.get("products", []) + sk.get("nonRenewingSubscriptions", []):
        store_ids.add(s["productID"])
except (OSError, ValueError, KeyError) as e:
    fail("storekit", STOREKIT, f"cannot read StoreKit configuration: {e}")
code_ids = set()
for path in ALL_SWIFT + TEST_SWIFT:
    for n, raw, code in code_lines(path):
        for pid in re.findall(r'"(vital\.pro[A-Za-z0-9._-]*)"', code):
            code_ids.add(pid)
            if pid not in store_ids:
                fail("product-id", where(path, n), f'"{pid}" is not a product in {STOREKIT}')
for pid in sorted(store_ids - code_ids):
    warn("product-id", STOREKIT, f'"{pid}" is never referenced in code')

# ------------------------------------------------------------------ App Group consistency
yml = read("project.yml") if os.path.exists("project.yml") else ""
defs = re.findall(r'^\s*APP_GROUP_ID:\s*(\S+)', yml, re.M)
if len(defs) != 1:
    fail("app-group", "project.yml", f"APP_GROUP_ID must be defined exactly once (found {len(defs)})")
elif defs[0] != "group.$(BUNDLE_PREFIX).vital":
    fail("app-group", "project.yml", f"APP_GROUP_ID is {defs[0]}, expected group.$(BUNDLE_PREFIX).vital")
literal_groups = re.findall(r'group\.[A-Za-z0-9_$().-]+', yml)
for g in literal_groups:
    if g != "group.$(BUNDLE_PREFIX).vital":
        fail("app-group", "project.yml", f"App Group written out literally: {g} (use $(APP_GROUP_ID))")
if yml.count("AppGroupIdentifier: $(APP_GROUP_ID)") < 2:
    fail("app-group", "project.yml", "both Info.plists need AppGroupIdentifier: $(APP_GROUP_ID)")
for ent in ["Vital/Vital.entitlements", "VitalWidgets/VitalWidgets.entitlements"]:
    if os.path.exists(ent):
        text = read(ent)
        groups = re.findall(r"<string>(group\.[^<]*|\$\(APP_GROUP_ID\))</string>", text)
        if groups != ["$(APP_GROUP_ID)"]:
            fail("app-group", ent, f"application-groups must be exactly [$(APP_GROUP_ID)], found {groups}")
for path in ALL_SWIFT + TEST_SWIFT:
    if path.endswith("Vital/App/AppGroup.swift"):
        continue
    for n, raw, code in code_lines(path):
        if re.search(r'"group\.[^"]+"', code):
            fail("app-group", where(path, n), "App Group ID hard-coded; use AppGroup.identifier")
        if re.search(r'UserDefaults\(\s*suiteName:\s*"', code):
            fail("app-group", where(path, n), "UserDefaults suite hard-coded; use AppGroup.defaults")

# ------------------------------------------------------------------ Info.plist rules (project.yml)
for banned in ["UIUserInterfaceStyle", "NSHealthUpdateUsageDescription"]:
    if banned in yml:
        fail("info-plist", "project.yml", f"{banned} must not be set")
for required in ["NSHealthShareUsageDescription", "UIAppFonts", "UILaunchScreen", "UIColorName: LaunchBackground",
                 "ITSAppUsesNonExemptEncryption", "com.apple.widgetkit-extension", "storeKitConfiguration"]:
    if required not in yml:
        fail("info-plist", "project.yml", f"missing {required}")
if "LaunchBackground" not in colorsets:
    fail("assets", ASSETS, "LaunchBackground colour set missing (UILaunchScreen)")
for skpath in re.findall(r'storeKitConfiguration:\s*(\S+)', yml):
    if not os.path.exists(skpath):
        fail("storekit", "project.yml", f"storeKitConfiguration path {skpath} does not exist")

# ------------------------------------------------------------------ fonts
plist_fonts = re.findall(r'^\s*-\s+(\S+\.(?:ttf|otf))\s*$', yml, re.M)
for f in sorted(set(plist_fonts)):
    if not os.path.exists(os.path.join(FONTS_DIR, f)):
        fail("font", "project.yml", f"UIAppFonts lists {f} but {FONTS_DIR}/{f} is missing")
for path in UI_SWIFT:
    for n, raw, code in code_lines(path):
        for name in re.findall(r'\.custom\(\s*"([^"]+)"', code):
            if name not in FONT_NAMES:
                fail("font", where(path, n), f'custom font "{name}" is not registered (use InstrumentSerif-Regular/-Italic)')

# ------------------------------------------------------------------ code hygiene
features = [p for p in APP_SWIFT if p.startswith("Vital/Features/")]
hex_re = re.compile(r'#[0-9A-Fa-f]{6}\b|\b0x[0-9A-Fa-f]{6}\b|Color\(\s*(?:red|hex|white):|UIColor\(\s*(?:red|hex|white):|Color\(\s*\.sRGB')
for path in features + WIDGET_SWIFT:
    for n, raw, code in code_lines(path):
        if hex_re.search(code):
            fail("raw-colour", where(path, n), "raw colour value; use a Theme token")

white_re = re.compile(r'\.foreground(?:Style|Color)\(\s*(?:Color)?\.(?:white|black)\b|\bColor\.(?:white|black)\b|\.tint\(\s*\.(?:white|black|blue)\b|\.(?:blue|accentColor)\)')
for path in features + WIDGET_SWIFT:
    for n, raw, code in code_lines(path):
        if white_re.search(code):
            fail("white-black", where(path, n), "hard-coded white/black/system blue; use Theme.textPrimary/onAccent/…")

for path in ALL_SWIFT:
    for n, raw, code in code_lines(path):
        if re.search(r'(?<![A-Za-z0-9_.])(?:debugP|p)rint\(', code):
            fail("print", where(path, n), "print( left in code; use Logger inside #if DEBUG or remove")

for path in ALL_SWIFT + TEST_SWIFT + ["project.yml"]:
    if not os.path.exists(path):
        continue
    for n, raw in enumerate(read(path).splitlines(), 1):
        if re.search(r'\b(TODO|FIXME)\b', raw):
            fail("todo", where(path, n), "TODO/FIXME left in code")

str_lit = re.compile(r'"(?:[^"\\]|\\.)*"')
for path in UI_SWIFT:
    if path.endswith("Vital/App/Brand.swift"):
        continue
    for n, raw, code in code_lines(path):
        for lit in str_lit.findall(code):
            if re.search(r'\bVital\b', lit):
                fail("brand", where(path, n), f"hard-coded product name in {lit}; use \\(Brand.name)")
            if re.search(r'/10(?!\d)', lit):
                fail("effort-scale", where(path, n), f'"/10" in {lit}; Effort is a 0–100 percentage')

banned_re = re.compile(r'\b(strain|readiness|whoop age)\b', re.I)
for path in ALL_SWIFT + ["Vital/Resources/Localizable.xcstrings", STOREKIT]:
    if not os.path.exists(path):
        continue
    for n, raw in enumerate(read(path).splitlines(), 1):
        m = banned_re.search(raw)
        if m and ALLOW not in raw:
            fail("banned-word", where(path, n), f'banned word "{m.group(1)}"')

# ------------------------------------------------------------------ report
def show(items, title):
    print(f"\n{title} ({len(items)}):")
    for cat, w, msg in sorted(items):
        print(f"  [{cat}] {w}: {msg}")

swift_count = len(ALL_SWIFT) + len(TEST_SWIFT)
if warnings:
    show(warnings, "Warnings")
if failures:
    show(failures, "FAILED")
    print(f"\ncheck_consistency: {len(failures)} problem(s) in {swift_count} Swift files.")
    sys.exit(1)
print(f"\ncheck_consistency: clean ({swift_count} Swift files, {len(colorsets)} colour sets, "
      f"{len(imagesets)} image sets, {len(store_ids)} products).")
PY
