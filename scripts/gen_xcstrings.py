#!/usr/bin/env python3
"""Generate Vital/Resources/Localizable.xcstrings from the Swift sources.

Scans Vital/**/*.swift and VitalWidgets/**/*.swift with a small Swift tokenizer (strings with nested
interpolations, raw strings, multi-line strings and comments are handled) and collects every string
literal that SwiftUI will look up as a LocalizedStringKey / LocalizedStringResource:

  * the first positional argument of Text(, Button(, Label(, Toggle(, our design-system components, …
  * arguments labelled title:, message:, status:, label:, primaryTitle:, … and String(localized:)
  * literals assigned to / returned from declarations typed LocalizedStringKey / LocalizedStringResource
  * label strings in option tuples such as SegmentedPills(options: [(.day, "Day"), …])

Interpolations become %@ (Swift's real key uses %lld for integers; a mismatch only means the lookup
falls back to the English key, which is identical, so English output is always correct). Literal '%'
in an interpolated key is escaped as '%%', as Xcode does.

Existing entries (and any translations in them) are preserved for keys that are still found; keys no
longer in the code are dropped. Output is deterministic (sorted keys, Xcode-style JSON).

Usage: python3 scripts/gen_xcstrings.py [--check]   (--check: exit 1 if the file would change)
"""
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "Vital/Resources/Localizable.xcstrings")
SOURCES = ["Vital/**/*.swift", "VitalWidgets/**/*.swift"]

# Callees whose FIRST positional argument is localizable.
CALLEES = {
    "Text", "Button", "Label", "Toggle", "Picker", "Link", "Menu", "Section", "TextField", "SecureField",
    "Stepper", "DatePicker", "LabeledContent", "Tab", "ContentUnavailableView",
    "LocalizedStringKey", "LocalizedStringResource",
    "navigationTitle", "accessibilityLabel", "accessibilityHint", "accessibilityValue", "help",
    "alert", "confirmationDialog", "configurationDisplayName", "description",
    # Vital design-system components (CONTRACT.md §2)
    "SectionHeader", "GlowButton", "PillButton", "StatusChip", "ConversationLine", "HoldToConfirmButton",
    "ScoreRingLabel",
}
# Argument labels whose value is localizable, whatever the callee.
LABELS = {
    "title", "message", "primaryTitle", "secondaryTitle", "status", "label", "trailing", "localized",
    "prompt", "hint", "header", "footer", "accessibilityLabel", "headline", "subtitle",
}
LOCALIZED_TYPES = {"LocalizedStringKey", "LocalizedStringResource"}
SKIP_PATTERN = re.compile(r"^[a-z0-9_]+([.\-][a-z0-9_]+)+$")   # sf.symbols, ids, file-names


# ---------------------------------------------------------------- tokenizer
class Tok:
    __slots__ = ("kind", "text", "key", "interp")

    def __init__(self, kind, text, key=None, interp=False):
        self.kind, self.text, self.key, self.interp = kind, text, key, interp

    def __repr__(self):
        return f"{self.kind}:{self.text!r}"


def _unescape(ch, src, i):
    """Return (decoded, new_index) for an escape starting at src[i] == '\\'."""
    nxt = src[i + 1] if i + 1 < len(src) else ""
    simple = {"n": "\n", "t": "\t", "r": "\r", "0": "\0", "\\": "\\", '"': '"', "'": "'"}
    if nxt in simple:
        return simple[nxt], i + 2
    if nxt == "u" and i + 2 < len(src) and src[i + 2] == "{":
        end = src.find("}", i + 3)
        if end != -1:
            try:
                return chr(int(src[i + 3:end], 16)), end + 1
            except ValueError:
                pass
    return nxt, i + 2


