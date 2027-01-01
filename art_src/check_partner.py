#!/usr/bin/env python3
"""Checks that the partner (obj_buddy) has everything the snake's code it borrows needs.

Playing alone, the partner hops out of a crate at the combo spots. It is drawn with the
snake's own Draw event but isn't an obj_player, so a variable or method that only
obj_player has crashes the game there. This looks for any.

    python3 art_src/check_partner.py            (from anywhere; run it after changing a snake)

It prints OK, or what is missing and where it's used (and then ends with exit code 1).
What's missing belongs in snake_looks_init() in scripts/scr_util. Changes nothing.
"""
import glob
import os
import re
import sys

ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
NAME = r"(?<![\w.])([a-z]\w*)"


def read(pattern):
    """The code of the files matching pattern, without comments and strings."""
    out = ""
    for path in sorted(glob.glob(os.path.join(ROOT, pattern))):
        with open(path, encoding="utf-8") as f:
            s = f.read()
        s = re.sub(r'"(?:\\.|[^"\\\n])*"|/\*.*?\*/|//[^\n]*', lambda m: '""' if m[0][0] == '"' else " ", s, flags=re.S)
        out += s + "\n"
    return out


def assigned(code):
    """The instance variables and methods code sets (locals start with _)."""
    return set(re.findall(NAME + r"\s*=(?!=)", code))


def functions(code):
    """{ name: body } of the script functions in code."""
    out = {}
    for m in re.finditer(r"^function (\w+)\s*\([^\n]*\)[^{;]*\{", code, flags=re.M):
        depth = 0
        for i in range(m.end() - 1, len(code)):
            depth += (code[i] == "{") - (code[i] == "}")
            if depth == 0:
                break
        out[m[1]] = code[m.end():i]
    return out


funcs = functions(read("scripts/*/*.gml"))
looks = funcs.get("snake_looks_init", "")
draw = read("objects/obj_player/Draw_0.gml")
buddy = read("objects/obj_buddy/*.gml")
if not draw or not buddy:
    sys.exit("check_partner: obj_player or obj_buddy not found in " + ROOT)

# What the partner has: its own Create, the shared setup, and what its crate gives it.
has = assigned(read("objects/obj_buddy/Create_0.gml")) | assigned(looks)
has |= set(re.findall(r"([a-z]\w*)\s*:", "".join(re.findall(r"obj_buddy\s*,\s*\{([^}]*)\}", read("objects/obj_crate/*.gml")))))
# What a player's snake has, whoever sets it (its own events, or other code: _p.name = ...).
snake = assigned(read("objects/obj_player/*.gml")) | assigned(looks)

# Everything the partner runs: its events, the snake's Draw, the shared methods, and every
# script function those call.
runs = {"obj_player's Draw": draw, "obj_buddy's events": buddy, "snake_looks_init": looks}
todo = list(runs.values())
while todo:
    for name in set(re.findall(NAME + r"\s*\(", todo.pop())):
        if name in funcs and name not in runs:
            runs[name] = funcs[name]
            todo.append(funcs[name])

missing = {}
for where, code in runs.items():
    for name in (set(re.findall(NAME, code)) & snake) - has:
        missing.setdefault(name, []).append(where)
# What the SNUG-ATTACK / SLINGSHOT code reads off the other snake, which may be the partner.
for name in set(re.findall(r"_(?:mate|bow|p|m|s)\.([a-z]\w*)", read("scripts/scr_snug/*.gml") + read("scripts/scr_sling/*.gml"))):
    if name in snake and name not in has:
        missing.setdefault(name, []).append("read off the other snake in scr_snug / scr_sling")

if missing:
    print("THE PARTNER (obj_buddy) IS MISSING:")
    for name in sorted(missing):
        print("  " + name + "   (" + ", ".join(missing[name]) + ")")
    print("Set it in snake_looks_init() (scripts/scr_util), or the game crashes at the combo spots.")
    sys.exit(1)
print("OK: the partner has everything the snake's code needs (" + str(len(runs)) + " pieces of code checked).")
