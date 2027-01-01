"""Draws all the Christmas art (Winter Wonderland) as SVG and renders it with Microsoft Edge (or, on a Mac, with Google Chrome).
Run:  python art_src/make_xmas_art.py OUTPUT_FOLDER [NAME ...]
Every picture lands in OUTPUT_FOLDER as <sprite>_<frame>.png, ready for the sprites spr_xmas_*. With names, only the pictures
whose names begin with one of them.
"""
import math, os, random, subprocess, sys, time
try: from PIL import Image
except ImportError: Image = None        # (then every picture is rendered on its own, which takes longer)

OUT = os.path.abspath(sys.argv[1])
EDGE = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
if sys.platform == "darwin": EDGE = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
os.makedirs(OUT, exist_ok=True)
ART = []                     # (name, w, h, svg)


def save(name, w, h, svg):
    ART.append((name, w, h, svg))


INK = "#2a1a30"
DEFS = """
<linearGradient id="red" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff5a5a"/><stop offset="1" stop-color="#b8142c"/></linearGradient>
<linearGradient id="green" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4fd36a"/><stop offset="1" stop-color="#12753a"/></linearGradient>
<linearGradient id="coal" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5a5078"/><stop offset="1" stop-color="#191226"/></linearGradient>
<linearGradient id="gold" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff2a0"/><stop offset="1" stop-color="#e59a12"/></linearGradient>
<linearGradient id="snow" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#bcd8f4"/></linearGradient>
<linearGradient id="ice" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#d8f6ff"/><stop offset="1" stop-color="#5fb4e6"/></linearGradient>
<linearGradient id="fir" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#2f9e57"/><stop offset="1" stop-color="#0f5a36"/></linearGradient>
<linearGradient id="ginger" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#e0a05a"/><stop offset="1" stop-color="#a8642a"/></linearGradient>
<linearGradient id="rock" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5e83c4"/><stop offset="1" stop-color="#34508f"/></linearGradient>
<linearGradient id="carrot" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffb04a"/><stop offset="1" stop-color="#e0641a"/></linearGradient>
<radialGradient id="ball" cx="0.36" cy="0.3" r="0.8"><stop offset="0" stop-color="#ffffff"/><stop offset="0.6" stop-color="#e3f0fc"/><stop offset="1" stop-color="#9dc0e6"/></radialGradient>
<radialGradient id="glow" cx="0.5" cy="0.5" r="0.5"><stop offset="0" stop-color="#fffbd0"/><stop offset="0.35" stop-color="#ffe27a" stop-opacity="0.8"/><stop offset="1" stop-color="#ffd040" stop-opacity="0"/></radialGradient>
<radialGradient id="magic" cx="0.5" cy="0.5" r="0.6"><stop offset="0" stop-color="#ffffff"/><stop offset="0.4" stop-color="#8ef0ff"/><stop offset="0.8" stop-color="#5a6cf0"/><stop offset="1" stop-color="#3a2a90"/></radialGradient>
"""


def star(cx, cy, r, fill="url(#gold)", stroke=INK, sw=1.5, n=5, inner=0.45):
    pts = []
    for i in range(n * 2):
        a = -math.pi / 2 + i * math.pi / n
        q = r if i % 2 == 0 else r * inner
        pts.append(f"{cx + math.cos(a) * q:.2f},{cy + math.sin(a) * q:.2f}")
    return f'<polygon points="{" ".join(pts)}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" stroke-linejoin="round"/>'


# ---------- The snakes' hats (frame 0 red, frame 1 green): worn by the head and ball sprites ----------
def hat(col, w=1.0):
    return f"""<path d="M7 22 Q8 5 21 3 Q33 3 38 15 L35 17 Q29 11 26 12 Q31 16 31 22 Z" fill="url(#{col})" stroke="{INK}" stroke-width="1.8" stroke-linejoin="round"/>
    <path d="M12 17 Q14 8 21 6" stroke="#fff" stroke-width="1.8" stroke-linecap="round" fill="none" opacity="0.45"/>
    <rect x="3" y="19" width="32" height="8.5" rx="4.2" fill="url(#snow)" stroke="{INK}" stroke-width="1.8"/>
    <circle cx="37" cy="18" r="5" fill="url(#ball)" stroke="{INK}" stroke-width="1.6"/>"""


save("spr_xmas_hat_0", 44, 30, hat("red"))
save("spr_xmas_hat_1", 44, 30, hat("green"))


# ---------- Ari, Peto's bad eldest cousin: the snake the computer plays (see scr_xmas_cpu) ----------
# The family's head (that of make_art.js), but violet, with a scar, a fang, a gray goatee, a look that kills, and a black hat.
# 64 x 58, its middle at (32, 36). 0 as ever, 1 blinks, 2 mouth open, 3 hurt.
ARI = dict(skin="#9a4fd0", dark="#3c1160", spot="#6a2aa0", belly="#d8c6e6")


def arihat():
    return f"""<path d="M7 22 Q8 5 21 3 Q33 3 38 15 L35 17 Q29 11 26 12 Q31 16 31 22 Z" fill="url(#coal)" stroke="{INK}" stroke-width="1.8" stroke-linejoin="round"/>
    <path d="M12 17 Q14 8 21 6" stroke="#c8b8ff" stroke-width="1.8" stroke-linecap="round" fill="none" opacity="0.6"/>
    <rect x="3" y="19" width="32" height="8.5" rx="4.2" fill="#8c86a4" stroke="{INK}" stroke-width="1.8"/><path d="M7 21.6 H30" stroke="#c4bfd8" stroke-width="1.8" stroke-linecap="round"/>
    <path d="M37 11 L38.6 15 L43 14.6 L40.4 18 L43 21.4 L38.6 21 L37 25 L35.4 21 L31 21.4 L33.6 18 L31 14.6 L35.4 15 Z" fill="#c8c4dc" stroke="{INK}" stroke-width="1.4" stroke-linejoin="round"/>"""


def ari(f, bare=False):       # bare: without his hat (that flies behind him, see xmas_draw_flying_hat)
    v, eye = ARI, ""
    if f == 1: eye = '<path d="M18.5 15 q5.5 3.6 11 0" stroke="#1c0630" stroke-width="2.4" fill="none" stroke-linecap="round"/>'
    elif f == 3: eye = '<path d="M20 10.5 L28 18.5 M28 10.5 L20 18.5" stroke="#1c0630" stroke-width="2.6" stroke-linecap="round"/>'
    else: eye = '<ellipse cx="24" cy="14.5" rx="6.4" ry="6.8" fill="#ffe14a" stroke="#1c0630" stroke-width="1.6"/><ellipse cx="26.2" cy="15.4" rx="1.7" ry="4.2" fill="#1c0630"/><circle cx="22" cy="17" r="1.1" fill="#fff8c8"/>'
    # (The brow: down over the eye, towards the nose.)
    brow = '<path d="M14.8 9.4 L32.4 16.4 L32 11.8 L17 6 Z" fill="#3c1160" stroke="#1c0630" stroke-width="1.2" stroke-linejoin="round"/>'
    if f == 2: mouth = f'<path d="M28 23 L41 17.6 L41 31 Z" fill="#7a0f1c" stroke="{v["dark"]}" stroke-width="1.5" stroke-linejoin="round"/><path d="M33.6 20.8 L35.4 25.2 L37 19.4 Z" fill="#fff" stroke="#1c0630" stroke-width="0.7"/>'
    elif f == 3: mouth = '<path d="M30 27 q2 -2 4 0 q2 2 4 0" stroke="#1c0630" stroke-width="1.6" fill="none"/>'
    else: mouth = '<path d="M27.6 25.4 Q33 27.6 38.6 21.6" stroke="#1c0630" stroke-width="1.8" fill="none" stroke-linecap="round"/><path d="M32 26.2 L33.6 30.4 L35.4 25 Z" fill="#fff" stroke="#1c0630" stroke-width="0.8" stroke-linejoin="round"/>'
    return f"""<g transform="translate(11 18)"><path d="M24 30 Q24 37 29.6 39.6 Q29.4 36.8 31.4 36.6 Q34.4 34 33.4 29 Z" fill="#c9c6d6" stroke="#4a4260" stroke-width="1.2" stroke-linejoin="round"/><path d="M27.4 31.6 Q27.6 35 29 36.8" stroke="#8c86a4" stroke-width="1.1" fill="none"/>
    <ellipse cx="17" cy="21" rx="15" ry="12.5" fill="{v['skin']}" stroke="{v['dark']}" stroke-width="2"/>
    <ellipse cx="29" cy="23" rx="10" ry="8" fill="{v['skin']}" stroke="{v['dark']}" stroke-width="2"/>
    <ellipse cx="22" cy="23" rx="15" ry="9" fill="{v['skin']}"/><ellipse cx="22" cy="29" rx="13" ry="4.5" fill="{v['belly']}"/>
    <circle cx="9.6" cy="22" r="2.6" fill="{v['spot']}"/><circle cx="14" cy="16" r="2" fill="{v['spot']}"/><circle cx="36" cy="20" r="1" fill="#1c0630"/>
    {eye}<path d="M17.4 18.6 L21.6 25.6 M17.6 22.8 L20.6 21 M19.4 25.4 L22.2 23.6" stroke="#f0d8ff" stroke-width="1.3" stroke-linecap="round"/>{mouth}</g>
    {"" if bare else f'<g transform="translate(31.5 18.6) rotate(8) scale(0.78) translate(-22 -15)">{arihat()}</g>'}<g transform="translate(11 18)">{brow if f in (0, 2) else ""}</g>"""


for f in range(4): save(f"spr_xmas_ari_{f}", 64, 62, ari(f))
for f in range(4): save(f"spr_xmas_aribare_{f}", 64, 62, ari(f, True))
# Curled up, with his hat on (as the snakes' ball of make_art.js); and his snowboard: black, with a grin on it.
save("spr_xmas_ariball_0", 52, 60, f"""<g transform="translate(4 16)"><circle cx="22" cy="22" r="19" fill="{ARI["skin"]}" stroke="{ARI["dark"]}" stroke-width="2.2"/>
    <path d="M22 22 m-3 0 a3 3 0 1 1 6 0 a7 7 0 1 1 -14 0 a11 11 0 1 1 22 0 a15 15 0 1 1 -30 0" stroke="{ARI["dark"]}" stroke-width="2.2" fill="none"/>
    <path d="M8 30 a15 15 0 0 0 28 0" stroke="{ARI["belly"]}" stroke-width="3" fill="none" opacity="0.8"/>
    <ellipse cx="30" cy="12" rx="4.8" ry="5" fill="#ffe14a" stroke="#1c0630" stroke-width="1.3"/><ellipse cx="31.4" cy="12.6" rx="1.3" ry="3.2" fill="#1c0630"/><path d="M24.4 6.6 L36 11.4 L35.6 8 L26 4.4 Z" fill="#3c1160"/></g>
    <g transform="translate(28 15) scale(0.8) translate(-22 -15)">{arihat()}</g>""")
save("spr_xmas_ariboard_0", 28, 72, f"""<path d="M4 16 Q4 2 14 2 Q24 2 24 16 V54 Q24 70 14 70 Q4 70 4 54 Z" fill="url(#coal)" stroke="{INK}" stroke-width="2.2"/>
    <path d="M7.4 16 Q7.4 5.4 14 5.4 Q20.6 5.4 20.6 16 V54 Q20.6 66.6 14 66.6 Q7.4 66.6 7.4 54 Z" fill="none" stroke="#a45ae0" stroke-width="1.8"/>
    <circle cx="14" cy="13" r="2" fill="#ffe14a"/><path d="M9 54 L13 57 M19 54 L15 57" stroke="#ffe14a" stroke-width="2" stroke-linecap="round"/><path d="M8.8 60 L11.4 62.6 L14 60 L16.6 62.6 L19.2 60" stroke="#fff" stroke-width="1.5" fill="none" stroke-linejoin="round" stroke-linecap="round"/>""")
save("spr_xmas_aribody_0", 24, 24, f'<circle cx="12" cy="12" r="10" fill="{ARI["skin"]}" stroke="{ARI["dark"]}" stroke-width="2"/><path d="M3 15 Q12 22 21 15 L20 19 Q12 24 4 19 Z" fill="{ARI["belly"]}"/><path d="M8 3.4 L12 11 L16 3.4 Q12 1.6 8 3.4 Z" fill="{ARI["spot"]}"/><path d="M4.8 9 q0.8 -2 2.2 -3" stroke="#e6c4ff" stroke-width="1.5" fill="none" stroke-linecap="round"/>')
save("spr_xmas_aritail_0", 18, 18, f'<circle cx="9" cy="9" r="6.5" fill="{ARI["spot"]}" stroke="{ARI["dark"]}" stroke-width="2"/><circle cx="7" cy="7" r="1.6" fill="{ARI["skin"]}"/>')
save("spr_xmas_arihat_0", 44, 30, arihat())

# ---------- Ground: 11 tiles of snow on blue frozen earth (the same places as every level tileset) ----------
def tileset(kind):
    random.seed(7)
    out = []
    def earth(ox, seed):
        random.seed(seed)
        if kind == "cloud":
            s = f'<rect x="{ox}" y="0" width="32" height="32" fill="#dfe9ff"/>'
            for _ in range(6):
                s += f'<circle cx="{ox + random.uniform(6, 26):.1f}" cy="{random.uniform(6, 26):.1f}" r="{random.uniform(3, 6):.1f}" fill="#{random.choice(["ffffff", "cdd9fb", "eef4ff"])}" opacity="0.8"/>'
            return s
        s = f'<rect x="{ox}" y="0" width="32" height="32" fill="#2c4684"/>'
        spots = [(8, 8, 6), (23, 7, 6.5), (15, 20, 6), (27, 22, 4), (4, 24, 4), (22, 29, 3)]
        for (x, y, r) in spots:
            x += random.uniform(-1.2, 1.2); y += random.uniform(-1.2, 1.2)
            s += f'<path d="M{ox+x-r:.1f} {y:.1f} L{ox+x-r*.4:.1f} {y-r*.8:.1f} L{ox+x+r*.7:.1f} {y-r*.7:.1f} L{ox+x+r:.1f} {y+r*.2:.1f} L{ox+x+r*.3:.1f} {y+r*.8:.1f} L{ox+x-r*.6:.1f} {y+r*.7:.1f} Z" fill="url(#rock)" stroke="#223768" stroke-width="1"/>'
            s += f'<path d="M{ox+x-r*.4:.1f} {y-r*.4:.1f} L{ox+x+r*.4:.1f} {y-r*.4:.1f}" stroke="#9cc4f4" stroke-width="1.2" stroke-linecap="round" opacity="0.8"/>'
        return s
    def cap(ox, l, r):
        if kind == "cloud":
            s = f'<rect x="{ox}" y="0" width="32" height="13" fill="#ffffff"/>'
            for i, cx in enumerate((4, 14, 24, 32, 0)):
                s += f'<circle cx="{ox+cx}" cy="{13 + (i % 2) * 2}" r="6" fill="#ffffff"/>'
            s += f'<path d="M{ox} 1.2 H{ox+32}" stroke="#fff6d8" stroke-width="2.4"/>'
            return s
        x1 = ox + (3 if l else 0); x2 = ox + (29 if r else 32)
        s = f'<path d="M{ox} 10 V{0 if not l else 5} Q{ox if not l else ox} 0 {x1} 0 H{x2} Q{ox+32} 0 {ox+32} {5 if r else 0} V10 Q{ox+30} 17 {ox+27} 13 Q{ox+24} 9 {ox+21} 14 Q{ox+18} 21 {ox+14} 14 Q{ox+11} 9 {ox+8} 13 Q{ox+4} 18 {ox} 10 Z" fill="#8fbdec"/>'
        s += f'<path d="M{ox} 8 V{0 if not l else 5} Q{ox} 0 {x1} 0 H{x2} Q{ox+32} 0 {ox+32} {5 if r else 0} V8 Q{ox+30} 14 {ox+27} 10 Q{ox+24} 7 {ox+21} 11 Q{ox+18} 17 {ox+14} 11 Q{ox+11} 7 {ox+8} 10 Q{ox+4} 14 {ox} 8 Z" fill="#f6fbff"/>'
        s += f'<path d="M{x1+2} 2 H{x2-2}" stroke="#fff" stroke-width="2"/><circle cx="{ox+9}" cy="6" r="0.9" fill="#a8d4ff"/><circle cx="{ox+23}" cy="5" r="0.9" fill="#a8d4ff"/>'
        return s
    def clip(ox, i, body, l, r):
        x1, x2 = ox, ox + 32
        a = 6 if l else 0; b = 6 if r else 0
        return f'<clipPath id="c{kind}{i}"><path d="M{x1+a} 0 H{x2-b} Q{x2} 0 {x2} {b} V32 H{x1} V{a} Q{x1} 0 {x1+a} 0 Z"/></clipPath><g clip-path="url(#c{kind}{i})">{body}</g>'
    def at(i, body, l=False, r=False):
        out.append(clip(i * 32, i, body, l, r))
    at(1, earth(32, 1) + cap(32, 0, 0))
    at(2, earth(64, 2)); at(3, earth(96, 5))
    at(4, earth(128, 3) + cap(128, 1, 0), True)
    at(5, earth(160, 4) + cap(160, 0, 1), False, True)
    if kind == "cloud":
        s = f'<rect x="192" y="0" width="32" height="18" fill="#dfe9ff"/>' + "".join(f'<circle cx="{192+c}" cy="{18 + (k%2)*2}" r="8" fill="#{"cdd9fb" if k%2 else "dfe9ff"}"/>' for k, c in enumerate((2, 12, 22, 31)))
    else:
        s = earth(192, 6) + "".join(f'<path d="M{192+a} 32 L{192+a+3} {32-h} L{192+a+6} 32 Z" fill="#1d3166"/>' for a, h in ((3, 6), (12, 9), (22, 5)))
    at(6, s)
    # 7: one-way log -> a candy cane bar (ground) or a gold-lined cloud wisp
    if kind == "cloud":
        at(7, '<rect x="224" y="2" width="32" height="8" rx="0" fill="#fff"/><circle cx="230" cy="10" r="4.5" fill="#e6eeff"/><circle cx="240" cy="11" r="5" fill="#fff"/><circle cx="250" cy="10" r="4.5" fill="#e6eeff"/><rect x="224" y="0.5" width="32" height="3" fill="#ffe27a"/>')
    else:
        at(7, '<rect x="224" y="1" width="32" height="10" fill="#fff"/>' + "".join(f'<path d="M{224+k} 11 L{224+k+7} 1 L{224+k+14} 1 L{224+k+7} 11 Z" fill="#e2283c"/>' for k in (-16, 0, 16)) + '<path d="M224 2.6 H256" stroke="#fff" stroke-width="1.6" opacity="0.7"/><path d="M224 1 H256 M224 11 H256" stroke="#7a1026" stroke-width="1.6"/>')
    # 8: cracked block (a frozen block of ice, or a chocolate brick with cracks for the chimney)
    at(8, '<rect x="257.5" y="1.5" width="29" height="29" rx="4" fill="url(#ice)" stroke="#2f6da8" stroke-width="2"/><path d="M262 6 H278 M262 6 V14" stroke="#fff" stroke-width="2" stroke-linecap="round" opacity="0.8"/><path d="M272 3 L269 11 L275 16 L270 22 L273 29 M275 16 L284 13 M269 11 L261 16" stroke="#2f6da8" stroke-width="1.7" fill="none" stroke-linejoin="round"/>')
    # 9: icicle spikes
    at(9, "".join(f'<path d="M{288+k*8} 32 L{292+k*8} {13 + (k%2)*4} L{296+k*8} 32 Z" fill="url(#ice)" stroke="#2f6da8" stroke-width="1.4" stroke-linejoin="round"/><path d="M{291+k*8} 28 L{292+k*8} 19" stroke="#fff" stroke-width="1.1"/>' for k in range(4)))
    at(10, earth(320, 8) + cap(320, 1, 1), True, True)
    return "".join(out)


save("spr_xmas_tiles_0", 352, 32, tileset("snow"))
save("spr_xmas_cloudtiles_0", 352, 32, tileset("cloud"))


# ---------- Creatures (all face right) ----------
def ginger(f):
    a = (0, 1)[f]
    legs = ('<path d="M16 32 L11 40 M22 32 L28 39" ', '<path d="M16 32 L18 41 M22 32 L20 41" ')[a]
    arms = ('<path d="M12 22 L4 16 M26 22 L34 27" ', '<path d="M12 22 L4 27 M26 22 L34 16" ')[a]
    out = ""
    for part in (legs, arms):
        out += part + f'stroke="{INK}" stroke-width="9.5" stroke-linecap="round"/>' + part + 'stroke="#c47c38" stroke-width="6.4" stroke-linecap="round"/>'
    return out + f"""<path d="M12 18 Q10 34 19 34 Q28 34 26 18 Z" fill="url(#ginger)" stroke="{INK}" stroke-width="1.8"/>
    <circle cx="19" cy="12" r="10" fill="url(#ginger)" stroke="{INK}" stroke-width="1.8"/>
    <circle cx="19" cy="24" r="1.8" fill="#e2283c"/><circle cx="19" cy="29" r="1.8" fill="#38c060"/>
    <circle cx="18" cy="10" r="3" fill="#fff"/><circle cx="25" cy="10" r="3" fill="#fff"/><circle cx="19" cy="10.5" r="1.4" fill="#111"/><circle cx="26" cy="10.5" r="1.4" fill="#111"/>
    <path d="M14.5 5.6 L20 7.4 M28.5 6 L24 7.4" stroke="{INK}" stroke-width="1.7" stroke-linecap="round"/>
    <path d="M17 17.5 q2 -3 4 0 q2 -3 4 -0.4" stroke="#fff" stroke-width="1.7" fill="none" stroke-linecap="round"/>
    <path d="M10.5 15 q2 2 1 4" stroke="#fff" stroke-width="1.4" fill="none"/>"""


for f in range(2): save(f"spr_xmas_ginger_{f}", 38, 44, ginger(f))


def penguin(f):
    if f == 2:      # sliding on its belly
        return f"""<ellipse cx="20" cy="24" rx="17" ry="9" fill="#26304e" stroke="{INK}" stroke-width="1.8"/>
        <path d="M6 27 Q20 36 34 27 Q30 33 20 33 Q10 33 6 27 Z" fill="#fff"/>
        <path d="M4 22 L-1 17 M5 27 L-1 28" stroke="#f0962a" stroke-width="3.4" stroke-linecap="round"/>
        <circle cx="32" cy="17" r="8.4" fill="#26304e" stroke="{INK}" stroke-width="1.8"/><circle cx="34.5" cy="18" r="5.4" fill="#fff"/>
        <path d="M39 18 L46 20 L39 22 Z" fill="#f0962a" stroke="{INK}" stroke-width="1.2"/>
        <path d="M33 14.5 l3 1.6 l-3 1.6" stroke="#111" stroke-width="1.6" fill="none"/>
        <path d="M16 18 L6 10" stroke="#26304e" stroke-width="5" stroke-linecap="round"/>
        <path d="M24 14 Q31 20 40 12" stroke="#e2283c" stroke-width="4" fill="none"/>"""
    t = (-1, 1)[f]
    return f"""<g transform="rotate({t*6} 20 36)"><ellipse cx="{14-t}" cy="36.5" rx="5" ry="2.6" fill="#f0962a" stroke="{INK}" stroke-width="1.3"/><ellipse cx="{25+t}" cy="36.5" rx="5" ry="2.6" fill="#f0962a" stroke="{INK}" stroke-width="1.3"/>
    <path d="M8 24 Q7 5 20 4 Q33 5 32 24 Q32 36 20 36 Q8 36 8 24 Z" fill="#26304e" stroke="{INK}" stroke-width="1.8"/>
    <path d="M13 26 Q13 14 22 13 Q31 14 30 26 Q29 34 22 34 Q14 34 13 26 Z" fill="#fff"/>
    <path d="M9 19 L{3} {25+t*3} M31 19 L{37} {25-t*3}" stroke="#26304e" stroke-width="5" stroke-linecap="round"/>
    <circle cx="19" cy="13" r="3.4" fill="#fff"/><circle cx="27" cy="13" r="3.4" fill="#fff"/><circle cx="20" cy="13.5" r="1.5" fill="#111"/><circle cx="28" cy="13.5" r="1.5" fill="#111"/>
    <path d="M22 16.5 L31 18.5 L22 20.5 Z" fill="#f0962a" stroke="{INK}" stroke-width="1.2" stroke-linejoin="round"/>
    <path d="M9 21 Q20 26 32 21" stroke="#e2283c" stroke-width="4.2" fill="none"/><path d="M12 22 L9 31" stroke="#e2283c" stroke-width="4" stroke-linecap="round"/></g>"""


for f in range(3): save(f"spr_xmas_penguin_{f}", 46, 40, penguin(f))


def elf(f):         # 0 stands, 1 winds up, 2 throws
    arm = ("M24 27 L31 32", "M16 26 L7 17", "M24 25 L35 20")[f]
    ballp = ("", '<circle cx="6" cy="13" r="5" fill="url(#ball)" stroke="#5a7ab0" stroke-width="1.4"/>', "")[f]
    return f"""<path d="M15 38 L15 46 M23 38 L23 46" stroke="#fff" stroke-width="5"/><path d="M15 41 H16 M23 41 H24 M14 44.5 H17 M22 44.5 H25" stroke="#e2283c" stroke-width="2.2"/>
    <path d="M12 46 H18 Q21 46 21 43 M20 46 H27 Q30 46 30 43" stroke="#12753a" stroke-width="4.4" fill="none" stroke-linecap="round"/>
    <path d="M11 38 Q11 22 19 22 Q28 22 28 38 Z" fill="url(#green)" stroke="{INK}" stroke-width="1.8"/><rect x="11.5" y="31" width="16" height="3.4" fill="#7a3c14"/><rect x="17" y="30.4" width="5" height="4.6" fill="url(#gold)"/>
    <path d="{arm}" stroke="{INK}" stroke-width="7" stroke-linecap="round"/><path d="{arm}" stroke="#2aa552" stroke-width="4.2" stroke-linecap="round"/>{ballp}
    <path d="M10 14 L1 10 L10 19 Z" fill="#ffcf9e" stroke="{INK}" stroke-width="1.5"/>
    <circle cx="19" cy="15" r="9.2" fill="#ffcf9e" stroke="{INK}" stroke-width="1.8"/>
    <circle cx="20" cy="14" r="2.8" fill="#fff"/><circle cx="26" cy="14" r="2.6" fill="#fff"/><circle cx="21" cy="14.3" r="1.3" fill="#111"/><circle cx="26.8" cy="14.3" r="1.3" fill="#111"/>
    <path d="M18 20 q4 {3 if f < 2 else -2} 7 -0.6" stroke="{INK}" stroke-width="1.6" fill="none" stroke-linecap="round"/><circle cx="28.4" cy="17" r="2" fill="#ff9a86"/>
    <path d="M9 10 Q12 -2 4 -1 Q20 -3 29 9 Z" fill="url(#red)" stroke="{INK}" stroke-width="1.8" stroke-linejoin="round"/><rect x="8" y="7.4" width="22" height="4.6" rx="2.3" fill="url(#snow)" stroke="{INK}" stroke-width="1.4"/>"""


for f in range(3): save(f"spr_xmas_elf_{f}", 38, 50, '<g transform="translate(0 2)">' + elf(f) + "</g>")


def flypresent(f):  # a present that has grown wings and a temper
    wy = (6, 24)[f]
    return f"""<path d="M12 18 Q0 {wy} 2 {wy+4} Q8 {wy+8} 13 24 Z" fill="#fff" stroke="{INK}" stroke-width="1.5"/><path d="M36 18 Q48 {wy} 46 {wy+4} Q40 {wy+8} 35 24 Z" fill="#fff" stroke="{INK}" stroke-width="1.5"/>
    <rect x="11" y="14" width="26" height="22" rx="2.5" fill="#8a4ae0" stroke="{INK}" stroke-width="1.8"/><rect x="21.5" y="14" width="5" height="22" fill="#ffd84a"/>
    <rect x="9" y="10.5" width="30" height="7" rx="2.5" fill="#a86cf4" stroke="{INK}" stroke-width="1.8"/><rect x="21.5" y="10.5" width="5" height="7" fill="#ffd84a"/>
    <path d="M24 10.5 Q14 0 13 6 Q13 10 24 10.5 Q34 10 35 6 Q34 0 24 10.5 Z" fill="#ffd84a" stroke="{INK}" stroke-width="1.5"/>
    <circle cx="20" cy="24" r="3.6" fill="#fff"/><circle cx="29" cy="24" r="3.6" fill="#fff"/><circle cx="21" cy="24.6" r="1.6" fill="#111"/><circle cx="30" cy="24.6" r="1.6" fill="#111"/>
    <path d="M15 19.4 L22 22 M34 19.4 L27.4 22" stroke="{INK}" stroke-width="2" stroke-linecap="round"/><path d="M19 31.4 L21.4 29.4 L24 31.4 L26.6 29.4 L29.4 31.4" stroke="#fff" stroke-width="1.8" fill="none"/>"""


for f in range(2): save(f"spr_xmas_flypresent_{f}", 48, 40, flypresent(f))


# ---------- The boss: Sir Meltsalot, a grumpy giant snowman ----------
# 0, 1 idle; 2 crouch; 3 jump; 4 throw; 5 nose cannon; 6 dizzy; 7 roll (a big snowball with a face)
def boss(f):
    if f == 7:
        return f"""<circle cx="90" cy="100" r="62" fill="url(#ball)" stroke="{INK}" stroke-width="3"/>
        <path d="M40 80 Q60 50 100 48 M50 130 Q90 150 132 126" stroke="#a9c9ea" stroke-width="5" fill="none" stroke-linecap="round"/>
        <circle cx="76" cy="84" r="10" fill="#fff" stroke="{INK}" stroke-width="2"/><circle cx="108" cy="80" r="10" fill="#fff" stroke="{INK}" stroke-width="2"/><circle cx="80" cy="86" r="4.5"/><circle cx="104" cy="84" r="4.5"/>
        <path d="M62 66 L84 74 M120 62 L102 72" stroke="{INK}" stroke-width="5" stroke-linecap="round"/><path d="M92 92 L124 104 L90 106 Z" fill="url(#carrot)" stroke="{INK}" stroke-width="2"/>
        <path d="M66 118 Q92 106 116 120" stroke="{INK}" stroke-width="4" fill="none" stroke-linecap="round"/>
        <path d="M60 46 Q50 20 84 14 L116 22 Q124 34 118 48 Z" fill="#30283e" stroke="{INK}" stroke-width="3" transform="rotate(-24 90 100)"/>"""
    sq = {0: 0, 1: 2, 2: 12, 3: -8, 4: 0, 5: 4, 6: 5}[f]
    ay = {0: (0, 0), 1: (3, 3), 2: (14, 14), 3: (-34, -34), 4: (-40, 6), 5: (8, 8), 6: (22, 22)}[f]
    def arm(side, dy):
        x0 = 48 if side < 0 else 132; x1 = 14 if side < 0 else 166
        y0 = 86 + sq; y1 = 70 + sq + dy
        s = -side
        p = f"M{x0} {y0} L{x1} {y1} M{x1+s*10} {y1+ (y0-y1)*0.3:.0f} L{x1+s*2} {y1-12} M{x1+s*10} {y1+(y0-y1)*0.3:.0f} L{x1-s*6} {y1+8}"
        return f'<path d="{p}" stroke="{INK}" stroke-width="8" stroke-linecap="round" fill="none"/><path d="{p}" stroke="#7a4a24" stroke-width="4.6" stroke-linecap="round" fill="none"/><circle cx="{x1}" cy="{y1}" r="9" fill="url(#red)" stroke="{INK}" stroke-width="2"/>'
    if f == 6:
        eyes = '<path d="M68 44 l12 12 m0 -12 l-12 12 M98 44 l12 12 m0 -12 l-12 12" stroke="#2a1a30" stroke-width="4.4" stroke-linecap="round"/>'
        brow = ""
        mouth = f'<path d="M72 72 q7 -8 13 0 q7 8 13 0 q6 -6 9 0" stroke="{INK}" stroke-width="3.6" fill="none" stroke-linecap="round"/>'
    else:
        eyes = f'<circle cx="76" cy="49" r="9" fill="#fff" stroke="{INK}" stroke-width="2"/><circle cx="105" cy="49" r="9" fill="#fff" stroke="{INK}" stroke-width="2"/><circle cx="79" cy="51" r="4.2" fill="#111"/><circle cx="108" cy="51" r="4.2" fill="#111"/>'
        brow = f'<path d="M62 34 L84 43 M120 34 L98 43" stroke="{INK}" stroke-width="5.4" stroke-linecap="round"/>'
        mouth = f'<path d="M70 76 Q90 {64 if f != 5 else 70} 110 76" stroke="{INK}" stroke-width="4" fill="none" stroke-linecap="round"/>' if f not in (3, 4) else f'<ellipse cx="90" cy="75" rx="12" ry="7" fill="#5a1626" stroke="{INK}" stroke-width="2.6"/>'
    nose = f'<path d="M88 54 L{128 if f != 5 else 142} 62 L88 68 Z" fill="url(#carrot)" stroke="{INK}" stroke-width="2.2" stroke-linejoin="round"/>' if f != 4 else '<circle cx="90" cy="60" r="4" fill="#c8481a"/>'
    b = f"""<ellipse cx="90" cy="{136+sq*0.4:.1f}" rx="{56+sq*0.6:.1f}" ry="{36-sq*0.35:.1f}" fill="url(#ball)" stroke="{INK}" stroke-width="3"/>
    {arm(-1, ay[0])}
    <ellipse cx="90" cy="{98+sq*0.8:.1f}" rx="{43+sq*0.3:.1f}" ry="{32-sq*0.2:.1f}" fill="url(#ball)" stroke="{INK}" stroke-width="3"/>
    <circle cx="90" cy="{96+sq*0.8:.1f}" r="4.2" fill="#30283e"/><circle cx="90" cy="{112+sq*0.8:.1f}" r="4.2" fill="#30283e"/><circle cx="90" cy="{136+sq*0.4:.1f}" r="4.2" fill="#30283e"/>
    {arm(1, ay[1])}
    <g transform="translate(0 {sq})"><circle cx="90" cy="54" r="33" fill="url(#ball)" stroke="{INK}" stroke-width="3"/>{eyes}{brow}{mouth}{nose}
    <path d="M58 76 Q90 96 122 76 L124 86 Q90 106 56 86 Z" fill="url(#green)" stroke="{INK}" stroke-width="2.4"/><path d="M66 88 L58 116 L72 118 L78 93 Z" fill="url(#green)" stroke="{INK}" stroke-width="2.4"/><path d="M61 106 L75 109" stroke="#ffe27a" stroke-width="3"/>
    <path d="M64 24 L70 -8 H112 L116 24 Z" fill="#3a3050" stroke="{INK}" stroke-width="3" stroke-linejoin="round"/><path d="M65 18 H115 L116 24 H64 Z" fill="url(#red)"/><ellipse cx="90" cy="25" rx="38" ry="6.4" fill="#3a3050" stroke="{INK}" stroke-width="3"/>
    <path d="M100 14 q6 -10 14 -4 q-2 8 -14 4" fill="#2aa552" stroke="{INK}" stroke-width="1.6"/><circle cx="100" cy="14" r="3.4" fill="#e2283c"/></g>"""
    if f == 6:
        for k in range(4):
            a = k * math.pi / 2 + 0.4
            b += star(90 + math.cos(a) * 48, 8 + math.sin(a) * 9, 7)
    return b


for f in range(8): save(f"spr_xmas_boss_{f}", 180, 188, f'<g transform="translate(0 16)">{boss(f)}</g>' if f != 7 else f'<g transform="translate(0 22)">{boss(7)}</g>')

# ---------- What gets thrown ----------
save("spr_xmas_snowball_0", 18, 18, '<circle cx="9" cy="9" r="7.6" fill="url(#ball)" stroke="#5a7ab0" stroke-width="1.6"/>')
save("spr_xmas_carrot_0", 40, 18, f'<path d="M6 3 Q2 9 6 15 L38 9 Z" fill="url(#carrot)" stroke="{INK}" stroke-width="1.8" stroke-linejoin="round"/><path d="M12 5 L13 9 M20 6.6 L21 10 M15 13 L16 11" stroke="#b84a10" stroke-width="1.5"/><path d="M6 9 L1 4 M6 9 L0 9 M6 9 L1 14" stroke="#2aa552" stroke-width="2.6" stroke-linecap="round"/>')
save("spr_xmas_icicle_0", 18, 44, '<path d="M2 2 H16 Q15 24 9 42 Q3 24 2 2 Z" fill="url(#ice)" stroke="#2f6da8" stroke-width="1.8" stroke-linejoin="round"/><path d="M6 6 Q6 18 8 28" stroke="#fff" stroke-width="2" fill="none" stroke-linecap="round"/>')
save("spr_xmas_flake_0", 16, 16, '<g stroke="#ffffff" stroke-width="1.6" stroke-linecap="round" fill="none">' + "".join(f'<g transform="rotate({k*60} 8 8)"><path d="M8 8 V1.4 M8 3.6 L6 2 M8 3.6 L10 2"/></g>' for k in range(6)) + "</g>")


# ---------- The big present (0 shut, 1 shaking / locked glow, 2 open) ----------
def present(f):
    box = f"""<rect x="10" y="38" width="76" height="54" rx="4" fill="url(#red)" stroke="{INK}" stroke-width="2.6"/><rect x="41" y="38" width="14" height="54" fill="url(#gold)"/>
    <g fill="#fff" opacity="0.5"><circle cx="24" cy="54" r="3"/><circle cx="30" cy="76" r="3"/><circle cx="68" cy="52" r="3"/><circle cx="74" cy="76" r="3"/></g>"""
    lid = f"""<rect x="5" y="26" width="86" height="16" rx="4" fill="url(#red)" stroke="{INK}" stroke-width="2.6"/><rect x="41" y="26" width="14" height="16" fill="url(#gold)" stroke="{INK}" stroke-width="1"/>
    <path d="M48 26 Q22 -4 18 12 Q18 25 48 26 Q78 25 78 12 Q74 -4 48 26 Z" fill="url(#gold)" stroke="{INK}" stroke-width="2.4"/><circle cx="48" cy="25" r="5.6" fill="url(#gold)" stroke="{INK}" stroke-width="2"/>"""
    if f == 2:
        rays = "".join(f'<path d="M48 40 L{48+x-7} -4 L{48+x+7} -4 Z" fill="#fff2a0" opacity="0.75"/>' for x in (-40, -20, 0, 20, 40))
        return rays + f'<ellipse cx="48" cy="38" rx="36" ry="8" fill="#fffbd0"/>' + box + f'<g transform="translate(58 4) rotate(24 24 20) scale(0.42)">{lid}</g>'
    if f == 1:
        return box + f'<g transform="rotate(-5 48 34) translate(0 -3)">{lid}</g>'
    return box + lid


for f in range(3): save(f"spr_xmas_present_{f}", 112, 96, f'<g transform="translate(8 2)">{present(f)}</g>')


# The presents of the snowboard race: the colour tells what's in it (as spr_xmas_item): 0 red, a snowball; 1 yellow, a gust of speed; 2 blue, a blizzard.
def racegift(f):
    return present(0).replace("url(#gold)", "#fff").replace("url(#red)", ("url(#red)", "url(#gold)", "#2f6fe8")[f])


for f in range(3): save(f"spr_xmas_racegift_{f}", 112, 96, f'<g transform="translate(8 2)">{racegift(f)}</g>')


# ---------- Doors ----------
def door(f):
    inner = '<path d="M8 64 V24 Q8 9 24 9 Q40 9 40 24 V64 Z" fill="#8a4a20" stroke="#2a1a30" stroke-width="2"/><path d="M16 12 V62 M24 9 V62 M32 12 V62" stroke="#5e2e10" stroke-width="1.6"/><rect x="18" y="38" width="12" height="11" rx="2" fill="url(#gold)" stroke="#2a1a30" stroke-width="1.6"/><path d="M20.5 38 V34 a3.5 3.5 0 0 1 7 0 V38" stroke="#2a1a30" stroke-width="2" fill="none"/>'
    if f: inner = '<path d="M8 64 V24 Q8 9 24 9 Q40 9 40 24 V64 Z" fill="#ffe9a0" stroke="#2a1a30" stroke-width="2"/><circle cx="24" cy="38" r="22" fill="url(#glow)"/>' + star(24, 38, 9)
    wreath = "".join(f'<circle cx="{24+math.cos(k*math.pi/5)*8:.1f}" cy="{22+math.sin(k*math.pi/5)*8:.1f}" r="3.7" fill="{"#1c8a46" if k%2 else "#2fb45c"}"/>' for k in range(10)) + '<circle cx="17" cy="19" r="1.8" fill="#ff4a5a"/><circle cx="31" cy="25" r="1.8" fill="#ff4a5a"/><circle cx="27" cy="15" r="1.8" fill="#ff4a5a"/><path d="M24 30 l-5 5 l1 -6 z M24 30 l5 5 l-1 -6 z" fill="#e2283c"/>'
    return f"""<path d="M3 64 V24 Q3 3 24 3 Q45 3 45 24 V64 Z" fill="#c43a44" stroke="{INK}" stroke-width="2"/>
    {"".join(f'<circle cx="{24+math.cos(a)*18.4:.1f}" cy="{24+math.sin(a)*17:.1f}" r="1.7" fill="#fff"/>' for a in [math.pi + k*math.pi/6 for k in range(7)])}
    {inner}{wreath if not f else ""}<path d="M1 14 Q6 0 24 0 Q42 0 47 14 Q42 9 38 12 Q32 6 26 10 Q20 5 14 11 Q8 8 1 14 Z" fill="url(#snow)" stroke="#8fb4dc" stroke-width="1"/>"""


for f in range(2): save(f"spr_xmas_door_{f}", 48, 64, door(f))


def portal(f):
    swirl = "".join(f'<path d="M36 {52} m0 0 q{math.cos(a)*18:.1f} {math.sin(a)*18:.1f} {math.cos(a+1)*24:.1f} {math.sin(a+1)*30:.1f}" stroke="#fff" stroke-width="2.4" fill="none" opacity="0.8" stroke-linecap="round"/>' for a in [f*0.52 + k*math.pi*2/5 for k in range(5)])
    stripes = "".join(f'<circle cx="{36+math.cos(math.pi+k*math.pi/8)*30:.1f}" cy="{36+math.sin(math.pi+k*math.pi/8)*30:.1f}" r="4.6" fill="{"#fff" if k%2 else "#e2283c"}"/>' for k in range(9)) + "".join(f'<rect x="{x}" y="{40+k*9}" width="9" height="9" fill="{"#fff" if k%2 else "#e2283c"}"/>' for x in (1.5, 61.5) for k in range(6))
    return f"""<path d="M8 94 V36 Q8 8 36 8 Q64 8 64 36 V94 Z" fill="url(#magic)"/><g>{swirl}</g><path d="M6 94 V36 Q6 6 36 6 Q66 6 66 36 V94" stroke="{INK}" stroke-width="13" fill="none"/>{stripes}{star(36, 8, 9)}"""


for f in range(4): save(f"spr_xmas_portal_{f}", 72, 94, portal(f))


# ---------- Decorations ----------
def tree(w, h, tiers, lit, snowy=True, seed=1):
    random.seed(seed)
    cx = w / 2; s = f'<rect x="{cx-w*0.07:.1f}" y="{h*0.86:.1f}" width="{w*0.14:.1f}" height="{h*0.14:.1f}" fill="#7a4a24" stroke="{INK}" stroke-width="1.8"/>'
    top = h * 0.09; bot = h * 0.9
    baub = ""
    cols = ["#ff4a5a", "#ffd84a", "#5ab8ff", "#ff8ad8", "#b98cff", "#ff9a3a"]
    for t in reversed(range(tiers)):
        y0 = top + (bot - top) * (t / tiers) * 0.86; y1 = top + (bot - top) * ((t + 1) / tiers)
        hw = w * 0.47 * (0.36 + 0.64 * (t + 1) / tiers)
        n = 4 + t
        p = f"M{cx} {y0:.1f} L{cx+hw:.1f} {y1:.1f} "
        for k in range(n):
            xa = cx + hw - 2 * hw * (k + 0.5) / n; xb = cx + hw - 2 * hw * (k + 1) / n
            p += f"Q{xa:.1f} {y1 + h*0.035:.1f} {xb:.1f} {y1:.1f} "
        s += f'<path d="{p}Z" fill="url(#fir)" stroke="#0a3a24" stroke-width="{max(1.6, w/110):.1f}" stroke-linejoin="round"/>'
        if snowy:
            s += f'<path d="M{cx} {y0:.1f} L{cx+hw*0.5:.1f} {(y0+(y1-y0)*0.5):.1f} Q{cx+hw*0.3:.1f} {(y0+(y1-y0)*0.42):.1f} {cx+hw*0.14:.1f} {(y0+(y1-y0)*0.56):.1f} Q{cx-hw*0.1:.1f} {(y0+(y1-y0)*0.36):.1f} {cx-hw*0.24:.1f} {(y0+(y1-y0)*0.54):.1f} Q{cx-hw*0.36:.1f} {(y0+(y1-y0)*0.4):.1f} {cx-hw*0.5:.1f} {(y0+(y1-y0)*0.5):.1f} Z" fill="url(#snow)"/>'
        if lit:
            m = 3 + t * 2
            r = max(2.2, w / 60)
            for k in range(m):
                q = (k + 0.5) / m * 2 - 1
                x = cx + q * hw * 0.8; y = y1 - (y1 - y0) * 0.16 + (1 - q * q) * h * 0.02 - abs(q) * 2
                c = cols[(k + t * 2) % 6]
                if lit == 2: baub += f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r*2.6:.1f}" fill="{c}" opacity="0.32"/>'
                baub += f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r:.1f}" fill="{c if lit == 2 else c}" stroke="{INK}" stroke-width="0.8"/><circle cx="{x-r*0.3:.1f}" cy="{y-r*0.3:.1f}" r="{r*0.3:.1f}" fill="#fff"/>'
    s += baub
    if lit: s += (f'<circle cx="{cx}" cy="{top}" r="{w*0.16:.1f}" fill="url(#glow)"/>' if lit == 2 else "") + star(cx, top, w * 0.075 + 3)
    return s


save("spr_xmas_tree_0", 72, 100, tree(72, 100, 3, 1))
save("spr_xmas_pine_0", 72, 100, tree(72, 100, 3, 0, seed=2))
save("spr_xmas_bigtree_0", 260, 380, tree(260, 380, 5, 1))
save("spr_xmas_bigtree_1", 260, 380, tree(260, 380, 5, 2))


def house():
    roof = f'<path d="M4 84 L96 8 L188 84 L176 94 L96 28 L16 94 Z" fill="url(#snow)" stroke="{INK}" stroke-width="2.4" stroke-linejoin="round"/>'
    candies = "".join(f'<circle cx="{24+k*16}" cy="{(88 - (k if k < 5 else 9-k)*13.4):.1f}" r="5" fill="{["#ff4a5a","#ffd84a","#5ab8ff","#4fd36a","#ff8ad8"][k%5]}" stroke="{INK}" stroke-width="1.4"/>' for k in range(10))
    win = lambda x: f'<rect x="{x}" y="100" width="30" height="28" rx="3" fill="#ffe58a" stroke="{INK}" stroke-width="2"/><path d="M{x+15} 100 V128 M{x} 114 H{x+30}" stroke="#fff" stroke-width="2.6"/><path d="M{x-3} 130 H{x+33}" stroke="#fff" stroke-width="5" stroke-linecap="round"/>'
    return f"""<path d="M22 80 L96 20 L170 80 V160 H22 Z" fill="url(#ginger)" stroke="{INK}" stroke-width="2.4"/>
    <path d="M26 156 q6 -6 12 0 q6 -6 12 0 q6 -6 12 0 q6 -6 12 0 M118 156 q6 -6 12 0 q6 -6 12 0 q6 -6 12 0 q6 -6 12 0" stroke="#fff" stroke-width="3" fill="none"/>
    {win(34)}{win(128)}<path d="M80 160 V116 Q80 102 96 102 Q112 102 112 116 V160 Z" fill="#7a3c14" stroke="#fff" stroke-width="3"/><circle cx="106" cy="134" r="2.6" fill="url(#gold)"/>
    <circle cx="96" cy="62" r="11" fill="#fff" stroke="#e2283c" stroke-width="4"/><path d="M96 56 V62 H101" stroke="{INK}" stroke-width="2" fill="none"/>{roof}{candies}"""


save("spr_xmas_house_0", 192, 162, house())
save("spr_xmas_cane_0", 34, 76, f'<path d="M10 74 V22 Q10 6 20 6 Q30 6 30 18" stroke="{INK}" stroke-width="10" fill="none" stroke-linecap="round"/><path d="M10 74 V22 Q10 6 20 6 Q30 6 30 18" stroke="#fff" stroke-width="6.6" fill="none" stroke-linecap="round"/><path d="M10 74 V22 Q10 6 20 6 Q30 6 30 18" stroke="#e2283c" stroke-width="6.6" fill="none" stroke-dasharray="6 7"/>')
save("spr_xmas_lamp_0", 44, 104, f'<circle cx="22" cy="22" r="22" fill="url(#glow)" opacity="0.9"/><path d="M22 34 V100" stroke="{INK}" stroke-width="7"/><path d="M22 34 V100" stroke="#3a4a6a" stroke-width="3.6"/><rect x="13" y="97" width="18" height="6" rx="2" fill="#3a4a6a" stroke="{INK}" stroke-width="1.6"/><path d="M14 14 H30 L27 34 H17 Z" fill="#fff2a0" stroke="{INK}" stroke-width="2"/><path d="M11 14 L22 5 L33 14 Z" fill="url(#snow)" stroke="{INK}" stroke-width="2" stroke-linejoin="round"/><path d="M12 48 Q22 56 32 48" stroke="#1c8a46" stroke-width="5" fill="none"/><path d="M22 52 l-6 6 v-8 z M22 52 l6 6 v-8 z" fill="#e2283c" stroke="{INK}" stroke-width="1"/>')
save("spr_xmas_mistletoe_0", 40, 44, f'<path d="M20 0 V12" stroke="#c49a4a" stroke-width="2"/><path d="M20 14 Q8 14 4 30 Q16 32 20 16 Q24 32 36 30 Q32 14 20 14 Z" fill="url(#green)" stroke="{INK}" stroke-width="1.7"/><path d="M20 16 Q14 28 20 38 Q26 28 20 16 Z" fill="url(#green)" stroke="{INK}" stroke-width="1.7"/><circle cx="16" cy="18" r="4" fill="url(#ball)" stroke="{INK}" stroke-width="1.3"/><circle cx="24" cy="18" r="4" fill="url(#ball)" stroke="{INK}" stroke-width="1.3"/><circle cx="20" cy="23" r="4" fill="url(#ball)" stroke="{INK}" stroke-width="1.3"/><path d="M20 12 l-9 -6 v9 z M20 12 l9 -6 v9 z" fill="#e2283c" stroke="{INK}" stroke-width="1.4"/>')
save("spr_xmas_bell_0", 32, 36, f'<circle cx="16" cy="31" r="4" fill="#a8661a" stroke="{INK}" stroke-width="1.6"/><path d="M4 28 Q8 24 8 16 Q8 6 16 6 Q24 6 24 16 Q24 24 28 28 Z" fill="url(#gold)" stroke="{INK}" stroke-width="2" stroke-linejoin="round"/><circle cx="16" cy="4.4" r="2.8" fill="none" stroke="{INK}" stroke-width="1.8"/><path d="M12 12 Q11 18 10 23" stroke="#fff" stroke-width="2" fill="none" stroke-linecap="round" opacity="0.8"/>')
save("spr_xmas_sign_0", 76, 54, f'<path d="M38 26 V54" stroke="{INK}" stroke-width="8"/><path d="M38 26 V54" stroke="#8a5a2c" stroke-width="4.6"/><rect x="4" y="6" width="68" height="30" rx="3" fill="#b87c40" stroke="{INK}" stroke-width="2.2"/><path d="M8 16 H68 M8 26 H68" stroke="#8a5a2c" stroke-width="1.3"/><path d="M2 8 Q8 1 16 4 Q26 -1 38 3 Q52 -1 60 4 Q70 1 74 8 Q66 11 60 8 Q50 13 40 8 Q28 13 18 8 Q8 12 2 8 Z" fill="url(#snow)" stroke="#8fb4dc" stroke-width="1"/>')
save("spr_xmas_chimney_0", 64, 72, f'<rect x="4" y="12" width="56" height="60" fill="#b84a3a" stroke="{INK}" stroke-width="2.2"/>' + "".join(f'<path d="M4 {24+k*12} H60" stroke="#7a2418" stroke-width="1.8"/>' + "".join(f'<path d="M{x + (k%2)*9} {12+k*12} V{24+k*12}" stroke="#7a2418" stroke-width="1.8"/>' for x in (14, 32, 48)) for k in range(5)) + f'<path d="M0 14 Q4 2 16 5 Q30 0 40 4 Q56 0 64 14 Q58 20 50 15 Q42 21 32 15 Q22 22 14 15 Q6 20 0 14 Z" fill="url(#snow)" stroke="#8fb4dc" stroke-width="1.2"/>')
save("spr_xmas_snowman_0", 54, 74, f'<circle cx="27" cy="55" r="18" fill="url(#ball)" stroke="{INK}" stroke-width="1.8"/><path d="M12 38 L1 28 M42 38 L53 26" stroke="#7a4a24" stroke-width="3" stroke-linecap="round"/><circle cx="27" cy="29" r="13" fill="url(#ball)" stroke="{INK}" stroke-width="1.8"/><circle cx="23" cy="26" r="2" /><circle cx="33" cy="26" r="2"/><path d="M28 29 L42 32 L28 34 Z" fill="url(#carrot)" stroke="{INK}" stroke-width="1.2"/><path d="M21 35 q6 5 12 0" stroke="{INK}" stroke-width="1.8" fill="none"/><path d="M14 39 Q27 47 40 39" stroke="#5a6cf0" stroke-width="5" fill="none"/><circle cx="27" cy="50" r="2"/><circle cx="27" cy="58" r="2"/><path d="M15 18 H39 M19 17 V3 H35 V17 Z" stroke="{INK}" stroke-width="3" fill="#3a3050" stroke-linecap="round"/><path d="M19 13 H35" stroke="#ffd84a" stroke-width="3"/>')
save("spr_xmas_gifts_0", 60, 40, f'<rect x="4" y="14" width="26" height="25" rx="2" fill="#5ab8ff" stroke="{INK}" stroke-width="1.8"/><path d="M17 14 V39 M4 25 H30" stroke="#fff" stroke-width="4"/><path d="M17 14 q-10 -11 -10 -4 q1 4 10 4 q9 0 10 -4 q0 -7 -10 4" fill="#fff" stroke="{INK}" stroke-width="1.3"/><rect x="28" y="22" width="28" height="17" rx="2" fill="#4fd36a" stroke="{INK}" stroke-width="1.8"/><path d="M42 22 V39" stroke="#e2283c" stroke-width="4.4"/><path d="M42 22 q-10 -10 -10 -3 q1 3 10 3 q9 0 10 -3 q0 -7 -10 3" fill="#e2283c" stroke="{INK}" stroke-width="1.3"/>')


def sleigh(f):
    def deer(x, k, red):
        g = (4, -4)[(f + k) % 2]
        legs = f'<path d="M{x+6} 46 L{x+2-g} 58 M{x+10} 46 L{x+10+g} 58 M{x+24} 46 L{x+24-g} 58 M{x+28} 46 L{x+32+g} 57" stroke="#6a3c18" stroke-width="3" stroke-linecap="round"/>'
        return legs + f'<ellipse cx="{x+17}" cy="40" rx="15" ry="8.4" fill="#a8683a" stroke="{INK}" stroke-width="1.6"/><path d="M{x+27} 38 L{x+32} 24 L{x+40} 26 L{x+34} 42 Z" fill="#a8683a" stroke="{INK}" stroke-width="1.6"/><ellipse cx="{x+39}" cy="24" rx="8" ry="5.4" fill="#b87848" stroke="{INK}" stroke-width="1.6"/><path d="M{x+34} 19 L{x+30} 8 M{x+32} 13 L{x+26} 10 M{x+37} 18 L{x+38} 7 M{x+37.5} 12 L{x+43} 8" stroke="#6a3c18" stroke-width="2" stroke-linecap="round"/><circle cx="{x+46}" cy="24" r="{3.6 if red else 2}" fill="{"#ff2a3a" if red else "#2a1a30"}"/>{f"<circle cx={chr(34)}{x+46}{chr(34)} cy={chr(34)}24{chr(34)} r={chr(34)}8{chr(34)} fill={chr(34)}#ff4a5a{chr(34)} opacity={chr(34)}0.35{chr(34)}/>" if red else ""}<circle cx="{x+39}" cy="22" r="1.4" fill="#111"/><path d="M{x+24} 34 L{x+30} 42" stroke="#e2283c" stroke-width="3"/>'
    return f"""<path d="M92 40 Q150 48 236 36" stroke="#e2283c" stroke-width="2" fill="none"/>{deer(116, 0, False)}{deer(182, 1, True)}
    <path d="M14 26 Q2 26 4 10 Q8 4 14 12 Q18 24 36 26 H72 Q88 26 92 14 Q98 40 84 52 H26 Q12 48 14 26 Z" fill="url(#red)" stroke="{INK}" stroke-width="2.2"/><path d="M14 30 Q40 36 90 28" stroke="url(#gold)" stroke-width="3.4" fill="none"/>
    <path d="M10 64 H86 Q100 64 100 54 M28 52 V64 M74 52 V64" stroke="{INK}" stroke-width="5" fill="none" stroke-linecap="round"/><path d="M10 64 H86 Q100 64 100 54 M28 52 V64 M74 52 V64" stroke="url(#gold)" stroke-width="2.6" fill="none" stroke-linecap="round"/>
    <path d="M12 26 Q6 0 28 2 Q46 4 42 26 Z" fill="#8a5a2c" stroke="{INK}" stroke-width="1.8"/><rect x="20" y="-1" width="11" height="9" fill="#5ab8ff" stroke="{INK}" stroke-width="1.4"/><circle cx="37" cy="6" r="4.6" fill="#ffd84a" stroke="{INK}" stroke-width="1.4"/>
    <path d="M50 27 Q48 8 62 8 Q76 9 76 27 Z" fill="url(#red)" stroke="{INK}" stroke-width="1.8"/><path d="M72 18 L{84} {(8, 14)[f]}" stroke="{INK}" stroke-width="7" stroke-linecap="round"/><path d="M72 18 L{84} {(8, 14)[f]}" stroke="#e2283c" stroke-width="4" stroke-linecap="round"/><circle cx="{85}" cy="{(7, 13)[f]}" r="3.4" fill="#fff" stroke="{INK}" stroke-width="1.2"/>
    <circle cx="64" cy="2" r="8" fill="#ffcf9e" stroke="{INK}" stroke-width="1.6"/><path d="M57 3 Q58 18 67 17 Q74 14 72 4 Q66 8 57 3 Z" fill="#fff" stroke="{INK}" stroke-width="1.3"/><circle cx="67" cy="0" r="1.3" fill="#111"/><circle cx="71" cy="2.6" r="2" fill="#ff8a7a"/>
    <path d="M56 -3 Q56 -14 66 -14 Q54 -18 50 -6 Z" fill="url(#red)" stroke="{INK}" stroke-width="1.5"/><path d="M56 -4 Q56 -14 64 -13 Q72 -12 72 -4 Z" fill="url(#red)" stroke="{INK}" stroke-width="1.5"/><rect x="54" y="-6" width="20" height="5" rx="2.5" fill="#fff" stroke="{INK}" stroke-width="1.2"/><circle cx="50" cy="-5" r="3.2" fill="#fff" stroke="{INK}" stroke-width="1.1"/>"""


for f in range(2): save(f"spr_xmas_sleigh_{f}", 236, 90, f'<g transform="translate(2 20)">{sleigh(f)}</g>')

# ---------- Scenery (each repeats every 1024 pixels) ----------
random.seed(24)


def ridge(base, amp, waves, step=16):
    return [(x, base - sum(a * math.sin(x / 1024 * 2 * math.pi * k + p) for k, a, p in waves)) for x in range(0, 1025, step)]


def hill(pts, h, fill, edge=None):
    d = "M0 %d " % h + " ".join(f"L{x} {y:.1f}" for x, y in pts) + f" L1024 {h} Z"
    s = f'<path d="{d}" fill="{fill}"/>'
    if edge: s += '<path d="M' + " L".join(f"{x} {y:.1f}" for x, y in pts) + f'" stroke="{edge}" stroke-width="4" fill="none"/>'
    return s


def mountains():
    s = ""
    peaks = [(80, 60, 190), (290, 20, 230), (520, 74, 170), (720, 6, 240), (930, 50, 200)]
    for (x, y, hw) in peaks:
        for ox in (-1024, 0, 1024):
            cx = x + ox
            s += f'<path d="M{cx-hw} 262 L{cx} {y} L{cx+hw} 262 Z" fill="#6f8fd0"/><path d="M{cx} {y} L{cx+hw} 262 H{cx+hw*0.1:.0f} Z" fill="#5674b8"/>'
            q = 0.34
            y2 = y + (262 - y) * q
            s += f'<path d="M{cx} {y} L{cx-hw*q:.0f} {y2:.0f} L{cx-hw*q*0.55:.0f} {y2-12:.0f} L{cx-hw*q*0.2:.0f} {y2+14:.0f} L{cx+hw*q*0.25:.0f} {y2-10:.0f} L{cx+hw*q*0.6:.0f} {y2+10:.0f} L{cx+hw*q:.0f} {y2:.0f} Z" fill="#f2f8ff"/>'
    return s + '<rect x="0" y="236" width="1024" height="26" fill="#86a4dc" opacity="0.6"/>'


save("spr_xmas_bg_far_0", 1024, 260, mountains())


def village():
    pts = ridge(92, 0, [(1, 18, 0.6), (3, 9, 1.2), (5, 4, 2.0)])
    s = hill(pts, 200, "#a9c6ee", "#e6f2ff")
    ys = dict(pts)
    for x in range(20, 1024, 52):
        xx = x + random.randint(-10, 10); y = ys[(xx // 16) * 16]
        sc = random.uniform(0.7, 1.15)
        s += f'<g transform="translate({xx} {y+6:.0f}) scale({sc:.2f})"><path d="M0 -62 L17 -30 H9 L22 0 H-22 L-9 -30 H-17 Z" fill="#3f7a94"/><path d="M0 -62 L10 -43 L4 -46 L0 -40 L-4 -46 L-10 -43 Z M-9 -30 L-2 -26 L4 -30 L9 -28 L4 -34 H-6 Z" fill="#eaf5ff"/></g>'
    for x in (150, 380, 610, 880):
        y = ys[(x // 16) * 16] + 22
        s += f'<g transform="translate({x} {y:.0f})"><rect x="-22" y="-28" width="44" height="30" fill="#7a5a8a"/><path d="M-29 -26 L0 -50 L29 -26 Z" fill="#f4faff"/><rect x="-14" y="-20" width="10" height="10" fill="#ffe27a"/><rect x="5" y="-20" width="10" height="10" fill="#ffe27a"/><rect x="12" y="-52" width="7" height="14" fill="#6a4a78"/></g>'
    return s + hill(ridge(150, 0, [(2, 14, 0.2), (3, 8, 2.4)]), 200, "#c6dcf8", "#ffffff")


save("spr_xmas_bg_near_0", 1024, 200, village())


# ---------- The two-snake sleigh at the top of the snow slide (0: behind the snakes, 1: in front of them) ----------
def sled(f):
    if f == 0:
        return f"""<path d="M14 40 Q0 34 6 14 Q12 4 20 16 Q26 34 40 40 Z" fill="#8e1024" stroke="{INK}" stroke-width="2.2"/>
        <path d="M20 40 H134 L128 60 H26 Z" fill="#8e1024" stroke="{INK}" stroke-width="2"/><path d="M34 34 Q50 24 66 34 V46 H34 Z M82 34 Q98 24 114 34 V46 H82 Z" fill="url(#green)" stroke="{INK}" stroke-width="1.8"/>"""
    return f"""<path d="M12 42 Q50 52 104 46 Q128 42 134 24 Q138 12 148 18 Q156 26 146 34 Q143 40 140 48 Q134 68 116 68 H34 Q14 66 12 42 Z" fill="url(#red)" stroke="{INK}" stroke-width="2.4"/>
    <path d="M16 48 Q54 58 108 52 Q132 48 139 32" stroke="url(#gold)" stroke-width="3.6" fill="none"/>
    <path d="M12 82 H122 Q152 82 156 60 M38 68 V82 M108 68 V82" stroke="{INK}" stroke-width="6.4" fill="none" stroke-linecap="round"/><path d="M12 82 H122 Q152 82 156 60 M38 68 V82 M108 68 V82" stroke="url(#gold)" stroke-width="3.4" fill="none" stroke-linecap="round"/>
    {star(74, 61, 7)}<circle cx="46" cy="60" r="2.6" fill="#fff"/><circle cx="102" cy="60" r="2.6" fill="#fff"/>"""


for f in range(2): save(f"spr_xmas_sled_{f}", 164, 90, sled(f))

# ---------- The big tree without its ornaments (the third picture of spr_xmas_bigtree) ----------
save("spr_xmas_bigtree_2", 260, 380, tree(260, 380, 5, 0))

# ---------- Ornaments, the five the tree is missing ----------
for f, (a, b) in enumerate((("#ff8a94", "#c8102e"), ("#fff2a0", "#e59a12"), ("#a8e0ff", "#1f78d0"), ("#ffc4ee", "#d03aa4"), ("#dcc4ff", "#7a3ad0"))):
    save(f"spr_xmas_ornament_{f}", 30, 36, f"""<radialGradient id="orn{f}" cx="0.35" cy="0.3" r="0.8"><stop offset="0" stop-color="#fff"/><stop offset="0.3" stop-color="{a}"/><stop offset="1" stop-color="{b}"/></radialGradient>
    <circle cx="15" cy="3.6" r="2.6" fill="none" stroke="{INK}" stroke-width="1.8"/><rect x="10.5" y="5.5" width="9" height="5" rx="1.5" fill="url(#gold)" stroke="{INK}" stroke-width="1.4"/>
    <circle cx="15" cy="22" r="12" fill="url(#orn{f})" stroke="{INK}" stroke-width="1.8"/><path d="M4 21 Q9 26 15 21 Q21 16 26 21" stroke="#fff" stroke-width="2.4" fill="none" opacity="0.85"/>""")


# ---------- The Proud Wyverns, made of ice (0 to 2 fly, 3 and 4 swing the tail to parry) ----------
def wyvern(f):
    wy = (6, 40, 34, 14, 30)[f]
    my = wy + 18
    flip = ' transform="translate(0 134) scale(1 -1)"' if f == 2 else ""        # (the wings down)
    def wing(dx, dy, fill, op):
        return f'<path d="M{96+dx} {62+dy} L{74+dx} {wy+dy} L{26+dx} {my+dy} Q{44+dx} {(my+66)/2+dy:.0f} {42+dx} {(my+70)/2+14+dy:.0f} Q{58+dx} {(wy+74)/2+8+dy:.0f} {60+dx} {74+dy} Q{72+dx} {66+dy} {78+dx} {76+dy} Z" fill="{fill}" stroke="#2f6da8" stroke-width="2.2" stroke-linejoin="round" opacity="{op}"/><path d="M{74+dx} {wy+dy} L{60+dx} {74+dy} M{74+dx} {wy+dy} L{42+dx} {(my+70)/2+14+dy:.0f} M{74+dx} {wy+dy} L{94+dx} {62+dy}" stroke="#eafaff" stroke-width="2.4" stroke-linecap="round" opacity="0.9"/>'
    if f < 3:
        t = (0, 4, -3)[f]
        tail = f"M68 78 Q40 90 24 {74+t} Q12 {62+t} 20 {52+t}"
        spade = f'<path d="M20 {54+t} L8 {50+t} L18 {32+t} L32 {46+t} Z" fill="url(#ice)" stroke="#2f6da8" stroke-width="2" stroke-linejoin="round"/>'
    elif f == 3:
        tail = "M68 80 Q44 104 66 116 Q84 122 100 112"
        spade = '<path d="M96 116 L100 100 L122 104 L112 122 Z" fill="url(#ice)" stroke="#2f6da8" stroke-width="2.4" stroke-linejoin="round"/>'
    else:
        tail = "M68 80 Q60 118 104 118 Q138 116 146 92"
        spade = '<path d="M140 98 L134 78 L154 62 L164 88 Z" fill="url(#ice)" stroke="#2f6da8" stroke-width="2.4" stroke-linejoin="round"/><path d="M104 126 Q146 126 164 96" stroke="#fff" stroke-width="3" fill="none" opacity="0.7" stroke-linecap="round"/>'
    return f"""<g{flip}>{wing(16, -4, "#6fb6e4", 0.85)}</g>
    <path d="{tail}" stroke="#2f6da8" stroke-width="13" fill="none" stroke-linecap="round"/><path d="{tail}" stroke="#8fd4f6" stroke-width="8.6" fill="none" stroke-linecap="round"/>{spade}
    <path d="M62 74 Q70 56 98 58 Q116 58 118 40 L134 44 Q136 72 116 84 Q88 98 66 86 Z" fill="url(#ice)" stroke="#2f6da8" stroke-width="2.4" stroke-linejoin="round"/>
    <path d="M124 52 Q126 70 110 80 Q92 88 76 84" stroke="#fff" stroke-width="4" fill="none" stroke-linecap="round" opacity="0.8"/><path d="M80 66 L90 62 M92 66 L104 63 M112 56 L118 48" stroke="#fff" stroke-width="2.2" stroke-linecap="round"/>
    <path d="M86 88 L84 100 L78 104 M84 100 L90 106 M100 86 L100 99 L94 105 M100 99 L106 104" stroke="#2f6da8" stroke-width="4" stroke-linecap="round" fill="none"/>
    <path d="M116 30 L104 10 L124 22 Z M128 24 L124 4 L138 20 Z" fill="#eafaff" stroke="#2f6da8" stroke-width="1.8" stroke-linejoin="round"/>
    <path d="M114 42 Q112 22 132 20 Q142 20 148 26 L164 26 Q168 32 160 36 L146 40 Q136 50 122 48 Z" fill="url(#ice)" stroke="#2f6da8" stroke-width="2.4" stroke-linejoin="round"/>
    <path d="M144 37 L160 33" stroke="#2f6da8" stroke-width="1.8"/><circle cx="160" cy="28.6" r="1.4" fill="#2f6da8"/>
    {'<path d="M130 31 Q135 27 141 31" stroke="#173a6a" stroke-width="2.8" fill="none" stroke-linecap="round"/>' if f < 3 else '<ellipse cx="136" cy="30" rx="4.6" ry="4" fill="#fff" stroke="#173a6a" stroke-width="1.4"/><circle cx="138" cy="30" r="2" fill="#173a6a"/>'}
    <path d="M127 25 L142 24" stroke="#173a6a" stroke-width="2.6" stroke-linecap="round"/>
    <path d="M120 58 q8 3 14 -4" stroke="url(#gold)" stroke-width="4" fill="none"/><g{flip}>{wing(0, 0, "url(#ice)", 0.92)}</g>"""


for f in range(5): save(f"spr_xmas_wyvern_{f}", 172, 130, f'<g transform="translate(2 0)">{wyvern(f)}</g>')

# ---------- The snowball cannon: its carriage, and the barrel that turns on it ----------
save("spr_xmas_cannon_0", 96, 52, f'<path d="M6 44 L30 12 H64 L90 44 Z" fill="#7a4a24" stroke="{INK}" stroke-width="2.4" stroke-linejoin="round"/><path d="M20 34 H76" stroke="#5e3416" stroke-width="3"/>' + "".join(f'<circle cx="{x}" cy="37" r="13" fill="url(#red)" stroke="{INK}" stroke-width="2.4"/><circle cx="{x}" cy="37" r="7" fill="#fff" stroke="{INK}" stroke-width="1.6"/><path d="M{x} 25 V49 M{x-12} 37 H{x+12}" stroke="{INK}" stroke-width="1.8"/><circle cx="{x}" cy="37" r="3" fill="url(#gold)"/>' for x in (24, 72)))
save("spr_xmas_barrel_0", 104, 48, f"""<clipPath id="brl"><path d="M14 8 Q2 10 2 24 Q2 38 14 40 L84 36 V12 Z"/></clipPath><path d="M14 8 Q2 10 2 24 Q2 38 14 40 L84 36 V12 Z" fill="#fff"/>
<g clip-path="url(#brl)">{"".join(f'<path d="M{k} 44 L{k+16} 4 H{k+28} L{k+12} 44 Z" fill="#e2283c"/>' for k in range(-20, 90, 24))}<path d="M4 14 L84 15" stroke="#fff" stroke-width="5" opacity="0.5"/><path d="M4 36 L84 33" stroke="#5a1026" stroke-width="6" opacity="0.25"/></g>
<path d="M14 8 Q2 10 2 24 Q2 38 14 40 L84 36 V12 Z" fill="none" stroke="{INK}" stroke-width="2.6"/><rect x="82" y="6" width="16" height="36" rx="5" fill="url(#green)" stroke="{INK}" stroke-width="2.4"/><ellipse cx="97" cy="24" rx="4" ry="13" fill="#1a1024"/><rect x="30" y="8" width="8" height="32" rx="3" fill="url(#gold)" stroke="{INK}" stroke-width="1.8"/>""")


# ---------- DREADNOSE, the evil reindeer ----------
# 0, 1 stand; 2, 3 gallop; 4 head down to charge; 5 leap; 6 dizzy; 7 asleep; 8 howls, his nose alight.
# Built from joints: each part is a tapered curve; the parts of a group get one outline round them all.
DN_INK = "#140c22"


def taper(pts, widths, n=9):
    """The outline of a smooth curve through pts, as wide as widths at each of them (round ends)."""
    P, R = [], []
    q = [pts[0]] + list(pts) + [pts[-1]]
    for i in range(len(pts) - 1):
        p0, p1, p2, p3 = q[i:i + 4]
        for k in range(n + (i == len(pts) - 2)):
            t = k / n
            P.append(tuple(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3) for a, b, c, d in zip(p0, p1, p2, p3)))
            e = t * t * (3 - 2 * t); R.append((widths[i] * (1 - e) + widths[i + 1] * e) / 2)
    left, right = [], []
    for i, (x, y) in enumerate(P):
        a, b = P[max(0, i - 1)], P[min(len(P) - 1, i + 1)]
        L = math.hypot(b[0] - a[0], b[1] - a[1]) or 1; nx, ny = (b[1] - a[1]) / L, -(b[0] - a[0]) / L
        left.append((x + nx * R[i], y + ny * R[i])); right.append((x - nx * R[i], y - ny * R[i]))
    f = lambda v: " ".join(f"{x:.1f} {y:.1f}" for x, y in v)
    r0, r1 = R[0], R[-1]
    return f"M{f(left)} A{r1:.1f} {r1:.1f} 0 0 1 {f(right[::-1][:1])} L{f(right[::-1])} A{r0:.1f} {r0:.1f} 0 0 1 {f(left[:1])} Z"


def group(parts, fill, ink=2.6):
    """Paths with one outline round all of them together."""
    return "".join(f'<path d="{d}" fill="{DN_INK}" stroke="{DN_INK}" stroke-width="{ink * 2}" stroke-linejoin="round"/>' for d in parts) + "".join(f'<path d="{d}" fill="{fill}"/>' for d in parts)


def lock(x, y, deg, length, w):
    """A pointed, slightly curled lock of fur, from (x, y) towards deg (90: down)."""
    a = math.radians(deg); ux, uy = math.cos(a), math.sin(a); nx, ny = -uy, ux
    p = lambda s, t: f"{x + ux * s + nx * t:.1f} {y + uy * s + ny * t:.1f}"
    return f"M{p(-w * .3, -w * .5)} Q{p(length * .5, -w * .75)} {p(length, w * .25)} Q{p(length * .45, w * .55)} {p(-w * .3, w * .5)} Z"


def dreadnose(f):
    legs = {   # hip, stifle, hock, fetlock: rear near, rear far; shoulder, knee, shin, fetlock: front near, front far
        0: [[(72, 124), (82, 148), (62, 168), (66, 189)], [(88, 122), (98, 148), (82, 168), (86, 189)], [(136, 126), (141, 152), (138, 171), (138, 189)], [(150, 124), (160, 150), (157, 171), (157, 189)]],
        2: [[(68, 116), (54, 138), (35, 146), (22, 162)], [(80, 116), (70, 142), (51, 153), (40, 171)], [(138, 120), (164, 138), (184, 150), (201, 164)], [(150, 116), (180, 128), (201, 134), (221, 145)]],
        3: [[(72, 120), (94, 142), (98, 162), (116, 177)], [(84, 118), (106, 138), (116, 157), (134, 168)], [(136, 124), (148, 148), (130, 162), (112, 171)], [(148, 120), (166, 142), (150, 160), (133, 163)]],
        4: [[(66, 122), (72, 148), (48, 166), (50, 189)], [(82, 120), (90, 148), (72, 168), (75, 189)], [(136, 134), (148, 157), (139, 173), (141, 189)], [(150, 130), (174, 145), (171, 165), (156, 176)]],
        5: [[(66, 132), (58, 152), (36, 160), (22, 178)], [(80, 132), (78, 155), (58, 167), (46, 185)], [(140, 114), (166, 124), (166, 144), (151, 154)], [(152, 108), (182, 112), (187, 132), (174, 144)]],
        6: [[(70, 126), (60, 150), (44, 169), (39, 189)], [(86, 124), (96, 148), (88, 169), (97, 189)], [(134, 132), (126, 156), (122, 173), (113, 189)], [(150, 130), (167, 153), (169, 173), (178, 189)]],
    }
    legs[1] = [[(x, y + (2 if i == 0 else 1 if i == 1 else 0)) for i, (x, y) in enumerate(l)] for l in legs[0]]; legs[8] = legs[0]
    dy, turn = {0: (0, 0), 1: (2, 0), 2: (-7, 2), 3: (-4, -3), 4: (2, 7), 5: (-4, -13), 6: (3, 2), 7: (43, 0), 8: (0, -4)}[f]
    hx, hy, rot = {0: (180, 78, 2), 1: (180, 81, 5), 2: (187, 82, 10), 3: (186, 86, 14), 4: (176, 126, 37), 5: (180, 84, -4), 6: (170, 108, 26), 7: (186, 169, 7), 8: (168, 94, -34)}[f]
    lie = f == 7
    ca, sa = math.cos(math.radians(turn)), math.sin(math.radians(turn))
    at = lambda x, y: (106 + (x - 106) * ca - (y - 114) * sa, 114 + dy + (x - 106) * sa + (y - 114) * ca)          # a place on the body
    cr, sr = math.cos(math.radians(rot)), math.sin(math.radians(rot))
    on = lambda x, y: (hx + x * cr - y * sr, hy + x * sr + y * cr)                                            # a place on the head
    body = f'transform="translate(0 {dy}) rotate({turn} 106 114)"'

    def leg(k, back):
        L = legs[f][k]; rear = k < 2
        (ax, ay), (bx, by) = L[2], L[3]
        a = math.degrees(math.atan2(by - ay, bx - ax)) - 90
        if f in (0, 1, 8, 4, 6) and not (f == 4 and k == 3): a *= 0.25
        limb = taper(L, [37, 23, 10, 8.4] if rear else [33, 16, 9.6, 8.4])
        s = group([limb], "url(#dnfar)" if back else "url(#dncoat)")
        # hoof of ice, and a tuft of frost over it
        s += f'<g transform="translate({bx} {by}) rotate({a:.0f})"><path d="M-6 0 H6 L10.5 13 H-7.5 Z" fill="url(#dnhoof)" stroke="{DN_INK}" stroke-width="2.6" stroke-linejoin="round" opacity="1"/><path d="M1.5 3 L3.4 12" stroke="#1c4a80" stroke-width="1.6"/>'
        s += group([lock(-3.5, -3, 112, 11, 7), lock(1, -3, 92, 11, 7), lock(4.5, -3, 70, 10, 7)], "#8fa9d6" if back else "#e4eefc", 1.5) + "</g>"
        if not back:      # muscle light down the leg, frost on the joint
            (sx, sy), (kx, ky) = L[0], L[1]
            s += f'<path d="M{sx + 9:.0f} {sy - 2:.0f} Q{(sx + kx) / 2 + 13:.0f} {(sy + ky) / 2:.0f} {kx + 5:.0f} {ky:.0f}" stroke="#8d82cf" stroke-width="3" fill="none" stroke-linecap="round" opacity="0.55"/>'
        return s

    s = "" if lie else leg(1, True) + leg(3, True)
    # tail
    tx, ty = at(60, 104)
    s += group([lock(tx, ty, d + turn, n, 13) for d, n in ((236, 34), (214, 32), (196, 26))], "url(#dnfrost)", 2)
    # body and neck, one outline
    torso = "M58 108 Q54 91 76 88 Q102 92 124 82 Q148 74 160 92 Q170 112 160 131 Q150 147 128 142 Q106 134 90 137 Q66 140 60 126 Q56 118 58 108 Z"
    bx, by = at(140, 112); mx, my = at(162, 94); nx, ny = on(-6, 6)
    if lie: mx, my = 166, 158
    neck = taper([(bx, by), ((mx + nx) / 2, (my + ny) / 2 - (0 if lie else 2)), (nx, ny)], [58, 46, 34])
    s += f'<g {body}><path d="{torso}" fill="{DN_INK}" stroke="{DN_INK}" stroke-width="5.6" stroke-linejoin="round"/></g><path d="{neck}" fill="{DN_INK}" stroke="{DN_INK}" stroke-width="5.6"/>'
    s += f'<path d="{neck}" fill="url(#dncoat)"/><g {body}><path d="{torso}" fill="url(#dncoat)"/>'
    s += '<path d="M64 126 Q74 136 92 131 Q112 128 130 136 Q148 140 158 128 Q150 146 128 142 Q106 134 90 137 Q70 140 64 126 Z" fill="#0f0a22" opacity="0.5"/>'
    s += '<path d="M62 103 Q64 94 78 92.5 M126 85.5 Q142 79.5 151 87" stroke="#a79cf0" stroke-width="3" fill="none" stroke-linecap="round" opacity="0.8"/></g>'
    if lie:
        s += group([taper([(82, 158), (90, 181), (122, 194)], [50, 32, 11])], "url(#dncoat)")
        s += f'<g transform="translate(120 194.500) rotate(-90)"><path d="M-6 0 H5 L7 13 H-7 Z" fill="url(#dnhoof)" stroke="{DN_INK}" stroke-width="2.4" stroke-linejoin="round"/>' + group([lock(-3, -3, 112, 10, 6), lock(1, -3, 90, 10, 6), lock(4, -3, 72, 9, 6)], "#e4eefc", 1.4) + '</g>'
        s += '<path d="M92 150 Q106 160 104 176" stroke="#8d82cf" stroke-width="3" fill="none" stroke-linecap="round" opacity="0.5"/>'
    else: s += leg(0, False) + leg(2, False)
    # magic burning blue under his skin
    rune = "M74 101 l7 9 l-6 6 l9 11 M80 110 l8 -1" if not lie else "M66 104 l6 9 l-6 5 l7 10 M71 113 l8 -2"
    s += f'<g {body}><path d="{rune}" stroke="#1f7fd0" stroke-width="5" fill="none" stroke-linecap="round" stroke-linejoin="round" opacity="0.55"/><path d="{rune}" stroke="#9cf2ff" stroke-width="2" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
    # a torn royal cape with a golden hem
    hem = "L132 116 L124 109 L119 129 L110 112 L104 132 L97 113 L88 127 L83 110"
    s += f'<path d="M84 88 Q106 90 128 81 {hem} Z" fill="url(#dncape)" stroke="{DN_INK}" stroke-width="2.6" stroke-linejoin="round"/><path d="M131 111 L123.4 104.400 L118.4 122.600 L110 106.400 L103.6 125.400 L97 107.400 L88.8 120 L83.8 105.400" stroke="url(#gold)" stroke-width="2.6" fill="none" stroke-linejoin="round"/>'
    s += f'<path d="M97 91 Q97 98 95 102 M112 89 Q114 97 113 101" stroke="#6a0a20" stroke-width="2.4" fill="none" stroke-linecap="round" opacity="0.7"/>'
    s += group([f"M{x - 5} {y} a5 5 0 1 0 10 0 a5 5 0 1 0 -10 0" for x, y in ((87, 88), (94.5, 89), (102, 89), (109.5, 87.6), (117, 85.6), (124.5, 82.6))], "url(#snow)", 1.6) + "</g>"
    # crest down the back of his neck
    c0, c1 = on(-14, -12), at(134, 84)
    away = math.degrees(math.atan2(c1[1] - c0[1], c1[0] - c0[0]))
    s += group([lock(c0[0] + (c1[0] - c0[0]) * t, c0[1] + (c1[1] - c0[1]) * t, away + 34 - 14 * t, 25 - 5 * t, 13) for t in (0.95, 0.72, 0.48, 0.24, 0.02)], "url(#dncrest)", 2)
    # the great mane of frost: a shaded row behind, white locks in front
    t0, t1 = on(2, 20), at(156, 134)
    if lie: t0, t1 = on(0, 14), (138, 168)
    row = lambda sx, sy, k, n, w, d: [lock(t0[0] + (t1[0] - t0[0]) * i / k + sx, t0[1] + (t1[1] - t0[1]) * i / k + sy, d + 10 * math.sin(i * 2.1) + i * 3, n + 5 * math.sin(i * 1.7), w) for i in range(k + 1)]
    lean = {2: 128, 3: 118, 4: 84, 5: 122, 7: 138}.get(f, 96)
    far, near = (26, 23) if not lie else (17, 14)
    s += group(row(7, -5, 5, far + 4, 18, lean - 22) + row(-1, -4, 5, far + 5, 17, lean - 4), "#7f97cc", 2.4) + group(row(-9, -8, 5, near + 5, 17, lean + 4), "url(#dnfrost)", 1.7) + group(row(-19, -9, 4, near, 14, lean + 12), "url(#dnfrost)", 1.5)
    # three old sleigh bells on a chain
    b0, b1 = on(-18, 14), on(12, 24)
    cx0, cy0 = (b0[0] + b1[0]) / 2 - sr * (13 if not lie else 4), (b0[1] + b1[1]) / 2 + cr * (13 if not lie else 4)
    if not lie: s += f'<path d="M{b0[0]:.0f} {b0[1]:.0f} Q{cx0:.0f} {cy0:.0f} {b1[0]:.0f} {b1[1]:.0f}" stroke="{DN_INK}" stroke-width="6.4" fill="none" stroke-linecap="round"/><path d="M{b0[0]:.0f} {b0[1]:.0f} Q{cx0:.0f} {cy0:.0f} {b1[0]:.0f} {b1[1]:.0f}" stroke="#b01c36" stroke-width="3.4" fill="none" stroke-linecap="round"/>'
    for t in (() if lie else (0.2, 0.52, 0.84)):
        x = (1 - t) ** 2 * b0[0] + 2 * t * (1 - t) * cx0 + t * t * b1[0]; y = (1 - t) ** 2 * b0[1] + 2 * t * (1 - t) * cy0 + t * t * b1[1] + 3
        s += f'<circle cx="{x:.1f}" cy="{y:.1f}" r="5.2" fill="url(#gold)" stroke="{DN_INK}" stroke-width="1.8"/><path d="M{x - 3:.1f} {y + 1:.1f} h6" stroke="{DN_INK}" stroke-width="1.3"/><circle cx="{x - 1.6:.1f}" cy="{y - 2:.1f}" r="1.2" fill="#fff"/>'

    # ---- the head
    def antler(m, x0, far):
        X = lambda pts: [(x0 + m * x, y) for x, y in pts]
        parts = [taper(X([(0, -13), (-13, -27), (-22, -45), (-13, -67)]), [11, 8.5, 6.5, 1.4]), taper(X([(-5, -19), (8, -29), (10, -43)]), [7, 5, 1.2]),
                 taper(X([(-17, -34), (-33, -38), (-43, -51)]), [7, 5, 1.2]), taper(X([(-21, -47), (-34, -56), (-37, -68)]), [6, 4.4, 1.2]), taper(X([(-20, -45), (-5, -50), (0, -61)]), [6, 4.4, 1.2])]
        g = group(parts, "url(#dnhorn)" if not far else "url(#dnhornfar)", 2.2)
        if not far: g += f'<path d="M{x0 - m * 3} -18 Q{x0 - m * 15} -31 {x0 - m * 20} -46 M{x0 - m * 21} -37 L{x0 - m * 33} -41 M{x0 + m * 2} -25 L{x0 + m * 8} -33" stroke="#fff" stroke-width="1.7" fill="none" stroke-linecap="round" opacity="0.85"/>'
        return g
    h = antler(-1, 9, True)
    h += group([lock(-10, -9, 205, 25, 13)], "url(#dnfar)", 2.4)
    if f == 8: h += group(["M6 15 Q20 40 40 34 Q50 30 46 23 Q30 22 20 12 Z"], "url(#dnfar)", 2.4) + '<path d="M13 14 Q24 33 40 29 L46 18 L22 10 Z" fill="#7a0c26"/><path d="M24 29 Q32 23 41 28 Q34 33 24 29 Z" fill="#ff6a7c"/><path d="M27 29.5 l2.6 -7 l3.4 7.4 M37 30 l2 -6.4 l3.6 5.4" fill="#fff"/>'
    skull = "M-17 -2 Q-17 -20 2 -21 Q16 -21 24 -13 Q36 -11 47 -8 Q59 -4 59 9 Q58 23 45 24.5 Q34 25 27 22.5 Q14 29 -2 24 Q-17 16 -17 -2 Z"
    h += group([skull], "url(#dnface)")
    h += '<path d="M26 -11.500 Q40 -9 47 -6.500 Q57 -2 57 9 Q56 21 45 22.800 Q34 23.500 26 20.500 Z" fill="url(#dnmuz)"/><path d="M-9 -13 Q0 -19 12 -16" stroke="#b9aefc" stroke-width="2.600" fill="none" stroke-linecap="round" opacity="0.8"/><path d="M-12 8 Q-6 20 10 20" stroke="#0f0a22" stroke-width="4" fill="none" opacity="0.35" stroke-linecap="round"/>'
    h += "".join(f'<path d="{lock(x, y, d, n, 8)}" fill="#cfdcf4" stroke="{DN_INK}" stroke-width="1.4" stroke-linejoin="round"/>' for x, y, d, n in ((-11, 10, 128, 16), (-5, 16, 112, 17), (3, 19, 98, 14)))       # a beard on his cheek
    h += antler(1, -5, False)
    if f == 6: h += f'<circle cx="11" cy="-3" r="8.5" fill="#fff" stroke="{DN_INK}" stroke-width="2"/><path d="M11 -3 q2.500 -2 3 1 q-1 4 -5 2.500 q-4 -3 -1 -7 q5 -3.500 8.500 1" stroke="#c01c3c" stroke-width="1.800" fill="none" stroke-linecap="round"/><path d="M0 -13 Q8 -18 19 -13" stroke="{DN_INK}" stroke-width="3.400" fill="none" stroke-linecap="round"/>'
    elif f == 7: h += f'<path d="M2 -3 Q10 4 19 -1" stroke="{DN_INK}" stroke-width="3.400" fill="none" stroke-linecap="round"/><path d="M5 1 l-2 4 M11 2.500 l0 4 M16 1.500 l2 3.600" stroke="{DN_INK}" stroke-width="1.800" stroke-linecap="round"/><path d="M0 -10 Q9 -11 19 -6" stroke="{DN_INK}" stroke-width="3" fill="none" stroke-linecap="round" opacity="0.7"/>'
    else: h += f'<path d="M4 -6 Q-8 -14 -22 -11 Q-13 -7 -17 -2 Q-8 -6 2 0 Z" fill="#ff5a2a" opacity="0.75"/><path d="M0 -10 L20 -2 Q17 7 8 5 Q0 2 0 -10 Z" fill="#ff2436" stroke="{DN_INK}" stroke-width="2.200" stroke-linejoin="round"/><path d="M4 -5 L16 -0.500 Q13 4 8 2.500 Q4 0 4 -5 Z" fill="#ffd23a"/><path d="M10.500 -3 L11 3" stroke="{DN_INK}" stroke-width="2.200" stroke-linecap="round"/><path d="M-5 -16 Q8 -13 23 -3.500" stroke="{DN_INK}" stroke-width="5.400" fill="none" stroke-linecap="round"/>'
    if f == 6: h += f'<path d="M22 14 Q32 11 44 15" stroke="{DN_INK}" stroke-width="2.600" fill="none" stroke-linecap="round"/><path d="M29 13 Q27 27 34 28 Q41 27 38 14 Z" fill="#ff7a8c" stroke="{DN_INK}" stroke-width="2"/>'
    elif f != 8: h += f'<path d="M13 9 Q26 17 43 15.500 Q51 14.500 55 10" stroke="{DN_INK}" stroke-width="2.800" fill="none" stroke-linecap="round"/><path d="M20 13 l3.400 9 l3.800 -7.200 M41 15.500 l3.200 7.800 l3.800 -8.800" fill="#fff" stroke="{DN_INK}" stroke-width="1.400" stroke-linejoin="round"/>'
    glow, r = {8: (30, 11.5), 7: (13, 8.5)}.get(f, (19, 9.5))
    h += f'<circle cx="56" cy="-2" r="{glow}" fill="url(#dnglow)" opacity="{0.45 if lie else 1}"/><circle cx="56" cy="-2" r="{r}" fill="url(#{"dnnoseoff" if lie else "dnnose"})" stroke="{DN_INK}" stroke-width="2.200"/><ellipse cx="52.500" cy="-5.500" rx="3" ry="2.200" fill="#fff" opacity="{0.6 if lie else 1}"/>'
    if f == 4: h += '<g fill="#fff" opacity="0.8"><circle cx="58" cy="16" r="5"/><circle cx="65" cy="20" r="3.600"/><circle cx="52" cy="22" r="3.400"/></g>'
    s += f'<g transform="translate({hx} {hy}) rotate({rot})">{h}</g>'
    if f == 6:
        ox, oy = on(-4, -60); s += "".join(star(min(248, ox + math.cos(a) * 34), max(9, oy + math.sin(a) * 9), 8) for a in (0.4, 2.0, 3.6, 5.2))
    return s


DEFS += """<linearGradient id="dncoat" gradientUnits="userSpaceOnUse" x1="0" y1="80" x2="0" y2="196"><stop offset="0" stop-color="#6a5cae"/><stop offset="0.45" stop-color="#41367a"/><stop offset="1" stop-color="#231b48"/></linearGradient>
<linearGradient id="dnfar" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#352b62"/><stop offset="1" stop-color="#191234"/></linearGradient>
<linearGradient id="dnface" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7668bc"/><stop offset="0.55" stop-color="#4a3e88"/><stop offset="1" stop-color="#2c2356"/></linearGradient>
<linearGradient id="dnfrost" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset="0.6" stop-color="#e2edfd"/><stop offset="1" stop-color="#9fbdec"/></linearGradient>
<linearGradient id="dncrest" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#bfeaff"/><stop offset="0.6" stop-color="#5a86d8"/><stop offset="1" stop-color="#3a3f98"/></linearGradient>
<linearGradient id="dnmuz" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#a79fd6" stop-opacity="0"/><stop offset="0.6" stop-color="#a79fd6" stop-opacity="0.6"/><stop offset="1" stop-color="#b9b2e2" stop-opacity="0.75"/></linearGradient>
<linearGradient id="dnhoof" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#e6fbff"/><stop offset="1" stop-color="#4aa4e4"/></linearGradient>
<linearGradient id="dncape" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ee3350"/><stop offset="1" stop-color="#8c0f2c"/></linearGradient>
<linearGradient id="dnhorn" gradientUnits="userSpaceOnUse" x1="0" y1="-12" x2="0" y2="-68"><stop offset="0" stop-color="#4a5fb8"/><stop offset="0.35" stop-color="#58b4ee"/><stop offset="1" stop-color="#effdff"/></linearGradient>
<linearGradient id="dnhornfar" gradientUnits="userSpaceOnUse" x1="0" y1="-12" x2="0" y2="-68"><stop offset="0" stop-color="#34408c"/><stop offset="1" stop-color="#7fbce8"/></linearGradient>
<radialGradient id="dnglow" cx="0.5" cy="0.5" r="0.5"><stop offset="0" stop-color="#ff3040" stop-opacity="0.85"/><stop offset="0.5" stop-color="#ff3040" stop-opacity="0.35"/><stop offset="1" stop-color="#ff3040" stop-opacity="0"/></radialGradient>
<radialGradient id="dnnose" cx="0.4" cy="0.35" r="0.75"><stop offset="0" stop-color="#ff9a8a"/><stop offset="0.45" stop-color="#ff2f42"/><stop offset="1" stop-color="#a80a24"/></radialGradient>
<radialGradient id="dnnoseoff" cx="0.4" cy="0.35" r="0.75"><stop offset="0" stop-color="#d8707c"/><stop offset="1" stop-color="#7a1c30"/></radialGradient>"""
for f in range(9): save(f"spr_xmas_dreadnose_{f}", 260, 206, dreadnose(f))

# What he throws: a burning red orb from his nose, and the wave of ice his hooves send along the ground.
save("spr_xmas_noseorb_0", 28, 28, f'<circle cx="14" cy="14" r="13.5" fill="#ff2a3a" opacity="0.35"/><circle cx="14" cy="14" r="9" fill="#ff3a4a" stroke="#7a0a1c" stroke-width="1.8"/><circle cx="11" cy="11" r="3.2" fill="#ffe0b0"/>')
save("spr_xmas_frostwave_0", 44, 44, '<path d="M2 44 L8 22 L13 34 L20 4 L27 30 L34 14 L36 34 L42 26 L43 44 Z" fill="url(#ice)" stroke="#2f6da8" stroke-width="2" stroke-linejoin="round"/><path d="M20 12 V36 M34 22 V38 M9 30 V40" stroke="#fff" stroke-width="2" stroke-linecap="round"/>')
# Beaten, all that's left of him is a shy little reindeer.
save("spr_xmas_littledeer_0", 64, 72, f"""<path d="M20 48 V68 M28 50 V68 M40 50 V68 M46 48 V68" stroke="{INK}" stroke-width="6" stroke-linecap="round"/><path d="M20 48 V67 M28 50 V67 M40 50 V67 M46 48 V67" stroke="#a8683a" stroke-width="3.4" stroke-linecap="round"/>
<ellipse cx="32" cy="46" rx="18" ry="11" fill="#b87848" stroke="{INK}" stroke-width="2"/><path d="M36 42 L38 26 L54 28 L48 48 Z" fill="#b87848" stroke="{INK}" stroke-width="2"/><path d="M38 14 L32 2 M35 8 L28 7 M48 13 L52 1 M50 7 L57 5" stroke="#6a3c18" stroke-width="2.8" stroke-linecap="round"/>
<path d="M34 24 Q33 13 45 13 Q56 14 58 24 Q58 32 46 32 Q35 32 34 24 Z" fill="#c48858" stroke="{INK}" stroke-width="2"/><circle cx="42" cy="20" r="2.6" fill="#111"/><circle cx="51" cy="20" r="2.6" fill="#111"/><circle cx="41.2" cy="19.2" r="0.9" fill="#fff"/><circle cx="50.2" cy="19.2" r="0.9" fill="#fff"/><circle cx="55" cy="25" r="4.4" fill="#ff4a5a" stroke="{INK}" stroke-width="1.4"/>
<path d="M36 34 Q44 42 53 34" stroke="#2aa552" stroke-width="5" fill="none"/><circle cx="45" cy="41" r="3.4" fill="url(#gold)" stroke="{INK}" stroke-width="1.2"/><path d="M15 42 l-6 -5" stroke="#fff" stroke-width="5" stroke-linecap="round"/>""")


# ---------- The Great Bell, the way out: its arch, and the bell that swings in it ----------
def arch():
    stripes = "".join(f'<path d="M{x} {y} l24 -14 v12 l-24 14 z" fill="#e2283c"/>' for x in (12, 204) for y in range(60, 290, 26))
    leaf = "".join(f'<circle cx="{120+math.cos(a)*103:.0f}" cy="{66+math.sin(a)*50:.0f}" r="9" fill="{"#1c8a46" if k%2 else "#2fb45c"}" stroke="#0a3a24" stroke-width="1"/>' for k, a in enumerate(math.pi + i * math.pi / 18 for i in range(19)))
    berry = "".join(f'<circle cx="{120+math.cos(a)*103:.0f}" cy="{66+math.sin(a)*50:.0f}" r="4" fill="#ff4a5a" stroke="{INK}" stroke-width="1"/>' for a in (math.pi + i * math.pi / 6 for i in range(7)))
    return f"""<clipPath id="post"><rect x="12" y="60" width="24" height="230"/><rect x="204" y="60" width="24" height="230"/></clipPath><rect x="12" y="60" width="24" height="230" fill="#fff"/><rect x="204" y="60" width="24" height="230" fill="#fff"/><g clip-path="url(#post)">{stripes}</g>
    <rect x="12" y="60" width="24" height="230" fill="none" stroke="{INK}" stroke-width="2.6"/><rect x="204" y="60" width="24" height="230" fill="none" stroke="{INK}" stroke-width="2.6"/>
    <path d="M16 68 Q20 16 120 16 Q220 16 224 68" stroke="{INK}" stroke-width="19" fill="none"/><path d="M16 68 Q20 16 120 16 Q220 16 224 68" stroke="#7a4a24" stroke-width="14" fill="none"/>{leaf}{berry}
    <path d="M120 24 l-26 -14 v26 z M120 24 l26 -14 v26 z" fill="url(#red)" stroke="{INK}" stroke-width="2.2" stroke-linejoin="round"/><circle cx="120" cy="24" r="7" fill="url(#red)" stroke="{INK}" stroke-width="2"/>
    <path d="M0 292 Q6 274 24 276 Q44 272 48 292 Z M192 292 Q198 272 216 276 Q236 274 240 292 Z" fill="url(#snow)"/>"""


save("spr_xmas_bellarch_0", 240, 292, arch())
save("spr_xmas_greatbell_0", 164, 184, f"""<circle cx="82" cy="164" r="17" fill="#a8661a" stroke="{INK}" stroke-width="2.6"/><path d="M82 0 V18" stroke="{INK}" stroke-width="9"/><path d="M82 0 V18" stroke="#c49a4a" stroke-width="5"/>
<path d="M8 156 Q30 140 32 92 Q32 20 82 18 Q132 20 132 92 Q134 140 156 156 Q120 166 82 166 Q44 166 8 156 Z" fill="url(#gold)" stroke="{INK}" stroke-width="3" stroke-linejoin="round"/>
<path d="M50 50 Q42 80 42 112" stroke="#fff" stroke-width="8" fill="none" stroke-linecap="round" opacity="0.8"/><path d="M118 60 Q124 96 126 124" stroke="#b86a08" stroke-width="7" fill="none" stroke-linecap="round" opacity="0.5"/>
<path d="M24 136 Q82 152 140 136 M31 118 Q82 132 133 118" stroke="#b86a08" stroke-width="3.4" fill="none"/>{star(82, 84, 20, "#fff2a0", "#b86a08", 2.4)}
<path d="M82 34 q-20 -14 -26 2 q12 10 26 -2 M82 34 q20 -14 26 2 q-12 10 -26 -2" fill="#2aa552" stroke="{INK}" stroke-width="1.8"/><circle cx="78" cy="37" r="4.6" fill="#ff4a5a" stroke="{INK}" stroke-width="1.2"/><circle cx="87" cy="37" r="4.6" fill="#ff4a5a" stroke="{INK}" stroke-width="1.2"/>""")


# ---------- HISS-MAS GAMES: the snowboard race ----------
# (The snakes on the boards are the game's own.)
def board(f):       # from above, its nose down the slope: Santa's paint, like his sleigh. 0 red, 1 green.
                    # (Shorter than a snake: its tail hangs off the end.)
    c = ("red", "green")[f]
    return f"""<path d="M4 16 Q4 2 14 2 Q24 2 24 16 V54 Q24 70 14 70 Q4 70 4 54 Z" fill="url(#{c})" stroke="{INK}" stroke-width="2.2"/>
    <path d="M7.4 16 Q7.4 5.4 14 5.4 Q20.6 5.4 20.6 16 V54 Q20.6 66.6 14 66.6 Q7.4 66.6 7.4 54 Z" fill="none" stroke="url(#gold)" stroke-width="1.8"/>
    <circle cx="14" cy="13" r="2" fill="#fff"/>{star(14, 58, 5.6, sw=1.2)}"""


for f in range(2): save(f"spr_xmas_board_{f}", 28, 72, board(f))


def drift(f):       # a little wave of snow: white on top, blue under it, like the ground's edge
    w, d = ((92, "M4 15 Q18 4 38 7 Q60 1 88 14"), (64, "M4 14 Q22 3 40 6 Q52 7 60 13"), (44, "M4 12 Q20 3 40 11"))[f]
    h = (22, 20, 18)[f]
    return w, h, f'<path d="{d} Q{w*0.7:.0f} {h-6} {w*0.45:.0f} {h-3} Q{w*0.2:.0f} {h-1} 4 {h-8} Z" fill="#8fbdec"/><path d="{d} Q{w*0.7:.0f} {h-10} {w*0.45:.0f} {h-8} Q{w*0.2:.0f} {h-6} 4 {h-8} Z" fill="#f6fbff"/>'


for f in range(3): save(f"spr_xmas_drift_{f}", *((92, 22, drift(f)[2]) if f == 0 else (92, 22, f'<g transform="translate({(92 - drift(f)[0]) / 2:.0f} 1)">{drift(f)[2]}</g>')))


def gateflag(f):    # 0 red, 1 green: passed
    c = ("url(#red)", "url(#green)")[f]
    return f'<path d="M8 4 V52" stroke="{INK}" stroke-width="5.6" stroke-linecap="round"/><path d="M8 4 V52" stroke="#fff" stroke-width="3" stroke-linecap="round"/><path d="M9 5 Q18 1 25 6 Q31 9 36 6 V23 Q30 27 24 23 Q17 19 9 23 Z" fill="{c}" stroke="{INK}" stroke-width="1.8" stroke-linejoin="round"/><path d="M13 9 Q18 6 23 9" stroke="#fff" stroke-width="1.8" fill="none" stroke-linecap="round" opacity="0.7"/><ellipse cx="8" cy="53" rx="7" ry="2.6" fill="#fff" stroke="#8fb4dc" stroke-width="1"/>'


for f in range(2): save(f"spr_xmas_gate_{f}", 40, 58, gateflag(f))

save("spr_xmas_log_0", 116, 34, f"""<rect x="10" y="9" width="96" height="20" rx="9" fill="#8a5a2c" stroke="{INK}" stroke-width="2"/>
<path d="M22 17 H46 M58 23 H84 M30 25 H42 M70 16 H90" stroke="#5e3a18" stroke-width="1.8" stroke-linecap="round"/><ellipse cx="102" cy="19" rx="7" ry="10" fill="#e0b070" stroke="{INK}" stroke-width="2"/><ellipse cx="102" cy="19" rx="3.4" ry="5" fill="none" stroke="#a8743a" stroke-width="1.5"/>
<path d="M8 12 Q14 2 28 6 Q42 0 56 6 Q70 1 82 6 Q94 3 98 11 Q88 15 78 12 Q64 17 52 12 Q36 17 26 12 Q16 17 8 12 Z" fill="url(#snow)" stroke="#8fb4dc" stroke-width="1.1"/>""")
save("spr_xmas_rock_0", 52, 42, f"""<path d="M4 38 L8 20 L20 8 L34 6 L45 18 L49 38 Z" fill="url(#rock)" stroke="{INK}" stroke-width="2" stroke-linejoin="round"/><path d="M20 8 L24 22 L16 38 M24 22 L40 28" stroke="#28407a" stroke-width="1.6" fill="none"/>
<path d="M9 19 L20 7 L34 5 L44 16 Q38 20 33 15 Q27 21 21 16 Q15 22 9 19 Z" fill="url(#snow)" stroke="#8fb4dc" stroke-width="1.1" stroke-linejoin="round"/>""")
# A ramp from the front: the snow slopes up towards its lip, the nearest edge. It's still being built: a small road sign with a
# digging worker is painted on it.
save("spr_xmas_ramp_0", 104, 62, f"""<path d="M6 38 L20 4 H84 L98 38 Z" fill="#dceeff" stroke="#5f8fd0" stroke-width="2" stroke-linejoin="round"/><path d="M6 38 H98 L94 57 Q52 63 10 57 Z" fill="url(#rock)" stroke="{INK}" stroke-width="2" stroke-linejoin="round"/>
<path d="M4 36 H100 V42 Q90 48 82 42 Q70 49 60 42 Q48 49 38 42 Q26 49 18 42 Q10 47 4 42 Z" fill="#fff" stroke="#8fb4dc" stroke-width="1"/>
<g transform="translate(52 20) scale(0.72)"><path d="M0 -12 L14 11 H-14 Z" fill="#ffc21a" stroke="{INK}" stroke-width="6" stroke-linejoin="round"/><path d="M0 -12 L14 11 H-14 Z" fill="#ffc21a" stroke="#e2283c" stroke-width="3" stroke-linejoin="round"/>
<circle cx="-1.5" cy="-3.6" r="2.2" fill="{INK}"/><path d="M-3 -0.6 L-5 4.4 L-3 6.6 V9.4 M-5 4.4 L-6.8 9.4 M-3 0 L1 3 M-3.4 3 L4.4 7.4" stroke="{INK}" stroke-width="1.9" fill="none" stroke-linecap="round" stroke-linejoin="round"/><path d="M2.6 9.8 Q6 4.6 9.4 9.8 Z" fill="{INK}"/></g>""")
# What holds the striped tape before it (the game draws the tape): smaller and thinner than the poles of the flags, its foot at (5, 28).
save("spr_xmas_tapepole_0", 10, 31, f'<path d="M5 3 V27" stroke="{INK}" stroke-width="3.8" stroke-linecap="round"/><path d="M5 3 V27" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><ellipse cx="5" cy="28" rx="4.4" ry="1.7" fill="#fff" stroke="#8fb4dc" stroke-width="0.9"/>')
save("spr_xmas_icepatch_0", 176, 100, """<path d="M20 30 Q50 4 96 9 Q150 6 168 40 Q176 72 128 88 Q80 100 38 84 Q-4 62 20 30 Z" fill="url(#ice)" opacity="0.92"/><path d="M20 30 Q50 4 96 9 Q150 6 168 40 Q176 72 128 88 Q80 100 38 84 Q-4 62 20 30 Z" fill="none" stroke="#fff" stroke-width="3"/>
<path d="M42 38 L70 22 M40 54 L92 24 M104 76 L146 46 M126 74 L150 58" stroke="#fff" stroke-width="3.4" stroke-linecap="round" opacity="0.8"/><path d="M84 52 l14 8 l-4 12 M98 60 l16 -4" stroke="#4a9ad0" stroke-width="1.6" fill="none"/>""")


def item(f):        # what a present gives: 0 a snowball, 1 a gust of speed, 2 a blizzard
    if f == 0: return '<circle cx="18" cy="18" r="13" fill="url(#ball)" stroke="#4a6aa0" stroke-width="2"/><path d="M10 15 q3 -5 8 -5" stroke="#fff" stroke-width="2.6" fill="none" stroke-linecap="round"/><path d="M20 26 q5 -1 7 -6" stroke="#7a9cd0" stroke-width="2" fill="none" stroke-linecap="round"/>'
    if f == 1: return f'<path d="M21 2 L7 20 H16 L13 34 L29 14 H20 Z" fill="url(#gold)" stroke="{INK}" stroke-width="2" stroke-linejoin="round"/>'
    w = "M3 12 H20 Q27 12 27 7 Q27 3 23 3 Q19 3 19 7 M3 19 H28 Q34 19 34 14.5 Q34 11 30.5 11 M3 26 H18 Q24 26 24 30.5 Q24 34 20.5 34 Q17 34 17 31"
    fl = "".join(f'<g transform="translate({x} {y}) rotate({k * 60})"><path d="M0 0 V-3.6"/></g>' for x, y in ((8, 6), (30, 27)) for k in range(6))
    return f'<path d="{w}" stroke="{INK}" stroke-width="6" fill="none" stroke-linecap="round"/><g stroke="{INK}" stroke-width="4" stroke-linecap="round">{fl}</g><path d="{w}" stroke="#bfe6ff" stroke-width="3" fill="none" stroke-linecap="round"/><g stroke="#fff" stroke-width="1.7" stroke-linecap="round">{fl}</g>'


for f in range(3): save(f"spr_xmas_item_{f}", 36, 36, item(f))
save("spr_xmas_cup_0", 64, 68, f"""<path d="M16 12 Q2 10 5 22 Q8 34 22 34 M48 12 Q62 10 59 22 Q56 34 42 34" stroke="{INK}" stroke-width="7.4" fill="none"/><path d="M16 12 Q2 10 5 22 Q8 34 22 34 M48 12 Q62 10 59 22 Q56 34 42 34" stroke="#ffcf4a" stroke-width="3.8" fill="none"/>
<path d="M13 6 H51 Q51 40 32 43 Q13 40 13 6 Z" fill="url(#gold)" stroke="{INK}" stroke-width="2.2" stroke-linejoin="round"/><path d="M28 42 H36 L38 54 H26 Z" fill="#e59a12" stroke="{INK}" stroke-width="2"/><rect x="18" y="53" width="28" height="11" rx="2" fill="#7a3c14" stroke="{INK}" stroke-width="2.2"/>
<path d="M18 11 Q18 26 24 33" stroke="#fff" stroke-width="2.6" fill="none" stroke-linecap="round" opacity="0.8"/><path d="M32 13 V31 M24 17 L40 27 M40 17 L24 27" stroke="#fff" stroke-width="2.4" stroke-linecap="round"/>""")


# ---------- LETTER HISS-TERIA: a brick of its platforms, with snow on top, and a block of its walls ----------
save("spr_xmas_brick_0", 32, 20, """<rect x="0" y="0" width="32" height="20" fill="#d8362e"/><rect x="0" y="16.5" width="32" height="3.5" fill="#8e1626"/><rect x="0" y="0" width="1.6" height="20" fill="#ff8a6a"/><rect x="30.4" y="0" width="1.6" height="20" fill="#8e1626"/>
<rect x="11" y="7.5" width="10" height="8" rx="1" fill="#ffb27a"/><rect x="13.4" y="9.8" width="5.2" height="3.6" fill="#b8242c"/>
<path d="M0 0 H32 V5 Q29 8.5 26 5.6 Q22 3.6 19 6 Q16 8 12.5 5.4 Q9 3.4 6 6.4 Q3 8.6 0 5 Z" fill="#a9cdf2"/><path d="M0 0 H32 V3.8 Q29 7 26 4.3 Q22 2.6 19 4.6 Q16 6.4 12.5 4 Q9 2.4 6 5 Q3 7 0 3.8 Z" fill="#fff"/>""")
save("spr_xmas_wall_0", 32, 32, """<rect width="32" height="32" fill="#0f5a36"/><path d="M0 0 H32 L16 16 Z" fill="#4fc476"/><path d="M0 0 L16 16 L0 32 Z" fill="#2f9e57"/><path d="M32 0 V32 L16 16 Z" fill="#177044"/><path d="M0 32 L16 16 L32 32 Z" fill="#0b4529"/>
<rect x="8" y="8" width="16" height="16" fill="#1f8a4c"/><path d="M8 8 H24 L22 10 H10 V22 L8 24 Z" fill="#7be09a"/><circle cx="16" cy="16" r="4.4" fill="#d8362e"/><circle cx="14.6" cy="14.4" r="1.5" fill="#ffc0a0"/>""")


# Mango the monkey (see monkey() in make_art.js) in his Christmas things, facing right. On a vine, which is at
# x 12: 0, 1 climbing, 2 aiming, 3 throwing. Hanging from the beam, his hands at y 6: 4, 5 going along, 6 aiming, 7 throwing.
def xmonkey(f):
    fur, fur2, skin, line = "#e8862a", "#a8541a", "#ffd2a0", "#4a2008"
    roof, pose = f >= 4, f % 4
    if roof:
        legs = [((26, 47), (22, 60)), ((38, 47), (42, 59))] if pose != 1 else [((26, 47), (18, 58)), ((38, 47), (36, 61))]
        arms = [[((23, 32), (14, 6)), ((41, 32), (44, 6))], [((23, 32), (20, 6)), ((41, 32), (50, 6))], [((23, 32), (18, 6)), ((41, 34), (53, 28))], [((23, 32), (18, 6)), ((41, 34), (56, 43))]][pose]
    else:
        legs = [((26, 46), (13, 47)), ((32, 49), (15, 60))] if pose != 1 else [((26, 46), (13, 53)), ((32, 49), (16, 58))]
        arms = [[((24, 33), (12, 16)), ((25, 37), (12, 36))], [((24, 33), (12, 25)), ((25, 37), (12, 31))], [((24, 34), (12, 24)), ((41, 35), (52, 27))], [((24, 34), (12, 24)), ((41, 35), (56, 43))]][pose]
    limb = lambda a, b, c, w: f'<path d="M{a[0]} {a[1]} L{b[0]} {b[1]}" stroke="{line}" stroke-width="{w + 2}" stroke-linecap="round"/><path d="M{a[0]} {a[1]} L{b[0]} {b[1]}" stroke="{c}" stroke-width="{w}" stroke-linecap="round"/><circle cx="{b[0]}" cy="{b[1]}" r="3.4" fill="{skin}" stroke="{line}" stroke-width="1"/>'
    tail = "M40 48 Q58 54 58 40 Q58 32 51 35" if not roof else "M24 47 Q6 52 6 38 Q7 30 13 34"
    s = f'<path d="{tail}" stroke="{line}" stroke-width="5" fill="none" stroke-linecap="round"/><path d="{tail}" stroke="{fur}" stroke-width="3" fill="none" stroke-linecap="round"/>'
    s += "".join(limb(a, b, fur2, 5) for a, b in legs)
    s += f'<ellipse cx="32" cy="41" rx="12" ry="12" fill="{fur}" stroke="{line}" stroke-width="1.6"/><ellipse cx="33" cy="43" rx="7.4" ry="8" fill="{skin}"/>'
    # His scarf.
    s += f'<path d="M36 33 L42 45 L36 46 L32 35 Z" fill="#1f9a50" stroke="{line}" stroke-width="1.2" stroke-linejoin="round"/><path d="M36.5 40.5 L40 39.6" stroke="#fff" stroke-width="1.8"/><path d="M22 31 Q32 38 43 31" stroke="{line}" stroke-width="6.6" fill="none" stroke-linecap="round"/><path d="M22 31 Q32 38 43 31" stroke="#1f9a50" stroke-width="4.4" fill="none" stroke-linecap="round"/><path d="M26 32 l1.4 3 M32 33.4 v3 M38 32 l-1.4 3" stroke="#fff" stroke-width="1.6"/>'
    for x in (20, 45): s += f'<circle cx="{x}" cy="21" r="5.4" fill="{fur}" stroke="{line}" stroke-width="1.4"/><circle cx="{x}" cy="21" r="2.6" fill="{skin}"/>'
    s += f"""<circle cx="32.5" cy="21" r="12" fill="{fur}" stroke="{line}" stroke-width="1.6"/><path d="M23.5 23 Q23 14.5 29.5 16 Q32.5 17.6 35.5 16 Q42.5 14.5 42 23 Q42 31.4 32.5 31.4 Q23.5 31.4 23.5 23 Z" fill="{skin}"/>
    <circle cx="29.5" cy="21" r="3.3" fill="#fff" stroke="{line}" stroke-width="1"/><circle cx="37" cy="21" r="3.3" fill="#fff" stroke="{line}" stroke-width="1"/><circle cx="30.8" cy="21.3" r="1.7" fill="#111"/><circle cx="38.3" cy="21.3" r="1.7" fill="#111"/><ellipse cx="33.8" cy="25.4" rx="2.1" ry="1.3" fill="{line}"/>"""
    if pose >= 2: s += f'<path d="M26 16.4 l5 2 M40.5 16.4 l-5 2" stroke="{line}" stroke-width="1.6"/><path d="M28.5 27.6 q5 3.8 9.6 -0.4" stroke="{line}" stroke-width="1.5" fill="none"/>'
    else: s += f'<path d="M30 28.2 q3.6 1.8 7 0" stroke="{line}" stroke-width="1.5" fill="none"/>'
    s += f'<g transform="translate(17.5 -4.5) scale(0.8)">{hat("red")}</g>' + "".join(limb(a, b, fur, 4.6) for a, b in arms)
    if pose == 2: s += f'<g transform="translate({arms[1][1][0] - 9} {arms[1][1][1] - 19}) scale(0.9)">{snowhoney()}</g>'
    return s


def snowhoney():    # a chunk of honey with snow on it
    return """<path d="M3 11 Q2 3 11 3 Q20 2 19 11 Q20 18 11 18 Q2 19 3 11 Z" fill="#ffb81a" stroke="#8a5a06" stroke-width="1.4"/><path d="M7 15 q0 4 2 4 q2 0 2 -3" fill="#ffb81a" stroke="#8a5a06" stroke-width="1"/>
    <path d="M2.4 9 Q1.6 1.6 11 1.6 Q20.4 1.6 19.6 9 Q17.6 11.4 15.4 8.8 Q13 7 11 9.8 Q8.8 12 6.8 9 Q4.4 7.4 2.4 9 Z" fill="#fff" stroke="#8fb4dc" stroke-width="1.1" stroke-linejoin="round"/><path d="M6 5 q2 -1.6 4.4 -1.6" stroke="#cfe4fa" stroke-width="1.4" fill="none" stroke-linecap="round"/>"""


for f in range(8): save(f"spr_xmas_monkey_{f}", 64, 64, xmonkey(f))
save("spr_xmas_honey_0", 22, 20, snowhoney())
# What he climbs: a vine of fir and holly (it goes on below itself), and a wooden beam under the roof.
_fir = "".join(f'<path d="M{12 + 3 * math.sin(y / 32 * 2 * math.pi):.1f} {y} l{sx * 8} {5 if k % 2 else 3}" stroke="{c}" stroke-width="3" stroke-linecap="round"/>' for k, y in enumerate(range(-6, 38, 3)) for sx, c in ((-1, "#1c7a44"), (1, "#2f9e57")))
save("spr_xmas_vine_0", 24, 32, f'{_fir}<path d="M12 0 C16.5 8 16.5 8 12 16 C7.5 24 7.5 24 12 32" stroke="#7a4a22" stroke-width="3" fill="none"/><path d="M12 0 C16.5 8 16.5 8 12 16 C7.5 24 7.5 24 12 32" stroke="#a87038" stroke-width="1.2" fill="none"/><circle cx="7.5" cy="10" r="2.6" fill="#e2283c" stroke="{INK}" stroke-width="0.8"/><circle cx="11" cy="13" r="2.6" fill="#ff5a5a" stroke="{INK}" stroke-width="0.8"/><circle cx="17" cy="26" r="2.6" fill="#e2283c" stroke="{INK}" stroke-width="0.8"/>')
save("spr_xmas_beam_0", 96, 16, """<rect x="0" y="2" width="96" height="12" fill="#8a5a2c"/><path d="M0 2.8 H96" stroke="#b98146" stroke-width="1.6"/><path d="M0 13.2 H96" stroke="#4e2e12" stroke-width="1.8"/><path d="M6 6.5 H34 M44 9.5 H70 M58 5.8 H84 M12 10.4 H26 M78 10.8 H92" stroke="#6a421c" stroke-width="1.1"/><ellipse cx="38" cy="8" rx="3" ry="2" fill="#6a421c"/><path d="M47 1 V15 M51 1 V15" stroke="#4e2e12" stroke-width="3.6"/><path d="M47 1 V15 M51 1 V15" stroke="#e8c98a" stroke-width="2"/>
<path d="M0 0 H96 V3 Q88 6.5 80 3.6 Q70 2 62 5 Q54 7 45 3.4 Q36 1.6 28 5 Q18 7.4 10 3.6 Q5 2 0 3 Z" fill="#fff"/>""")


# ---------- The frosty garden (LETTER HISS-TERIA) ----------
# A winter-bee: the bumblebee of the levels (bee() in make_art.js) in a hat and scarf, with frosty stripes, facing right.
def winterbee(f):
    wing = 'rx="8" ry="10" transform="rotate(-24 17 13)"' if f == 0 else 'rx="10" ry="4.6" transform="rotate(-14 16 19)"'
    wing2 = 'rx="7" ry="9" transform="rotate(16 26 12)"' if f == 0 else 'rx="9" ry="4" transform="rotate(12 27 18)"'
    y1, y2 = (13, 12) if f == 0 else (19, 18)
    s = f'<ellipse cx="17" cy="{y1}" {wing} fill="#d8f6ff" stroke="#6aa8d8" stroke-width="1.4" opacity="0.92"/><ellipse cx="26" cy="{y2}" {wing2} fill="#effcff" stroke="#6aa8d8" stroke-width="1.4" opacity="0.92"/>'
    s += f'<path d="M7 30 L0.8 31 L7 34 Z" fill="url(#ice)" stroke="{INK}" stroke-width="1.3" stroke-linejoin="round"/><clipPath id="wb{f}"><ellipse cx="23" cy="31" rx="17" ry="12.6"/></clipPath><ellipse cx="23" cy="31" rx="17" ry="12.6" fill="#ffd23a"/>'
    s += f'<g clip-path="url(#wb{f})"><rect x="9" y="16" width="5" height="30" fill="#2f5fb0"/><rect x="18" y="16" width="5" height="30" fill="#2f5fb0"/><path d="M4 21 Q22 12 42 22 V16 H4 Z" fill="#fff" opacity="0.85"/><path d="M4 41 Q22 48 42 40 V46 H4 Z" fill="#c07a10" opacity="0.4"/></g><ellipse cx="23" cy="31" rx="17" ry="12.6" fill="none" stroke="{INK}" stroke-width="1.8"/>'
    s += f'<path d="M26 19 Q31.5 31 26 43" stroke="{INK}" stroke-width="6" fill="none"/><path d="M26 19.6 Q31.5 31 26 42.6" stroke="#e2283c" stroke-width="3.8" fill="none"/><path d="M27.8 25 l2.4 -0.6 M28.6 31 h2.4 M27.8 37 l2.4 0.6" stroke="#fff" stroke-width="1.5"/>'
    s += f'<circle cx="34.4" cy="28.6" r="4.4" fill="#fff" stroke="{INK}" stroke-width="1.3"/><circle cx="35.8" cy="29" r="2.1" fill="#111"/><path d="M30.4 23.6 L37.6 25.6" stroke="{INK}" stroke-width="1.8" stroke-linecap="round"/><path d="M33.4 37 q2.6 -1.8 4.6 -0.2" stroke="{INK}" stroke-width="1.5" fill="none" stroke-linecap="round"/>'
    return s + f'<g transform="translate(18.5 5.5) rotate(9) scale(0.58)">{hat("red")}</g>'


for f in range(2): save(f"spr_xmas_bee_{f}", 44, 46, winterbee(f))


# A winter flower's bloom, seen from the side, its foot at (36, 60): 0 shut, 1 about to open, 2 half open, 3 open (a
# letter sits in it, at (36, 34)). In white and grey: the game gives each flower its colour.
def bloom(f):
    def petal(ang, ln, w, fill):
        return f'<g transform="rotate({ang} 36 58)"><path d="M36 59 C{36 - w} {58 - ln * 0.35:.1f} {36 - w * 0.8:.1f} {58 - ln * 0.8:.1f} 36 {58 - ln} C{36 + w * 0.8:.1f} {58 - ln * 0.8:.1f} {36 + w} {58 - ln * 0.35:.1f} 36 59 Z" fill="{fill}" stroke="#4a4a58" stroke-width="1.7" stroke-linejoin="round"/><path d="M36 54 V{58 - ln * 0.72:.1f}" stroke="#a8a8ba" stroke-width="1.3" stroke-linecap="round"/></g>'
    back, front = "#d2d2de", "#ffffff"
    if f == 0: ps = [(-9, 27, 9, back), (9, 27, 9, back), (0, 30, 9, front)]
    elif f == 1: ps = [(0, 35, 10, back), (-19, 32, 10, back), (19, 32, 10, back), (-8, 31, 9, front), (9, 31, 9, front)]
    elif f == 2: ps = [(0, 44, 12, back), (-24, 43, 12, back), (24, 43, 12, back), (-46, 38, 11, front), (46, 38, 11, front), (0, 24, 11, front)]
    else: ps = [(0, 54, 14, back), (-26, 53, 14, back), (26, 53, 14, back), (-51, 45, 13, front), (51, 45, 13, front), (-74, 34, 10, front), (74, 34, 10, front)]
    s = "".join(petal(*p) for p in ps)
    if f == 1: s += '<circle cx="36" cy="25" r="4" fill="#fff"/>'
    return s


for f in range(4): save(f"spr_xmas_bloom_{f}", 72, 64, bloom(f))
# What it stands on: its leaves, with snow on them, at (24, 14); a tall one also has a stem under them.
_leaf = lambda d, y: f'<path d="M24 {y} Q{24 + d * 8} {y - 11} {24 + d * 21} {y - 7} Q{24 + d * 15} {y + 4} 24 {y} Z" fill="url(#green)" stroke="{INK}" stroke-width="1.5" stroke-linejoin="round"/><path d="M{24 + d * 7} {y - 6.4} Q{24 + d * 13} {y - 11} {24 + d * 20} {y - 7.4} Q{24 + d * 13} {y - 5.6} {24 + d * 7} {y - 6.4} Z" fill="#fff"/>'
save("spr_xmas_leaves_0", 48, 18, _leaf(-1, 14) + _leaf(1, 14))
save("spr_xmas_stem_0", 48, 46, f'<path d="M24 0 Q20 22 24 46" stroke="{INK}" stroke-width="7" fill="none"/><path d="M24 0 Q20 22 24 46" stroke="#2f9e57" stroke-width="4" fill="none"/>' + _leaf(-1, 32) + _leaf(1, 40))
# The magic winter mushroom: icy blue, with stars for spots, and snow on top.
save("spr_xmas_shroom_0", 36, 34, f"""<path d="M12 18 Q13 27 10 32 Q18 35 26 32 Q23 27 24 18 Z" fill="#f4f0ff" stroke="{INK}" stroke-width="1.7" stroke-linejoin="round"/><path d="M2 19 Q2 4 18 3 Q34 4 34 19 Q27 24 18 23 Q9 24 2 19 Z" fill="#7a4af0" stroke="{INK}" stroke-width="1.8" stroke-linejoin="round"/><path d="M4 18 Q9 21.6 18 21 Q27 21.6 32 18" stroke="#4a24b0" stroke-width="2" fill="none"/>
<path d="M6.5 11 Q9 3.6 18 3.4 Q27 3.6 29.5 11 Q26 13 23.6 10 Q21 7.6 18.4 10.4 Q15 13 12.6 10 Q10 8.4 6.5 11 Z" fill="#fff"/>{star(10, 16.4, 3.6, "#ffe27a", "#b8700a", 0.7)}{star(26, 16.4, 3.6, "#ffe27a", "#b8700a", 0.7)}{star(18, 16.8, 3, "#8ef0ff", "#2f6da8", 0.6)}
<circle cx="15" cy="27" r="1.4" fill="{INK}"/><circle cx="21" cy="27" r="1.4" fill="{INK}"/><path d="M16 29.6 q2 1.6 4 0" stroke="{INK}" stroke-width="1.1" fill="none" stroke-linecap="round"/>""")
# A piece of a platform: turf under melting snow; and of the wall.
save("spr_xmas_turf_0", 32, 20, """<rect width="32" height="20" fill="#7a5232"/><rect y="16.5" width="32" height="3.5" fill="#4a2e1a"/><circle cx="7" cy="14.4" r="1.8" fill="#a07850"/><circle cx="21" cy="15" r="1.4" fill="#a07850"/><circle cx="28" cy="13.6" r="1.6" fill="#5e3c22"/>
<path d="M0 0 H32 V8 L30 12 L27.5 8.6 L25 13 L22 8.8 L19 12.6 L16.5 8.6 L13 13.2 L10.5 8.8 L7.5 12.4 L5 8.6 L2 12.6 L0 8 Z" fill="#3fae55"/><path d="M0 6 H32" stroke="#6fd67a" stroke-width="2.4"/><path d="M0 0 H32 V3.4 Q28.6 6.4 25.4 4 Q21 2.4 17.6 4.6 Q14 6.6 10.6 4 Q7 2.4 4 4.8 Q1.6 6 0 3.4 Z" fill="#fff"/>
<g><circle cx="13" cy="9.6" r="1.5" fill="#ff8ac8"/><circle cx="16" cy="9.6" r="1.5" fill="#ff8ac8"/><circle cx="14.5" cy="8.2" r="1.5" fill="#ff8ac8"/><circle cx="14.5" cy="11" r="1.5" fill="#ff8ac8"/><circle cx="14.5" cy="9.6" r="1.1" fill="#ffe27a"/></g>""")
save("spr_xmas_wall2_0", 32, 32, """<rect width="32" height="32" fill="#4a3a90"/><path d="M0 0 H32 L16 16 Z" fill="#b8a0f4"/><path d="M0 0 L16 16 L0 32 Z" fill="#8a70d8"/><path d="M32 0 V32 L16 16 Z" fill="#5a46a8"/><path d="M0 32 L16 16 L32 32 Z" fill="#35286e"/>
<rect x="8" y="8" width="16" height="16" fill="#6a54bc"/><path d="M8 8 H24 L22 10 H10 V22 L8 24 Z" fill="#d8c8ff"/>""" + "".join(f'<circle cx="{16 + 3.6 * math.cos(a * math.pi * 0.4 - math.pi / 2):.1f}" cy="{16 + 3.6 * math.sin(a * math.pi * 0.4 - math.pi / 2):.1f}" r="2.7" fill="#ff9ad2"/>' for a in range(5)) + '<circle cx="16" cy="16" r="2.2" fill="#ffe27a"/>')


# Behind it: spring hills where the snow melts, with cherry trees in blossom and Christmas lights in them.
def springhills():
    random.seed(12)
    w, h = 1024, 420
    line = lambda base, amp, k, ph: [(x, base - amp * math.sin(x / w * 2 * math.pi * k + ph) - amp * 0.4 * math.sin(x / w * 2 * math.pi * (k * 2 + 1) + ph * 2)) for x in range(0, w + 1, 16)]
    path = lambda p: "M" + " L".join(f"{x} {y:.1f}" for x, y in p)
    s = ""
    for base, amp, k, ph, col, snow in ((130, 44, 2, 0.6, "#5a86b8", "#e6f2ff"), (215, 30, 3, 2.2, "#4a9a8a", "#d8f0ea"), (300, 22, 2, 4.0, "#3f9a58", "#dcf4dc")):
        p = line(base, amp, k, ph)
        s += f'<path d="{path(p)} V{h} H0 Z" fill="{col}"/><path d="{path(p)}" stroke="{snow}" stroke-width="9" fill="none" stroke-linejoin="round"/>'
        for _ in range(9):          # snow that hasn't melted yet
            x = random.randrange(30, w - 30); y = p[x // 16][1] + random.randrange(24, 70)
            s += f'<ellipse cx="{x}" cy="{y:.0f}" rx="{random.randrange(16, 44)}" ry="{random.randrange(4, 8)}" fill="{snow}" opacity="0.75"/>'
    p = line(300, 22, 2, 4.0)
    for x, q in ((70, 1.1), (225, 0.8), (392, 1.0), (560, 0.75), (716, 1.05), (880, 0.85), (980, 1.1)):
        y = p[x // 16][1] + 22
        s += f'<g transform="translate({x} {y:.0f}) scale({q})"><path d="M-6 0 Q-2 -34 -4 -66 M-3 -40 Q-22 -52 -30 -72 M-3 -46 Q16 -56 26 -76" stroke="#5a3a34" stroke-width="9" fill="none" stroke-linecap="round"/>'
        for bx, by, br in ((-34, -82, 24), (30, -86, 25), (-4, -72, 24), (-16, -108, 27), (16, -112, 25)):
            s += f'<circle cx="{bx}" cy="{by}" r="{br}" fill="#f07ab4"/><circle cx="{bx - 5}" cy="{by - 6}" r="{br * 0.72:.0f}" fill="#ffa8d2"/>'
        for i in range(9): s += f'<circle cx="{-44 + i * 11}" cy="{-78 + 12 * math.sin(i * 0.9):.0f}" r="3.4" fill="{("#ffe27a", "#8ef0ff", "#ff5a5a", "#7bf08a")[i % 4]}"/>'
        s += '</g>'
    for _ in range(46):             # tulips and snowdrops
        x = random.randrange(8, w - 8); y = random.randrange(338, 408); c = random.choice(("#ff6a8a", "#ffffff", "#ffd84a", "#c08aff"))
        s += f'<path d="M{x} {y} v-10" stroke="#2a7a44" stroke-width="2.4"/><path d="M{x - 4.5} {y - 19} l2.6 3 l1.9 -4 l1.9 4 l2.6 -3 q1.6 10 -4.5 10 q-6.1 0 -4.5 -10 Z" fill="{c}"/>'
    return s


save("spr_xmas_spring_0", 1024, 420, springhills())


# The Christmas Queen Bee, facing right: 0, 1 flying, 2 about to sting (reared back), 3 the sting, its point ahead of her.
def queenbee(f):
    up = f in (0, 2)
    wings = "".join(f'<ellipse cx="{x}" cy="{(22 if up else 30) + dy}" rx="{(11 if up else 17) - dy}" ry="{(18 if up else 7.5) - dy}" transform="rotate({a if up else a / 3} {x} {(22 if up else 30) + dy})" fill="#e2f8ff" stroke="#6aa8d8" stroke-width="1.8" opacity="0.92"/><path d="M{x + 1} {(34 if up else 33)} L{x - 2} {(12 if up else 27)}" stroke="#a8d4f0" stroke-width="1.3"/>' for x, dy, a in ((27, 2, -34), (38, 0, -8)))
    def tail(x, y, ang):       # her striped back half, with the point of ice, lying to the left of (x, y)
        return f"""<g transform="translate({x} {y}) rotate({ang})"><path d="M-33 0 L-47 1 L-32 7 Z" fill="url(#ice)" stroke="{INK}" stroke-width="1.8" stroke-linejoin="round"/><path d="M4 -14 Q-20 -19 -35 0 Q-20 19 4 14 Z" fill="#ffcf3a" stroke="{INK}" stroke-width="2.2" stroke-linejoin="round"/>
        <path d="M-5 -14.6 Q-1 0 -5 14.6 M-15 -13 Q-11 0 -15 13 M-24 -8.6 Q-21 0 -24 8.6" stroke="#3a3f9a" stroke-width="4.6" fill="none"/><path d="M2 -11 Q-16 -15 -28 -3" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round" opacity="0.7"/></g>"""
    back = tail(35, 46, 0) if f < 2 else (tail(33, 49, -62) if f == 2 else tail(37, 53, 171))
    cape = f'<path d="M45 34 Q26 32 12 {52 if f != 3 else 40} Q17 {58 if f != 3 else 47} 25 {55 if f != 3 else 45} Q30 {60 if f != 3 else 50} 36 56 Q44 52 47 44 Z" fill="url(#red)" stroke="{INK}" stroke-width="2" stroke-linejoin="round"/><path d="M12 {52 if f != 3 else 40} Q17 {58 if f != 3 else 47} 25 {55 if f != 3 else 45} Q30 {60 if f != 3 else 50} 36 56" stroke="#fff" stroke-width="4.4" fill="none" stroke-linecap="round"/>'
    angry = f >= 2
    head = f"""<circle cx="52" cy="35" r="14.5" fill="#ffdc5a" stroke="{INK}" stroke-width="2.2"/><path d="M39.5 43 Q46 53 59 48.6" stroke="{INK}" stroke-width="7.6" fill="none" stroke-linecap="round"/><path d="M39.5 43 Q46 53 59 48.6" stroke="#fff" stroke-width="5" fill="none" stroke-linecap="round"/>
    <ellipse cx="50" cy="35" rx="4" ry="5" fill="#fff" stroke="{INK}" stroke-width="1.4"/><ellipse cx="60" cy="35" rx="4" ry="5" fill="#fff" stroke="{INK}" stroke-width="1.4"/><circle cx="51.6" cy="36" r="2.3" fill="{'#d8142c' if angry else '#5a2ab0'}"/><circle cx="61.4" cy="36" r="2.3" fill="{'#d8142c' if angry else '#5a2ab0'}"/>
    <path d="M45 {27.4 if angry else 28.6} L53.6 {31.8 if angry else 29.4} M65.4 {27.4 if angry else 28.6} L57.4 {31.8 if angry else 29.4}" stroke="{INK}" stroke-width="2.4" stroke-linecap="round"/><path d="{'M51 44.6 q5 -4 9 0' if angry else 'M52 42.6 q4 2.6 8 -0.4'}" stroke="{INK}" stroke-width="1.9" fill="none" stroke-linecap="round"/><circle cx="46" cy="41" r="2.4" fill="#ff8a8a" opacity="0.8"/>"""
    crown = f'<g transform="rotate(-6 52 20)"><path d="M41 23 L39 7.5 L46.4 14 L52 4 L57.6 14 L65 7.5 L63 23 Z" fill="url(#gold)" stroke="{INK}" stroke-width="2" stroke-linejoin="round"/><circle cx="52" cy="16.6" r="2.6" fill="#e2283c" stroke="{INK}" stroke-width="1"/><circle cx="39" cy="7" r="2" fill="#8ef0ff" stroke="{INK}" stroke-width="0.9"/><circle cx="52" cy="3.6" r="2" fill="#8ef0ff" stroke="{INK}" stroke-width="0.9"/><circle cx="65" cy="7" r="2" fill="#8ef0ff" stroke="{INK}" stroke-width="0.9"/><path d="M40 23.4 H64" stroke="{INK}" stroke-width="6.4" stroke-linecap="round"/><path d="M40 23.4 H64" stroke="#fff" stroke-width="4" stroke-linecap="round"/></g>'
    # (Stinging, her point is ahead of her: it's over all the rest.)
    if f == 3: return f'<g transform="translate(-13 0)">{wings}{cape}{head}{crown}{back.replace("translate(37 53)", "translate(41 54)")}</g>'
    return wings + back + cape + head + crown


for f in range(4): save(f"spr_xmas_queen_{f}", 100, 100, f'<g transform="translate(20 4)">{queenbee(f)}</g>')
# The big tulip in the middle of the garden: a piece of its cup's edge, and its blocks (0 the stem, 1 the cup's sides).
save("spr_xmas_petal_0", 32, 20, """<rect width="32" height="20" fill="#e84a8e"/><rect y="16.5" width="32" height="3.5" fill="#98205a"/><rect width="1.6" height="20" fill="#ff9cc6"/><rect x="30.4" width="1.6" height="20" fill="#98205a"/><path d="M8 18 Q10 11 8 6 M16 18 V6 M24 18 Q22 11 24 6" stroke="#ff9cc6" stroke-width="1.6" fill="none"/>
<path d="M0 0 H32 V5 Q29 8.5 26 5.6 Q22 3.6 19 6 Q16 8 12.5 5.4 Q9 3.4 6 6.4 Q3 8.6 0 5 Z" fill="#f4b4d2"/><path d="M0 0 H32 V3.8 Q29 7 26 4.3 Q22 2.6 19 4.6 Q16 6.4 12.5 4 Q9 2.4 6 5 Q3 7 0 3.8 Z" fill="#fff"/>""")
save("spr_xmas_solid_0", 32, 32, """<rect width="32" height="32" fill="#1f7a44"/><rect width="4" height="32" fill="#5fcf80"/><rect x="27" width="5" height="32" fill="#0f4a2c"/><path d="M10 0 Q14 16 10 32 M19 0 Q22 16 19 32" stroke="#3fae62" stroke-width="2.4" fill="none"/><path d="M4 26 L9 21 M27 12 L22 7" stroke="#0f4a2c" stroke-width="2" stroke-linecap="round"/>""")
save("spr_xmas_solid_1", 32, 32, """<rect width="32" height="32" fill="#e84a8e"/><rect width="4" height="32" fill="#ffa8ce"/><rect x="27" width="5" height="32" fill="#98205a"/><path d="M10 0 Q8 16 10 32 M16 0 V32 M22 0 Q24 16 22 32" stroke="#ff86ba" stroke-width="2.2" fill="none"/>""")


# ---------- The holiday hive (LETTER HISS-TERIA, level 2) ----------
def hexa(x, y, r):          # a cell of honeycomb, its point up
    return " ".join(f"{x + r * math.sin(k * math.pi / 3):.1f},{y - r * math.cos(k * math.pi / 3):.1f}" for k in range(6))


# A piece of a platform: honeycomb with sugar icing on top; and of the wall.
save("spr_xmas_comb_0", 32, 20, '<rect width="32" height="20" fill="#ffb52e"/>' + "".join(f'<polygon points="{hexa(x, y, 4.9)}" fill="{c}" stroke="#c8700e" stroke-width="1.5"/>' for x, y, c in ((0, 9, "#ffc94e"), (10.67, 9, "#f29a1a"), (21.33, 9, "#ffc94e"), (32, 9, "#ffc94e"), (5.33, 17.6, "#f29a1a"), (16, 17.6, "#ffc94e"), (26.67, 17.6, "#f29a1a")))
     + '<rect y="17" width="32" height="3" fill="#9a4e0a"/><path d="M0 0 H32 V5 Q30 8.4 27.6 6 Q25 4 23 6.6 V9.6 Q21.4 11.8 19.8 9.6 V6 Q17 4.2 14 5.8 Q11.6 7.6 9.6 6 V8 Q8 10 6.4 8 V5.8 Q3 4 0 5 Z" fill="#ffd6e4"/><path d="M0 0 H32 V3.8 Q30 7 27.6 4.8 Q25 3 23 5.4 V8.2 Q21.4 10.2 19.8 8.2 V4.8 Q17 3 14 4.6 Q11.6 6.2 9.6 4.8 V6.6 Q8 8.4 6.4 6.6 V4.6 Q3 3 0 3.8 Z" fill="#fff"/>')
save("spr_xmas_wall3_0", 32, 32, f"""<rect width="32" height="32" fill="#c8700e"/><path d="M0 0 H32 L16 16 Z" fill="#ffd77a"/><path d="M0 0 L16 16 L0 32 Z" fill="#f4a62c"/><path d="M32 0 V32 L16 16 Z" fill="#b8620c"/><path d="M0 32 L16 16 L32 32 Z" fill="#84400a"/>
<rect x="6" y="6" width="20" height="20" fill="#a8580c"/><polygon points="{hexa(16, 16, 9)}" fill="#ffb52e" stroke="#6e340a" stroke-width="1.4"/><path d="M10.4 13.4 L16 10.2 L21.6 13.4" stroke="#fff2c0" stroke-width="2" fill="none" stroke-linecap="round"/><circle cx="16" cy="17.6" r="2.7" fill="#e2283c" stroke="#6e340a" stroke-width="0.8"/>""")


# Behind it: the inside of a hive at night. Most cells are dark; some glow, and in some is something for Christmas.
def hive():
    random.seed(5)
    w, h, r = 672, 382, 27
    s = f'<rect width="{w}" height="{h}" fill="#1c0f26"/>'
    dx, dy = r * math.sqrt(3), r * 1.5
    for j in range(-1, int(h / dy) + 2):
        for i in range(-1, int(w / dx) + 2):
            x, y = i * dx + (dx / 2 if j % 2 else 0), j * dy
            q = random.random()
            deep = random.choice(("#352040", "#3c2444", "#2f1c3a", "#412748"))
            s += f'<polygon points="{hexa(x, y, r - 1.6)}" fill="{deep}"/><path d="M{x - r * 0.8:.1f} {y + r * 0.42:.1f} L{x - r * 0.8:.1f} {y - r * 0.42:.1f} L{x} {y - r * 0.88:.1f}" stroke="#5a3a5c" stroke-width="2" fill="none" stroke-linecap="round"/>'
            if q < 0.13:            # full of honey, and lit
                s += f'<polygon points="{hexa(x, y, r - 5)}" fill="#8a4a1c"/><polygon points="{hexa(x, y + 2, r - 10)}" fill="#a8622a"/><circle cx="{x - 6:.1f}" cy="{y - 8:.1f}" r="2.4" fill="#d89a5a"/>'
            elif q < 0.2:           # half full
                s += f'<clipPath id="hv{i + 9}_{j + 9}"><polygon points="{hexa(x, y, r - 5)}"/></clipPath><path clip-path="url(#hv{i + 9}_{j + 9})" d="M{x - r:.1f} {y + 2:.1f} q{r / 2} -7 {r} 0 t{r} 0 V{y + r:.1f} H{x - r:.1f} Z" fill="#7a401c"/>'
            elif q < 0.235: s += f'<g opacity="0.6">{star(x, y, 13, "#d8a040", "#1c0f26", 1.4)}</g>'
            elif q < 0.27: s += f'<g opacity="0.6"><path d="M{x} {y - 12:.1f} v-5" stroke="#d8a040" stroke-width="3"/><circle cx="{x}" cy="{y:.1f}" r="11" fill="#a83048"/><path d="M{x - 10.4:.1f} {y - 2:.1f} q10.4 6 20.8 0" stroke="#e8c0c8" stroke-width="3" fill="none"/></g>'
            elif q < 0.305: s += f'<g opacity="0.6" fill="none" stroke-linecap="round"><path d="M{x - 4} {y + 14:.1f} V{y - 5:.1f} q0 -8 7 -8 q7 0 7 7" stroke="#e8d8e0" stroke-width="6"/><path d="M{x - 4} {y + 14:.1f} V{y - 5:.1f} q0 -8 7 -8 q7 0 7 7" stroke="#b03048" stroke-width="6" stroke-dasharray="4 7"/></g>'
    return s


save("spr_xmas_hive_0", 672, 382, hive())


# ---------- The gingerbread house (LETTER HISS-TERIA, level 3) ----------
# A piece of a platform: gingerbread with icing on top; of the house's walls; and of the screen's walls, with a peppermint.
save("spr_xmas_cookie_0", 32, 20, """<rect width="32" height="20" fill="#b8682e"/><rect y="16.8" width="32" height="3.2" fill="#6e3614"/><circle cx="4" cy="13.4" r="1.1" fill="#8a4a1e"/><circle cx="19.6" cy="14" r="1.1" fill="#8a4a1e"/><circle cx="28.4" cy="12.6" r="1.1" fill="#8a4a1e"/><circle cx="12" cy="13.8" r="2.1" fill="#e2283c" stroke="#7a1420" stroke-width="0.7"/><circle cx="24" cy="13.6" r="2.1" fill="#4fd36a" stroke="#1c6a34" stroke-width="0.7"/>
<path d="M0 0 H32 V5 Q30 8.4 27.6 6 Q25 4 23 6.6 V9.6 Q21.4 11.8 19.8 9.6 V6 Q17 4.2 14 5.8 Q11.6 7.6 9.6 6 V8 Q8 10 6.4 8 V5.8 Q3 4 0 5 Z" fill="#e8c4a0"/><path d="M0 0 H32 V3.8 Q30 7 27.6 4.8 Q25 3 23 5.4 V8.2 Q21.4 10.2 19.8 8.2 V4.8 Q17 3 14 4.6 Q11.6 6.2 9.6 4.8 V6.6 Q8 8.4 6.4 6.6 V4.6 Q3 3 0 3.8 Z" fill="#fff"/>""")
save("spr_xmas_cookiewall_0", 32, 32, """<rect width="32" height="32" fill="#b8682e"/><rect width="3" height="32" fill="#dc9250"/><rect x="28" width="4" height="32" fill="#7a3d18"/><path d="M3 4 q3.25 5 6.5 0 t6.5 0 t6.5 0 t5.5 0" stroke="#fff" stroke-width="2" fill="none" stroke-linecap="round"/><circle cx="16" cy="19" r="6" fill="#e2283c" stroke="#7a1420" stroke-width="1.2"/><path d="M12.6 17 q1.4 -2.6 4 -2.8" stroke="#ffb0b0" stroke-width="1.8" fill="none" stroke-linecap="round"/><circle cx="7" cy="28" r="1.2" fill="#8a4a1e"/><circle cx="24.4" cy="12" r="1.2" fill="#8a4a1e"/><circle cx="25" cy="27" r="1.2" fill="#8a4a1e"/>""")
save("spr_xmas_wall4_0", 32, 32, """<rect width="32" height="32" fill="#1f8a86"/><path d="M0 0 H32 L16 16 Z" fill="#a8f0dc"/><path d="M0 0 L16 16 L0 32 Z" fill="#5ccfb8"/><path d="M32 0 V32 L16 16 Z" fill="#1f8a86"/><path d="M0 32 L16 16 L32 32 Z" fill="#125a5e"/><rect x="6" y="6" width="20" height="20" fill="#17706e"/><circle cx="16" cy="16" r="8.6" fill="#b4dcd2"/>"""
     + "".join(f'<path d="M16 16 Q{16 + 6 * math.cos(a - 0.5):.1f} {16 + 6 * math.sin(a - 0.5):.1f} {16 + 8.6 * math.cos(a):.1f} {16 + 8.6 * math.sin(a):.1f} A8.6 8.6 0 0 1 {16 + 8.6 * math.cos(a + 0.62):.1f} {16 + 8.6 * math.sin(a + 0.62):.1f} Q{16 + 6 * math.cos(a + 0.12):.1f} {16 + 6 * math.sin(a + 0.12):.1f} 16 16 Z" fill="#b03a50"/>' for a in (k * math.pi * 0.4 for k in range(5))) + '<circle cx="16" cy="16" r="8.6" fill="none" stroke="#0e4a4e" stroke-width="1.4"/>')


# The house from inside, 416 wide: its room, and the attic (from 80 to 336) where the hive hangs. Its floor is at the bottom.
def parlour():
    random.seed(9)
    s = '<clipPath id="plr"><path d="M96 10 H320 V70 H400 V250 H16 V70 H96 Z"/></clipPath><g clip-path="url(#plr)"><rect width="416" height="250" fill="#5a2c1a"/>'
    for y in range(0, 250, 25):     # rows of biscuits, each a little different
        for x in range(-25 if (y // 25) % 2 else 0, 416, 50):
            s += f'<rect x="{x + 1.5}" y="{y + 1.5}" width="47" height="22" rx="5" fill="{random.choice(("#643220", "#6a3622", "#5e2e1c", "#703a24"))}"/><circle cx="{x + 9}" cy="{y + 12}" r="1.3" fill="#4a2214"/><circle cx="{x + 41}" cy="{y + 12}" r="1.3" fill="#4a2214"/>'
    for x in (102, 314):            # windows of sugar glass, with the snow outside
        s += f'<rect x="{x - 25}" y="98" width="50" height="58" rx="22" fill="#d8a878"/><rect x="{x - 20}" y="103" width="40" height="48" rx="18" fill="#e8b04a"/><rect x="{x - 20}" y="103" width="40" height="48" rx="18" fill="#ffdf8a" opacity="0.45"/><path d="M{x} 103 V151 M{x - 20} 127 H{x + 20}" stroke="#d8a878" stroke-width="4"/><path d="M{x - 27} 155 q4 -7 10 -4 q5 -5 11 -1 q6 -4 11 0 q7 -5 12 -1 q8 -2 10 5 Z" fill="#f4e4d8"/>'
    s += '<path d="M16 74 ' + " ".join(f"q12 {18 if k % 2 else 12} 24 0" for k in range(16)) + '" stroke="#e8c8b0" stroke-width="4" fill="none" opacity="0.8"/>'
    for k in range(12):             # sweets along the skirting board
        x = 34 + k * 31.6
        s += f'<path d="M{x - 8:.0f} 250 V240 Q{x - 8:.0f} 230 {x:.0f} 230 Q{x + 8:.0f} 230 {x + 8:.0f} 240 V250 Z" fill="{("#a83048", "#3a8a58", "#b8883a", "#3f78a8", "#9a4a88")[k % 5]}"/><circle cx="{x - 3:.0f}" cy="236" r="1.8" fill="#fff" opacity="0.5"/>'
    return s + '<rect x="16" y="0" width="384" height="250" fill="none"/></g>'


save("spr_xmas_parlour_0", 416, 250, parlour())
# The bees' home, hung from its top: a hive of straw with icing, a bow and a door (its middle at (36, 58)).
save("spr_xmas_beehive_0", 72, 78, f"""<path d="M36 0 V10" stroke="{INK}" stroke-width="7"/><path d="M36 0 V10" stroke="#c49a4a" stroke-width="4"/>""" + "".join(f'<rect x="{36 - w}" y="{y}" width="{w * 2}" height="15" rx="7.5" fill="{c}" stroke="{INK}" stroke-width="1.9"/><path d="M{36 - w + 7} {y + 4.4} H{36 + w * 0.2:.0f}" stroke="#fff2b0" stroke-width="2" stroke-linecap="round"/>' for w, y, c in ((29, 60, "#e8981e"), (33, 47, "#f7b32e"), (31, 34, "#ffc648"), (25, 21, "#f7b32e"), (16, 9, "#ffc648")))
     + f"""<path d="M17 21 Q18 8 36 7 Q54 8 55 21 Q58 30 53 30 Q49 30 49 25 Q44 21 41 26 V31 Q38 36 35 31 V26 Q30 21 26 26 Q25 34 20 32 Q15 29 17 21 Z" fill="#fff" stroke="#8fb4dc" stroke-width="1.3" stroke-linejoin="round"/><ellipse cx="36" cy="58" rx="11" ry="10" fill="#2a1408" stroke="{INK}" stroke-width="2"/><ellipse cx="36" cy="61" rx="8" ry="6" fill="#8a4a10"/>
<path d="M36 15 L23 8 Q19 15 23 22 Z M36 15 L49 8 Q53 15 49 22 Z" fill="url(#red)" stroke="{INK}" stroke-width="1.6" stroke-linejoin="round"/><circle cx="36" cy="15" r="4.4" fill="#ff5a5a" stroke="{INK}" stroke-width="1.6"/>""")
# The pepper-mushroom: its cap is a hot red chilli, lying on its side.
save("spr_xmas_pepper_0", 36, 34, f"""<path d="M12 19 Q13 27 10 32 Q18 35 26 32 Q23 27 24 19 Z" fill="#fff4e0" stroke="{INK}" stroke-width="1.7" stroke-linejoin="round"/><path d="M28.6 7.6 Q35 12 32 18.6 Q27.6 24.8 17 23.6 Q4.6 22 1 8.4 Q0.8 5.4 3 7 Q8.6 12.6 14 9 Q21 3.6 28.6 7.6 Z" fill="#f02a1c" stroke="{INK}" stroke-width="1.8" stroke-linejoin="round"/><path d="M5.4 15.6 Q11 22 18.6 21.6 Q26.6 21.8 30.4 17" stroke="#98101c" stroke-width="2.2" fill="none" stroke-linecap="round"/><path d="M11.6 13.6 Q18 11.8 22.6 9.2" stroke="#ffb8a4" stroke-width="2.6" fill="none" stroke-linecap="round"/>
<path d="M26 10.4 Q24.6 4.6 29 4.8 Q30 1.4 33.6 1.2 L34 3.6 Q32 4 31.8 6 Q35.4 8.6 34 14 Q31.6 10.8 30 12.6 Q28 9.8 26 10.4 Z" fill="#3fae55" stroke="{INK}" stroke-width="1.5" stroke-linejoin="round"/>
<circle cx="15" cy="27.4" r="1.4" fill="{INK}"/><circle cx="21" cy="27.4" r="1.4" fill="{INK}"/><path d="M13 25.4 l3 1 M23 25.4 l-3 1" stroke="{INK}" stroke-width="1.1" stroke-linecap="round"/><path d="M16 30.4 q2 -1.4 4 0" stroke="{INK}" stroke-width="1.1" fill="none" stroke-linecap="round"/>""")


# Behind it: hills of ice cream at night, with lollipops, candy canes and little houses, their windows lit.
def candyland():
    random.seed(21)
    w, h = 1024, 420
    line = lambda base, amp, k, ph: [(x, base - amp * math.sin(x / w * 2 * math.pi * k + ph)) for x in range(0, w + 1, 16)]
    path = lambda p: "M" + " L".join(f"{x} {y:.1f}" for x, y in p)
    s = ""
    def lolly(x, y, q, c):
        return f'<g transform="translate({x} {y:.0f}) scale({q})"><path d="M0 10 V-70" stroke="#e8dcf4" stroke-width="6"/><circle cy="-92" r="27" fill="{c}"/><path d="M0 -92 m0 -4 a5 5 0 0 1 6 6 a10 10 0 0 1 -14 5 a13 13 0 0 1 -2 -19 a17 17 0 0 1 24 1 a19 19 0 0 1 -4 28" stroke="#fff" stroke-width="4" fill="none" stroke-linecap="round" opacity="0.85"/></g>'
    def cane(x, y, q):
        d = "M0 10 V-52 q0 -18 16 -18 q16 0 16 16"
        return f'<g transform="translate({x} {y:.0f}) scale({q})" fill="none" stroke-linecap="round"><path d="{d}" stroke="#fff" stroke-width="12"/><path d="{d}" stroke="#d8304a" stroke-width="12" stroke-dasharray="9 13" stroke-linecap="butt"/></g>'
    def house(x, y, q):
        return f'<g transform="translate({x} {y:.0f}) scale({q})"><rect x="-30" y="-44" width="60" height="50" fill="#a85e30"/><path d="M-40 -40 L0 -80 L40 -40 Z" fill="#7a3d22"/><path d="M-42 -38 L0 -82 L42 -38" stroke="#fff" stroke-width="8" fill="none" stroke-linejoin="round" stroke-linecap="round"/><rect x="-20" y="-32" width="14" height="15" rx="3" fill="#ffd86a"/><rect x="6" y="-32" width="14" height="15" rx="3" fill="#ffd86a"/><rect x="-6" y="-16" width="12" height="22" rx="5" fill="#5a2a18"/></g>'
    for base, amp, k, ph, col, top in ((140, 36, 3, 0.4, "#5a4a9a", "#a898dc"), (226, 30, 2, 2.6, "#8a4a90", "#e0a8dc"), (312, 20, 3, 4.2, "#3f7f96", "#b8f0e8")):
        p = line(base, amp, k, ph)
        at = lambda x: p[x // 16][1]
        if base == 140: s += "".join(lolly(x, at(x), 0.7, c) for x, c in ((130, "#d85a8a"), (420, "#5aa8d8"), (690, "#d8a03a"), (930, "#8a6ad8")))
        elif base == 226: s += "".join(house(x, at(x), 0.8) for x in (210, 560, 860)) + "".join(cane(x, at(x), 0.8) for x in (90, 330, 730))
        else: s += "".join(lolly(x, at(x), 1, c) for x, c in ((60, "#e8506a"), (300, "#4fbf7a"), (780, "#e8506a"), (985, "#4f9fe0"))) + "".join(cane(x, at(x), 1) for x in (170, 440, 640, 900))
        s += f'<path d="{path(p)} V{h} H0 Z" fill="{col}"/><path d="{path(p)}" stroke="{top}" stroke-width="11" fill="none" stroke-linejoin="round"/>'
        for _ in range(34):         # sprinkles
            x = random.randrange(10, w - 10); y = at(x) + random.randrange(20, 90); a = random.random() * 3.14
            s += f'<path d="M{x} {y:.0f} l{7 * math.cos(a):.1f} {7 * math.sin(a):.1f}" stroke="{random.choice(("#ff9ab8", "#ffe27a", "#8ef0ff", "#b0f0a0"))}" stroke-width="3" stroke-linecap="round" opacity="0.7"/>'
    return s


save("spr_xmas_candy_0", 1024, 420, candyland())


# ---------- The Nightmare Before Hissmas (LETTER HISS-TERIA, level 4): Halloween, Christmas and chocolate, all crooked ----------
def curl(cx, cy, r, turns, start, way=1, n=9):      # points of a spiral, from its outside in; it starts at the angle start
    m = int(turns * n)
    return [(cx + r * (1 - k / m * 0.86) * math.cos(math.radians(start + way * 360 * turns * k / m)), cy + r * (1 - k / m * 0.86) * math.sin(math.radians(start + way * 360 * turns * k / m))) for k in range(m + 1)]


def drips(w, c, d=0):       # icing that runs down from the top of a piece of a platform
    return f'<path d="M0 0 H{w} V{4 + d} Q30 {7 + d} 28 {5 + d} Q25.4 {3 + d} 24 {6 + d} V{11 + d} Q22.4 {13.4 + d} 20.8 {11 + d} V{6 + d} Q18 {4 + d} 15 {5.4 + d} Q12.6 {7 + d} 11 {5 + d} V{8 + d} Q9.4 {10.4 + d} 7.8 {8 + d} V{5 + d} Q4 {3.4 + d} 0 {4 + d} Z" fill="{c}"/>'


# A piece of a platform: a bar of chocolate with white icing; of a branch of the tree; of a block; and of the screen's walls, with candy corn.
save("spr_xmas_choc_0", 32, 20, '<rect width="32" height="20" fill="#5a2f1c"/><rect y="17" width="32" height="3" fill="#2a120a"/>' + "".join(f'<rect x="{x}" y="7" width="13.6" height="9" rx="1.6" fill="#7a452a"/><path d="M{x + 1} 15 V8 H{x + 12.6}" stroke="#a8683f" stroke-width="1.5" fill="none"/><path d="M{x + 1.6} 15.4 H{x + 13} V8.6" stroke="#3a1c10" stroke-width="1.3" fill="none"/>' for x in (1.2, 17.2))
     + drips(32, "#c8b0d8", 1.2) + drips(32, "#fff") + '<path d="M4 2 l2.6 1 M13 2.4 l2.8 -1 M27 1.4 l2.4 1.4" stroke="#ff8a1e" stroke-width="1.7" stroke-linecap="round"/><path d="M18.4 1.6 l2.4 1.2 M9 1.2 l-1.8 1.4" stroke="#7a3ac0" stroke-width="1.7" stroke-linecap="round"/>')
save("spr_xmas_bark_0", 32, 20, '<rect width="32" height="20" fill="#4a3246"/><rect y="17" width="32" height="3" fill="#1e1020"/><path d="M0 9 Q8 6.6 16 9.4 T32 9 M0 13 Q6 15.4 13 12.8 T26 13.6 T32 13" stroke="#2c1a2c" stroke-width="1.6" fill="none"/><path d="M0 7 Q9 5 17 7.2 T32 7" stroke="#6e4c66" stroke-width="1.4" fill="none"/><path d="M18 14 a3 2 0 1 1 5 0 a2 1.2 0 1 1 -3.4 0" stroke="#2c1a2c" stroke-width="1.3" fill="none"/>'
     + '<path d="M0 0 H32 V4.2 Q29 6.6 26 4.4 Q22 2.8 18.4 5 Q15 7 11.4 4.6 Q8 2.8 4.6 5 Q2 6.2 0 4.2 Z" fill="#b4bce0"/><path d="M0 0 H32 V3 Q29 5.2 26 3.2 Q22 1.8 18.4 3.8 Q15 5.6 11.4 3.4 Q8 1.8 4.6 3.8 Q2 5 0 3 Z" fill="#fff"/>')
save("spr_xmas_chocwall_0", 32, 32, '<rect width="32" height="32" fill="#4a2616"/>' + "".join(f'<rect x="{x}" y="{y}" width="14" height="14" rx="2" fill="#6e3d25"/><path d="M{x + 1} {y + 13} V{y + 1} H{y * 0 + x + 13}" stroke="#a0633c" stroke-width="1.8" fill="none"/><path d="M{x + 1.4} {y + 13.2} H{x + 13.2} V{y + 1.4}" stroke="#30160c" stroke-width="1.6" fill="none"/>' for x in (1, 17) for y in (1, 17)))
save("spr_xmas_wall5_0", 32, 32, """<rect width="32" height="32" fill="#2c1c4a"/><path d="M0 0 H32 L16 16 Z" fill="#8a6cc4"/><path d="M0 0 L16 16 L0 32 Z" fill="#5e4696"/><path d="M32 0 V32 L16 16 Z" fill="#38265e"/><path d="M0 32 L16 16 L32 32 Z" fill="#1c1032"/><rect x="6" y="6" width="20" height="20" fill="#241640"/>
<clipPath id="ccn"><path d="M16 7.6 Q18.6 8 20 12 L23.4 21 Q23.6 24.4 16 24.4 Q8.4 24.4 8.6 21 L12 12 Q13.4 8 16 7.6 Z"/></clipPath><g clip-path="url(#ccn)"><rect width="32" height="32" fill="#c8862a"/><rect width="32" height="19.4" fill="#c05a1e"/><rect width="32" height="13" fill="#d8d0e0"/></g><path d="M13.4 13 L11 20" stroke="#fff" stroke-width="1.5" stroke-linecap="round" opacity="0.4"/>""")


# The crooked tree, 560 x 600: its roots stand in the river, its middle is at 280, and the branches lie under the platforms.
def crooktree():
    bark, light = [], []
    def limb(pts, ws): bark.append(taper(pts, ws))
    limb([(284, 506), (270, 420), (292, 330), (270, 236), (282, 150)], [78, 52, 46, 36, 30])
    for x1, x2, y in ((262, 214, 596), (298, 350, 596), (274, 250, 600), (290, 316, 600)): limb([(x1, 486), ((x1 + x2) / 2 + (-10 if x2 < 280 else 10), 520), (x2, y)], [34, 24, 12])
    for d in (-1, 1):
        k = 0 if d < 0 else 1
        X = lambda o: 280 + d * o
        for a, y, r, turns in ((((14, 440), (60, 416), (130, 412), (176, 406)), 395, 22, 1.7), (((10, 350), (44, 330), (92, 326)), 310, 17, 1.6), (((8, 282), (60, 262), (130, 246), (200, 243), (256, 238)), 225, 21 + 3 * k, 1.9), (((4, 176), (40, 160), (80, 156)), 140, 18, 1.6), (((60, 166), (110, 150), (160, 104), (208, 94), (238, 90)), 75, 22, 1.8)):
            pts = [(X(o), q) for o, q in a]
            ex, ey = pts[-1]
            pts += [(x, q) for x, q in curl(ex + d * 2, ey + r, r, turns, -90, d)[1:]]
            n = len(pts)
            m = len(a); limb(pts, [(30 if y != 310 and y != 140 else 24) - 17 * i / (m - 1) if i < m else max(2.4, 11 * (1 - (i - m) / (n - m)) ** 0.8) for i in range(n)])
        for x, q, dx, dy in ((X(40), 408, 14, 44), (X(118), 250, 10, 34), (X(150), 414, 6, 26), (X(20), 300, 34, -26), (X(196), 246, 12, 30)): limb([(x, q), (x + d * dx * 0.3, q + dy * 0.6), (x + d * dx, q + dy)], [9, 6, 2.6])
    s = "".join(f'<path d="{p}" fill="#120a1c" stroke="#120a1c" stroke-width="5" stroke-linejoin="round"/>' for p in bark) + "".join(f'<path d="{p}" fill="#3a2638"/>' for p in bark)
    s += '<path d="M262 486 Q252 420 274 334 Q256 250 270 176 M280 480 Q272 420 290 340 Q272 262 280 190 M300 484 Q290 430 304 350" stroke="#593c54" stroke-width="3" fill="none" stroke-linecap="round"/><path d="M272 470 Q266 440 272 410 M288 300 Q280 270 278 246" stroke="#1e1222" stroke-width="3" fill="none" stroke-linecap="round"/>'
    # Its face: two hollow eyes and a stitched smile.
    s += '<path d="M258 366 Q264 350 276 360 Q278 374 268 378 Q258 378 258 366 Z M290 360 Q302 348 310 362 Q312 376 300 378 Q290 376 290 360 Z" fill="#0c0612"/><circle cx="268" cy="368" r="3.4" fill="#ffb02e"/><circle cx="300" cy="367" r="3.4" fill="#ffb02e"/><path d="M256 396 Q284 420 312 394" stroke="#0c0612" stroke-width="4" fill="none" stroke-linecap="round"/><path d="M264 396 l-3 10 M274 401 l-2 11 M285 403 v11 M296 401 l2 11 M306 395 l3 10" stroke="#0c0612" stroke-width="2.6" stroke-linecap="round"/>'
    return s


save("spr_xmas_crooktree_0", 560, 600, crooktree())


# The worm in the chocolate, striped like a stocking, in a hat: 0 its mouth shut, 1 open, with a smaller head inside. Its top is at y 0.
def chocworm(f):
    d = "M16 200 Q8 160 18 120 Q26 90 18 62 V48 H62 V62 Q54 90 62 120 Q72 160 64 200 Z"
    s = f'<clipPath id="cwm{f}"><path d="{d}"/></clipPath><path d="{d}" fill="#f2eef8"/><g clip-path="url(#cwm{f})">' + "".join(f'<path d="M-4 {y} Q40 {y + 16} 84 {y} V{y + 12} Q40 {y + 28} -4 {y + 12} Z" fill="#2e2440"/>' for y in range(56, 210, 25)) + f'<path d="M58 40 Q48 95 54 125 Q62 165 54 210 H84 V40 Z" fill="#1a1030" opacity="0.28"/></g><path d="{d}" fill="none" stroke="{INK}" stroke-width="2.4"/>'
    if f == 0:
        s += f'<path d="M10 52 Q6 22 40 18 Q74 22 70 52 Q66 70 40 70 Q14 70 10 52 Z" fill="#f2eef8" stroke="{INK}" stroke-width="2.4"/><path d="M12 42 Q40 54 68 42 V33 Q40 44 13 33 Z" fill="#2e2440"/><path d="M15 57 Q40 67 65 57" stroke="#7a2ac0" stroke-width="5" fill="none" stroke-linecap="round"/><path d="M20 58 l3 5 l3 -4 l4 5 l3 -4 l4 5 l3 -5 l4 5 l3 -5 l4 4 l3 -5 l3 3 l3 -5" stroke="{INK}" stroke-width="1.5" fill="none"/>'
        ey, hat_y = 40, 0
    else:
        s += f'<path d="M4 58 Q0 22 40 18 Q80 22 76 58 Q72 84 40 84 Q8 84 4 58 Z" fill="#f2eef8" stroke="{INK}" stroke-width="2.4"/><path d="M8 40 Q40 48 72 40 V32 Q40 40 11 32 Z" fill="#2e2440"/><ellipse cx="40" cy="62" rx="29" ry="18" fill="#7a2ac0" stroke="{INK}" stroke-width="2"/><ellipse cx="40" cy="62" rx="24" ry="14" fill="#1a0a20"/>'
        s += "".join(f'<path d="M{40 + 25 * math.cos(a) - 3.4:.1f} {62 + 14.6 * math.sin(a):.1f} L{40 + 14 * math.cos(a):.1f} {62 + 7 * math.sin(a):.1f} L{40 + 25 * math.cos(a) + 3.4:.1f} {62 + 14.6 * math.sin(a):.1f} Z" fill="#fff" stroke="{INK}" stroke-width="0.9"/>' for a in (math.pi * k / 6 for k in (1, 2, 3, 4, 5, 7, 8, 9, 10, 11)))
        s += f'<circle cx="40" cy="64" r="8" fill="#4fd36a" stroke="{INK}" stroke-width="1.6"/><circle cx="37" cy="62.4" r="1.6" fill="#111"/><circle cx="43" cy="62.4" r="1.6" fill="#111"/><path d="M36 67 l2 1.6 l2 -1.6 l2 1.6 l2 -1.6" stroke="{INK}" stroke-width="1.3" fill="none"/>'
        ey, hat_y = 32, 0
    s += f'<circle cx="28" cy="{ey - 4}" r="7" fill="#ffe27a" stroke="{INK}" stroke-width="1.8"/><circle cx="52" cy="{ey - 4}" r="7" fill="#ffe27a" stroke="{INK}" stroke-width="1.8"/><circle cx="29.6" cy="{ey - 3}" r="2.5" fill="#111"/><circle cx="50.4" cy="{ey - 3}" r="2.5" fill="#111"/><path d="M19 {ey - 13} L34 {ey - 7} M61 {ey - 13} L46 {ey - 7}" stroke="{INK}" stroke-width="3" stroke-linecap="round"/>'
    return s + f'<g transform="translate(18 {hat_y - 1}) scale(1.1)">{hat("red")}</g>'


for f in range(2): save(f"spr_xmas_chocworm_{f}", 80, 200, chocworm(f))


# A pumpkin with a lantern's face, in a Santa hat, its foot at (26, 52): 0 a treat, smiling; 1 a trick, just as it gives itself away; 2 bursting open.
def lantern(f):
    c1, c2, glow = (("#ff9a2e", "#d8601a", "#fff2a0"), ("#9fd03a", "#5a8a1c", "#f0ffb0"), ("#ff9a2e", "#d8601a", "#fff2a0"))[f]
    s = f'<ellipse cx="13" cy="38" rx="10" ry="13" fill="{c2}" stroke="{INK}" stroke-width="1.8"/><ellipse cx="39" cy="38" rx="10" ry="13" fill="{c2}" stroke="{INK}" stroke-width="1.8"/><ellipse cx="26" cy="38" rx="14.6" ry="14" fill="{c1}" stroke="{INK}" stroke-width="1.8"/><path d="M12 28 Q8 34 9.6 42" stroke="#fff" stroke-width="2" opacity="0.45" fill="none" stroke-linecap="round"/>'
    if f == 0: s += f'<path d="M14 36 L18.4 29.4 L22.6 36 Z M29.4 36 L33.6 29.4 L38 36 Z M26 36.4 l2.2 3.6 h-4.4 Z" fill="{glow}" stroke="{INK}" stroke-width="1.1" stroke-linejoin="round"/><path d="M12.6 40.6 Q26 47 39.4 40.6 Q36 50 26 50 Q16 50 12.6 40.6 Z" fill="{glow}" stroke="{INK}" stroke-width="1.2" stroke-linejoin="round"/><path d="M19 43.4 v3.4 h3.6 v-2.6 M29.6 49.6 v-3.4 h3.6 v2.4" stroke="{INK}" stroke-width="1.2" fill="{c1}"/>'
    elif f == 1: s += f'<path d="M12.6 29 L23 35 L13.4 37 Z M39.4 29 L29 35 L38.6 37 Z" fill="{glow}" stroke="{INK}" stroke-width="1.1" stroke-linejoin="round"/><path d="M11.6 41 L16 44 L19 40.6 L22.6 44.4 L26 41 L29.4 44.4 L33 40.6 L36 44 L40.4 41 Q37 50.4 26 50.4 Q15 50.4 11.6 41 Z" fill="{glow}" stroke="{INK}" stroke-width="1.2" stroke-linejoin="round"/>'
    else: s += f'<path d="M9 33 L15 27.4 L20 33 L26 26.4 L32 33 L37 27.4 L43 33 Q41 37 26 37 Q11 37 9 33 Z" fill="#3a1408" stroke="{INK}" stroke-width="1.4" stroke-linejoin="round"/><ellipse cx="26" cy="33.6" rx="11" ry="2.6" fill="#ffd24a"/><path d="M15 41 q3 -4 6 0 M31 41 q3 -4 6 0" stroke="{INK}" stroke-width="2" fill="none" stroke-linecap="round"/><path d="M20 45 Q26 50 32 45" stroke="{INK}" stroke-width="2" fill="none" stroke-linecap="round"/>'
    top = {0: "translate(8.5 1) rotate(-4 18 18) scale(0.86)", 1: "translate(8.5 1) rotate(-4 18 18) scale(0.86)", 2: "translate(16 -2) rotate(20 18 18) scale(0.76)"}[f]
    return s + f'<g transform="{top}">{hat("red")}</g>'


for f in range(3): save(f"spr_xmas_lantern_{f}", 52, 54, lantern(f))


# The ghost of a marshmallow, dipped in chocolate, its middle at (22, 26): 0 floating, 1 "BOO!".
def mallow(f):
    up = 0 if f == 0 else 5
    s = f'<path d="M8 20 Q8 7 22 7 Q36 7 36 20 V40 Q33 47 29.4 41 Q26 36.6 22.6 42 Q19 48 15.4 41.4 Q12 37 8 43 Q5 32 8 20 Z" fill="#f8f4ff" stroke="{INK}" stroke-width="1.8" stroke-linejoin="round"/><path d="M7.4 21 Q7 7 22 7 Q37 7 36.6 21 Q34.6 25 32 21.4 Q29.6 17.6 27 21 V25 Q25 28 23 25 V20.6 Q19 16.6 16 20.6 Q13.6 24.4 11.4 21.4 Q9.4 19 7.4 21 Z" fill="#5a2f1c" stroke="{INK}" stroke-width="1.4" stroke-linejoin="round"/>'
    s += f'<path d="M8 {29 - up} Q3 {28 - up * 2} 4 {22 - up * 2} M36 {29 - up} Q41 {28 - up * 2} 40 {22 - up * 2}" stroke="{INK}" stroke-width="7" fill="none" stroke-linecap="round"/><path d="M8 {29 - up} Q3 {28 - up * 2} 4 {22 - up * 2} M36 {29 - up} Q41 {28 - up * 2} 40 {22 - up * 2}" stroke="#f8f4ff" stroke-width="3.8" fill="none" stroke-linecap="round"/>'
    s += f'<ellipse cx="16.6" cy="27" rx="3.4" ry="{4.2 + f}" fill="#111"/><ellipse cx="28.4" cy="27" rx="3.4" ry="{4.2 + f}" fill="#111"/><circle cx="17.6" cy="25.6" r="1.1" fill="#fff"/><circle cx="29.4" cy="25.6" r="1.1" fill="#fff"/><ellipse cx="22.4" cy="{34 + f}" rx="{2.6 + f * 1.6}" ry="{2 + f * 3}" fill="#111"/>'
    return s + f'<g transform="translate(10 -1) rotate(8 12 12) scale(0.6)">{hat("green")}</g>'


for f in range(2): save(f"spr_xmas_mallow_{f}", 44, 50, mallow(f))


# Behind it: the moon, a hill that curls at its top, crooked houses, a graveyard with candy canes, and candles in the snow.
def nightmare():
    random.seed(31)
    w, h = 1024, 590
    s = f'<linearGradient id="nms" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#120a2e"/><stop offset="0.5" stop-color="#3a1c5e"/><stop offset="0.8" stop-color="#8a3a5a"/><stop offset="1" stop-color="#d8702e"/></linearGradient><radialGradient id="nmh" cx="0.5" cy="0.5" r="0.5"><stop offset="0.6" stop-color="#ffe9a0" stop-opacity="0.5"/><stop offset="1" stop-color="#ffd060" stop-opacity="0"/></radialGradient><rect width="{w}" height="{h}" fill="url(#nms)"/>'
    for _ in range(70): s += f'<circle cx="{random.randrange(w)}" cy="{random.randrange(260)}" r="{random.choice((0.8, 1.1, 1.6))}" fill="#fff" opacity="{random.uniform(0.3, 0.8):.2f}"/>'
    s += '<circle cx="452" cy="205" r="250" fill="url(#nmh)"/><circle cx="452" cy="205" r="172" fill="#f0d88a"/>' + "".join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#d8b866" opacity="0.7"/>' for x, y, r in ((380, 140, 24), (520, 110, 15), (548, 240, 30), (400, 280, 18), (346, 216, 12), (480, 330, 20), (590, 168, 10)))
    for x, y, k in ((120, 120, 1), (800, 90, -1), (930, 190, 1), (250, 60, -1)):     # clouds that curl
        s += f'<g transform="translate({x} {y}) scale({k} 1)" stroke="#6a4a90" stroke-width="7" fill="none" stroke-linecap="round" opacity="0.6"><path d="M-80 14 H40 q26 0 26 -20 q0 -16 -16 -16 q-13 0 -13 12 q0 9 9 9"/><path d="M-50 28 H70"/></g>'
    far, mid, near = "#33204e", "#25163c", "#160c26"
    def hill(pts, c, snow):
        d = "M" + " ".join(("C" if i % 3 == 1 else "") + f"{x} {y}" for i, (x, y) in enumerate(pts))
        return f'<path d="{d} V{h} H{pts[0][0]} Z" fill="{c}"/><path d="{d}" stroke="{snow}" stroke-width="6" fill="none" stroke-linecap="round"/>'
    s += hill([(0, 400), (120, 330), (220, 440), (360, 410), (500, 380), (560, 440), (700, 420), (800, 400), (900, 330), (1024, 380)], far, "#8a78b8")
    # The hill that curls.
    c = [(690, 600), (740, 470), (820, 380), (846, 290), (836, 222), (790, 196)] + curl(780, 236, 42, 1.4, -70, -1)[1:]
    n = len(c)
    s += f'<path d="{taper(c, [240, 150, 92, 64, 46, 38] + [max(7, 34 * (1 - k / (n - 6))) for k in range(n - 6)])}" fill="{mid}"/><path d="M868 330 Q884 262 852 216 Q824 178 780 184" stroke="#a894d8" stroke-width="7" fill="none" stroke-linecap="round"/>'
    def house(x, y, q, lean):       # tall, thin and leaning
        g = f'<g transform="translate({x} {y}) scale({q}) skewX({lean})"><path d="M-24 0 L-32 -110 L30 -118 L24 0 Z" fill="{mid}"/><path d="M-44 -100 Q-14 -130 -6 -190 Q8 -132 44 -108 Z" fill="{near}"/><path d="M-44 -100 Q-14 -130 -6 -190 Q8 -132 44 -108" stroke="#b4a4e0" stroke-width="6" fill="none" stroke-linejoin="round" stroke-linecap="round"/><path d="M20 -128 l2 -36 h14 l-1 46 Z" fill="{near}"/>'
        for wx, wy, r in ((-14, -84, 8), (12, -88, 8), (-12, -48, 8), (0, -140, 6)): g += f'<ellipse cx="{wx}" cy="{wy}" rx="{r}" ry="{r * 1.35}" fill="#ffc84a"/><path d="M{wx} {wy - r * 1.35} V{wy + r * 1.35} M{wx - r} {wy} H{wx + r}" stroke="{near}" stroke-width="2"/>'
        return g + f'<path d="M4 0 V-26 Q12 -38 20 -26 V0 Z" fill="{near}"/></g>'
    s += house(96, 440, 1.05, -8) + house(186, 452, 0.8, 9) + house(936, 440, 0.95, 7) + house(600, 446, 0.7, -9)
    s += hill([(0, 440), (100, 400), (200, 470), (330, 450), (460, 430), (560, 480), (690, 452), (820, 424), (920, 480), (1024, 440)], mid, "#9484c4")
    for x, y, q, lean in ((60, 500, 1, -6), (252, 498, 0.9, 8), (390, 486, 0.8, -9), (680, 494, 0.9, 6), (860, 494, 1, -7), (970, 510, 0.85, 9)):      # gravestones, and candy canes beside them
        s += f'<g transform="translate({x} {y}) scale({q}) rotate({lean})"><path d="M-20 14 V-30 Q-20 -50 0 -50 Q20 -50 20 -30 V14 Z" fill="#4a3a68"/><path d="M-21 -30 Q-20 -51 0 -51 Q20 -51 21 -30" stroke="#d8ccf4" stroke-width="6" fill="none" stroke-linecap="round"/><path d="M0 -36 V-10 M-9 -27 H9" stroke="#2a1c44" stroke-width="5" stroke-linecap="round"/><path d="M34 14 V-26 q0 -13 11 -13 q11 0 11 11" stroke="#e8e0f0" stroke-width="8" fill="none" stroke-linecap="round"/><path d="M34 14 V-26 q0 -13 11 -13 q11 0 11 11" stroke="#a82a48" stroke-width="8" fill="none" stroke-dasharray="6 8"/></g>'
    s += hill([(0, 520), (140, 490), (260, 540), (400, 520), (540, 500), (640, 540), (760, 522), (880, 500), (960, 540), (1024, 520)], near, "#7c6cb0")
    for x in range(8, w, 26):       # an iron fence, a little crooked
        y = 528 + 8 * math.sin(x * 0.012); d = 4 * math.sin(x * 1.7)
        s += f'<path d="M{x} {y + 44:.0f} L{x + d:.1f} {y - 4:.0f} l-4 2 l4 -12 l4 12 l-4 -2" stroke="#0a0514" stroke-width="3.4" fill="#0a0514" stroke-linejoin="round"/>'
    s += f'<path d="M0 542 Q256 556 512 540 T1024 542 M0 562 Q256 576 512 560 T1024 562" stroke="#0a0514" stroke-width="4" fill="none"/>'
    for x, y, q in ((150, 578, 1), (330, 580, 0.8), (720, 580, 0.9), (905, 578, 1.1)):      # candles in the snow (no pumpkins: they'd look like those of the game)
        s += f'<g transform="translate({x} {y}) scale({q})"><circle cy="-40" r="26" fill="#ffb04a" opacity="0.25"/><path d="M-26 6 q8 -14 20 -9 q10 -8 18 1 q10 -1 14 8 Z" fill="#8a7cc0"/><path d="M-5 0 V-30 h10 V0 Z M8 2 V-18 h8 V2 Z" fill="#d8cce8"/><path d="M0 -31 q-6 -7 0 -16 q6 9 0 16 Z M12 -19 q-5 -6 0 -13 q5 7 0 13 Z" fill="#ffd24a"/></g>'
    return s


save("spr_xmas_nightmare_0", 1024, 590, nightmare())


# ---------- BEST SERVED COLD: the machine behind each snake ----------
# The mast: a candy cane as thick as a post, in a box of snow. Its foot is at the bottom, in the middle.
def snowmast():
    s = f'<clipPath id="smc"><rect x="17" y="12" width="18" height="372" rx="8"/></clipPath><rect x="17" y="12" width="18" height="372" rx="8" fill="#fff"/><g clip-path="url(#smc)">'
    for y in range(-10, 400, 30): s += f'<path d="M14 {y + 18} L38 {y} V{y + 14} L14 {y + 32} Z" fill="#e2283c"/>'
    s += f'<rect x="29" y="12" width="6" height="372" fill="#2a1a50" opacity="0.18"/><rect x="19.5" y="12" width="3" height="372" fill="#fff" opacity="0.6"/></g><rect x="17" y="12" width="18" height="372" rx="8" fill="none" stroke="{INK}" stroke-width="2.4"/>'
    s += f'<circle cx="26" cy="11" r="9" fill="url(#gold)" stroke="{INK}" stroke-width="2"/><path d="M21 9 Q23 5 27 5" stroke="#fff" stroke-width="2" fill="none" stroke-linecap="round" opacity="0.8"/>'
    s += f'<rect x="4" y="352" width="44" height="34" rx="4" fill="#a8642a" stroke="{INK}" stroke-width="2.2"/><path d="M6 363 H46 M6 374 H46" stroke="#6e3c16" stroke-width="1.8"/><path d="M8 355 V384 M44 355 V384" stroke="#c98a4a" stroke-width="3"/>'
    return s + '<path d="M1 354 Q3 345 11 347 Q16 340 25 345 Q34 339 40 346 Q50 345 51 354 Q47 361 41 356 Q35 364 28 357 Q20 363 14 356 Q6 362 1 354 Z" fill="#8fbdec"/><path d="M1 351 Q3 343 11 345 Q16 338 25 343 Q34 337 40 344 Q50 343 51 351 Q47 357 41 353 Q35 360 28 354 Q20 359 14 353 Q6 358 1 351 Z" fill="#f6fbff"/>'


save("spr_xmas_snowmast_0", 52, 386, snowmast())


# The crate of snow that rolls on the rails: open at the top (the heap is drawn behind it) and at the bottom (the doors).
def snowcrate():
    s = f'<path d="M6 6 H138 L130 52 H14 Z" fill="#b06c30" stroke="{INK}" stroke-width="2.4" stroke-linejoin="round"/><path d="M9 21 H135 M11 36 H132" stroke="#6e3c16" stroke-width="2"/><path d="M10 10 H134" stroke="#dca060" stroke-width="2.4" opacity="0.8"/>'
    for x, l in ((22, 2), (118, -2)): s += f'<path d="M{x - 6} 5 H{x + 6} L{x + 6 + l} 53 H{x - 6 + l} Z" fill="#e2283c" stroke="{INK}" stroke-width="2"/><circle cx="{x}" cy="14" r="2" fill="#ffe27a"/><circle cx="{x + l}" cy="44" r="2" fill="#ffe27a"/>'
    s += f'<path d="M72 13 L77 24 L89 25 L80 33 L83 45 L72 38.6 L61 45 L64 33 L55 25 L67 24 Z" fill="url(#gold)" stroke="{INK}" stroke-width="1.8" stroke-linejoin="round"/>'
    for x in (30, 114): s += f'<circle cx="{x}" cy="55" r="8" fill="#7c8ab4" stroke="{INK}" stroke-width="2.2"/><circle cx="{x}" cy="55" r="3" fill="#dfe8ff" stroke="{INK}" stroke-width="1.2"/>'
    return s + '<path d="M3 8 Q6 1 14 4 Q20 -1 28 3 L28 6 Q24 13 18 8 Q12 15 8 9 Q4 13 3 8 Z M141 8 Q138 1 130 4 Q124 -1 116 3 L116 6 Q120 13 126 8 Q132 15 136 9 Q140 13 141 8 Z" fill="#f6fbff"/>'


save("spr_xmas_snowcrate_0", 144, 65, snowcrate())

# One of its two doors, hinged on the left.
save("spr_xmas_trapdoor_0", 60, 14, f'<rect x="3" y="2" width="55" height="9.4" rx="2" fill="#c47c38" stroke="{INK}" stroke-width="2"/><path d="M8 6.6 H54" stroke="#7a4418" stroke-width="1.5"/><path d="M12 2 V11.4 M46 2 V11.4" stroke="{INK}" stroke-width="5"/><path d="M12 3 V10.4 M46 3 V10.4" stroke="#9aa8d0" stroke-width="2.6"/><circle cx="4.6" cy="6.8" r="3.6" fill="#7c8ab4" stroke="{INK}" stroke-width="1.6"/>')


# The plank that keeps the doors shut: whole (0), and with more cracks after each snowball (1 to 5).
def snowplank(f):
    s = f'<rect x="2" y="3" width="88" height="13" rx="2.5" fill="#e0a860" stroke="{INK}" stroke-width="2"/><path d="M7 7.4 H40 M52 12 H84 M20 12 H34" stroke="#a8702e" stroke-width="1.4" stroke-linecap="round"/>'
    for x in (9, 83): s += f'<circle cx="{x}" cy="9.5" r="3" fill="#9aa8d0" stroke="{INK}" stroke-width="1.4"/>'
    cracks = ["M46 3 L43 8 L47 11", "M47 11 L44 16 M43 8 L36 9", "M30 16 L33 11 L29 7 M47 11 L56 9", "M62 3 L59 8 L64 12 L61 16 M29 7 L22 6", "M46 3 L43 8 L47 11 L44 16 M64 12 L73 10 M22 6 L18 12"]
    for k in range(f): s += f'<path d="{cracks[k]}" stroke="#3a1c10" stroke-width="{1.5 + f * 0.22:.2f}" fill="none" stroke-linejoin="round" stroke-linecap="round"/>'
    if f >= 3: s += f'<path d="M40 3 L46 0 L49 4 Z M42 16 L47 19 L50 15 Z" fill="#f4d090" stroke="{INK}" stroke-width="1"/>'
    if f >= 5: s += f'<path d="M58 3 L61 -1 L66 4 Z M26 16 L30 19.6 L34 15 Z" fill="#f4d090" stroke="{INK}" stroke-width="1"/>'
    return s


for f in range(6): save(f"spr_xmas_snowplank_{f}", 92, 20, snowplank(f))

# The cog that carries the net up and down the mast.
save("spr_xmas_cog_0", 40, 40, "".join(f'<rect x="16.4" y="1.6" width="7.2" height="9" rx="1.6" fill="#8c9ac6" stroke="{INK}" stroke-width="1.8" transform="rotate({a} 20 20)"/>' for a in range(0, 360, 45)) + f'<circle cx="20" cy="20" r="13" fill="#a9b6de" stroke="{INK}" stroke-width="2"/><circle cx="20" cy="20" r="8" fill="none" stroke="#6a78a8" stroke-width="2"/><path d="M20 12 V28 M12 20 H28" stroke="#6a78a8" stroke-width="2.4"/><circle cx="20" cy="20" r="4" fill="url(#gold)" stroke="{INK}" stroke-width="1.6"/>')

# A big heap of snow: in the crate, and over the snake that lost. Its foot is at the bottom, in the middle.
save("spr_xmas_heap_0", 184, 92, '<path d="M2 91 Q6 76 20 74 Q22 58 38 56 Q42 36 60 34 Q68 12 90 10 Q114 8 122 30 Q142 32 146 54 Q162 56 165 72 Q180 76 182 91 Z" fill="#7faae0"/><path d="M6 91 Q9 79 22 77 Q26 61 41 59 Q46 40 62 38 Q70 16 90 14 Q111 13 119 34 Q138 36 142 57 Q157 59 161 75 Q175 79 178 91 Z" fill="url(#snow)"/><path d="M52 60 Q58 48 70 46 M82 26 Q92 19 102 25 M124 62 Q131 56 137 64 M30 82 Q36 72 46 74 M92 60 Q104 50 114 58 M70 80 Q82 72 92 80" stroke="#9cc4f0" stroke-width="3" fill="none" stroke-linecap="round" opacity="0.75"/><path d="M68 32 Q74 20 86 18" stroke="#fff" stroke-width="4" fill="none" stroke-linecap="round"/>')


# ---------- GODS REST YE MERRY: four gods round a column ----------
# Their heads, as one sheet of cells of GCW x GCH, so a head can turn round: a column for each 15 degrees from 0 (it looks at us)
# over 90 (to the right) to 120; three rows for each god (Frost, Holly, Yule, Night): asleep, half awake, awake. (State 3, furious, is a
# sheet of its own, with a row for each god.) All that is on a head
# is put on a round shape, at an angle and a height, and drawn as seen from the front. Its middle is at (GCX, GCY) of a cell.
GCW, GCH, GCX, GCY, GRX, GRY = 128, 140, 64, 82, 41, 48
GODS = [dict(face="#9fd0ee", dark="#3f78ac", light="#dcf4ff", gem="#38c4ff", glow="#d8fbff", band="#dfe8ff"),
        dict(face="#8ccf8c", dark="#35784a", light="#d2f4bc", gem="#3fdc58", glow="#eaffb0", band="url(#gold)"),
        dict(face="#eda070", dark="#a0452a", light="#ffd8ac", gem="#ff4a34", glow="#fff0a0", band="url(#gold)"),
        dict(face="#a894e4", dark="#51409a", light="#dcd0ff", gem="#ffd23c", glow="#fff6c0", band="url(#gold)")]


# Furious: the same faces, red with rage.
RAGE = [dict(face="#d8606c", dark="#6a1c4c", light="#ffc4c8", gem="#ff2a1c", glow="#fff27a", band="#dfe8ff"),
        dict(face="#cc5c3c", dark="#5c2a1c", light="#ffc08a", gem="#ff2a1c", glow="#fff27a", band="url(#gold)"),
        dict(face="#e8381c", dark="#78100c", light="#ffa060", gem="#ff2a1c", glow="#fff27a", band="url(#gold)"),
        dict(face="#c8408c", dark="#501058", light="#ffb4e0", gem="#ff2a1c", glow="#fff27a", band="url(#gold)")]


def hull(pts):
    pts = sorted(set(pts))
    def half(ps):
        out = []
        for p in ps:
            while len(out) > 1 and (out[-1][0] - out[-2][0]) * (p[1] - out[-2][1]) - (out[-1][1] - out[-2][1]) * (p[0] - out[-2][0]) <= 0: out.pop()
            out.append(p)
        return out[:-1]
    return half(pts) + half(pts[::-1])


def godhead(who, state, yaw):
    fury, key = state == 3, f"{who}{state}{yaw}"
    c, state = (RAGE if fury else GODS)[who], min(state, 2)
    def P(phi, y, out=0.0):
        a = math.radians(yaw + phi)
        return GCX + (GRX * math.sqrt(max(0, 1 - (y / GRY) ** 2)) + out) * math.sin(a), GCY + y, math.cos(a)
    def line(pts): return "M" + " L".join(f"{x:.1f} {y:.1f}" for x, y, *_ in pts)
    def shape(pts, fill, sw=2.2, extra=""): return f'<path d="{line(pts)} Z" fill="{fill}" stroke="{INK}" stroke-width="{sw}" stroke-linejoin="round" {extra}/>'
    def strip(pts, col, w):       # a line on the head, only where it can be seen
        s, run = "", []
        for p in pts + [(0, 0, -1)]:
            if p[2] > 0.02: run.append(p)
            else:
                if len(run) > 1: s += f'<path d="{line(run)}" stroke="{col}" stroke-width="{w}" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
                run = []
        return s

    # The crown: a ring of things round the head, the ones behind it first.
    def jewel(k):
        phi = k * 30
        x, y, d = P(phi, -35, 1)
        lean = (x - GCX) * 0.16
        w = 4 + 6 * abs(d)
        if who == 0:
            h = 33 if k % 2 == 0 else 21
            return f'<path d="M{x - w:.1f} {y + 3:.1f} L{x + lean - w * 0.5:.1f} {y - h * 0.62:.1f} L{x + lean * 1.6:.1f} {y - h:.1f} L{x + lean + w * 0.6:.1f} {y - h * 0.55:.1f} L{x + w:.1f} {y + 3:.1f} Z" fill="url(#ice)" stroke="{INK}" stroke-width="1.8" stroke-linejoin="round"/><path d="M{x - w * 0.3:.1f} {y - 3:.1f} L{x + lean * 1.3:.1f} {y - h * 0.8:.1f}" stroke="#fff" stroke-width="1.6" opacity="0.8"/>'
        if who == 1:
            t = lean * 3.2
            leaf = f'<g transform="translate({x:.1f} {y + 2:.1f}) rotate({t:.1f}) scale({0.55 + 0.45 * abs(d):.2f} 1)"><path d="M0 2 Q-5 -3 -10 -4 Q-7 -9 -11 -14 Q-6 -15 -7 -21 Q-3 -22 0 -31 Q3 -22 7 -21 Q6 -15 11 -14 Q7 -9 10 -4 Q5 -3 0 2 Z" fill="url(#green)" stroke="{INK}" stroke-width="1.8" stroke-linejoin="round"/><path d="M0 0 V-24" stroke="#a8f0a0" stroke-width="1.4" opacity="0.7"/></g>'
            return leaf + (f'<circle cx="{x:.1f}" cy="{y - 1:.1f}" r="5" fill="url(#red)" stroke="{INK}" stroke-width="1.6"/><circle cx="{x - 1.6:.1f}" cy="{y - 2.8:.1f}" r="1.3" fill="#fff"/>' if k % 2 == 0 else "")
        if who == 2:
            h = 36 if k % 2 == 0 else 25
            s = ""
            for q, col in ((1, "#ff6a28"), (0.62, "#ffc23c"), (0.32, "#fff4b8")): s += f'<path d="M{x:.1f} {y + 4:.1f} Q{x - w * 1.5 * q:.1f} {y - 3:.1f} {x - w * 0.5 * q + lean:.1f} {y - h * q * 0.6:.1f} Q{x + lean * 1.2:.1f} {y - h * q * 0.75:.1f} {x + lean * 1.8 + 2 * q:.1f} {y - h * q:.1f} Q{x + w * 1.3 * q + lean:.1f} {y - h * q * 0.5:.1f} {x + w * q:.1f} {y - 1:.1f} Q{x + w * 0.6 * q:.1f} {y + 4:.1f} {x:.1f} {y + 4:.1f} Z" fill="{col}"' + (f' stroke="{INK}" stroke-width="1.8" stroke-linejoin="round"/>' if q == 1 else "/>")
            return s
        h = 26 if k % 2 == 0 else 15
        s = f'<path d="M{x - 2:.1f} {y + 2:.1f} L{x + lean * 1.4:.1f} {y - h:.1f} L{x + 2:.1f} {y + 2:.1f} Z" fill="url(#gold)" stroke="{INK}" stroke-width="1.6"/>'
        return s + (star(x + lean * 1.4, y - h, 5 + 3.6 * abs(d)) if k % 2 == 0 else f'<circle cx="{x + lean * 1.4:.1f}" cy="{y - h:.1f}" r="3" fill="#fff" stroke="{INK}" stroke-width="1.4"/>')
    ring = sorted(((P(k * 30, -35)[2], k) for k in range(12)))
    s = "".join(jewel(k) for d, k in ring if d < 0)

    # What hangs from the chin: icicles, leaves, a beard of fire; Night has none.
    beard = ""
    if who < 3:
        for phi in range(-75, 76, 25):
            x, y, d = P(phi, 36, 3)
            if d < -0.2: continue
            h = {0: 22, 1: 15, 2: 24}[who] * (1 - abs(phi) / 130)
            w = 6 + 3 * max(0, d)
            fill = ("url(#ice)", "url(#green)", "#ff7a2c")[who]
            beard += f'<path d="M{x - w:.1f} {y - 6:.1f} Q{x - w * 0.6:.1f} {y + h * 0.5:.1f} {x:.1f} {y + h:.1f} Q{x + w * 0.6:.1f} {y + h * 0.5:.1f} {x + w:.1f} {y - 6:.1f} Z" fill="{fill}" stroke="{INK}" stroke-width="1.8" stroke-linejoin="round"/>'
            if who == 2: beard += f'<path d="M{x - w * 0.45:.1f} {y - 5:.1f} L{x:.1f} {y + h * 0.55:.1f} L{x + w * 0.45:.1f} {y - 5:.1f} Z" fill="#ffd04a"/>'
    s += beard

    def ear(side):
        x, y, d = P(side * 90, 2, 2)
        w = 4 + 6 * abs(d)
        e = f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{w:.1f}" ry="12" fill="{c["face"]}" stroke="{INK}" stroke-width="2.2"/><ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{w * 0.45:.1f}" ry="6.4" fill="{c["dark"]}"/>'
        if who == 3: return e + f'<path d="M{x - 3:.1f} {y + 13:.1f} a6.5 6.5 0 1 0 7 7 a5 5 0 1 1 -7 -7 Z" fill="url(#gold)" stroke="{INK}" stroke-width="1.5"/>'
        return e + f'<circle cx="{x:.1f}" cy="{y + 16:.1f}" r="4.6" fill="{("url(#ice)", "url(#red)", "url(#gold)")[who]}" stroke="{INK}" stroke-width="1.6"/>'
    ears = [(P(side * 90, 2)[2], side) for side in (-1, 1)]
    s += "".join(ear(side) for d, side in ears if d <= 0.05)

    # The head: an egg of carved stone.
    egg = f"M{GCX - GRX} {GCY - 6} Q{GCX - GRX} {GCY - GRY} {GCX} {GCY - GRY} Q{GCX + GRX} {GCY - GRY} {GCX + GRX} {GCY - 6} Q{GCX + GRX - 1} {GCY + 26} {GCX + 17} {GCY + 43} Q{GCX} {GCY + 54} {GCX - 17} {GCY + 43} Q{GCX - GRX + 1} {GCY + 26} {GCX - GRX} {GCY - 6} Z"
    lx = GCX + 26 * math.sin(math.radians(yaw)) - 6
    s += f'<radialGradient id="gf{key}" gradientUnits="userSpaceOnUse" cx="{lx:.0f}" cy="{GCY - 14}" r="66"><stop offset="0" stop-color="{c["light"]}"/><stop offset="0.45" stop-color="{c["face"]}"/><stop offset="1" stop-color="{c["dark"]}"/></radialGradient><clipPath id="gc{key}"><path d="{egg}"/></clipPath>'
    # (The chin sticks out a little, seen from the side.)
    chin, lip = P(0, 35, 1), P(0, 23, 3.5)
    if chin[2] > -0.3: s += f'<circle cx="{chin[0]:.1f}" cy="{chin[1]:.1f}" r="10" fill="{c["face"]}" stroke="{INK}" stroke-width="2.4"/>'
    s += f'<path d="{egg}" fill="url(#gf{key})" stroke="{INK}" stroke-width="2.6"/>'
    if chin[2] > -0.3: s += f'<circle cx="{chin[0]:.1f}" cy="{chin[1]:.1f}" r="8.8" fill="{c["face"]}"/><path d="M{chin[0] - 5:.1f} {chin[1] + 5:.1f} q5 4 10 0" stroke="{c["dark"]}" stroke-width="1.8" fill="none" stroke-linecap="round"/>'
    # Carved lines: a swirl on each cheek, stripes at the back of the head.
    for side in (-1, 1):
        s += strip([P(side * (56 + r * math.cos(a)), 14 + r * 0.62 * math.sin(a)) for r, a in ((13 * (1 - k / 22), k * 0.55) for k in range(20))], c["dark"], 2)
        s += strip([P(side * (118 + 6 * math.sin(k)), -24 + k * 8) for k in range(8)], c["dark"], 2.2)
        s += strip([P(side * (146 + 6 * math.sin(k)), -24 + k * 8) for k in range(8)], c["dark"], 2.2)
        if state == 0:
            x, y, d = P(side * 40, 12, 0)
            if d > 0.1: s += f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{8 * d:.1f}" ry="5" fill="#ff6a8a" opacity="0.38"/>'
    s += "".join(ear(side) for d, side in ears if d > 0.05)

    # The eyes: shut in a smile, half shut, or wide open and glowing.
    for side in (-1, 1):
        mid = P(side * 29, -5, 1)
        if mid[2] < 0.06: continue
        us = [k / 10 for k in range(11)]
        up = {0: 5, 1: 9, 2: 11}[state]
        top = [P(side * (13 + 32 * u), -5 - up * math.sin(math.pi * u) - (0 if state < 2 else 3 * u), 1) for u in us]
        low = [P(side * (13 + 32 * u), -5 + 7 * math.sin(math.pi * u) - (0 if state < 2 else 3 * u), 1) for u in us]
        whole = [p for p in top + low[::-1] if p[2] > -0.05]
        if state == 0:
            s += f'<path d="{line(whole)} Z" fill="{c["light"]}" opacity="0.85"/>' + strip(low, INK, 3)
            for u in (0.25, 0.5, 0.75):
                a, b = P(side * (13 + 32 * u), -5 + 7 * math.sin(math.pi * u), 1), P(side * (12 + 36 * u), 1 + 7 * math.sin(math.pi * u), 3)
                if a[2] > 0.05: s += f'<path d="{line([a, b])}" stroke="{INK}" stroke-width="2" stroke-linecap="round"/>'
        else:
            s += f'<clipPath id="ge{key}{side}"><path d="{line(whole)} Z"/></clipPath><path d="{line(whole)} Z" fill="{"#fff" if state == 1 else c["glow"]}" stroke="{INK}" stroke-width="2.6" stroke-linejoin="round"/>'
            ix, iy, d = P(side * 27, -5 + (1 if state == 1 else -1), 1)
            s += f'<g clip-path="url(#ge{key}{side})"><ellipse cx="{ix:.1f}" cy="{iy:.1f}" rx="{max(1.6, 6.4 * d):.1f}" ry="6.4" fill="{c["gem"]}" stroke="{INK}" stroke-width="1.4"/><ellipse cx="{ix:.1f}" cy="{iy:.1f}" rx="{max(0.9, 2.6 * d):.1f}" ry="3" fill="#120a1c"/><circle cx="{ix - 1.8 * d:.1f}" cy="{iy - 2.4:.1f}" r="1.4" fill="#fff"/>'
            if state == 1: s += f'<rect x="0" y="{GCY - 22}" width="{GCW}" height="18" fill="{c["face"]}"/><path d="M0 {GCY - 4} H{GCW}" stroke="{INK}" stroke-width="2.4"/>'
            s += "</g>"
    # The brows: heavy ones, low and angry when it's awake.
    for side in (-1, 1):
        if P(side * 27, -18, 3)[2] < -0.02: continue
        slope = 14 if fury else {0: -4, 1: 1, 2: 9}[state]
        s += strip([P(side * (9 + 38 * u), -20 - 4 * math.sin(math.pi * u) + slope * (1 - u) - (0 if state else 2), 3) for u in [k / 8 for k in range(9)]], INK, 8.4)
        s += strip([P(side * (9 + 38 * u), -20 - 4 * math.sin(math.pi * u) + slope * (1 - u) - (0 if state else 2), 3) for u in [k / 8 for k in range(9)]], ("#ffffff", "#2f8a48", "#7a2414", "#ffe08a")[who], 4.6)

    # The nose.
    nose = [P(0, -9, 3), P(0, 9, 15), P(0, 14, 11), P(-15, 13, 3), P(15, 13, 3)]
    if P(0, 9)[2] > -0.35:
        h = hull([(round(x, 1), round(y, 1)) for x, y, _ in nose])
        s += f'<path d="{line(h)} Z" fill="{c["face"]}" stroke="{INK}" stroke-width="2.4" stroke-linejoin="round"/>'
        a, b = P(0, -6, 4), P(0, 7, 13)
        s += f'<path d="{line([a, b])}" stroke="{c["light"]}" stroke-width="3" stroke-linecap="round"/>'
    # The mouth: a snore, a yawn, or a row of teeth.
    if lip[2] > -0.2:
        if state < 2:
            rx, ry = ((5, 3.6), (9, 8))[state]
            s += f'<ellipse cx="{lip[0]:.1f}" cy="{lip[1] + state * 1.5:.1f}" rx="{rx * (0.45 + 0.55 * max(0, lip[2])):.1f}" ry="{ry}" fill="#5a1430" stroke="{INK}" stroke-width="2.4"/>'
        elif fury:
            # (It roars.)
            whole = [p for p in [P(phi, 18 + abs(phi) * 0.14, 3) for phi in range(-36, 37, 9)] + [P(phi, 36 - abs(phi) * 0.16, 3) for phi in range(36, -37, -9)] if p[2] > -0.05]
            if len(whole) > 3:
                s += shape(whole, "#4a0818", 2.6)
                for phi in (-24, -12, 0, 12, 24):
                    for y0, y1 in ((18.6 + abs(phi) * 0.14, 25), (35 - abs(phi) * 0.16, 30)):
                        a, b, e = P(phi - 5, y0, 3), P(phi, y1, 3), P(phi + 5, y0, 3)
                        if b[2] > 0.1: s += shape([a, b, e], "#fff", 1)
        else:
            top = [P(phi, 20 + abs(phi) * 0.12, 3) for phi in range(-32, 33, 8)]
            low = [P(phi, 29 + abs(phi) * 0.02, 3) for phi in range(-32, 33, 8)]
            whole = [p for p in top + low[::-1] if p[2] > -0.05]
            if len(whole) > 3:
                s += shape(whole, "#fff", 2.4)
                s += strip([P(phi, 24.6 + abs(phi) * 0.07, 3.4) for phi in range(-32, 33, 8)], INK, 1.6)
                for phi in (-22, -11, 0, 11, 22):
                    a, b = P(phi, 20.6 + abs(phi) * 0.12, 3), P(phi, 29, 3)
                    if a[2] > 0.05: s += f'<path d="{line([a, b])}" stroke="{INK}" stroke-width="1.5"/>'

    # The band of the crown, and what's on it in front.
    y1 = GCY - 35
    half = GRX * math.sqrt(1 - (35 / GRY) ** 2) + 3
    s += f'<path d="M{GCX - half:.1f} {y1 - 4} Q{GCX} {y1 + 8} {GCX + half:.1f} {y1 - 4} V{y1 + 5} Q{GCX} {y1 + 18} {GCX - half:.1f} {y1 + 5} Z" fill="{c["band"]}" stroke="{INK}" stroke-width="2.2" stroke-linejoin="round"/>'
    s += "".join(jewel(k) for d, k in ring if d >= 0)

    # The gem on its forehead, in gold.
    x, y, d = P(0, -26, 5)
    if d > -0.2:
        w = 0.52 + 0.48 * max(0, d)
        s += f'<g transform="translate({x:.1f} {y:.1f}) scale({w:.2f} 1)"><path d="M0 -13 L11.5 0 L0 13 L-11.5 0 Z" fill="url(#gold)" stroke="{INK}" stroke-width="2.2" stroke-linejoin="round"/><path d="M0 -8.6 L7.4 0 L0 8.6 L-7.4 0 Z" fill="{c["gem"]}" stroke="{INK}" stroke-width="1.3" stroke-linejoin="round"/><path d="M0 -7 L5.8 0 H-5.8 Z" fill="#fff" opacity="0.55"/><path d="M-3.4 -1.6 L0 -6" stroke="#fff" stroke-width="1.5" stroke-linecap="round"/></g>'
    return s


def godsheet():
    s = ""
    for who in range(4):
        for state in range(3):
            for k in range(9): s += f'<svg x="{k * GCW}" y="{(who * 3 + state) * GCH}" width="{GCW}" height="{GCH}" viewBox="0 0 {GCW} {GCH}" overflow="hidden">{godhead(who, state, k * 15)}</svg>'
    return s


save("spr_xmas_gods_0", GCW * 9, GCH * 12, godsheet())
save("spr_xmas_godfury_0", GCW * 9, GCH * 4, "".join(f'<svg x="{k * GCW}" y="{who * GCH}" width="{GCW}" height="{GCH}" viewBox="0 0 {GCW} {GCH}" overflow="hidden">{godhead(who, 3, k * 15)}</svg>' for who in range(4) for k in range(9)))

# The column: a piece of carved stone with a candy stripe winding round it, which fits onto itself. And its top, with the star.
save("spr_xmas_godpillar_0", 84, 64, f"""<clipPath id="gpl"><rect x="6" y="0" width="72" height="64"/></clipPath><linearGradient id="gpg" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#4c5a94"/><stop offset="0.3" stop-color="#a9b8e6"/><stop offset="0.6" stop-color="#7d8cc4"/><stop offset="1" stop-color="#36427a"/></linearGradient>
<rect x="6" y="0" width="72" height="64" fill="url(#gpg)"/><g clip-path="url(#gpl)">""" + "".join(f'<path d="M0 {y + 40} Q42 {y + 34} 84 {y} V{y + 20} Q42 {y + 54} 0 {y + 60} Z" fill="#c62a44"/><path d="M0 {y + 40} Q42 {y + 34} 84 {y}" stroke="#ff8a96" stroke-width="2" fill="none"/><path d="M0 {y + 60} Q42 {y + 54} 84 {y + 20}" stroke="#6a1028" stroke-width="2.4" fill="none"/>' for y in (-64, 0, 64))
     + f"""<rect x="6" y="0" width="14" height="64" fill="#141a44" opacity="0.32"/><rect x="60" y="0" width="18" height="64" fill="#141a44" opacity="0.36"/><rect x="27" y="0" width="7" height="64" fill="#fff" opacity="0.16"/></g><path d="M6 0 V64 M78 0 V64" stroke="{INK}" stroke-width="2.6"/>""")
save("spr_xmas_godtop_0", 124, 84, f"""<circle cx="62" cy="28" r="27" fill="url(#glow)" opacity="0.8"/>{star(62, 28, 24, sw=2.4)}<path d="M52 24 L58 21 L61 13" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round" opacity="0.8"/>
<path d="M14 56 H110 L100 82 H24 Z" fill="#7d8cc4" stroke="{INK}" stroke-width="2.6" stroke-linejoin="round"/><path d="M22 68 H102" stroke="#4c5a94" stroke-width="3"/>""" + "".join(f'<circle cx="{x}" cy="75" r="3" fill="{f}" stroke="{INK}" stroke-width="1.2"/>' for x, f in ((34, "#ff5a5a"), (48, "#ffd84a"), (62, "#5ad8ff"), (76, "#57e06a"), (90, "#ff5a5a")))
     + '<path d="M6 58 Q8 46 22 48 Q30 40 44 45 Q62 38 80 45 Q94 40 102 48 Q116 46 118 58 Q112 67 104 60 Q96 70 86 61 Q74 71 62 62 Q50 71 38 61 Q28 70 20 60 Q12 67 6 58 Z" fill="#8fbdec"/><path d="M6 55 Q8 44 22 46 Q30 38 44 43 Q62 36 80 43 Q94 38 102 46 Q116 44 118 55 Q112 62 104 56 Q96 65 86 57 Q74 66 62 58 Q50 66 38 57 Q28 65 20 56 Q12 62 6 55 Z" fill="#f6fbff"/>')
# The golden ring over and under the heads, which carries them up and down.
save("spr_xmas_godring_0", 112, 26, f'<path d="M6 7 Q56 -3 106 7 V17 Q56 29 6 17 Z" fill="url(#gold)" stroke="{INK}" stroke-width="2.6" stroke-linejoin="round"/><path d="M9 9 Q56 0 103 9" stroke="#fff" stroke-width="2" fill="none" opacity="0.7"/>' + "".join(f'<path d="M{x} {y} l5 -4.6 l5 4.6 l-5 4.6 Z" fill="{f}" stroke="{INK}" stroke-width="1.3" stroke-linejoin="round"/>' for x, y, f in ((13, 13, "#5ad8ff"), (32, 14.6, "#57e06a"), (51, 15, "#ff5a3c"), (70, 14.6, "#ffffff"), (89, 13, "#5ad8ff"))))

# The platforms that come and go, as long as they like: rows of 80 x 40 (temple stone; cracked ice that breaks; gold, which moves), each with
# a left end (24, of which 8 stick out), a piece for the middle (32, fits onto itself) and a right end (24). Snakes stand at y 7 of a row.
def slab(row):
    fill, line = (("url(#rock)", "#9cc4f4"), ("url(#ice)", "#ffffff"), ("url(#gold)", "#fff6c0"))[row]
    s = f'<path d="M8 9 H72 L66 25 H61 L57 32 H23 L19 25 H14 Z" fill="{fill}" stroke="{INK}" stroke-width="2.2" stroke-linejoin="round"/>'
    if row == 0:
        s += '<path d="M16 24 H64" stroke="#223768" stroke-width="1.8"/><path d="M30 28.4 H50" stroke="#9cc4f4" stroke-width="1.4" stroke-linecap="round" opacity="0.6"/>'
        s += f'<path d="M40 14.4 L46 19.6 L40 24.8 L34 19.6 Z" fill="url(#gold)" stroke="{INK}" stroke-width="1.3" stroke-linejoin="round"/>'
    elif row == 1:
        s += f'<path d="M26 12 L31 19 L28 25 M31 19 L38 21 M44 10 L41 18 L48 24 L46 31 M41 18 L36 15 M58 12 L54 19 L60 23 M54 19 L50 17" stroke="#1d5a9a" stroke-width="1.7" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
    else:
        s += f'<path d="M16 24 H64" stroke="#a85c08" stroke-width="1.6"/><path d="M40 13.6 L46 19 L40 24.4 L34 19 Z" fill="#8ef0ff" stroke="{INK}" stroke-width="1.3" stroke-linejoin="round"/><circle cx="20" cy="18.6" r="2.4" fill="#ff5a5a" stroke="{INK}" stroke-width="1"/><circle cx="60" cy="18.6" r="2.4" fill="#57e06a" stroke="{INK}" stroke-width="1"/>'
    # The bottom of the middle goes on in the next one: no gap between them.
    s += f'<path d="M24 32.2 H56" stroke="{INK}" stroke-width="2.2"/>'
    for x, h in ((28, 5), (45, 7)): s += f'<path d="M{x} 32 L{x + 2.6} {32 + h} L{x + 5.2} 32 Z" fill="url(#ice)" stroke="#2f6da8" stroke-width="1"/>'
    if row == 1: return s + f'<path d="M4 8.4 Q3 3 9 3 H71 Q77 3 76 8.4 Q74 11 70 10 H10 Q6 11 4 8.4 Z" fill="#eafcff" stroke="#5fb4e6" stroke-width="1.2"/>'
    return s + '<path d="M3 10 Q2 3 9 3 H71 Q78 3 77 10 Q74 15.6 70 11.6 Q65 9 62 12 Q58 17 54 12.6 Q48 9 42 12.4 Q36 17.4 31 12.6 Q27.6 9 24 12 Q17 17.4 13 12 Q8 16 3 10 Z" fill="#8fbdec"/><path d="M3 8.8 Q2 2 9 2 H71 Q78 2 77 8.8 Q74 13 70 9.4 Q65 7 62 9.6 Q58 14 54 10 Q48 7 42 9.8 Q36 14.4 31 10 Q27.6 7 24 9.6 Q17 14.4 13 9.6 Q8 13 3 8.8 Z" fill="#f6fbff"/>'


save("spr_xmas_godslab_0", 80, 120, "".join(f'<svg y="{row * 40}" width="80" height="40" viewBox="0 0 80 40" overflow="hidden">{slab(row)}</svg>' for row in range(3)))

# Holly's thorny vine, 44 wide: its tip (56 high) and under it a piece that fits onto itself (48).
def vine():
    way = "M22 " + "%s" + " " + "".join(f"L{22 + 6 * math.sin(math.tau * (y - 56) / 48):.1f} {y} " for y in range(20, 112, 3))
    s = "".join(f'<path d="{way % 20}" stroke="{col}" stroke-width="{w}" fill="none" stroke-linecap="round" stroke-linejoin="round"/>' for col, w in ((INK, 14), ("#1c7a3a", 10)))
    s += f'<path d="{way % 20}" stroke="#6fe07c" stroke-width="2.6" fill="none" transform="translate(-2.4 0)" stroke-linecap="round"/>'
    for y0 in (-16, 32, 80):
        for y, side in ((0, 1), (12, -1), (24, 1), (36, -1)):
            yy = y0 + 24 + y
            if yy < 26: continue
            x = 22 + 6 * math.sin(math.tau * (yy - 56) / 48) + side * 5
            s += f'<path d="M{x:.1f} {yy - 4:.1f} L{x + side * 9:.1f} {yy - 5:.1f} L{x:.1f} {yy + 3:.1f} Z" fill="#d8f0a0" stroke="{INK}" stroke-width="1.4" stroke-linejoin="round"/>'
        if y0 > -16: s += f'<circle cx="{22 + 6 * math.sin(math.tau * (y0 + 38 - 56) / 48):.1f}" cy="{y0 + 38}" r="4.4" fill="url(#red)" stroke="{INK}" stroke-width="1.4"/>'
    leaf = f'<path d="M0 2 Q-5 -1 -8 -2 Q-5 -6 -8 -10 Q-4 -11 -4 -14 Q-1 -15 0 -20 Q1 -15 4 -14 Q4 -11 8 -10 Q5 -6 8 -2 Q5 -1 0 2 Z" fill="url(#green)" stroke="{INK}" stroke-width="1.6" stroke-linejoin="round"/>'
    return s + "".join(f'<g transform="translate(20 22) rotate({a})">{leaf}</g>' for a in (-62, 62, 0)) + f'<circle cx="20" cy="23" r="4.6" fill="url(#red)" stroke="{INK}" stroke-width="1.4"/>'


save("spr_xmas_godvine_0", 44, 104, vine())

# The small diamond that jumps out: pale, the game gives it the colour of its god.
save("spr_xmas_diamond_0", 30, 26, f'<path d="M8 3 H22 L28 10 L15 24.4 L2 10 Z" fill="#fff" stroke="{INK}" stroke-width="2" stroke-linejoin="round"/><path d="M3.4 10 H26.6 L15 23 Z" fill="#c4c4c4"/><path d="M10 10 H20 L15 23 Z" fill="#e2e2e2"/><path d="M8.6 4 L10 10 L15 4 L20 10 L21.4 4" stroke="#b4b4b4" stroke-width="1.2" fill="none" stroke-linejoin="round"/><path d="M2.6 10 H27.4" stroke="#8c8c8c" stroke-width="1.2"/><path d="M6 8.4 L8.6 5.4" stroke="#fff" stroke-width="1.6" stroke-linecap="round"/>')

# The sack on a snake's back, as Santa has it, open at the top (the diamonds look out there). Its foot is at the bottom.
save("spr_xmas_sack_0", 44, 46, f'<path d="M12 13 Q2 22 2.6 33 Q3 44 14 44.4 H31 Q41.6 44 41.4 32 Q41 21 32 13 Z" fill="url(#red)" stroke="{INK}" stroke-width="2.4" stroke-linejoin="round"/><path d="M14 17 Q9 27 11 40 M30 17 Q36 27 33 40" stroke="#7a0c20" stroke-width="1.8" fill="none" stroke-linecap="round" opacity="0.7"/><path d="M8 26 Q8.6 21 12 18" stroke="#ffb0b0" stroke-width="2.2" fill="none" stroke-linecap="round"/>'
     + star(22, 30, 8, sw=1.6) + f'<path d="M9 13 Q6 5 14 6.4 Q22 3 30 6.4 Q38 5 35 13 Q31 18 26 15.4 Q22 18.6 18 15.4 Q13 18 9 13 Z" fill="url(#snow)" stroke="{INK}" stroke-width="2" stroke-linejoin="round"/>')

# The reindeer cookie: jump like one. Its foot is at the bottom.
save("spr_xmas_deercookie_0", 40, 42, "".join(f'<path d="{d}" stroke="{col}" stroke-width="{w}" fill="none" stroke-linecap="round" stroke-linejoin="round"/>' for col, w in ((INK, 7.6), ("#8a4a1c", 4)) for d in ("M13 17 Q6 14 5 4 M7 11 L2.6 9 M6 6 L10 3", "M27 17 Q34 14 35 4 M33 11 L37.4 9 M34 6 L30 3"))
     + f'<ellipse cx="7" cy="21" rx="5.6" ry="3.4" transform="rotate(18 7 21)" fill="url(#ginger)" stroke="{INK}" stroke-width="1.8"/><ellipse cx="33" cy="21" rx="5.6" ry="3.4" transform="rotate(-18 33 21)" fill="url(#ginger)" stroke="{INK}" stroke-width="1.8"/><path d="M20 12 Q31 12 30.6 24 Q30 40 20 40.6 Q10 40 9.4 24 Q9 12 20 12 Z" fill="url(#ginger)" stroke="{INK}" stroke-width="2"/><path d="M12.4 24 Q12 15 20 15 Q28 15 27.6 24" stroke="#fff" stroke-width="1.7" fill="none" stroke-linecap="round" stroke-dasharray="3 3"/><circle cx="15.4" cy="23.4" r="2.2" fill="#111"/><circle cx="24.6" cy="23.4" r="2.2" fill="#111"/><circle cx="14.8" cy="22.6" r="0.8" fill="#fff"/><circle cx="24" cy="22.6" r="0.8" fill="#fff"/><circle cx="20" cy="31" r="5" fill="url(#red)" stroke="{INK}" stroke-width="1.6"/><circle cx="18.4" cy="29.2" r="1.5" fill="#fff"/>')

# The magic an awake god breathes at a snake, 40 x 40 each: a snowflake, a holly leaf with its berries, an ember and a star.
save("spr_xmas_godmagic_0", 160, 40, "".join(f'<g transform="rotate({a} 20 20)"><path d="M20 20 V4 M20 10 L15 5.6 M20 10 L25 5.6 M20 15 L16.4 12 M20 15 L23.6 12" stroke="{col}" stroke-width="{w}" stroke-linecap="round" fill="none"/></g>' for col, w in (("#1d5a9a", 5.6), ("#e4fbff", 2.8)) for a in range(0, 360, 60))
     + "".join(f'<g transform="translate(60 20) rotate({a})"><path d="M0 2 Q-5 -1 -8 -2 Q-5 -6 -8 -10 Q-4 -11 -4 -14 Q-1 -15 0 -18 Q1 -15 4 -14 Q4 -11 8 -10 Q5 -6 8 -2 Q5 -1 0 2 Z" fill="url(#green)" stroke="{INK}" stroke-width="1.6" stroke-linejoin="round"/></g>' for a in (0, 120, 240)) + "".join(f'<circle cx="{60 + 4.4 * math.cos(a):.1f}" cy="{20 + 4.4 * math.sin(a):.1f}" r="4" fill="url(#red)" stroke="{INK}" stroke-width="1.4"/>' for a in (0.5, 2.6, 4.7))
     + f'<path d="M100 2 Q111 10 108 16 Q115 14 115 22 Q115 37 100 38 Q85 37 85 23 Q85 13 93 11 Q92 16 96 17 Q95 8 100 2 Z" fill="#ff6a28" stroke="{INK}" stroke-width="1.8" stroke-linejoin="round"/><path d="M100 14 Q109 21 108 27 Q107 35 100 35 Q92 34 92 26 Q95 26 96 28 Q96 20 100 14 Z" fill="#ffd04a"/><circle cx="100" cy="30" r="3.4" fill="#fff8d0"/>'
     + star(140, 21, 17, sw=2) + '<path d="M133 18 L138 16 L140 10" stroke="#fff" stroke-width="2" fill="none" stroke-linecap="round" opacity="0.8"/>')


# ---------- ROCKIN' AROUND THE HISS-MAS TREE: the neighbourhood's ice rink at dusk ----------
# The rink lies flat in the picture. A place on it is (gx, gy), with the snowman at (0, 0); rink_at makes it a point of
# the 960 x 540 screen and a size, exactly as at() in scr_xmas_skate does (its SKATE_ numbers must be the same).
# From the middle line outwards: the inner boards, a ring dusted with snow, a red line, the ice they race on, a red
# line, another dusted ring, the outer boards.
RINK_S, RINK_IN, RINK_OUT = 206, 149, 274       # half its straights; the two red lines (the second rink's outer one is nearer: see below)
RINK_WALL_IN, RINK_WALL_OUT = 104, 298          # the boards
RINK_GATE = (-140, -96)                         # the gate in the boards at the back, from gx to gx
# The other rink (rink(1) and its pictures) is 1.12 times as big and seen from as much farther away: so its outlines are the
# same in the picture, and only the boards are lower. RINK_LOOK: how much bigger, and the boards' two colours.
RINK_LOOK = (1, "#e2384e", "#1c6a52", "#4fd3a0")
RINK_LOOKS = (RINK_LOOK, (1.12, "#3a62d8", "#8a2468", "#ff8ac8"))


def rink_at(gx, gy):
    s = 1000 / (1131 - gy)
    return 480 + gx * s, -225 + 600 * s, s


def rink_ring(r, step=6):                       # the outline that is r away from the middle line
    pts = [(RINK_S + r * math.cos(math.radians(a)), r * math.sin(math.radians(a))) for a in range(-90, 91, step)]
    return pts + [(-x, -y) for x, y in pts]


def rink_path(r, up=0):
    return "M" + " L".join(f"{x:.1f} {y - up * s:.1f}" for x, y, s in (rink_at(*p) for p in rink_ring(r))) + " Z"


def rink_band(r1, r2, fill, more=""):            # the ring between two outlines
    return f'<path fill-rule="evenodd" d="{rink_path(r1)} {rink_path(r2)}" fill="{fill}" {more}/>'


def boards(r, front, seed, inner=False, pts=None):        # the dasher boards with their railing: the half of them near the players, or the far one
    rnd = random.Random(seed)
    zoom, kick, edge, shine = RINK_LOOK
    def rink_at(*p, at=globals()["rink_at"]): x, y, z = at(*p); return x, y, z / zoom
    k = 1 if front else -1
    if pts is None:
        pts = [(RINK_S + r * math.cos(math.radians(a)), k * r * math.sin(math.radians(a))) for a in range(0, 90, 10 if inner else 5)]
        n = 20
        pts += [(RINK_S - 2 * RINK_S * i / n, k * r) for i in range(n + 1)]
        pts += [(-x, y) for x, y in reversed(pts[:-n - 1])]
    bulbs = ["#ff5a6a", "#ffd84a", "#5ad88a", "#5ab8ff", "#ff8ad8"]
    def quad(p, q, h1, h2, fill, more=""):
        (x1, y1, s1), (x2, y2, s2) = rink_at(*p), rink_at(*q)
        return f'<path d="M{x1:.1f} {y1 - h1 * s1:.1f} L{x2:.1f} {y2 - h1 * s2:.1f} V{y2 - h2 * s2:.1f} L{x1:.1f} {y1 - h2 * s1:.1f} Z" fill="{fill}" {more}/>'
    def line(p, q, h, col, w):
        (x1, y1, s1), (x2, y2, s2) = rink_at(*p), rink_at(*q)
        return f'<path d="M{x1:.1f} {y1 - h * s1:.1f} L{x2:.1f} {y2 - h * s2:.1f}" stroke="{col}" stroke-width="{w * (s1 + s2) / 2:.1f}" stroke-linecap="round"/>'
    low, rail, out = [], [], []
    for i, (p, q) in enumerate(zip(pts, pts[1:])):
        mid = (p[0] + q[0]) / 2
        if not front and not inner and RINK_GATE[0] < mid < RINK_GATE[1]: continue
        flat = abs(p[1] - q[1]) / (abs(p[0] - q[0]) + abs(p[1] - q[1]) + 0.01)
        col = "#%02x%02x%02x" % tuple(int(a + (b - a) * flat) for a, b in zip((246, 249, 255), (176, 190, 232)))
        low.append((p[1] + q[1], quad(p, q, 0, 13, INK, f'stroke="{INK}" stroke-width="1.6"') + quad(p, q, 3.4, 13, col, f'stroke="{col}" stroke-width="0.6"') + quad(p, q, 0, 3.4, kick if i % 2 else "#ffffff")
                    + line(p, q, 13, edge, 2.6) + line(p, q, 13.6, shine, 1)))
        x, y, z = rink_at(*p)
        rail.append((p[1] + q[1], f'<path d="M{x:.1f} {y - 13 * z:.1f} V{y - 23 * z:.1f}" stroke="#5a68a8" stroke-width="{1.7 * z:.1f}"/>' + line(p, q, 23, "#4a588f", 2.6) + line(p, q, 23.5, "#e8f0ff", 1.1)
                     + "".join(f'<circle cx="{a:.1f}" cy="{b:.1f}" r="3" fill="{c}" opacity="0.3"/><circle cx="{a:.1f}" cy="{b:.1f}" r="1.4" fill="{c}"/>' for a, b, c in [(x, y - 21 * z, bulbs[i % 5])])))
    for _, t in sorted(low, key=lambda t: t[0]): out.append(t)
    for _, t in sorted(rail, key=lambda t: t[0]): out.append(t)
    return "".join(out)


def lit_tree(x, y, h, seed, warm=("#ffd890", "#ffe9b8", "#ffc060")):       # a bare tree, wrapped in lights
    rnd = random.Random(seed)
    wood, dots = [], []
    def grow(x, y, a, l, w):
        x2, y2 = x + math.cos(a) * l, y + math.sin(a) * l
        wood.append(f'<path d="M{x:.1f} {y:.1f} L{x2:.1f} {y2:.1f}" stroke-width="{w:.1f}"/>')
        for k in range(int(l / 4.5) + 1):
            q = rnd.random(); dots.append((x + (x2 - x) * q + rnd.uniform(-w, w) * 0.5, y + (y2 - y) * q, rnd.choice(warm)))
        if l < h * 0.075: return
        for d in ([-0.42, 0.4] if rnd.random() < 0.55 else [-0.6, 0.02, 0.58]): grow(x2, y2, a + d + rnd.uniform(-0.16, 0.16), l * rnd.uniform(0.66, 0.8), max(0.8, w * 0.66))
    grow(x, y, -math.pi / 2, h * 0.28, h * 0.055)
    return (f'<ellipse cx="{x}" cy="{y - h * 0.55:.0f}" rx="{h * 0.62:.0f}" ry="{h * 0.56:.0f}" fill="url(#warm)" opacity="0.5"/><g stroke="#4a3040" stroke-linecap="round">{"".join(wood)}</g>'
            + "".join(f'<circle cx="{a:.1f}" cy="{b:.1f}" r="2.4" fill="{c}" opacity="0.28"/><circle cx="{a:.1f}" cy="{b:.1f}" r="0.95" fill="#fff6dc"/>' for a, b, c in dots))


def cottage(x, y, w, h, wall, seed, porch=True):        # a house of the neighbourhood: (x, y) is its foot's middle
    rnd = random.Random(seed)
    l, t, r = x - w / 2, y - h, x + w / 2
    peak = t - w * 0.36
    win = lambda wx, wy, ww=13, wh=17: f'<rect x="{wx - ww / 2 - 5}" y="{wy - 5}" width="{ww + 10}" height="{wh + 10}" fill="url(#warm)" opacity="0.7"/><rect x="{wx - ww / 2}" y="{wy}" width="{ww}" height="{wh}" rx="1" fill="#ffd978" stroke="#fff4e0" stroke-width="1.8"/><path d="M{wx} {wy} V{wy + wh} M{wx - ww / 2} {wy + wh * 0.45} H{wx + ww / 2}" stroke="#fff4e0" stroke-width="1.2"/><path d="M{wx - ww / 2 - 2} {wy + wh + 1.4} h{ww + 4}" stroke="#f4f8ff" stroke-width="2.6" stroke-linecap="round"/>'
    s = f'<rect x="{x + w * 0.2}" y="{peak - 4}" width="{w * 0.12}" height="{w * 0.3}" fill="#8a4a50"/><rect x="{x + w * 0.2 - 2}" y="{peak - 8}" width="{w * 0.12 + 4}" height="6" rx="2" fill="#f0f4ff"/>'
    s += f'<path d="M{l} {y} V{t} L{x} {peak} L{r} {t} V{y} Z" fill="{wall}"/><path d="M{x} {peak} L{r} {t} V{y} H{x + w * 0.16} Z" fill="#2a1c4a" opacity="0.14"/>'
    s += "".join(f'<path d="M{l} {yy:.0f} H{r}" stroke="#2a1c4a" stroke-width="0.7" opacity="0.16"/>' for yy in range(int(t) + 6, int(y), 7))
    s += win(x, t - w * 0.13, 14, 16) + win(x - w * 0.28, t + h * 0.12) + win(x + w * 0.28, t + h * 0.12) + win(x - w * 0.28, y - h * 0.42) + win(x + w * 0.28, y - h * 0.42)
    s += f'<path d="M{x - 9} {y} V{y - 27} H{x + 9} V{y} Z" fill="#8a2438" stroke="#fff4e0" stroke-width="1.8"/><circle cx="{x}" cy="{y - 17}" r="5" fill="none" stroke="#2a8a4c" stroke-width="3"/><circle cx="{x}" cy="{y - 12}" r="1.7" fill="#ff4a5a"/>'
    if porch: s += f'<path d="M{x - 20} {y - 33} H{x + 20} L{x + 15} {y - 41} H{x - 15} Z" fill="#eef4ff"/><path d="M{x - 17} {y - 33} V{y} M{x + 17} {y - 33} V{y}" stroke="#fff4e0" stroke-width="2.4"/>'
    s += f'<path d="M{l - 9} {t + 7} L{x} {peak - 3} L{r + 9} {t + 7}" stroke="#7484c0" stroke-width="10" fill="none" stroke-linejoin="round" stroke-linecap="round"/><path d="M{l - 9} {t + 4} L{x} {peak - 6} L{r + 9} {t + 4}" stroke="#f4f8ff" stroke-width="8" fill="none" stroke-linejoin="round" stroke-linecap="round"/>'
    cols = ["#ff5a6a", "#ffd84a", "#5ad88a", "#5ab8ff", "#ff8ad8"]
    n = 9
    for k in range(n * 2 + 1):
        q = k / n
        a = (l - 9 + (x - l + 9) * q, t + 11 + (peak - t - 10) * q) if q <= 1 else (x + (r + 9 - x) * (q - 1), peak + 1 + (t - peak + 10) * (q - 1))
        c = cols[k % 5]
        s += f'<circle cx="{a[0]:.1f}" cy="{a[1]:.1f}" r="4.6" fill="{c}" opacity="0.3"/><circle cx="{a[0]:.1f}" cy="{a[1]:.1f}" r="1.9" fill="{c}"/>'
    return s


def fluff(pts, r, seed, top="#e9edff", under="#7484c8", lift=1.0):      # a bank of snow along a line of points on the rink
    rnd = random.Random(seed)
    cs = [(x + rnd.uniform(-2, 2), y + rnd.uniform(-1, 1), r * s * rnd.uniform(0.82, 1.2)) for x, y, s in (rink_at(*p) for p in pts)]
    return ("".join(f'<ellipse cx="{x:.1f}" cy="{y + 2.6:.1f}" rx="{q * 1.12:.1f}" ry="{q * 0.66:.1f}" fill="{under}"/>' for x, y, q in cs)
            + "".join(f'<ellipse cx="{x:.1f}" cy="{y - lift * q * 0.14:.1f}" rx="{q:.1f}" ry="{q * 0.56:.1f}" fill="{top}"/>' for x, y, q in cs))


STAND = (234, 726, 186, 4)      # the stands, in the middle: from x to x, the foot's y, and rows (scr_xmas_skate seats the penguins there)


def stands(stand=STAND, cols=("#14524e", "#1f7a70", "#2fa594", "#0e3c3a", "#8ff0dc")):
    x1, x2, foot, rows = stand
    dark, strut, plank, edge, shine = cols
    s = f'<path d="M{x1 - 8} {foot + 5} H{x2 + 10} L{x2 + 4} {foot - 6} H{x1 - 2} Z" fill="#5a68a8" opacity="0.5"/>'
    for k in reversed(range(rows)):
        y, a, b = foot - 8 - k * 23, x1 + k * 5, x2 - k * 5
        s += f'<rect x="{a}" y="{y}" width="{b - a}" height="{8 if k == 0 else 23}" fill="{dark}"/>'
        for px in range(a + 4, b - 36, 41): s += f'<path d="M{px} {y} V{y + (8 if k == 0 else 22)}' + (f' M{px} {y + 21} L{px + 36} {y + 3}' if k else "") + f'" stroke="{strut}" stroke-width="2.4"/>'
        s += f'<rect x="{a - 3}" y="{y - 5}" width="{b - a + 6}" height="6.4" rx="2" fill="{plank}" stroke="{edge}" stroke-width="1.3"/><path d="M{a - 1} {y - 4.4} H{b + 1}" stroke="{shine}" stroke-width="1.4"/>'
        for px in range(a + 10, b - 20, 67): s += f'<path d="M{px} {y - 5} q12 -5 26 0 Z" fill="#f4f8ff"/>'
    top = foot - 8 - (rows - 1) * 23
    a, b = x1 + (rows - 1) * 5, x2 - (rows - 1) * 5
    s += f'<path d="M{a} {top - 27} H{b} M{a} {top - 14} H{b}" stroke="{strut}" stroke-width="2.6"/>'
    for px in range(a, b + 1, int((b - a) / 8)): s += f'<path d="M{px} {top - 30} V{top}" stroke="{plank}" stroke-width="3.4"/><circle cx="{px}" cy="{top - 31}" r="2.8" fill="#f4f8ff"/>'
    # The tunnel under them, to the gate in the boards (the ice machine comes from there).
    s += f'<path d="M374 {foot + 8} V{foot - 21} Q374 {foot - 33} 386 {foot - 33} H409 Q421 {foot - 33} 421 {foot - 21} V{foot + 8} Z" fill="{plank}" stroke="{edge}" stroke-width="1.6"/><path d="M379 {foot + 8} V{foot - 19} Q379 {foot - 28} 388 {foot - 28} H407 Q416 {foot - 28} 416 {foot - 19} V{foot + 8} Z" fill="#140c2c"/><path d="M383 {foot + 8} L389 {foot - 8} H406 L412 {foot + 8} Z" fill="#ffcf70" opacity="0.3"/>'
    return s


def gable(x, w, h, wall, seed, foot=196):         # a tall old house of the town, x its middle
    rnd = random.Random(seed)
    l, r, t = x - w / 2, x + w / 2, foot - h
    k = w * 0.5
    s = f'<path d="M{l} {foot} V{t} L{x} {t - k * 1.15:.1f} L{r} {t} V{foot} Z" fill="{wall}"/><path d="M{x} {t - k * 1.15:.1f} L{r} {t} V{foot} H{x + w * 0.18:.1f} Z" fill="#140c3c" opacity="0.22"/>'
    s += f'<path d="M{l - 3} {t + 3} L{x} {t - k * 1.15 - 2:.1f} L{r + 3} {t + 3}" stroke="#dfe8ff" stroke-width="4.4" fill="none" stroke-linejoin="round" stroke-linecap="round"/>'
    n = max(2, round(w / 14))
    s += f'<circle cx="{x}" cy="{t - k * 0.42:.1f}" r="3.2" fill="#ffd978" stroke="#fff4e0" stroke-width="1"/>'
    for i in range(int(h / 19)):
        for m in range(n):
            wx, wy = l + w * (m + 0.5) / n, t + 6 + i * 19
            lit = rnd.random() < 0.72
            s += f'<rect x="{wx - 3.4:.1f}" y="{wy:.1f}" width="6.8" height="10" rx="1" fill="{"#ffd978" if lit else "#3a3a78"}" stroke="#fff4e0" stroke-width="1" opacity="{1 if lit else 0.8}"/><path d="M{wx - 4.6:.1f} {wy + 11.4:.1f} h9.2" stroke="#eef4ff" stroke-width="1.8" stroke-linecap="round"/>'
    return s


def stall(x, y, w, c, goods):                   # a stall of the Christmas market, (x, y) its foot's middle
    l = x - w / 2; n = 6; k = (w + 10) / n
    s = f'<ellipse cx="{x}" cy="{y - 14}" rx="{w * 0.8}" ry="30" fill="url(#warm)"/><rect x="{l}" y="{y - 30}" width="{w}" height="30" fill="#7a4424"/><rect x="{l + 2}" y="{y - 29}" width="{w - 4}" height="17" fill="#ffdc8c"/>'
    s += "".join(f'<circle cx="{l + 6 + (w - 12) * m / 5:.1f}" cy="{y - 14.6}" r="3" fill="{goods[m % len(goods)]}" stroke="{INK}" stroke-width="0.8"/>' for m in range(6))
    s += f'<rect x="{l - 2}" y="{y - 13}" width="{w + 4}" height="13" fill="#a8622e" stroke="{INK}" stroke-width="1.2"/><path d="M{l + 4} {y - 6.5} H{l + w - 4}" stroke="#7a4424" stroke-width="1.2"/><path d="M{l} {y - 12} V{y - 34} M{l + w} {y - 12} V{y - 34}" stroke="#5a3018" stroke-width="2.4"/>'
    for m in range(n):
        a = l - 5 + m * k
        s += f'<path d="M{a + (x - a) * 0.22:.1f} {y - 44} H{a + k + (x - a - k) * 0.22:.1f} L{a + k:.1f} {y - 31} q{-k / 2:.1f} 6 {-k:.1f} 0 Z" fill="{c if m % 2 else "#fff"}" stroke="{INK}" stroke-width="0.9"/>'
    return s + f'<path d="M{l + 2} {y - 45} H{l + w - 2}" stroke="#f4f8ff" stroke-width="5" stroke-linecap="round"/>'


def fair():                                     # what's behind the second rink: the town's winter fair, at night
    rnd = random.Random(77)
    out = ["""<linearGradient id="night2" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0a0f3c"/><stop offset="0.45" stop-color="#1c2670"/><stop offset="0.8" stop-color="#4a48a8"/><stop offset="1" stop-color="#8a68c4"/></linearGradient>
    <linearGradient id="lawn2" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8e94d8"/><stop offset="0.3" stop-color="#6f7ccc"/><stop offset="1" stop-color="#5c6cc0"/></linearGradient>
    <linearGradient id="rinkice2" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7a78d0"/><stop offset="0.25" stop-color="#5470cc"/><stop offset="0.6" stop-color="#4a80d8"/><stop offset="1" stop-color="#70a8ee"/></linearGradient>
    <linearGradient id="aurora2" x1="0" y1="1" x2="0" y2="0"><stop offset="0" stop-color="#58ffc0" stop-opacity="0.5"/><stop offset="0.5" stop-color="#48b0ff" stop-opacity="0.2"/><stop offset="1" stop-color="#a060ff" stop-opacity="0"/></linearGradient>"""]
    a = out.append
    a('<rect x="-20" y="-20" width="1000" height="230" fill="url(#night2)"/>')
    for k in range(120): a(f'<circle cx="{rnd.uniform(0, 960):.0f}" cy="{rnd.uniform(0, 130):.0f}" r="{rnd.choice([0.7, 0.9, 1.3])}" fill="#fff" opacity="{rnd.uniform(0.3, 0.95):.2f}"/>')
    a('<g filter="url(#soft)"><path d="M130 88 Q300 54 420 82 T660 72 Q800 74 900 96 Q800 24 660 30 T420 30 Q260 30 130 88 Z" fill="url(#aurora2)"/><path d="M-60 76 Q120 98 260 66 Q380 40 470 74 Q380 4 260 20 T-60 20 Z" fill="url(#aurora2)" opacity="0.7"/></g>')
    a('<path d="M616 18 A15 15 0 1 0 631 38 A13.6 13.6 0 0 1 616 18 Z" fill="#fff2d8"/>')
    a('<path d="M-10 200 V146 Q90 118 200 142 T420 130 T640 136 T820 126 T970 140 V200 Z" fill="#2c2f7c"/>')
    # The town: the clock tower of its hall, and the old houses in a row.
    walls = ["#a8485c", "#c88a4a", "#4a78a8", "#8a5aa0", "#4f8f7c", "#b8604a", "#d0a860"]
    x = -6
    while x < 960:
        w = rnd.randint(38, 52); a(gable(x + w / 2, w, rnd.randint(74, 98), walls[rnd.randrange(7)], rnd.random())); x += w + 1
    a('<g transform="translate(11 -14)"><path d="M426 196 V116 H512 V196 Z" fill="#6a5498"/><path d="M420 118 L432 98 H506 L518 118 Z" fill="#dfe8ff"/><path d="M452 118 V54 H486 V118 Z" fill="#7c64ac"/><path d="M470 54 H486 V118 H470 Z" fill="#140c3c" opacity="0.2"/><path d="M447 56 L469 14 L491 56 Z" fill="#3f8a7c"/><path d="M447 56 L469 14 L474 24 L456 56 Z" fill="#dfe8ff"/><path d="M469 14 V5" stroke="#ffd84a" stroke-width="2"/><circle cx="469" cy="72" r="11" fill="#fff2c0" stroke="#ffd84a" stroke-width="2.4"/><path d="M469 72 V64.6 M469 72 L474.6 75" stroke="#2a1a50" stroke-width="1.8" stroke-linecap="round"/></g>')
    # The big wheel's legs (the wheel turns: spr_xmas_wheel), the ground, the stalls, the stands.
    a(f'<path d="M86 198 L112 124 L138 198 M95 172 H129" stroke="{INK}" stroke-width="8" fill="none" stroke-linejoin="round"/><path d="M86 198 L112 124 L138 198 M95 172 H129" stroke="#c8d0f4" stroke-width="4.6" fill="none" stroke-linejoin="round"/>')
    a('<rect x="-20" y="184" width="1000" height="380" fill="url(#lawn2)"/><path d="M-20 194 Q120 176 300 186 T640 182 T980 188 V230 H-20 Z" fill="#a0a4e0"/>')
    a(stall(34, 208, 44, "#e2283c", ["#ffd84a", "#ff8ad8", "#5ab8ff"]) + stall(186, 201, 40, "#2a9a5c", ["#a8622e", "#e8b04a", "#7a4420"]) + stall(866, 201, 42, "#e2283c", ["#fff4e0", "#ff8ad8", "#ffd84a"]) + stall(926, 208, 46, "#7a4ad0", ["#ff5a6a", "#5ad88a", "#ffd84a"]))
    a(stands(STAND, ("#33205e", "#5c3c9c", "#8c5cd4", "#1e1040", "#dcc0ff")))
    return "".join(out)


def rink(look=0):
    rnd = random.Random(5)
    out = [f"""<linearGradient id="dusk" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#1c1a52"/><stop offset="0.38" stop-color="#4a3a8c"/><stop offset="0.66" stop-color="#a8568e"/><stop offset="0.86" stop-color="#f08a72"/><stop offset="1" stop-color="#ffc080"/></linearGradient>
    <radialGradient id="warm"><stop offset="0" stop-color="#ffcf70" stop-opacity="0.75"/><stop offset="0.5" stop-color="#ffb050" stop-opacity="0.28"/><stop offset="1" stop-color="#ffa040" stop-opacity="0"/></radialGradient>
    <linearGradient id="lawn" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#b4a8de"/><stop offset="0.3" stop-color="#98a2de"/><stop offset="1" stop-color="#8a9ade"/></linearGradient>
    <linearGradient id="rinkice" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#d890b4"/><stop offset="0.2" stop-color="#9c88d0"/><stop offset="0.55" stop-color="#6c8cd8"/><stop offset="1" stop-color="#86b4ec"/></linearGradient>
    <filter id="soft" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="13"/></filter><filter id="soft2" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="2.2"/></filter>
    <clipPath id="onice"><path d="{rink_path(RINK_WALL_OUT)}"/></clipPath>"""]
    a = out.append
    if look: a(fair())
    else:
        a('<rect x="-20" y="-20" width="1000" height="230" fill="url(#dusk)"/>')
        for k in range(70): a(f'<circle cx="{rnd.uniform(0, 960):.0f}" cy="{rnd.uniform(0, 78) ** 1.0:.0f}" r="{rnd.choice([0.7, 0.9, 1.3])}" fill="#fff" opacity="{rnd.uniform(0.3, 0.9):.2f}"/>')
        a('<path d="M262 24 A17 17 0 1 0 279 46 A15.5 15.5 0 0 1 262 24 Z" fill="#fff2d8"/>')
        for x, y, w in ((120, 92, 210), (300, 118, 260), (560, 70, 240), (820, 96, 260), (690, 44, 170), (40, 60, 130)):
            a(f'<g filter="url(#soft2)"><ellipse cx="{x}" cy="{y}" rx="{w / 2}" ry="5" fill="#ff9a86" opacity="0.5"/><ellipse cx="{x + 30}" cy="{y - 5}" rx="{w / 3}" ry="4" fill="#c86a9c" opacity="0.55"/></g>')
        # Far away: hills, roofs, and the old clock tower.
        a('<path d="M-10 190 V146 Q80 116 180 142 T390 134 T600 128 T800 138 T970 122 V200 Z" fill="#6c4a8c"/><path d="M-10 200 V166 Q120 142 240 162 T500 154 T760 160 T970 148 V200 Z" fill="#54407e"/>')
        a('<g transform="translate(-106 0)"><g fill="#463470"><path d="M318 190 V92 L329 58 L340 92 V190 Z"/><path d="M296 190 V132 L304 112 L312 132 V190 Z M346 190 V132 L354 112 L362 132 V190 Z M286 190 V146 H372 V190 Z"/></g><circle cx="329" cy="106" r="6.4" fill="#ffe9a8"/><path d="M329 106 V101.6 M329 106 L332.4 108" stroke="#463470" stroke-width="1.4"/>')
        for x, y in ((324, 124), (334, 124), (324, 140), (334, 140), (304, 144), (354, 144), (296, 160), (312, 160), (346, 160), (362, 160)): a(f'<path d="M{x - 2} {y + 9} V{y + 2} Q{x} {y - 2} {x + 2} {y + 2} V{y + 9} Z" fill="#ffcf70"/>')
        a('</g>')
        for x in range(251, 960, 47):
            h = rnd.randint(26, 44); y = 152 + rnd.randint(-4, 6)
            a(f'<path d="M{x - 17} 200 V{y} L{x} {y - 16} L{x + 17} {y} V200 Z" fill="#4c3a78"/><path d="M{x - 20} {y + 1} L{x} {y - 18} L{x + 20} {y + 1}" stroke="#b8a8e0" stroke-width="3.4" fill="none"/><rect x="{x - 9}" y="{y + 6}" width="6" height="7" fill="#ffcf70"/><rect x="{x + 3}" y="{y + 6}" width="6" height="7" fill="#ffcf70"/>')
        a('<rect x="-20" y="184" width="1000" height="380" fill="url(#lawn)"/><path d="M-20 196 Q120 172 300 184 T640 180 T980 186 V230 H-20 Z" fill="#b8b0e4"/>')
        # The neighbours' houses, their trees, and the stands.
        a(lit_tree(944, 196, 134, 4))
        a(cottage(66, 192, 104, 56, "#e8dcc8", 1) + cottage(882, 190, 90, 50, "#9ab0d0", 2))
        a(lit_tree(166, 200, 158, 21))
        a('<ellipse cx="66" cy="202" rx="80" ry="12" fill="url(#warm)"/><ellipse cx="882" cy="198" rx="70" ry="10" fill="url(#warm)"/>')
        for x in range(108, 226, 13): a(f'<path d="M{x} 206 V192" stroke="#f0f2ff" stroke-width="3"/>')
        a('<path d="M104 197 H226 M104 203 H226" stroke="#f0f2ff" stroke-width="2"/>')
        a(f'<g transform="translate(18 168) scale(0.5)">{tree(72, 100, 3, 1)}</g><g transform="translate(826 158) scale(0.42)">{tree(72, 100, 3, 1, seed=3)}</g>')
        a(stands())
    # The ice: the sunset and the lights lie on it, and the day's skating has scratched it.
    a(f'<path d="{rink_path(RINK_WALL_OUT + 26)}" fill="#a4b0ea"/><path d="{rink_path(RINK_WALL_OUT)}" fill="url(#{"rinkice2" if look else "rinkice"})"/><g clip-path="url(#onice)">')
    glows = ((66, 236, 26, 56, "#ffc060", 0.75), (166, 262, 44, 96, "#ffcf80", 0.6), (880, 246, 30, 70, "#ffc060", 0.7), (782, 236, 40, 60, "#4fb488", 0.5), (370, 230, 80, 40, "#58c8b4", 0.4), (590, 230, 90, 44, "#58c8b4", 0.4), (200, 420, 130, 30, "#ffffff", 0.35), (760, 420, 150, 34, "#ffffff", 0.35), (110, 330, 50, 60, "#ff9ab0", 0.4), (860, 340, 50, 60, "#ff9ab0", 0.4))
    if look == 1: glows = ((112, 262, 60, 60, "#ffc060", 0.6), (190, 240, 40, 50, "#ffb050", 0.5), (796, 232, 40, 44, "#4fd488", 0.5), (480, 226, 60, 34, "#ffb050", 0.4), (340, 230, 90, 36, "#a878ff", 0.45), (630, 230, 90, 36, "#a878ff", 0.45), (900, 270, 40, 80, "#ff9a60", 0.6), (300, 390, 90, 24, "#ff7ab8", 0.4), (480, 392, 110, 26, "#ffd070", 0.55), (660, 390, 90, 24, "#6ae0ff", 0.4), (110, 340, 50, 60, "#7ab0ff", 0.4), (860, 340, 50, 60, "#ff8ad0", 0.35))
    for x, y, w, h, c, o in glows:
        a(f'<ellipse cx="{x}" cy="{y}" rx="{w}" ry="{h}" fill="{c}" opacity="{o}" filter="url(#soft)"/>')
    for k in range(150):
        r, a0, l = rnd.uniform(RINK_IN + 4, RINK_OUT - 4), rnd.uniform(0, 1), rnd.randint(3, 9)
        ring = rink_ring(r + 0.01, 5); i = int(a0 * len(ring))
        wob = rnd.uniform(-2.4, 2.4)
        pts = [ring[(i + j) % len(ring)] for j in range(l)]
        pts = [(x * (1 + wob * j / 1200), y * (1 + wob * j / 600)) for j, (x, y) in enumerate(pts)]
        a('<path d="M' + " L".join("%.1f %.1f" % rink_at(*p)[:2] for p in pts) + f'" stroke="#fff" stroke-width="{rnd.uniform(0.5, 1.2):.1f}" fill="none" opacity="{rnd.uniform(0.18, 0.5):.2f}"/>')
    # The line, in Christmas colours, under the ice.
    for i in range(4):
        for j in range(16):
            y0, y1 = RINK_IN + (RINK_OUT - RINK_IN) * j / 16, RINK_IN + (RINK_OUT - RINK_IN) * (j + 1) / 16
            q = [rink_at(*p)[:2] for p in ((-24 + i * 12, y0), (-12 + i * 12, y0), (-12 + i * 12, y1), (-24 + i * 12, y1))]
            a(f'<polygon points="{" ".join("%.1f,%.1f" % p for p in q)}" fill="{"#e2384e" if (i + j) % 2 else "#ffffff"}" opacity="0.82"/>')
    # The rings dusted with snow, and the red lines.
    for r1, r2 in ((RINK_WALL_OUT, RINK_OUT), (RINK_IN, RINK_WALL_IN)):
        a(rink_band(r1, r2, "#eef3ff", 'opacity="0.6"'))
        for k in range(420):
            q = rnd.choice(rink_ring(r2 + (r1 - r2) * rnd.random(), 3)); q = (q[0] + (rnd.uniform(-2 * RINK_S, 0) * (1 if q[0] > 0 else -1) if abs(abs(q[0]) - RINK_S) < 12 else rnd.uniform(-5, 5)), q[1])
            x, y, z = rink_at(*q)
            a(f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{rnd.uniform(3, 11) * z:.1f}" ry="{rnd.uniform(1, 3) * z:.1f}" fill="{rnd.choice(["#ffffff", "#ffffff", "#c4d0f4"])}" opacity="{rnd.uniform(0.25, 0.7):.2f}"/>')
    a(rink_band(RINK_OUT + 1.5, RINK_OUT - 1.5, "#e2283c") + rink_band(RINK_IN + 1.5, RINK_IN - 1.5, "#e2283c"))
    a('</g>')
    # The snow round it, the far boards, and the gate's posts.
    a(fluff([p for p in rink_ring(RINK_WALL_OUT + 15, 4) if p[1] < 60] + [(x, -RINK_WALL_OUT - 13) for x in range(-RINK_S, RINK_S, 17)], 15, 3))
    a(boards(RINK_WALL_OUT, False, 1))
    for gx in RINK_GATE:
        x, y, z = rink_at(gx, -RINK_WALL_OUT)
        a(f'<path d="M{x:.1f} {y + 1:.1f} V{y - 34 * z:.1f}" stroke="{INK}" stroke-width="7"/><path d="M{x:.1f} {y:.1f} V{y - 34 * z:.1f}" stroke="#fff" stroke-width="4.6"/><path d="M{x:.1f} {y:.1f} V{y - 34 * z:.1f}" stroke="#e2283c" stroke-width="4.6" stroke-dasharray="3.4 3.4"/><circle cx="{x:.1f}" cy="{y - 36 * z:.1f}" r="4" fill="#f4f8ff" stroke="{INK}" stroke-width="1.2"/>')
    for x, y in ((40, 470), (920, 470)): a(f'<ellipse cx="{x}" cy="{y + 40}" rx="90" ry="26" fill="url(#warm)"/>')
    a('<radialGradient id="eve" cx="0.5" cy="0.5" r="0.72"><stop offset="0.62" stop-color="#1c1450" stop-opacity="0"/><stop offset="1" stop-color="#1c1450" stop-opacity="0.5"/></radialGradient><rect width="960" height="540" fill="url(#eve)"/>')
    return f'<g transform="scale(1.5)">{"".join(out)}</g>'


save("spr_xmas_rink_0", 1440, 810, rink())
RINK_LOOK, RINK_OUT = RINK_LOOKS[1], 247        # (red_out in xmas_skate_levels: more snow on the outside)
save("spr_xmas_rink_1", 1440, 810, rink(1))
RINK_OUT = 274
RINK_LOOK = RINK_LOOKS[0]


# What stands on the rink, drawn over (or under) the snakes: the middle, 600 x 180 from (180, 185), and the near boards, from y 270 down.
def rinkisland():
    out = [boards(RINK_WALL_IN, False, 2, True), f'<path d="{rink_path(RINK_WALL_IN - 4)}" fill="#8c9cd8"/><path d="{rink_path(RINK_WALL_IN - 7, 4)}" fill="#dfe7fd"/><path d="{rink_path(RINK_WALL_IN - 24, 8)}" fill="#f4f7ff"/>']
    a = out.append
    # The children's footprints, all round their snowman, and what they left there: a sledge, a shovel and a mitten.
    rnd = random.Random(12)
    for k in range(64):
        g = 2 * math.pi * k / 64 * 2; r = 50 + 88 * abs(math.sin(k * 0.31))
        x, y, _ = rink_at(math.cos(g) * r * 1.5 + rnd.uniform(-3, 3), math.sin(g) * r * 0.42 + 4)
        a(f'<ellipse cx="{x:.1f}" cy="{y - 6:.1f}" rx="2.6" ry="1.3" fill="#a8b8ea"/>')
    a(f'<g transform="translate(590 284)"><path d="M2 20 H50 Q60 20 58 11" stroke="{INK}" stroke-width="4" fill="none" stroke-linecap="round"/><path d="M2 20 H50 Q60 20 58 11" stroke="#e8b04a" stroke-width="2" fill="none" stroke-linecap="round"/><path d="M10 19 V11 M40 19 V11" stroke="{INK}" stroke-width="3"/><rect x="2" y="7" width="48" height="5.4" rx="2" fill="url(#red)" stroke="{INK}" stroke-width="1.5"/><path d="M57 11 Q70 14 74 24" stroke="#7a4a24" stroke-width="1.4" fill="none"/></g>')
    a(f'<g transform="translate(408 268) scale(0.8) rotate(9 8 40)"><path d="M8 6 V34" stroke="{INK}" stroke-width="4.4"/><path d="M8 6 V34" stroke="#c88a4a" stroke-width="2.2"/><path d="M3 5 H13" stroke="{INK}" stroke-width="4" stroke-linecap="round"/><path d="M2 32 H14 V44 Q8 50 2 44 Z" fill="#5ab8ff" stroke="{INK}" stroke-width="1.5"/></g><ellipse cx="413" cy="306" rx="11" ry="4" fill="#fff"/>')
    a(f'<g transform="translate(446 316) rotate(-30)"><path d="M0 0 V-7 Q4 -12 8 -7 V0 Z M8 -4 Q12 -7 12 -2 L8 0" fill="#5ad88a" stroke="{INK}" stroke-width="1.2"/></g>')
    # A snow angel, and a heap of snowballs for later.
    a('<g transform="translate(330 306) scale(1 0.5)" fill="#b4c2f0"><circle cx="0" cy="-19" r="8"/><path d="M-6 -12 H6 L8 6 L15 26 H-15 L-8 6 Z"/><path d="M-6 -11 Q-30 -22 -29 -2 Q-22 8 -7 0 Z M6 -11 Q30 -22 29 -2 Q22 8 7 0 Z"/></g>')
    a("".join(f'<circle cx="{x}" cy="{y}" r="5.4" fill="url(#ball)" stroke="#5a6cae" stroke-width="1.2"/>' for x, y in ((380, 324), (390, 325), (400, 324), (385, 316.6), (395, 316.6), (390, 309))))
    # Their snowman: three balls that don't quite sit on each other, a bucket for a hat, and everything a bit crooked.
    snow = 'fill="url(#ball)" stroke="#5a6cae" stroke-width="1.6"'
    a('<g transform="translate(484 312) scale(0.66) translate(-484 -312)">')
    a(f'<ellipse cx="482" cy="308" rx="40" ry="8" fill="#a8b8ea"/><path d="M451 296 Q444 272 466 264 Q492 254 507 270 Q520 288 506 304 Q480 316 456 305 Z" {snow}/><path d="M459 262 Q456 238 476 234 Q500 232 502 250 Q504 266 488 270 Q466 274 459 262 Z" {snow}/>')
    a(f'<path d="M461 252 L437 238 M443 241.6 L441 233 M443 241.6 L434 243.6" stroke="#6a4024" stroke-width="2.8" fill="none" stroke-linecap="round"/><path d="M500 248 L522 226 M516 232 L525 234" stroke="#6a4024" stroke-width="2.8" fill="none" stroke-linecap="round"/><path d="M517 228 Q513 219 519 215 Q525 211 529 218 L532 224 Q530 230 524 231 Z" fill="#ff5a5a" stroke="{INK}" stroke-width="1.4"/>')
    a(f'<g transform="rotate(-9 478 222)"><path d="M462 222 Q462 206 478 205 Q496 205 496 222 Q495 238 478 238 Q463 237 462 222 Z" {snow}/><circle cx="472" cy="218" r="2.9" fill="#1c1626"/><circle cx="485.6" cy="216.6" r="2" fill="#1c1626"/><path d="M477 222 L496 229 L477 227.4 Z" fill="url(#carrot)" stroke="{INK}" stroke-width="1.1" stroke-linejoin="round"/>' + "".join(f'<circle cx="{x}" cy="{y}" r="1.1" fill="#1c1626"/>' for x, y in ((468, 228), (471, 231.4), (475, 233), (479.4, 233), (483.4, 231))) + f'<circle cx="466" cy="225" r="2.4" fill="#ff9ab0" opacity="0.7"/></g>')
    a(f'<path d="M462 238 Q478 247 497 234" stroke="{INK}" stroke-width="8" fill="none" stroke-linecap="round"/><path d="M462 238 Q478 247 497 234" stroke="#ffd84a" stroke-width="5.6" fill="none" stroke-linecap="round"/><path d="M466 240 L460 268" stroke="{INK}" stroke-width="8" stroke-linecap="round"/><path d="M466 240 L460 268" stroke="#ffd84a" stroke-width="5.6" stroke-linecap="round"/><path d="M470 239 l1 5 M481 241 l0.4 4.6 M491 236 l2 4.4 M462.6 249 l5 1 M461 257 l5 1" stroke="#e2283c" stroke-width="2.4"/>')
    a(f'<circle cx="482" cy="252" r="2.2" fill="#e2283c" stroke="{INK}" stroke-width="0.8"/><rect x="482" y="260" width="4.4" height="4.4" fill="#5ab8ff" stroke="{INK}" stroke-width="0.8"/><circle cx="485" cy="279" r="2.8" fill="#5ad88a" stroke="{INK}" stroke-width="0.8"/><circle cx="483" cy="291" r="1.8" fill="#1c1626"/>')
    a(f'<g transform="translate(-3 1) rotate(-17 476 206)"><path d="M462 208 L466 190 H486 L491 208 Z" fill="#5a8ae0" stroke="{INK}" stroke-width="1.6" stroke-linejoin="round"/><path d="M460 208 H493" stroke="{INK}" stroke-width="4.4" stroke-linecap="round"/><path d="M460 208 H493" stroke="#8ab4ff" stroke-width="2.2" stroke-linecap="round"/><path d="M469 194 L467 204" stroke="#c4dcff" stroke-width="2" stroke-linecap="round"/><path d="M462 208 Q452 190 474 187" stroke="#dfe7fd" stroke-width="1.6" fill="none"/></g>')
    # And a small one next to it, by the youngest.
    a(f'<ellipse cx="531" cy="309" rx="13" ry="3.4" fill="#a8b8ea"/><path d="M520 302 Q518 291 530 290 Q543 291 541 302 Q538 309 530 309 Q522 308 520 302 Z" {snow}/><circle cx="531" cy="284" r="7.4" {snow}/><circle cx="529" cy="283" r="1.3" fill="#1c1626"/><circle cx="534.6" cy="282" r="1.7" fill="#1c1626"/><path d="M531 285 l7 3 l-7 0 Z" fill="#e0641a"/><path d="M521 297 L512 291 M541 296 L549 299" stroke="#6a4024" stroke-width="1.8" stroke-linecap="round"/><path d="M526 277.6 Q531 270 536 277" stroke="#e2283c" stroke-width="3" fill="none"/></g>')
    a(boards(RINK_WALL_IN, True, 3, True))
    for gx, t in ((-92, "HISS-MAS ON ICE"), (92, "THIN ICE AHEAD")):
        x, y, z = rink_at(gx, RINK_WALL_IN)
        a(f'<text x="{x:.1f}" y="{y - 5.2 * z:.1f}" font-family="Arial Black, Arial" font-weight="900" font-size="7.4" text-anchor="middle" fill="#2a3a7c">{t}</text>')
    return f'<g transform="scale(1.5) translate(-180 -185)">{"".join(out)}</g>'


def rinkrail(signs=((-120, "MERRY HISS-MAS", "#c81e3c"), (0, "HOT COCOA 5c", "#7a4420"), (120, "SKATE SSSAFELY", "#1c6a52"))):
    out = [fluff([p for p in rink_ring(RINK_WALL_OUT + 13, 4) if p[1] > 20] + [(x, RINK_WALL_OUT + 13) for x in range(-RINK_S, RINK_S, 17)], 14, 9), boards(RINK_WALL_OUT, True, 4)]
    for gx, t, c in signs:
        x, y, z = rink_at(gx, RINK_WALL_OUT)
        out.append(f'<text x="{x:.1f}" y="{y - 5 * z:.1f}" font-family="Arial Black, Arial" font-weight="900" font-size="9.4" text-anchor="middle" fill="{c}">{t}</text>')
    return f'<g transform="scale(1.5) translate(0 -270)">{"".join(out)}</g>'


save("spr_xmas_rinkisland_0", 900, 270, rinkisland())
save("spr_xmas_rinkrail_0", 1440, 405, rinkrail())


# Snow that has buried a piece of the railing and pours down over the boards onto the ice: over the inner boards (0), where
# there's room for it before the red line, and over the far ones (1), where there's less. The boards' foot is at (140, 64),
# their railing 46 higher; it's drawn at half the size.
def railsnow(f):
    foot = 113 if f == 0 else 81
    rnd = random.Random(8 + f)
    lumps = [(x, 19 - 3 * math.cos((x - 140) / 40) + rnd.uniform(-1, 1), 15, 6.5) for x in list(range(16, 76, 11)) + list(range(206, 268, 11))]     # what lies on the railing beside it
    rows = 7 if f == 0 else 5
    for k in range(rows):
        q = k / (rows - 1)
        y, w, r = 19 + (foot - 30) * q, 46 + 58 * q ** 0.8, 21 - 6 * q
        n = round(w / 10)
        for i in range(n + 1): lumps.append((140 - w + 2 * w * i / n + rnd.uniform(-3, 3), y + rnd.uniform(-2.5, 2.5) - (5 * (1 - abs(2 * i / n - 1)) if k == 0 else 0), r * rnd.uniform(0.9, 1.15), r * 0.68))
    # (All their outlines first, so that they make one heap; then each one with its shaded underside.)
    s = f'<ellipse cx="140" cy="{foot - 2}" rx="126" ry="{8 if f == 0 else 6}" fill="#3c4c9c" opacity="0.35"/>'
    s += "".join(f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{a + 2.2:.1f}" ry="{b + 2.2:.1f}" fill="#5a6cae"/>' for x, y, a, b in lumps)
    s += "".join(f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{a:.1f}" ry="{b:.1f}" fill="#b4c6f4"/><ellipse cx="{x - 0.6:.1f}" cy="{y - 2.6:.1f}" rx="{a * 0.97:.1f}" ry="{b * 0.88:.1f}" fill="{"#ffffff" if y < 46 else "#f4f8ff"}"/>' for x, y, a, b in lumps)
    # Lumps that rolled on.
    for x in (30, 62, 118, 171, 226, 250):
        r = rnd.uniform(3.6, 5.6) * (1 if f == 0 else 0.7); y = foot - 5 + rnd.uniform(-2, 2)
        s += f'<circle cx="{x}" cy="{y:.1f}" r="{r:.1f}" fill="url(#ball)" stroke="#5a6cae" stroke-width="1.4"/>'
    return s


for f in range(2): save(f"spr_xmas_railsnow_{f}", 280, 120, railsnow(f))


# Where the ice is thin (0), cracks (1), and has broken: a hole into the lake (2).
def icehole(f):
    rnd = random.Random(31)
    ring = lambda r, wob, n=26: [(80 + r * (1 + rnd.uniform(-wob, wob)) * math.cos(2 * math.pi * k / n), 50 + r * 0.61 * (1 + rnd.uniform(-wob, wob)) * math.sin(2 * math.pi * k / n)) for k in range(n)]
    poly = lambda pts: "M" + " L".join(f"{x:.1f} {y:.1f}" for x, y in pts) + " Z"
    crack = ""
    for k in range(7 if f == 0 else 11):
        g, r, d = 2 * math.pi * k / (7 if f == 0 else 11) + rnd.uniform(-0.2, 0.2), 3, "M80 50"
        while r < (46 if f == 0 else 68):
            r += rnd.uniform(9, 16); g += rnd.uniform(-0.24, 0.24); d += f" L{80 + r * math.cos(g):.1f} {50 + r * 0.61 * math.sin(g):.1f}"
        crack += f'<path d="{d}"/>'
    if f < 2:
        net = "" if f == 0 else "".join(f'<path d="{poly(ring(r, 0.09, 13))}"/>' for r in (24, 46))
        return f"""<path d="{poly(ring(72, 0.03))}" fill="#c8ecff" opacity="0.75"/><path d="{poly(ring(66, 0.04))}" fill="#3f6cc0" opacity="0.8"/><path d="{poly(ring(48, 0.06))}" fill="#284c9c" opacity="0.7"/>
        <g stroke="#1c3478" stroke-width="{2 if f == 0 else 3.4}" fill="none" stroke-linejoin="round" transform="translate(0.8 1.6)" opacity="0.7">{crack}{net}</g><g stroke="#fff" stroke-width="{1.5 if f == 0 else 2.4}" fill="none" stroke-linejoin="round">{crack}{net}</g><path d="M34 34 Q46 24 62 22" stroke="#fff" stroke-width="3" fill="none" stroke-linecap="round" opacity="0.7"/>"""
    rim = ring(70, 0.07)
    floes = "".join(f'<g transform="translate({x} {y}) rotate({r})"><path d="M-{w} 1 L-{w * 0.4:.0f} -{w * 0.5:.0f} L{w * 0.7:.0f} -{w * 0.4:.0f} L{w} 3 L{w * 0.1:.0f} {w * 0.6:.0f} Z" transform="translate(0 3)" fill="#4a86c4"/><path d="M-{w} 1 L-{w * 0.4:.0f} -{w * 0.5:.0f} L{w * 0.7:.0f} -{w * 0.4:.0f} L{w} 3 L{w * 0.1:.0f} {w * 0.6:.0f} Z" fill="#e4f6ff"/></g>' for x, y, w, r in ((44, 50, 10, 8), (112, 62, 12, -14), (98, 34, 8, 20), (64, 72, 7, -6)))
    return f"""<path d="{poly(rim)}" fill="#f4fbff" stroke="#8fb8ec" stroke-width="2" stroke-linejoin="round"/><path d="{poly([(80 + (x - 80) * 0.88, 50 + (y - 50) * 0.86) for x, y in rim])}" fill="#7fb4e6"/><path d="{poly([(80 + (x - 80) * 0.86, 53.4 + (y - 50) * 0.8) for x, y in rim])}" fill="#0f2458"/><ellipse cx="80" cy="60" rx="44" ry="19" fill="#1c3f86"/>
    <path d="M40 44 q8 -4 16 0 t16 0 M84 52 q8 -4 16 0 t16 0 M58 62 q7 -3 14 0 t14 0" stroke="#6aa4e8" stroke-width="2.2" fill="none" stroke-linecap="round"/>{floes}"""


for f in range(3): save(f"spr_xmas_icehole_{f}", 160, 100, icehole(f))


# A seal that looks out of such a hole (the game draws as much of it as is over the water): 0, 1, 2 a grey one (looks, blinks, waves), 3, 4, 5
# a white pup.
def seal(f):
    pup, f = f // 3, f % 3
    top, low, spot = (("#9fb2d2", "#6f83ab", "#566a94"), ("#ffffff", "#dbe6f6", "#c3d3ea"))[pup]
    eye = lambda x: f'<path d="M{x - 6} 33 Q{x} 26.6 {x + 6} 33" stroke="#1a1426" stroke-width="3" fill="none" stroke-linecap="round"/>' if f == 2 else (f'<path d="M{x - 6} 32 Q{x} 36.6 {x + 6} 32" stroke="#1a1426" stroke-width="3" fill="none" stroke-linecap="round"/>' if f == 1 else
        f'<ellipse cx="{x}" cy="31" rx="6.4" ry="7.4" fill="#1a1426"/><circle cx="{x + 2}" cy="27.8" r="2.5" fill="#fff"/><circle cx="{x - 2.2}" cy="34" r="1.3" fill="#fff" opacity="0.8"/>')
    arm = "M72 62 Q88 52 89 34 Q90 28 84.6 30 Q74 36 68 50 Z" if f == 2 else "M71 64 Q84 68 88 78 Q80 82 68 76 Z"
    mouth = '<path d="M43.6 47 Q48 55.6 52.4 47 Z" fill="#8a1c38" stroke="#1a1426" stroke-width="1.6" stroke-linejoin="round"/>' if f == 2 else '<path d="M48 43 V46 M41.6 46.4 Q45 50 48 46 Q51 50 54.4 46.4" stroke="#1a1426" stroke-width="2" fill="none" stroke-linecap="round"/>'
    return f"""<path d="{arm}" fill="{low}" stroke="{INK}" stroke-width="2.8" stroke-linejoin="round"/><path d="M25 64 Q12 68 8 78 Q16 82 28 76 Z" fill="{low}" stroke="{INK}" stroke-width="2.8" stroke-linejoin="round"/>
    <path d="M18 84 Q19 64 21 52 Q14 42 18 27 Q25 5 48 5 Q71 5 78 27 Q82 42 75 52 Q77 64 78 84 Z" fill="{low}" stroke="{INK}" stroke-width="2.8" stroke-linejoin="round"/><path d="M21 38 Q19 9 48 7.4 Q77 9 75 38 Q70 20 48 19 Q26 20 21 38 Z" fill="{top}"/>
    <path d="M30 84 Q30 60 48 59 Q66 60 66 84 Z" fill="{top}" opacity="0.8"/><circle cx="36" cy="13.4" r="2.4" fill="{spot}"/><circle cx="43" cy="10.8" r="1.7" fill="{spot}"/><circle cx="60" cy="13" r="2.2" fill="{spot}"/>
    {eye(33)}{eye(63)}<circle cx="25.6" cy="42.6" r="4.4" fill="#ff8fa8" opacity="0.6"/><circle cx="70.4" cy="42.6" r="4.4" fill="#ff8fa8" opacity="0.6"/>
    <ellipse cx="41.4" cy="44" rx="8.6" ry="7" fill="#fff"/><ellipse cx="54.6" cy="44" rx="8.6" ry="7" fill="#fff"/>{mouth}<path d="M42.6 37.4 Q48 34.6 53.4 37.4 Q52 43 48 43.4 Q44 43 42.6 37.4 Z" fill="#1a1426"/><ellipse cx="46.4" cy="38.2" rx="1.8" ry="1" fill="#fff" opacity="0.8"/>
    <path d="M36 43 L19 40 M36 46 L19 48 M60 43 L77 40 M60 46 L77 48" stroke="{INK}" stroke-width="1.3" stroke-linecap="round" opacity="0.75"/>"""


for f in range(6): save(f"spr_xmas_seal_{f}", 96, 84, seal(f))


def fan(f):         # a penguin in the stands: 0, 1 for the red hat (sits, cheers), 2, 3 for the green one
    c, up = ("#e2283c", "#2aa552")[f // 2], f % 2
    wings = "M9 24 L1 9 M31 24 L39 9" if up else "M8.6 22 L4 31 M31.4 22 L36 31"
    beak = f'<path d="M15.5 18 H24.5 L20 {25 if up else 22.4} Z" fill="#f0962a" stroke="{INK}" stroke-width="1.2" stroke-linejoin="round"/>' + ('<path d="M17.6 19.6 H22.4 L20 22.8 Z" fill="#8a1c28"/>' if up else "")
    eyes = '<path d="M12.6 14.4 Q15 10.8 17.4 14.4 M22.6 14.4 Q25 10.8 27.4 14.4" stroke="#111" stroke-width="1.8" fill="none" stroke-linecap="round"/>' if up else '<circle cx="15.4" cy="13.6" r="1.7" fill="#111"/><circle cx="24.6" cy="13.6" r="1.7" fill="#111"/>'
    return f"""<path d="{wings}" stroke="{INK}" stroke-width="7.6" stroke-linecap="round"/><path d="{wings}" stroke="#26304e" stroke-width="4.8" stroke-linecap="round"/>
    <path d="M7 40 Q5 5 20 4 Q35 5 33 40 Z" fill="#26304e" stroke="{INK}" stroke-width="1.8"/><path d="M12 40 Q11 26 20 25 Q29 26 28 40 Z" fill="#fff"/>
    <path d="M20 17 Q18 8 13.4 9 Q9.4 11 11 17 Q14 21.4 20 21 Q26 21.4 29 17 Q30.6 11 26.6 9 Q22 8 20 17 Z" fill="#fff"/>{eyes}{beak}
    <path d="M8 25.4 Q20 31 32 25.4" stroke="{INK}" stroke-width="6.6" fill="none" stroke-linecap="round"/><path d="M8 25.4 Q20 31 32 25.4" stroke="{c}" stroke-width="4.4" fill="none" stroke-linecap="round"/><path d="M12 28 L10 37" stroke="{c}" stroke-width="4.6" stroke-linecap="round"/>"""


for f in range(4): save(f"spr_xmas_fan_{f}", 44, 42, f'<g transform="translate(2 1)">{fan(f)}</g>')


def chick(f):       # a small one, still in its grey down, with a bobble hat: 0, 1 red (sits, cheers), 2, 3 green
    c, up = ("#e2283c", "#2aa552")[f // 2], f % 2
    wings = "M7 21 L1 11 M25 21 L31 11" if up else "M6.6 20 L3 27 M25.4 20 L29 27"
    eyes = '<path d="M9.6 17 Q11.6 14 13.6 17 M18.4 17 Q20.4 14 22.4 17" stroke="#111" stroke-width="1.6" fill="none" stroke-linecap="round"/>' if up else '<circle cx="11.8" cy="16.4" r="1.6" fill="#111"/><circle cx="20.2" cy="16.4" r="1.6" fill="#111"/>'
    return f"""<path d="{wings}" stroke="{INK}" stroke-width="6.4" stroke-linecap="round"/><path d="{wings}" stroke="#8a94b4" stroke-width="3.8" stroke-linecap="round"/><path d="M4 35 Q2 9 16 8 Q30 9 28 35 Z" fill="#a4aeca" stroke="{INK}" stroke-width="1.6"/><path d="M8 35 Q8 25 16 25 Q24 25 24 35 Z" fill="#c8d0e6"/>
    <path d="M16 13 Q8 10 7.4 17 Q8 22 16 22 Q24 22 24.6 17 Q24 10 16 13 Z" fill="#fff"/>{eyes}<path d="M13 19 H19 L16 {24 if up else 22} Z" fill="#f0962a" stroke="{INK}" stroke-width="1"/>
    <path d="M5 13 Q6 4 16 4 Q26 4 27 13 Z" fill="{c}" stroke="{INK}" stroke-width="1.5"/><path d="M4.6 12.4 H27.4" stroke="{INK}" stroke-width="5" stroke-linecap="round"/><path d="M4.6 12.4 H27.4" stroke="#fff" stroke-width="2.8" stroke-linecap="round"/><circle cx="16" cy="3.6" r="3" fill="#fff" stroke="{INK}" stroke-width="1.2"/>"""


for f in range(4): save(f"spr_xmas_chick_{f}", 36, 36, f'<g transform="translate(2 0.6)">{chick(f)}</g>')


# The ice machine: a small one, to push by its handles (on the left). It goes right; its foot is at the bottom.
def icemachine():
    bar = "M84 66 L34 14 M96 56 L46 8 M34 14 L20 18 M46 8 L30 8"
    return f"""<path d="{bar}" stroke="{INK}" stroke-width="8" fill="none" stroke-linecap="round"/><path d="{bar}" stroke="#4a5078" stroke-width="4" fill="none" stroke-linecap="round"/><path d="M20 18 L27 16 M30 8 H37" stroke="#e2283c" stroke-width="6" stroke-linecap="round"/><rect x="52" y="20" width="15" height="13" rx="3" transform="rotate(44 59 26)" fill="#3a3050" stroke="{INK}" stroke-width="2"/><circle cx="60" cy="26" r="2.6" fill="#5ad88a"/>
    <path d="M58 88 Q52 100 64 100 H84 V88 Z" fill="#8c9ac6" stroke="{INK}" stroke-width="2.2"/><path d="M50 101 H86" stroke="#d8f6ff" stroke-width="4" stroke-linecap="round"/>
    <path d="M72 94 L76 50 Q78 38 92 38 H120 Q146 40 152 74 V94 Z" fill="#fbfdff" stroke="{INK}" stroke-width="2.8" stroke-linejoin="round"/><path d="M80 40.6 Q86 36.6 96 38 H120 Q142 40 149 64 Q138 48 116 47 H77 Z" fill="url(#red)" stroke="{INK}" stroke-width="1.8" stroke-linejoin="round"/>
    <path d="M73.4 80 L74.6 68 H98 L104 80 H152 V94 H72 Z" fill="url(#red)" stroke="{INK}" stroke-width="1.8" stroke-linejoin="round"/><path d="M112 54 Q134 56 138 74 Q126 62 108 64 Z" fill="#e2283c"/><path d="M124 88 L130 78 L136 88 Z" fill="#ffd84a" stroke="{INK}" stroke-width="1.4" stroke-linejoin="round"/><path d="M130 81.6 V85" stroke="{INK}" stroke-width="1.6"/>
    <circle cx="146" cy="70" r="13" fill="url(#glow)"/><circle cx="146" cy="70" r="4.6" fill="#fff6c0" stroke="{INK}" stroke-width="1.6"/>
    <circle cx="90" cy="96" r="6.6" fill="#2c2c44" stroke="{INK}" stroke-width="2"/><circle cx="90" cy="96" r="2.4" fill="url(#gold)"/><path d="M150 88 H164" stroke="{INK}" stroke-width="6" stroke-linecap="round"/><circle cx="164" cy="94" r="7.4" fill="#e4e8f8" stroke="{INK}" stroke-width="2.2"/><circle cx="164" cy="94" r="2.2" fill="#8c90b0"/>"""


save("spr_xmas_icemachine_0", 176, 104, icemachine())

# A mug of hot cocoa: a burst of speed. And the snakes' skates, one under each end of them.
save("spr_xmas_cocoa_0", 40, 40, f"""<path d="M12 8 Q9 4 12 1 M19 8 Q16 3 19.6 0 M26 8 Q23 4 26 1" stroke="#fff" stroke-width="2" fill="none" stroke-linecap="round" opacity="0.75"/><path d="M30 18 Q39 17 38 25 Q37 32 28 31" stroke="{INK}" stroke-width="6.6" fill="none"/><path d="M30 18 Q39 17 38 25 Q37 32 28 31" stroke="#e2283c" stroke-width="3.2" fill="none"/>
<path d="M4 13 H32 L30 35 Q29 39 25 39 H11 Q7 39 6 35 Z" fill="url(#red)" stroke="{INK}" stroke-width="2"/><ellipse cx="18" cy="13" rx="14" ry="4.6" fill="#7a4420" stroke="{INK}" stroke-width="2"/><rect x="10" y="8.6" width="7" height="6" rx="2" fill="#fff" stroke="#c8b8c8" stroke-width="0.8"/><rect x="18" y="9.6" width="7" height="6" rx="2" fill="#ffe8f0" stroke="#c8b8c8" stroke-width="0.8"/><path d="M7 25 L11 21 L15 25 L19 21 L23 25 L27 21 L30.4 24.4" stroke="#fff" stroke-width="2.2" fill="none" stroke-linejoin="round"/>""")
save("spr_xmas_skate_0", 26, 18, f"""<path d="M4 2 H13 V6 L20 8 Q22.4 9 22 12 H4 Z" fill="#fff" stroke="{INK}" stroke-width="1.6" stroke-linejoin="round"/><path d="M4 3 H13" stroke="#e2283c" stroke-width="2.4"/><path d="M12.4 7.4 L15 5.8 M14.8 8.6 L17 7" stroke="#e2283c" stroke-width="1.2"/><path d="M7 12 V15 M18 12 V15" stroke="{INK}" stroke-width="2"/><path d="M2 15.6 H21 Q24.6 15.6 24.6 11.6" stroke="{INK}" stroke-width="3" fill="none" stroke-linecap="round"/><path d="M2 15.4 H21 Q24.4 15.4 24.4 11.6" stroke="#dcecff" stroke-width="1.4" fill="none" stroke-linecap="round"/>""")


# ---------- The second rink: the winter fair, with a carousel in the middle ----------
def fairisland():                               # the middle of the rink without the carousel (that turns: see below)
    out = [boards(RINK_WALL_IN, False, 2, True), f'<path d="{rink_path(RINK_WALL_IN - 4)}" fill="#7484cc"/><path d="{rink_path(RINK_WALL_IN - 7, 4)}" fill="#cdd8fb"/><path d="{rink_path(RINK_WALL_IN - 24, 8)}" fill="#e6edff"/>']
    a = out.append
    rnd = random.Random(21)
    for k in range(90):
        g = rnd.uniform(0, 2 * math.pi); q = rnd.uniform(0.5, 1)
        x, y, _ = rink_at(math.cos(g) * 230 * q, math.sin(g) * 72 * q)
        a(f'<ellipse cx="{x:.1f}" cy="{y - 6:.1f}" rx="2.4" ry="1.2" fill="#a0aee6"/>')
    a('<ellipse cx="480" cy="306" rx="104" ry="37" fill="#ffd890" opacity="0.5" filter="url(#soft2)"/><ellipse cx="480" cy="312" rx="72" ry="24" fill="#6a78c0" opacity="0.6"/>')
    # The ticket booth, and a cart with candy floss. (The children beside it are drawn by the game: draw_kids in scr_xmas_skate.)
    a(f'<ellipse cx="298" cy="318" rx="26" ry="6" fill="#8c9cd8"/><rect x="280" y="276" width="36" height="42" fill="#fff" stroke="{INK}" stroke-width="1.6"/>' + "".join(f'<rect x="{x}" y="276" width="5" height="42" fill="#e2384e"/>' for x in (283, 293, 303)) + f'<rect x="286" y="284" width="24" height="15" fill="#ffdc8c" stroke="{INK}" stroke-width="1.4"/><path d="M283 301 H313" stroke="{INK}" stroke-width="4"/><path d="M283 301 H313" stroke="#ffd84a" stroke-width="2"/><path d="M274 277 L298 258 L322 277 Z" fill="#3a62d8" stroke="{INK}" stroke-width="1.6" stroke-linejoin="round"/><path d="M284 269 L298 258 L312 269 Q298 266 284 269 Z" fill="#f4f8ff"/><text x="298" y="315" font-family="Arial Black, Arial" font-weight="900" font-size="7" text-anchor="middle" fill="#2a1a50" stroke="#fff" stroke-width="2" paint-order="stroke">RIDES</text>')
    a(f'<ellipse cx="652" cy="318" rx="30" ry="6" fill="#8c9cd8"/><circle cx="636" cy="313" r="6.4" fill="#5a3018" stroke="{INK}" stroke-width="1.6"/><circle cx="668" cy="313" r="6.4" fill="#5a3018" stroke="{INK}" stroke-width="1.6"/><rect x="628" y="292" width="48" height="17" rx="3" fill="url(#red)" stroke="{INK}" stroke-width="1.6"/><path d="M631 292 V268 M673 292 V268" stroke="#fff4e0" stroke-width="2.4"/>'
      + "".join(f'<path d="M{626 + m * 9} 269 L{629 + m * 7.6:.1f} 259 H{636.6 + m * 7.6:.1f} L{635 + m * 9} 269 q-4.5 4 -9 0 Z" fill="{"#ff8ad8" if m % 2 else "#fff"}" stroke="{INK}" stroke-width="0.9"/>' for m in range(6))
      + "".join(f'<path d="M{x} 292 V284" stroke="#fff" stroke-width="1.6"/><path d="M{x - 6} 281 Q{x - 7} 274 {x} 273 Q{x + 7} 274 {x + 6} 281 Q{x} 287 {x - 6} 281 Z" fill="{c}" stroke="{INK}" stroke-width="1"/>' for x, c in ((640, "#ffb0e0"), (653, "#a8e0ff"), (666, "#ffb0e0"))))
    a(boards(RINK_WALL_IN, True, 3, True))
    for gx, t in ((-92, "CAROUSEL"), (92, "HOLD ON TIGHT")):
        x, y, z = rink_at(gx, RINK_WALL_IN)
        a(f'<text x="{x:.1f}" y="{y - 4.6 * z:.1f}" font-family="Arial Black, Arial" font-weight="900" font-size="6.8" text-anchor="middle" fill="#2a3a7c">{t}</text>')
    return f'<g transform="scale(1.5) translate(-180 -185)">{"".join(out)}</g>'


RINK_LOOK = RINK_LOOKS[1]
save("spr_xmas_rinkisland_1", 900, 270, fairisland())
save("spr_xmas_rinkrail_1", 1440, 405, rinkrail(((-120, "WINTER FAIR", "#7a2ab0"), (0, "GINGERBREAD 3c", "#7a4420"), (120, "NO HISSING", "#c81e3c"))))
RINK_LOOK = RINK_LOOKS[0]


# The carousel, as one sheet, at twice its size: 8 steps of its turning, after which it looks the same again (45 degrees).
# Four cells of 370 in a row: its roof (2 rows of 130, the rim's middle at (185, 84)), its floor (2 rows of 116, the middle at
# (185, 48)); then its middle column (one row, 8 cells of 60 x 112, the foot at (30, 108)).
def carousel():
    out = []
    a = out.append
    n = 16
    for f in range(8):
        turn = -45 * f / 8
        pt = lambda g, rx, ry, cx=185, cy=84: (cx + rx * math.cos(math.radians(g)), cy + ry * math.sin(math.radians(g)))
        a(f'<g transform="translate({f % 4 * 370} {f // 4 * 130})">')
        segs = sorted(range(n), key=lambda k: math.sin(math.radians((k + 0.5) * 360 / n + turn)))
        a(f'<path d="M41 84 A144 26 0 0 0 329 84 Q230 66 185 32 Q140 66 41 84 Z" fill="{INK}" stroke="{INK}" stroke-width="7" stroke-linejoin="round"/>')
        for k in segs:
            g1, g2 = k * 360 / n + turn, (k + 1) * 360 / n + turn
            (x1, y1), (x2, y2) = pt(g1, 144, 26), pt(g2, 144, 26)
            (c1, d1), (c2, d2) = pt(g1, 52, 10, cy=60), pt(g2, 52, 10, cy=60)
            lit = math.cos(math.radians((g1 + g2) / 2 + 130))
            red, white = ("#ff5a6a", "#ffffff") if lit > 0.3 else (("#e2283c", "#eef0ff") if lit > -0.45 else ("#b8142c", "#c8cef0"))
            a(f'<path d="M185 32 Q{c1:.1f} {d1:.1f} {x1:.1f} {y1:.1f} L{x2:.1f} {y2:.1f} Q{c2:.1f} {d2:.1f} 185 32 Z" fill="{red if k % 2 else white}"/>')
        # The scalloped edge that hangs from the rim, with its lights.
        for k in range(n):
            g1, g2 = k * 360 / n + turn, (k + 1) * 360 / n + turn
            if math.sin(math.radians((g1 + g2) / 2)) < 0: continue
            g1, g2 = [g if math.sin(math.radians(g)) > -0.02 else (0 if math.cos(math.radians(g)) > 0 else 180) for g in (g1, g2)]
            (x1, y1), (x2, y2) = pt(g1, 144, 26), pt(g2, 144, 26)
            a(f'<path d="M{x1:.1f} {y1:.1f} L{x2:.1f} {y2:.1f} V{y2 + 9:.1f} Q{(x1 + x2) / 2:.1f} {(y1 + y2) / 2 + 22:.1f} {x1:.1f} {y1 + 9:.1f} Z" fill="{"#3a62d8" if k % 2 else "#ffd84a"}" stroke="{INK}" stroke-width="2.4" stroke-linejoin="round"/>')
        a(f'<path d="M41 84 A144 26 0 0 0 329 84" stroke="{INK}" stroke-width="7.6" fill="none"/><path d="M41 84 A144 26 0 0 0 329 84" stroke="url(#gold)" stroke-width="4.4" fill="none"/>')
        for k in range(24):
            g = k * 15 + turn
            if math.sin(math.radians(g)) < -0.05: continue
            x, y = pt(g, 144, 26)
            c = ["#fff6c0", "#ff8a9a", "#8adcff"][k % 3]
            a(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="7" fill="{c}" opacity="0.35"/><circle cx="{x:.1f}" cy="{y:.1f}" r="3" fill="{c}"/>')
        a(f'<circle cx="185" cy="29" r="6" fill="url(#gold)" stroke="{INK}" stroke-width="2.4"/><path d="M185 2 L188.6 10.4 L197.6 11 L190.8 16.8 L193 25.6 L185 20.8 L177 25.6 L179.2 16.8 L172.4 11 L181.4 10.4 Z" fill="#ffe26a" stroke="{INK}" stroke-width="2.2" stroke-linejoin="round"/></g>')
        # The floor.
        a(f'<g transform="translate({f % 4 * 370} {260 + f // 4 * 116})"><path d="M61 48 V64 A124 44 0 0 0 309 64 V48 Z" fill="#8a2468" stroke="{INK}" stroke-width="5" stroke-linejoin="round"/>')
        for k in range(24):
            g = k * 15 + turn
            if math.sin(math.radians(g)) < 0.02: continue
            x, y = pt(g, 124, 44, cy=57)
            a(f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{1 + 6 * math.sin(math.radians(g)):.1f}" ry="5" fill="{"#ffd84a" if k % 2 else "#ff8ac8"}" stroke="{INK}" stroke-width="1.2"/>')
        a(f'<ellipse cx="185" cy="48" rx="124" ry="44" fill="#e8b878" stroke="{INK}" stroke-width="5"/>')
        for k in range(n):
            (x1, y1), (x2, y2) = pt(k * 360 / n + turn, 121, 41.6, cy=48), pt((k + 1) * 360 / n + turn, 121, 41.6, cy=48)
            a(f'<path d="M185 48 L{x1:.1f} {y1:.1f} A121 41.6 0 0 1 {x2:.1f} {y2:.1f} Z" fill="{"#f4d49c" if k % 2 else "#dca464"}"/>')
        a('<ellipse cx="185" cy="48" rx="121" ry="41.6" fill="none" stroke="url(#gold)" stroke-width="4"/><ellipse cx="185" cy="50" rx="34" ry="11" fill="#7a4424" opacity="0.5"/></g>')
        # The column, with its mirrors.
        a(f'<g transform="translate({f * 60} 492)"><path d="M8 6 V102 Q30 112 52 102 V6 Z" fill="#fff4e0" stroke="{INK}" stroke-width="3"/>')
        for k in range(8):
            g1, g2 = k * 45 + turn, (k + 1) * 45 + turn
            if math.sin(math.radians((g1 + g2) / 2)) < 0.05: continue
            x1, x2 = 30 + 21 * math.cos(math.radians(max(0, g1))), 30 + 21 * math.cos(math.radians(min(180, g2)))
            x1, x2 = min(x1, x2) + 1.4, max(x1, x2) - 1.4
            if x2 - x1 < 1: continue
            a(f'<rect x="{x1:.1f}" y="18" width="{x2 - x1:.1f}" height="34" rx="2" fill="#a8dcff" stroke="#d09a20" stroke-width="1.6"/><path d="M{x1 + (x2 - x1) * 0.3:.1f} 46 L{x1 + (x2 - x1) * 0.7:.1f} 24" stroke="#fff" stroke-width="2" opacity="0.8"/><rect x="{x1:.1f}" y="60" width="{x2 - x1:.1f}" height="32" rx="2" fill="{"#e2384e" if k % 2 else "#3a62d8"}" stroke="#d09a20" stroke-width="1.6"/>')
        a('<path d="M8 10 Q30 18 52 10 M8 98 Q30 108 52 98" stroke="url(#gold)" stroke-width="4" fill="none"/></g>')
    return "".join(out)


save("spr_xmas_carousel_0", 1480, 604, carousel())


# The big wheel of the fair, without its cabins (they hang straight: the game draws them). It turns round its middle.
def bigwheel():
    pt = lambda g, r: (130 + r * math.cos(math.radians(g)), 130 + r * math.sin(math.radians(g)))
    s = ""
    for col, w in ((INK, 5.4), ("#c8d0f4", 2.6)):
        s += f'<circle cx="130" cy="130" r="116" fill="none" stroke="{col}" stroke-width="{w}"/><circle cx="130" cy="130" r="98" fill="none" stroke="{col}" stroke-width="{w * 0.8:.1f}"/>'
        for k in range(16):
            (x1, y1), (x2, y2), (x3, y3) = pt(k * 22.5, 98), pt(k * 22.5 + 11.25, 116), pt(k * 22.5 + 22.5, 98)
            s += f'<path d="M{x1:.1f} {y1:.1f} L{x2:.1f} {y2:.1f} L{x3:.1f} {y3:.1f}" stroke="{col}" stroke-width="{w * 0.55:.1f}" fill="none"/>' + (f'<path d="M130 130 L{x1:.1f} {y1:.1f}" stroke="{col}" stroke-width="{w * 0.7:.1f}"/>' if k % 2 == 0 else "")
    cols = ["#ff5a6a", "#ffd84a", "#5ad88a", "#5ab8ff", "#ff8ad8"]
    for k in range(40):
        x, y = pt(k * 9, 116); s += f'<circle cx="{x:.1f}" cy="{y:.1f}" r="7" fill="{cols[k % 5]}" opacity="0.3"/><circle cx="{x:.1f}" cy="{y:.1f}" r="3" fill="{cols[k % 5]}"/>'
    for k in range(8):
        for q in (34, 56, 78): x, y = pt(k * 45, q); s += f'<circle cx="{x:.1f}" cy="{y:.1f}" r="2.4" fill="#fff6c0"/>'
    return s + f'<circle cx="130" cy="130" r="15" fill="url(#gold)" stroke="{INK}" stroke-width="3"/><path d="M130 119 L133 127 L141 127.4 L134.8 132.4 L137 140.4 L130 136 L123 140.4 L125.2 132.4 L119 127.4 L127 127 Z" fill="#e2283c"/>'


save("spr_xmas_wheel_0", 260, 260, bigwheel())


# The balloons of the carousel, huge Christmas balls to look at, in four looks. The ball's middle is at (50, 60), its radius 42.
def bauble(f):
    c1, c2, c3 = (("#ff8a90", "#e2283c", "#8a0c24"), ("#8af0a8", "#1f9a4c", "#0a4a28"), ("#a0dcff", "#2f6ee0", "#142a80"), ("#f0b0ff", "#a040d8", "#4a1478"))[f]
    s = f'<radialGradient id="bb{f}" cx="0.34" cy="0.28" r="0.85"><stop offset="0" stop-color="{c1}"/><stop offset="0.5" stop-color="{c2}"/><stop offset="1" stop-color="{c3}"/></radialGradient><clipPath id="bc{f}"><circle cx="50" cy="60" r="42"/></clipPath>'
    s += f'<path d="M44 12 Q41 2 50 2 Q59 2 56 12" stroke="{INK}" stroke-width="6" fill="none"/><path d="M44 12 Q41 2 50 2 Q59 2 56 12" stroke="#ffd84a" stroke-width="2.8" fill="none"/><circle cx="50" cy="60" r="42" fill="url(#bb{f})" stroke="{INK}" stroke-width="4"/><g clip-path="url(#bc{f})">'
    if f == 0: s += '<path d="M2 50 Q50 70 98 50 V64 Q50 84 2 64 Z" fill="url(#gold)"/><path d="M2 44 Q50 64 98 44 M2 70 Q50 90 98 70" stroke="#fff4c8" stroke-width="2.6" fill="none"/>' + "".join(f'<circle cx="{x}" cy="{y}" r="3.4" fill="#fff"/>' for x, y in ((18, 62), (34, 67), (50, 69), (66, 67), (82, 62)))
    if f == 1: s += '<g stroke="#fff" stroke-width="4" stroke-linecap="round">' + "".join(f'<g transform="rotate({k * 60} 50 62)"><path d="M50 62 V36 M50 44 L43 38 M50 44 L57 38"/></g>' for k in range(6)) + '</g><path d="M4 92 Q50 104 96 92 V110 H4 Z" fill="#fff" opacity="0.85"/>'
    if f == 2: s += "".join(f'<path transform="translate({x} {y}) scale({k})" d="M0 -10 L2.8 -3.4 L10 -3 L4.4 1.6 L6.2 8.6 L0 4.8 L-6.2 8.6 L-4.4 1.6 L-10 -3 L-2.8 -3.4 Z" fill="#ffe26a"/>' for x, y, k in ((50, 62, 1.5), (24, 50, 0.8), (76, 50, 0.8), (30, 82, 0.8), (70, 82, 0.8), (50, 32, 0.7)))
    if f == 3: s += '<path d="M-2 40 L14 56 L30 40 L46 56 L62 40 L78 56 L94 40 L104 50 M-2 60 L14 76 L30 60 L46 76 L62 60 L78 76 L94 60 L104 70" stroke="#ffd84a" stroke-width="5" fill="none" stroke-linejoin="round"/><path d="M-2 80 L14 96 L30 80 L46 96 L62 80 L78 96 L94 80" stroke="#fff" stroke-width="3.4" fill="none"/>'
    s += f'<path d="M14 86 Q50 116 88 80 Q80 104 50 104 Q24 104 14 86 Z" fill="#140c3c" opacity="0.25"/></g><path d="M22 46 Q26 32 38 26" stroke="#fff" stroke-width="6.5" fill="none" stroke-linecap="round" opacity="0.9"/><circle cx="20.6" cy="57" r="3.2" fill="#fff" opacity="0.8"/><rect x="39" y="10" width="22" height="12" rx="3" fill="url(#gold)" stroke="{INK}" stroke-width="3"/><path d="M44 12 V20 M50 12 V20 M56 12 V20" stroke="#a86a10" stroke-width="1.6"/>'
    return s


for f in range(4): save(f"spr_xmas_bauble_{f}", 100, 106, bauble(f))


# What the carousel's penguins throw: a Christmas pudding, its middle at (50, 54) and 42 wide each way; and what's left of it on
# the ice, a puddle of custard, 72 wide each way from (90, 55), with its crumbs.
HOLLY = f'<path d="M0 0 Q-7 -9 -14 -6 Q-15 -11 -22 -9 Q-20 -3 -24 1 Q-17 3 -16 8 Q-8 7 0 0 Z M0 0 Q7 -9 14 -6 Q15 -11 22 -9 Q20 -3 24 1 Q17 3 16 8 Q8 7 0 0 Z" fill="#2aa552" stroke="{INK}" stroke-width="2.4" stroke-linejoin="round"/>' + "".join(f'<circle cx="{x}" cy="{y}" r="5" fill="#e2283c" stroke="{INK}" stroke-width="2"/><circle cx="{x - 1.4}" cy="{y - 1.6}" r="1.4" fill="#fff"/>' for x, y in ((-4.6, 1), (4.6, 1), (0, -6)))


def pudding():
    rnd = random.Random(8)
    s = f'<radialGradient id="pud" cx="0.36" cy="0.3" r="0.85"><stop offset="0" stop-color="#b06a34"/><stop offset="0.55" stop-color="#74381a"/><stop offset="1" stop-color="#3e1a0c"/></radialGradient><circle cx="50" cy="54" r="42" fill="url(#pud)" stroke="{INK}" stroke-width="4"/>'
    for k in range(26):
        g, q = rnd.uniform(0.1, math.pi - 0.1), rnd.uniform(8, 36)
        x, y = 50 + math.cos(g) * q, 58 + math.sin(g) * q * 0.9
        s += f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{rnd.uniform(2, 3.6):.1f}" ry="2" transform="rotate({rnd.randint(0, 180)} {x:.1f} {y:.1f})" fill="{rnd.choice(["#2a0f08", "#2a0f08", "#e8a03c", "#c8443c"])}"/>'
    return s + f'<path d="M10 46 Q14 14 50 12 Q86 14 90 46 Q88 58 80 55 Q75 46 70 54 Q67 72 59 69 Q55 60 49 55 Q42 54 40 63 Q34 76 28 66 Q27 52 20 55 Q12 57 10 46 Z" fill="#fff6dc" stroke="{INK}" stroke-width="3.4" stroke-linejoin="round"/><path d="M18 40 Q24 22 42 19" stroke="#fff" stroke-width="6" fill="none" stroke-linecap="round"/><path d="M80 48 Q76 40 70 46 M58 62 Q55 52 48 49" stroke="#e4cfa0" stroke-width="2.6" fill="none" stroke-linecap="round"/><g transform="translate(50 14)">{HOLLY}</g>'


def custard():
    edge = lambda k, up=0: "M" + " ".join((lambda g, q: f'{"" if j == 0 else "L"}{90 + math.cos(g) * 72 * q * k:.1f} {55 - up + math.sin(g) * 43 * q * k:.1f}')(2 * math.pi * j / 90, 0.9 + 0.045 * math.sin(2 * math.pi * j / 90 * 9 + 1) + 0.06 * math.sin(2 * math.pi * j / 90 * 4 + 2)) for j in range(90)) + " Z"
    s = f'<path d="{edge(1.03)}" fill="#a8621c" stroke="{INK}" stroke-width="3" stroke-linejoin="round"/><path d="{edge(1, 2)}" fill="#ffcf4a"/><path d="{edge(0.8, 3)}" fill="#ffe07a"/><path d="M40 44 Q52 30 76 27" stroke="#fff8d8" stroke-width="5" fill="none" stroke-linecap="round"/>'
    for x, y, r in ((8, 28, 5), (170, 34, 6), (160, 88, 5), (22, 92, 6)): s += f'<ellipse cx="{x}" cy="{y}" rx="{r}" ry="{r * 0.62:.1f}" fill="#ffcf4a" stroke="{INK}" stroke-width="2"/>'
    # The squashed pudding, in lumps.
    for x, y, r in ((58, 56, 13), (120, 50, 12), (104, 72, 11), (82, 46, 17), (92, 60, 15)):
        s += f'<path d="M{x - r} {y + r * 0.3:.1f} Q{x - r * 0.9:.1f} {y - r * 0.8:.1f} {x} {y - r * 0.8:.1f} Q{x + r} {y - r * 0.7:.1f} {x + r} {y + r * 0.3:.1f} Q{x} {y + r * 0.8:.1f} {x - r} {y + r * 0.3:.1f} Z" fill="#74381a" stroke="{INK}" stroke-width="2.6" stroke-linejoin="round"/><path d="M{x - r * 0.6:.1f} {y - r * 0.3:.1f} Q{x - r * 0.3:.1f} {y - r * 0.6:.1f} {x + r * 0.2:.1f} {y - r * 0.55:.1f}" stroke="#b87a44" stroke-width="2.4" fill="none" stroke-linecap="round"/><circle cx="{x + r * 0.3:.1f}" cy="{y}" r="1.8" fill="#2a0f08"/><circle cx="{x - r * 0.3:.1f}" cy="{y + 2}" r="1.6" fill="#e8a03c"/>'
    return s + f'<g transform="translate(90 40) rotate(-14) scale(0.95)">{HOLLY}</g>'


save("spr_xmas_pudding_0", 100, 100, pudding())
save("spr_xmas_custard_0", 180, 110, custard())


# ---------- The supporters at the hockey match: Peto's in green, Sockee's in orange ----------
TEAMS = (("#46c43c", "#1c7a2a", "PETO"), ("#ff8a3a", "#c04a10", "SOCKEE"))


# A supporter, the foot's middle at (28, 58): 0 the scarf round the neck, 1 cheering, 2 the scarf held up high, 3 and 4 seen from
# behind (these stand on the near side), 4 with the wings up. Sockee's are 5 to 9.
def supporter(f):
    (c, dark, _), pose = TEAMS[f // 5], f % 5
    up, back = pose in (1, 2, 4), pose >= 3
    wings = "M9 24 L2 4 M31 24 L38 4" if pose == 2 else ("M9 24 L1 9 M31 24 L39 9" if up else "M8.6 22 L4 31 M31.4 22 L36 31")
    band = lambda d, w: f'<path d="{d}" stroke="{INK}" stroke-width="{w + 2.4}" fill="none" stroke-linecap="round"/><path d="{d}" stroke="{c}" stroke-width="{w}" fill="none" stroke-linecap="round"/><path d="{d}" stroke="#fff" stroke-width="{w}" fill="none" stroke-dasharray="4 4"/>'
    s = f'<path d="{wings}" stroke="{INK}" stroke-width="7.6" stroke-linecap="round"/><path d="{wings}" stroke="#26304e" stroke-width="4.8" stroke-linecap="round"/><path d="M7 40 Q5 5 20 4 Q35 5 33 40 Z" fill="#26304e" stroke="{INK}" stroke-width="1.8"/>'
    if not back:
        s += '<path d="M12 40 Q11 26 20 25 Q29 26 28 40 Z" fill="#fff"/><path d="M20 17 Q18 8 13.4 9 Q9.4 11 11 17 Q14 21.4 20 21 Q26 21.4 29 17 Q30.6 11 26.6 9 Q22 8 20 17 Z" fill="#fff"/>'
        s += '<path d="M12.6 14.4 Q15 10.8 17.4 14.4 M22.6 14.4 Q25 10.8 27.4 14.4" stroke="#111" stroke-width="1.8" fill="none" stroke-linecap="round"/>' if up else '<circle cx="15.4" cy="13.6" r="1.7" fill="#111"/><circle cx="24.6" cy="13.6" r="1.7" fill="#111"/>'
        s += f'<path d="M15.5 18 H24.5 L20 {25 if up else 22.4} Z" fill="#f0962a" stroke="{INK}" stroke-width="1.2" stroke-linejoin="round"/>' + ('<path d="M17.6 19.6 H22.4 L20 22.8 Z" fill="#8a1c28"/>' if up else "")
        s += f'<path d="M10.4 17.6 l3.4 1 M29.6 17.6 l-3.4 1" stroke="{c}" stroke-width="2" stroke-linecap="round"/>'        # (paint on the cheeks)
    # The bobble hat, in the team's colours.
    s += f'<path d="M8.6 9.6 Q9 -1 20 -1 Q31 -1 31.4 9.6 Z" fill="{c}" stroke="{INK}" stroke-width="1.6"/><path d="M14 8 Q14.6 0 18 -1 L22 -1 Q25.4 0 26 8 Z" fill="#fff"/><path d="M8.4 9 H31.6" stroke="{INK}" stroke-width="5.4" stroke-linecap="round"/><path d="M8.4 9 H31.6" stroke="{dark}" stroke-width="3.2" stroke-linecap="round"/><circle cx="20" cy="-2.6" r="3.4" fill="#fff" stroke="{INK}" stroke-width="1.3"/>'
    if pose == 2: s += band("M0 -8 Q20 -2 40 -8", 6.4)
    else: s += band("M8 25.4 Q20 31 32 25.4", 4.4) + ("" if back else band("M12 28 L10 37", 4.4))
    return f'<g transform="translate(8 18)">{s}</g>'


for f in range(10): save(f"spr_xmas_supporter_{f}", 56, 58, supporter(f))


# Their placards, 104 x 116, the stick's end at (52, 114): 4 of Peto's, then 4 of Sockee's.
def placard(f):
    c, dark, _ = TEAMS[f // 4]
    text = (("GO", "PETO!"), ("PETO", "&#9829;"), ("PETO", "No. 1"), ("HISS!", "HISS!"), ("GO", "SOCKEE!"), ("SOCKEE", "&#9829;"), ("SOCKEE", "No. 1"), ("SOCK", "IT!"))[f]
    paper, ink = ((c, "#fff"), ("#fff", dark), ("#ffe26a", dark), (dark, "#ffe26a"))[f % 4]
    rim = f'stroke="{dark}" stroke-width="3.4" paint-order="stroke" stroke-linejoin="round"'
    line = lambda t, y: f'<text x="52" y="{y}" font-family="Arial Black, Arial" font-weight="900" font-size="{20 if len(t) < 6 or t[0] == "&" else 18}" text-anchor="middle" fill="{"#e2283c" if t[0] == "&" else ink}" {rim if ink == "#fff" and t[0] != "&" else ""}>{t}</text>'
    return f'<path d="M52 50 V113" stroke="{INK}" stroke-width="8" stroke-linecap="round"/><path d="M52 50 V113" stroke="#d09a58" stroke-width="4.4" stroke-linecap="round"/><g transform="rotate({(-3, 2, -2, 3)[f % 4]} 52 32)"><rect x="4" y="6" width="96" height="52" rx="4" fill="{paper}" stroke="{INK}" stroke-width="3.4"/>{line(text[0], 29)}{line(text[1], 51)}</g>'


for f in range(8): save(f"spr_xmas_placard_{f}", 104, 116, placard(f))


# Their flags, 132 x 80 (the game waves them and draws the poles): stripes, and the snake's head in its hat.
def teamflag(f):
    c, dark, _ = TEAMS[f]
    head, belly, hat1 = (("#4fae1e", "#d8f07a", "#e2283c"), ("#b0592a", "#ffd890", "#2a9a4c"))[f]
    return f"""<rect x="1.5" y="1.5" width="129" height="77" fill="{c}" stroke="{INK}" stroke-width="3"/><rect x="3" y="27" width="126" height="26" fill="#fff"/><circle cx="66" cy="40" r="30" fill="#fff" stroke="{dark}" stroke-width="3.4"/>
    <path d="M46 46 Q44 28 64 28 Q80 28 86 40 Q90 50 78 56 Q52 62 46 46 Z" fill="{head}" stroke="{INK}" stroke-width="2.4"/><path d="M50 51 Q66 58 84 47 Q84 54 76 56.4 Q56 60 50 51 Z" fill="{belly}"/><circle cx="72" cy="39" r="6.4" fill="#fff" stroke="{INK}" stroke-width="1.8"/><circle cx="74" cy="39.6" r="2.8" fill="#111"/>
    <path d="M47 32 Q46 16 60 14 Q72 14 76 28 Z" fill="{hat1}" stroke="{INK}" stroke-width="2.2"/><path d="M45 32 L78 27.6" stroke="{INK}" stroke-width="9" stroke-linecap="round"/><path d="M45 32 L78 27.6" stroke="#fff" stroke-width="5.6" stroke-linecap="round"/><circle cx="48" cy="17" r="5" fill="#fff" stroke="{INK}" stroke-width="1.8"/>"""


for f in range(2): save(f"spr_xmas_teamflag_{f}", 132, 80, teamflag(f))


# The long banners, 520 x 64: Peto's and Sockee's.
def banner(f):
    c, dark, text = (("#46c43c", "#1c7a2a", "PETO! PETO! PETO!"), ("#ff8a3a", "#c04a10", "SOCKEE! SOCKEE!"), (ARI["skin"], ARI["dark"], "BOOO, ARI! BOOO!"))[f]
    ends = "".join(f'<g transform="translate({x} 32)"><path d="M0 -17 L4.6 -5.6 L17 -5 L7.4 2.8 L10.6 15 L0 8 L-10.6 15 L-7.4 2.8 L-17 -5 L-4.6 -5.6 Z" fill="#ffe26a" stroke="{INK}" stroke-width="2"/></g>' for x in (34, 486))
    return f'<rect x="2" y="2" width="516" height="60" fill="{c}" stroke="{INK}" stroke-width="4"/><path d="M4 8 H516 M4 56 H516" stroke="#fff" stroke-width="4"/>{ends}<text x="260" y="47" font-family="Arial Black, Arial" font-weight="900" font-size="{(46, 37, 36)[f]}" text-anchor="middle" fill="{"#ffe890" if f != 1 else "#fff"}" stroke="{dark}" stroke-width="7" paint-order="stroke" stroke-linejoin="round">{text}</text>'


for f in range(2): save(f"spr_xmas_banner_{f}", 520, 64, banner(f))
# Nobody cheers for Ari: against him the second banner is this one.
save("spr_xmas_aribanner_0", 520, 64, banner(2))


# ---------- The hockey match: its rink is built where the winter fair's was ----------
# Sizes as RINK_ above, on the same flat plane (hockey_ in scr_xmas_hockey: the numbers must be the same): half as long and as wide
# as the boards go, how round their corners are, where the goal lines are, half a goal's mouth, and the crease.
HOCKEY_X, HOCKEY_Y, HOCKEY_ROUND, HOCKEY_GOAL, HOCKEY_MOUTH, HOCKEY_CREASE = 440, 286, 140, 350, 108, 134
HOCKEY_LOOK = (1.2, "#c81e3c", "#1c5a9c", "#8ad8ff")


def hockey_half(k, grow=0, step=6):             # half the boards, from the right to the left: k = 1 the near half, -1 the far one
    x, y, r = HOCKEY_X + grow, HOCKEY_Y + grow, HOCKEY_ROUND + grow
    pts = [(x, k * (y - r) * i / 7) for i in range(7)]
    pts += [(x - r + r * math.cos(math.radians(a)), k * (y - r + r * math.sin(math.radians(a)))) for a in range(0, 90, step)]
    return pts + [((x - r) * (1 - 2 * i / 24), k * y) for i in range(25)] + [(-px, py) for px, py in reversed(pts)]


def hockey_path(grow=0):
    return "M" + " L".join("%.1f %.1f" % rink_at(*p)[:2] for p in hockey_half(1, grow) + hockey_half(-1, grow)[::-1]) + " Z"


def flat(pts, fill, more=""):                   # a shape painted on the ice
    return f'<polygon points="{" ".join("%.1f,%.1f" % rink_at(*p)[:2] for p in pts)}" fill="{fill}" {more}/>'


def flat_ring(cx, cy, r, w, col, more="", a0=0, a1=360):
    arc = lambda q: [rink_at(cx + q * math.cos(math.radians(a)), cy + q * math.sin(math.radians(a)))[:2] for a in range(a0, a1 + 1, 6)]
    pts = arc(r + w / 2) + arc(r - w / 2)[::-1]
    return f'<polygon points="{" ".join("%.1f,%.1f" % p for p in pts)}" fill="{col}" {more}/>'


def hockey():
    rnd = random.Random(15)
    out = [f"""<radialGradient id="warm"><stop offset="0" stop-color="#ffcf70" stop-opacity="0.75"/><stop offset="0.5" stop-color="#ffb050" stop-opacity="0.28"/><stop offset="1" stop-color="#ffa040" stop-opacity="0"/></radialGradient>
    <linearGradient id="hockeyice" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#a8bcf0"/><stop offset="0.35" stop-color="#bcd8f8"/><stop offset="1" stop-color="#e4f4ff"/></linearGradient>
    <filter id="soft" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="13"/></filter>
    <clipPath id="onhockey"><path d="{hockey_path()}"/></clipPath>""", fair()]
    a = out.append
    a(f'<path d="{hockey_path(26)}" fill="#a4b0ea"/><path d="{hockey_path()}" fill="url(#hockeyice)"/><g clip-path="url(#onhockey)">')
    for x, y, w, h, c, o in ((170, 262, 80, 40, "#ffcf80", 0.5), (790, 262, 80, 40, "#ffcf80", 0.5), (480, 215, 150, 18, "#b890ff", 0.5), (130, 380, 90, 70, "#5ad04a", 0.3), (830, 380, 90, 70, "#ff8a3a", 0.35), (480, 440, 260, 30, "#ffffff", 0.7)):
        a(f'<ellipse cx="{x}" cy="{y}" rx="{w}" ry="{h}" fill="{c}" opacity="{o}" filter="url(#soft)"/>')
    # Under the ice: a big star of ice in the middle, the lines (the red one a candy cane), the circle, the creases.
    for k in range(6):
        b = lambda r, d: (r * math.cos(math.radians(k * 60 + d)), r * math.sin(math.radians(k * 60 + d)))
        a(flat([b(0, 0), b(9, 40), b(66, 5), b(72, 0), b(66, -5), b(9, -40)], "#7ab4ec", 'opacity="0.55"'))
        for r in (34, 50): a(flat([b(r, 0), b(r + 16, 19), b(r + 20, 14), b(r + 8, 0), b(r + 20, -14), b(r + 16, -19)], "#7ab4ec", 'opacity="0.55"'))
    n = 26
    for j in range(n):
        y0, y1 = -HOCKEY_Y + 2 * HOCKEY_Y * j / n, -HOCKEY_Y + 2 * HOCKEY_Y * (j + 1) / n
        a(flat([(-5, y0), (5, y0 + 9), (5, y1 + 9), (-5, y1)], "#e2384e" if j % 2 else "#ffffff", 'opacity="0.85"'))
    for x in (-130, 130): a(flat([(x - 5, -HOCKEY_Y), (x + 5, -HOCKEY_Y), (x + 5, HOCKEY_Y), (x - 5, HOCKEY_Y)], "#3a72d8", 'opacity="0.75"'))
    a(flat_ring(0, 0, 80, 4, "#3a72d8", 'opacity="0.8"') + flat_ring(0, 0, 5, 10, "#c81e3c"))
    for k in (-1, 1):
        gx = k * HOCKEY_GOAL
        half = [(gx - k * HOCKEY_CREASE * math.cos(math.radians(d)), HOCKEY_CREASE * math.sin(math.radians(d))) for d in range(-90, 91, 6)]
        # (Peto's green, Sockee's orange.)
        a(flat(half, "#4cc83c" if k < 0 else "#f07a28", 'opacity="0.55"') + flat_ring(gx, 0, HOCKEY_CREASE, 4, "#1e8a2c" if k < 0 else "#b8480e", 'opacity="0.9"', *((90, 270) if k > 0 else (-90, 90))))
        a(flat([(gx - 2, -HOCKEY_Y), (gx + 2, -HOCKEY_Y), (gx + 2, HOCKEY_Y), (gx - 2, HOCKEY_Y)], "#e2384e", 'opacity="0.8"'))
    for k in range(120):        # scratches
        x, y, d, l = rnd.uniform(-430, 430), rnd.uniform(-280, 280), rnd.uniform(0, 360), rnd.uniform(20, 90)
        bow = rnd.uniform(-14, 14)
        p, q, m = rink_at(x, y), rink_at(x + l * math.cos(math.radians(d)), y + l * math.sin(math.radians(d))), rink_at(x + l / 2 * math.cos(math.radians(d)) - bow * math.sin(math.radians(d)), y + l / 2 * math.sin(math.radians(d)) + bow * math.cos(math.radians(d)))
        a(f'<path d="M{p[0]:.1f} {p[1]:.1f} Q{m[0]:.1f} {m[1]:.1f} {q[0]:.1f} {q[1]:.1f}" stroke="#fff" stroke-width="{rnd.uniform(0.6, 1.4):.1f}" fill="none" opacity="{rnd.uniform(0.3, 0.75):.2f}"/>')
    a('</g>')
    a(fluff([p for p in hockey_half(-1, 14)], 13, 3))
    a(boards(0, False, 1, pts=hockey_half(-1)))
    for gx in RINK_GATE:
        x, y, z = rink_at(gx, -HOCKEY_Y)
        a(f'<path d="M{x:.1f} {y + 1:.1f} V{y - 34 * z:.1f}" stroke="{INK}" stroke-width="7"/><path d="M{x:.1f} {y:.1f} V{y - 34 * z:.1f}" stroke="#fff" stroke-width="4.6"/><path d="M{x:.1f} {y:.1f} V{y - 34 * z:.1f}" stroke="#e2283c" stroke-width="4.6" stroke-dasharray="3.4 3.4"/><circle cx="{x:.1f}" cy="{y - 36 * z:.1f}" r="4" fill="#f4f8ff" stroke="{INK}" stroke-width="1.2"/>')
    a('<radialGradient id="eve" cx="0.5" cy="0.5" r="0.72"><stop offset="0.62" stop-color="#1c1450" stop-opacity="0"/><stop offset="1" stop-color="#1c1450" stop-opacity="0.5"/></radialGradient><rect width="960" height="540" fill="url(#eve)"/>')
    return f'<g transform="scale(1.5)">{"".join(out)}</g>'


def hockeyrail():
    out = [fluff(hockey_half(1, 12), 13, 9), boards(0, True, 4, pts=hockey_half(1))]
    for gx, t, c in ((-200, "NO BITING", "#1c5a9c"), (0, "HISS-MAS HOCKEY", "#c81e3c"), (200, "FREE HUGS", "#1c6a52")):
        x, y, z = rink_at(gx, HOCKEY_Y)
        out.append(f'<text x="{x:.1f}" y="{y - 4.6 * z:.1f}" font-family="Arial Black, Arial" font-weight="900" font-size="9" text-anchor="middle" fill="{c}">{t}</text>')
    return f'<g transform="scale(1.5) translate(0 -270)">{"".join(out)}</g>'


RINK_LOOK = HOCKEY_LOOK
save("spr_xmas_hockey_0", 1440, 810, hockey())
save("spr_xmas_hockeyrail_0", 1440, 405, hockeyrail())
RINK_LOOK = RINK_LOOKS[0]


# The fur of a Bumble and its relatives: one round shape with a jagged edge...
def tuft(cx, cy, rx, ry, n, out, seed, fill="#f8fcff", edge=INK, w=4):
    r2 = random.Random(seed); d = []
    for i in range(n):
        a0, a1 = 2 * math.pi * i / n, 2 * math.pi * (i + 0.62) / n
        k = 1 + out * r2.uniform(0.7, 1.3)
        d.append(f'{"L" if d else "M"}{cx + rx * math.cos(a0):.1f} {cy + ry * math.sin(a0):.1f} Q{cx + rx * 1.05 * math.cos((a0 + a1) / 2):.1f} {cy + ry * 1.05 * math.sin((a0 + a1) / 2):.1f} {cx + rx * k * math.cos(a1):.1f} {cy + ry * k * math.sin(a1):.1f}')
    return f'<path d="{" ".join(d)} Z" fill="{fill}" stroke="{edge}" stroke-width="{w}" stroke-linejoin="round"/>'


# ... a Bumble's arm, and a foot.
def fur_arm(x1, y1, xm, ym, x2, y2):
    d = f"M{x1} {y1} Q{xm} {ym} {x2} {y2}"
    return (f'<path d="{d}" stroke="{INK}" stroke-width="35" fill="none" stroke-linecap="round"/><path d="{d}" stroke="#eef6ff" stroke-width="27" fill="none" stroke-linecap="round"/><path d="{d}" stroke="#c4dcf6" stroke-width="27" fill="none" stroke-dasharray="3 9" opacity="0.7"/>'
            + tuft(x2, y2, 14, 14, 9, 0.34, int(x2)) + f'<ellipse cx="{x2}" cy="{y2}" rx="7" ry="6.4" fill="#8ab4e0"/>')


def fur_foot(x, y, r=0, k=1):
    return f'<g transform="translate({x} {y}) rotate({r}){f" scale({k})" if k != 1 else ""}"><ellipse rx="22" ry="11.4" fill="#e08a70" stroke="{INK}" stroke-width="4"/><circle cx="12" cy="-4" r="4.4" fill="#f4b49c"/><circle cx="2" cy="-6" r="4.4" fill="#f4b49c"/><circle cx="-8" cy="-5" r="4" fill="#f4b49c"/></g>'


# Krampus, the goalkeepers, 330 x 330, facing right, the foot's middle at (140, 318): distant relatives of the Bumbles, tall, old and grumpy,
# with small horns, a grey beard, a bell, a stick and goalkeeper's gloves. 0 to 2 with belt and gloves in Peto's green, 3 to 5 in Sockee's
# orange: on guard, casting (the bell up high), saving (the stick low along the ice).
def krampus(f):
    pose, (fur, shade, line, belt) = f % 3, ("#f6eedf", "#eadfca", "#cdb994", ("#46b43c", "#e8762a", ARI["skin"])[f // 3])
    deep = ("#1e7a2c", "#a8480e", ARI["dark"])[f // 3]

    # An arm with a goalkeeper's glove: the blocker (a thick pad on the back of the hand), or the mitt, with its palm to us.
    def arm(x1, y1, xm, ym, x2, y2, mitt=False, turn=None):
        d = f"M{x1} {y1} Q{xm} {ym} {x2} {y2}"
        r = math.degrees(math.atan2(y2 - ym, x2 - xm)) if turn is None else turn
        o = f'<path d="{d}" stroke="{INK}" stroke-width="42" fill="none" stroke-linecap="round"/><path d="{d}" stroke="{shade}" stroke-width="34" fill="none" stroke-linecap="round"/><path d="{d}" stroke="{line}" stroke-width="34" fill="none" stroke-dasharray="3 9" opacity="0.7"/>'
        o += f'<g transform="translate({x2} {y2}) rotate({r:.0f})" stroke="{INK}" stroke-width="4.6" stroke-linejoin="round" stroke-linecap="round">'
        if mitt:
            o += f'<path d="M-6 -20 Q-4 -40 14 -38 Q24 -36 22 -22 Q44 -28 50 -8 Q54 12 38 24 Q20 34 0 26 Q-14 18 -14 0 Q-14 -12 -6 -20 Z" fill="{belt}"/><path d="M6 -14 Q22 -20 33 -9 Q39 4 28 14 Q14 20 4 12 Q-3 0 6 -14 Z" fill="#fff" stroke-width="3.4"/><path d="M9 -6 H27 M8 5 H27" stroke="{belt}" stroke-width="4.4"/>'
        else:
            o += f'<path d="M22 -14 Q40 -16 40 -4 Q44 4 38 10 Q34 20 20 18 Z" fill="{deep}"/><rect x="-14" y="-25" width="42" height="50" rx="9" fill="{belt}"/><rect x="-6" y="-16" width="26" height="32" rx="5" fill="#fff" stroke-width="3.4"/><path d="M-1 -5 H15 M-1 5 H15" stroke="{belt}" stroke-width="4.4"/>'
        return o + f'<rect x="-27" y="-22" width="17" height="44" rx="7" fill="#fff"/></g>'

    # His stick, all in one piece: from its end, round the heel, to the tip of the blade, with tape in the snake's colour at both ends.
    def stick(x1, y1, x2, y2, bx, by):
        h, b = math.hypot(x2 - x1, y2 - y1), math.hypot(bx - x2, by - y2)
        on = lambda u: f"{x2 + (x1 - x2) / h * u:.1f} {y2 + (y1 - y2) / h * u:.1f}"
        at = lambda u: f"{x2 + (bx - x2) / b * u:.1f} {y2 + (by - y2) / b * u:.1f}"
        whole, blade = f"M{x1} {y1} L{on(15)} Q{x2} {y2} {at(13)} L{bx} {by}", f"M{at(15)} L{bx} {by}"
        line = lambda d, c, w, cap="round", more="": f'<path d="{d}" stroke="{c}" stroke-width="{w}" fill="none" stroke-linecap="{cap}" stroke-linejoin="round" {more}/>'
        o = line(whole, INK, 23) + line(whole, "#e6ac62", 14) + line(f"M{on(h - 34)} L{on(20)}", "#c48a48", 3)
        o += line(blade, "#fff", 14) + line(blade, belt, 14, "butt", 'stroke-dasharray="7 7"')
        return o + line(f"M{x1} {y1} L{on(h - 26)}", belt, 14)

    bell = lambda x, y, k, r=0: f'<g transform="translate({x} {y}) rotate({r}) scale({k})"><circle cx="0" cy="20" r="6" fill="#8a5a24" stroke="{INK}" stroke-width="3.4"/><path d="M-17 18 Q-13 -6 -8 -12 H8 Q13 -6 17 18 Z" fill="#ffc832" stroke="{INK}" stroke-width="4.4" stroke-linejoin="round"/><path d="M-8 10 Q-6 -1 -4 -6" stroke="#fff2b0" stroke-width="4" fill="none" stroke-linecap="round"/></g>'
    s = (fur_foot(100, 306, 0, 1.3) + fur_foot(178, 306, 0, 1.3)) if pose < 2 else (fur_foot(84, 304, 10, 1.3) + fur_foot(190, 306, 0, 1.3))
    # The horns, behind the head.
    for k in (-1, 1):
        s += f'<g transform="translate(140 0) scale({k} 1) translate(38 100) scale(0.6) translate(-36 -98)"><path d="M18 92 Q14 50 48 44 Q78 42 84 14 Q104 48 80 68 Q60 78 54 98 L50 116 L22 110 Z" fill="#8a6a78" stroke="{INK}" stroke-width="7.7" stroke-linejoin="round"/><path d="M24 68 Q40 66 53 82 M44 47 Q56 56 62 74 M68 41 Q80 48 88 58" stroke="{INK}" stroke-width="5.7" fill="none" stroke-linecap="round" opacity="0.55"/></g>'
    # The body and the head, one round shape as a Bumble's, with a few tufts of hair.
    s += tuft(140, 196, 80, 112, 40, 0.13, 11, fur)
    s += "".join(f'<path d="M{x} {y} q{dx} {dy} {dx * 0.2:.1f} {dy + 10}" stroke="{line}" stroke-width="4" fill="none" stroke-linecap="round"/>' for x, y, dx, dy in ((76, 196, 6, 10), (86, 216, 7, 8), (198, 200, 6, 10), (188, 220, 6, 8), (92, 276, 7, 8), (118, 284, 6, 7), (150, 282, 6, 8), (180, 272, 6, 9), (140, 268, 5, 6)))
    # The belt, with the bell on it.
    b = "M62 236 Q140 266 218 236"
    s += f'<path d="{b}" stroke="{INK}" stroke-width="25" fill="none"/><path d="{b}" stroke="{belt}" stroke-width="17" fill="none"/><path d="M56 226 L60 248 M224 226 L220 248" stroke="{INK}" stroke-width="4.6" stroke-linecap="round"/><rect x="124" y="237" width="32" height="28" rx="6" fill="#ffc832" stroke="{INK}" stroke-width="4.4"/><rect x="133" y="246" width="14" height="10" rx="2" fill="{belt}" stroke="{INK}" stroke-width="3"/>'
    if pose != 1: s += bell(190, 268, 0.86, -8)
    # The beard, the mouth, the eyes, the brows and the nose.
    s += f'<path d="M88 158 Q78 186 92 206 L99 196 Q104 216 118 226 L123 212 Q130 232 142 240 Q152 232 158 212 L164 226 Q178 214 182 196 L189 206 Q202 186 192 158 Q140 146 88 158 Z" fill="#b8bccc" stroke="{INK}" stroke-width="4.4" stroke-linejoin="round"/><path d="M106 188 q2 10 8 16 M140 204 q0 10 2 18 M174 188 q-2 10 -8 16" stroke="#8c90a6" stroke-width="4" fill="none" stroke-linecap="round"/>'
    top = {0: 176, 1: 192, 2: 184}[pose]
    s += f'<path d="M106 164 Q140 174 174 164 Q174 {top + 14} 140 {top + 14} Q106 {top + 14} 106 164 Z" fill="#6a1024" stroke="{INK}" stroke-width="4" stroke-linejoin="round"/>' + "".join(f'<path d="M{x} {y} h12 v11 q-6 4 -12 0 Z" fill="#fff" stroke="{INK}" stroke-width="2.6"/>' for x, y in ((114, 167), (154, 167)))
    s += f'<path d="M138 158 Q116 146 98 156 Q88 162 80 156 Q86 178 108 174 Q126 172 138 160 Q152 172 172 174 Q194 178 200 156 Q192 162 182 156 Q164 146 142 158 Z" fill="#d4d8e4" stroke="{INK}" stroke-width="4.2" stroke-linejoin="round"/>'
    for x, d in ((116, 3), (164, -1)):
        s += f'<circle cx="{x}" cy="122" r="18" fill="#fff" stroke="{INK}" stroke-width="4.2"/><circle cx="{x + d + 2}" cy="124" r="8" fill="#8a5a24"/><circle cx="{x + d + 2}" cy="124" r="4.4" fill="#111"/><circle cx="{x + d + 4}" cy="121" r="2.2" fill="#fff"/>'
    y = 6 if pose == 1 else 0
    brow = f"M92 {102 - y} Q110 {96 - y} 131 {116 - y} M188 {102 - y} Q170 {96 - y} 149 {116 - y}"
    s += f'<path d="{brow}" stroke="{INK}" stroke-width="16" fill="none" stroke-linecap="round"/><path d="{brow}" stroke="#d4d8e4" stroke-width="8.4" fill="none" stroke-linecap="round"/>'
    s += f'<path d="M134 130 Q130 146 126 150 Q124 162 140 162 Q156 162 154 150 Q150 146 147 130 Z" fill="#ff8a3a" stroke="{INK}" stroke-width="4" stroke-linejoin="round"/><ellipse cx="135" cy="150" rx="4" ry="3" fill="#ffd0a0"/>'
    s += f'<path d="M132 88 Q120 66 134 62 M142 88 Q144 60 158 62 M137 86 Q134 64 144 54" stroke="{INK}" stroke-width="11" fill="none" stroke-linecap="round"/><path d="M132 90 Q120 66 134 62 M142 90 Q144 60 158 62 M137 90 Q134 64 144 54" stroke="#d4d8e4" stroke-width="5.4" fill="none" stroke-linecap="round"/>'
    # The arms, one with the stick. (Saving: both hands on it, and it sweeps over the ice before him.)
    if pose < 2: s += stick(46, 128, 84, 304, 136, 310) + arm(78, 172, 22, 186, 66, 222, turn=62)
    if pose == 0: s += arm(208, 168, 250, 184, 242, 222, True)
    if pose == 1: s += bell(281, 48, 1.45, 194) + arm(206, 172, 264, 166, 272, 108, True)
    if pose == 2: s += stick(122, 200, 262, 298, 316, 300) + arm(72, 176, 66, 246, 158, 226) + arm(208, 176, 250, 204, 208, 257, turn=120)
    return s


for f in range(6): save(f"spr_xmas_krampus_{f}", 330, 330, krampus(f))
for f in range(3): save(f"spr_xmas_arikrampus_{f}", 330, 330, krampus(6 + f))       # (Ari's, in violet)


# A Bumble: a friendly baby yeti, 200 x 190, the foot's middle at (100, 182). 0 waits, 1 waves, 2 and 3 run with open arms, 4 hugs (it
# is drawn over the snake), 5 and 6 run with the arms up (the game puts the puck there).
def bumble(f):
    lean = 7 if f in (2, 3, 5, 6) else 0
    arm, foot = fur_arm, fur_foot
    s = {0: foot(70, 172) + foot(128, 172), 1: foot(70, 172) + foot(128, 172), 4: foot(66, 172) + foot(132, 172)}.get(f) or (foot(56, 160, 34) + foot(136, 174) if f in (2, 5) else foot(76, 174) + foot(150, 158, -30))
    if f in (0, 1): s += arm(38, 104, 14, 122, 20, 144)
    if f == 0: s += arm(162, 104, 186, 122, 180, 144)
    if f in (2, 3): s += arm(40, 96, 20, 92, 20, 72 if f == 2 else 84)
    if f in (5, 6): s += arm(44, 76, 28, 44, 48, 20)
    body = tuft(100, 100, 74, 74, 34, 0.17, 7) + "".join(f'<path d="M{x} {y} q{dx} {dy} {dx * 0.2:.1f} {dy + 9}" stroke="#bcd6f4" stroke-width="3.4" fill="none" stroke-linecap="round"/>' for x, y, dx, dy in ((48, 126, 6, 10), (64, 146, 7, 8), (90, 156, 6, 6), (116, 154, 6, 8), (140, 138, 6, 9), (152, 114, 6, 8), (40, 98, 4, 10), (80, 40, 6, 6), (126, 44, 5, 6)))
    body += f'<path d="M92 30 Q84 8 98 6 M104 30 Q106 8 120 10 M98 28 Q98 14 106 2" stroke="{INK}" stroke-width="9" fill="none" stroke-linecap="round"/><path d="M92 32 Q84 8 98 6 M104 32 Q106 8 120 10 M98 30 Q98 14 106 2" stroke="#f8fcff" stroke-width="4.6" fill="none" stroke-linecap="round"/>'
    if f == 4: body += f'<path d="M62 74 Q75 60 88 74 M108 74 Q121 60 134 74" stroke="{INK}" stroke-width="5" fill="none" stroke-linecap="round"/>'
    else:
        look = 4 if f in (2, 3, 5, 6) else 0
        body += "".join(f'<circle cx="{x}" cy="70" r="17" fill="#fff" stroke="{INK}" stroke-width="4"/><circle cx="{x + look + d}" cy="72" r="7.6" fill="#8a5a24"/><circle cx="{x + look + d}" cy="72" r="4.2" fill="#111"/><circle cx="{x + look + d + 2}" cy="69" r="2" fill="#fff"/>' for x, d in ((76, 3), (120, -3)))
    body += f'<path d="M58 {46 if f != 4 else 52} Q72 36 88 46 M108 46 Q124 36 138 {46 if f != 4 else 52}" stroke="#6a5a78" stroke-width="7" fill="none" stroke-linecap="round"/>'
    body += f'<path d="M54 98 Q98 108 144 98 Q142 148 99 150 Q56 148 54 98 Z" fill="#6a1024" stroke="{INK}" stroke-width="4" stroke-linejoin="round"/><path d="M72 138 Q98 116 126 138 Q114 148 99 148 Q84 148 72 138 Z" fill="#f0606a"/>' + "".join(f'<path d="M{x} {y} h13 v12 q-6.5 4 -13 0 Z" fill="#fff" stroke="{INK}" stroke-width="2.4"/>' for x, y in ((62, 101), (78, 103), (108, 103), (124, 101)))
    body += f'<ellipse cx="98" cy="90" rx="13" ry="9.6" fill="#ff8a3a" stroke="{INK}" stroke-width="3.4"/><ellipse cx="94" cy="87" rx="4" ry="2.6" fill="#ffd0a0"/><circle cx="50" cy="94" r="8" fill="#ffb0c4" opacity="0.75"/><circle cx="148" cy="94" r="8" fill="#ffb0c4" opacity="0.75"/>'
    s += body
    if f == 1: s += arm(160, 96, 190, 74, 180, 36)
    if f in (2, 3): s += arm(156, 104, 170, 106, 172, 82 if f == 2 else 98)
    if f in (5, 6): s += arm(154, 76, 172, 44, 152, 20)
    if f == 4: s += arm(34, 114, 30, 160, 82, 156) + arm(166, 114, 170, 160, 118, 156)
    return f'<g transform="rotate({lean} 100 170) translate(6 4) scale(0.94)">{s}</g>'


for f in range(7): save(f"spr_xmas_bumble_{f}", 200, 190, bumble(f))


# The referee, 52 x 56, the foot's middle at (26, 54): 0 and 1 walks, 2 the wings up.
def referee(f):
    up = f == 2
    wings = "M9 24 L1 9 M31 24 L39 9" if up else "M8.6 24 L4 33 M31.4 24 L36 33"
    feet = {0: ((13, 46), (27, 44)), 1: ((13, 44), (27, 46)), 2: ((13, 46), (27, 46))}[f]
    s = "".join(f'<path d="M{x - 6} {y} Q{x} {y - 6} {x + 6} {y} Z" fill="#f0962a" stroke="{INK}" stroke-width="1.6" stroke-linejoin="round"/>' for x, y in feet)
    s += f'<path d="{wings}" stroke="{INK}" stroke-width="8" stroke-linecap="round"/><path d="{wings}" stroke="#fff" stroke-width="5.2" stroke-linecap="round"/><path d="{wings}" stroke="#16162a" stroke-width="5.2" stroke-dasharray="3 3"/>'
    s += f'<clipPath id="ref{f}"><path d="M7 43 Q5 5 20 4 Q35 5 33 43 Z"/></clipPath><path d="M7 43 Q5 5 20 4 Q35 5 33 43 Z" fill="#26304e" stroke="{INK}" stroke-width="2"/><g clip-path="url(#ref{f})"><rect x="4" y="23" width="32" height="22" fill="#fff"/>' + "".join(f'<rect x="{x}" y="23" width="3" height="22" fill="#16162a"/>' for x in (7, 13, 18.5, 24, 30)) + '</g>'
    s += '<path d="M20 17 Q18 8 13.4 9 Q9.4 11 11 17 Q14 21.4 20 21 Q26 21.4 29 17 Q30.6 11 26.6 9 Q22 8 20 17 Z" fill="#fff"/><circle cx="15.4" cy="13.6" r="1.8" fill="#111"/><circle cx="24.6" cy="13.6" r="1.8" fill="#111"/>'
    s += f'<path d="M15.5 17.6 H24.5 L20 {24 if up else 22.4} Z" fill="#f0962a" stroke="{INK}" stroke-width="1.2" stroke-linejoin="round"/><path d="M12 24 Q20 34 28 24" stroke="#e2283c" stroke-width="1.6" fill="none"/><circle cx="20" cy="30" r="3.4" fill="url(#gold)" stroke="{INK}" stroke-width="1.3"/><path d="M8.6 9.6 Q9 0 20 0 Q31 0 31.4 9.6 Z" fill="#16162a" stroke="{INK}" stroke-width="1.6"/><path d="M8 9 H36" stroke="{INK}" stroke-width="4" stroke-linecap="round"/><path d="M12 5 H28" stroke="#fff" stroke-width="2"/>'
    return f'<g transform="translate(6 7)">{s}</g>'


for f in range(3): save(f"spr_xmas_referee_{f}", 52, 56, referee(f))


# A helmet, drawn over a snake's head at half this size: the head's middle is at (52, 52). 0 Peto's, 1 Sockee's,
# in the colours of their goalkeepers' gloves.
def helmet(f):
    c, dark = (("#46b43c", "#1e7a2c"), ("#e8762a", "#a8480e"), ("#3a3350", ARI["skin"]))[f]
    shell = "M12 58 Q4 14 48 10 Q82 10 86 36 L62 36 Q48 34 44 48 L42 70 Q24 74 12 58 Z"
    stripes = f'<path d="M17 72 Q8 22 48 20 Q74 20 84 40" stroke="#fff" stroke-width="17" fill="none"/><path d="M21 72 Q14 27 48 24 Q70 24 80 42 M13 72 Q3 17 48 15.4 Q78 16 88 38" stroke="{c}" stroke-width="3.6" fill="none"/>'
    stripes = f'<clipPath id="shell{f}"><path d="{shell}"/></clipPath><g clip-path="url(#shell{f})">{stripes}</g>'
    return f"""<path d="{shell}" fill="{c}"/>{stripes}<path d="{shell}" fill="none" stroke="{INK}" stroke-width="4" stroke-linejoin="round"/><circle cx="30" cy="50" r="7" fill="{dark}" stroke="{INK}" stroke-width="2.6"/><circle cx="30" cy="50" r="2.4" fill="#ffd84a"/>
    <path d="M84 37 Q98 50 94 68 Q90 82 72 86 M42 70 Q54 84 72 86 M70 38 L74 85 M88 56 Q70 64 44 60 M92 72 Q72 78 52 78" stroke="{INK}" stroke-width="5" fill="none" stroke-linecap="round"/><path d="M84 37 Q98 50 94 68 Q90 82 72 86 M42 70 Q54 84 72 86 M70 38 L74 85 M88 56 Q70 64 44 60 M92 72 Q72 78 52 78" stroke="#e8eefc" stroke-width="2.2" fill="none" stroke-linecap="round"/>
    <circle cx="46" cy="9" r="7.6" fill="#fff" stroke="{INK}" stroke-width="3"/><circle cx="44" cy="7" r="2.6" fill="#dbe8fa"/>"""


for f in range(2): save(f"spr_xmas_helmet_{f}", 104, 96, helmet(f))
save("spr_xmas_arihelmet_0", 104, 96, helmet(2))


# A hockey stick that is a candy cane, along the picture: the snake holds it at (34, 36), its heel is at (128, 36). 0 red, 1 green.
def hockeystick(f):
    c, d = ("#e2283c", "#2aa552", ARI["spot"])[f], "M8 36 H122 Q134 36 141 27 L152 13"
    return f'<path d="{d}" stroke="{INK}" stroke-width="14" fill="none" stroke-linecap="round" stroke-linejoin="round"/><path d="{d}" stroke="#fff" stroke-width="9" fill="none" stroke-linecap="round" stroke-linejoin="round"/><path d="{d}" stroke="{c}" stroke-width="9" fill="none" stroke-dasharray="8 8"/><path d="M8 33.6 H122" stroke="#fff" stroke-width="2" opacity="0.7" fill="none"/>'


for f in range(2): save(f"spr_xmas_hockeystick_{f}", 164, 48, hockeystick(f))
save("spr_xmas_aristick_0", 164, 48, hockeystick(2))


# The puck, 84 x 66, its middle at (42, 34): a candy-cane snake, curled up and hard as a peppermint. 8 pictures of its turning.
def hisspuck(f):
    pts = []
    for i in range(0, 61):
        q = i / 60; g, r = q * 2 * math.pi * 1.85, 5 + 21 * q
        pts.append((r * math.cos(g), r * math.sin(g)))
    d = "M" + " L".join("%.1f %.1f" % p for p in pts)
    (hx, hy), (px, py) = pts[-1], pts[-4]
    ang = math.degrees(math.atan2(hy - py, hx - px))
    top = f'<circle r="29" fill="#8a0c24"/><path d="{d}" stroke="{INK}" stroke-width="13.4" fill="none" stroke-linecap="round"/><path d="{d}" stroke="#fff" stroke-width="9.6" fill="none" stroke-linecap="round"/><path d="{d}" stroke="#e2283c" stroke-width="9.6" fill="none" stroke-dasharray="7 7"/>'
    top += f'<g transform="translate({hx:.1f} {hy:.1f}) rotate({ang:.0f})"><path d="M12 0 H19 M19 0 L23 -3 M19 0 L23 3" stroke="#ff5a8a" stroke-width="2.4" fill="none" stroke-linecap="round"/><ellipse cx="4" rx="11" ry="9" fill="#e2283c" stroke="{INK}" stroke-width="2.4"/><circle cx="7" cy="-4.4" r="3.6" fill="#fff" stroke="{INK}" stroke-width="1.2"/><circle cx="7" cy="4.4" r="3.6" fill="#fff" stroke="{INK}" stroke-width="1.2"/><circle cx="8.4" cy="-4.4" r="1.7" fill="#111"/><circle cx="8.4" cy="4.4" r="1.7" fill="#111"/></g>'
    g = lambda y, t: f'<g transform="translate(42 {y}) scale(1 0.66) rotate({f * 45})">{t}</g>'
    side = f'<circle r="29" fill="{INK}" stroke="{INK}" stroke-width="5"/><path d="{d}" stroke="{INK}" stroke-width="15" fill="none" stroke-linecap="round"/>'
    return "".join(g(y, side) for y in (42, 38, 34)) + "".join(g(y, f'<circle r="28" fill="#b8142c"/><path d="{d}" stroke="#b8142c" stroke-width="10" fill="none" stroke-linecap="round"/>') for y in (40, 37)) + g(32, top)


for f in range(8): save(f"spr_xmas_hisspuck_{f}", 84, 68, hisspuck(f))

# What a snake is frozen in, 120 x 96, the foot's middle at (60, 90).
save("spr_xmas_iceblock_0", 120, 96, f"""<path d="M10 78 L16 22 L42 8 L84 6 L108 24 L112 76 L88 90 H34 Z" fill="#9adcff" opacity="0.5"/><path d="M10 78 L16 22 L42 8 L84 6 L108 24 L112 76 L88 90 H34 Z" fill="none" stroke="#3a86c8" stroke-width="4" stroke-linejoin="round"/><path d="M16 22 L44 32 L36 88 M44 32 L82 30 L108 24 M82 30 L90 88" stroke="#e8faff" stroke-width="3" fill="none" stroke-linejoin="round" opacity="0.9"/><path d="M52 42 L70 74 M62 40 L74 60 M22 36 L20 60" stroke="#fff" stroke-width="5" stroke-linecap="round" opacity="0.9"/>""")


# The controller on the HOW TO PLAY pages, 236 x 176. 0: all of it, nothing lit. The others are single buttons in their places, which the game
# lays over it (see draw_pad in scr_xmas_howto): 1 and 2 have A, Y, LT, RT and the cross, 3 and 4 have X, B, LB, RB and the left stick's cap,
# so that none touches another one. 1 and 3 are in their colours, 2 and 4 pressed.
def pad(f):
    body = "M58 37 Q118 30 178 37 Q204 41 212 67 L228 130 Q234 166 208 166 Q194 164 180 142 Q172 130 158 130 L78 130 Q64 130 56 142 Q42 164 28 166 Q2 166 8 130 L24 67 Q32 41 58 37 Z"
    look = 0 if f == 0 else 2 - f % 2
    cap = lambda x, y, r, lit: f'<circle cx="{x}" cy="{y}" r="{r}" fill="{"#ffd23c" if lit else "#4a5488"}" stroke="{INK}" stroke-width="3"/><circle cx="{x}" cy="{y}" r="{r - 4.6}" fill="{"#ffe88c" if lit else "#626ea8"}"/><path d="M{x - r * 0.45} {y - r * 0.4} Q{x} {y - r * 0.75} {x + r * 0.45} {y - r * 0.4}" stroke="#fff" stroke-width="2.4" stroke-linecap="round" fill="none" opacity="0.7"/>'
    word = lambda x, y, t, size, col: f'<text x="{x}" y="{y}" font-family="Comic Sans MS" font-weight="bold" font-size="{size}" text-anchor="middle" fill="{col}">{t}</text>'
    one, two, out = f in (0, 1, 2), f in (0, 3, 4), ""
    if one:
        c, e, w = (("#8a94c0", "#c8d0ee", "#dfe5fa"), ("#ff9a3c", "#ffd8a8", "#fff"), ("#ffe05a", "#fff", "#7a3a00"))[look]
        for x, t in ((50, "LT"), (186, "RT")): out += f'<path d="M{x - 23} 20 Q{x - 23} 2 {x} 2 Q{x + 23} 2 {x + 23} 20 Z" fill="{c}" stroke="{INK}" stroke-width="3" stroke-linejoin="round"/><path d="M{x - 18} 15 Q{x - 17} 6 {x - 9} 5.6" stroke="{e}" stroke-width="2.4" fill="none" stroke-linecap="round"/>' + word(x, 15.6, t, 12, w)
    if two:
        c, w = (("#aab2d8", "#eef1fd"), ("#ff9a3c", "#fff"), ("#ffe05a", "#7a3a00"))[look]
        for x, t in ((52, "LB"), (184, "RB")): out += f'<rect x="{x - 29}" y="18" width="58" height="22" rx="7" fill="{c}" stroke="{INK}" stroke-width="3"/>' + word(x, 31, t, 12, w)
    if f == 0:
        # The body: snow white, shaded along its lower edge.
        out += f'<path d="{body}" fill="#dfe6fa" stroke="{INK}" stroke-width="4" stroke-linejoin="round"/><path d="M60 42 Q118 36 176 42 Q198 45 206 66" stroke="#fff" stroke-width="5" fill="none" stroke-linecap="round"/><path d="M12 134 Q8 160 28 161 Q40 159 53 139 Q62 125.4 78 125.4 H158 Q174 125.4 183 139 Q196 159 208 161 Q228 160 224 134" stroke="#aab6e2" stroke-width="5" fill="none" stroke-linecap="round"/>'
        out += f'<circle cx="118" cy="58" r="10.6" fill="#e2283c" stroke="{INK}" stroke-width="2.6"/>' + star(118, 58.6, 7, sw=1)
        out += "".join(f'<rect x="{x - 6}" y="77" width="12" height="7" rx="3.5" fill="#8a94c0" stroke="{INK}" stroke-width="2"/>' for x in (104, 132))
        out += f'<circle cx="62" cy="71" r="20" fill="#aab6e2" stroke="{INK}" stroke-width="3"/><circle cx="62" cy="71" r="15" fill="#2c3260"/>'
        out += f'<circle cx="148" cy="106" r="18" fill="#aab6e2" stroke="{INK}" stroke-width="3"/>' + cap(148, 106, 12.6, False)
    else:
        # (The body hides the lower edge of LB and RB.)
        out = f'<mask id="padm{f}"><rect width="236" height="176" fill="#fff"/><path d="{body}" fill="#000" stroke="#000" stroke-width="4"/></mask><g mask="url(#padm{f})">{out}</g>'
    if one: out += f'<path d="M82 88 H94 V100 H106 V112 H94 V124 H82 V112 H70 V100 H82 Z" fill="{("#626ea8", "#ff9a3c", "#ffe05a")[look]}" stroke="{INK}" stroke-width="3" stroke-linejoin="round"/><path d="M88 91 l3.6 5 h-7.2 Z M88 121 l3.6 -5 h-7.2 Z M73 106 l5 -3.6 v7.2 Z M103 106 l-5 -3.6 v7.2 Z" fill="{INK}" opacity="0.55"/>'
    if f > 2: out += cap(62, 71, 14, f == 4)
    for x, y, t, c, there in ((176, 88, "A", "#46c04a", one), (193, 71, "B", "#ee4048", two), (159, 71, "X", "#3c8cf0", two), (176, 54, "Y", "#ffc828", one)):
        if not there: continue
        if look == 2: out += f'<circle cx="{x}" cy="{y}" r="13" fill="#ffd23c" stroke="{INK}" stroke-width="1.6"/>'
        out += f'<circle cx="{x}" cy="{y}" r="9.4" fill="{c if look else "#a2acd4"}" stroke="{"#fff" if look == 2 else INK}" stroke-width="2.4"/><path d="M{x - 5} {y - 4.6} Q{x} {y - 8} {x + 5} {y - 4.6}" stroke="#fff" stroke-width="1.6" fill="none" stroke-linecap="round" opacity="0.6"/>' + word(x, y + 4.8, t, 13, "#fff" if look else "#e6eafa")
    return out


for f in range(5): save(f"spr_xmas_pad_{f}", 236, 176, pad(f))


# ---------- The third level: a track that is no oval, seen from twice as far away and higher ----------
# Its line is the one of xmas_skate_track_line and xmas_skate_track_short in scr_xmas_skate_track, and track_at is at() there:
# change both together. Three pictures: all that lies flat, and what is behind it (spr_xmas_track, twice the size of the screen's
# 960 x 540); what stands there, cut into parts, so that the snakes can be before one and behind the next (spr_xmas_trackparts:
# track_parts.gml, which lands beside the pictures, says where each of them is: it's the script scr_xmas_skate_parts); and the
# snowman's parts (spr_xmas_giant).
TRACK_SIZE, TRACK_TOUCH = 1.2, 32
TRACK_BOARD = 8
SHORT_WIDE, SHORT_SNOW = 1.5, 14
DECK = (26.92, 30.1, 43.76, 48.39)       # the bridge, in control points of the line: it begins, is all glass, until here, and ends
GRID = (-110, -50)               # the lines of the start, the inner lane's first


def track_at(x, y, z=0):
    s = 2000 / (2262 - y / TRACK_SIZE)
    return 480 + x / TRACK_SIZE * s, -1242 + (1730 - z / TRACK_SIZE) * s, s / TRACK_SIZE


def spline(t): return ((1 - t) ** 3 / 6, (3 * t ** 3 - 6 * t * t + 4) / 6, (-3 * t ** 3 + 3 * t * t + 3 * t + 1) / 6, t ** 3 / 6)


def track_line():                               # [{x, y, w, snow (outside), snow_in, z, tilt, deck (on the bridge), glass (how clear the ice is, 0 to 1), ang}], as in the game
    # (The middle line's control points: [x, y, w, snow, snow_in, z, tilt]. The bridge was drawn on the screen first, as a smooth ribbon
    # that is as wide everywhere, and this is the track that looks like it.)
    by = [[-266.8, 285.8, 100, 17, 10, 0, 0], [-216.8, 271.3, 100, 11, 9, 0, 0], [-169.3, 243.7, 100, 7, 7, 0, 0], [-147, 194.5, 100, 7, 7, 0, 0], [-129.6, 145.3, 100, 7, 7, 0, 0], [-111.9, 95.5, 100, 7, 7, 0, 0],
          [-88.3, 48.3, 100, 7, 7, 0, 0], [-54.2, 7.6, 100, 7, 7, 0, 0], [-9.7, -22, 100, 7, 7, 0, 0], [43.3, -31.9, 100, 7, 7, 0, 0], [95.5, -18.6, 100, 7, 7, 0, 0], [139, 12.2, 100, 7, 7, 0, 0],
          [169.2, 56.3, 100, 7, 7, 0, 0], [187.9, 105.5, 100, 7, 7, 0, 0], [200.7, 157, 100, 7, 7, 0, 0], [220.9, 205.2, 100, 9, 7, 0, 0], [245.2, 253, 100, 21, 10, 0, 0], [289, 284.6, 100, 27, 9, 0, 0],
          [339.8, 299.9, 100, 32, 9, 0, 0], [393.4, 299.8, 100, 35, 10, 0, 0.001], [442.5, 278.4, 100, 35, 10, 0, -0.001], [482.7, 243.5, 100, 31, 9, 0, 0.002], [510.1, 197.8, 99.9, 21, 6, 0, -0.005], [522.1, 146, 99.1, 14, 5, 1.1, 0.018],
          [520.6, 92.8, 97.2, 6, 4, 2.8, 0.051], [503.7, 42.6, 93.6, 3, 2, 3.7, 0.071], [494.8, -9.7, 89.9, 1, 1, 4.1, 0.081], [506, -62.2, 90.2, 0, 0, 6.6, 0.131], [527.2, -110.1, 89.2, 0, 0, 15.6, 0.205], [550.6, -157.8, 86.2, 0, 0, 31.3, 0.284],
          [554.2, -211.9, 82.5, 0, 0, 53.1, 0.374], [529.3, -260.3, 80.1, 0, 0, 69.6, 0.431], [490.9, -296.6, 80, 0, 0, 78.8, 0.453], [444.3, -322.2, 80, 0, 0, 83.7, 0.456], [394.3, -338.9, 80, 0, 0, 86.1, 0.452], [342.1, -347.2, 80, 0, 0, 86.7, 0.444],
          [289.3, -347.3, 80, 0, 0, 85.1, 0.433], [237, -340.7, 80, 0, 0, 81.4, 0.419], [185.6, -329.1, 80, 0, 0, 75.3, 0.404], [134.9, -314.9, 80, 0, 0, 67.2, 0.39], [84.6, -299.2, 80, 0, 0, 57.7, 0.379], [34.5, -283, 80, 0, 0, 47.4, 0.372],
          [-16.1, -268.5, 80, 0, 0, 37.8, 0.365], [-67.5, -256.7, 80.1, 0, 0, 29.7, 0.349], [-119.5, -248.5, 82.4, 0, 0, 23, 0.317], [-172, -244, 86, 0, 0, 17.6, 0.27], [-224.6, -242, 90.3, 0, 0, 13.2, 0.217], [-277.3, -240.5, 94.5, 2, 2, 10.1, 0.172],
          [-329.8, -236.4, 98, 5, 4, 8.2, 0.142], [-381.7, -226.3, 100.1, 8, 6, 7.5, 0.13], [-430.8, -206.5, 100, 12, 9, 7.6, 0.131], [-474, -175.6, 100, 16, 13, 7.3, 0.128], [-508.9, -136, 100, 20, 15, 7.2, 0.124], [-533.6, -88.7, 100, 23, 18, 6.7, 0.112],
          [-544.9, -37.3, 100, 25, 19, 6.9, 0.115], [-557.2, 14.2, 100, 26, 20, 4.1, 0.077], [-561.1, 66.7, 100, 25, 19, 0, -0.024], [-547.4, 118.5, 100, 24, 16, 0.6, 0.011], [-531.6, 168.4, 100, 26, 14, 0, -0.006], [-503.8, 213.8, 100, 31, 15, 0, 0.003],
          [-469.7, 254.1, 100, 34, 17, 0, -0.002], [-423.8, 282, 100, 34, 17, 0, 0.001], [-371.9, 293.2, 100, 30, 15, 0, 0], [-319.2, 294.6, 100, 24, 12, 0, 0],]
    n = len(by)
    def soft(a, b, x): t = min(1, max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t)
    pts = [[sum(b * by[(i + j - 1) % n][v] for j, b in enumerate(spline(k / 20))) for v in range(7)] + [i + k / 20] for i in range(n) for k in range(20)]
    m = len(pts)
    ds = [math.dist(pts[i][:2], pts[(i + 1) % m][:2]) for i in range(m)]
    c = int(sum(ds) / 10 + 0.5); step = sum(ds) / c
    out, done = [], 0
    for i in range(m):
        while len(out) < c and len(out) * step < done + ds[i]:
            t = (len(out) * step - done) / ds[i]; out.append([a + (b - a) * t for a, b in zip(pts[i][:7], pts[(i + 1) % m])] + [pts[i][7]])
        done += ds[i]
    at = []
    for i, q in enumerate(out):
        a, b = out[i - 1], out[(i + 1) % c]
        at.append(dict(x=q[0], y=q[1], w=q[2], snow=q[3] if q[3] >= 1 else 0, snow_in=q[4] if q[4] >= 1 else 0, z=q[5] if q[5] >= 0.5 else 0, tilt=q[6], deck=DECK[0] < q[7] < DECK[3], glass=soft(DECK[0], DECK[1], q[7]) * (1 - soft(DECK[2], DECK[3], q[7])), ang=math.atan2(b[1] - a[1], b[0] - a[0])))
    for i in range(c):
        d = (at[(i + 1) % c]["ang"] - at[i - 1]["ang"] + math.pi) % (2 * math.pi) - math.pi
        at[i]["bend"] = d / (2 * step)
    return at, step


def short_line():
    by = [[-345, 316], [-285, 317], [-225, 309], [-166, 296], [-104, 282], [-41, 272], [23, 269], [86, 272], [149, 281], [211, 295], [270, 310], [330, 318], [390, 318]]
    pts = [[sum(b * by[i + j][v] for j, b in enumerate(spline(k / 20))) for v in range(2)] for i in range(len(by) - 3) for k in range(20)]
    out, done = [], 0
    for a, b in zip(pts, pts[1:]):
        d = math.dist(a, b)
        while len(out) * 5 < done + d:
            t = (len(out) * 5 - done) / d; out.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, math.atan2(b[1] - a[1], b[0] - a[0])))
        done += d
    return out


LINE, LINE_STEP = track_line()
SHORT = short_line()


def track_edge(i, side, z=None):                # the place beside no. i of the line, more than 0: outwards: (x, y, z)
    q = LINE[i % len(LINE)]
    if side * q["bend"] > 0.9: side = 0.9 / q["bend"]
    return q["x"] - math.sin(q["ang"]) * side, q["y"] + math.cos(q["ang"]) * side, max(0, q["z"] + q["tilt"] * side) if z is None else z


def off_track(x, y):                            # how far beyond the outer red line (x, y) is, and beside which no.
    i = min(range(len(LINE)), key=lambda i: (LINE[i]["x"] - x) ** 2 + (LINE[i]["y"] - y) ** 2); q = LINE[i]
    return (y - q["y"]) * math.cos(q["ang"]) - (x - q["x"]) * math.sin(q["ang"]) - q["w"] / 2, i


SHORT_OUT = [i for i, q in enumerate(SHORT) if off_track(q[0], q[1])[0] > 0]
SHORT_1, SHORT_2 = SHORT_OUT[0], SHORT_OUT[-1]


def short_edge(i, side): x, y, g = SHORT[i]; return x - math.sin(g) * side, y + math.cos(g) * side


def by_short(x, y, wide):                       # True where the closed way goes through the edge of the track
    i = min(range(len(SHORT)), key=lambda i: (SHORT[i][0] - x) ** 2 + (SHORT[i][1] - y) ** 2); q = SHORT[i]
    along = (x - q[0]) * math.cos(q[2]) + (y - q[1]) * math.sin(q[2])
    return abs(along) < 2.6 and abs((y - q[1]) * math.cos(q[2]) - (x - q[0]) * math.sin(q[2])) < SHORT_WIDE * TRACK_TOUCH / 2 + wide


def snow(i, side): return LINE[i % len(LINE)]["snow" if side > 0 else "snow_in"]
def wall(i, k): q = LINE[i % len(LINE)]; return track_edge(i, (k * 2 - 1) * (q["w"] / 2 + snow(i, k * 2 - 1) + TRACK_BOARD))
def red(i, k): return track_edge(i, (k * 2 - 1) * LINE[i % len(LINE)]["w"] / 2)


WALLS = [[wall(i, k) for i in range(len(LINE))] for k in (0, 1)]
REDS = [[red(i, k) for i in range(len(LINE))] for k in (0, 1)]
WALL_GAP = [False] * len(LINE)
for i in range(len(LINE)):
    if 4 <= i <= 105: WALL_GAP[i] = by_short(*WALLS[1][i][:2], SHORT_SNOW)
UP = [i for i, q in enumerate(LINE) if q["deck"]]


def flat_path(pts, close=True): return "M" + " L".join("%.2f %.2f" % track_at(*p)[:2] for p in pts) + (" Z" if close else "")


def bank(pts, r, seed, top="#eef2ff", under="#8e9cdc"):        # a bank of snow along places on the ground (x, y, z, how much)
    rnd = random.Random(seed)
    cs = [(x + rnd.uniform(-1.5, 1.5), y + rnd.uniform(-0.8, 0.8), r * s * m * rnd.uniform(0.75, 1.25)) for (x, y, s), m in ((track_at(*p[:3]), p[3] if len(p) > 3 else 1) for p in pts)]
    return ("".join(f'<ellipse cx="{x:.1f}" cy="{y + 1.8:.1f}" rx="{q * 1.14:.1f}" ry="{q * 0.68:.1f}" fill="{under}"/>' for x, y, q in cs)
            + "".join(f'<ellipse cx="{x:.1f}" cy="{y - q * 0.16:.1f}" rx="{q:.1f}" ry="{q * 0.56:.1f}" fill="{top}"/>' for x, y, q in cs))


TRACK_STAND = (404, 786, 199, 3)                # the stand under the raised part: from x to x, the foot's y, rows (18 apart)
FAIR_WALLS = ["#6a5aa8", "#3f7f94", "#8a5aa0", "#4a78a8", "#4f8f7c", "#a8587c"]


GLASS, GLASS_PART = 0.62, []                   # how much of the bridge's ice is there; and what track() draws for it


def track():
    rnd = random.Random(12)
    n = len(LINE)
    out = ["""<linearGradient id="tnight" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0a0f3c"/><stop offset="0.6" stop-color="#2a3488"/><stop offset="1" stop-color="#6a5cc0"/></linearGradient>
    <linearGradient id="tground" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8f9ae0"/><stop offset="0.2" stop-color="#a9b5ee"/><stop offset="0.6" stop-color="#bcc8f7"/><stop offset="1" stop-color="#a4b1ee"/></linearGradient>
    <linearGradient id="tice" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5c6cd0"/><stop offset="0.25" stop-color="#4a78d4"/><stop offset="0.6" stop-color="#3f86dc"/><stop offset="1" stop-color="#5aa4ee"/></linearGradient>
    <linearGradient id="aurora4" x1="0" y1="1" x2="0" y2="0"><stop offset="0" stop-color="#58ffc0" stop-opacity="0.45"/><stop offset="0.5" stop-color="#48b0ff" stop-opacity="0.2"/><stop offset="1" stop-color="#a060ff" stop-opacity="0"/></linearGradient>
    <radialGradient id="warm"><stop offset="0" stop-color="#ffcf70" stop-opacity="0.75"/><stop offset="0.5" stop-color="#ffb050" stop-opacity="0.28"/><stop offset="1" stop-color="#ffa040" stop-opacity="0"/></radialGradient>
    <filter id="soft" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="11"/></filter><filter id="soft2" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="2.6"/></filter>"""]
    a = out.append
    # The sky, and the town in a row, with its clock tower.
    a('<rect x="-20" y="-20" width="1000" height="150" fill="url(#tnight)"/>')
    for k in range(90): a(f'<circle cx="{rnd.uniform(0, 960):.0f}" cy="{rnd.uniform(0, 74):.0f}" r="{rnd.choice([0.5, 0.7, 1])}" fill="#fff" opacity="{rnd.uniform(0.3, 0.95):.2f}"/>')
    a('<g filter="url(#soft2)"><path d="M130 52 Q300 26 420 46 T660 40 Q800 40 900 56 Q800 4 660 8 T420 8 Q260 8 130 52 Z" fill="url(#aurora4)"/></g>')
    a('<path d="M536 9 A12 12 0 1 0 548 25 A10.8 10.8 0 0 1 536 9 Z" fill="#fff2d8"/>')
    a('<path d="M-10 120 V84 Q90 66 200 82 T420 74 T640 78 T820 70 T970 80 V120 Z" fill="#2c2f7c"/><g transform="translate(0 111) scale(0.62) translate(0 -196)">')
    x = -8
    while x < 1552:
        w = rnd.randint(38, 52); a(gable(x + w / 2, w, rnd.randint(66, 96), FAIR_WALLS[rnd.randrange(6)], rnd.random())); x += w + 1
    a('<g transform="translate(222 0)"><path d="M426 196 V116 H512 V196 Z" fill="#6a5498"/><path d="M420 118 L432 98 H506 L518 118 Z" fill="#dfe8ff"/><path d="M452 118 V54 H486 V118 Z" fill="#7c64ac"/><path d="M470 54 H486 V118 H470 Z" fill="#140c3c" opacity="0.2"/><path d="M447 56 L469 24 L491 56 Z" fill="#3f8a7c"/><path d="M447 56 L469 24 L474 32 L456 56 Z" fill="#dfe8ff"/><circle cx="469" cy="72" r="11" fill="#fff2c0" stroke="#ffd84a" stroke-width="2.4"/><path d="M469 72 V64.6 M469 72 L474.6 75" stroke="#2a1a50" stroke-width="1.8" stroke-linecap="round"/>'
      + "".join(f'<rect x="{px}" y="{py}" width="7" height="11" fill="#ffd978"/>' for px in (457, 474) for py in (88, 104)) + '</g></g>')
    # The ground.
    a('<path d="M-20 110 Q120 100 300 107 T640 104 T980 107 V560 H-20 Z" fill="url(#tground)"/>')
    for k in range(46):
        x, y = rnd.uniform(0, 960), rnd.uniform(118, 540); w = rnd.uniform(26, 80)
        a(f'<path d="M{x - w:.0f} {y:.0f} Q{x:.0f} {y - w * 0.16:.0f} {x + w:.0f} {y:.0f} Q{x:.0f} {y + w * 0.07:.0f} {x - w:.0f} {y:.0f} Z" fill="{rnd.choice(["#d6dffc", "#c9d4fa", "#95a3e4"])}" opacity="0.45"/>')
    for k in range(230): a(f'<ellipse cx="{rnd.uniform(110, 860):.1f}" cy="{rnd.uniform(200, 440):.1f}" rx="2.2" ry="1" fill="#8f9de0" opacity="0.6"/>')
    for k in range(120): x, y = rnd.uniform(0, 960), rnd.uniform(120, 540); a(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="0.8" fill="#fff"/>')
    # The big wheel's legs (it turns: spr_xmas_wheel), trees, stalls, and lamps' light.
    a(f'<g transform="translate(318 62) scale(0.62) translate(-112 -124)"><path d="M86 198 L112 124 L138 198 M95 172 H129" stroke="{INK}" stroke-width="8" fill="none" stroke-linejoin="round"/><path d="M86 198 L112 124 L138 198 M95 172 H129" stroke="#c8d0f4" stroke-width="4.6" fill="none" stroke-linejoin="round"/></g>')
    for x, y, k, sd in ((372, 114, 0.5, 3), (20, 172, 0.62, 5), (915, 236, 0.52, 6), (946, 268, 0.72, 8), (858, 112, 0.42, 9), (106, 112, 0.42, 4), (296, 246, 0.46, 2), (318, 256, 0.56, 7)):
        a(f'<ellipse cx="{x}" cy="{y}" rx="{34 * k:.0f}" ry="{8 * k:.0f}" fill="#6a78cc" opacity="0.6"/><g transform="translate({x - 36 * k:.1f} {y - 98 * k:.1f}) scale({k})">{tree(72, 100, 3, 1, seed=sd)}</g>')
    for x, y, k, c, goods in ((58, 134, 0.86, "#e2283c", ["#ffd84a", "#ff8ad8", "#5ab8ff"]), (161, 110, 0.7, "#2a9a5c", ["#a8622e", "#e8b04a", "#7a4420"]), (896, 122, 0.76, "#7a4ad0", ["#ff5a6a", "#5ad88a", "#ffd84a"]), (936, 172, 0.92, "#e2283c", ["#fff4e0", "#ff8ad8", "#ffd84a"])):
        a(f'<g transform="translate({x} {y}) scale({k})">{stall(0, 0, 44, c, goods)}</g>')
    # The shadow of the raised part, and the stand under it.
    a(f'<path d="{flat_path([track_edge(i, -(LINE[i]["w"] / 2 + 8), 0) for i in UP] + [track_edge(i, LINE[i]["w"] / 2 + 8, 0) for i in reversed(UP)])}" fill="#3c4aa8" opacity="0.4" filter="url(#soft2)"/>')
    x1, x2, foot, rows = TRACK_STAND
    for i in UP[4::8]:                             # (the posts of the raised part behind it)
        (x, y1, _), (_, y2, _) = track_at(*WALLS[0][i]), track_at(*track_edge(i, -(LINE[i]["w"] / 2 + TRACK_BOARD), 0))
        if x1 + 30 < x < x2 - 12 and y2 - y1 > 20: a(f'<path d="M{x:.1f} {y1:.1f} V{y2 + 8:.1f}" stroke="{INK}" stroke-width="5"/><path d="M{x:.1f} {y1:.1f} V{y2 + 8:.1f}" stroke="#a8b4e4" stroke-width="3"/><path d="M{x - 13:.1f} {y1 + 6:.1f} L{x:.1f} {y1 + 21:.1f} L{x + 13:.1f} {y1 + 6:.1f}" stroke="{INK}" stroke-width="3.4" fill="none"/><path d="M{x - 13:.1f} {y1 + 6:.1f} L{x:.1f} {y1 + 21:.1f} L{x + 13:.1f} {y1 + 6:.1f}" stroke="#a8b4e4" stroke-width="1.8" fill="none"/>')
    a(f'<path d="M{x1 - 12} {foot + 7} H{x2 + 14} L{x2 + 4} {foot - 6} H{x1 - 2} Z" fill="#4c5ab4" opacity="0.6"/>')
    for k in reversed(range(rows)):
        y, l, r = foot - 7 - k * 18, x1 + k * 5, x2 - k * 5
        h = 9 if k == 0 else 18
        a(f'<rect x="{l}" y="{y}" width="{r - l}" height="{h}" fill="#33205e"/>')
        for px in range(l + 4, r - 30, 33): a(f'<path d="M{px} {y} V{y + h}' + (f' M{px} {y + 17} L{px + 29} {y + 3}' if k else "") + '" stroke="#5c3c9c" stroke-width="1.8"/>')
        a(f'<rect x="{l - 3}" y="{y - 4}" width="{r - l + 6}" height="5.2" rx="1.6" fill="#8c5cd4" stroke="#1e1040" stroke-width="1"/><path d="M{l - 1} {y - 3.4} H{r + 1}" stroke="#dcc0ff" stroke-width="1.1"/>')
        for px in range(l + 8, r - 20, 53): a(f'<path d="M{px} {y - 4} q10 -4 22 0 Z" fill="#f4f8ff"/>')
    # The snow round the track; where it splits and by the hump there's more.
    behind = [i for i in range(n) if not LINE[i]["deck"]]
    for k in (0, 1):
        pts = []
        for i in behind:
            q = LINE[i]
            if k == 1 and WALL_GAP[i]: continue
            pts.append(track_edge(i, (k * 2 - 1) * (q["w"] / 2 + snow(i, k * 2 - 1) + TRACK_BOARD + 7 * min(1, 0.3 + snow(i, k * 2 - 1) / 10))) + (min(1, 0.45 + snow(i, k * 2 - 1) / 12),))
        a(bank(sorted(pts, key=lambda p: p[1]), 10, 31 + k))
    # The snow inside the boards, the closed way with its snow, and the ice. (All of it again in the glass of the bridge, where it isn't here.)
    ground, out2 = a, []
    a = out2.append
    ring = lambda k, w: flat_path(w[k])
    a(f'<path fill-rule="evenodd" d="{ring(0, WALLS)} {ring(1, WALLS)}" fill="#e6ecff"/>')
    # (Its edges, on the screen: they flow into the ice of the track. Beside it lies only a little snow, flat: one can walk through it.)
    def smooth(q):
        q = [q[0]] + q + [q[-1]]
        return [tuple(0.5 * (2 * q[i][v] + (q[i + 1][v] - q[i - 1][v]) * t + (2 * q[i - 1][v] - 5 * q[i][v] + 4 * q[i + 1][v] - q[i + 2][v]) * t * t + (3 * q[i][v] - q[i - 1][v] - 3 * q[i + 1][v] + q[i + 2][v]) * t ** 3) for v in (0, 1)) for i in range(1, len(q) - 2) for t in (k / 8 for k in range(8))]
    low = smooth([(560, 1003), (610, 990), (660, 977), (710, 966), (760, 958), (810, 952), (870, 947), (940, 944), (1010, 943), (1080, 945), (1140, 949), (1200, 956), (1255, 965), (1310, 977), (1360, 989), (1420, 1006)])
    top = smooth([(758, 842), (784, 866), (826, 879), (888, 881), (950, 879), (1010, 878), (1070, 879), (1130, 881), (1186, 885), (1232, 885), (1262, 873), (1282, 850)])
    path = lambda q: "M" + " L".join(f"{x:.1f} {y:.1f}" for x, y in q) + " Z"
    way = path(top + low[::-1])
    def snowy(r1, r2, o, seed):
        r = random.Random(seed); wob = lambda x, s: 1.7 * math.sin(x / 17 + s) + 1.3 * math.sin(x / 7.3 + s * 2) + r.uniform(-0.8, 0.8)
        a(f'<path d="{path([(x, y - r1 - wob(x, 1)) for x, y in top if 786 < x < 1262] + [(x, y + r2 + 9 * (abs(x - 1000) / 380) ** 3 + wob(x, 4)) for x, y in low[::-1] if 604 < x < 1352])}" fill="#dde5fb" opacity="{o}"/>')
    a('<g transform="scale(0.5)">'); snowy(17, 19, 0.35, 1); snowy(12, 14, 0.5, 2); snowy(8, 10, 0.9, 3)
    for k in range(190):
        (x, y), sd = rnd.choice(((rnd.choice(top), -1), (rnd.choice(low), 1)))
        if not (800 if sd < 0 else 620) < x < (1250 if sd < 0 else 1340): continue
        a(f'<ellipse cx="{x + rnd.uniform(-4, 4):.1f}" cy="{y + sd * abs(rnd.gauss(0, 8)):.1f}" rx="{rnd.uniform(2, 8):.1f}" ry="{rnd.uniform(1, 2.4):.1f}" fill="{rnd.choice(["#ffffff", "#f2f5ff", "#b4c1ee"])}" opacity="{rnd.uniform(0.3, 0.8):.2f}"/>')
    a('</g>')
    for k in range(1100):
        i, side = rnd.randrange(n), rnd.choice((-1, 1)); q = LINE[i]
        x, y, s = track_at(*track_edge(i, side * (q["w"] / 2 + rnd.uniform(0, snow(i, side) + TRACK_BOARD))))
        if side < 0 or not WALL_GAP[i]: a(f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{rnd.uniform(1.5, 6):.1f}" ry="{rnd.uniform(0.6, 1.8):.1f}" fill="{rnd.choice(["#ffffff", "#ffffff", "#bccaf4"])}" opacity="{rnd.uniform(0.3, 0.8):.2f}"/>')
    a(f'<clipPath id="sclip"><path d="{way}"/></clipPath><g transform="scale(0.5)"><g clip-path="url(#sclip)"><g transform="scale(2)"><rect width="960" height="540" fill="url(#tice)"/><ellipse cx="420" cy="455" rx="50" ry="20" fill="#7ae0ff" opacity="0.35" filter="url(#soft)"/><ellipse cx="590" cy="455" rx="44" ry="20" fill="#c08aff" opacity="0.3" filter="url(#soft)"/></g>')
    spot = lambda x0=640, x1=1370: (lambda x, f: (x, min(top, key=lambda q: abs(q[0] - x))[1] * (1 - f) + min(low, key=lambda q: abs(q[0] - x))[1] * f))(rnd.uniform(x0, x1), rnd.uniform(0.05, 0.95))
    for k in range(40):
        x, y = spot(); l = rnd.uniform(14, 60); dy = (x - 1005) / 380 * 0.2 * l
        a(f'<path d="M{x - l / 2:.1f} {y - dy / 2:.1f} L{x + l / 2:.1f} {y + dy / 2:.1f}" stroke="#fff" stroke-width="{rnd.uniform(0.8, 1.9):.2f}" stroke-linecap="round" opacity="{rnd.uniform(0.16, 0.5):.2f}"/>')
    # Nobody sweeps here: a dusting of snow all along it.
    def dust(x, y, f): return f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{rnd.uniform(9, 24):.1f}" ry="{rnd.uniform(2.4, 6):.1f}" fill="#eef3ff" opacity="{rnd.uniform(0.2, 0.5) * f:.2f}" filter="url(#dusty)"/>'
    a('<filter id="dusty" x="-50%" y="-100%" width="200%" height="300%"><feGaussianBlur stdDeviation="1.6"/></filter>')
    for k in range(230): a(dust(*spot(650, 1365), 1))
    for k in range(500): x, y = spot(650, 1365); a(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{rnd.uniform(0.7, 2):.1f}" fill="#fff" opacity="{rnd.uniform(0.5, 0.95):.2f}"/>')
    a('</g></g>')
    a(f'<clipPath id="tclip"><path clip-rule="evenodd" d="{ring(0, REDS)} {ring(1, REDS)}"/></clipPath><g clip-path="url(#tclip)"><rect width="960" height="540" fill="url(#tice)"/>')
    for x, y, w, h, c, o in ((60, 190, 50, 50, "#ffb050", 0.55), (180, 142, 50, 24, "#5ad8a0", 0.4), (300, 150, 60, 26, "#ffb050", 0.4), (440, 100, 70, 24, "#a878ff", 0.55), (610, 92, 90, 20, "#ff7ad8", 0.42), (760, 96, 60, 26, "#a878ff", 0.5), (880, 190, 34, 56, "#ff8ad0", 0.5), (850, 300, 40, 44, "#ffb050", 0.4),
                             (910, 420, 40, 60, "#ff8ad0", 0.45), (790, 490, 90, 26, "#7ae0ff", 0.4), (650, 400, 40, 50, "#ffc060", 0.42), (520, 250, 80, 24, "#ffc060", 0.5), (380, 340, 34, 60, "#a0a8ff", 0.4), (60, 340, 40, 80, "#58b8ff", 0.5), (130, 470, 80, 30, "#c08aff", 0.4), (260, 470, 70, 30, "#ffd070", 0.35)):
        a(f'<ellipse cx="{x}" cy="{y}" rx="{w}" ry="{h}" fill="{c}" opacity="{o}" filter="url(#soft)" style="mix-blend-mode:screen"/>')
    for k in range(330):
        i, l = rnd.randrange(n), rnd.randint(3, 11); h = rnd.uniform(-0.46, 0.46); d = rnd.uniform(-0.012, 0.012)
        pts = [track_edge(i + j, (h + d * j) * LINE[(i + j) % n]["w"]) for j in range(l)]
        a(f'<path d="{flat_path(pts, False)}" stroke="#fff" stroke-width="{rnd.uniform(0.4, 0.95):.2f}" fill="none" opacity="{rnd.uniform(0.16, 0.5):.2f}"/>')
    # The finish, in Christmas colours, and the start: a line for each lane, and its number.
    def tile(p1, r1, p2, r2, fill, more=""):
        def pt(p, r): f = p / LINE_STEP; i = math.floor(f); u, v = track_edge(i, r), track_edge(i + 1, r); return tuple(s + (t - s) * (f - i) for s, t in zip(u, v))
        a(f'<path d="{flat_path([pt(p1, r1), pt(p2, r1), pt(p2, r2), pt(p1, r2)])}" fill="{fill}" {more}/>')
    for i in range(10):
        for k in range(4): tile(k * 8, -50 + i * 10, k * 8 + 8, -40 + i * 10, "#e2384e" if (i + k) % 2 else "#ffffff", 'opacity="0.85"')
    for i in (0, 1): tile(GRID[i] - 1.7, -50 if i == 0 else 0, GRID[i] + 1.7, 0 if i == 0 else 50, "#fff", 'opacity="0.85"')
    for i in range(-16, -1): tile(i * 10, -1.1, i * 10 + 10, 1.1, "#fff", 'opacity="0.85"')
    strokes = ([[8, 0, 14, 40], [3, 4, 8, 10], [2, 34, 20, 40]], [[0, 0, 22, 6], [16, 6, 22, 17], [0, 17, 22, 23], [0, 23, 6, 34], [0, 34, 22, 40]])
    for i in (0, 1):
        for q in strokes[i]: tile(GRID[i] + 9 + q[0] * 0.66, i * 50 - 38 + q[1] * 0.66, GRID[i] + 9 + q[2] * 0.66, i * 50 - 38 + q[3] * 0.66, "#fff", 'opacity="0.8"')
    a('</g>')
    a = ground
    clear = lambda ident, grey: f'<mask id="{ident}" maskUnits="userSpaceOnUse" x="0" y="0" width="960" height="540"><rect width="960" height="540" fill="#{"000" if ident == "glass" else "fff"}"/>' + "".join(f'<path d="{flat_path([WALLS[0][i], WALLS[0][(i + 1) % n], WALLS[1][(i + 1) % n], WALLS[1][i]])}" fill="rgb({grey(i)},{grey(i)},{grey(i)})" stroke="rgb({grey(i)},{grey(i)},{grey(i)})" stroke-width="0.7"/>' for i in range(n) if LINE[i]["glass"] > 0) + '</mask>'
    a(clear("solid", lambda i: int(255 - 255 * LINE[i]["glass"])) + f'<g mask="url(#solid)">{"".join(out2)}</g>')
    GLASS_PART.append(clear("glass", lambda i: int(255 * GLASS * LINE[i]["glass"])) + f'<g mask="url(#glass)">{"".join(out2)}</g>')
    # The red lines, without a gap all the way round.
    for k in (0, 1):
        for to, runs in ((ground, [i for i in range(n) if LINE[i]["glass"] < 0.5]), (GLASS_PART.append, [i for i in range(n) if LINE[i]["glass"] >= 0.5])):
            cut = next((j for j in range(1, len(runs)) if runs[j] != runs[j - 1] + 1), len(runs)); runs = runs[cut:] + runs[:cut]
            to(f'<path d="{flat_path([REDS[k][i] for i in runs + [(runs[-1] + 1) % n]], False)}" stroke="#e2283c" stroke-width="2" fill="none" stroke-linejoin="round" stroke-linecap="round"/>')
    # On the snow in the middle: a ticket booth and candy floss by the carousel, the red carpet of the podium, and a sledge.
    a('<ellipse cx="741" cy="316" rx="80" ry="30" fill="url(#warm)"/><ellipse cx="741" cy="320" rx="48" ry="15" fill="#5a68b8" opacity="0.6"/>')
    a(f'<g transform="translate(774 404) scale(0.72) translate(-298 -318)"><ellipse cx="298" cy="318" rx="26" ry="6" fill="#7a8ad4"/><rect x="280" y="276" width="36" height="42" fill="#fff" stroke="{INK}" stroke-width="1.6"/>' + "".join(f'<rect x="{x}" y="276" width="5" height="42" fill="#e2384e"/>' for x in (283, 293, 303)) + f'<rect x="286" y="284" width="24" height="15" fill="#ffdc8c" stroke="{INK}" stroke-width="1.4"/><path d="M276 277 L284 264 H312 L320 277 Z" fill="#3a62d8" stroke="{INK}" stroke-width="1.6"/><path d="M284 264 H312" stroke="#fff" stroke-width="4" stroke-linecap="round"/><rect x="284" y="304" width="28" height="10" fill="#fff"/><text x="298" y="312" font-family="Arial Black, Arial" font-weight="900" font-size="7.6" text-anchor="middle" fill="#2a3a7c">RIDES</text></g>')
    a('<ellipse cx="509" cy="354" rx="50" ry="17" fill="url(#warm)"/>')
    a(f'<g transform="translate(262 284)"><ellipse cx="0" cy="2" rx="18" ry="3.4" fill="#7a8ad4" opacity="0.7"/><path d="M-17 1 H14 Q21 1 20 -6" stroke="{INK}" stroke-width="3" fill="none" stroke-linecap="round"/><path d="M-17 1 H14 Q21 1 20 -6" stroke="#c8d0f4" stroke-width="1.4" fill="none" stroke-linecap="round"/><path d="M-10 1 V-5 M8 1 V-5" stroke="{INK}" stroke-width="2.2"/><rect x="-16" y="-8" width="31" height="4" rx="1.6" fill="#e2283c" stroke="{INK}" stroke-width="1.2"/></g>')
    a('<radialGradient id="eve" cx="0.5" cy="0.5" r="0.72"><stop offset="0.66" stop-color="#1c1450" stop-opacity="0"/><stop offset="1" stop-color="#1c1450" stop-opacity="0.42"/></radialGradient><rect width="960" height="540" fill="url(#eve)"/>')
    return f'<g transform="scale(2)">{"".join(out)}</g>'


# What stands there: (name, svg, x1, y1, x2, y2), on the 960 x 540 screen.
def track_parts():
    n, parts = len(LINE), []
    bulbs = ["#ff5a6a", "#ffd84a", "#5ad88a", "#5ab8ff", "#ff8ad8"]
    for k in (0, 1):
        for i0 in range(0, n, 4):
            low, rail, box = [], [], []
            for i in range(i0, min(n, i0 + 4)):
                j = (i + 1) % n
                if k == 1 and (WALL_GAP[i] or WALL_GAP[j]): continue
                (x1, y1, s1), (x2, y2, s2) = track_at(*WALLS[k][i]), track_at(*WALLS[k][j])
                high = LINE[i]["deck"]
                edge, shine, kick = ("#ff3cc8", "#ffb0f0", "#1f8fb4") if high else ("#e2384e", "#ff9aa8", "#3a62d8")
                flat = min(1, abs(y2 - y1) / (math.dist((x1, y1), (x2, y2)) + 0.01) * 1.05)
                col = "#%02x%02x%02x" % tuple(int(u + (v - u) * flat) for u, v in zip((246, 249, 255), (184, 197, 238)))
                quad = lambda h1, h2, fill, more="": f'<path d="M{x1:.2f} {y1 - h1 * s1:.2f} L{x2:.2f} {y2 - h1 * s2:.2f} V{y2 - h2 * s2:.2f} L{x1:.2f} {y1 - h2 * s1:.2f} Z" fill="{fill}" {more}/>'
                line = lambda h, c, w: f'<path d="M{x1:.2f} {y1 - h * s1:.2f} L{x2:.2f} {y2 - h * s2:.2f}" stroke="{c}" stroke-width="{w * (s1 + s2) / 2:.2f}" stroke-linecap="round"/>'
                g = ""
                # (Snow lies against the side that faces us.)
                near = (math.cos(LINE[i]["ang"]) > 0.25) if k else (math.cos(LINE[i]["ang"]) < -0.25)
                low.append((y1 + y2, quad(0, 11, INK, f'stroke="{INK}" stroke-width="1.1"') + quad(2.8, 11, col, f'stroke="{col}" stroke-width="0.4"') + quad(0, 2.8, kick if i // 2 % 2 else "#ffffff") + line(11, edge, 2.2) + line(11.5, shine, 0.8)))
                if near and not high:
                    rr = random.Random(i * 7 + k)
                    for q in (0.25, 0.75):
                        x, y, r = x1 + (x2 - x1) * q, y1 + (y2 - y1) * q + 1.6, rr.uniform(4.4, 7) * s1
                        low.append((9999, f'<ellipse cx="{x:.1f}" cy="{y + 1:.1f}" rx="{r * 1.1:.1f}" ry="{r * 0.6:.1f}" fill="#97a5e2"/>')); low.append((10000, f'<ellipse cx="{x:.1f}" cy="{y - 0.4:.1f}" rx="{r:.1f}" ry="{r * 0.5:.1f}" fill="#f2f5ff"/>'))
                post = f'<path d="M{x1:.2f} {y1 - 11 * s1:.2f} V{y1 - 19 * s1:.2f}" stroke="#4a588f" stroke-width="{1.5 * s1:.2f}"/>' if i % 2 == 0 else ""
                rail.append((y1 + y2, post + line(19, "#4a588f", 2.2) + line(19.5, "#e8f0ff", 0.9)))
                if i % 2 == 0: c = bulbs[i // 2 % 5]; rail.append((99999, f'<circle cx="{x1:.1f}" cy="{y1 - 18.6 * s1:.1f}" r="2.7" fill="{c}" opacity="0.35"/><circle cx="{x1:.1f}" cy="{y1 - 18.6 * s1:.1f}" r="1.25" fill="{c}"/>'))
                box += [(x1, y1 - 19 * s1 - 3), (x2, y2 - 19 * s2 - 3), (x1, y1 + 6), (x2, y2 + 6)]
            if not box: parts.append((f"b{k}_{i0 // 4}", "", 0, 0, 0, 0)); continue
            svg = "".join(t for _, t in sorted(low, key=lambda t: t[0])) + "".join(t for _, t in sorted(rail, key=lambda t: t[0]))
            parts.append((f"b{k}_{i0 // 4}", svg, min(p[0] for p in box) - 8, min(p[1] for p in box), max(p[0] for p in box) + 8, max(p[1] for p in box)))

    # What the raised part stands on: a beam with icicles, and posts.
    top = [track_at(*WALLS[0][i]) for i in UP]; feet = [track_at(*track_edge(i, -(LINE[i]["w"] / 2 + LINE[i]["snow_in"] + TRACK_BOARD), 0)) for i in UP]
    s, rnd = "", random.Random(4)
    posts = [j for j in range(4, len(UP), 8) if feet[j][1] - top[j][1] > 27 and top[j][0] < TRACK_STAND[0] - 16]
    for j in posts:
        x, y1, y2 = top[j][0], top[j][1], feet[j][1]
        s += f'<ellipse cx="{x:.1f}" cy="{y2:.1f}" rx="7" ry="2.4" fill="#5a68b8" opacity="0.7"/><path d="M{x:.1f} {y1:.1f} V{y2:.1f}" stroke="{INK}" stroke-width="5"/><path d="M{x:.1f} {y1:.1f} V{y2:.1f}" stroke="#c8d0f4" stroke-width="3"/><path d="M{x - 0.8:.1f} {y1:.1f} V{y2:.1f}" stroke="#fff" stroke-width="0.9"/><path d="M{x - 13:.1f} {y1 + 6:.1f} L{x:.1f} {y1 + 21:.1f} L{x + 13:.1f} {y1 + 6:.1f}" stroke="{INK}" stroke-width="3.4" fill="none"/><path d="M{x - 13:.1f} {y1 + 6:.1f} L{x:.1f} {y1 + 21:.1f} L{x + 13:.1f} {y1 + 6:.1f}" stroke="#c8d0f4" stroke-width="1.8" fill="none"/><ellipse cx="{x:.1f}" cy="{y2 - 0.6:.1f}" rx="6" ry="2.4" fill="#f2f5ff"/>'
    beam = [(x, y + min(8, 0.8 * j, 0.5 * (len(top) - 1 - j), max(0, f[1] - y))) for j, ((x, y, _), f) in enumerate(zip(top, feet))]
    s += f'<path d="M' + " L".join(f"{x:.1f} {y - 1:.1f}" for x, y, _ in top) + " L" + " L".join(f"{x:.1f} {y:.1f}" for x, y in reversed(beam)) + f' Z" fill="#1b7c9e" stroke="{INK}" stroke-width="1.2" stroke-linejoin="round"/><path d="M' + " L".join(f"{x:.1f} {y + 2.4:.1f}" for (x, y, _), b in zip(top, beam) if b[1] - y > 5) + '" stroke="#9af0ff" stroke-width="1.6" fill="none"/>'
    for (x, y), (_, y0, _) in zip(beam, top):
        if y - y0 < 7: continue
        for q in range(2): h = rnd.uniform(2, 8.5); px = x + rnd.uniform(-3.4, 3.4); s += f'<path d="M{px - 1.3:.1f} {y - 0.4:.1f} L{px:.1f} {y + h:.1f} L{px + 1.3:.1f} {y - 0.4:.1f} Z" fill="#dff2ff" opacity="0.95"/>'
    high, shine = [i for i in range(n) if LINE[i]["glass"] > 0.5], ""
    shine += f'<path d="{flat_path([REDS[0][i] for i in high] + [REDS[1][i] for i in reversed(high)])}" fill="#6fe4ff" opacity="0.2" filter="url(#soft2)"/>'
    for side in (-1, 1): shine += f'<path d="{flat_path([track_edge(i, side * (LINE[i]["w"] / 2 - 4)) for i in high], False)}" stroke="#d8f6ff" stroke-width="3.4" fill="none" opacity="0.55" filter="url(#soft2)"/>'
    flat = [i for i in high if math.cos(LINE[i]["ang"]) < -0.9]
    for f, l, o in ((0.16, 2, 0.2), (0.2, 1, 0.16), (0.47, 3, 0.18), (0.54, 1, 0.14), (0.78, 2, 0.16)):
        i0 = flat[int(f * len(flat))]
        shine += f'<path d="{flat_path([track_edge(i0 + 4 + j, -LINE[i0]["w"] / 2) for j in range(l + 1)] + [track_edge(i0 + j, LINE[i0]["w"] / 2) for j in range(l, -1, -1)])}" fill="#f0fcff" opacity="{o}"/>'
    lot = [track_at(*WALLS[k][i]) for k in (0, 1) for i in range(n) if LINE[i]["glass"] > 0] + [(x, y + 10) for x, y, _ in top if y < 240]
    lot += [(feet[j][0], feet[j][1] - 1) for j in posts] + [(feet[j][0], feet[j][1]) for j in posts]
    # (In four pieces, for the room on the sheet.)
    svg, cuts = "".join(GLASS_PART[:1]) + shine + "".join(GLASS_PART[1:]) + s, [math.floor(min(q[0] for q in lot)) - 4, 420, 560, 740, math.ceil(max(q[0] for q in lot)) + 4]
    for f in range(4):
        some = [q[1] for q in lot if cuts[f] - 9 < q[0] < cuts[f + 1] + 9]
        parts.append((f"glass{f}", svg, cuts[f], min(some) - 5, cuts[f + 1], max(some) + 5))

    # Three cones, black and yellow, on a striped foot, the foot's middle at (0, 0): no two side by side stand or are snowed in the same way.
    for f, (lean, wide) in enumerate(((-2.5, 1), (1.5, 0.94), (4, 1.05))):
        y = "#ffc21c"; cone = "M-6.2 -2.6 L-1.9 -23.6 Q0 -25 1.9 -23.6 L6.2 -2.6 Q0 -0.2 -6.2 -2.6 Z"
        s = f'<ellipse cx="3" cy="0.8" rx="13" ry="3.6" fill="#4c5ab4" opacity="0.5"/><g transform="rotate({lean * 0.3:.2f}) scale({wide} 1)"><path d="M-10.4 -0.8 L-7.4 -5.4 H7.4 L10.4 -0.8 Z" fill="#3a3c4c" stroke="{INK}" stroke-width="1.2" stroke-linejoin="round"/><clipPath id="foot{f}"><rect x="-10.4" y="-0.8" width="20.8" height="3.4"/></clipPath><rect x="-10.4" y="-0.8" width="20.8" height="3.4" fill="#2a2c3a"/><g clip-path="url(#foot{f})">'
        s += "".join(f'<path d="M{x} 2.8 L{x + 2.4} -1 H{x + 4.8} L{x + 2.4} 2.8 Z" fill="{y}"/>' for x in (-13, -8.2, -3.4, 1.4, 6.2)) + f'</g><rect x="-10.4" y="-0.8" width="20.8" height="3.4" fill="none" stroke="{INK}" stroke-width="1.2"/>'
        s += f'<g transform="rotate({lean} 0 -2)"><clipPath id="cone{f}"><path d="{cone}"/></clipPath><path d="{cone}" fill="#2c2e3e"/><g clip-path="url(#cone{f})">' + "".join(f'<path d="M-8 {a} Q0 {a + 2.2} 8 {a} V{b} Q0 {b + 2.2} -8 {b} Z" fill="{y}"/>' for a, b in ((-20.6, -17.2), (-13.8, -10), (-6.8, -3.2)))
        s += f'<path d="M1.6 -25 H7 V0 H2.6 Z" fill="#1c1440" opacity="0.28"/><path d="M-1.1 -23 L-4.6 -4" stroke="#fff" stroke-width="1" opacity="0.5"/></g><path d="{cone}" fill="none" stroke="{INK}" stroke-width="1.3" stroke-linejoin="round"/>'
        s += ('<path d="M-2.3 -22.4 Q-2 -26 0 -26.1 Q2 -26 2.3 -22.4 Q1.2 -21.4 0.4 -22.2 Q-0.8 -21 -2.3 -22.4 Z" fill="#fff" stroke="#a8b6ec" stroke-width="0.6"/>' if f != 1 else '<path d="M-2 -22.8 Q-1 -25.4 0.6 -25 L1.9 -23.4 Q0 -22 -2 -22.8 Z" fill="#fff"/>') + '</g></g>'
        s += "".join(f'<ellipse cx="{x}" cy="{h}" rx="{r}" ry="{r * 0.36:.1f}" fill="#f2f5ff"/>' for x, h, r in (((-8, 2.4, 4.6), (6, 2.8, 3)), ((7.6, 2.3, 5),), ((-5.5, 2.8, 3.4), (8.6, 2, 3.6), (0.5, 3, 2.4)))[f])
        parts.append((f"cone{f}", f'<g transform="scale(0.9)">{s}</g>', -13, -26, 16, 5))

    # Piles of deep snow, three looks, the foot's middle at (0, 0).
    for f in range(3):
        rnd = random.Random(60 + f)
        cs = [(-15, -4, 8), (15, -4, 8.4), (-7, -8, 9.6), (8, -9, 9), (0, -5, 11), (0, -14 + f, 7.4)]
        cs = [(x + rnd.uniform(-1.6, 1.6), y + rnd.uniform(-1, 1), r * rnd.uniform(0.92, 1.08)) for x, y, r in cs]
        s = '<ellipse cx="0" cy="1" rx="25" ry="4.6" fill="#7f8edc" opacity="0.7"/>' + "".join(f'<ellipse cx="{x:.1f}" cy="{y + 1.4:.1f}" rx="{r + 1.1:.1f}" ry="{r * 0.72 + 1:.1f}" fill="#8c9ce0"/>' for x, y, r in cs) + "".join(f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{r:.1f}" ry="{r * 0.7:.1f}" fill="#dfe7ff"/><ellipse cx="{x - 0.8:.1f}" cy="{y - r * 0.16:.1f}" rx="{r * 0.84:.1f}" ry="{r * 0.5:.1f}" fill="#fff"/>' for x, y, r in cs)
        parts.append((f"mound{f}", s, -27, -23, 27, 6))

    # The podium, the foot's middle at (0, 0).
    s = '<ellipse cx="0" cy="0" rx="58" ry="7" fill="#5a68b8" opacity="0.55"/>'
    for x, w, h, t in ((-32, 32, 24, "2"), (32, 32, 18, "3"), (0, 34, 38, "1")):
        s += f'<rect x="{x - w / 2}" y="{-h}" width="{w}" height="{h}" fill="url(#gold)" stroke="{INK}" stroke-width="1.8"/><path d="M{x - w / 2 + 2} {-h + 3} V-2" stroke="#fff" stroke-width="1.6" opacity="0.6"/><path d="M{x - w / 2 - 1} {-h + 2} Q{x - w / 2} {-h - 5} {x - w / 4} {-h - 4} Q{x} {-h - 7} {x + w / 4} {-h - 4} Q{x + w / 2} {-h - 5} {x + w / 2 + 1} {-h + 2} Q{x + w / 4} {-h + 5} {x + 2} {-h + 2.4} Q{x - w / 4} {-h + 6} {x - w / 2 - 1} {-h + 2} Z" fill="#fff" stroke="#a8b6ec" stroke-width="0.9"/><text x="{x}" y="{-4 if h < 30 else -9}" font-family="Arial Black, Arial" font-weight="900" font-size="{12 if h < 30 else 17}" text-anchor="middle" fill="{INK}">{t}</text>'
    s += "".join(f'<ellipse cx="{x}" cy="0" rx="{r}" ry="{r * 0.42:.1f}" fill="#f2f5ff"/>' for x, r in ((-48, 8), (-36, 6), (49, 8), (38, 5), (12, 5), (-12, 6)))
    parts.append(("podium", f'<g transform="scale(0.52)">{s}</g>', -32, -26, 32, 5))

    # The three guests of honour, in evening dress, from behind: they watch the race. vip0: the shadow of their bench, vip1: the bench,
    # before them; (0, 0) is its middle. And they.
    parts.append(("vip0", '<g transform="scale(0.85)"><ellipse cx="0" cy="1" rx="45" ry="5" fill="#5a68b8" opacity="0.5"/></g>', -41, -5, 41, 7))
    s = "".join(f'<path d="M{x - 2.4} -20 H{x + 2.4} V1 H{x - 2.4} Z" fill="#54301c" stroke="{INK}" stroke-width="1.3" stroke-linejoin="round"/>' for x in (-35, 35))
    s += f'<rect x="-40" y="-19.6" width="80" height="15.6" rx="2" fill="#9a6236" stroke="{INK}" stroke-width="1.5"/><path d="M-39 -18.2 H39" stroke="#d09a60" stroke-width="1.3"/><path d="M-39.2 -11.9 H-15.5 M15.5 -11.9 H39.2" stroke="#54301c" stroke-width="1.2"/><path d="M-36 -15.4 H-22 M22 -14.9 H35 M-34 -8 H-19 M20 -7.6 H33" stroke="#7c4a26" stroke-width="0.8"/>'
    s += f'<text x="0" y="-6.6" font-family="Arial Black, Arial" font-weight="900" font-size="14" letter-spacing="1" text-anchor="middle" fill="#ffd84a" stroke="{INK}" stroke-width="2.6" stroke-linejoin="round" paint-order="stroke">VIP</text>'
    s += '<path d="M-41 -19.4 Q-38 -23.4 -31 -21.6 Q-26 -23 -22 -19.6 Q-31 -17.4 -41 -19.4 Z M20 -19.6 Q25 -23 31 -21.4 Q38 -23 41 -19.2 Q31 -17.4 20 -19.6 Z" fill="#fff" stroke="#a8b6ec" stroke-width="0.7"/>' + "".join(f'<ellipse cx="{x}" cy="1" rx="{r}" ry="{r * 0.36:.1f}" fill="#f2f5ff"/>' for x, r in ((-35, 5.5), (-22, 3), (24, 3), (35, 5.5)))
    parts.append(("vip1", f'<g transform="scale(0.85)">{s}</g>', -37, -21, 37, 5))
    for f, c in enumerate(("#e2283c", "#ffd84a", "#8a5ae0")):
        s = f"""<path d="M-10.4 -15 L-14.6 -5 M10.4 -15 L14.6 -5" stroke="{INK}" stroke-width="6.8" stroke-linecap="round"/><path d="M-10.4 -15 L-14.6 -5 M10.4 -15 L14.6 -5" stroke="#3a4470" stroke-width="4.4" stroke-linecap="round"/>
        <path d="M-12 0 Q-14 -31 0 -32 Q14 -31 12 0 Z" fill="#1d2136" stroke="{INK}" stroke-width="1.6"/><path d="M-9.6 -22 Q-11.4 -27 -8 -29 Q-7.2 -25 -9.6 -22 Z M9.6 -22 Q11.4 -27 8 -29 Q7.2 -25 9.6 -22 Z" fill="#fff"/>
        <path d="M-12 -1 Q-12.8 -12 -9.6 -17.4 Q0 -14.4 9.6 -17.4 Q12.8 -12 12 -1 L8.6 1 L7.4 7.4 L0.5 1.6 H-0.5 L-7.4 7.4 L-8.6 1 Z" fill="#3a4470" stroke="{INK}" stroke-width="1.2" stroke-linejoin="round"/><path d="M0 -14.6 V1" stroke="{INK}" stroke-width="1"/><path d="M-9 -14.6 Q-10.6 -9 -10 -2" stroke="#6a78b4" stroke-width="1.4" fill="none" stroke-linecap="round"/>
        <circle cx="-3" cy="-4.4" r="1.1" fill="#ffd84a"/><circle cx="3" cy="-4.4" r="1.1" fill="#ffd84a"/>
        <path d="M-9.9 -19.6 Q0 -15.8 9.9 -19.6 L9.6 -16.4 Q0 -12.4 -9.6 -16.4 Z" fill="#fff" stroke="{INK}" stroke-width="0.7"/><path d="M-10 -20 Q0 -16.4 10 -20" stroke="{c}" stroke-width="2.1" fill="none"/>
        <path d="M-11 -30 Q0 -26.6 11 -30" stroke="{INK}" stroke-width="4.6" fill="none" stroke-linecap="round"/><path d="M-7 -30.4 L-7.6 -44 Q0 -46 7.6 -44 L7 -30.4 Q0 -28.4 -7 -30.4 Z" fill="#1d2136" stroke="{INK}" stroke-width="1.4"/><path d="M-11 -30 Q0 -26.6 11 -30" stroke="#343b5e" stroke-width="2.2" fill="none" stroke-linecap="round"/><path d="M-7.1 -33.4 Q0 -31.4 7.1 -33.4" stroke="{c}" stroke-width="3" fill="none"/><path d="M-4.6 -42.4 V-36" stroke="#6a74a4" stroke-width="1.5" stroke-linecap="round"/>"""
        parts.append((f"guest{f}", f'<g transform="scale(0.78)">{s}</g>', -16, -38, 16, 7))
    return parts


# All the parts on one sheet, at twice their size, and the script that tells the game where they are: [u, v, w, h (on the sheet), x, y (on the screen)].
def part_sheet(parts, wide=2000):
    # (From the highest to the lowest, each where it fits best into what is still free.)
    out, where, free = [], {}, [(2, 2, wide, 884)]
    for name, svg, x1, y1, x2, y2 in sorted(parts, key=lambda p: p[3] - p[5]):
        x1, y1, x2, y2 = math.floor(x1), math.floor(y1), math.ceil(x2), math.ceil(y2)
        w, h = (x2 - x1) * 2, (y2 - y1) * 2
        if not w: where[name] = None; continue
        fits = [(min(r[2] - r[0] - w, r[3] - r[1] - h), r) for r in free if r[2] - r[0] >= w and r[3] - r[1] >= h]
        assert fits, "the sheet is full: make its sprite bigger"
        x, y = min(fits)[1][:2]; a, b, c, d = x - 4, y - 4, x + w + 4, y + h + 4
        rest = [q for r in free for q in ([r] if c <= r[0] or a >= r[2] or d <= r[1] or b >= r[3] else [(r[0], r[1], a, r[3]), (c, r[1], r[2], r[3]), (r[0], r[1], r[2], b), (r[0], d, r[2], r[3])]) if q[2] - q[0] > 8 and q[3] - q[1] > 8]
        rest = sorted(set(rest)); free = [q for q in rest if not any(r != q and r[0] <= q[0] and r[1] <= q[1] and r[2] >= q[2] and r[3] >= q[3] for r in rest)]
        out.append(f'<svg x="{x}" y="{y}" width="{w}" height="{h}" viewBox="{x1} {y1} {x2 - x1} {y2 - y1}" overflow="hidden">{svg}</svg>')
        where[name] = (x, y, w, h, x1, y1)
    high = max(r[1] + r[3] for r in where.values() if r)
    text = lambda p: "undefined" if p is None else "[" + ", ".join(map(str, p)) + "]"
    side = lambda k: "[" + ", ".join(text(where[f"b{k}_{i}"]) for i in range((len(LINE) + 3) // 4)) + "]"
    some = lambda name, n: "[" + ", ".join(text(where[f"{name}{i}"]) for i in range(n)) + "]"
    gml = ("/// Where the parts of the third skating level (see scr_xmas_skate_track) are on their sheet, spr_xmas_trackparts: [left, top, width,\n"
           "/// height on the sheet, which is twice as big, and left, top on the screen (or from the foot's middle)]. Made by\n"
           "/// art_src/make_xmas_art.py together with the picture: don't change it by hand.\n"
           "function xmas_skate_track_parts()\n{\n    static _all =\n    {\n"
           f"        // The boards, in pieces of 4 steps of the line: the inner ones, and the outer ones.\n        boards: [{side(0)},\n                 {side(1)}],\n"
           f"        glass: {some('glass', 4)},\n        cone: {some('cone', 3)},\n        mound: {some('mound', 3)},\n        podium: {text(where['podium'])},\n        vip: {some('vip', 2)},\n        guest: {some('guest', 3)},\n    }};\n    return _all;\n}}\n")
    open(os.path.join(OUT, "track_parts.gml"), "w", encoding="utf-8").write(gml)
    assert high + 2 <= 886, "the sheet has grown: make its sprite bigger too"
    return wide, 886, "".join(out)          # (as high as its sprite in the game)


save("spr_xmas_track_0", 1920, 1080, track())
save("spr_xmas_trackparts_0", *part_sheet(track_parts()))


# The huge snowman, 200 x 200 each, the middle at (100, 100). 0: what's round a ball of snow (90 big), 1: the ball; on his head, which is as
# big as that: 2 his face, 3 his face when he's alive, 4 the carrot (to the right), 5 the scarf; 6: the hat, its brim's middle in the
# middle; 7: a stick for an arm (from the middle to the right); 8: a lump of coal.
def giant(f):
    if f == 0: return f'<circle cx="100" cy="100" r="95" fill="{INK}"/>'
    if f == 1: return '<radialGradient id="gball" cx="0.36" cy="0.28" r="0.85"><stop offset="0" stop-color="#ffffff"/><stop offset="0.5" stop-color="#f1f5ff"/><stop offset="0.8" stop-color="#cbd8f8"/><stop offset="1" stop-color="#93a6e4"/></radialGradient><circle cx="100" cy="100" r="90" fill="url(#gball)"/><path d="M34 62 Q48 32 80 24" stroke="#fff" stroke-width="9" fill="none" stroke-linecap="round"/>' + "".join(f'<ellipse cx="{x}" cy="{y}" rx="7" ry="3.4" fill="#b4c4f0" opacity="0.7"/>' for x, y in ((62, 130), (138, 88), (120, 148), (84, 92), (150, 124)))
    coal = lambda x, y, r: f'<circle cx="{x}" cy="{y}" r="{r}" fill="#221a2c" stroke="{INK}" stroke-width="2"/><circle cx="{x - r * 0.3:.1f}" cy="{y - r * 0.35:.1f}" r="{r * 0.28:.1f}" fill="#fff" opacity="0.8"/>'
    if f == 2: return coal(68, 78, 12) + coal(132, 78, 12) + "".join(coal(x, y, 6.4) for x, y in ((56, 130), (76, 143), (100, 148), (124, 143), (144, 130))) + "".join(f'<ellipse cx="{x}" cy="110" rx="13" ry="8" fill="#ff9ab0" opacity="0.6"/>' for x in (46, 154))
    if f == 3: return "".join(f'<ellipse cx="{x}" cy="82" rx="23" ry="21" fill="{INK}"/><circle cx="{x}" cy="84" r="27" fill="#ff5a14" opacity="0.35"/><circle cx="{x}" cy="84" r="16" fill="#ff7a1c"/><circle cx="{x}" cy="84" r="9" fill="#ffe45a"/><circle cx="{x + d}" cy="85" r="4.4" fill="{INK}"/>' for x, d in ((66, 3), (134, -3))) + f'<path d="M34 46 L92 74 M166 46 L108 74" stroke="{INK}" stroke-width="15" stroke-linecap="round"/><path d="M50 124 Q100 112 150 124 Q152 166 100 170 Q48 166 50 124 Z" fill="#4a1030" stroke="{INK}" stroke-width="5" stroke-linejoin="round"/><path d="M56 124 L66 142 L76 121 L88 140 L100 119 L112 140 L124 121 L134 142 L144 124 Q100 113 56 124 Z M70 160 L80 146 L91 165 L103 148 L114 165 L124 146 L132 159 Q100 174 70 160 Z" fill="#e8f6ff"/>'
    if f == 4: return f'<path d="M96 84 Q112 80 126 88 L194 112 L122 118 Q104 122 94 114 Q84 98 96 84 Z" fill="url(#carrot)" stroke="{INK}" stroke-width="4.4" stroke-linejoin="round"/><path d="M118 92 L124 102 M138 98 L142 107 M156 105 L159 111" stroke="#a83c10" stroke-width="3" stroke-linecap="round"/><path d="M102 90 Q112 87 120 91" stroke="#ffe0a0" stroke-width="3.4" fill="none" stroke-linecap="round"/>'
    if f == 5: return f'<path d="M122 150 L160 148 L176 194 L134 198 Z" fill="#c81e3c" stroke="{INK}" stroke-width="5" stroke-linejoin="round"/><path d="M130 170 L166 166 M134 184 L171 180" stroke="#fff" stroke-width="7"/><path d="M12 138 Q100 184 188 138 Q198 160 184 170 Q100 208 16 170 Q2 160 12 138 Z" fill="url(#red)" stroke="{INK}" stroke-width="5" stroke-linejoin="round"/><path d="M46 156 L40 182 M82 166 L79 193 M118 166 L121 193 M154 156 L160 182" stroke="#fff" stroke-width="9" opacity="0.92"/>'
    if f == 6: return f'<ellipse cx="100" cy="104" rx="94" ry="22" fill="#221a34" stroke="{INK}" stroke-width="5"/><path d="M46 98 L40 14 Q100 -2 160 14 L154 98 Q100 116 46 98 Z" fill="#33285a" stroke="{INK}" stroke-width="5" stroke-linejoin="round"/><path d="M45 72 Q100 90 155.6 72 L154 98 Q100 116 46 98 Z" fill="#e2283c" stroke="{INK}" stroke-width="4"/><path d="M54 22 L58 66" stroke="#8a7ac8" stroke-width="8" stroke-linecap="round" opacity="0.8"/><path d="M38 16 Q60 -2 100 2 Q144 -2 162 16 Q140 12 128 20 Q110 10 96 19 Q76 10 62 21 Q50 14 38 16 Z" fill="#fff" stroke="#a8b6ec" stroke-width="2.4"/><g transform="translate(128 86) scale(1.1)">{HOLLY}</g>'
    if f == 7: return f'<g fill="none" stroke-linecap="round" stroke-linejoin="round"><path d="M100 100 L150 88 L190 66 M150 88 L174 106 M168 78 L172 52" stroke="{INK}" stroke-width="15"/><path d="M100 100 L150 88 L190 66 M150 88 L174 106 M168 78 L172 52" stroke="#7a4a2c" stroke-width="8.6"/><path d="M104 97 L150 85 L182 67" stroke="#b07a4c" stroke-width="2.6"/></g>'
    return coal(100, 100, 90)


for f in range(9): save(f"spr_xmas_giant_{f}", 200, 200, giant(f))


# ---------- Rendering ----------
# (names after the folder: only those pictures)
if sys.argv[2:]: ART = [p for p in ART if p[0].startswith(tuple(sys.argv[2:]))]


def shoot(page, png, w, h):                     # a page of the browser as a picture (on a Mac it doesn't end by itself)
    if os.path.exists(png): os.remove(png)
    p = subprocess.Popen([EDGE, "--headless", "--disable-gpu", "--hide-scrollbars", "--force-device-scale-factor=1", "--default-background-color=00000000",
                          f"--user-data-dir={os.path.join(OUT, 'edge')}", f"--window-size={w},{h}", f"--screenshot={png}", "file:///" + page.replace("\\", "/").lstrip("/")], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    for _ in range(600):
        if p.poll() is not None or (os.path.exists(png) and os.path.getsize(png) > 0): break
        time.sleep(0.1)
    if p.poll() is None: time.sleep(0.6); p.kill()
    p.wait()


def write_page(name, body):
    page = os.path.join(OUT, name)
    open(page, "w", encoding="utf-8").write(f'<!doctype html><meta charset="utf-8"><body style="margin:0;background:transparent"><svg width="0" height="0" style="position:absolute"><defs>{DEFS}</defs></svg>{body}</body>')
    return page


W = max([1500] + [p[1] + 4 for p in ART])
cells, x, y, row = [], 2, 2, 0
for name, w, h, svg in ART:
    if x + w + 2 > W: x, y, row = 2, y + row + 4, 0
    cells.append((name, x, y, w, h, svg)); x += w + 4; row = max(row, h)
H = y + row + 4
body = "".join(f'<svg xmlns="http://www.w3.org/2000/svg" style="position:absolute;left:{x}px;top:{y}px" width="{w}" height="{h}" viewBox="0 0 {w} {h}" overflow="hidden">{svg}</svg>' for _, x, y, w, h, svg in cells)
if Image is None:
    for name, w, h, svg in ART:
        shoot(write_page("one.html", f'<svg xmlns="http://www.w3.org/2000/svg" style="position:absolute;left:0;top:0" width="{w}" height="{h}" viewBox="0 0 {w} {h}" overflow="hidden">{svg}</svg>'), os.path.join(OUT, name + ".png"), w, h)
    print(len(ART), "pictures")
else:
    sheet = os.path.join(OUT, "sheet.png")
    shoot(write_page("sheet.html", body), sheet, W, H + 100)
    im = Image.open(sheet).convert("RGBA")
    for name, x, y, w, h, _ in cells: im.crop((x, y, x + w, y + h)).save(os.path.join(OUT, name + ".png"))
    print(len(cells), "pictures,", im.size)