def read_string(src, i):
    """src[i] is the opening quote (or '#' of a raw string). Returns (end_index, key, has_interp)."""
    hashes = 0
    while src[i] == "#":
        hashes += 1
        i += 1
    multi = src.startswith('"""', i)
    i += 3 if multi else 1
    closing = ('"""' if multi else '"') + "#" * hashes
    escape = "\\" + "#" * hashes
    out, interp = [], False
    n = len(src)
    while i < n:
        if src.startswith(closing, i):
            i += len(closing)
            break
        if not multi and src[i] == "\n":       # unterminated – bail out
            break
        if src.startswith(escape, i):
            j = i + len(escape)
            if j < n and src[j] == "(":
                interp = True
                # skip a balanced interpolation, honouring nested strings
                depth, j = 1, j + 1
                while j < n and depth:
                    c = src[j]
                    if c == '"' or (c == "#" and src[j:].lstrip("#").startswith('"')):
                        j, _, _ = read_string(src, j)
                        continue
                    if c == "(":
                        depth += 1
                    elif c == ")":
                        depth -= 1
                    j += 1
                out.append("\x00")              # placeholder for an argument
                i = j
                continue
            if hashes == 0:
                dec, i = _unescape("\\", src, i)
                out.append(dec)
                continue
            # raw string escape: \#n etc.
            dec, k = _unescape("\\", "\\" + src[j:], 0)
            out.append(dec)
            i = j + (k - 1)
            continue
        out.append(src[i])
        i += 1
    text = "".join(out)
    if multi:
        lines = text.split("\n")
        if lines and lines[0] == "":
            lines = lines[1:]
        if lines and lines[-1].strip() == "":
            indent = lines[-1]
            lines = [l[len(indent):] if l.startswith(indent) else l for l in lines[:-1]]
        text = "\n".join(lines)
    return i, text, interp


def tokenize(src):
    toks, i, n = [], 0, len(src)
    while i < n:
        c = src[i]
        if c in " \t\r\n":
            i += 1
        elif src.startswith("//", i):
            j = src.find("\n", i)
            i = n if j == -1 else j
        elif src.startswith("/*", i):
            depth, i = 1, i + 2
            while i < n and depth:
                if src.startswith("/*", i):
                    depth, i = depth + 1, i + 2
                elif src.startswith("*/", i):
                    depth, i = depth - 1, i + 2
                else:
                    i += 1
        elif c == '"' or (c == "#" and re.match(r'#+"', src[i:])):
            j, text, interp = read_string(src, i)
            toks.append(Tok("str", src[i:j], text, interp))
            i = j
        elif c.isalpha() or c == "_" or c == "`":
            m = re.match(r"`?[A-Za-z_][A-Za-z0-9_]*`?", src[i:])
            toks.append(Tok("id", m.group(0).strip("`")))
            i += len(m.group(0))
        elif c.isdigit():
            m = re.match(r"[0-9][0-9_.a-fA-FxXoObBpPeE]*", src[i:])
            toks.append(Tok("num", m.group(0)))
            i += len(m.group(0))
        elif src.startswith("->", i):
            toks.append(Tok("p", "->"))
            i += 2
        else:
            toks.append(Tok("p", c))
            i += 1
    return toks


# ---------------------------------------------------------------- extraction
def to_key(text, interp):
    if interp:
        text = text.replace("%", "%%").replace("\x00", "%@")
    return text


def wanted(key):
    bare = key.replace("%@", "").replace("%%", "")
    if not re.search(r"[A-Za-z]", bare):
        return False
    if SKIP_PATTERN.match(key):
        return False
    return True


def extract(src):
    toks = tokenize(src)
    found = []
    # stack frames: [open_char, callee, arg_index, arg_label, localized_block, tuple_in_array]
    stack = []
    pending_block = False      # next '{' opens a LocalizedStringKey-typed body
    pending_assign = False     # next string after '=' is localizable
    for idx, t in enumerate(toks):
        prev = toks[idx - 1] if idx else None
        prev2 = toks[idx - 2] if idx > 1 else None
        if t.kind == "id" and t.text in LOCALIZED_TYPES and prev is not None and prev.text in (":", "->"):
            nxt = toks[idx + 1] if idx + 1 < len(toks) else None
            if nxt is not None and nxt.text in ("?", "!"):
                nxt = toks[idx + 2] if idx + 2 < len(toks) else None
            if nxt is not None and nxt.text == "=":
                pending_assign = True
            else:
                pending_block = True
            continue
        if t.kind == "p" and t.text in "([{":
            callee = prev.text if (t.text == "(" and prev is not None and prev.kind == "id") else None
            loc_block = t.text == "{" and pending_block
            if t.text == "{":
                pending_block = False
            tuple_in_array = (t.text == "(" and callee is None and prev is not None and prev.text in ("[", ","))
            stack.append([t.text, callee, 0, None, loc_block, tuple_in_array])
            continue
        if t.kind == "p" and t.text in ")]}":
            if stack:
                stack.pop()
            continue
        if t.kind == "p" and t.text == "," and stack:
            stack[-1][2] += 1
            stack[-1][3] = None
            continue
        if t.kind == "p" and t.text == ":" and stack and stack[-1][0] == "(" and prev is not None and prev.kind == "id" \
                and prev2 is not None and prev2.text in ("(", ","):
            stack[-1][3] = prev.text
            continue
        if t.kind != "str":
            if pending_assign and not (t.kind == "p" and t.text == "="):
                pending_assign = False
            continue
        key = to_key(t.key, t.interp)
        hit = False
        if pending_assign:
            hit, pending_assign = True, False
        frame = stack[-1] if stack else None
        if frame is not None:
            opener, callee, argi, label, loc_block, tuple_in_array = frame
            if opener == "(":
                if label in LABELS:
                    hit = True
                elif label is None and argi == 0 and callee in CALLEES:
                    hit = True
                elif tuple_in_array and argi >= 1 and label is None:
                    hit = True
            if any(f[4] for f in stack):
                hit = True
        if hit and wanted(key):
            found.append(key)
    return found


def load_existing():
    if not os.path.exists(OUT):
        return {}
    try:
        with open(OUT, encoding="utf-8") as f:
            return json.load(f).get("strings", {})
    except (OSError, ValueError):
        return {}


def main():
    check = "--check" in sys.argv
    keys = set()
    files = sorted({p for pat in SOURCES for p in glob.glob(os.path.join(ROOT, pat), recursive=True)})
    for path in files:
        try:
            with open(path, encoding="utf-8") as f:
                src = f.read()
        except (OSError, UnicodeDecodeError) as e:
            print(f"warning: skipped {path}: {e}", file=sys.stderr)
            continue
        try:
            keys.update(extract(src))
        except Exception as e:      # never let one odd file stop the catalogue
            print(f"warning: could not parse {os.path.relpath(path, ROOT)}: {e}", file=sys.stderr)

    existing = load_existing()
    strings = {}
    for k in sorted(keys):
        entry = existing.get(k, {})
        entry = dict(entry) if isinstance(entry, dict) else {}
        entry["extractionState"] = "manual"
        locs = entry.setdefault("localizations", {})
        locs.setdefault("en", {"stringUnit": {"state": "translated", "value": k}})
        strings[k] = entry
    doc = {"sourceLanguage": "en", "strings": strings, "version": "1.0"}
    text = json.dumps(doc, indent=2, ensure_ascii=False, sort_keys=True, separators=(",", " : ")) + "\n"

    old = open(OUT, encoding="utf-8").read() if os.path.exists(OUT) else None
    if check:
        if old != text:
            print("Localizable.xcstrings is out of date: run python3 scripts/gen_xcstrings.py")
            sys.exit(1)
        print(f"Localizable.xcstrings up to date ({len(strings)} keys)")
        return
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as f:
        f.write(text)
    print(f"wrote {os.path.relpath(OUT, ROOT)}: {len(strings)} keys from {len(files)} files")


if __name__ == "__main__":
    main()
